-- Populate DF_AllLocales["ptBR"] so Core.lua's ADDON_LOADED handler
-- can apply this locale's translations as an overlay if the user's
-- languageOverride selects it. No AceLocale interaction here — the
-- overlay step happens once the SavedVariable is actually populated,
-- which is only guaranteed at ADDON_LOADED time (not file-scope).
DF_AllLocales = DF_AllLocales or {}
DF_AllLocales.ptBR = {}
local L = DF_AllLocales.ptBR
L["    Show Frame Glow"] = "Mostrar Brilho no Quadro"
L["    Show ZZZ Icon"] = "Mostrar ZZZ ícone"
L["— (shared across specs)"] = "— (compartilhado entre specs)"
L["— click to edit"] = "— clique para editar"
L[" filter"] = " filtro"
L[" filters"] = " filtros"
L[" indicator"] = "indicador"
L[" indicators"] = "indicadores"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ Nota: Clicar através de ícones não vai mostrar as dicas."
L["' profile."] = "' perfil."
L[" then "] = " então "
L["\"%s\" will be overwritten."] = "\"%s\" serão sobrescritos"
L["%"] = "%"
L["%d - %d players"] = "%d - %d jogadores"
L["%d binds"] = "%d atalhos"
L["%d blacklisted"] = "%d na lista negra"
L["%d filters"] = "%d filtros"
L["%d of %d IDs"] = "%d de %d IDs"
L["%d of %d tracked"] = "%d de %d rastreados"
L["%d overridden"] = "%d substituído(s)"
L["%d override"] = "%d substituição"
L["%d overrides"] = "%d substituições"
L["%d players"] = "%d jogadores"
L["%d received"] = "%d recebido(s)"
L["%d rules"] = "%d regras"
L["%d spells"] = "%d feitiços"
L["%d%% and above"] = "%d%% ou mais"
L["%d-%d players"] = "%d-%d jogadores"
L["%d-%d%%"] = "%d-%d%%"
L["%d-%ds"] = "%d-%ds"
L["%ds and above"] = "%ds ou mais"
L["%s - Position"] = "%s - Posição"
L["%s (%s only)"] = "%s (somente %s)"
L["%s (%s)"] = "%s (%s)"
L["%s (Copy)"] = "%s (Cópia)"
L["%s (currently %s)"] = "%s (atualmente %s)"
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s são listas de auras. Você as monta nesta página; cada exibição então escolhe as que quiser, na sua própria página:

%s
%s
%s — dentro de um grupo de filtro

%s funcionam de forma diferente: essas categorias são da Blizzard, são fixas, e você as escolhe na página da Barra de Penalidades. Os grupos de penalidades do Editor de Auras usam as mesmas categorias.

Editar um filtro o altera em todos os lugares onde é usado.]=]
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s são listas de auras. Você as monta nesta página; cada exibição então escolhe as que quiser, na sua própria página:

%s
%s
%s — dentro de um grupo de filtro

%s funcionam de forma diferente: essas categorias são da Blizzard, são fixas, e você as escolhe na página da Barra de Penalidades. Os grupos de penalidades do Editor de Auras usam as mesmas categorias.

Editar um filtro o altera em todos os lugares onde é usado.]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s detectado.

Qual addon de clique-conjuração você gostaria de usar?]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s detectado.

Qual addon de clique-conjuração você gostaria de usar?]=]
L["%s or %s"] = "%s ou %s"
L["%s settings reset to defaults."] = "%s configurações foram redefinidas para o padrão."
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%sGlobal: 80%s %s— A configuração corresponde ao global, nenhuma substituição armazenada%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%sModificado%s %s— A configuração difere do global. Clique em%s %sredefinir%s %spara reverter.%s"
L["(%d found)"] = "(%d encontrado(s))"
L["(click header to edit)"] = "(clique no cabeçalho para editar)"
L["(Empty)"] = "(Vazio)"
L["(Global: %s)"] = "(Global: %s)"
L["(missing)"] = "(ausente)"
L["(none)"] = "(nenhum)"
L["(offline)"] = "(desconectado)"
L["(skipped)"] = "(pulado)"
L["..."] = "..."
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=['?

Isso copiará suas configurações atuais e, em seguida, aplicará as categorias de importação selecionadas por cima.]=]
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=['?

Isso copiará suas configurações atuais e, em seguida, aplicará as categorias de importação selecionadas por cima.]=]
L["[Char]"] = "[Pers]"
L["[Cus]"] = "[Pers]"
L["[Gen]"] = "[Ger]"
L["[Linked]"] = "[Vinculado]"
L["[Override]"] = "[Substituído]"
L["[Party]"] = "[Grupo]"
L["[Raid]"] = "[Raide]"
L["[Unassigned]"] = "[Não designado]"
L["+ Add"] = "+ Adicionar"
L["+ Add aura"] = "+Adicionar aura"
L["+ Add Indicator"] = "+Adicionar Indicador"
L["+ Add Layout"] = "+ Adicionar Layout"
L["+ Add Option"] = "+Adicionar Opção"
L["+ Add Step"] = "+Adicionar Passo"
L["+ Add Trigger"] = "+Adicionar Gatilho"
L["+ Create Group"] = "+Criar Grupo"
L["+ Drop Item"] = "+ Soltar item"
L["+ Import Filter"] = "+ Importar filtro"
L["+ New"] = "+Novo"
L["+ New Buff Filter"] = "+ Novo filtro de bônus"
L["+ New Wizard"] = "+ Novo Assistente"
L["+%d triggers"] = "+%d gatilhos"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = "• Tendo problemas em ver certos Bônus e Penalidades? • Esse assistente ajuda a selecionar as configurações de aura certas"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = "• Tendo problemas em ver certos Bônus e Penalidades? • Esse assistente ajuda a selecionar as configurações de aura certas"
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = "• Texto de Nome •  Texto de Vida •  Status Texto (Morto/Desconectado) •  Bônus Quantidade & Duração• Penalidade Quantidade & Duração • Mascote Quadro de Texto  • Duraçao da Magia Alvejado • Duração do Ícone Defensivo  • Texto do Ícone de Status (Res, Summon, etc.)• Organização de Grupo (Raid)"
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
• Pinned Frames]=] ] = [=[• Texto de Nome
• Texto de Vida
• Texto de Status (Morto/Desconectado)
• Aplicações e Duração de Bônus
• Aplicações e Duração de Penalidades
• Texto do Quadro de ajudantes
• Duração de Feitiço Alvo
• Duração do Ícone Defensivo
• Texto do Ícone de Status (Res, Invocação, etc.)
• Rótulos de Grupo (Raide)
• Lista de Alvejados
• Feitiço Alvo Pessoal
• Indicadores do Editor de Auras
• Quadros Fixados]=]
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• Texto de Nome
• Texto de Vida
• Texto de Status (morto/desconectado)
• Aplicações e Duração de Bônus
• Aplicações e Duração de Penalidades
• Texto do Quadros de ajudantes
• Duração de Feitiço Alvo 
• Duração do Ícone Defensivo
• Texto do Ícone de Status (Res, Invocação, etc.)
• Rótulos de Grupo (Raide)]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• Padrões recomendados funcionam bem para a maioria dos jogadores
• O modo manual permite ajustar com precisão todas as opções de filtro]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• Padrões recomendados funcionam bem para a maioria dos jogadores
• O modo manual permite ajustar com precisão todas as opções de filtro]=]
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
• Pinned Frames]=] ] = [=[• Editor de Texto (Nome, Vida, Status e texto personalizado)
• Aplicações e Duração de Bônus
• Aplicações e Duração de Penalidades
• Texto do Quadro de ajudantes
• Duração de Feitiço Alvo
• Duração do Ícone Defensivo
• Todo Texto de Ícone (Res, Invocação, etc.)
• Rótulos de Grupo (Raide)
• Lista de Alvejados
• Feitiço Alvo Pessoal
• Indicadores do Editor de Auras
• Quadros Fixados]=]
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
• Pinned Frames]=] ] = [=[• Editor de Texto (Nome, Vida, Status e texto personalizado)
• Aplicações e Duração de Bônus
• Aplicações e Duração de Penalidades
• Texto do Quadro de ajudantes
• Duração de Feitiço Alvo
• Duração do Ícone Defensivo
• Todo Texto de Ícone (Res, Invocação, etc.)
• Rótulos de Grupo (Raide)
• Lista de Alvejados
• Feitiço Alvo Pessoal
• Indicadores do Editor de Auras
• Quadros Fixados]=]
L["0=Auto, Higher=On top of more elements"] = "0 = Automático, valores mais altos = acima de mais elementos"
L["1"] = "1"
L["1 = High"] = "1 = Alto"
L["1 filter"] = "1 filtro"
L["1 received"] = "1 recebido"
L["1 rule"] = "1 regra"
L["1. Open ElvUI config with %s/ec%s"] = "1. Abra a configuração do ElvUI com %s/ec%s"
L["10 = Low"] = "10 = Baixo"
L["12.1 AuraContainer factory (build, filters, capability gate)"] = "Fábrica de AuraContainer 12.1 (construção, filtros, controle de capacidade)"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. Vá para %sQuadro de Unidades%s (barra lateral esquerda)"
L["20 (Fixed)"] = "20 (Fixo)"
L["20 players (fixed)"] = "20 jogadores (fixo)"
L["25 icons from Google Material Symbols (Apache 2.0)"] = "25 ícones do Google Material Symbols (Apache 2.0)"
L["3. Click %sGeneral%s at the top"] = "3. Clique em %sGeral%s na parte superior"
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. Role até %sQuadros da Blizzard desabilitados%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. Em %sUnidades de Grupo%s, desmarque %sGrupo%s e %sRaíde%s"
L["6. Click the reload button when prompted"] = "6. Clique no botão de recarregar quando solicitado"
L["A bar that drains as it expires"] = "Uma barra que esvazia conforme expira"
L["A condition group is empty and is being ignored."] = "Um grupo de condições está vazio e está sendo ignorado."
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[Algumas coisas que você precisa saber:
 
- Apenas grupo — quadros de raide não são suportados.
 
- Se dois membros compartilharem a mesma classe, função, raça e sexo, eles não podem ser diferenciados e não mostrarão um ícone (você será avisado pelo nome).
 
- Isso depende de um comportamento da Blizzard que não é oficialmente suportado. A Blizzard pode alterá-lo a qualquer momento — se isso acontecer, o recurso simplesmente para de funcionar e não há correção. Não há garantia de que continuará funcionando.]=]
L["A layout with this name already exists in %s"] = "Já existe um layout com esse nome em %s"
L["A newer version is available (%s). Get it on CurseForge."] = "Uma versão mais nova está disponível (%s). Obtenha-a no CurseForge."
L["A page in this category has an overridden setting."] = "Uma página nesta categoria tem uma configuração substituída."
L["a placed indicator to remove it from the frame"] = "um indicador colocado para removê-lo do quadro"
L["a placed indicator to reposition it on the frame"] = "um indicador colocado para reposicioná-lo no quadro"
L["A profile with this name already exists"] = "Um perfil com esse nome já existe"
L["A resurrection is being cast on this player."] = "Uma ressurreição está sendo conjurada neste jogador."
L["A row of icons that arranges itself as auras come and go."] = "Uma fileira de ícones que se organiza conforme as auras aparecem e desaparecem."
L["A short guide to filters and the displays that use them."] = "Um breve guia sobre filtros e as exibições que os utilizam."
L["A small coloured square"] = "Um pequeno quadrado colorido"
L["A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."] = "Um pequeno marcador no canto do ícone. Ele resiste melhor a reduções de tamanho do que uma mudança de cor, e não compete com a borda de dissipação."
L["A to Z"] = "De A a Z"
L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = [=[Uma alteração na API do WoW impede que addons detectem qual membro do grupo ou raide um inimigo está mirando. Os Feitiços Alvo do quadro de grupo não podem mais funcionar e foram desativados.
 
A exibição de Feitiços Alvo Pessoal ainda funciona e avisará sobre conjurações que miram em você.]=]
L["Abbreviate"] = "Abreviar"
L["Abbreviate (K/M)"] = "Abreviar (K/M)"
L["Above Health Bar"] = "Acima da barra de vida"
L["Above Owner"] = "Acima do dono"
L["Above Party"] = "Acima do Grupo"
L["Above Raid"] = "Acima da Raide"
L["Absorb Amount"] = "Quantidade de absorção"
L["Absorb Shield"] = "Escudo de absorção"
L["Absorbs"] = "Absorção"
L["Accept from"] = "Aceitar de"
L["Accepted Text"] = "Texto de aceito"
L["Actions"] = "Ações "
L["active"] = "ativo"
L["Active"] = "Ativo"
L["Active Bindings"] = "Atalhos Ativos"
L["Active Bindings (%d)"] = "Atalhos Ativos (%d)"
L["ACTIVE INDICATORS"] = "INDICADORES ATIVOS"
L["Active:"] = "Ativo"
L["Actually, disable it"] = "Na verdade, desative-o"
L["Add"] = "Adicionar"
L["Add #showtooltip"] = "Adicionar #showtooltip"
L["Add /stopcasting"] = "Adicionar /stopcasting"
L["ADD A DEBUFF GROUP"] = "ADICIONAR UM GRUPO DE PENALIDADES"
L["ADD A LAYOUT GROUP"] = "ADICIONAR UM GRUPO DE LAYOUT"
L["Add a nickname"] = "Adicionar um apelido"
L["ADD AN INDICATOR"] = "ADICIONAR UM INDICADOR"
L["Add aura"] = "Adicionar aura"
L["Add Color Stop"] = "Adicionar ponto de cor"
L["Add Filter"] = "Adicionar filtro"
L["Add from"] = "Adicionar de"
L["Add from Database"] = "Adicionar do banco de dados"
L["Add from:"] = "Adicionar de:"
L["Add Group"] = "Adicionar Grupo"
L["Add Item"] = "Adicionar Item"
L["Add Layout"] = "Adicionar Layout"
L["Add New Binding"] = "Adicionar novo Atalho"
L["Add Nickname"] = "Adicionar apelido"
L["Add Offline Player"] = "Adicionar Jogador Desconectado"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = "Adicionar jogadores do equipe ou use botão de adicionar rapidamente"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = "Adicionar jogadores do equipe ou use botão de adicionar rapidamente"
L["Add Text Element"] = "Adicionar Elemento de Texto"
L["Add Trigger"] = "Adicionar gatilho"
L["Added"] = "Adicionado"
L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."] = "Adicionado #%d como um ID de feitiço desconhecido — o nome e o ícone aparecerão se o ID for válido."
L["Added %s."] = "%s adicionado."
L["Additive (ADD)"] = "Aditivo (ADD)"
L["Addon Language"] = "Idioma do Addon"
L["Addon nicknames conflict"] = "Conflito de apelidos de addon"
L["Adjust For Frame Border"] = "Ajustar para a borda do quadro"
L["ADVANCED"] = "AVANÇADO"
L["Advanced"] = "Avançado"
L["Affected Elements"] = "Elementos Afetados"
L["AFK"] = "Ausente"
L["AFK Icon"] = "Ícone de Ausente"
L["Aggro"] = "Agro"
L["AGGRO"] = "AGRO"
L["Aggro Flag"] = "Sinalizador de agro"
L["Aggro Highlight"] = "Destaque de agro"
L["Aggro Settings"] = "Configurações de agro"
L["Alert Below (%)"] = "Alertar abaixo de (%)"
L["Alert Below (seconds)"] = "Alertar abaixo de (segundos)"
L["Alert if anyone is missing the buff"] = "Alerta se alguém estiver sem o bônus"
L["Alert only if nobody has the buff"] = "Alertar somente se ninguém estiver com o beneficio"
L["Alert Text"] = "Texto de alerta"
L["Alert When Expiring"] = "Alerta quando Expirando"
L["Alignment"] = "Alinhamento"
L["All"] = "Todos"
L["All %s movers are turned off under DandersFrames in /mover config."] = "Todos os movimentadores de %s estão desativados em DandersFrames, em /mover config."
L["ALL (AND)"] = "Todos (E)"
L["All Buffs"] = "Todos os Bônus"
L["All buffs"] = "Todos os bônus"
L["All Categories"] = "Todas as categorias"
L["All Classes"] = "Todas as classes"
L["All Debuffs"] = "Toda Penalidade"
L["All Dispellable"] = "Tudo Dissipável"
L["All Frames"] = "Todos os quadros"
L["All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."] = "Todos os quadros eleva todos os quadros de unidade enquanto o mouse estiver sobre qualquer um deles, para que o grupo inteiro fique legível e clicável."
L["All Incoming"] = "Toda entrada"
L["All macros already imported."] = "Todas as macros já foram importadas."
L["All nicknames"] = "Todos os apelidos"
L["All players in a unified grid. Sorting applies raid-wide."] = "Todos os jogadores em uma grade unificada. A ordenação é aplicada em todo o raide."
L["ALL triggers must be active"] = "Todos os gatilhos deve estar ativo"
L["Alpha"] = "Opacidade"
L["Alphabetical"] = "Alfabético"
L["Alphabetical (within class/role)"] = "Alfabético (classe/função)"
L["Already added."] = "Já adicionado."
L["Already in this filter."] = "Já está neste filtro."
L["Already tracked in Any Buff."] = "Já rastreado em Qualquer Bônus."
L["Already tracked in My Buffs."] = "Já rastreado em Meus Bônus."
L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "Também torna esta unidade seu alvo quando você usa clique-conjuração nela. Substitui a configuração global 'Definir unidade como alvo ao usar clique-conjuração'."
L["Also used by: %s"] = "Também usado por: %s"
L["Always"] = "Sempre"
L["Always First"] = "Sempre Primeiro"
L["Always Green"] = "Sempre Verde"
L["Always Last"] = "Sempre Último"
L["Ambience"] = "Ambiente"
L["An icon, square or bar, wherever you put it"] = "Um ícone, quadrado ou barra, onde você colocar"
L["an indicator on the frame to expand its settings"] = "um indicador no quadro para expandir suas configurações"
L["Anchor"] = "Âncora"
L["Anchor Point"] = "Ponto da Ancoragem"
L["Anchor Position"] = "Posição da Ancoragem"
L["Anchor To"] = "Ancorar a"
L["Anchor To Frames"] = "Ancorar aos quadros"
L["Anchor To Party Frames"] = "Ancorar aos quadros de grupo"
L["Anchor To Raid Frames"] = "Ancorar aos quadros de raide"
L["AND"] = "E"
L["and"] = "e"
L["Angle  <name>"] = "Angulares  <nome>"
L["Animate Health"] = "Animar vida"
L["Animate Targeted List"] = "Animar Lista de Alvejados"
L["Animated Border"] = "Borda Animada"
L["Animation Color"] = "Cor da animação"
L["Animation Colour"] = "Cor da animação"
L["Animation Frequency"] = "Frequência da animação"
L["Animation Inset"] = "Recuo da animação"
L["Animation Length"] = "Duração da animação"
L["Animation Offset X"] = "Deslocamento X da animação"
L["Animation Offset Y"] = "Deslocamento Y da animação"
L["Animation Particles"] = "Partículas da animação"
L["Animation Scale"] = "Escala da animação"
L["Animation Thickness"] = "Espessura da animação"
L["Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."] = "As animações são executadas por borda e podem afetar o FPS em raides maiores. Use com moderação em alertas de alta prioridade."
L["ANY (OR)"] = "Qualquer (OU)"
L["Any Buff"] = "Qualquer bônus"
L["Any buff in the spell database, from any caster — including your own."] = "Qualquer bônus no banco de dados de feitiços, de qualquer conjurador — incluindo os seus próprios."
L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Qualquer penalidade que possa ser dissipada, independentemente de você poder dissipá-la."
L["Any Dispel Type"] = "Qualquer tipo de dissipação"
L["Any Target"] = "Qualquer Alvo"
L["ANY trigger activates the effect"] = "Qualquer gatilho ativara o efeito"
L["Appearance"] = "Aparência"
L["Apply"] = "Aplicar"
L["Apply to"] = "Aplicar a"
L["Apply to All"] = "Aplicar a tudo"
L["Apply to Frames:"] = "Aplicar ao Quadros"
L["Arcane Intellect (Mage)"] = "Intelecto Arcano (Mago)"
L["are independent of Aura Filters."] = "são independentes dos Filtros de Aura."
L["are secret-tracked"] = "são rastreados como segredo"
L["Are you sure?"] = "Tem certeza?"
L["Arena"] = "Arena"
L["Arena header will show using raid1-5 unit IDs"] = "O cabeçalho da arena será exibido usando os IDs de unidade raid1-5"
L["Arena mode %sDISABLED%s"] = "Modo Arena %sDISABLED%s"
L["Arena mode %sENABLED%s for testing"] = "Modo Arena %sDISABLED%s para testes"
L["Arrange Groups In"] = "Organizar grupos em"
L["Arrange In"] = "Organizar em"
L["Arrange Players In"] = "Organizar jogadores em"
L["Assist"] = "Assistência"
L["Assist Text"] = "Texto de assistência"
L["Asterisk  name*"] = "Asterisco  nome*"
L["At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."] = "Pelo menos um ID de feitiço deve permanecer marcado. Desmarque o próprio feitiço para parar de rastreá-lo."
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "Anexa a alça ao contêiner, à primeira unidade visível ou à última unidade visível."
L["Attach To"] = "Atrelar A"
L["Attached + Overflow"] = "Anexado + Excedente"
L["Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."] = "Anexado coloca cada ajudante ao lado do quadro de seu dono, para que você os leia juntos. Grupo de ajudantes separado reúne todos os ajudantes em um único bloco que você pode posicionar em qualquer lugar. O resto desta página muda de acordo com sua escolha."
L["Attached to Health"] = "Atrelar a Vida"
L["Attached to Owner"] = "Atrelar ao Dono"
L["Attack Ping"] = "Ping de ataque"
L["Aura Blacklist"] = "Lista negra de auras"
L["Aura Blacklist reset to defaults."] = "Lista negra de auras redefinida para o padrão."
L["Aura Data Source"] = "Fonte de dados de auras"
L["Aura Designer"] = "Editor de Auras"
L["Aura Designer (incl. sounds)"] = "Editor de Auras (incl. sons)"
L["Aura Designer Alpha"] = "Opacidade do Editor de Auras"
L["Aura Designer filter groups and effects can use any of these filters."] = "Os grupos de filtro e efeitos do Editor de Auras podem usar qualquer um desses filtros."
L["Aura Designer is active alongside Buffs."] = "O Editor de Auras está ativo junto com os bônus."
L["Aura Designer is disabled"] = "Editor de Auras desativado"
L["Aura Designer Preset"] = "Predefinição do Editor de Auras"
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "O Editor de Auras oferece suporte às especializações de curador e ao Conjurante de Aprimoramento. Você pode selecionar manualmente uma especialização usando a lista suspensa acima para configurar os indicadores antecipadamente."
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "O Editor de Auras oferece suporte às especializações de curador e ao Conjurante de Aprimoramento. Você pode selecionar manualmente uma especialização usando a lista suspensa acima para configurar os indicadores antecipadamente."
L["Aura Designer Template"] = "Modelo do Editor de Auras"
L["Aura Designer Tooltips"] = "Dicas de ferramentas do Editor de Auras"
L["Aura Duration Update Rate"] = "Taxa de atualização da duração da aura"
L["Aura Filter Setup"] = "Configuração de filtro de auras"
L["Aura Filters"] = "Filtro de Auras"
L["Aura Filters only affect the"] = "Os Filtros de Aura afetam apenas o"
L["Aura row drivers: rebuild vs tuning vs style, retargets"] = "Controladores de fileira de auras: reconstrução vs ajuste vs estilo, retroalvejamentos"
L["Auras"] = "Auras"
L["Auras Alpha"] = "Opacidade das auras"
L["Auras displayed in the"] = "Auras exibidas no"
L["Auto (%s)"] = "Automático (%s)"
L["Auto (detect class)"] = "Automático (detectar classe)"
L["Auto (detect spec)"] = "Automático (detectar especialização)"
L["Auto (detect)"] = "Automático (detectar)"
L["Auto (Spec Default)"] = "Automático (padrão da especialização)"
L["Auto (use client language)"] = "Automático (usar idioma do cliente)"
L["Auto Layout"] = "Layout automático"
L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."] = "O layout automático \"%s\" está ativo. Desbloqueie-o na página de Layouts automáticos para mover seus quadros."
L["Auto Layouts"] = "Layouts Automáticos"
L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Layouts automáticos só podem alterar se os quadros fixados são exibidos (Ativar). Todas as outras configurações de quadros fixados são compartilhadas entre layouts."
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "Layouts Automáticos é um recurso exclusivo da Raide. Mude para o modo Raide para configurar a troca automática de layout com base no tipo de conteúdo e no tamanho do grupo."
L["Auto Layouts is disabled"] = "Layouts automáticos está desativado"
L["Auto Layouts module not loaded."] = "Módulo de Layouts Automáticos não carregado."
L["Auto-add DPS"] = "Adicionar DPS automaticamente"
L["Auto-add Healers"] = "Adicionar curadores automaticamente"
L["Auto-add Tanks"] = "Adicionar tanques automaticamente"
L["Auto-create disabled"] = "Criação automática desativada"
L["Auto-Create Profiles"] = "Criar perfis automaticamente"
L["Auto-create profiles disabled. Profiles will not be created for new loadouts."] = "Criação automática de perfis desativada. Perfis não serão criados para novos equipamentos."
L["Auto-create profiles enabled."] = "Criação automática de perfis ativada."
L["Auto-create profiles for loadouts"] = "Criar perfis automaticamente para equipamentos"
L["Auto-created profile: %s"] = "Perfil criado automaticamente: %s"
L["Auto-detect (your class's buff)"] = "Detectar automaticamente (bônus da sua classe)"
L["Auto-Fit Border to Frame Size"] = "Ajustar automaticamente a borda ao tamanho do quadro"
L["Automatically add players by role when they join your group."] = "Adiciona automaticamente jogadores por função quando eles entram no seu grupo."
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "Detecta automaticamente penalidades dissipáveis em jogadores via o filtro RAID_PLAYER_DISPELLABLE. Configure a sobreposição na página de Sobreposição de Dissipação."
L["Auto-Populate"] = "Preencher automaticamente"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "Perfil automático \"%s\" ativado (%s, %d jogadores)"
L["Auto-profile deactivated (profile deleted)"] = "Perfil automático desativado (perfil excluído)"
L["Auto-profile deactivated, using global settings"] = "Perfil automático desativado, usando configurações globais"
L["Auto-profile evaluation and runtime overlay"] = "Avaliação de perfil automático e sobreposição em tempo de execução"
L["Auto-Profile Overrides"] = "Substituições de perfil automático"
L["Auto-share on group join"] = "Compartilhar automaticamente ao entrar no grupo"
L["Auto-Switch by Spec"] = "Troca automática por especialização"
L["Auto-switched to profile: %s"] = "Trocado automaticamente para o perfil: %s"
L["Auto-switching disabled"] = "Troca automática desativada"
L["Available Profiles"] = "Perfis disponíveis"
L["A-Z"] = "A-Z"
L["B.net"] = "B.net"
L["Back"] = "Voltar"
L["Back to List"] = "Voltar a Lista"
L["Background"] = "Plano de fundo"
L["Background Alpha"] = "Opacidade do fundo"
L["Background Color"] = "Cor do plano de fundo"
L["Background Fill"] = "Preencher Plano de Fundo"
L["Background Mode"] = "Modo do Plano de Fundo"
L["Background Only"] = "Somente Plano de Fundo"
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[Somente Plano de Fundo: fundo sólido normal
Somente vida ausente: mostra uma barra colorida onde a vida está ausente
Ambos: mostra os dois]=]
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[Somente Plano de Fundo: fundo sólido normal
Somente vida ausente: mostra uma barra colorida onde a vida está ausente
Ambos: mostra os dois]=]
L["Background Texture"] = "Textura do fundo"
L["Bar"] = "Barra"
L["Bar Color"] = "Cor da Barra"
L["Bar Height"] = "Altura da barra"
L["Bar Style"] = "Estilo da barra"
L["Bar Texture"] = "Textura da Barra"
L["Bar Width"] = "Largura da barra"
L["Bars"] = "Barras"
L["Bars & Overlays"] = "Barras e sobreposições"
L["Based on"] = "Baseado em"
L["Battle Shout (Warrior)"] = "Brado de Batalha (Guerreiro)"
L["Battlegrounds"] = "Campos de Batalha"
L["Before You Enable"] = "Antes de Habilitar"
L["Before you turn it on"] = "Antes de ativar"
L["Behavior"] = "Comportamento"
L["Below Health Bar"] = "Abaixo da barra e Vida"
L["Below Owner"] = "Abaixo do dono"
L["Below Party"] = "Abaixo do Grupo"
L["Below Raid"] = "Abaixo da Raide"
L["BG Carrier"] = "Portador de bandeira"
L["BG Carrier Icon"] = "Ícone de portador de bandeira"
L["Big Defensives"] = "Defensivos Maior"
L["Bind Action"] = "Vincular ação"
L["Bind Item"] = "Vincular item"
L["Bind Spell"] = "Vincular feitiço"
L["Binding Tooltips"] = "Dicas de atalhos"
L["Binding:"] = "Atalho:"
L["Bindings only cast their assigned spell"] = "Os atalhos apenas lançam o feitiço atribuído a eles"
L["BINDS"] = "ATALHOS"
L["Bleed / Enrage"] = "Sangramento / Fúria"
L["Blend"] = "Mesclar"
L["Blend %"] = "Mesclagem %"
L["Blend Colors Smoothly"] = "Mesclar cores suavemente"
L["Blend Mode"] = "Modo de mesclagem"
L["Blessing of the Bronze (Evoker)"] = "Bênção do Bronze (Conjurante)"
L["Blink"] = "Piscar"
L["Blizzard"] = "Blizzard"
L["Blizzard (Default)"] = "Blizzard (Padrão)"
L["Blizzard Click-Casting"] = "Clique-conjuração da Blizzard"
L["Blizzard click-casting profile reset to default."] = "Perfil de clique-conjuração da Blizzard redefinido para o padrão."
L["Blizzard Frame Settings"] = "Configurações de quadros da Blizzard"
L["Blizzard Frames"] = "Quadros da Blizzard"
L["Blizzard Mode"] = "Modo Blizzard"
L["Blizzard Overlay"] = "Sobreposição da Blizzard"
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[Blizzard:
• Espelha os bônus/penalidades dos quadros padrão da Blizzard
• Requer que as configurações de raide da Blizzard estejam configuradas corretamente
• Um pouco mais pesado em desempenho em grupos grandes

API Direta:
• Dá controle sobre o que é exibido nos seus quadros
• Alguns filtros podem não mostrar certos bônus/penalidades
• Outros podem mostrar bônus/penalidades indesejados
• Pode ser ajustado finamente para melhores resultados]=]
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[Blizzard:
• Espelha os bônus/penalidades dos quadros padrão da Blizzard
• Requer que as configurações de raide da Blizzard estejam configuradas corretamente
• Um pouco mais pesado em desempenho em grupos grandes

API Direta:
• Dá controle sobre o que é exibido nos seus quadros
• Alguns filtros podem não mostrar certos bônus/penalidades
• Outros podem mostrar bônus/penalidades indesejados
• Pode ser ajustado finamente para melhores resultados]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[A funcionalidade de clique-conjuração integrada
da Blizzard pode entrar em conflito com as configurações
de clique-conjuração do DandersFrames. 

Recomendamos limpar os atalhos da Blizzard nos 
quadros em que você usa os atalhos do DandersFrames.]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[A funcionalidade de clique-conjuração integrada
da Blizzard pode entrar em conflito com as configurações
de clique-conjuração do DandersFrames. 

Recomendamos limpar os atalhos da Blizzard nos 
quadros em que você usa os atalhos do DandersFrames.]=]
L["Blizzard's debuff categories"] = "Categorias de penalidades da Blizzard"
L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = "A sobreposição nativa da Blizzard cobre tanto penalidades normais quanto penalidades de chefe (auras privadas), com opções de personalização limitadas."
L["Blocked"] = "Bloqueado"
L["Blocked by you"] = "Bloqueado por você"
L["Blocked: contained formatting codes"] = "Bloqueado: continha códigos de formatação"
L["Blocked: contains a filtered word"] = "Bloqueado: contém uma palavra filtrada"
L["Blocked: empty"] = "Bloqueado: vazio"
L["Blocked: too long"] = "Bloqueado: muito longo"
L["Blue"] = "Azul"
L["Border"] = "Borda"
L["Border & Tint"] = "Borda e tingimento"
L["Border Alpha"] = "Opacidade da borda"
L["Border Animation"] = "Animação da borda"
L["Border Blend Mode"] = "Modo de mesclagem da borda"
L["Border Color"] = "Cor da borda"
L["Border Color Source"] = "Origem da cor da borda"
L["Border Gradient"] = "Gradiente da borda"
L["Border Inset"] = "Recuo da borda"
L["Border Mode:"] = "Modo de borda:"
L["Border Offset X"] = "Deslocamento X da borda"
L["Border Offset Y"] = "Deslocamento Y da borda"
L["Border Opacity"] = "Opacidade da borda"
L["Border Scale"] = "Escala da borda"
L["Border Shadow"] = "Sombra da borda"
L["Border Size"] = "Tamanho da borda"
L["Border Style"] = "Estilo da borda"
L["Border Texture"] = "Textura da borda"
L["Border Thickness"] = "Espessura da borda"
L["Boss Debuffs"] = "Penalidades do chefe"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "Penalidades do chefe (Auras privadas) são penalidades especiais que a Blizzard oculta dos addons."
L["Boss Debuffs only trigger"] = "Penalidades de chefe só ativam"
L["Boss NPCs"] = "PNJs de chefe"
L["Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."] = "Penalidades de chefe, função e prioridade já são ordenadas para o início da fileira. Isso também as torna maiores e as marca, para que sejam reconhecidas rapidamente sem precisar de posicionamento próprio."
L["Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."] = "Penalidades de chefe, função e prioridade permanecem visíveis mesmo quando sua duração ultrapassa o limite."
L["Both"] = "Ambos"
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Tanto %s quanto %s estão configurados para mostrar apelidos nos seus quadros.
 
Qual deles deve decidir os nomes exibidos aqui?]=]
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Tanto %s quanto %s estão configurados para mostrar apelidos nos seus quadros.
 
Qual deles deve decidir os nomes exibidos aqui?]=]
L["Bottom"] = "Parte inferior"
L["Bottom Center"] = "Inferior centro"
L["Bottom Edge"] = "Borda inferior"
L["Bottom Left"] = "Inferior esquerdo"
L["Bottom Right"] = "Inferior direito"
L["Bottom to Top"] = "Inferior para superior"
L["Bounce"] = "Quicar"
L["Bound: %s"] = "Vinculado: %s"
L["Brackets  [name]"] = "Colchetes  [nome]"
L["Branch"] = "Ramo"
L["Branching Rules"] = "Regras de ramificação"
L["Buff Bar"] = "Barra de bônus"
L["BUFF BLACKLIST"] = "LISTA NEGRA DE BÔNUS"
L["Buff Dropped"] = "Bônus perdido"
L["Buff Filters"] = "Filtros de bônus"
L["Buff Icon"] = "Ícone de bônus"
L["Buff Icons"] = "Ícones de bônus"
L["Buff Icons Click-Through"] = "Clicar através dos ícones de bônus"
L["Buff Tooltips"] = "Dicas de bônus"
L["Buffs"] = "Bônus"
L["Buffs are disabled. Aura Designer is managing your auras."] = "Os bônus estão desativados. O Editor de Auras está gerenciando suas auras."
L["Buffs flagged by Blizzard to show up on raid frames."] = "Bônus marcados pela Blizzard para aparecer nos quadros de raide."
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "Bônus marcados para aparecer nos quadros de raide durante o combate, como curas ao longo do tempo conjuradas em si mesmo."
L["Buffs from your own class, and only when you cast them."] = "Bônus da sua própria classe, e apenas quando você os conjura."
L["Buffs kept alongside Aura Designer."] = "Bônus mantidos junto com o Editor de Auras."
L["Buffs that belong to none of the filters above."] = "Bônus que não pertencem a nenhum dos filtros acima."
L["Buffs that can be right-click cancelled."] = "Bônus que podem ser cancelados com clique direito."
L["Buffs that cannot be cancelled by the player."] = "Bônus que não podem ser cancelados pelo jogador."
L["Buffs to Check (Manual Mode)"] = "Bônus a verificar (modo manual)"
L["Buffs turned off — Aura Designer is replacing them."] = "Bônus desativados — o Editor de Auras está os substituindo."
L["Buffs:"] = "Bônus:"
L["Bug Fixes"] = "Correções de bugs"
L["Build and edit your buff filters in the Filter Designer."] = "Crie e edite seus filtros de bônus no Editor de Filtros."
L["Building: "] = "Construindo: "
L["Built-In Filters"] = "Filtros integrados"
L["Built-in filters are curated"] = "Filtros integrados são selecionados"
L["Built-in filters can't be renamed or deleted."] = "Filtros integrados não podem ser renomeados ou excluídos."
L["Built-in Wizards"] = "Assistentes integrados"
L["By Health %"] = "Por % de vida"
L["By Power Type"] = "Por tipo de poder"
L["Cancel"] = "Cancelar"
L["Cancel Fade on Dispellable Debuff"] = "Cancelar desaparecimento ao dissipar penalidade dissipável"
L["Cancelable"] = "Cancelável"
L["Cannot change frame type during combat."] = "Não é possível alterar o tipo de quadro durante o combate."
L["Cannot delete Default profile."] = "Não é possível excluir o perfil Padrão."
L["Cannot delete the default profile"] = "Não é possível excluir o perfil Padrão."
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "Não é possível desativar o modo de teste enquanto os quadros estiverem destravados. Trave os quadros primeiro."
L["Cannot Edit"] = "Não é possível editar"
L["Cannot enter test mode during combat."] = "Não é possível entrar no modo de teste durante o combate."
L["Cannot rename the default profile"] = "Não é possível renomear o perfil padrão"
L["Cannot switch profiles during combat"] = "Não é possível trocar de perfil durante o combate"
L["Cannot toggle arena mode during combat"] = "Não é possível alternar o modo de arena durante o combate"
L["Cannot toggle test mode during combat."] = "Não é possível alternar o modo de teste durante o combate."
L["Cannot unlock - container doesn't exist!"] = "Não é possível destravar - o contêiner não existe!"
L["Cannot unlock - failed to create mover frame!"] = "Não é possível destravar - falha ao criar o quadro de movimentação!"
L["Cannot unlock frames during combat."] = "Não é possível destravar os quadros durante o combate."
L["Cannot use this action in combat."] = "Não é possível usar esta ação em combate."
L["Carrier Text"] = "Texto de portador"
L["cast a resurrection spell instead."] = "conjure um feitiço de ressurreição em vez disso."
L["Cast on DOWN"] = "Conjurar ao PRESSIONAR"
L["Cast on mouse down"] = "Conjurar ao pressionar o botão do mouse"
L["Casting Text"] = "Texto de conjuração"
L["CATEGORIES"] = "CATEGORIAS"
L["Categories"] = "Categorias"
L["Categories shown here are hidden from the main debuff bar automatically."] = "As categorias exibidas aqui são ocultadas automaticamente da barra de penalidades principal."
L["Category Filters"] = "Filtros de categoria"
L["CC effects like stuns, roots, and incapacitates."] = "Efeitos de controle de grupo, como atordoamentos, enraizamentos e incapacitações."
L["Center"] = "Centro"
L["Center (Horizontal)"] = "Centro (Horizontal)"
L["Center (Vertical)"] = "Centro (Vertical)"
L["Center Left"] = "Centro esquerdo"
L["Center Mode"] = "Modo centralizado"
L["Center of Group"] = "Centro do grupo"
L["Center Right"] = "Centro direito"
L["Change this layout's name, or the player range that activates it."] = "Altere o nome deste layout, ou o intervalo de jogadores que o ativa."
L["Changelog"] = "Histórico de alterações"
L["Changes the Blizzard game setting 'nameplateShowOffscreen', which decides whether enemies outside your view still get a nameplate. This feature spots casts by watching the game's enemy nameplates, so with the setting off an enemy casting behind you is missed until you turn to face it — even if you have it targeted. Note that this is a game setting, not a DandersFrames one: it applies to your whole account and changes the game's nameplates everywhere."] = "Altera a configuração do jogo da Blizzard 'nameplateShowOffscreen', que decide se inimigos fora do seu campo de visão ainda recebem uma placa de identificação. Este recurso detecta conjurações observando as placas de identificação dos inimigos no jogo, então, com a configuração desativada, uma conjuração de um inimigo atrás de você passa despercebida até que você se vire para encará-lo — mesmo que ele esteja como seu alvo. Observe que esta é uma configuração do jogo, não do DandersFrames: ela se aplica a toda a sua conta e altera as placas de identificação do jogo em todos os lugares."
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Alterar o idioma do addon requer recarregar a interface para ter efeito.
 
Recarregar agora?]=]
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Alterar o idioma do addon requer recarregar a interface para ter efeito.
 
Recarregar agora?]=]
L["Channel"] = "Canal"
L["Channel:"] = "Canal:"
L["Character"] = "Personagem"
L["Character / text"] = "Personagem / texto"
L["Character Import"] = "Importação de personagem"
L["Character Imports"] = "Importações de personagem"
L["Chase"] = "Perseguir"
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "Escolha como o DandersFrames lê os dados de aura para bônus, penalidades, defensivos e detecção de dissipação."
L["Choose Icon"] = "Escolher ícone"
L["Choose whether to enable the frame border overlay."] = "Escolha se deseja ativar a sobreposição de borda do quadro."
L["Choose which groups to display."] = "Escolha quais grupos exibir."
L["Circle"] = "Círculo"
L["Clamp Mode"] = "Modo de limitação"
L["Class"] = "Classe"
L["Class Color"] = "Cor da classe"
L["Class Color Alpha"] = "Opacidade da cor da classe"
L["Class Colors"] = "Cores de classes"
L["Class Filter"] = "Filtro de classe"
L["Class Power"] = "Poder de classe"
L["Class Power Pips"] = "Pips de Poder da Classe"
L["Class Priority"] = "Prioridade de classe"
L["Classic"] = "Clássico"
L["Clear"] = "Limpar"
L["Clear All"] = "Limpar tudo"
L["Clear All Bindings"] = "Limpar todos os atalhos"
L["Clear Assignment"] = "Limpar atribuição"
L["Clear Blizzard Bindings"] = "Limpar atalhos da Blizzard"
L["Clear Log"] = "Limpar registro"
L["Clear Log After (Days, 0 = Never)"] = "Limpar registro após (dias, 0 = nunca)"
L["clear stuck auto-layout overrides"] = "limpar substituições de layout automático travadas"
L["Cleared %d override(s) from layout \"%s\":"] = "%d substituição(ões) removida(s) do layout \"%s\":"
L["Clearing is permanent — Blizzard's click-casting bindings cannot be restored afterwards."] = "A limpeza é permanente — os atalhos de clique-conjuração da Blizzard não podem ser restaurados depois."
L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "Remove a substituição de predefinição do Editor de Auras deste layout, para que ele siga sua predefinição global do Editor de Auras."
L["Click"] = "Clicar"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "Clique em %sEditar configurações%s em um perfil para personalizá-lo. Isso o leva às abas de configurações com um aviso de edição no topo. Durante a edição, qualquer configuração alterada é armazenada como uma substituição apenas para esse perfil."
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "Clique em %sSair da edição%s quando terminar. Suas substituições são salvas no perfil. Se você alterar uma configuração de volta para corresponder ao global, a substituição é removida automaticamente."
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "Clique em uma amostra de cor para abrir o seletor de cores. Essas configurações são compartilhadas entre os quadros de grupo e raide."
L["Click a setting to link it to your wizard"] = "Clique em uma configuração para vinculá-la ao seu assistente"
L["Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"] = "Clique no ícone para copiar o caminho • Os ícones são brancos e podem ser tingidos com SetVertexColor()"
L["Click item slot to bind"] = "Clique no espaço do item para vincular"
L["Click macro to bind"] = "Clicar em macro para vincular"
L["Click or drag a spell onto the frame to place it"] = "Clique ou arraste um feitiço para o quadro para posicioná-lo"
L["Click 'Save' to add current color"] = "Clique em 'Salvar' para adicionar a cor atual"
L["Click spell to bind"] = "Clique no feitiço para vincular"
L["Click to assign a profile that activates"] = "Clique para atribuir um perfil que ativa"
L["Click to assign a specific profile"] = "Clique para atribuir um perfil específico"
L["Click to bind..."] = "Clique para vincular..."
L["Click to change assignment"] = "Clique para alterar a atribuição"
L["Click to copy texture path"] = "Clique para copiar o caminho da textura"
L["Click to cycle through steps"] = "Clique para percorrer as etapas"
L["Click to edit"] = "Clique para editar"
L["Click to edit range"] = "Clique para editar o intervalo"
L["Click to open settings"] = "Clique para abrir as configurações"
L["Click to open the position panel"] = "Clique para abrir o painel de posição"
L["Click to set branch target"] = "Clique para definir o alvo da ramificação"
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Clique para sincronizar as configurações de %s do Grupo e da Raide.
As alterações em um modo serão aplicadas automaticamente ao outro.]=]
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Clique para sincronizar as configurações de %s do Grupo e da Raide.
As alterações em um modo serão aplicadas automaticamente ao outro.]=]
L["Click to toggle"] = "Clique para alternar"
L["Click-cast profile: %s"] = "Perfil de clique-conjuração: %s"
L["Click-Cast Profiles"] = "Perfis de clique-conjuração"
L["Click-Casting"] = "Clique-conjuração"
L["Click-Casting Addon Conflict"] = "Conflito de addons de clique-conjuração"
L["Click-casting binding apply, hover, PreClick state"] = "Aplicação de atalho de clique-conjuração, hover, estado PreClick"
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[As alterações de clique-conjuração requerem recarregar a interface para ter efeito.

Recarregar agora?]=]
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[As alterações de clique-conjuração requerem recarregar a interface para ter efeito.

Recarregar agora?]=]
L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "O clique-conjuração em um quadro de unidade é acionado ao pressionar o botão do mouse (down) em vez de soltá-lo (up). Aplica-se apenas a cliques do mouse nos quadros — atalhos de teclado não são afetados."
L["Click-casting will be disabled only while flying."] = "O clique-conjuração será desativado somente enquanto estiver voando."
L["Click-casting will be disabled while mounted/flying."] = "O clique-conjuração será desativado enquanto estiver montado/voando."
L["Click-casting will no longer change your target."] = "O clique-conjuração não alterará mais seu alvo."
L["Click-casting will now also target the unit you cast on."] = "O clique-conjuração agora também definirá como alvo a unidade em que você conjurar."
L["Click-casting will stay active while flying."] = "O clique-conjuração permanecerá ativo enquanto estiver voando."
L["Click-casting will stay active while mounted/flying."] = "O clique-conjuração permanecerá ativo enquanto estiver montado/voando."
L["Click-Through Icons"] = "Clicar através dos ícones"
L["Clip Border to Frame"] = "Recortar borda no quadro"
L["Clip Health Bar"] = "Recortar barra de vida"
L["Clock"] = "Relógio"
L["Close"] = "Fechar"
L["Cmd + Left Click unavailable on Mac"] = "Cmd + Clique esquerdo indisponível no Mac"
L["Color"] = "Cor"
L["Color already saved"] = "Cor já salva"
L["Color and opacity of the empty/inactive pips."] = "Cor e opacidade dos pips vazios/inativos."
L["Color Bar by Duration"] = "Colorir barra por duração"
L["Color by Aura Type"] = "Colorir por tipo de aura"
L["Color by Dispel Type"] = "Colorir por tipo de dissipação"
L["Color by Time"] = "Colorir por tempo"
L["Color by Time Remaining"] = "Colorir por tempo restante"
L["Color deleted: %s"] = "Cor excluída: %s"
L["Color Duration by Time"] = "Colorir duração por tempo"
L["Color Mode"] = "Modo de cor"
L["Color Name Text"] = "Colorir texto do nome"
L["Color Picker"] = "Seletor de cor"
L["Color picker hook installed"] = "Hook do seletor de cores instalado"
L["Color picker hook removed"] = "Hook do seletor de cores removido"
L["Color saved: %s"] = "Cor salva: %s"
L["Color shown when in combat to indicate the handle is locked."] = "Cor exibida em combate para indicar que a alça está travada."
L["Color this stop by each unit's own class."] = "Colorir este ponto pela classe de cada unidade."
L["Colors"] = "Cores"
L["Colors appear here when you apply them"] = "As cores aparecem aqui quando você as aplica"
L["Colors page"] = "Página de cores"
L["Colour picker handover to/from Blizzard's picker"] = "Transferência do seletor de cores de/para o seletor da Blizzard"
L["Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."] = "Cores para cada tipo de dissipação, usadas pela sobreposição de dissipação e pela borda do ícone de penalidade (quando Colorir por Tipo de Dissipação está ativado). Redefinir restaura as cores do jogo."
L["Column Growth"] = "Crescimento de coluna"
L["Column Spacing"] = "Espaçamento de coluna"
L["Columns"] = "Colunas"
L["Columns Grow From"] = "Colunas crescem a partir de"
L["Combat"] = "Combate"
L["Combat Color"] = "Cor de combate"
L["Combat Icon"] = "Ícone de combate"
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "Limitação de combate: todos os grupos não serão atualizados com novos jogadores que entrarem durante o combate."
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "Limitação de combate: seu grupo não será atualizado com novos jogadores que entrarem durante o combate."
L["Combat Mode"] = "Modo de combate"
L["Combat Only"] = "Somente em combate"
L["Command + Left Click bindings do not work on macOS. "] = "Atalhos de Command + Clique esquerdo não funcionam no macOS. "
L["Compact"] = "Compacto"
L["Compatible (%d)"] = "Compatível (%d)"
L["Compatible Bindings"] = "Atalhos compatíveis"
L["Compatible Only"] = "Somente compatíveis"
L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "Ativa ou desativa completamente o sistema de quadros de Grupo ou Raide. Modos desativados nunca são criados, não consumindo desempenho em segundo plano. Requer recarregar a interface para aplicar."
L["Condition"] = "Condição"
L["Confirm"] = "Confirmar"
L["Conflict warning disabled. Both addons will remain enabled."] = "Aviso de conflito desativado. Ambos os addons permanecerão ativados."
L["Console"] = "Console"
L["console page"] = "página do console"
L["Consumables"] = "Consumíveis"
L["Consumables (Drag items here)"] = "Consumíveis (Arraste itens aqui)"
L["Container"] = "Contêiner"
L["Contains"] = "Contém"
L["Contains: matches any character whose name contains this text."] = "Contém: corresponde a qualquer personagem cujo nome contenha este texto."
L["Content"] = "Conteúdo"
L["Content type filters configured in Party tab."] = "Filtros de tipo de conteúdo configurados na aba Grupo."
L["Content Types"] = "Tipos de conteúdo"
L["Content:"] = "Conteúdo:"
L["Control"] = "Ctrl"
L["Controls Blizzard's debuff filtering (affects our display too)."] = "Controla a filtragem de penalidades da Blizzard (também afeta nossa exibição)."
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "Controla como vários ícones defensivos são organizados ao usar o modo de aura Direto."
L["Controls how multiple defensive icons are arranged."] = "Controla como vários ícones defensivos são organizados."
L["Copied %d settings from %s to %s."] = "%d configurações copiadas de %s para %s."
L["Copied settings from %s to %s."] = "Configurações copiadas de %s para %s."
L["Copied: "] = "Copiado: "
L["Copies these settings from %s to %s."] = "Copia essas configurações de %s para %s."
L["Copy"] = "Copiar"
L["Copy %s Settings"] = "Copiar configurações de %s"
L["Copy %s settings to %s?"] = "Copiar configurações de %s para %s?"
L["Copy all settings between Party and Raid modes."] = "Copiar todas as configurações entre os modos Grupo e Raide."
L["COPY APPEARANCE FROM"] = "COPIAR APARÊNCIA DE"
L["Copy hex to clipboard"] = "Copiar hex para a área de transferência"
L["Copy Layout"] = "Copiar layout"
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[Copiar configurações de Grupo para Raide?

Isso substituirá todas as configurações de Raide pelas suas configurações atuais de Grupo.]=]
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[Copiar configurações de Grupo para Raide?

Isso substituirá todas as configurações de Raide pelas suas configurações atuais de Grupo.]=]
L["Copy Profile"] = "Copiar perfil"
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[Copiar configurações de Raide para Grupo?

Isso substituirá todas as configurações de Grupo pelas suas configurações atuais de Raide.]=]
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[Copiar configurações de Raide para Grupo?

Isso substituirá todas as configurações de Grupo pelas suas configurações atuais de Raide.]=]
L["Copy Settings"] = "Copiar configurações"
L["Copy Settings to %s"] = "Copiar configurações para %s"
L["Copy the string below to share this wizard:"] = "Copie a string abaixo para compartilhar este assistente:"
L["Copy this string to share this filter. It will import as a custom filter."] = "Copie esta string para compartilhar este filtro. Ela será importada como um filtro personalizado."
L["Copy this string to share this filter:"] = "Copie esta string para compartilhar este filtro:"
L["Copy this string to share your profile:"] = "Copie esta cadeia de texto para compartilhar seu perfil"
L["Copy To"] = "Copiar para"
L["Copy to Clipboard"] = "Copiar para a área de transferência"
L["Copy to Party"] = "Copiar para o Grupo"
L["Copy to Raid"] = "Copiar para a Raide"
L["Corner Length"] = "Somente cantos"
L["Corners Only"] = "Somente cantos"
L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Cobre tanto penalidades normais quanto penalidades de chefe (auras privadas). Personalização limitada."
L["Create"] = "Criar"
L["Create a simple macro without opening the full editor."] = "Crie uma macro simples sem abrir o editor completo."
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "Crie e gerencie assistentes de configuração que guiam os usuários na configuração de opções do addon. Os assistentes podem ser compartilhados com outras pessoas por meio de strings de importação/exportação."
L["Create Custom Macro"] = "Criar macro personalizada"
L["Create Empty"] = "Criar vazio"
L["Create Filter"] = "Criar filtro"
L["Create Layout"] = "Criar layout"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "Crie layouts abaixo para diferentes intervalos de jogadores dentro de cada tipo de conteúdo. Os layouts armazenam apenas as configurações que %sdiferem%s das suas configurações globais — tudo o mais é herdado automaticamente."
L["Create Macro"] = "Criar macro"
L["Create New Profile"] = "Criar novo perfil"
L["Create new profile '"] = "Criar novo perfil '"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."] = "Crie grupos de quadros separados para fixar jogadores específicos, como tanques, curadores ou membros-chave da raide, ou para rastrear quadros de PNJ. Adicione jogadores usando a aba Membros."
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "Crie grupos de quadros separados para fixar jogadores específicos, como tanques, curadores ou membros-chave da raide. Arraste jogadores da equipe do seu grupo para adicioná-los."
L["Created new profile: %s"] = "Novo perfil criado: %s"
L["Created profile: %s"] = "Perfil criado: %s"
L["created when you switch to a talent loadout that"] = "criado quando você muda para um equipamento de talentos que"
L["Crisp Font Rendering (SDF)"] = "Renderização nítida de fonte (SDF)"
L["Crowd Control"] = "Controle coletivo"
L["Current / Max"] = "Atual / Máximo"
L["Current Health"] = "Vida atual"
L["Current HP"] = "PV atual"
L["Current Power"] = "Poder atual"
L["Current Profile"] = "Perfil atual"
L["CURRENT STATUS"] = "STATUS ATUAL"
L["Currently can't track: %s"] = "No momento não é possível rastrear: %s"
L["Currently: Percent. Click for Seconds."] = "Atualmente: Porcentagem. Clique para Segundos."
L["Currently: Seconds. Click for Percent."] = "Atualmente: Segundos. Clique para Porcentagem."
L["Curse"] = "Maldição"
L["Cursor"] = "Cursor"
L["Custom"] = "Personalizado"
L["Custom Border"] = "Borda personalizada"
L["Custom buff and frame effect indicators"] = "Indicadores personalizados de bônus e efeitos do quadro"
L["Custom Buff Filters"] = "Filtros de bônus personalizados"
L["Custom Color"] = "Cor personalizada"
L["Custom Dead Background"] = "Fundo personalizado para morto"
L["Custom Dispel Colors"] = "Cores de dissipação personalizadas"
L["Custom Health Color"] = "Cor de vida personalizada"
L["Custom Macro"] = "Macro personalizada"
L["Custom Macros"] = "Macros personalizadas"
L["Custom name, health and status text"] = "Texto personalizado de nome, vida e status"
L["Custom Power Color"] = "Cor de poder personalizada"
L["Custom Sound Path"] = "Caminho de som personalizado"
L["Custom Spell ID"] = "ID de Feitiço Personalizado"
L["Custom Static Text"] = "Texto estático personalizado"
L["Custom Text"] = "Texto personalizado"
L["Customise"] = "Personalizar"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "Personalize as cores de classe usadas em todo o DandersFrames. As alterações se aplicam a barras de vida, texto de nome, bordas e todos os outros elementos coloridos por classe."
L["Customize duration colors on the %s."] = "Personalize as cores de duração em %s."
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "Personalize as cores da barra de recurso por tipo de poder. Compartilhado entre os quadros de grupo e raide."
L["Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."] = "Personalize as cores de função usadas por qualquer borda cuja Origem da Cor esteja definida como Função. Aplica-se às atribuições de Tanque, Curador e Dano."
L["Cut"] = "Cortar"
L["Cycle Next CC Profile"] = "Alternar para o próximo perfil de CC"
L["Cycle Next Profile"] = "Alternar para o próximo perfil"
L["Damage"] = "Dano"
L["Damager"] = "Dano"
L["DandersFrames Auto-Profile Overrides:"] = "Substituições de perfil automático do DandersFrames:"
L["DandersFrames Color Picker"] = "Seletor de cores do DandersFrames"
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[O DandersFrames não suporta esta versão do jogo.

Esta build é feita para o World of Warcraft 12.1. Instale a versão que corresponde ao seu cliente pelo CurseForge ou Wago.]=]
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[O DandersFrames não suporta esta versão do jogo.

Esta build é feita para o World of Warcraft 12.1. Instale a versão que corresponde ao seu cliente pelo CurseForge ou Wago.]=]
L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = "DandersFrames para dissipações normais, Blizzard para penalidades de chefe (auras privadas). Recomendado."
L["DandersFrames Mode"] = "Modo DandersFrames"
L["DandersFrames Overlay"] = "Sobreposição do DandersFrames"
L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "A sobreposição do DandersFrames trata todas as penalidades normais dissipáveis com personalização total. Penalidades de chefe (auras privadas) não são cobertas."
L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "A sobreposição do DandersFrames é exibida para penalidades normais dissipáveis. A sobreposição da Blizzard é ativada somente quando uma penalidade de chefe (aura privada) está presente — auras privadas são invisíveis para addons, portanto apenas a Blizzard pode exibi-las."
L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."] = "O DandersMover está desativado. Reative-o na lista de AddOns, ou ative \"Ativar movimentador permanente\" nas opções de Quadro para uma alça de arrasto básica."
L["Darken Amount"] = "Quantidade de escurecimento"
L["Darken Behind Gradient"] = "Escurecer atrás do gradiente"
L["Darken Effect"] = "Efeito de escurecimento"
L["Dashed Border"] = "Borda tracejada"
L["Dead"] = "Morto"
L["Dead / Offline / Ghost"] = "Morto / Desconectado / Fantasma"
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "Morto + Em combate: Conjurar ressurreição de batalha (Renascimento, etc.)"
L["Dead + Out of combat: Cast Mass Res or normal Res"] = "Morto + Fora de combate: Conjurar ressurreição em massa ou normal"
L["Dead Background Color"] = "Cor de fundo para morto"
L["Dead/Offline Fading"] = "Desaparecimento ao morrer/desconectar"
L["Death Knight"] = "Cavaleiro da Morte"
L["Debuff Bar"] = "Barra de penalidades"
L["Debuff Blacklist"] = "Lista negra de penalidades"
L["DEBUFF BLACKLIST"] = "LISTA NEGRA DE PENALIDADES"
L["Debuff Filters"] = "Filtros de penalidades"
L["Debuff Group"] = "Grupo de penalidades"
L["DEBUFF GROUPS"] = "GRUPOS DE PENALIDADES"
L["Debuff Icon"] = "Ícone de penalidade"
L["Debuff Icons"] = "Ícones de penalidades"
L["Debuff Icons Click-Through"] = "Clicar através dos ícones de penalidades"
L["Debuff rows are set up on the Debuffs tab."] = "As fileiras de penalidades são configuradas na aba Penalidades."
L["Debuff Tooltips"] = "Dicas de penalidades"
L["Debuffs"] = "Penalidades"
L["Debuffs applied by dungeon and raid bosses."] = "Penalidades aplicadas por chefes de masmorra e raide."
L["Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."] = "Penalidades aplicadas por inimigos e pelo ambiente, nunca por um jogador ou seu ajudante. Use para manter efeitos de chefes e mobs comuns enquanto remove a poluição visual de efeitos conjurados por jogadores, como Saciado ou Abstinência."
L["Debuffs Blizzard flags as high priority."] = "Penalidades que a Blizzard sinaliza como de alta prioridade."
L["Debuffs Blizzard flags as important for your role."] = "Penalidades que a Blizzard sinaliza como importantes para sua função."
L["Debuffs relevant during combat in a raid context."] = "Penalidades relevantes durante o combate em um contexto de raide."
L["Debuffs relevant in a raid context."] = "Penalidades relevantes em um contexto de raide."
L["Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."] = "Penalidades que podem ser dissipadas. Use o menu suspenso abaixo para escolher quais dissipações contam."
L["Debuffs that can be dispelled. Which dispels count is set just below."] = "Penalidades que podem ser dissipadas. Quais dissipações contam é definido logo abaixo."
L["Debuffs your current character can dispel."] = "Penalidades que seu personagem atual pode dissipar."
L["Debuffs:"] = "Penalidades:"
L["Debug"] = "Debug"
L["debug commands"] = "comandos de depuração"
L["Debug Console"] = "Console de depuração"
L["Debug console module not loaded."] = "Módulo do console de depuração não carregado."
L["Debug Log Export (Filtered)"] = "Exportação de registro de depuração (filtrado)"
L["Debug Log Export (part %d of %d)"] = "Exportação do registro de depuração (parte %d de %d)"
L["Debug logging"] = "Registro de depuração"
L["Debug logging %s"] = "Registro de depuração %s"
L["Debug mode %s"] = "Modo de depuração %s"
L["Debug Mode (print to chat)"] = "Modo de depuração (imprimir no chat)"
L["Decimal Places"] = "Casas decimais"
L["Declined Text"] = "Texto de recusado"
L["Deduplication"] = "Remoção de duplicatas"
L["Default"] = "Padrão"
L["Default (Slot Order)"] = "Padrão (ordem do espaço)"
L["Default Frame Level"] = "Nível de quadro padrão"
L["Default Frame Strata"] = "Camada de quadro padrão"
L["Default Icon Size"] = "Tamanho padrão do ícone"
L["Default Scale"] = "Escala padrão"
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "Bônus defensivos de outros jogadores, como Supressão de Dor ou Bênção do Sacrifício."
L["Defensive Filters"] = "Filtros defensivos"
L["Defensive Icon"] = "Ícone defensivo"
L["Defensive Icon Alpha"] = "Opacidade do ícone defensivo"
L["Defensive Icon Click-Through"] = "Clicar através do ícone defensivo"
L["Defensive Icon Tooltips"] = "Dicas do ícone defensivo"
L["Defensives"] = "Defensivos"
L["Defensives:"] = "Defensivos:"
L["Del"] = "Excluir"
L["Delete"] = "Excluir"
L["Delete Binding"] = "Excluir atalho"
L["Delete binding for %s?"] = "Excluir atalho para %s?"
L["Delete Current Profile"] = "Excluir perfil atual"
L["Delete Filter"] = "Excluir filtro"
L["Delete filter \"%s\"? It will also be removed from every profile that uses it."] = "Excluir o filtro \"%s\"? Ele também será removido de todos os perfis que o utilizam."
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[Excluir macro importada '%s'?

Quaisquer atalhos que usem esta macro serão removidos.

(A macro original do WoW não será afetada)]=]
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[Excluir macro importada '%s'?

Quaisquer atalhos que usem esta macro serão removidos.

(A macro original do WoW não será afetada)]=]
L["Delete Layout"] = "Excluir layout"
L["Delete layout \"%s\"?"] = "Excluir layout \"%s\"?"
L["Delete Macro"] = "Excluir macro"
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Excluir macro '%s'?

Quaisquer atalhos que usem esta macro serão removidos.]=]
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Excluir macro '%s'?

Quaisquer atalhos que usem esta macro serão removidos.]=]
L["Delete preset \"%s\"? Anything using it reverts to Default."] = "Excluir predefinição \"%s\"? Qualquer coisa que a utilize voltará para o Padrão."
L["Delete Profile"] = "Excluir perfil"
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Excluir o perfil '%s'?

Isso não pode ser desfeito.]=]
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Excluir o perfil '%s'?

Isso não pode ser desfeito.]=]
L["Delete Step"] = "Excluir etapa"
L["Delete Template"] = "Excluir modelo"
L["Delete template \"%s\"? Anything using it reverts to Default."] = "Excluir o modelo \"%s\"? Qualquer coisa que o utilize voltará para o Padrão."
L["Delete Text Element"] = "Excluir Elemento de Texto"
L["Delete this text element?"] = "Excluir este elemento de texto?"
L["Deleted Filter"] = "Filtro excluído"
L["Deleted profile: %s"] = "Perfil excluído: %s"
L["Demon Hunter"] = "Caçador de Demônios"
L["Desaturate When Missing"] = "Dessaturar quando ausente"
L["Description"] = "Descrição"
L["Description (optional)"] = "Descrição (opcional)"
L["Detailed"] = "Detalhado"
L["dev build"] = "build de desenvolvimento"
L["Dev tools (alpha/beta builds only)"] = "Ferramentas de desenvolvimento (somente builds alpha/beta)"
L["DF Chase"] = "Perseguição DF"
L["DF Dash"] = "Traço DF"
L["DF Flash"] = "Clarão DF"
L["DF Pixel"] = "Pixel DF"
L["DF Proc"] = "Proc DF"
L["DF Pulsate"] = "Pulsação DF"
L["DF Smooth"] = "Suave DF"
L["DF Stops"] = "Pontos DF"
L["Dialog"] = "Diálogo"
L["Different color in pandemic window"] = "Cor diferente na janela de pandemia"
L["Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."] = "Escurece o quadro sob o tingimento para que a cor de dissipação seja lida claramente sobre uma cor de classe vibrante ou uma barra de vida cheia de detalhes."
L["Direct API"] = "API Direta"
L["Direction"] = "Direção"
L["Disable"] = "Desativar"
L["Disable (set to false)"] = "Desativar (definir como falso)"
L["Disable Blizzard Party Frames"] = "Desativar quadros de grupo da Blizzard"
L["Disable Blizzard Raid Frames"] = "Desativar quadros de raide da Blizzard"
L["Disable Buffs"] = "Desativar bônus"
L["Disable in Combat"] = "Desativar em combate"
L["Disable in PvP"] = "Desativar em PvP"
L["Disable Only While Flying"] = "Desativar somente ao voar"
L["Disable only while flying"] = "Desativar somente ao voar"
L["Disable Overlay"] = "Desativar sobreposição"
L["Disable Test Mode"] = "Desativar modo de teste"
L["Disable this if you want to use the same profile"] = "Desative isso se quiser usar o mesmo perfil"
L["Disable While Mounted"] = "Desativar enquanto montado"
L["Disable while mounted/flying"] = "Desativar enquanto montado/voando"
L["Disabled"] = "Desativado"
L["disabled"] = "desativado"
L["Disabled — WoW API Change"] = "Desativado — Alteração na API do WoW"
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[Desativar ou ativar os quadros da Blizzard requer recarregar a interface para ter efeito total.

Recarregar agora?]=]
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[Desativar ou ativar os quadros da Blizzard requer recarregar a interface para ter efeito total.

Recarregar agora?]=]
L["Discovered"] = "Descoberto"
L["Disease"] = "Doença"
L["Dispel"] = "Dissipar"
L["Dispel Border Inset"] = "Recuo da borda de dissipação"
L["Dispel Detection"] = "Detecção de dissipação"
L["Dispel Overlay"] = "Sobreposição de dissipação"
L["Dispel Overlay Alpha"] = "Opacidade da Sobreposição de Dissipação"
L["Dispel overlay binds and colour resolution"] = "Vínculos da sobreposição de dissipação e resolução de cor"
L["Dispel Overlays"] = "Sobreposições de dissipação"
L["Dispel Symbol"] = "Símbolo de dissipação"
L["Dispel Text"] = "Texto de dissipação"
L["Dispel Type Colors"] = "Cores por tipo de dissipação"
L["Dispel Type Icon"] = "Ícone de tipo de dissipação"
L["Dispellable By Me"] = "Dissipável por mim"
L["Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."] = "Dissipável por Mim acende apenas as penalidades que sua especialização atual pode realmente remover. Tudo Dissipável acende todas as penalidades removíveis, incluindo aquelas que cabem a outra pessoa tratar."
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "Dissipável por mim: apenas penalidades que você pode dissipar. Tudo Dissipável: qualquer penalidade que possa ser dissipada."
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."] = "Dissipável por Mim: apenas penalidades que você pode dissipar. Tudo Dissipável: qualquer penalidade que possa ser dissipada. Qualquer Tipo de Dissipação: toda penalidade com um tipo de dissipação, mesmo as que não podem ser dissipadas."
L["Dispellable Debuffs"] = "Penalidades dissipáveis"
L["Display"] = "Exibir"
L["Display labels above or beside each raid group."] = "Exibe rótulos acima ou ao lado de cada grupo de raide."
L["Display Mode"] = "Modo de exibição"
L["DISPLAYS"] = "EXIBIÇÕES"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "Exibe recursos específicos de classe (Poder Sagrado, Chi, Pontos de Combo, Fragmentos de Alma, Cargas Arcanas, Essência) como pips coloridos no seu quadro do jogador."
L["DND"] = "NP"
L["Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."] = "NÃO funciona em fragmentos de Mítico+. Em combate, os resultados podem sofrer um pequeno atraso."
L["doesn't have a profile assigned."] = "não tem um perfil atribuído."
L["Done"] = "Concluído"
L["Don't show this warning again"] = "Não mostrar este aviso novamente"
L["Down"] = "Baixo"
L["DPS"] = "DPS"
L["DPS Icon Path"] = "Caminho do ícone de DPS"
L["Drag"] = "Arrastar"
L["Drag to move"] = "Arraste para mover"
L["Drag to reorder groups. Top = first."] = "Arraste para reordenar os grupos. Topo = primeiro."
L["Drag to reorder. Top = first."] = "Arraste para reordenar. Topo = primeiro."
L["Draw above frame border"] = "Desenhar acima da borda do quadro"
L["Drop on an anchor point to move %s"] = "Solte em um ponto de ancoragem para mover %s"
L["Drop on an anchor point to place %s"] = "Solte em um ponto de ancoragem para posicionar %s"
L["Druid"] = "Druida"
L["Dungeons"] = "Masmorras"
L["Duplicate"] = "Duplicar"
L["Duplicate Current"] = "Duplicar atual"
L["Duplicated profile '%s' to '%s'."] = "Perfil '%s' duplicado para '%s'."
L["Duration"] = "Duração"
L["Duration & stack display"] = "Exibição de duração e aplicações"
L["Duration Anchor"] = "Âncora da duração"
L["Duration Bar"] = "Barra de duração"
L["Duration Color"] = "Cor da duração"
L["Duration Font"] = "Fonte da duração"
L["Duration Format"] = "Formato de duração"
L["Duration in seconds for the Pull Timer quick action."] = "Duração em segundos para a ação rápida do Cronômetro de Pull."
L["Duration Offset X"] = "Deslocamento X da duração"
L["Duration Offset Y"] = "Deslocamento Y da duração"
L["Duration Outline"] = "Contorno da duração"
L["Duration Position"] = "Posição da duração"
L["Duration Scale"] = "Escala da duração"
L["Duration Text"] = "Texto da duração"
L["Duration Text Color"] = "Cor do texto da duração"
L["Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."] = "Cada exibição escolhe seus próprios filtros em sua própria página — a Barra de Bônus, o Ícone Defensivo e os grupos do Editor de Auras. Esta linha lista os que o utilizam agora, tanto em Grupo quanto em Raide."
L["Echo to Chat"] = "Repetir no chat"
L["Edge Glow (All Sides)"] = "Brilho na borda (todos os lados)"
L["Edit"] = "Editar"
L["Edit Binding"] = "Editar atalho"
L["Edit Copy"] = "Editar cópia"
L["Edit Layout"] = "Editar layout"
L["Edit Layout Range"] = "Editar intervalo do layout"
L["Edit Macro"] = "Editar macro"
L["Edit Settings"] = "Editar configurações"
L["Edit Steps"] = "Editar etapas"
L["Edit this filter"] = "Editar este filtro"
L["Editing"] = "Editando"
L["Editing built-in filter"] = "Editando filtro integrado"
L["Editing custom filter"] = "Editando filtro personalizado"
L["Editing:"] = "Editando:"
L["Editing: %s"] = "Editando: %s"
L["Edits apply there too."] = "As edições também se aplicam lá."
L["Effects"] = "Efeitos"
L["Ellipsis"] = "Reticências"
L["Ellipsis (...)"] = "Reticências (...)"
L["Empty import string"] = "String de importação vazia"
L["Enable"] = "Ativar"
L["Enable (set to true)"] = "Ativar (definir como verdadeiro)"
L["Enable AFK Icon"] = "Ativar ícone de Ausente"
L["Enable Alert When Expiring"] = "Ativar alerta ao expirar"
L["Enable Anyway"] = "Ativar mesmo assim"
L["Enable Aura Designer"] = "Ativar Editor de Auras"
L["Enable BG Carrier Icon"] = "Ativar ícone de portador de bandeira"
L["Enable Binding Tooltips"] = "Ativar dicas de atalhos"
L["Enable Boss Debuffs"] = "Ativar penalidades de chefe"
L["Enable Buff Tooltips"] = "Ativar dicas de bônus"
L["Enable Buff-Dropped Sound"] = "Ativar som de bônus perdido"
L["Enable Buffs"] = "Ativar bônus"
L["Enable Class Power Pips"] = "Ativar Pips de Poder da Classe"
L["Enable Combat Icon"] = "Ativar ícone de combate"
L["Enable Custom Sorting"] = "Ativar ordenação personalizada"
L["Enable Dead Fade"] = "Ativar desaparecimento ao morrer"
L["Enable Debuff Tooltips"] = "Ativar dicas de penalidades"
L["Enable Debug Logging"] = "Ativar registro de depuração"
L["Enable Defensive Icon"] = "Ativar ícone defensivo"
L["Enable Defensive Icon Tooltips"] = "Ativar dicas do ícone defensivo"
L["Enable Dispel Overlay"] = "Ativar sobreposição de dissipação"
L["Enable Duration Bar"] = "Ativar barra de duração"
L["Enable Element-Specific Alpha"] = "Ativar opacidade específica por elemento"
L["Enable Expiring"] = "Ativar expiração"
L["Enable Expiring Indicators"] = "Ativar indicadores de expiração"
L["Enable Frame Border Overlay"] = "Ativar sobreposição de borda do quadro"
L["Enable Frame Tooltips"] = "Ativar dicas do quadro"
L["Enable Group Labels"] = "Ativar rótulos de grupo"
L["Enable Heal Prediction"] = "Ativar previsão de cura"
L["Enable Health Threshold Fade"] = "Ativar desaparecimento por limite de vida"
L["Enable Leader Icon"] = "Ativar ícone de líder"
L["Enable Missing Buff Icon"] = "Ativar ícone de bônus ausente"
L["Enable Missing Trigger"] = "Ativar gatilho de ausência"
L["Enable Nicknames"] = "Ativar apelidos"
L["Enable Offscreen Nameplates"] = "Ativar placas de identificação fora da tela"
L["Enable Overlay"] = "Ativar sobreposição"
L["Enable Party Frames"] = "Ativar quadros de grupo"
L["Enable Permanent Mover"] = "Ativar movimentador permanente"
L["Enable Personal Targeted Spells"] = "Ativar Feitiços Alvo Pessoais"
L["Enable Pet Frames"] = "Ativar quadros de ajudantes"
L["Enable Phased Icon"] = "Ativar ícone de fase"
L["Enable Ping Icon"] = "Ativar ícone de ping"
L["Enable Raid Auto-Switching Layouts"] = "Ativar troca automática de layouts de raide"
L["Enable Raid Frames"] = "Ativar quadros de raide"
L["Enable Raid Role Icon"] = "Ativar ícone de função de raide"
L["Enable Raid Target Icon"] = "Ativar ícone de alvo de raide"
L["Enable Ready Check Icon"] = "Ativar ícone de verificação de prontidão"
L["Enable Resource Bar"] = "Ativar barra de recurso"
L["Enable Resurrection Icon"] = "Ativar ícone de ressurreição"
L["Enable Resurrection Icon Tooltips"] = "Ativar dicas do ícone de ressurreição"
L["Enable Sound Alert"] = "Ativar alerta sonoro"
L["Enable Spec Auto-Switch"] = "Ativar troca automática de especialização"
L["Enable Stack-Gained Sound"] = "Ativar som de aplicação ganha"
L["Enable Status Text"] = "Ativar texto de status"
L["Enable Summon Icon"] = "Ativar ícone de invocação"
L["Enable Target Marker Icon"] = "Ativar ícone de marcador de alvo"
L["Enable Targeted Spells"] = "Ativar Feitiços Alvo"
L["Enable Test Mode"] = "Ativar modo de teste"
L["Enable Text Designer"] = "Ativar Editor de Texto"
L["Enable the checkbox above to use"] = "Ative a caixa de seleção acima para usar"
L["Enable those only while reproducing a layout or sorting bug."] = "Ative isso apenas ao reproduzir um bug de layout ou ordenação."
L["Enable Vehicle Icon"] = "Ativar ícone de veículo"
L["enabled"] = "ativado"
L["Enabled"] = "Ativado"
L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "Os filtros ativados são combinados — bônus que correspondam a qualquer filtro selecionado serão exibidos."
L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "Os filtros ativados são combinados — penalidades que correspondam a qualquer filtro selecionado serão exibidas."
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[Ativado: jogadores organizados por grupos de raide (1-8).
Desativado: todos os jogadores em uma única grade plana.]=]
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[Ativado: jogadores organizados por grupos de raide (1-8).
Desativado: todos os jogadores em uma única grade plana.]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Ativar ou desativar um modo de quadro requer recarregar a interface para ter efeito.
 
Recarregar agora?]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Ativar ou desativar um modo de quadro requer recarregar a interface para ter efeito.
 
Recarregar agora?]=]
L["End"] = "Fim"
L["END"] = "FIM"
L["End (Right/Bottom)"] = "Fim (Direita/Inferior)"
L["End of Group"] = "Fim do grupo"
L["Ends with"] = "Termina com"
L["Ends with: matches any character whose name ends with this text."] = "Termina com: corresponde a qualquer personagem cujo nome termine com este texto."
L["Energy"] = "Energia"
L["Enter a layout name"] = "Digite um nome de layout"
L["Enter a profile name"] = "Digite um nome de perfil"
L["Enter a spell name above..."] = "Digite um nome de feitiço acima..."
L["Enter a valid spell ID."] = "Insira um ID de feitiço válido."
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "Digite qualquer ID de feitiço para verificação de alcance. Pressione Enter para aplicar. Deixe vazio para usar a seleção do menu suspenso."
L["Enter name for copy of '%s':"] = "Digite o nome para a cópia de '%s':"
L["Enter new name for '%s':"] = "Digite o novo nome para '%s':"
L["Enter new profile name:"] = "Digite o novo nome do perfil:"
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "Digite os caminhos de textura do WoW (as extensões de arquivo são removidas automaticamente). Deixe vazio para usar os Ícones DF como alternativa."
L["Equipment Slots"] = "Slots de equipamento"
L["Error: %s"] = "Erro: %s"
L["Errors Only"] = "Somente erros"
L["Evoker"] = "Conjurante"
L["Exact name"] = "Nome exato"
L["Exact: matches only this character. Add a realm as Name-Realm."] = "Exato: corresponde apenas a este personagem. Adicione um reino como Nome-Reino."
L["Exclamation Mark"] = "Ponto de exclamação"
L["Exclude Self"] = "Excluir a si mesmo"
L["Exit Editing"] = "Sair da edição"
L["Expand sections to toggle features. Click label text to jump to its settings page."] = "Expanda as seções para ativar ou desativar recursos. Clique no texto do rótulo para ir à sua página de configurações."
L["Expiration"] = "Expiração"
L["Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."] = "Expiração e Pandemia estão ambos definidos como Tingimento. Eles cobrem a mesma área, então apenas um será visível."
L["Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."] = "Expiração e Pandemia desenham uma borda neste recuo. Dê a um deles um Recuo diferente para exibir ambos ao mesmo tempo."
L["Expire Alert"] = "Alerta de expiração"
L["Expiring"] = "Expirando"
L["Expiring Alpha"] = "Opacidade ao expirar"
L["Expiring Alpha Override"] = "Substituição da opacidade ao expirar"
L["Expiring Animation"] = "Animação de expiração"
L["Expiring Animation Frequency"] = "Frequência da animação de expiração"
L["Expiring Border Alpha"] = "Opacidade da borda de expiração"
L["Expiring Border Color"] = "Cor da borda de expiração"
L["Expiring Border Inset"] = "Recuo da borda de expiração"
L["Expiring Border Thickness"] = "Espessura da borda de expiração"
L["Expiring Color"] = "Cor de expiração"
L["Expiring Color Override"] = "Substituição de cor de expiração"
L["Expiring Effects"] = "Efeitos de expiração"
L["Expiring Fill Color"] = "Cor de preenchimento de expiração"
L["Expiring Indicator"] = "Indicador de expiração"
L["Expiring indicator tracks the trigger with the least time remaining."] = "O indicador de expiração rastreia o gatilho com menos tempo restante."
L["Expiring indicator tracks the trigger with the most time remaining."] = "O indicador de expiração rastreia o gatilho com mais tempo restante."
L["Expiring Threshold (%)"] = "Limite de expiração (%)"
L["Expiring Threshold (seconds)"] = "Limite de expiração (segundos)"
L["Export"] = "Exportar"
L["Export Failed"] = "Falha na exportação"
L["Export failed. Please try again or check for errors."] = "Falha na exportação. Tente novamente ou verifique se há erros."
L["Export failed: %s"] = "Falha na exportação: %s"
L["Export Filter"] = "Exportar filtro"
L["Export for"] = "Exportar para"
L["Export Profile"] = "Exportar perfil"
L["Export Settings"] = "Exportar configurações"
L["Export Wizard"] = "Exportar assistente"
L["External"] = "Externo"
L["External API callback fires (OnFramesSorted, etc.)"] = "Disparos de retorno de chamada da API externa (OnFramesSorted, etc.)"
L["External Defensives"] = "Defesas Externas"
L["Externals First"] = "Externos primeiro"
L["Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."] = "Externos primeiro: defensivos conjurados neste jogador por outros aparecem primeiro, os próprios por último. Mais urgente: o que expira mais cedo aparece primeiro."
L["Faction"] = "Facção"
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "Desaparece quadros ou elementos quando a vida de uma unidade está acima do limite definido (ex: 100% ou 80%)."
L["Fade Out Duration"] = "Duração do desaparecimento"
L["Fading"] = "Desaparecimento"
L["Failed to decode import data"] = "Falha ao decodificar dados de importação"
L["Failed to install hook (already hooked or API not available)"] = "Falha ao instalar o hook (já conectado ou API indisponível)"
L["Favourite"] = "Favorito"
L["FD"] = "FM"
L["Fill Color"] = "Cor de preenchimento"
L["Fill Direction"] = "Direção de preenchimento"
L["Fill Pulsate"] = "Pulsar preenchimento"
L["Filter"] = "Filtro"
L["Filter Designer"] = "Editor de Filtros"
L["Filter Group"] = "Grupo de filtro"
L["Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."] = "Grupos de Filtro e Grupos de Penalidades. Seus ícones vêm de um filtro em vez de serem colocados um a um, então uma dica de ferramenta é a única forma de ver o que cada um representa."
L["Filter Name"] = "Nome do filtro"
L["Filter registry: custom filter import, scrub and reference rewrites"] = "Registro de filtros: importação de filtro personalizado, limpeza e reescrita de referências"
L["FILTERS"] = "FILTROS"
L["Finish"] = "Concluir"
L["First Party Frame"] = "Primeiro quadro de grupo"
L["First question"] = "Primeira pergunta"
L["First Raid Frame"] = "Primeiro quadro de raide"
L["First Unit"] = "Primeira unidade"
L["Fixed"] = "Fixo"
L["Fixed at 20 players (Mythic)"] = "Fixo em 20 jogadores (Mítico)"
L["Flash"] = "Clarão"
L["Flash Speed"] = "Velocidade do clarão"
L["Flat Grid Settings"] = "Configurações de grade plana"
L["Flat raid layout and sorting"] = "Layout e ordenação de raide plano"
L["Floating Bar"] = "Barra flutuante"
L["Floating Bar Anchor"] = "Âncora da barra flutuante"
L["Floating Bar Position"] = "Posição da barra flutuante"
L["Focus"] = "Concentração"
L["Focus → Mouseover → Target"] = "Foco → Passar o mouse → Alvo"
L["Follow"] = "Seguir"
L["Follows one of your filters"] = "Segue um dos seus filtros"
L["Font"] = "Fonte"
L["Font Outline"] = "Contorno da fonte"
L["Font Settings"] = "Configurações de fonte"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "Configurações de fonte para ícones exibidos como texto (Invocação, Ressurreição, Ausente, etc.)"
L["Font Size"] = "Tamanho da fonte"
L["Font sizes are not changed. Adjust sizes in each element's page."] = "Os tamanhos de fonte não são alterados. Ajuste os tamanhos na página de cada elemento."
L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "Fonte usada neste painel de configurações. Não afeta o texto dos quadros no jogo — use as páginas de Texto de Vida, Texto de Nome e Texto de Status para isso."
L["Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."] = "Fonte usada neste painel de configurações. Não afeta o texto dos quadros no jogo — use o Editor de Texto para isso."
L["for all your loadouts."] = "para todos os seus equipamentos."
L["For expiry colour, set the %s in Appearance."] = "Para a cor de expiração, defina %s em Aparência"
L["For expiry colour, set the %s in Texture & Colors."] = "Para a cor de expiração, defina %s em Textura e Cores."
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "Para itens/macros que precisam de @cursor, @mouseover, etc. Consome o atalho e impede o uso na barra de ação."
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "Para placas de identificação e unidades do mundo. %sNão funciona com atalhos da barra de ação.%s"
L["Format"] = "Formato"
L["Frame"] = "Quadro"
L["Frame Alpha"] = "Opacidade do quadro"
L["Frame Alpha (Above Threshold)"] = "Opacidade do quadro (acima do limite)"
L["Frame Alpha (Out of Range)"] = "Opacidade do quadro (fora de alcance)"
L["Frame Alpha (Out of Range, In Combat)"] = "Opacidade do quadro (Fora de alcance, em combate)"
L["Frame Alpha (Out of Range, Out of Combat)"] = "Opacidade do quadro (Fora de alcance, fora de combate)"
L["Frame Border Overlay"] = "Sobreposição da borda do quadro"
L["Frame Count"] = "Contagem de quadros"
L["Frame Display"] = "Exibição do quadro"
L["Frame Fade"] = "Desaparecimento do quadro"
L["Frame Growth"] = "Crescimento do quadro"
L["Frame Height"] = "Altura do quadro"
L["Frame Layout"] = "Layout do quadro"
L["Frame Level"] = "Nível do quadro"
L["Frame Level Offset"] = "Deslocamento do nível do quadro"
L["Frame Modes"] = "Modos de quadro"
L["Frame opacity when health is above the threshold."] = "Opacidade do quadro quando a vida estiver acima do limite."
L["Frame opacity while you are out of combat. The preview shows this value while you configure it."] = "Opacidade do quadro enquanto você está fora de combate. A pré-visualização mostra este valor enquanto você o configura."
L["Frame Padding"] = "Preenchimento do quadro"
L["FRAME PREVIEW"] = "PRÉ-VISUALIZAÇÃO DO QUADRO"
L["Frame Scale"] = "Escala do quadro"
L["Frame Size"] = "Tamanho do quadro"
L["Frame size, spacing, growth direction, container resize"] = "Tamanho do quadro, espaçamento, direção de crescimento, redimensionamento do contêiner"
L["Frame Spacing"] = "Espaçamento entre quadros"
L["Frame Strata"] = "Camada do quadro"
L["Frame Style"] = "Estilo do quadro"
L["Frame Tooltips"] = "Dicas do quadro"
L["Frame Type"] = "Tipo de quadro"
L["Frame Width"] = "Largura do quadro"
L["Frame-Level Effect"] = "Efeito de nível de quadro"
L["FRAME-LEVEL EFFECTS"] = "EFEITOS DE NÍVEL DE QUADRO"
L["Frames & Layout"] = "Quadros e Layout"
L["Frames centered on screen."] = "Quadros centralizados na tela."
L["Frames Grow From"] = "Quadros crescem a partir de"
L["Frames locked."] = "Quadros travados."
L["Frames unlocked. Drag to move, right-click to lock."] = "Quadros destravados. Arraste para mover, clique com o botão direito para travar."
L["Frames: %s"] = "Quadros: %s"
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[Addon FrameSort detectado. Ative para permitir que o FrameSort controle a ordenação dos quadros.

%sExperimental:%s Este recurso é novo e pode não funcionar perfeitamente em todos os cenários. Por favor, reporte quaisquer problemas.]=]
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[Addon FrameSort detectado. Ative para permitir que o FrameSort controle a ordenação dos quadros.

%sExperimental:%s Este recurso é novo e pode não funcionar perfeitamente em todos os cenários. Por favor, reporte quaisquer problemas.]=]
L["FrameSort addon integration"] = "Integração com o addon FrameSort"
L["FrameSort Integration"] = "Integração com FrameSort"
L["Friendly Boss NPCs"] = "PNJs de chefe amigáveis"
L["Friendly Only"] = "Somente amigáveis"
L["Friends"] = "Amigos"
L["From a Filter"] = "De um filtro"
L["From Center"] = "Do centro"
L["Full"] = "Completo"
L["Full customisation. Does not cover boss debuffs (private auras)."] = "Personalização total. Não cobre penalidades de chefe (auras privadas)."
L["Full Frame"] = "Quadro completo"
L["Fully Combat Safe: Frames will update normally during combat."] = "Totalmente seguro em combate: os quadros serão atualizados normalmente durante o combate."
L["Fury"] = "Fúria"
L["G1"] = "G1"
L["Gaining Aggro Text"] = "Texto ao ganhar agro"
L["Game Default"] = "Padrão do jogo"
L["Gap"] = "Espaçamento"
L["Gap between one column of groups and the column beside it."] = "Espaço entre uma coluna de grupos e a coluna ao lado."
L["Gap between one group and the next along the same row."] = "Espaço entre um grupo e o próximo ao longo da mesma linha."
L["Gap between one group and the next down the same column."] = "Espaço entre um grupo e o próximo ao longo da mesma coluna."
L["Gap between one row of groups and the row below it."] = "Espaço entre uma linha de grupos e a linha abaixo dela."
L["Gap Between Pips"] = "Espaçamento entre Pips"
L["General"] = "Geral"
L["General Import"] = "Importação geral"
L["General Imports"] = "Importações gerais"
L["Generate Export String"] = "Gerar cadeia de exportação"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "Possui sua própria sobreposição de borda independente. Várias bordas personalizadas podem ficar visíveis ao mesmo tempo."
L["Ghost"] = "Fantasma"
L["Give this aura its own border"] = "Dê a esta aura sua própria borda"
L["Global"] = "Global"
L["Global Defaults"] = "Padrões globais"
L["Global Font Settings"] = "Configurações globais de fonte"
L["Global Fonts"] = "Fontes globais"
L["Global Frame Fade"] = "Desaparecimento global do quadro"
L["Global Keybind:"] = "Atalho global:"
L["Global: "] = "Global: "
L["Glow"] = "Brilho"
L["Glow (ADD)"] = "Brilho (ADD)"
L["Glow Alpha"] = "Opacidade do brilho"
L["Glow Color"] = "Cor do brilho"
L["Glow Style"] = "Estilo do brilho"
L["Glyph"] = "Glifo"
L["Go Back"] = "Voltar"
L["Goes to: %s"] = "Vai para: %s"
L["Gradient"] = "Gradiente"
L["Gradient Color Alpha"] = "Opacidade da cor do gradiente"
L["Gradient Direction"] = "Direção do gradiente"
L["Gradient End Color"] = "Cor final do gradiente"
L["Gradient End Colour"] = "Cor final do gradiente"
L["Gradient Intensity"] = "Intensidade do gradiente"
L["Gradient Opacity"] = "Opacidade do gradiente"
L["Gradient Position"] = "Posição do gradiente"
L["Gradient Size"] = "Tamanho do gradiente"
L["Gradient Start Color"] = "Cor inicial do gradiente"
L["Gradient Start Colour"] = "Cor inicial do gradiente"
L["Gray"] = "Cinza"
L["Green"] = "Verde"
L["Grid"] = "Grade"
L["Grid Alignment"] = "Alinhamento da grade"
L["Grid Layout"] = "Layout em grade"
L["Grid Size"] = "Tamanho da grade"
L["Group"] = "Grupo"
L["Group %d"] = "Grupo %d"
L["Group %d Slot %d"] = "Grupo %d Slot %d"
L["Group %d Slot %d (header)"] = "Grupo %d Slot %d (cabeçalho)"
L["Group 1"] = "Grupo 1"
L["Group Alignment"] = "Alinhamento do grupo"
L["Group composition changes, throttling, sorting decisions"] = "Alterações de composição do grupo, limitação, decisões de ordenação"
L["Group Display Order"] = "Ordem de exibição do grupo"
L["Group Frames"] = "Quadros de grupo (raide)"
L["Group Labels"] = "Rótulos de grupo"
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[Os rótulos de grupo não estão disponíveis no layout de grade plana.

Ative 'Usar layout baseado em grupo' nas configurações do quadro
para usar rótulos de grupo.]=]
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[Os rótulos de grupo não estão disponíveis no layout de grade plana.

Ative 'Usar layout baseado em grupo' nas configurações do quadro
para usar rótulos de grupo.]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[Os rótulos de grupo só estão disponíveis para quadros de raide.

Mude para o modo Raide usando o alternador no topo
do painel de configurações para configurar rótulos de grupo.]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[Os rótulos de grupo só estão disponíveis para quadros de raide.

Mude para o modo Raide usando o alternador no topo
do painel de configurações para configurar rótulos de grupo.]=]
L["Group Layout Settings"] = "Configurações de layout de grupo"
L["GROUP NAME"] = "NOME DO GRUPO"
L["Group Number"] = "Número do grupo"
L["Group Position"] = "Posição do grupo"
L["Group Roster"] = "Equipe do grupo"
L["Group Settings"] = "Configurações do grupo"
L["Group Spacing"] = "Espaçamento entre grupos"
L["Group Visibility"] = "Visibilidade do grupo"
L["Group X Offset"] = "Deslocamento X do grupo"
L["Group Y Offset"] = "Deslocamento Y do grupo"
L["Groups"] = "Grupos"
L["Groups Anchor"] = "Ancoragem dos grupos"
L["Groups Before Wrap"] = "Grupos antes da quebra"
L["Groups Grow From"] = "Grupos crescem a partir de"
L["Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."] = "Grupos de penalidades escolhidos por categoria — chefe, controle de grupo, dissipável e assim por diante — em vez de um feitiço por vez."
L["Groups Per Column"] = "Grupos por coluna"
L["Groups Per Row"] = "Grupos por linha"
L["Grow"] = "Crescer"
L["GROWTH"] = "CRESCIMENTO"
L["Growth"] = "Crescimento"
L["Growth Direction"] = "Direção de crescimento"
L["GUI reset to default size, scale, and position."] = "Interface redefinida para o tamanho, escala e posição padrão."
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "Configuração guiada para definir quais bônus e penalidades aparecem nos seus quadros."
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "Configuração guiada da sobreposição de borda do quadro que destaca penalidades de chefes."
L["Guild"] = "Grêmio"
L["Handle Color"] = "Cor da alça"
L["Handle Height"] = "Altura da alça"
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "A alça fica invisível até que você passe o mouse sobre ela. Aparece e desaparece suavemente."
L["Handle Position"] = "Posição da alça"
L["Handle Width"] = "Largura da alça"
L["Harmful"] = "Prejudicial"
L["Has Aggro Text"] = "Texto com agro"
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[Ter vários addons de clique-conjuração
ativados pode causar conflitos e 
comportamento inesperado. 

%sUse por sua conta e risco!%s]=]
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[Ter vários addons de clique-conjuração
ativados pode causar conflitos e 
comportamento inesperado. 

%sUse por sua conta e risco!%s]=]
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = "Está com problemas com bônus ou penalidades? Execute o assistente de configuração para ajuda guiada."
L["Header show/hide and state-driver changes"] = "Exibição/ocultação de cabeçalho e alterações de controlador de estado"
L["Heal Absorb"] = "Absorção de cura"
L["Heal Absorb Amount"] = "Quantidade de absorção de cura"
L["Heal Prediction"] = "Previsão de cura"
L["Heal Prediction Color"] = "Cor da previsão de cura"
L["Healer"] = "Curador"
L["Healer Icon Path"] = "Caminho do ícone de curador"
L["Healers"] = "Curadores"
L["Healing"] = "Cura"
L["Health"] = "Vida"
L["Health Bar"] = "Barra de vida"
L["Health Bar Alpha"] = "Opacidade da barra de vida"
L["Health Bar Color"] = "Cor da Barra de Vida"
L["Health Bar Texture"] = "Textura da barra de vida"
L["Health bar value writes, including Reduced Max Health"] = "Gravações de valor da barra de vida, incluindo Vida Máxima Reduzida"
L["Health Deficit"] = "Déficit de vida"
L["Health Format"] = "Formato de vida"
L["Health Gradient"] = "Gradiente de vida"
L["Health Text"] = "Texto de vida"
L["Health Text Alpha"] = "Opacidade do texto de vida"
L["Health Text Anchor"] = "Âncora do texto de vida"
L["Health Text Color"] = "Cor do texto de vida"
L["Health Threshold (%)"] = "Limite de vida (%)"
L["Health Threshold Fading"] = "Desaparecimento por limite de vida"
L["Health X Offset"] = "Deslocamento X da vida"
L["Health Y Offset"] = "Deslocamento Y da vida"
L["Height"] = "Altura"
L["Height / Thickness"] = "Altura / Espessura"
L["Helpful"] = "Benéfico"
L["Here's what we'll set up:"] = "Aqui está o que vamos configurar:"
L["Hex"] = "Hex"
L["Hidden"] = "Oculto"
L["Hide % Symbol"] = "Ocultar símbolo %"
L["Hide Above (seconds)"] = "Ocultar acima de (segundos)"
L["Hide Above Threshold"] = "Ocultar acima do limite"
L["Hide Auras"] = "Ocultar auras"
L["Hide Blizzard Party Frames"] = "Ocultar quadros de grupo da Blizzard"
L["Hide Blizzard Player Frame"] = "Ocultar quadro do jogador da Blizzard"
L["Hide Blizzard Raid Frames"] = "Ocultar quadros de raide da Blizzard"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "Oculta os bônus da barra de bônus quando eles já estiverem sendo exibidos pela Barra Defensiva ou pelo Editor de Auras."
L["Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."] = "Oculta bônus cuja duração total seja maior que o limite - por exemplo, bônus de comida e poções de uma hora. Bônus sem duração (auras permanentes) também são ocultados enquanto isso estiver ativado."
L["Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."] = "Oculta bônus sem duração, como auras que duram até serem canceladas. Ocultar Bônus Longos também os oculta enquanto estiver ativado."
L["Hide Casts Targeting You"] = "Ocultar conjurações que miram em você"
L["Hide Cooldown Swipe"] = "Ocultar varredura de recarga"
L["Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."] = "Oculta penalidades cuja duração total seja maior que o limite. Penalidades sem duração (auras permanentes) também são ocultadas enquanto isso estiver ativado."
L["Hide Drag Overlay"] = "Ocultar sobreposição de arrastar"
L["Hide duplicate buffs"] = "Ocultar bônus duplicados"
L["Hide Duplicate Buffs"] = "Ocultar bônus duplicados"
L["Hide Duplicate Debuffs"] = "Ocultar penalidades duplicadas"
L["Hide Duration Above Threshold"] = "Ocultar duração acima do limite"
L["Hide Duration on Permanent Auras"] = "Ocultar duração em auras permanentes"
L["Hide from Main Frames"] = "Ocultar dos quadros principais"
L["Hide from Main Frames Tooltip"] = "Remove os membros fixados deste conjunto dos seus quadros de grupo/raide principais, para que apareçam apenas no conjunto fixado. Aplica-se fora de combate. Sua configuração de ordenação de quadros é preservada."
L["Hide Icon (Text Only)"] = "Ocultar ícone (somente texto)"
L["Hide in Combat"] = "Ocultar em combate"
L["Hide In Combat"] = "Ocultar em combate"
L["Hide Intro Flash"] = "Ocultar clarão de introdução"
L["Hide items when 0"] = "Ocultar itens quando 0"
L["Hide Legacy Text"] = "Ocultar texto legado"
L["Hide Long Buffs"] = "Ocultar bônus longos"
L["Hide Long Debuffs"] = "Ocultar penalidades longas"
L["Hide Longer Than (minutes)"] = "Ocultar mais longo que (minutos)"
L["Hide Mover"] = "Ocultar movimentador"
L["Hide on Tanks"] = "Ocultar em tanques"
L["Hide Out-of-Combat Casts"] = "Ocultar conjurações fora de combate"
L["Hide Permanent Auras"] = "Ocultar auras permanentes"
L["Hide raid buffs from buff bar"] = "Ocultar bônus de raide da barra de bônus"
L["Hide Raid Buffs from Buff Bar"] = "Ocultar bônus de raide da Barra de Bônus"
L["Hide Self from Party Frames"] = "Ocultar a si mesmo dos quadros de grupo"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "Oculta bônus e penalidades específicos dos seus quadros. Clique em um feitiço para alternar sua inclusão na lista negra. As auras na lista negra não aparecerão nas barras de bônus nem nos indicadores do Editor de Auras."
L["Hide Status Icons"] = "Ocultar ícones de status"
L["hide test frames"] = "ocultar quadros de teste"
L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Oculta o texto de nome/vida/status embutido nos quadros de unidade para que apenas os elementos do Editor de Texto sejam renderizados. Usado durante testes — desative para restaurar seus widgets de texto existentes."
L["Hide Tooltip on Mouseover"] = "Ocultar dica ao passar o mouse"
L["Hide when 0"] = "Ocultar quando 0"
L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Oculta e cancela o registro de todos os eventos nos quadros de grupo padrão da Blizzard para que não consumam desempenho."
L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Oculta e cancela o registro de todos os eventos nos quadros de raide padrão da Blizzard para que não consumam desempenho."
L["Hides Blizzard frames but keeps them active for aura filtering."] = "Oculta os quadros da Blizzard, mas os mantém ativos para a filtragem de auras."
L["Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."] = "Oculta bônus que já são exibidos em outro lugar — por um indicador do Editor de Auras, ou na Barra Defensiva — para que não apareçam duas vezes."
L["Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."] = "Oculta penalidades que um grupo do Editor de Auras já está exibindo, para que não apareçam duas vezes."
L["Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."] = "Oculta os feitiços ambientes que PNJs ociosos conjuram enquanto parados: conjurações sem alvo, de um inimigo que não está em combate. Conjurações direcionadas a você ou a um membro do grupo sempre aparecem, então a primeira conjuração de um pull nunca é ocultada."
L["Hides the default Blizzard player portrait and health bar."] = "Oculta o retrato e a barra de vida padrão do jogador da Blizzard."
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "Oculta a alça durante o combate. Se desativado, a alça muda de cor para indicar que está bloqueada."
L["High"] = "Alto"
L["High Health (100%)"] = "Vida alta (100%)"
L["High Threat (Yellow)"] = "Ameaça alta (Amarelo)"
L["Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."] = "Números mais altos são desenhados sobre os mais baixos. Todo Nível de Quadro no DandersFrames usa a mesma escala, contada a partir do quadro de unidade, então você pode compará-los diretamente."
L["Higher priority wins"] = "A prioridade mais alta prevalece"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "Valores mais altos renderizam a barra acima de outros elementos. A borda do quadro está no nível 10."
L["Highest Threat (Orange)"] = "Ameaça mais alta (Laranja)"
L["Highlight"] = "Destaque"
L["Highlight Color"] = "Cor de destaque"
L["Highlight Dispellable"] = "Destacar dissipável"
L["Highlight for User"] = "Destacar para o usuário"
L["Highlight for user to configure"] = "Destacar para o usuário configurar"
L["Highlight Important Debuffs"] = "Destacar penalidades importantes"
L["Highlight Important Spells"] = "Destacar Feitiços Importantes"
L["Highlight Settings"] = "Configurações de destaque"
L["Highlight Settings (comma-separated dbKeys)"] = "Configurações de destaque (dbKeys separadas por vírgula)"
L["Highlight Style"] = "Estilo de destaque"
L["Highlight the bar when the enemy is casting at you."] = "Destaca a barra quando o inimigo está conjurando em você."
L["Highlighted Units"] = "Unidades destacadas"
L["Highlights"] = "Destaques"
L["Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."] = "Destaca uma aura assim que você pode renová-la sem perder nenhum de seu tempo restante. O jogo decide quando isso ocorre, e varia por feitiço — auras que não podem ser renovadas nunca acendem."
L["Highlights each icon once the aura can be refreshed without losing time."] = "Destaca cada ícone assim que a aura pode ser renovada sem perder tempo."
L["Highlights: %s"] = "Destaques: %s"
L["Hold Alt"] = "Segurar Alt"
L["Hold Ctrl"] = "Segurar Ctrl"
L["Hold Shift"] = "Segurar Shift"
L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Baluarte Sagrado e Arma Sagrada compartilham a mesma assinatura de aura e não podem ser rastreadas separadamente. Ambos os bônus ativarão este único indicador."
L["Horizontal"] = "Horizontal"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "Âncoras horizontais posicionam os pips da esquerda para a direita. Âncoras esquerda/direita organizam os pips verticalmente ao longo da lateral do quadro."
L["Horizontal Spacing"] = "Espaçamento horizontal"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "Horizontal: os jogadores se empilham verticalmente, os grupos crescem da esquerda para a direita."
L["Hostile Only"] = "Somente hostis"
L["Hover Applies To"] = "Aplicar ao passar o mouse a"
L["Hover Highlight"] = "Destaque ao passar o mouse"
L["Hover Settings"] = "Configurações ao passar o mouse"
L["Hovered Frame Only"] = "Somente o quadro sob o mouse"
L["How far inside the frame edge the dispel border sits. Negative values push it outward, ringing the frame rather than hugging it."] = "A que distância dentro da borda do quadro a borda de dissipação fica. Valores negativos a empurram para fora, contornando o quadro em vez de abraçá-lo."
L["How far inside the frame edge the highlight sits. Negative values push it outward, so it rings the frame instead of hugging it — useful when the highlight would otherwise sit under auras or text."] = "A que distância dentro da borda do quadro o destaque fica. Valores negativos o empurram para fora, fazendo-o contornar o quadro em vez de abraçá-lo — útil quando o destaque, do contrário, ficaria sob auras ou texto."
L["How far inside the icon edge the highlight sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "A que distância dentro da borda do ícone o destaque fica. Valores negativos o empurram para fora, fazendo-o contornar o ícone em vez de ficar sobre ele."
L["How far inside the icon edge the reveal sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "A que distância dentro da borda do ícone a revelação fica. Valores negativos a empurram para fora, fazendo-a contornar o ícone em vez de ficar sobre ele."
L["How far the dispel-type ring sits inside the icon edge. Negative values push it outward into a halo around the icon instead."] = "A que distância dentro da borda do ícone o anel de tipo de dissipação fica. Valores negativos o empurram para fora, formando um halo ao redor do ícone."
L["How far the effect runs along each edge from the corner before stopping. Small values leave four short brackets instead of a full outline."] = "Até onde o efeito percorre cada borda a partir do canto antes de parar. Valores pequenos deixam quatro pequenos colchetes em vez de um contorno completo."
L["How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."] = "A velocidade com que o efeito é executado. No Traço DF, é a rapidez com que os traços percorrem a borda, e 0 os mantém parados. Nos outros, é a taxa de pulsação, onde 0 significa a velocidade padrão do próprio efeito."
L["How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."] = "O quão espesso é o efeito em movimento. Independente da Espessura da Borda — a animação é desenhada em sua própria camada, então pode ser mais espessa ou mais fina que a borda por baixo."
L["How it works"] = "Como funciona"
L["How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."] = "O comprimento de cada segmento em movimento. Valores curtos parecem faíscas rápidas, valores longos parecem uma cauda ampla."
L["How many groups sit in a column before a new column starts. At 8, every group shares one column."] = "Quantos grupos ficam em uma coluna antes que uma nova coluna comece. Em 8, todos os grupos compartilham uma coluna."
L["How many groups sit on a row before a new row starts. At 8, every group shares one row."] = "Quantos grupos ficam em uma linha antes que uma nova linha comece. Em 8, todos os grupos compartilham uma linha."
L["How many separate lights travel around the border. More reads as busier and costs a little more to draw."] = "Quantas luzes separadas percorrem a borda. Mais luzes parecem mais movimentadas e custam um pouco mais para desenhar."
L["How much larger an important debuff renders. 1.00 keeps it the same size as the rest of the row."] = "O quanto maior uma penalidade importante é renderizada. 1.00 a mantém do mesmo tamanho que o resto da fileira."
L["How often aura countdown text refreshes. Smooth updates ten times a second, Performance once a second. Normal keeps the standard rate."] = "Com que frequência o texto de contagem regressiva da aura é atualizado. Suave atualiza dez vezes por segundo, Desempenho uma vez por segundo. Normal mantém a taxa padrão."
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "Com que frequência verificar o alcance (segundos). Menor = mais responsivo, porém maior uso de CPU. Padrão: 0.5s"
L["How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."] = "Como a cor da borda se mistura com o que está atrás dela. Mesclar é o normal. Adicionar clareia e é o que faz uma cor brilhar. Modular escurece. Desativar ignora completamente a opacidade e desenha a cor de forma plana."
L["How the Filter Designer works"] = "Como o Editor de Filtros funciona"
L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."] = "Como o texto se posiciona dentro de sua própria caixa, depois que a Âncora decide onde essa caixa fica. Só é visível em textos largos o suficiente para ter folga — a Âncora é o que o move ao redor do elemento."
L["How this renders"] = "Como isso é renderizado"
L["How this works"] = "Como isso funciona"
L["How would you like to configure the filters?"] = "Como você gostaria de configurar os filtros?"
L["HP"] = "PV"
L["HP Deficit"] = "Déficit de PV"
L["HP Percent"] = "Porcentagem de PV"
L["Hunter"] = "Caçador"
L["Hybrid"] = "Híbrido"
L["Hybrid Mode"] = "Modo híbrido"
L["I understand, enable it"] = "Eu entendo, ativar"
L["I, II, III..."] = "I, II, III..."
L["Icon"] = "Ícone"
L["Icon Effects"] = "Efeitos de ícone"
L["Icon Height"] = "Altura do ícone"
L["Icon Offset X"] = "Deslocamento X do ícone"
L["Icon Offset Y"] = "Deslocamento Y do ícone"
L["Icon Opacity"] = "Opacidade do ícone"
L["Icon Position"] = "Posição do ícone"
L["Icon Ratio"] = "Proporção do ícone"
L["Icon Size"] = "Tamanho do ícone"
L["Icon size, scale & border"] = "Tamanho, escala e borda do ícone"
L["Icon Spacing"] = "Espaçamento de ícones"
L["Icon Style"] = "Estilo de ícone"
L["Icon Text Settings"] = "Configurações de texto do ícone"
L["Icon Width"] = "Largura do ícone"
L["Icons"] = "Ícones"
L["Icons Alpha"] = "Opacidade dos ícones"
L["Icons and squares you placed yourself. You already chose these, so tooltips add less here."] = "Ícones e quadrados que você mesmo colocou. Você já os escolheu, então as dicas de ferramentas acrescentam menos aqui."
L["Icons Per Row"] = "Ícones por linha"
L["Identity & Roster"] = "Identidade e lista"
L["Identity gate: park/hide verdicts with reasons, latches, recovery"] = "Portão de identidade: veredictos de estacionar/ocultar com motivos, travas, recuperação"
L["Ignore"] = "Ignorar"
L["Ignore Full Health Fade"] = "Ignorar desaparecimento com vida cheia"
L["Import"] = "Importar"
L["Import All"] = "Importar tudo"
L["Import All (%d)"] = "Importar tudo (%d)"
L["Import as Copy"] = "Importar como cópia"
L["Import Buffs Tab Defaults"] = "Importar padrões da aba de bônus"
L["Import cancelled"] = "Importação cancelada"
L["Import Click Casting Profile"] = "Importar perfil de clique-conjuração"
L["Import Current Text Settings"] = "Importar configurações de texto atuais"
L["Import failed"] = "Falha na importação"
L["Import failed. Please try again or check for errors."] = "Falha na importação. Tente novamente ou verifique se há erros."
L["Import failed: %s"] = "Falha na importação: %s"
L["Import Filter"] = "Importar filtro"
L["Import for"] = "Importar para"
L["Import from Buffs Tab"] = "Importar da aba de bônus"
L["Import Profile"] = "Importar perfil"
L["Import Selected"] = "Importar selecionados"
L["Import Settings"] = "Importar configurações"
L[ [=[Import settings into current profile?

]=] ] = [=[Importar configurações para o perfil atual?

]=]
L[ [=[Import settings into current profile?

]=] ] = [=[Importar configurações para o perfil atual?

]=]
L["Import String"] = "Importar cadeia de texto"
L["Import Wizard"] = "Importar assistente"
L["Import WoW Macros"] = "Importar macros do WoW"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "Importe suas configurações existentes da aba de bônus como padrões para todas as auras. As configurações compatíveis serão aplicadas automaticamente."
L["Import/Export"] = "Importar/Exportar"
L["Important Debuffs"] = "Penalidades importantes"
L["Important Spells"] = "Feitiços Importantes"
L["Important Spells Only"] = "Somente Feitiços Importantes"
L["Imported %d macro(s). "] = "%d macro(s) importada(s). "
L["Imported Profile"] = "Perfil importado"
L["Imported profile: %s"] = "Perfil importado: %s"
L["Imported!"] = "Importado!"
L["Improvements"] = "Melhorias"
L["In Any Buff"] = "Em Qualquer Bônus"
L["In Combat Frame Fade"] = "Desaparecimento do quadro em combate"
L["In Combat Only"] = "Somente em combate"
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "No modo Direto, todos os defensivos grandes e externos ativos são exibidos por unidade (não apenas um). Ajuste a contagem máxima e o layout na página do Ícone Defensivo."
L["in Hybrid or Blizzard mode."] = "no modo Híbrido ou Blizzard."
L["In My Buffs"] = "Em Meus Bônus"
L["In Range Text"] = "Texto dentro do alcance"
L["In Text mode the timer joins the status text and uses its font, colour and position."] = "No modo Texto, o cronômetro se junta ao texto de status e usa sua fonte, cor e posição."
L["Incoming Heal"] = "Cura recebida"
L["Incoming Heal From Me Only"] = "Cura recebida apenas de mim"
L["Incompatible Bindings"] = "Atalhos incompatíveis"
L["Indicator Info"] = "Informações do indicador"
L["Indicators"] = "Indicadores"
L["Indicators & Icons"] = "Indicadores e ícones"
L["INFERRED TRACKING"] = "RASTREAMENTO INFERIDO"
L["Info (All)"] = "Informação (Tudo)"
L["Inherit"] = "Herdar"
L["Inherit (Frame)"] = "Herdar (quadro)"
L["Inherit (Global)"] = "Herdar (Global)"
L["Inherited value: %s"] = "Valor herdado: %s"
L["In-Range / OOR Text"] = "Texto dentro/fora do alcance"
L["Insanity"] = "Insanidade"
L["Inset"] = "Recuo"
L["Inside (Bottom)"] = "Dentro (Inferior)"
L["Inside (Top)"] = "Dentro (Superior)"
L["Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."] = "Dentro de masmorras, raides, arenas e campos de batalha, os quadros mantêm a opacidade de combate durante toda a visita — sem desaparecer entre os pulls."
L["Instanced / PvP"] = "Instanciado / JcJ"
L["Instanced/PvP"] = "Instanciado / JcJ"
L["instead of Command for left click modifiers."] = "em vez de Command para modificadores de clique esquerdo."
L["Integration"] = "Integração"
L["Integration (advanced):"] = "Integração (avançado):"
L["Integrations"] = "Integrações"
L["Interrupt Settings"] = "Configurações de interrupção"
L["Interrupt Text"] = "Texto de interrupção"
L["Interrupt Text Position"] = "Posição do texto de interrupção"
L["Interrupted Flash Duration"] = "Duração do clarão de interrupção"
L["Interrupted Visual"] = "Visual de interrupção"
L["Interrupted: %s"] = "Interrompido: %s"
L["Interruptible Color"] = "Cor de interrompível"
L["Interruptible First"] = "Interrompível primeiro"
L["Invalid format (expected !DFC1! or DF01: header)"] = "Formato inválido (esperado cabeçalho !DFC1! ou DF01:)"
L["Invalid profile data"] = "Dados de perfil inválidos"
L["is already bound to:"] = "já está vinculado a:"
L["is secret-tracked"] = "é rastreado como secreto"
L["item"] = "item"
L["Item already in list"] = "Item já está na lista"
L["items"] = "itens"
L["Items"] = "Itens"
L["Join a raid group (2-5 players works best)"] = "Entre em um grupo de raide (2-5 jogadores funciona melhor)"
L["Join the DandersFrames Discord"] = "Entre no Discord do DandersFrames"
L["Just Reload"] = "Apenas recarregar"
L["Justify H"] = "Justificar H"
L["Justify V"] = "Justificar V"
L["Keep Buffs"] = "Manter bônus"
L["Keep important debuffs"] = "Manter penalidades importantes"
L["Keep when offline/left"] = "Manter quando desconectado/saiu"
L["Keep when offline/left Tooltip"] = "Manter quando desconectado/saiu"
L["Keeps the resource bar exactly as long as the health bar, following the frame when it resizes. The matched size slider greys out while this is on; Thickness stays yours. Because the bar is pinned by its ends, the Anchor only takes effect along the other axis."] = "Mantém a barra de recurso exatamente do mesmo comprimento que a barra de vida, acompanhando o quadro quando ele é redimensionado. O controle deslizante de tamanho correspondente fica acinzentado enquanto isso estiver ativado; a Espessura continua sendo sua. Como a barra é fixada por suas extremidades, a Âncora só tem efeito ao longo do outro eixo."
L["Keeps the resource bar the same width as the health bar it sits under, so it stays lined up when you resize the frame. The Width slider below greys out while this is on."] = "Mantém a barra de recurso com a mesma largura da barra de vida sob a qual ela fica, para que permaneça alinhada quando você redimensionar o quadro. O controle deslizante de Largura abaixo fica acinzentado enquanto isso estiver ativado."
L["Keeps the wash inside the filled part of the health bar, so it shrinks as the unit takes damage instead of covering the empty section too."] = "Mantém o tingimento dentro da parte preenchida da barra de vida, para que diminua conforme a unidade sofre dano em vez de também cobrir a seção vazia."
L["Key Already Bound"] = "Tecla já vinculada"
L["Key Used Elsewhere"] = "Tecla usada em outro lugar"
L["Label (optional)"] = "Rótulo (opcional)"
L["Label Color"] = "Cor do rótulo"
L["Label Format"] = "Formato do rótulo"
L["Label Name"] = "Nome do rótulo"
L["Label Position"] = "Posição do rótulo"
L["Label:"] = "Rótulo:"
L["Language"] = "Idioma"
L["Last Party Frame"] = "Último quadro de grupo"
L["Last Raid Frame"] = "Último quadro de raide"
L["Last Unit"] = "Última unidade"
L["Later"] = "Mais tarde"
L["Layout"] = "Layout"
L["Layout (Direct Mode)"] = "Layout (modo Direto)"
L["Layout Direction"] = "Direção do layout"
L["Layout Group"] = "Grupo de layout"
L["Layout Groups"] = "Grupos de layout"
L["LAYOUT GROUPS"] = "GRUPOS DE LAYOUT"
L["Layout Mode"] = "Modo de layout"
L["Layout Name"] = "Nome do layout"
L["Layout:"] = "Layout:"
L["Leader Icon"] = "Ícone de líder"
L["Left"] = "Esquerda"
L["Left Click"] = "Clique esquerdo"
L["Left Edge"] = "Borda esquerda"
L["Left of Health Bar"] = "Esquerda da barra de vida"
L["Left of Owner"] = "Esquerda do dono"
L["Left of Party"] = "Esquerda do Grupo"
L["Left of Raid"] = "Esquerda da Raide"
L["Left to Right"] = "Esquerda para direita"
L["Left-click to add/edit binding"] = "Clique esquerdo para adicionar/editar atalho"
L["Left-click to select"] = "Clique com o botão esquerdo para selecionar"
L["Left-Click:"] = "Clique esquerdo:"
L["Left-click: Bind"] = "Clique esquerdo: Vincular"
L["Let Masque Control Aura Borders"] = "Deixar o Masque controlar as bordas das auras"
L["Let me configure it myself"] = "Deixe-me configurar eu mesmo"
L["Level"] = "Nível"
L["Limited Options"] = "Opções limitadas"
L["Line"] = "Linha"
L["Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."] = "Linhas abaixo deste nível não são registradas de forma alguma, então aumentá-lo mantém uma captura longa legível e evita que ruído descarte a parte de que você precisa. Diminuí-lo novamente só afeta o que é registrado a partir daquele ponto."
L["Link: %s"] = "Vínculo: %s"
L["LINKED FILTERS"] = "FILTROS VINCULADOS"
L["Linked Settings"] = "Configurações vinculadas"
L["List"] = "Lista"
L["list debug commands (on/off toggles debug logging)"] = "listar comandos de depuração (on/off alterna o registro de depuração)"
L["Live Log"] = "Registro ao vivo"
L["Live Testing"] = "Teste ao vivo"
L["Loading..."] = "Carregando..."
L["LOADOUT ASSIGNMENTS"] = "ATRIBUIÇÕES DE EQUIPAMENTOS"
L["Loadout expects: %s"] = "Equipamento esperado: %s"
L["Lock"] = "Travar"
L["Lock Frames"] = "Travar quadros"
L["Lock Position"] = "Travar posição"
L["lock/unlock party frames"] = "bloquear/desbloquear quadros de grupo"
L["lock/unlock raid frames"] = "bloquear/desbloquear quadros de raide"
L["Locked by Auto Layout"] = "Bloqueado pelo Layout Automático"
L["Log entries: %d"] = "Entradas de registro: %d"
L["Log Viewer"] = "Visualizador de registro"
L["Logged Categories"] = "Categorias registradas"
L["Look"] = "Aparência"
L["Loop Interval (sec)"] = "Intervalo de repetição (seg)"
L["Low"] = "Baixo"
L["Low Health (0%)"] = "Vida baixa (0%)"
L["Lua script errors and pcall failures"] = "Erros de script Lua e falhas de pcall"
L["Lunar Power"] = "Poder Astral"
L["Mac Limitation"] = "Limitação do Mac"
L["Macro Options:"] = "Opções de macro:"
L["Macro text exceeds 255 characters"] = "O texto da macro excede 255 caracteres"
L["Macro Text:"] = "Texto da macro:"
L["Macro: "] = "Macro: "
L["Macros"] = "Macros"
L["Maelstrom"] = "Voragem"
L["Mage"] = "Mago"
L["Magic"] = "Magia"
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "Recargas defensivas importantes, como Escudo Divino, Bloco de Gelo ou Pele de Árvore."
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "Torna os ícones transparentes a cliques para addons externos de clique-conjuração. Não é necessário para a funcionalidade de clique-conjuração integrada do DF."
L["Makes boss, role and priority debuffs stand out in the normal debuff row."] = "Faz com que penalidades de chefe, função e prioridade se destaquem na fileira normal de penalidades."
L["Makes this binding work everywhere, consuming the keybind."] = "Faz com que este atalho funcione em qualquer lugar, consumindo a tecla de atalho."
L["Mana"] = "Mana"
L["Manage"] = "Gerenciar"
L["Manage Filters"] = "Gerenciar filtros"
L["Manage Profiles"] = "Gerenciar perfis"
L["Marching Ants"] = "Formigas em marcha"
L["Mark nicknames"] = "Marcar apelidos"
L["Mark of the Wild (Druid)"] = "Marca do Indomado (Druida)"
L["Marker"] = "Marcador"
L["Marker Color"] = "Cor do marcador"
L["Marker Corner"] = "Canto do marcador"
L["Marker Offset X"] = "Deslocamento X do marcador"
L["Marker Offset Y"] = "Deslocamento Y do marcador"
L["Marker Size"] = "Tamanho do marcador"
L["Marker style"] = "Estilo de marcador"
L["Marker Symbol Color"] = "Cor do símbolo do marcador"
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[O addon Masque não está instalado.

O Masque permite personalizar ícones de bônus/penalidades com texturas personalizadas. Instale o Masque pelo CurseForge para ativar.]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[O addon Masque não está instalado.

O Masque permite personalizar ícones de bônus/penalidades com texturas personalizadas. Instale o Masque pelo CurseForge para ativar.]=]
L["Masque Integration"] = "Integração com Masque"
L["Master"] = "Geral"
L["Match"] = "Correspondência"
L["Match ALL groups"] = "Corresponder a TODOS os grupos"
L["Match ANY group"] = "Corresponder a QUALQUER grupo"
L["Match Frame Height"] = "Igualar altura do quadro"
L["Match Frame Width"] = "Igualar largura do quadro"
L["Match Health Bar Height"] = "Igualar altura da barra de vida"
L["Match Health Bar Width"] = "Igualar largura da barra de vida"
L["Match Health Bar Width/Height"] = "Igualar largura/altura da barra de vida"
L["Match Icon Size"] = "Corresponder ao tamanho do ícone"
L["Match Owner Height"] = "Igualar altura do dono"
L["Match Owner Width"] = "Igualar largura do dono"
L["Matched (not applied)"] = "Correspondido (não aplicado)"
L["Material Icons Preview"] = "Pré-visualização de ícones do Material"
L["Max Bars"] = "Máximo de barras"
L["Max Buffs"] = "Máximo de bônus"
L["Max Debuffs"] = "Máximo de penalidades"
L["Max Health"] = "Vida máxima"
L["Max HP"] = "PV máximo"
L["Max HP Reduction %"] = "% de redução de PV máximo"
L["Max Icons"] = "Máximo de ícones"
L["Max Length (0=off)"] = "Comprimento máximo (0=desativado)"
L["Max Log Entries"] = "Máximo de entradas de registro"
L["Max Name Length"] = "Comprimento máximo do nome"
L["Max Slots"] = "Máximo de slots"
L["Max Text Width"] = "Largura máxima do texto"
L["Maximum saved colors reached (%d)"] = "Número máximo de cores salvas atingido (%d)"
L["Medium"] = "Média"
L["Medium Health (50%)"] = "Vida média (50%)"
L["Melee DPS"] = "DPS corpo a corpo"
L["Members"] = "Membros"
L["MEMBERS"] = "INTEGRANTES"
L["Menu"] = "Menu"
L["Middle"] = "Meio"
L["Middle Click"] = "Clique do meio"
L["Min Stacks to Show"] = "Mínimo de aplicações para exibir"
L["Minimal"] = "Mínimo"
L["Minimap"] = "Minimapa"
L["Minimum Log Level"] = "Nível mínimo de registro"
L["Missing Buff"] = "Bônus ausente"
L["Missing Buff Alpha"] = "Opacidade do bônus ausente"
L["Missing Buffs"] = "Bônus ausentes"
L["Missing Health"] = "Vida ausente"
L["Missing Health Alpha"] = "Opacidade da vida ausente"
L["Missing Health Color"] = "Cor de vida ausente"
L["Missing Health Only"] = "Somente vida ausente"
L["Missing Health Texture"] = "Textura de vida ausente"
L["Missing Trigger"] = "Gatilho de ausência"
L["Mod"] = "Mod"
L["Mode"] = "Modo"
L["Modified"] = "Modificado"
L["Modulate"] = "Modular"
L["Monk"] = "Monge"
L["Monochrome"] = "Monocromático"
L["Monochrome Outline"] = "Contorno monocromático"
L["Monochrome Thick Outline"] = "Contorno monocromático espesso"
L["Most Urgent"] = "Mais urgente"
L["Mouse 4"] = "Mouse 4"
L["Mouse 5"] = "Mouse 5"
L["Mouse 6"] = "Mouse 6"
L["Mouse 7"] = "Mouse 7"
L["Mouse 8"] = "Mouse 8"
L["Mouseover"] = "Passar o mouse"
L["Mouseover → Target (Harmful)"] = "Passar o mouse → Alvo (Prejudicial)"
L["Mouseover → Target (Helpful)"] = "Passar o mouse → Alvo (Benéfico)"
L["Mouseover → Target → Self (Helpful)"] = "Passar o mouse → Alvo → Eu mesmo (Benéfico)"
L["Mouseover Only (Helpful)"] = "Somente passar o mouse (Benéfico)"
L["Movement"] = "Movimento"
L["Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."] = "Move o efeito para dentro ou para fora da borda, independentemente da borda. Empurre-o para fora para que o brilho ultrapasse o quadro."
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "Move o brilho para o lado oposto (lado sem vida em vez do lado de vida máxima)."
L["Multi Select"] = "Seleção múltipla"
L["Multiple bindings on the same key may not work as expected. Save anyway?"] = "Vários atalhos na mesma tecla podem não funcionar como esperado. Salvar mesmo assim?"
L["Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Vários efeitos colorem o plano de fundo. O bônus ativo é exibido; se vários estiverem ativos ao mesmo tempo, o de maior prioridade é desenhado por cima e os tingimentos translúcidos se mesclam."
L["Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Vários efeitos colorem a barra de vida. O bônus ativo é exibido; se vários estiverem ativos ao mesmo tempo, o de maior prioridade é desenhado por cima e os tingimentos translúcidos se mesclam."
L["Music"] = "Música"
L["My added"] = "Meus adicionados"
L["My Auras First"] = "Minhas auras primeiro"
L["My Buffs"] = "Meus bônus"
L["My Group First"] = "Meu grupo primeiro"
L["My Heals"] = "Minhas curas"
L["My Heals Color"] = "Cor das minhas curas"
L["My Party Frame"] = "Meu quadro de grupo"
L["My Raid Frame"] = "Meu quadro de raide"
L["My Wizards"] = "Meus assistentes"
L["Mythic"] = "Mítico"
L["Mythic has fixed range"] = "Mítico tem intervalo fixo"
L["Name"] = "Nome"
L["Name Alpha"] = "Opacidade do nome"
L["Name already exists"] = "O nome já existe"
L["Name Anchor"] = "Âncora do nome"
L["Name Color"] = "Cor do nome"
L["Name Precedence"] = "Precedência de nome"
L["Name precedence"] = "Precedência de nome"
L["Name Text"] = "Texto do nome"
L["Name Text Alpha"] = "Opacidade do texto do nome"
L["Name Text Color"] = "Cor do texto do nome"
L["Name the duplicated filter:"] = "Nomeie o filtro duplicado:"
L["Name the duplicated preset:"] = "Nomeie a predefinição duplicada:"
L["Name the duplicated template:"] = "Nomeie o modelo duplicado:"
L["Name the new filter:"] = "Nomeie o novo filtro:"
L["Name the new preset:"] = "Nomeie a nova predefinição:"
L["Name the new template:"] = "Nomeie o novo modelo:"
L["Name X Offset"] = "Deslocamento X do nome"
L["Name Y Offset"] = "Deslocamento Y do nome"
L["Name:"] = "Nome:"
L["Names on frames decided by"] = "Nomes nos quadros decididos por"
L["Need support? Join our Discord"] = "Precisa de suporte? Entre no nosso Discord"
L["Needs re-link"] = "Precisa reconectar"
L["Needs the current game build — these sound triggers aren't available on this client yet."] = "Requer a build atual do jogo — esses gatilhos de som ainda não estão disponíveis neste cliente."
L["Never"] = "Nunca"
L["New"] = "Novo"
L["New Binding"] = "Novo atalho"
L["New Feature"] = "Novo recurso"
L["New Feature: Frame Border Overlay"] = "Novo recurso: Sobreposição de borda do quadro"
L["New Features"] = "Novos recursos"
L["New Option"] = "Nova opção"
L["New Profile"] = "Novo perfil"
L["New question"] = "Nova pergunta"
L["Newest First"] = "Mais recentes primeiro"
L["Next"] = "Próximo"
L["Next Part"] = "Próxima parte"
L["Nickname"] = "Apelido"
L["Nickname Settings"] = "Configurações de apelido"
L["Nicknames"] = "Apelidos"
L["Nicknames are account-wide — shared across every character and profile, on both Party and Raid."] = "Os apelidos são válidos para toda a conta — compartilhados entre todos os personagens e perfis, tanto em Grupo quanto em Raide."
L["No"] = "Não"
L["No %s effects configured."] = "Nenhum efeito de %s configurado."
L["No action selected"] = "Nenhuma ação selecionada"
L["No auto-profile is currently active or being edited."] = "Nenhum perfil automático está atualmente ativo ou sendo editado."
L["No B.net friends found."] = "Nenhum amigo do B.net encontrado."
L["No bindings to clear."] = "Nenhum atalho para limpar."
L["No Boss Debuffs"] = "Sem penalidades de chefe"
L["no branch"] = "sem ramo"
L["No built-in wizards available yet. Check back after updates!"] = "Ainda não há assistentes integrados disponíveis. Volte depois das atualizações!"
L["No categories selected"] = "Nenhuma categoria selecionada"
L["No changelog available."] = "Nenhum registro de alterações disponível."
L["No characters found."] = "Nenhum personagem encontrado."
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "Ainda não há assistentes personalizados. Clique em '+ Novo Assistente' para criar um!"
L["No data to export"] = "Nenhum dado para exportar"
L["No default profile set"] = "Nenhum perfil padrão definido"
L["No dispel overlay is displayed."] = "Nenhuma sobreposição de dissipação é exibida."
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[Nenhum efeito configurado ainda.
Clique em '+ Adicionar Indicador' para começar.]=]
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[Nenhum efeito configurado ainda.
Escolha um estilo acima para começar.]=]
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[Nenhum efeito configurado ainda.
Clique em '+ Adicionar Indicador' para começar.]=]
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[Nenhum efeito configurado ainda.
Escolha um estilo acima para começar.]=]
L["No filters available"] = "Nenhum filtro disponível"
L["No filters linked yet"] = "Nenhum filtro vinculado ainda"
L["No group members found."] = "Nenhum membro de grupo encontrado."
L["No groups yet. Click '+ Add Group' to create one."] = "Nenhum grupo ainda. Clique em '+ Adicionar Grupo' para criar um."
L["No item equipped"] = "Nenhum item equipado"
L["No items yet"] = "Nenhum item ainda"
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[Nenhum grupo de layout criado ainda.
Clique em '+ Criar Grupo' para começar.]=]
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[Nenhum grupo de layout criado ainda.
Clique em '+ Criar Grupo' para começar.]=]
L["No layout set. Using global settings."] = "Nenhum layout definido. Usando configurações globais."
L["No loadout detected"] = "Nenhum equipamento detectado"
L["No macros match the current filter."] = "Nenhuma macro corresponde ao filtro atual."
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[Ainda não há macros.

Clique em '+ Nova' para criar uma ou em 'Importar' para importar do WoW.]=]
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[Ainda não há macros.

Clique em '+ Nova' para criar uma ou em 'Importar' para importar do WoW.]=]
L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "Nenhum elemento de texto correspondente. Tente um filtro diferente ou clique em '+ Adicionar Elemento de Texto'."
L["No members yet"] = "Ainda sem membros"
L["No nickname rules yet. Add one above."] = "Nenhuma regra de apelido ainda. Adicione uma acima."
L["No nicknames received yet."] = "Nenhum apelido recebido ainda."
L["No override matching \"%s\" on layout \"%s\"."] = "Nenhuma substituição correspondente a \"%s\" no layout \"%s\"."
L["No profile to export"] = "Nenhum perfil para exportar"
L["No recent colors yet"] = "Nenhuma cor recente ainda"
L["No results found"] = "Nenhum resultado encontrado"
L["No saved colors yet"] = "Nenhuma cor salva ainda"
L["No saved position to reset to."] = "Nenhuma posição salva para redefinir."
L["No script to run."] = "Nenhum script para executar."
L[ [=[No settings found.
Try different keywords.]=] ] = [=[Nenhuma configuração encontrada.
Tente palavras-chave diferentes.]=]
L[ [=[No settings found.
Try different keywords.]=] ] = [=[Nenhuma configuração encontrada.
Tente palavras-chave diferentes.]=]
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "Nenhum arquivo de som selecionado. Escolha um som no menu ou digite um caminho personalizado."
L["No spells available for this class"] = "Nenhum feitiço disponível para esta classe"
L["No text elements yet. Click '+ Add Text Element' to create one."] = "Nenhum elemento de texto ainda. Clique em '+ Adicionar Elemento de Texto' para criar um."
L["No thanks"] = "Não, obrigado"
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[Nenhum feitiço rastreável encontrado para esta especialização.

Você pode selecionar uma especialização diferente usando o menu suspenso acima.]=]
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[Nenhum feitiço rastreável encontrado para esta especialização.

Você pode selecionar uma especialização diferente usando o menu suspenso acima.]=]
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "Nenhum assistente selecionado. Vá para a aba “Meus assistentes” para selecionar ou criar um assistente primeiro."
L["Noisy category"] = "Categoria ruidosa"
L["None"] = "Nenhum"
L["None (no clamping)"] = "Nenhum (sem limitação)"
L["None / Physical"] = "Nenhum / Físico"
L["None active (using global settings)"] = "Nenhum ativo (usando configurações globais)"
L["Non-Player Debuffs"] = "Penalidades de não-jogador"
L["Normal"] = "Normal"
L["Normal (BLEND)"] = "Normal (BLEND)"
L["Normal Dispels"] = "Dissipações normais"
L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "O Northern Sky Raid Tools também pode mostrar apelidos nos quadros do DandersFrames. Escolha qual deles decide os nomes exibidos aqui."
L["Not available for Debuffs. Use Layout Groups instead."] = "Não disponível para Penalidades. Use Grupos de Layout em vez disso."
L["Not Available on Raid Frames"] = "Não disponível nos quadros de raide"
L["Not available while this effect has more than one condition group."] = "Não disponível enquanto este efeito tiver mais de um grupo de condições."
L["Not Cancelable"] = "Não cancelável"
L["Not in a raid group"] = "Não está em um grupo de raide"
L["not in database"] = "não está no banco de dados"
L["Not in use"] = "Não está em uso"
L["Not Now"] = "Agora não"
L["Not Set"] = "Não definido"
L["Not used yet — pick it on a page that shows auras"] = "Ainda não usado — escolha-o em uma página que exibe auras"
L["Note"] = "Nota"
L["Note: Cmd + Left Click unavailable on Mac"] = "Nota: Cmd + Clique esquerdo indisponível no Mac"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "Nota: os tamanhos de fonte não são alterados. Ajuste os tamanhos na página de cada elemento."
L["Note: Some imported spells may not work with your current class/spec"] = "Nota: alguns feitiços importados podem não funcionar com sua classe/especialização atual"
L["Nothing is displayed for dispellable debuffs."] = "Nada é exibido para penalidades dissipáveis."
L["Nothing ticked — this indicator will not show."] = "Nada marcado — este indicador não será exibido."
L["Notice"] = "Aviso"
L["Notifications"] = "Notificações"
L["Notify me when a newer version is available"] = "Notificar-me quando uma versão mais nova estiver disponível"
L["Off"] = "Desativado"
L["Off Mode"] = "Modo desativado"
L["Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."] = "Desativado: esta aura compartilha a borda única do quadro. Se duas auras a quiserem, a de maior Prioridade é exibida."
L["Offensive Cooldowns"] = "Recargas (\"cooldowns\") ofensivas"
L["Offline"] = "Desconectado"
L["Offset X"] = "Deslocamento X"
L["Offset Y"] = "Deslocamento Y"
L["OK"] = "OK"
L["Okay"] = "Ok"
L["Oldest First"] = "Mais antigos primeiro"
L["On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."] = "Ativado: ela desenha sua própria borda ao lado das outras. Dê a elas Recuos diferentes para que se encaixem em vez de se sobreporem."
L["Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."] = "Somente Todas as Penalidades exibe todas as penalidades: todas as categorias combinadas ainda deixam algumas penalidades de fora."
L["Only changed settings will be saved"] = "Somente as configurações alteradas serão salvas"
L["Only Dispellable Debuffs"] = "Somente penalidades dissipáveis"
L["Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."] = "Destaque a ameaça apenas enquanto VOCÊ estiver tankando. Como curador ou causador de dano, o destaque permanece totalmente desativado."
L["Only My Buffs"] = "Somente meus bônus"
L["Only show buffs that you cast. Applies to all buff filters."] = "Mostra somente bônus que você conjurou. Aplica-se a todos os filtros de bônus."
L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "Mostrar apenas conjurações de inimigos que estão em combate. Filtra mobs ociosos conjurando por perto."
L["Only show other players' casts of these buffs."] = "Mostrar apenas conjurações desses bônus feitas por outros jogadores."
L["Only show this effect for other players' casts of the buff."] = "Mostrar este efeito apenas para conjurações do bônus feitas por outros jogadores."
L["Only Show When Tanking"] = "Mostrar somente ao tankar"
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[Somente o layout ativo pode ser editado
enquanto os layouts automáticos estão em execução.]=]
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[Somente o layout ativo pode ser editado
enquanto os layouts automáticos estão em execução.]=]
L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "Apenas a aura no conjurador pode ser colocada na lista negra. A aura no alvo não pode ser colocada na lista negra devido a limitações da Blizzard."
L["OOC"] = "FDC"
L["OOR"] = "FDA"
L["Opacity"] = "Opacidade"
L["Opacity of every unit frame. Multiplies with the out-of-range and health fades."] = "Opacidade de todos os quadros de unidade. Multiplica-se com os desaparecimentos de fora de alcance e de vida."
L["Open Aura Blacklist"] = "Abrir lista negra de auras"
L["Open Aura Designer"] = "Abrir Editor de Auras"
L["Open Cast History"] = "Abrir histórico de conjuração"
L["Open Edit Mode"] = "Abrir modo de edição"
L["Open edit mode to preview the Blizzard dispel overlay."] = "Abra o modo de edição para pré-visualizar a sobreposição de dissipação da Blizzard."
L["Open Menu"] = "Abrir menu"
L["Open Personal Targeted Spells"] = "Abrir Feitiços Alvo Pessoal"
L["Open Settings"] = "Abrir configurações"
L["open settings"] = "abrir configurações"
L["Open Settings Tab"] = "Abrir aba de configurações"
L["open the debug console page"] = "abrir a página do console de depuração"
L["Open the Profiles tab to manage profiles"] = "Abra a aba Perfis para gerenciar perfis"
L["Open this setting's own page and highlight it."] = "Abra a própria página desta configuração e a destaque."
L["Open Unit Menu"] = "Abrir menu de unidade"
L["Open World"] = "Mundo aberto"
L["Opens it in the Filter Designer, where you can change which auras it holds."] = "Abre-o no Editor de Filtros, onde você pode alterar quais auras ele contém."
L["Opens tab: %s"] = "Abre a aba: %s"
L["Option (Alt)"] = "Option (Alt)"
L["Option A"] = "Opção A"
L["Option B"] = "Opção B"
L["Options"] = "Opções"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "Opções: [S] = Configuração de Vínculo [->] = Ramificação [x] = Excluir"
L["or "] = "ou "
L["OR"] = "OU"
L["Or enter Icon ID:"] = "Ou digite o ID do ícone:"
L["Orange"] = "Laranja"
L["Order & Limits"] = "Ordem e limites"
L["Order Applied"] = "Ordem de aplicação"
L["Orientation"] = "Orientação"
L["Other"] = "Outro"
L["Other (%d)"] = "Outro (%d)"
L["Other debuffs Blizzard flags for raid frames."] = "Outras penalidades que a Blizzard sinaliza para quadros de raide."
L["Other Frames"] = "Outros quadros"
L["Others' Heals"] = "Curas de outros"
L["Others' Heals Color"] = "Cor das curas de outros"
L["Others Only"] = "Somente de outros"
L["Out of Combat"] = "Fora de combate"
L["Out of combat"] = "Fora de combate"
L["Out of Combat Frame Fade"] = "Desaparecimento do quadro fora de combate"
L["Out of Combat Only"] = "Somente fora de combate"
L["Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."] = "Fora de combate, um quadro sob o mouse usa a opacidade de combate para que você ainda consiga lê-lo e interagir com ele."
L["Out of Range"] = "Fora de alcance"
L["Out of Range Text"] = "Texto fora de alcance"
L["Outline"] = "Contorno"
L["Outlines the whole frame"] = "Contorna o quadro inteiro"
L["Overlapping rule"] = "Regra sobreposta"
L["Overlaps with \"%s\""] = "Sobrepõe-se a \"%s\""
L["Overlaps with \"%s\" (%d-%d)"] = "Sobrepõe-se a \"%s\" (%d-%d)"
L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "Sobrepõe-se à(s) regra(s) %s. Para os nomes compartilhados, a regra mais alta na lista prevalece."
L["Overlay (on health bar)"] = "Sobreposição (na barra de vida)"
L["Overlay Source"] = "Origem da sobreposição"
L["Overridden"] = "Substituído"
L["Overridden by Auto Layout"] = "Substituído pelo layout automático"
L["Overridden in this layout"] = "Substituído neste layout"
L["Override active"] = "Substituição ativa"
L["Override Border"] = "Substituir borda"
L["Override Details"] = "Detalhes da substituição"
L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "Substitui o idioma de exibição do addon. Automático segue o idioma do seu cliente WoW. As traduções são contribuídas pela comunidade e podem estar incompletas."
L["Overriding inherited value"] = "Substituindo valor herdado"
L["Owner's Class Color"] = "Cor de classe do dono"
L["Pain"] = "Dor"
L["Paladin"] = "Paladino"
L["Pandemic"] = "Pandemia"
L["Pandemic Color"] = "Cor de pandemia"
L["Parentheses  (name)"] = "Parênteses  (nome)"
L["Parse String"] = "Processar cadeia de texto"
L["Party"] = "Grupo"
L["PARTY"] = "GRUPO"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[As configurações de %s do Grupo e da Raide estão sincronizadas.
Clique para parar a sincronização.]=]
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[As configurações de %s do Grupo e da Raide estão sincronizadas.
Clique para parar a sincronização.]=]
L["Party Frames"] = "Quadros de grupo"
L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = "Os quadros de grupo estão desativados no momento. As alterações aqui serão aplicadas após reativar Grupo na aba Geral e recarregar."
L["Party frames are disabled. Enable them in General settings to use party test mode."] = "Os quadros de grupo estão desativados. Ative-os nas configurações Gerais para usar o modo de teste de grupo."
L[ [=[Party Frames
Drag to move]=] ] = [=[Quadros de grupo
Arraste para mover]=]
L["Party Pinned %d"] = "Fixado de Grupo %d"
L["Party Position"] = "Posição do grupo"
L["Party Slot %d"] = "Slot de Grupo %d"
L["Party to Raid"] = "Grupo para Raide"
L["Party: %s"] = "Grupo: %s"
L["Party-only feature"] = "Recurso exclusivo de Grupo"
L["Paste a filter string to import:"] = "Cole uma string de filtro para importar:"
L["Paste a profile string to import:"] = "Cole uma cadeia de texto de perfil para importar:"
L["Paste string above, then Parse"] = "Cole a string acima e clique em Processar"
L["Paste the wizard export string below:"] = "Cole a string de exportação do assistente abaixo:"
L["Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."] = "Os caminhos são relativos à sua pasta do WoW e devem começar com Interface\\\\. Colar um caminho completo também funciona — tudo antes de 'Interface' é removido. Deixe em branco para usar os ícones do DF."
L["Pattern:"] = "Padrão:"
L["Pending Text"] = "Texto de pendente"
L["Per-aura overrides"] = "Substituições por aura"
L["Percent"] = "Porcentagem"
L["Percentage"] = "Porcentagem"
L["Performance"] = "Desempenho"
L["Permanent Mover"] = "Movimentador permanente"
L["Per-setting reset is not available for Aura Designer"] = "A restauração por configuração não está disponível para o Editor de Auras."
L["Persist (sec)"] = "Persistir (seg)"
L["Persist (seconds)"] = "Persistir (segundos)"
L["Personal Targeted"] = "Alvo Pessoais"
L["Personal Targeted Spells"] = "Feitiços Alvo Pessoais"
L["Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"] = "Feitiços Alvo Pessoal: captura de conjuração, alterações de alvo, e motivo de conjuração ignorada"
L["Pet Buffs"] = "Bônus de ajudante"
L["Pet frame lifecycle and visibility"] = "Ciclo de vida e visibilidade do quadro de ajudante"
L["Pet Frame Settings"] = "Configurações dos quadros de ajudantes"
L["Pet Frames"] = "Quadros de ajudantes"
L["Pet frames are grouped together in a separate container."] = "Os quadros de ajudantes são agrupados em um contêiner separado."
L["Pet frames are positioned relative to their owner's frame."] = "Os quadros de ajudantes são posicionados em relação ao quadro do seu dono."
L["Pet Spacing"] = "Espaçamento dos ajudantes"
L["Phased"] = "Defasado"
L["Phased Icon"] = "Ícone de defasagem"
L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Escolha abaixo uma predefinição do Editor de Texto para este layout. 'Herdar (Global)' segue a sua global."
L["Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Escolha abaixo um modelo do Editor de Texto para este layout. 'Herdar (Global)' segue o seu global."
L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Escolha abaixo uma predefinição do Editor de Auras para este layout. 'Herdar (Global)' segue a sua global."
L["Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Escolha abaixo um modelo do Editor de Auras para este layout. 'Herdar (Global)' segue o seu global."
L["Picked setting: %s%s%s from tab %s%s%s"] = "Configuração escolhida: %s%s%s da aba %s%s%s"
L["Ping Icon"] = "Ícone de ping"
L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[Os ícones de ping em raides precisam dos quadros de raide ocultos da Blizzard em execução em segundo plano. Recarregue para aplicar isso.

Recarregar agora?]=]
L["Pinned"] = "Fixado"
L["pinned"] = "fixado"
L["Pinned %d"] = "Fixado %d"
L["Pinned Frames"] = "Quadros fixados"
L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "Quadros fixados são um recurso de grupo/raide. Deixe ativado para mantê-los ocultos em arenas e campos de batalha, onde a constante troca de unidades pode prejudicar o desempenho. Aplica-se aos conjuntos fixados tanto de grupo quanto de raide."
L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "Os quadros fixados são baseados nos seus quadros de Grupo ou Raide — escolha qual abaixo. Altere qualquer configuração para substituí-la nestes quadros; use o botão de redefinir ao lado de uma configuração substituída para revertê-la ao valor herdado."
L["Pinned frames init, layout changes, boss handler, test mode"] = "Inicialização de quadros fixados, alterações de layout, manipulador de chefe, modo de teste"
L["Pinned Units"] = "Unidades fixadas"
L["Pip Color"] = "Cor dos Pips"
L["Pip Height"] = "Altura dos Pips"
L["Pixel-Perfect Scaling"] = "Escala em pixel perfeito"
L["Place %s at %s"] = "Posicionar %s em %s"
L["Placed"] = "Posicionado"
L["PLACED ON FRAME"] = "POSICIONADO NO QUADRO"
L["Placed on the Frame"] = "Colocado no quadro"
L["PLACEMENT"] = "POSICIONAMENTO"
L["Play Once"] = "Reproduzir uma vez"
L["Play when the buff is applied"] = "Reproduzir quando o bônus for aplicado"
L["Player Dispellable"] = "Dissipável pelo jogador"
L["Player Frames"] = "Quadros de jogador"
L["Player Range"] = "Intervalo de jogadores"
L["Players Grow From"] = "Jogadores crescem a partir de"
L["Players Per Column"] = "Jogadores por coluna"
L["Players Per Row"] = "Jogadores por linha"
L["Players stack horizontally, groups grow top-to-bottom."] = [=[Os jogadores se empilham horizontalmente, os grupos crescem de cima para baixo.
]=]
L["Players stack vertically, groups grow left-to-right."] = "Os jogadores se empilham verticalmente, os grupos crescem da esquerda para a direita."
L["Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."] = "Jogadores que você adiciona manualmente (arrastar, os botões de função, ou Adicionar Jogador Desconectado) sempre permanecem fixados. Isso afeta apenas os membros adicionados automaticamente por função: deixe ativado para mantê-los depois que ficarem offline ou saírem do grupo, ou desativado para removê-los do conjunto."
L["Plays a sound. Nothing changes on the frame."] = "Reproduz um som. Nada muda no quadro."
L["Please enter a macro name"] = "Insira um nome de macro"
L["Please enter a profile name."] = "Por favor, digite um nome de perfil."
L["Please enter a spell name"] = "Insira um nome de feitiço"
L["Please enter macro text"] = "Insira o texto da macro"
L["Please select an action!"] = "Por favor, selecione uma ação!"
L["Please set a binding key first."] = "Defina uma tecla de atalho primeiro."
L["Poison"] = "Veneno"
L["Popup and dialog config errors"] = "Erros de configuração de pop-up e diálogo"
L["Position"] = "Posição"
L["Position & anchors"] = "Posição e âncoras"
L["Position managed by: %s"] = "Posição gerenciada por: %s"
L["Position Overridden"] = "Posição substituída"
L["Position reset."] = "Posição redefinida."
L["Power"] = "Poder"
L["Power %"] = "% de poder"
L["Power Bar Alpha"] = "Opacidade da barra de recurso"
L["Power Bar Color"] = "Cor da barra de poder"
L["Power Bar Height"] = "Altura da barra de poder"
L["Power Deficit"] = "Déficit de poder"
L["Power Externals"] = "Externos de poder"
L["Power Type"] = "Tipo de poder"
L["Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."] = "Tipo de Poder dá a cada recurso sua própria cor do jogo — mana azul, energia amarela, fúria vermelha. Classe colore cada barra pela classe da unidade, e Personalizado usa uma cor fixa para todos."
L["Power Type String"] = "String do tipo de poder"
L["Power Word: Fortitude (Priest)"] = "Palavra de Poder: Fortitude (Sacerdote)"
L["Pre-configure players before they join the group"] = "Pré-configure jogadores antes que entrem no grupo"
L["Prefix"] = "Prefixo"
L["Preset:"] = "Predefinição:"
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Pressione qualquer tecla, botão 
do mouse ou roda de rolagem
(com modificadores, se desejar)]=]
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Pressione qualquer tecla, botão 
do mouse ou roda de rolagem
(com modificadores, se desejar)]=]
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "Pressione Ctrl+A para selecionar tudo, depois Ctrl+C para copiar"
L["Press Ctrl+C to copy, then Escape to close"] = "Pressione Ctrl+C para copiar, depois Escape para fechar"
L["Press Ctrl+C to copy:"] = "Pressione Ctrl+C para copiar:"
L["Press key/click/scroll..."] = "Pressione tecla/clique/role..."
L["Preview"] = "Prévia"
L["Preview placeholder (visual mockup)"] = "Espaço reservado de pré-visualização (modelo visual)"
L["Preview Scale"] = "Escala de pré-visualização"
L["Preview Sound"] = "Pré-visualizar som"
L["Preview:"] = "Prévia:"
L["Priest"] = "Sacerdote"
L["Priority"] = "Prioridade"
L["Priority Debuffs"] = "Penalidades prioritárias"
L["Priority:"] = "Prioridade:"
L["Private Aura Dispel Overlay"] = "Sobreposição de dissipação de aura privada"
L["Private Aura Dispels"] = "Dissipações de aura privada"
L["Private Aura Overlay Setup"] = "Configuração de sobreposição de aura privada"
L["Proc"] = "Proc"
L["Proc Start Flash"] = "Clarão de início de proc"
L["Profile \"%s\" has no overrides."] = "O perfil \"%s\" não possui substituições."
L["Profile '%s' already exists."] = "O perfil '%s' já existe."
L["Profile '%s' does not exist."] = "O perfil '%s' não existe."
L["Profile Actions"] = "Ações do perfil"
L["Profile imported successfully!"] = "Perfil importado com sucesso!"
L["Profile imported: %s"] = "Perfil importado: %s"
L["Profile load, save, switch, full refresh"] = "Carregamento, salvamento, troca e atualização completa de perfil"
L["Profile matched to loadout"] = "Perfil associado ao equipamento"
L["Profile Name"] = "Nome do perfil"
L["Profile not found"] = "Perfil não encontrado"
L["Profile Settings"] = "Configurações do perfil"
L["Profile switch to '%s' queued (in combat)"] = "Troca de perfil para '%s' na fila (em combate)"
L["Profile:"] = "Perfil:"
L["Profile: %s"] = "Perfil: %s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Perfil: %s%s%s
%s%d compatível%s   %s%d incompatível%s   %s%d total%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Perfil: %s%s%s
%s%d compatível%s   %s%d incompatível%s   %s%d total%s]=]
L["Profiles"] = "Perfis"
L["Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."] = "Os perfis incluem configurações de Grupo e Raide. Exportar e importar sempre funciona no perfil como um todo, independentemente de qual aba de modo esteja selecionada acima. Use as caixas de seleção 'Exportar para' e 'Importar para' em cada coluna para escolher quais configurações de modo são incluídas."
L["Pull Timer"] = "Cronômetro de Pull"
L["Pull Timer Duration"] = "Duração do Cronômetro de Pull"
L["Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."] = "Puxa a borda para dentro (positivo) ou a empurra para fora (negativo) a partir da borda. Espessura é o quão grossa é a linha, Recuo é a que distância ela fica, Deslocamento desliza a borda inteira lateralmente."
L["Pulsate"] = "Pulsar"
L["Pulsate Backing Frame"] = "Pulsar quadro de fundo"
L["Pulsate Border"] = "Borda pulsante"
L["Pulse"] = "Pulso"
L["Pulse Animation"] = "Animação de pulso"
L["Pulse Overlay"] = "Sobreposição pulsante"
L["Pulses the highlight in and out instead of holding it steady."] = "Faz o destaque pulsar em vez de mantê-lo estável."
L["Purple"] = "Roxo"
L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "Coloca um ícone no membro do grupo que um inimigo está prestes a atingir, para que você possa reagir ao perigo iminente. Funciona associando o alvo do inimigo ao seu grupo por classe, função, raça e sexo."
L["Question"] = "Pergunta"
L["Question:"] = "Pergunta:"
L["Quick Bind"] = "Atalho rápido"
L["Quick Bind Mode"] = "Modo de atalho rápido"
L["Quick Macro"] = "Macro rápida"
L["Quick Macro Builder"] = "Construtor de macro rápida"
L["QUICK PRESETS"] = "PREDEFINIÇÕES RÁPIDAS"
L["Quick Switch CC Profile"] = "Troca rápida de perfil de CC"
L["Quick Switch Profile"] = "Troca rápida de perfil"
L["Race"] = "Raça"
L["Race / Level / Faction"] = "Raça / Nível / Facção"
L["Racial"] = "Racial"
L["Racials"] = "Raciais"
L["Rage"] = "Raiva"
L["Raid"] = "Raide"
L["RAID"] = "RAIDE"
L["Raid Auto Layouts"] = "Layouts automáticos de raide"
L["Raid Buffs"] = "Bônus de raide"
L["Raid container position writes (jumping/stuck-position bug)"] = "Gravações de posição do contêiner de raide (bug de posição saltando/travada)"
L["Raid Cooldowns"] = "Recargas (\"cooldowns\") de raide"
L["Raid Debuffs"] = "Penalidades de raide"
L["Raid Frames"] = "Quadros de raide"
L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "Os quadros de raide estão desativados no momento. As alterações aqui serão aplicadas após reativar Raide na aba Geral e recarregar."
L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "Os quadros de raide estão desativados. Ative-os nas configurações Gerais para usar o modo de teste de raide."
L["Raid frames centered."] = "Quadros de raide centralizados."
L["Raid Group %d"] = "Grupo de Raide %d"
L["Raid Group %d (header)"] = "Grupo de Raide %d (cabeçalho)"
L["Raid Group Labels"] = "Rótulos de grupo de raide"
L["Raid In Combat"] = "Raide em combate"
L["Raid Layout Mode"] = "Modo de layout de raide"
L["Raid Pinned %d"] = "Fixado de Raide %d"
L["Raid Position"] = "Posição de raide"
L["Raid position reset."] = "Posição da raide redefinida."
L["Raid Role (MT/MA)"] = "Função de raide (TP/AP)"
L["Raid Role Icon (MT/MA)"] = "Ícone de função de raide (TP/AP)"
L["Raid Slot %d"] = "Slot de Raide %d"
L["Raid Target Icon"] = "Ícone de alvo de raide"
L["Raid to Party"] = "Raide para Grupo"
L["Raid/Party"] = "Raide/Grupo"
L["Raid: %s"] = "Raide: %s"
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[Raide: o layout em grupo ordena dentro de cada grupo.
O layout de grade plana ordena todos os jogadores juntos.]=]
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[Raide: o layout em grupo ordena dentro de cada grupo.
O layout de grade plana ordena todos os jogadores juntos.]=]
L["Raids"] = "Raides"
L["Raids, battlegrounds (1-40)"] = "Raides, campos de batalha (1-40)"
L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "Aumente a camada ou o nível do quadro se a sobreposição estiver oculta pelo texto do quadro em quadros baixos/largos."
L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "Aumente para ALTO se os ícones de penalidade de chefe forem renderizados atrás do quadro em tamanhos de ícone pequenos."
L["Range Check Interval"] = "Intervalo de verificação de alcance"
L["Range Check Spell"] = "Feitiço de Verificação de Alcance"
L["Range fading checks and cache decisions"] = "Verificações de desaparecimento por alcance e decisões de cache"
L["Ranged DPS"] = "DPS à distância"
L["Ready Check"] = "Verificação de prontidão"
L["Ready Check Icon"] = "Ícone de verificação de prontidão"
L["Ready to copy"] = "Pronto para copiar"
L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "Reconstrói a lista de elementos a partir do seu texto embutido atual de nome, vida e status. Isso substitui todos os elementos existentes do Editor de Texto para este modo."
L["Received Nicknames"] = "Apelidos recebidos"
L["Received nicknames"] = "Apelidos recebidos"
L["Received only"] = "Apenas recebidos"
L["Recent"] = "Recentes"
L["Recolours the frame background"] = "Recolore o plano de fundo do quadro"
L["Recolours the frame itself"] = "Recolore o próprio quadro"
L["Recolours the health bar"] = "Recolore a barra de vida"
L["Recolours the health numbers"] = "Recolore os números de vida"
L["Recolours the player's name"] = "Recolore o nome do jogador"
L["Recommendation:"] = "Recomendação:"
L["Recommended"] = "Recomendado"
L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "Recomendado: ative 'Todas as Penalidades' para ver todas as penalidades relevantes, especialmente para curandeiros."
L["Recovered %d raid settings from interrupted auto layout editing session."] = "%d configurações de raide recuperadas de uma sessão de edição de layout automático interrompida."
L["Red"] = "Vermelho"
L["Red X"] = "X vermelho"
L["Reduced Max Health"] = "Vida máxima reduzida"
L["Refresh"] = "Atualizar"
L["Reload"] = "Recarregar"
L["Reload & Disable Blizzard Party"] = "Recarregar e desativar Grupo da Blizzard"
L["Reload & Disable Blizzard Raid"] = "Recarregar e desativar Raide da Blizzard"
L["Reload & Enable Blizzard Party"] = "Recarregar e ativar Grupo da Blizzard"
L["Reload & Enable Blizzard Raid"] = "Recarregar e ativar Raide da Blizzard"
L["Reload Later"] = "Recarregar mais tarde"
L["Reload Now"] = "Recarregar agora"
L["Reload Required"] = "Recarregamento necessário"
L["Reload separators and init confirmation"] = "Recarregar separadores e confirmação de inicialização"
L["Reload UI"] = "Recarregar IU"
L["Remove"] = "Remover"
L["Remove all bindings from the current profile."] = "Remove todos os atalhos do perfil atual."
L["Remove Offline"] = "Remover desconectados"
L["Remove Pinned Set"] = "Remover conjunto fixado"
L["Remove this condition group."] = "Remover este grupo de condições."
L["Remove this pinned set? Its members and settings will be lost."] = "Remover este conjunto fixado? Seus membros e configurações serão perdidos."
L["Remove this stop"] = "Remover este ponto"
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "Remove todas as substituições do Editor de Auras deste layout automático, restaurando-o para corresponder ao seu perfil global."
L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."] = "Remove os membros fixados deste conjunto dos seus quadros de grupo/raide principais, para que apareçam apenas no conjunto fixado. Aplica-se fora de combate. Sua configuração de ordenação de quadros é preservada."
L["Removes your player frame from the DandersFrames party display."] = "Remove seu quadro de jogador da exibição de grupo do DandersFrames."
L["Rename"] = "Renomear"
L["Rename filter:"] = "Renomear filtro:"
L["Rename preset:"] = "Renomear predefinição:"
L["Rename Profile"] = "Renomear perfil"
L["Rename template:"] = "Renomear modelo:"
L["Renamed profile: %s → %s"] = "Perfil renomeado: %s → %s"
L["Rendering"] = "Renderização"
L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "Renderiza o texto com suavização signed-distance-field para bordas mais nítidas em qualquer tamanho. Aplica-se apenas aos estilos Nenhum e Contorno (não a Monocromático, Espesso ou Sombra)."
L["Replace"] = "Substituir"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "Substitui o seletor de cores da Blizzard pelo seletor de cores do DandersFrames neste addon."
L["Replace Buffs"] = "Substituir bônus"
L["Replace character names with custom nicknames on party and raid frames."] = "Substitua os nomes de personagens por apelidos personalizados nos quadros de grupo e raide."
L["Request"] = "Solicitação"
L["Res + Mass"] = "Ressurreição + Massa"
L["Res + Mass + Combat"] = "Ressurreição + Massa + Combate"
L["Reset"] = "Redefinir"
L["Reset %d %s settings to defaults."] = "Redefinir %d configurações de %s para o padrão."
L["Reset %s settings on %s mode to defaults. Other settings are not affected."] = "Redefinir configurações de %s no modo %s para o padrão. Outras configurações não são afetadas."
L["Reset %s settings to defaults. This cannot be undone."] = "Redefinir configurações de %s para o padrão. Isso não pode ser desfeito."
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[Redefinir configurações de %s para o padrão?
 
%s
 
Isso não pode ser desfeito.]=]
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[Redefinir configurações de %s para o padrão?
 
Isso não pode ser desfeito.]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[Redefinir configurações de %s para o padrão?
 
Isso afeta apenas as configurações de %s no modo %s atual. Isso não pode ser desfeito.]=]
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[Redefinir configurações de %s para o padrão?
 
%s
 
Isso não pode ser desfeito.]=]
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[Redefinir configurações de %s para o padrão?
 
Isso não pode ser desfeito.]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[Redefinir configurações de %s para o padrão?
 
Isso afeta apenas as configurações de %s no modo %s atual. Isso não pode ser desfeito.]=]
L["Reset All Aura Configs"] = "Redefinir todas as configurações de aura"
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[Redefinir TODAS as configurações de aura para o padrão?

Isso não pode ser desfeito.]=]
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[Redefinir TODAS as configurações de aura para o padrão?

Isso não pode ser desfeito.]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[Restaurar todas as configurações do Editor de Auras neste layout automático para corresponder ao seu perfil global?

Esta ação não pode ser desfeita.]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[Restaurar todas as configurações do Editor de Auras neste layout automático para corresponder ao seu perfil global?

Esta ação não pode ser desfeita.]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[Redefinir todos os atalhos para o padrão?

Isso definirá:
• Clique esquerdo = Selecionar unidade
• Clique direito = Abrir menu

%sIsso não pode ser desfeito.%s]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[Redefinir todos os atalhos para o padrão?

Isso definirá:
• Clique esquerdo = Selecionar unidade
• Clique direito = Abrir menu

%sIsso não pode ser desfeito.%s]=]
L["Reset All to Default"] = "Restaurar todos ao padrão"
L["Reset Aura Designer to Global"] = "Restaurar o Editor de Auras para o perfil global"
L["Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."] = "Atalhos restaurados para o padrão (Alvo + Menu). %d atalho(s) personalizado(s) removido(s)."
L["Reset Border to Inherited"] = "Redefinir borda para herdado"
L["Reset Colors to Default"] = "Redefinir cores para o padrão"
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Redefinir o perfil atual para o padrão?
Isso redefinirá AMBAS as configurações de Grupo e Raide.]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Redefinir o perfil atual para o padrão?
Isso redefinirá AMBAS as configurações de Grupo e Raide.]=]
L["Reset Page"] = "Redefinir página"
L["reset party + raid profiles to defaults"] = "redefinir perfis de grupo + raide para o padrão"
L["Reset Position"] = "Redefinir posição"
L["Reset Position to Global"] = "Redefinir posição para global"
L["Reset Profile to Defaults"] = "Redefinir perfil para o padrão"
L["reset settings window size/position"] = "redefinir tamanho/posição da janela de configurações"
L["Reset this setting to its global value."] = "Redefinir esta configuração para seu valor global."
L["Reset to Default"] = "Redefinir para o padrão"
L["Reset to Defaults"] = "Restaurar Padrão"
L["Reset to Global"] = "Redefinir para Global"
L["Reset to Global Order"] = "Redefinir para a ordem global"
L["Reset to inherited value"] = "Redefinir para valor herdado"
L["Reset: %s"] = "Redefinir: %s"
L["Resource Bar"] = "Barra de recurso"
L["Resource Bar Settings"] = "Configurações da barra de recurso"
L["Resource Colors"] = "Cores de recurso"
L["Rested Indicator"] = "Indicador de descanso"
L["Restore this filter's spell list to its defaults. Other filters are not affected."] = "Restaura a lista de feitiços deste filtro para o padrão. Outros filtros não são afetados."
L["Result: %s"] = "Resultado: %s"
L["Resurrection"] = "Ressurreição"
L["Resurrection Icon"] = "Ícone de ressurreição"
L["Resurrection Icon Tooltips"] = "Dicas do ícone de ressurreição"
L["Resurrection Incoming"] = "Ressurreição a caminho"
L["Resurrection Pending"] = "Ressurreição pendente"
L["Reverse Fill"] = "Inverter preenchimento"
L["Reverse Fill Direction"] = "Inverter direção de preenchimento"
L["Reverse Order"] = "Ordem inversa"
L["Reverse Overlay Fill"] = "Inverter preenchimento da sobreposição"
L["Reverse Position"] = "Posição inversa"
L["Reverse the sort direction."] = "Inverter a direção de ordenação."
L["Right"] = "Direita"
L["Right Click"] = "Clique direito"
L["Right Edge"] = "Borda direita"
L["Right Edge is not available in the Blizzard API."] = "Borda direita não está disponível na API da Blizzard."
L["Right of Health Bar"] = "Direita da barra de vida"
L["Right of Owner"] = "Direita do dono"
L["Right of Party"] = "Direita do Grupo"
L["Right of Raid"] = "Direita da Raide"
L["Right to Left"] = "Direita para esquerda"
L["Right-click"] = "Clique direito"
L["Right-click to delete"] = "Clique com o botão direito para excluir"
L["Right-click to save"] = "Clique com o botão direito para salvar"
L["Right-Click:"] = "Clique direito:"
L["Right-click: Edit/View"] = "Clique direito: Editar/Visualizar"
L["Ripple"] = "Ondulação"
L["Rogue"] = "Ladino"
L["Role"] = "Função"
L["Role Colors"] = "Cores de função"
L["Role Debuffs"] = "Penalidades de função"
L["Role Icon"] = "Ícone de função"
L["Role icon show/hide decisions and combat transitions"] = "Decisões de exibição/ocultação de ícone de função e transições de combate"
L["Role Priority"] = "Prioridade de função"
L["Row Spacing"] = "Espaçamento de linha"
L["Rows"] = "Linhas"
L["Rows Grow From"] = "Linhas crescem a partir de"
L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "A regra #%d (%s) está mais acima na lista e já corresponde a esses nomes, então esta regra nunca se aplica. Mova-a acima de #%d para usá-la."
L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "As regras são verificadas de cima para baixo — a primeira que corresponder a um nome prevalece. Arraste uma linha pela alça para alterar a prioridade."
L["Run"] = "Executar"
L["Run %s again to turn this off."] = "Execute %s novamente para desativar isso."
L["Run Overlay Setup Wizard"] = "Executar assistente de configuração da sobreposição"
L["Run Script"] = "Executar Script"
L["Run Setup Wizard"] = "Executar assistente de configuração"
L["Runic Power"] = "Poder Rúnico"
L["Runtime"] = "Tempo de execução"
L["Runtime: %s"] = "Tempo de execução: %s"
L["s"] = "s"
L["Save"] = "Salvar"
L["Save & Close"] = "Salvar e fechar"
L["Save Anyway"] = "Salvar mesmo assim"
L["Save Changes"] = "Salvar alterações"
L["Saved"] = "Salvo"
L["Saved Nicknames"] = "Apelidos salvos"
L["Saved nicknames"] = "Apelidos salvos"
L["Scale"] = "Escala"
L["Screen (Free)"] = "Tela (Livre)"
L["Script executed successfully."] = "Script executado com sucesso."
L["Script Runner"] = "Executador de Script"
L["Scroll Down"] = "Rolar para baixo"
L["Scroll Up"] = "Rolar para cima"
L["Search fonts..."] = "Buscar fontes..."
L["Search Results"] = "Resultados da busca"
L["Search sounds..."] = "Buscar sons..."
L["Search spells..."] = "Buscar feitiços..."
L["Search textures..."] = "Buscar texturas..."
L["Search unavailable during combat"] = "Busca indisponível durante o combate"
L["Search..."] = "Buscar..."
L["Seconds"] = "Segundos"
L["Secure header creation, attributes and re-anchoring"] = "Criação de cabeçalho seguro, atributos e reancoragem"
L["Secure position handler trigger and snippet runs"] = "Disparo do manipulador de posição segura e execuções de snippet"
L["Secure sort handler, snippets and frame registration"] = "Manipulador de ordenação segura, snippets e registro de quadro"
L["See Also:"] = "Veja também:"
L["Segment Reveal"] = "Revelação de segmento"
L["Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."] = "Selecione uma penalidade para ocultá-la desta barra. Estas são as únicas penalidades que o jogo nos permite ocultar."
L["Select a destination"] = "Selecione um destino"
L["Select a spell"] = "Selecionar um feitiço"
L["Select a step to edit"] = "Selecione uma etapa para editar"
L["Select All Text"] = "Selecionar todo o texto"
L["Select any tab"] = "Selecione qualquer aba"
L["Select Class"] = "Selecionar classe"
L["Select indicator..."] = "Selecionar indicador..."
L["Select or create a wizard"] = "Selecione ou crie um assistente"
L["Select trigger for %s"] = "Selecionar gatilho para %s"
L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."] = "Selecione qual feitiço usar para verificação de alcance. Auto usará o feitiço padrão de cura/amigável da sua especialização."
L["Select..."] = "Selecionar..."
L["Selected filters are combined — a buff matching any of them is shown."] = "Os filtros selecionados são combinados — um bônus que corresponda a qualquer um deles é exibido."
L["Selected: %d"] = "Selecionados: %d"
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[Selecionar uma opção desativará o(s) outro(s) addon(s)
e recarregará sua interface.]=]
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[Selecionar uma opção desativará o(s) outro(s) addon(s)
e recarregará sua interface.]=]
L["Selection"] = "Seleção"
L["Selection Highlight"] = "Destaque de seleção"
L["Selection Settings"] = "Configurações de seleção"
L["Self"] = "Eu mesmo"
L["Self Position"] = "Posição própria"
L["Self-Target Color"] = "Cor de alvo próprio"
L["Separate Combat Fade"] = "Desaparecimento de combate separado"
L["Separate In-Combat Fade"] = "Desaparecimento separado em combate"
L["Separate Melee & Ranged DPS"] = "Separar DPS corpo a corpo e à distância"
L["Separate Pet Group"] = "Grupo de ajudantes separado"
L["Separator"] = "Separador"
L["Set a font and outline style, then click Apply to update ALL text elements."] = "Defina uma fonte e estilo de contorno, depois clique em Aplicar para atualizar TODOS os elementos de texto."
L["Set Focus"] = "Definir foco"
L["Set per indicator. Can't blend colors — always steps."] = "Definido por indicador. Não é possível mesclar cores — sempre em degraus."
L["Set the per-dispel-type colours on the %s."] = "Defina as cores por tipo de dissipação em %s."
L["Set up separately for each specialization."] = "Configurado separadamente para cada especialização."
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[Configuração: %s 
Valor atual: %s

Insira o valor a ser definido ou destaque para o usuário.]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[Configuração: %s
Valor atual: %s

O que deve acontecer quando '%s' for selecionado?]=]
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[Configuração: %s 
Valor atual: %s

Insira o valor a ser definido ou destaque para o usuário.]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[Configuração: %s
Valor atual: %s

O que deve acontecer quando '%s' for selecionado?]=]
L["Settings"] = "Configurações"
L["Settings Font"] = "Fonte das configurações"
L["Settings Font Outline"] = "Contorno da fonte das configurações"
L["Settings on this page apply globally — changes persist across both the Party and Raid sections."] = "As configurações desta página se aplicam globalmente — as alterações persistem entre as seções de Grupo e Raide."
L["Settings Panel Appearance"] = "Aparência do painel de configurações"
L["Settings search: breadcrumb resolution and navigation failures"] = "Busca de configurações: resolução de trilha de navegação e falhas de navegação"
L["Settings to Apply"] = "Configurações a aplicar"
L["Settings to include"] = "Configurações a incluir"
L["Settings window internals — slider drag paths, relayout"] = "Internos da janela de configurações — trajetos de arrasto de controle deslizante, relayout"
L["Setup"] = "Configuração"
L["Setup Wizards"] = "Assistentes de configuração"
L["Shadow"] = "Sombra"
L["Shadow Color"] = "Cor da sombra"
L["Shadow Colour"] = "Cor da sombra"
L["Shadow offset and colour are controlled in General > Global Fonts."] = "O deslocamento e a cor da sombra são controlados em Geral > Fontes globais."
L["Shadow offset and colour are set in %s."] = "O deslocamento e a cor da sombra são definidos em %s."
L["Shadow Offset X"] = "Deslocamento X da sombra"
L["Shadow Offset Y"] = "Deslocamento Y da sombra"
L["Shadow Settings"] = "Configurações de sombra"
L["Shadow settings are controlled in General > Global Fonts."] = "As configurações de sombra são controladas em Geral > Fontes globais."
L["Shadow Size"] = "Tamanho da sombra"
L["Shadow X Offset"] = "Deslocamento X da sombra"
L["Shadow Y Offset"] = "Deslocamento Y da sombra"
L["Shaman"] = "Xamã"
L["Shape"] = "Formato"
L["Share now"] = "Compartilhar agora"
L["Share via"] = "Compartilhar via"
L["Shared"] = "Compartilhado"
L["Shared across all your specializations."] = "Compartilhado entre todas as suas especializações."
L["Shared Border"] = "Borda compartilhada"
L["Shared by all duration text."] = "Compartilhado por todo texto de duração."
L["Sharing & Sync"] = "Compartilhamento e sincronização"
L["Shields & Heals"] = "Escudos e curas"
L["Shift+Left Click"] = "Shift+Clique esquerdo"
L["Shift+Right Click"] = "Shift+Clique direito"
L["Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."] = "Encurta a barra para que ela fique dentro da borda do quadro em vez de ocupar todo o seu comprimento. Deixe desativado para manter a barra exatamente do mesmo comprimento que a barra de vida, com a borda do quadro sobrepondo suas extremidades."
L["Shortest Remaining"] = "Menor tempo restante"
L["Show"] = "Mostrar"
L["Show a pulsing yellow glow around the frame."] = "Mostra um brilho amarelo pulsante ao redor do quadro."
L["Show All Roles Out of Combat"] = "Mostrar todas as funções fora de combate"
L["Show Arrow Prefix"] = "Mostrar prefixo de seta"
L["Show Arrow Suffix"] = "Mostrar sufixo de seta"
L["Show as Text"] = "Mostrar como texto"
L["Show Auras"] = "Mostrar auras"
L["Show Background"] = "Exibir plano de fundo"
L["Show Border"] = "Mostrar borda"
L["Show Buffs"] = "Mostrar bônus"
L["Show Cooldown Swipe"] = "Mostrar varredura de recarga"
L["Show Corner Marker"] = "Mostrar marcador de canto"
L["show DandersFrames users in your group"] = "mostrar usuários do DandersFrames no seu grupo"
L["Show Debuffs"] = "Exibir penalidades"
L["Show Dispel Icon"] = "Mostrar ícone de dissipação"
L["Show Dispel Symbol"] = "Mostrar símbolo de dissipação"
L["Show Dispel Text"] = "Mostrar texto de dissipação"
L["Show DPS"] = "Mostrar DPS"
L["Show Duration"] = "Mostrar duração"
L["Show Duration Numbers"] = "Mostrar números de duração"
L["Show Duration Text"] = "Mostrar texto de duração"
L["Show every buff with no filtering."] = "Mostra todo bônus sem filtragem."
L["Show every debuff with no filtering."] = "Mostra toda penalidade sem filtragem."
L["Show Expiring Border"] = "Mostrar borda de expiração"
L["Show Expiring Tint"] = "Mostrar tonalidade de expiração"
L["Show for Roles"] = "Mostrar para funções"
L["Show Frame Border"] = "Mostrar borda do quadro"
L["Show Gradient"] = "Mostrar gradiente"
L["Show Group Label"] = "Mostrar rótulo de grupo"
L["Show Healer"] = "Mostrar curador"
L["Show Heals From"] = "Mostrar curas de"
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "Mostra barras de vida dos ajudantes do jogador e de membros do grupo/raide, ancoradas ao quadro de seus donos. Os quadros de ajudantes ficam ocultos quando o dono morre."
L["Show Health Percentage"] = "Mostrar porcentagem de vida"
L["Show Icon"] = "Mostrar ícone"
L["Show In Combat"] = "Mostrar em combate"
L["Show in content types:"] = "Mostrar nos tipos de conteúdo:"
L["Show in Solo Mode"] = "Mostrar no modo solo"
L["Show In-Combat Fade When Hovering"] = "Mostrar desaparecimento de combate ao passar o mouse"
L["Show Interrupted Visual"] = "Mostrar visual de interrupção"
L["Show Label"] = "Mostrar rótulo"
L["Show LFG Eye for Cross-Instance"] = "Mostrar olho de BPG para entre instâncias"
L["Show Main Assist"] = "Mostrar assistente principal"
L["Show Main Tank"] = "Mostrar tanque principal"
L["Show me"] = "Mostre-me"
L["Show Minimap Button"] = "Mostrar botão do minimapa"
L["Show Offscreen Nameplates"] = "Mostrar placas fora da tela"
L["Show older releases"] = "Mostrar lançamentos mais antigos"
L["Show On Current Health Only"] = "Mostrar somente na vida atual"
L["Show on Hover Only"] = "Mostrar somente ao passar o mouse"
L["Show only friendly boss units that can be healed"] = "Mostrar apenas unidades de chefe amigáveis que podem ser curadas"
L["Show Out of Combat"] = "Mostrar fora de combate"
L["Show Overheal"] = "Mostrar cura excedente"
L["Show Overlay For"] = "Mostrar sobreposição para"
L["Show Overshield Glow"] = "Mostrar brilho de escudo excedente"
L["Show Party/Raid Side Menu"] = "Mostrar menu lateral de Grupo/Raide"
L["Show Pets"] = "Mostrar ajudantes"
L["Show Power Bar"] = "Mostrar barra de poder"
L["Show rested indicators when in a rested area (inn, city)."] = "Mostra indicadores de descanso quando em uma área de descanso (estalagem, cidade)."
L["Show Shadow"] = "Mostrar sombra"
L["Show Spell Name"] = "Mostrar nome do feitiço"
L["Show Stacks"] = "Mostrar aplicações"
L["Show Tank"] = "Mostrar tanque"
L["Show Target Name"] = "Mostrar nome do alvo"
L["Show Text"] = "Mostrar texto"
L["Show the animated ZZZ icon on the player frame."] = "Mostra o ícone animado de ZZZ no quadro do jogador."
L["Show the DF color picker when any addon opens a color picker."] = "Mostra o seletor de cores do DF quando qualquer addon abre um seletor de cores."
L["Show the login message"] = "Mostrar mensagem de login"
L["Show Timer"] = "Mostrar temporizador"
L["Show Untargeted Casts"] = "Mostrar conjurações sem alvo"
L["Show When Missing"] = "Mostrar quando ausente"
L["Show X Mark"] = "Mostrar marca X"
L["Show:"] = "Exibir:"
L["Showing %d of %d effects. Untick any you don't want this indicator to show."] = "Exibindo %d de %d efeitos. Desmarque os que você não quer que este indicador mostre."
L["Shows a bar on each icon that drains with the aura's remaining time."] = "Mostra uma barra em cada ícone que esvazia conforme o tempo restante da aura."
L["Shows a bar when an enemy is casting a spell targeting a party/raid member."] = "Mostra uma barra quando um inimigo está conjurando um feitiço mirando em um membro do grupo/raide."
L["Shows a border ring around the entire frame when a boss debuff is active."] = "Mostra um anel de borda ao redor de todo o quadro quando uma penalidade de chefe está ativa."
L["Shows a colored border/glow when a dispellable debuff is present."] = "Mostra uma borda/brilho colorido quando uma penalidade dissipável está presente."
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "Mostra um brilho na vida máxima quando a absorção excede o limite de restrição."
L["Shows a group member's ping on the frame of the unit they pinged."] = "Mostra a ping de um membro do grupo no quadro da unidade que ele sinalizou."
L["Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."] = "Mostra um código curto de letra em cada penalidade para seu tipo de dissipação — Ma para Magia, Ve para Veneno, e assim por diante. Usa a própria terminologia do jogo no seu idioma."
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "Mostra um ícone quando um inimigo está lançando um feitiço que tem como alvo um membro do grupo/raide."
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "Mostra um ícone quando membros do grupo têm uma recarga defensiva ativa (Supressão de Dor, Cascaferro, etc.)."
L["Shows crossed swords on a party/raid member who is in combat."] = "Mostra espadas cruzadas em um membro do grupo/raide que está em combate."
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "Mostra efeitos que reduzem a cura recebida (como acúmulos de Necrótica)."
L["Shows icon when party members are missing raid buffs."] = "Mostra um ícone quando membros do grupo estão sem os bônus de raide."
L["Shows incoming targeted spells on YOU in the center of your screen."] = "Mostra feitiços direcionados a VOCÊ no centro da tela."
L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "É exibido em um membro do grupo/raide amigável que está carregando um objetivo de campo de batalha (bandeira, orbe). Ativo somente dentro de campos de batalha."
L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "Mostra a roda de ping e o menu de gerenciamento de grupo quando os quadros da Blizzard estão desativados."
L["Shows the ping wheel & party management menu."] = "Mostra a roda de ping e o menu de gerenciamento de grupo."
L["Sides Axis"] = "Eixo dos lados"
L["Sides Only"] = "Somente os lados"
L["Single Select"] = "Seleção única"
L["Size"] = "Tamanho"
L["Size & Orientation"] = "Tamanho e orientação"
L["Size & Spacing"] = "Tamanho e espaçamento"
L["Size Step"] = "Fator de tamanho"
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."] = "Ajusta o tamanho de cada quadro de ajudante ao do seu dono, para que o par permaneça alinhado quando você redimensionar os quadros de unidade. O controle deslizante de Altura abaixo fica acinzentado enquanto isso estiver ativado."
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."] = "Ajusta o tamanho de cada quadro de ajudante ao do seu dono, para que o par permaneça alinhado quando você redimensionar os quadros de unidade. O controle deslizante de Largura abaixo fica acinzentado enquanto isso estiver ativado."
L["Skip for now"] = "Pular por agora"
L["Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."] = "Ignora o destaque em tanques do seu grupo — eles devem ter ameaça, então destacá-los é apenas ruído. Todos os outros continuam sendo exibidos."
L["Skyfury (Shaman)"] = "Fúria Celeste (Xamã)"
L["Smart Res:"] = "Ressurreição inteligente:"
L["Smart Resurrection"] = "Ressurreição inteligente"
L["Smooth"] = "Suave"
L["Smooth Bar Animation"] = "Animação de barra suave"
L["Snap to Grid"] = "Ajustar à grade"
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "Encaixa tamanhos e bordas em pixels exatos para uma renderização nítida."
L["Solid"] = "Sólido"
L["Solid (BLEND)"] = "Sólido (BLEND)"
L["Solid Border"] = "Borda sólida"
L["Solid Square"] = "Quadrado sólido"
L["Solo Mode"] = "Modo solo"
L["Solo mode %s"] = "Modo solo %s"
L["Solo Mode: Show your player frame when not in a group."] = "Modo solo: mostra seu quadro de jogador quando não estiver em um grupo."
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Alguns atalhos usam feitiços que
não estão disponíveis para sua classe
ou especialização atual.]=]
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Alguns atalhos usam feitiços que
não estão disponíveis para sua classe
ou especialização atual.]=]
L["Sort by Class (within role)"] = "Ordenar por classe (dentro da função)"
L["Sort Order"] = "Ordem de ordenação"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Ordena os membros do grupo por função, classe e nome.

Ordem de ordenação: Posição própria > Função > Classe > Nome]=]
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Ordena os membros do grupo por função, classe e nome.

Ordem de ordenação: Posição própria > Função > Classe > Nome]=]
L["Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."] = "Ordena suas próprias auras antes das de outros jogadores. Indisponível em Padrão (que já mostra as suas primeiro) e em Ordem de Aplicação (que mantém uma ordem fixa)."
L["Sorted with Group"] = "Ordenado com o grupo"
L["Sorting"] = "Ordenação"
L["Sound"] = "Som"
L["Sound Alert"] = "Alerta sonoro"
L["Sound Alerts"] = "Alertas sonoros"
L["Sound alerts only work when you are in a group."] = "Os alertas sonoros só funcionam quando você está em um grupo."
L["Sound alerts play when anyone gains this buff, including your own casts."] = "Os alertas sonoros tocam quando qualquer pessoa ganha este bônus, incluindo suas próprias conjurações."
L["Sound Channel"] = "Canal de som"
L["Sound Effects"] = "Efeitos sonoros"
L["Sound file could not be played: %s"] = "O arquivo de som não pôde ser reproduzido: %s"
L["Source"] = "Origem"
L["Source Mode"] = "Modo de origem"
L["Spacing"] = "Espaçamento"
L["Spacing X"] = "Espaçamento X"
L["Spacing Y"] = "Espaçamento Y"
L["Spark"] = "Faísca"
L["Spec Default"] = "Padrão da especialização"
L["Spec:"] = "Especialização:"
L["Specialization"] = "Especialização"
L["Specialization data not available."] = "Dados de especialização não disponíveis."
L["Spell database may be outdated."] = "O banco de dados de feitiços pode estar desatualizado."
L["Spell database: %s (build %d)"] = "Banco de dados de feitiços: %s (build %d)"
L["Spell Group"] = "Grupo de feitiço"
L["Spell Icon"] = "Ícone do feitiço"
L["Spell ID"] = "ID do feitiço"
L["Spell IDs: %s"] = "IDs de feitiço: %s"
L["Spell Name"] = "Nome do feitiço"
L["Spell Name Position"] = "Posição do nome do feitiço"
L["Spell:"] = "Feitiço:"
L["Spells"] = "Feitiços"
L["Spells flagged as important by Blizzard."] = "Feitiços marcados como importantes pela Blizzard."
L["Spells you choose yourself"] = "Feitiços que você escolhe"
L["Split (Mine + Others)"] = "Dividido (Minhas + de outros)"
L["Square"] = "Quadrado"
L["Square Color"] = "Cor do quadrado"
L["Stack Anchor"] = "Âncora de aplicações"
L["Stack Count"] = "Contagem de aplicações"
L["Stack Font"] = "Fonte das aplicações"
L["Stack Gained"] = "Aplicação ganha"
L["Stack Minimum"] = "Mínimo de aplicações"
L["Stack Offset X"] = "Deslocamento X das aplicações"
L["Stack Offset Y"] = "Deslocamento Y das aplicações"
L["Stack Outline"] = "Contorno das aplicações"
L["Stack Scale"] = "Escala das aplicações"
L["Stack Text"] = "Texto das aplicações"
L["Stack Text Color"] = "Cor do texto das aplicações"
L["Standalone"] = "Independente"
L["Standard"] = "Padrão"
L["Standard buff visibility is managed on the Buff Bar page."] = "A visibilidade de bônus padrão é gerenciada na página da Barra de Bônus."
L["Standard Buffs"] = "Bônus padrão"
L["Standard Buffs are also visible on frames."] = "Os bônus padrão também estão visíveis nos quadros."
L["Star"] = "Estrela"
L["START"] = "INICIAR"
L["Start"] = "Início"
L["Start (Left/Top)"] = "Início (Esquerda/Superior)"
L["Start = Left/Top, End = Right/Bottom depending on direction."] = "Início = Esquerda/Superior, Fim = Direita/Inferior dependendo da direção."
L["Start Delay (sec)"] = "Atraso inicial (seg)"
L["Start of Group"] = "Início do grupo"
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[Início: acima/à esquerda dos grupos.
Centro: meio do grupo.
Fim: abaixo/à direita dos grupos.]=]
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[Início: acima/à esquerda dos grupos.
Centro: meio do grupo.
Fim: abaixo/à direita dos grupos.]=]
L["Starts at"] = "Começa em"
L["Starts with"] = "Começa com"
L["Starts with: matches any character whose name begins with this text."] = "Começa com: corresponde a qualquer personagem cujo nome comece com este texto."
L["State Overrides"] = "Substituições de estado"
L["Static"] = "Estático"
L["Static (No Reorder)"] = "Estático (sem reordenação)"
L["Status"] = "Status"
L["Status Icon Text Settings"] = "Configurações do Texto do Ícone de Status"
L["Status Icons"] = "Ícones de status"
L["Status Text"] = "Texto de Status"
L["Status Text (Dead/Offline)"] = "Texto de status (Morto/Desconectado)"
L["Status Text Alpha"] = "Opacidade do texto de status"
L["Step %d of %d"] = "Etapa %d de %d"
L["Step 1: Click here with desired key combo"] = "Etapa 1: Clique aqui com a combinação de teclas desejada"
L["Step 2: Select Action"] = "Etapa 2: Selecione a ação"
L["Step 3: Combat Condition (optional)"] = "Etapa 3: Condição de combate (opcional)"
L["Step Editor"] = "Editor de etapas"
L["Step ID"] = "ID da etapa"
L["Steps"] = "Etapas"
L["steps"] = "degraus"
L["Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."] = "Impede que os bônus de raide rastreados aqui também ocupem um slot na fileira de bônus normal, para que o ícone de bônus ausente seja o único lugar onde apareçam."
L["Style"] = "Estilo"
L["Suffix"] = "Sufixo"
L["Summary"] = "Resumo"
L["Summary Step"] = "Etapa de resumo"
L["Summon"] = "Invocação"
L["Summon Icon"] = "Ícone de invocação"
L["Support / diagnostics"] = "Suporte / diagnóstico"
L["Support DandersFrames Development"] = "Apoie o desenvolvimento do DandersFrames"
L["Support DandersFrames on Patreon"] = "Apoie o DandersFrames no Patreon"
L["Support with Patreon"] = "Apoie com o Patreon"
L["Support with PayPal"] = "Apoie com o PayPal"
L["Switched to profile: %s"] = "Trocado para o perfil: %s"
L["Switched to profile: %s (%s)"] = "Mudou para o perfil: %s (%s)"
L["Switches to a second color while the buff is inside its refresh window — the moment when recasting wastes none of the remaining time. The game sets this window per spell, so there is no threshold to choose. Buffs you cannot refresh never have one."] = "Muda para uma segunda cor enquanto o bônus está dentro da sua janela de renovação — o momento em que reconjurar não desperdiça nenhum do tempo restante. O jogo define essa janela por feitiço, então não há limite para escolher. Bônus que não podem ser renovados nunca têm uma."
L["Symbiotic Relationship"] = "Relação simbiótica"
L["Symbol Opacity"] = "Opacidade do símbolo"
L["Symbol Position"] = "Posição do símbolo"
L["Symbol Size"] = "Tamanho do símbolo"
L["Sync"] = "Sincronizar"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Sincronizar as configurações de %s?

Isso copiará as configurações atuais de %s para %s e as manterá sincronizadas.]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Sincronizar as configurações de %s?

Isso copiará as configurações atuais de %s para %s e as manterá sincronizadas.]=]
L["Sync from WoW"] = "Sincronizar do WoW"
L["Sync with %s"] = "Sincronizar com %s"
L["Sync with Raid"] = "Sincronizar com Raide"
L["Sync: %s"] = "Sincronização: %s"
L["Synced with %s"] = "Sincronizado com %s"
L["Synced: %s"] = "Sincronizado: %s"
L["Tank"] = "Tanque"
L["Tank Cooldowns"] = "Recargas (\"cooldowns\") de tanque"
L["Tank Icon Path"] = "Caminho do ícone de tanque"
L["Tank Text"] = "Texto de tanque"
L["Tanking (Red)"] = "Tankando (Vermelho)"
L["Tanking Text"] = "Texto de tankagem"
L["Tanks"] = "Tanques"
L["Target"] = "Alvo"
L["Target Marker Icon"] = "Ícone de marcador de alvo"
L["Target Name"] = "Nome do alvo"
L["Target Name Class Color"] = "Cor de classe do nome do alvo"
L["Target Name Position"] = "Posição do nome do alvo"
L["Target on cast"] = "Definir como alvo ao conjurar"
L["Target Order"] = "Ordem de alvo"
L["Target Type:"] = "Tipo de alvo:"
L["Target Unit"] = "Selecionar unidade"
L["Target unit when click-casting"] = "Definir unidade como alvo ao usar clique-conjuração"
L["Targeted List"] = "Lista de Alvejados"
L["Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"] = "Captura de conjuração da Lista de Alvejados + motivo de conjuração descartada, parada, busca de interruptor"
L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "Lista de Alvejados é um recurso exclusivo de Grupo. Mude para o modo Grupo para configurar. "
L["Targeted Spell Alpha"] = "Opacidade do Feitiço Alvo"
L["Targeted Spell Click-Through"] = "Clique-através de Feitiço Alvo"
L["Targeted Spells"] = "Feitiços Alvo"
L["Targeted Spells (on frames)"] = "Feitiços Alvo (nos quadros)"
L["Targeted Spells can't tell %s apart (identical class/race/sex/role) — their casts won't show on frames."] = "Feitiços Alvo não consegue diferenciar %s (classe/raça/sexo/função idênticos) — suas conjurações não serão exibidas nos quadros."
L["Targeted Spells guesses who an enemy is targeting from their class, role, race, and sex. Members who share all four can't be told apart and won't show an icon."] = "Feitiços Alvo tenta identificar quem um inimigo está mirando com base em classe, função, raça e sexo. Membros que compartilham todos os quatro não podem ser diferenciados e não mostrarão um ícone."
L["Targeted Spells is back"] = "Feitiços Alvo está de volta"
L[ [=[Targeted Spells isn't available on raid frames — too many members share the same class, role, race, and sex to tell them apart.

Personal Targeted Spells still works for casts targeting you.]=] ] = [=[Feitiços Alvo não está disponível nos quadros de raide — muitos membros compartilham a mesma classe, função, raça e sexo para diferenciá-los.
 
Feitiços Alvo Pessoal ainda funciona para conjurações que miram em você.]=]
L["Targeting Fallback:"] = "Alternativa de direcionamento:"
L["Targeting: %s"] = "Direcionamento: %s"
L["Template Name"] = "Nome do modelo"
L["Template:"] = "Modelo:"
L["Templates"] = "Modelos"
L["Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."] = "Os modelos podem ser usados por Grupo, Raide, Layouts Automáticos e Quadros Fixados."
L["Test"] = "Testar"
L["Test Count"] = "Contagem de teste"
L["Test frames stay visible while frames are unlocked - they will hide when you lock."] = "Os quadros de teste permanecem visíveis enquanto os quadros estiverem desbloqueados - eles se ocultarão quando você bloquear."
L["Test Mode"] = "Modo de Teste"
L["Test mode disabled."] = "Modo de teste desativado."
L["Test mode enabled."] = "Modo de teste ativado."
L["Test mode ended — entering combat."] = "Modo de teste encerrado — entrando em combate."
L["Test Mode: %s"] = "Modo de Teste: %s"
L["Text"] = "Texto"
L["Text Alpha"] = "Opacidade do texto"
L["Text Color"] = "Cor do texto"
L["Text Colors:"] = "Cores do texto:"
L["Text Designer"] = "Editor de Texto"
L["Text Designer is disabled"] = "O Editor de Texto está desativado"
L["Text Designer Preset"] = "Predefinição do Editor de Texto"
L["Text Designer render and mirror state"] = "Estado de renderização e espelhamento do Editor de Texto"
L["Text Designer Template"] = "Modelo do Editor de Texto"
L["Text Elements"] = "Elementos de texto"
L["Text Font"] = "Fonte do texto"
L["Text Format"] = "Formato de texto"
L["Text Group"] = "Grupo de texto"
L["Text Groups"] = "Grupos de texto"
L["Text Position"] = "Posição do texto"
L["Text Scale"] = "Escala do texto"
L["Texts"] = "Textos"
L["Texture"] = "Textura"
L["Texture & Colors"] = "Textura e cores"
L["Texture and atlas resolution, including missing-file fallback"] = "Resolução de textura e atlas, incluindo alternativa para arquivo ausente"
L["That binding already exists."] = "Esse atalho já existe."
L["That doesn't look like a filter string."] = "Isso não parece ser uma string de filtro."
L["That filter string is corrupt or incomplete."] = "Essa string de filtro está corrompida ou incompleta."
L["That filter string is too large."] = "Essa string de filtro é muito grande."
L["That's a click casting string. Import it from the Click Casting page instead."] = "Essa é uma string de clique-conjuração. Importe-a pela página de Clique-Conjuração."
L["That's a profile string. Import it from the Profiles page instead."] = "Essa é uma string de perfil. Importe-a pela página de Perfis."
L["That's a setup wizard string, not a filter."] = "Essa é uma string do assistente de configuração, não um filtro."
L["The Aura Designer bar."] = "A barra do Editor de Auras."
L["The binding will be saved, but it will not trigger in-game."] = "O atalho será salvo, mas não será acionado no jogo."
L["The Buff Bar picks its own filters, on its own page."] = "A Barra de Bônus escolhe seus próprios filtros, em sua própria página."
L["The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."] = "A barra de bônus exibe auras. O Editor de Auras faz o quadro reagir a elas — recolorir a barra de vida, contornar o quadro, piscar um ícone no canto, tocar um som. Por feitiço, ou por filtro."
L["The Defensive Icon picks its own filters, on its own page."] = "O Ícone Defensivo escolhe seus próprios filtros, em sua própria página."
L["The expiry border and tint always step between colors."] = "A borda e o tingimento de expiração sempre mudam de cor em degraus."
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = "A primeira imagem mostra a borda da sobreposição ativa em um quadro. A segunda mostra apenas o ícone padrão de penalidade de chefe."
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[A sobreposição de borda do quadro é renderizada inteiramente pela Blizzard e possui algumas particularidades visuais que não podem ser corrigidas:

%sbordas laranja%s aparecerão para penalidades de chefe que %snão são dissipáveis%s. Apenas penalidades dissipáveis mostram a borda colorida padrão.

O texto flutuante de %scontador de aplicações%s pode aparecer no quadro, separado do ícone. 

A sobreposição não é uma solução perfeita e pode parecer irregular em alguns encontros. Ative por sua conta e risco.]=]
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[A sobreposição de borda do quadro é renderizada inteiramente pela Blizzard e possui algumas particularidades visuais que não podem ser corrigidas:

%sbordas laranja%s aparecerão para penalidades de chefe que %snão são dissipáveis%s. Apenas penalidades dissipáveis mostram a borda colorida padrão.

O texto flutuante de %scontador de aplicações%s pode aparecer no quadro, separado do ícone. 

A sobreposição não é uma solução perfeita e pode parecer irregular em alguns encontros. Ative por sua conta e risco.]=]
L["The frame position is overridden in this layout."] = "A posição do quadro é substituída neste layout."
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[O novo perfil altera quais modos de quadro estão ativados. É necessário recarregar a interface para aplicar isso.
 
Recarregar agora?]=]
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[O novo perfil altera quais modos de quadro estão ativados. É necessário recarregar a interface para aplicar isso.
 
Recarregar agora?]=]
L["The one-line greeting printed to chat when you log in. Takes effect at your next login."] = "A saudação de uma linha exibida no chat quando você entra no jogo. Terá efeito no seu próximo login."
L["The same frame changes, driven by a whole filter"] = "As mesmas alterações de quadro, controladas por um filtro inteiro"
L["The shape each line of frames takes. Rows run left to right, Columns run top to bottom."] = "O formato que cada linha de quadros assume. Linhas correm da esquerda para a direita, Colunas correm de cima para baixo."
L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = "O formato que cada grupo de raide assume. Colunas empilham os cinco jogadores para baixo e distribuem os grupos lado a lado; Linhas os organizam de lado e empilham os grupos para baixo. A configuração 'Grupos antes da quebra' abaixo conta os GRUPOS, não os jogadores."
L["The spell's own artwork"] = "A própria arte do feitiço"
L["The Targeted List is a party-only feature, so it does nothing in raid mode."] = "A Lista de Alvejados é um recurso exclusivo de Grupo, então não faz nada no modo Raide."
L["Theme Color:"] = "Cor do tema:"
L["These categories are Blizzard's and cannot be edited."] = "Essas categorias são da Blizzard e não podem ser editadas."
L["These defaults apply to all text elements that haven't been individually customized."] = "Esses padrões se aplicam a todos os elementos de texto que não foram personalizados individualmente."
L["These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."] = "Esses efeitos começam com uma explosão única antes de entrarem em seu ciclo. Ative isso para pular a explosão e ir direto para o ciclo."
L["These indicators trigger no matter who casts the buff."] = "Esses indicadores são acionados não importa quem conjure o bônus."
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "Essas configurações se aplicam ao usar o estilo de contorno 'Sombra'. Use deslocamentos maiores para sombras mais dramáticas."
L["Thick"] = "Grosso"
L["Thick Outline"] = "Contorno grosso"
L["Thickness"] = "Espessura"
L["Thin"] = "Fino"
L["This allows normal clicking on unit frames to select targets while traveling."] = "Isso permite o clique normal nos quadros de unidade para selecionar alvos enquanto viaja."
L["This aura's border always shows. Priority still applies to its other effects."] = "A borda desta aura sempre é exibida. A prioridade ainda se aplica aos seus outros efeitos."
L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "Este amigo do Battle.net não pôde ser correspondido após uma atualização. Remova esta regra e adicione-o novamente."
L["This built-in filter has been changed from its defaults."] = "Este filtro integrado foi alterado em relação ao padrão."
L["This category can fill the log very quickly, burying the entries you are looking for."] = "Esta categoria pode encher o registro rapidamente, enterrando as entradas que você está procurando."
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[Este recurso adiciona uma borda ao redor de todo o quadro de unidade quando penalidades de chefe de aura privada estão ativas.

Importante: a borda aparecerá para TODAS as penalidades de chefe, não apenas as dissipáveis. Penalidades não dissipáveis mostram uma borda sólida.

A aparência da borda é controlada pela Blizzard e não pode ser personalizada — apenas o tamanho pode ser ajustado.

Gostaria de configurar este recurso agora?]=]
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[Este recurso adiciona uma borda ao redor de todo o quadro de unidade quando penalidades de chefe de aura privada estão ativas.

Importante: a borda aparecerá para TODAS as penalidades de chefe, não apenas as dissipáveis. Penalidades não dissipáveis mostram uma borda sólida.

A aparência da borda é controlada pela Blizzard e não pode ser personalizada — apenas o tamanho pode ser ajustado.

Gostaria de configurar este recurso agora?]=]
L["This filter is empty."] = "Este filtro está vazio."
L["This filter was exported by a newer version of DandersFrames."] = "Este filtro foi exportado por uma versão mais recente do DandersFrames."
L["This game build does not support refresh-window highlights."] = "Esta build do jogo não suporta destaques de janela de renovação."
L["This includes druid flight form, but not ground mounts."] = "Isso inclui a forma de voo de druida, mas não montarias terrestres."
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "Esta é uma lista selecionada pela Blizzard. Feitiços adicionais não podem ser incluídos, pois estes são os únicos feitiços permitidos pela Blizzard. Se mais forem permitidos no futuro, serão adicionados a esta lista."
L["This is a World of Warcraft client limitation, not an addon bug."] = "Esta é uma limitação do cliente do World of Warcraft, não um bug do addon."
L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "Isso apenas altera quem controla os nomes nos quadros do DandersFrames - você pode alterar isso depois nas configurações de Apelidos."
L["this option"] = "esta opção"
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "Esta sobreposição é renderizada pela Blizzard e possui personalização limitada. É separada da sobreposição do DandersFrames acima."
L["This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."] = "Esta página projeta %s — listas dos bônus que você quer ver. Altere o que está nos nossos integrados, ou crie o seu próprio. Depois escolha os que você quer em %s, em %s, ou em %s. %s são da Blizzard — não podem ser editados, e você os escolhe na página %s."
L["This page has an overridden setting."] = "Esta página tem uma configuração substituída."
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Este perfil foi criado para %s%s%s.
Alguns atalhos podem não ser compatíveis com %s%s%s.]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Este perfil foi criado para %s%s%s.
Alguns atalhos podem não ser compatíveis com %s%s%s.]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "Esta configuração difere do valor do perfil global. Clique no botão de redefinir para reverter."
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "Esta configuração está sendo substituída pelo perfil de layout automático ativo. Para alterá-la, edite o perfil na aba Layouts Automáticos."
L["This spell has %d spell IDs. Click to choose which ones to track."] = "Este feitiço tem %d IDs de feitiço. Clique para escolher quais rastrear."
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "Esta etapa mostra automaticamente uma revisão de todas as respostas do usuário. É sempre a última etapa."
L["This warning will not appear again after confirming."] = "Este aviso não aparecerá novamente após a confirmação."
L["This will capture %s everywhere — even away from the frames — and replace its current action:"] = "Isso capturará %s em todos os lugares — mesmo longe dos quadros — e substituirá sua ação atual:"
L["This will clear all of your custom blacklist toggles."] = "Isso limpará todas as suas alternâncias personalizadas de lista negra."
L["Threat %"] = "% de ameaça"
L["Threat & Range"] = "Ameaça e alcance"
L["Threat Colors"] = "Cores de ameaça"
L["Threat on Current Target"] = "Ameaça no alvo atual"
L["Threshold Mode"] = "Modo de limite"
L["Tier Set Auras"] = "Auras do conjunto de nível (\"tier\")"
L["Time Remaining"] = "Tempo restante"
L["Timer"] = "Cronômetro"
L["Timer Text"] = "Texto do cronômetro"
L["Timing"] = "Tempo"
L["Tint"] = "Tonalidade"
L["Tint Color"] = "Cor da tonalidade"
L["Tint Entire Bar"] = "Tingir barra inteira"
L["Tint Opacity"] = "Opacidade da tonalidade"
L["Tip"] = "Dica"
L["Tip: Check 'Create New Profile' to import without affecting your current settings."] = "Dica: marque 'Criar novo perfil' para importar sem afetar suas configurações atuais."
L["Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."] = "Dica: para o resultado mais nítido nesta resolução, defina sua Escala de Interface para %.4f — digite /console UIScale %.4f para aplicá-la (pode estar abaixo do mínimo do controle deslizante do jogo)."
L["To blacklist specific auras, see the Aura Blacklist tab."] = "Para colocar auras específicas na lista negra, veja a aba Lista negra de auras."
L[ [=[to customise
this profile's settings]=] ] = [=[para personalizar
as configurações deste perfil]=]
L[ [=[to customise
this profile's settings]=] ] = [=[para personalizar
as configurações deste perfil]=]
L["To fix the ElvUI compatibility issue:"] = "Para corrigir o problema de compatibilidade com o ElvUI:"
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "Para reposicionar: destrave os quadros (/df unlock) e arraste o movimentador."
L["Toggle Solo Mode"] = "Alternar modo solo"
L["Toggle Test Mode"] = "Alternar Modo de Teste"
L["toggle the test mode panel"] = "alternar o painel do modo de teste"
L["Too many combinations (%d). Simplify the conditions."] = "Muitas combinações (%d). Simplifique as condições."
L["Too many to show here."] = "Muitos para exibir aqui."
L["Tooltips"] = "Dicas"
L["Top"] = "Parte superior"
L["Top Center"] = "Superior centro"
L["Top Edge"] = "Borda superior"
L["Top Left"] = "Superior esquerdo"
L["Top Right"] = "Superior direito"
L["Top to Bottom"] = "De cima para baixo"
L["Total:"] = "Total:"
L["Tracing is in the debug console - enable the COLORPICKER category."] = "O rastreamento está no console de depuração - ative a categoria COLORPICKER."
L["Track Highest Duration"] = "Rastrear maior duração"
L["Track Lowest Duration"] = "Rastrear menor duração"
L["Tracked IDs"] = "IDs rastreados"
L["Tracking %d auras."] = "Rastreando %d auras."
L["Tracking every buff."] = "Rastreando todos os bônus."
L["Trigger"] = "Gatilho"
L["Trigger Mode"] = "Modo de gatilho"
L["TRIGGERED BY"] = "ACIONADO POR"
L["Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."] = "Corta o tamanho correspondente em todos os lados. Use para contornar um indicador de borda do Editor de Auras, do qual o recuo de borda do próprio quadro não tem conhecimento. Valores negativos empurram a barra para fora, além da borda da barra de vida."
L["Trinkets & Items"] = "Berloques e itens"
L["Truncate Mode"] = "Modo de truncamento"
L["Truncation"] = "Truncamento"
L["Turn it on only while reproducing the bug it relates to."] = "Ative apenas ao reproduzir o bug relacionado."
L["Turn on Others Only for an effect to ignore your own casts."] = "Ative Somente de Outros para um efeito ignorar suas próprias conjurações."
L["Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."] = "Ativa todas as categorias, exceto as ruidosas, que registram muitas linhas por quadro durante o layout e a ordenação."
L["Type"] = "Tipo"
L["Type /dfarena again to disable"] = "Digite /dfarena novamente para desativar"
L["Type:"] = "Tipo:"
L["UI Scale:"] = "Escala da interface:"
L["Unbind"] = "Desvincular"
L["Uncategorised Buffs"] = "Bônus sem categoria"
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "Categorias desmarcadas não são registradas de forma alguma. Desative categorias ruidosas antes de reproduzir um bug para manter o buffer focado."
L["under %d%%"] = "abaixo de %d%%"
L["under %ds"] = "abaixo de %ds"
L["Uninterruptible Color"] = "Cor de não interrompível"
L["Unit Frame"] = "Quadro de unidade"
L["Unit Frame Sorting"] = "Ordenação do quadro de unidade"
L["Unit Selection"] = "Seleção de unidade"
L["Units"] = "Unidades"
L["Units + %"] = "Unidades + %"
L["Units at or above this health percent are faded."] = "Unidades com essa porcentagem de vida ou acima dela desaparecem."
L["Units Per Column"] = "Unidades por coluna"
L["Units Per Row"] = "Unidades por linha"
L["Unknown"] = "Desconhecido"
L["Unknown error"] = "Erro desconhecido"
L["unknown error"] = "erro desconhecido"
L["unknown ID"] = "ID desconhecido"
L["Unknown Item"] = "Item desconhecido"
L["Unknown Spell"] = "Feitiço desconhecido"
L["Unlock"] = "Destravar"
L["Unlock Frames"] = "Destravar quadros"
L["Unlock this layout's frames to drag them. Changes save to this layout."] = "Desbloqueie os quadros deste layout para arrastá-los. As alterações são salvas neste layout."
L["Unlock to Move"] = "Desbloquear para mover"
L["Unnamed"] = "Sem nome"
L["Unsupported Game Version"] = "Versão do jogo não suportada"
L["Up"] = "Cima"
L["Updated %d macro(s)."] = "%d macro(s) atualizada(s)."
L["Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."] = "Atualiza instantaneamente, inclusive em combate e Mítico+. Cada bônus rastreado que estiver ausente mostra seu próprio ícone."
L["Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"] = "Uso: /df clearoverride <chave|prefixo|all>  (veja /df debug overrides para as chaves)"
L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "Uso: /df clearoverride <chave|prefixo|all>  (veja /df overrides para as chaves)"
L["Use "] = "Usar "
L["Use"] = "Usar"
L["USE"] = "USAR"
L["Use %s"] = "Usar %s"
L["Use %s nicknames"] = "Usar apelidos de %s"
L["Use /df debug overrides for the full list — active layout, or Edit one to inspect it."] = "Use /df debug overrides para a lista completa — layout ativo, ou edite um para inspecioná-lo."
L["Use /df overrides for full details in chat"] = "Use /df overrides para detalhes completos no chat"
L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "Use /df overrides para a lista completa — layout ativo, ou edite um para inspecioná-lo."
L["Use Class Color"] = "Usar cor da classe"
L["Use Current (%s)"] = "Usar atual (%s)"
L["Use Current Value"] = "Usar valor atual"
L["Use Custom Colors"] = "Usar cores personalizadas"
L["Use Custom Pip Color"] = "Usar cor personalizada dos Pips"
L["Use DandersFrames"] = "Usar DandersFrames"
L["Use DF Color Picker"] = "Usar seletor de cores DF"
L["Use DF Color Picker for All Addons"] = "Usar seletor de cores DF para todos os addons"
L["Use Existing"] = "Usar existente"
L["Use FrameSort Addon"] = "Usar addon FrameSort"
L["Use Group-Based Layout"] = "Usar layout baseado em grupo"
L["Use In-Combat Fade In Instances"] = "Usar desaparecimento de combate em instâncias"
L["Use recommended defaults"] = "Usar padrões recomendados"
L["Use Role Color"] = "Usar cor de função"
L["Use Seconds Instead of Percent"] = "Usar segundos em vez de porcentagem"
L["Use the + button above to add your first element."] = "Use o botão + acima para adicionar seu primeiro elemento."
L["Used by: %s"] = "Usado por: %s"
L["Uses a single border per frame. Highest priority wins."] = "Usa uma única borda por quadro. A maior prioridade prevalece."
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "Usa rastreamento de conjuração para identificar feitiços que o WoW marca como secretos. Rastreia apenas suas próprias conjurações."
L["Uses party frame settings/position"] = "Usa as configurações/posição do quadro de grupo"
L["Using highest duration trigger"] = "Usando o gatilho de maior duração"
L["Using lowest duration trigger"] = "Usando o gatilho de menor duração"
L["Using spec default"] = "Usando o padrão da especialização"
L["Utility"] = "Utilidade"
L["v%s loaded. %s/df%s for settings, %s/df help%s for commands."] = "v%s carregado. %s/df%s para configurações, %s/df help%s para comandos."
L["v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."] = "v%s carregado. Digite %s/df%s para configurações, %s/df resetgui%s se a janela estiver fora da tela."
L["Valid range"] = "Intervalo válido"
L["Value:"] = "Valor:"
L["Vehicle"] = "Veículo"
L["Vehicle Icon"] = "Ícone de veículo"
L["Vertical"] = "Vertical"
L["Vertical Spacing"] = "Espaçamento vertical"
L["View Imported Macro"] = "Ver macro importada"
L["Visibility"] = "Visibilidade"
L["Volume"] = "Volume"
L["Waiting for this player to accept the resurrection."] = "Aguardando este jogador aceitar a ressurreição."
L["Warlock"] = "Bruxo"
L["Warn About Untrackable Duplicates"] = "Avisar sobre duplicatas não rastreáveis"
L["Warning"] = "Aviso"
L["Warning Ping"] = "Ping de aviso"
L["Warning Sign"] = "Sinal de aviso"
L["WARNING: This will permanently overwrite settings in your '"] = "AVISO: isso substituirá permanentemente as configurações no seu '"
L["Warnings + Errors"] = "Avisos + Erros"
L["Warrior"] = "Guerreiro"
L["Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."] = "Observa qualquer bônus de raide que sua própria classe forneça, e o acompanha quando você troca de personagem. Desative para escolher manualmente os bônus a observar abaixo."
L["Weight"] = "Peso"
L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = "O que acontece quando seus grupos se quebram em mais de uma linha. Requer que a Ancoragem dos grupos esteja em uma posição central. Padrão: todos os grupos permanecem centralizados juntos, então se deslocam lateralmente conforme a raide se enche. Fixo: os primeiros grupos permanecem no lugar, e grupos extras aparecem de um dos lados deles."
L["What should '%s' do with this setting?"] = "O que '%s' deve fazer com esta configuração?"
L["What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."] = "A que a dica de ferramenta se anexa. Padrão do Jogo devolve ao próprio posicionamento da Blizzard; Cursor segue o mouse; Quadro de Unidade a fixa ao quadro sobre o qual você está passando o mouse."
L["What to Export"] = "O que exportar"
L["What to Import"] = "O que importar"
L["When \"%s\" selected:"] = "Quando \"%s\" estiver selecionado:"
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "Quando a detecção automática estiver DESATIVADA, selecione manualmente quais bônus de raide monitorar."
L["When disabled: Click spell to open Binding Editor."] = "Quando desativado: clique no feitiço para abrir o Editor de Atalhos."
L["When enabled, a new profile will be automatically"] = "Quando ativado, um novo perfil será automaticamente"
L["When enabled, all pips use a single custom color instead of the class-specific default."] = "Quando ativado, todos os pips usam uma única cor personalizada em vez da cor padrão específica da classe."
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "Quando ativado, todos os ícones de função são mostrados fora de combate. Os filtros abaixo se aplicam somente durante o combate."
L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "Quando ativado, usar clique-conjuração em um feitiço em um quadro também torna essa unidade seu alvo. Atalhos individuais podem substituir isso no editor de atalhos."
L["When enabled, click-casting bindings will be"] = "Quando ativado, os atalhos de clique-conjuração serão"
L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "Quando ativado, os atalhos de clique-conjuração serão temporariamente desativados enquanto você estiver voando."
L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "Quando ativado, os atalhos de clique-conjuração serão temporariamente desativados enquanto você estiver montado ou na forma de voo de druida."
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "Quando ativado, o Masque personaliza os ícones e bordas das auras. As configurações de borda do DF serão desativadas."
L["When enabled, shows incoming heals even if they would overheal."] = "Quando ativado, mostra as curas recebidas mesmo que resultem em excedente."
L["When enabled, the group you are in will always be displayed first."] = "Quando ativado, o grupo em que você está sempre será exibido primeiro."
L["When enabled: Click spell, press key to bind instantly."] = "Quando ativado: clique no feitiço e pressione uma tecla para vincular instantaneamente."
L["when switching to this spec"] = "ao mudar para esta especialização"
L["When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."] = "Quando esta dica de ferramenta aparece enquanto você está em combate, independentemente da configuração de fora de combate. Defina isso como Nunca e nenhuma tecla a revelará durante a luta. Pressionar ou soltar uma tecla de Segurar enquanto já está passando o mouse faz a dica de ferramenta reagir imediatamente."
L["When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."] = "Quando esta dica de ferramenta aparece enquanto você está fora de combate. Sempre a exibe ao passar o mouse; uma opção de Segurar exige aquela tecla; Nunca a suprime."
L["When using any spell binding on a dead target,"] = "Ao usar qualquer atalho de feitiço em um alvo morto,"
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "Quando você entra em um conteúdo correspondente, as substituições do layout são aplicadas sobre suas configurações globais. Se nenhum layout corresponder, as configurações globais são usadas como estão."
L["Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."] = "De onde vem a cor da borda. Estático usa a cor abaixo; Classe e Função a leem da unidade, para que a borda indique quem você está olhando sem precisar ler o nome."
L["Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."] = "Onde o tingimento colorido fica no quadro. Completo cobre a barra inteira; as opções de borda deixam o meio livre para que você ainda consiga ler a vida e o texto por baixo."
L["Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."] = "Onde a exibição de dissipação fica em relação aos outros elementos do quadro. Aumente para desenhar sobre absorções e previsão de cura, diminua para ficar abaixo delas. Mostrar Apenas na Vida Atual ignora isso e sempre fica abaixo delas."
L["Where this applies"] = "Onde isso se aplica"
L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "Em qual canal de áudio os sons de alerta são reproduzidos. Geral mantém os alertas audíveis mesmo com Efeitos sonoros ou Música mudos."
L["Which aura data source would you like to use?"] = "Qual fonte de dados de aura você gostaria de usar?"
L["Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."] = "De qual canto da área de quadros os grupos partem, e para que lado se preenchem. A área é sempre dimensionada para os oito grupos, então o espaço não utilizado fica do lado oposto."
L["Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."] = "De qual extremidade de um grupo seus jogadores se preenchem. Um grupo com menos de cinco jogadores deixa seu espaço vazio na extremidade oposta."
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."] = "Quais filtros uma exibição usa é por modo, então Grupo e Raide mantêm escolhas separadas. Os feitiços de um filtro personalizado são compartilhados por todos os perfis da conta."
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."] = "Quais filtros uma exibição usa é por modo, então Grupo e Raide mantêm escolhas separadas. O que um filtro CONTÉM não é por modo: editar seus feitiços altera ambos."
L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "Quais curas recebidas a barra exibe: todas as fontes, apenas as suas, ou apenas de outros."
L["Which part of the element the text is pinned to. Offset X and Y then nudge it from there."] = "A qual parte do elemento o texto está fixado. Deslocamento X e Y então o ajustam a partir daí."
L["Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."] = "De qual ponto da coisa acima a dica de ferramenta é pendurada. Fica acinzentado em Padrão do Jogo, porque a Blizzard é quem a posiciona."
L["Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."] = "De que lado dos seus quadros de grupo ou raide o bloco de ajudantes inteiro fica. Use os deslocamentos abaixo para ajustá-lo a partir daí."
L["While editing, each setting shows its override status:"] = "Durante a edição, cada configuração mostra seu status de substituição:"
L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "Enquanto estiver em um grupo de raide, você só pode editar o layout ativo. Saia do grupo de raide para editar outros layouts."
L["White"] = "Branco"
L["Whitelist buffs take priority for the expiring indicator."] = "Bônus na lista branca têm prioridade para o indicador de expiração."
L["WHITELISTED"] = "NA LISTA BRANCA"
L["Whole Alpha Pulse"] = "Pulso de opacidade do quadro inteiro"
L["Width"] = "Largura"
L["Width / Length"] = "Largura / Comprimento"
L["Will auto-create on switch"] = "Será criado automaticamente ao trocar"
L["Will replace existing Mythic layout"] = "Substituirá o layout Mítico existente"
L["Wipe"] = "Limpar"
L["Wizard"] = "Assistente"
L["Wizard '%s' saved!"] = "Assistente '%s' salvo!"
L["Wizard Builder"] = "Construtor de assistente"
L["Wizard Details"] = "Detalhes do assistente"
L["Wizard Name:"] = "Nome do assistente:"
L["Works when hovering frames. Action bars work when not hovering."] = "Funciona ao passar o mouse sobre os quadros. As barras de ação funcionam quando o mouse não está sobre eles."
L["World bosses, outdoor raids (1-40)"] = "Chefes Mundiais, raides exterior (1-40) "
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = "Gostaria de manter os ícones padrão junto do Designer de Aura, ou troca-los completamente?"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = "Gostaria de manter os ícones padrão junto do Designer de Aura, ou troca-los completamente?"
L["Would you like to set up your aura filters?"] = "Gostaria de configurar seus filtros de aura?"
L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "O WoW 12.0.5 removeu o acesso de addons aos dados de aura dos quadros de grupo da Blizzard. A fonte da Blizzard não está mais disponível; o DandersFrames mudou automaticamente para a API Direta."
L["Wrap"] = "Quebra de linha"
L["Wrap Spacing"] = "Espaçamento de quebra"
L["X Color"] = "X Cor"
L["X Mark"] = "X Marca"
L["X Position"] = "Posição X"
L["X Size"] = "X Tamanho"
L["Y Position"] = "Posição Y"
L["Yellow"] = "Amarelo"
L["Yellow=high, Orange=highest, Red=tanking."] = "Amarelo=Alto, LAranja=Muito Alto, Vermelho=Tankando."
L["Yes"] = "Sim"
L["Yes, set it up"] = "Sim, configure-o"
L["You already have a filter with that name. Name the imported filter:"] = "Você já tem um filtro com esse nome. Nomeie o filtro importado:"
L["You already have a filter with these spells: \"%s\". Import a separate copy anyway?"] = "Você já tem um filtro com esses feitiços: \"%s\". Importar uma cópia separada mesmo assim?"
L["You are not in a guild."] = "Você não está em um grêmio."
L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."] = "Você pode ativar ou desativar os feitiços exibidos, mas não adicionar novos. Crie um filtro personalizado para adicionar os seus próprios."
L["You can re-enable this warning by typing: /df debug cc resetconflict"] = "Você pode reativar este aviso digitando: /df debug cc resetconflict"
L["Your bindings were copied to this new profile. You can customize it in the Profiles tab."] = "Seus atalhos foram copiados para este novo perfil. Você pode personalizá-lo na aba Perfis."
L["Your nickname (broadcast)"] = "Seu apelido (transmissão)"
L["YOUR PROFILES"] = "SEUS PERFIS"
L["Your UI Scale is already pixel-perfect for this resolution."] = "Sua Escala de Interface já está perfeita para esta resolução."
L["Z to A"] = "Z ao A"
L["Zoom Icon"] = "Ampliar ícone"

