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
L["— click to edit"] = "— clique para editar"
L[" indicator"] = "indicador"
L[" indicators"] = "indicadores"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ Nota: Clicar através de ícones não vai mostrar as dicas."
L["\"%s\" will be overwritten."] = "\"%s\" serão sobrescritos"
L["%d - %d players"] = "%d - %d jogadores"
L["%d binds"] = "%d atalhos"
L["%d blacklisted"] = "%d  lista negra"
L["%d overridden"] = "%d substituído(s)"
L["%d override"] = "%d substituição"
L["%d overrides"] = "%d substituições"
L["%d players"] = "%d jogadores"
L["%d received"] = "%d recebido(s)"
L["%d rules"] = "%d regras"
L["%d-%d players"] = "%d-%d jogadores"
L["%s - Position"] = "%s - Posição"
L["%s (Copy)"] = "%s (Cópia)"
L["%s (currently %s)"] = "%s (atualmente %s)"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s detectado.

Qual addon de clique-conjuração você gostaria de usar?]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s detectado.

Qual addon de clique-conjuração você gostaria de usar?]=]
L["%s settings reset to defaults."] = " %s configurações resetam para o padrão."
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%sGlobal: 80%s %s— A configuração corresponde ao global, nenhuma substituição armazenada%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%sModificado%s %s— A configuração difere do global. Clique em%s %srestaurar%s %spara reverter.%s"
L["(none)"] = "(nenhum)"
L["(offline)"] = "(desconectado)"
L["(skipped)"] = "(pulado)"
L["[Linked]"] = "[Vinculado]"
L["[Override]"] = "[Substituído]"
L["[Unassigned]"] = "[Não designado]"
L["+ Add"] = "+ Adicionar"
L["+ Add aura"] = "+Adicionar aura"
L["+ Add Indicator"] = "+Adicionar Indicador"
L["+ Add Layout"] = "+ Adicionar Layout"
L["+ Add Option"] = "+Adicionar Opção"
L["+ Add Step"] = "+Adicionar Passo"
L["+ Add Trigger"] = "+Adicionar Gatilho"
L["+ Create Group"] = "+Criar Grupo"
L["+ New"] = "+Novo"
L["+ New Wizard"] = "+ Novo Assistente"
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
• Texto de Status (Morto/Desconectado)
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
L["0=Auto, Higher=On top of more elements"] = "0 = Automático, valores mais altos = acima de mais elementos"
L["1"] = "1"
L["1 = High"] = "1 = Alto"
L["1 received"] = "1 recebido"
L["1 rule"] = "1 regra"
L["1. Open ElvUI config with %s/ec%s"] = "1. Abra a configuração do ElvUI com %s/ec%s"
L["10 = Low"] = "10 = Baixo"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. Vá para %sQuadro de Unidades%s (barra lateral esquerda)"
L["20 players (fixed)"] = "20 jogadores (fixo)"
L["3. Click %sGeneral%s at the top"] = "3. Clique em %sGeral%s na parte superior"
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. Role até %sQuadros da Blizzard desabilitados%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. Em %sUnidades de Grupo%s, desmarque %sGrupo%s e %sRaíde%s"
L["6. Click the reload button when prompted"] = "6. Clique no botão de recarregar quando solicitado"
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[Algumas coisas que você precisa saber:
 
- Apenas grupo — quadros de raide não são suportados.
 
- Se dois membros compartilharem a mesma classe, função, raça e sexo, eles não podem ser diferenciados e não mostrarão um ícone (você será avisado pelo nome).
 
- Isso depende de um comportamento da Blizzard que não é oficialmente suportado. A Blizzard pode alterá-lo a qualquer momento — se isso acontecer, o recurso simplesmente para de funcionar e não há correção. Não há garantia de que continuará funcionando.]=]
L["A layout with this name already exists in %s"] = "Já existe um layout com esse nome em %s"
L["A newer version is available (%s). Get it on CurseForge."] = "Uma versão mais nova está disponível (%s). Obtenha-a no CurseForge."
L["a placed indicator to remove it from the frame"] = "um indicador colocado para removê-lo do quadro"
L["a placed indicator to reposition it on the frame"] = "um indicador colocado para reposicioná-lo no quadro"
L["A profile with this name already exists"] = "Um perfil com esse nome já existe"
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
L["Add a nickname"] = "Adicionar um apelido"
L["Add from"] = "Adicionar de"
L["Add from:"] = "Adicionar de:"
L["Add Group"] = "Adicionar Grupo"
L["Add Item"] = "Adicionar Item"
L["Add Layout"] = "Adicionar Layout"
L["Add New Binding"] = "Adicionar novo Atalho"
L["Add Offline Player"] = "Adicionar Jogador Desconectado"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = "Adicionar jogadores do equipe ou use botão de adicionar rapidamente"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = "Adicionar jogadores do equipe ou use botão de adicionar rapidamente"
L["Add Text Element"] = "Adicionar Elemento de Texto"
L["Added"] = "Adicionado"
L["Additive (ADD)"] = "Aditivo (ADD)"
L["Addon Language"] = "Idioma do Addon"
L["Addon nicknames conflict"] = "Conflito de apelidos de addon"
L["Advanced"] = "Avançado"
L["Affected Elements"] = "Elementos Afetados"
L["AFK"] = "LDT"
L["AFK Icon"] = "LDT Ícone "
L["Aggro"] = "Ameaça"
L["AGGRO"] = "AMEAÇA"
L["Aggro Flag"] = "Sinalizador de ameaça"
L["Aggro Highlight"] = "Ameaça Destaque"
L["Aggro Settings"] = "Configurações de Ameaça"
L["Alert if anyone is missing the buff"] = "Alerta se alguém estiver sem o bônus"
L["Alert only if nobody has the buff"] = "Alertar somente se ninguém estiver com o beneficio"
L["Alert When Expiring"] = "Alerta quando Expirando"
L["Alignment"] = "Alinhamento"
L["All"] = "Todos"
L["ALL (AND)"] = "Todos (E)"
L["All Buffs"] = "Todos os Bônus "
L["All Debuffs"] = "Toda Penalidade "
L["All Dispellable"] = "Tudo Dissipável "
L["All Incoming"] = "Toda entrada"
L["All nicknames"] = "Todos os apelidos"
L["All players in a unified grid. Sorting applies raid-wide."] = "Todos os jogadores em uma grade unificada. A ordenação é aplicada em todo o raide."
L["ALL triggers must be active"] = "Todos os gatilhos deve estar ativo"
L["Alpha"] = "Opacidade"
L["Alphabetical"] = "Alfabético"
L["Alphabetical (within class/role)"] = "Alfabético (classe/função)"
L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "Também torna esta unidade seu alvo quando você usa clique-conjuração nela. Substitui a configuração global 'Definir unidade como alvo ao usar clique-conjuração'."
L["Always"] = "Sempre"
L["Always First"] = "Sempre Primeiro"
L["Always Green"] = "Sempre Verde"
L["Always Last"] = "Sempre Ultimo"
L["Ambience"] = "Ambiente"
L["an indicator on the frame to expand its settings"] = "um indicador no quadro para expandir suas configurações"
L["Anchor"] = "Âncora "
L["Anchor Point"] = "Ponto da Ancoragem "
L["Anchor Position"] = "Posição da Ancoragem"
L["Anchor To"] = "Ancorar a"
L["and"] = "e"
L["Angle  <name>"] = "Angulares  <nome>"
L["Animate Health"] = "Animar vida"
L["Animate Targeted List"] = "Animar Lista de Alvejados"
L["Animated Border"] = "Borda Animada"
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
L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Qualquer penalidade que possa ser dissipada, independentemente de você poder dissipá-la."
L["Any Target"] = "Qualquer Alvo"
L["ANY trigger activates the effect"] = "Qualquer gatilho ativara o efeito"
L["Appearance"] = "Aparência "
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
L["Asterisk  name*"] = "Asterisco  nome*"
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "Anexa a alça ao contêiner, à primeira unidade visível ou à última unidade visível."
L["Attach To"] = "Atrelar A"
L["Attached + Overflow"] = "Anexado + Excedente"
L["Attached to Health"] = "Atrelar a Vida"
L["Attached to Owner"] = "Atrelar ao Dono"
L["Aura Blacklist"] = "Lista negra de auras"
L["Aura Blacklist reset to defaults."] = "Lista negra de auras redefinida para o padrão."
L["Aura Data Source"] = "Fonte de dados de auras"
L["Aura Designer"] = "Editor de Auras"
L["Aura Designer Alpha"] = "Opacidade do Editor de Auras"
L["Aura Designer is active alongside Buffs."] = "O Editor de Auras está ativo junto com os bônus."
L["Aura Designer is disabled"] = "Editor de Auras desativado"
L["Aura Designer Preset"] = "Predefinição do Editor de Auras"
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "O Editor de Auras oferece suporte às especializações de curador e ao Conjurante de Aprimoramento. Você pode selecionar manualmente uma especialização usando a lista suspensa acima para configurar os indicadores antecipadamente."
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "O Editor de Auras oferece suporte às especializações de curador e ao Conjurante de Aprimoramento. Você pode selecionar manualmente uma especialização usando a lista suspensa acima para configurar os indicadores antecipadamente."
L["Aura Filter Setup"] = "Configuração de filtro de auras"
L["Aura Filters"] = "Filtro de Auras"
L["Aura Filters only affect the"] = "Os Filtros de Aura afetam apenas o"
L["Auras"] = "Auras"
L["Auras Alpha"] = "Opacidade das auras"
L["Auras displayed in the"] = "Auras exibidas no"
L["Auto (%s)"] = "Automático (%s)"
L["Auto (detect class)"] = "Automático (detectar classe)"
L["Auto (detect spec)"] = "Automático (detectar especialização)"
L["Auto (detect)"] = "Automático (detectar)"
L["Auto (Spec Default)"] = "Automático (padrão da especialização)"
L["Auto (use client language)"] = "Automático (usar idioma do cliente)"
L["Auto Layouts"] = "Layouts Automáticos"
L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Layouts automáticos só podem alterar se os quadros fixados são exibidos (Ativar). Todas as outras configurações de quadros fixados são compartilhadas entre layouts."
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "Layouts Automáticos é um recurso exclusivo da Raide. Mude para o modo Raide para configurar a troca automática de layout com base no tipo de conteúdo e no tamanho do grupo."
L["Auto Layouts module not loaded."] = "Módulo de Layouts Automáticos não carregado."
L["Auto-add DPS"] = "Adicionar DPS automaticamente"
L["Auto-add Healers"] = "Adicionar curadores automaticamente"
L["Auto-add Tanks"] = "Adicionar tanques automaticamente"
L["Auto-create disabled"] = "Criação automática desativada"
L["Auto-Create Profiles"] = "Criar perfis automaticamente"
L["Auto-create profiles for loadouts"] = "Criar perfis automaticamente para equipamentos"
L["Auto-detect (your class's buff)"] = "Detectar automaticamente (bônus da sua classe)"
L["Auto-Fit Border to Frame Size"] = "Ajustar automaticamente a borda ao tamanho do quadro"
L["Automatically add players by role when they join your group."] = "Adiciona automaticamente jogadores por função quando eles entram no seu grupo."
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "Detecta automaticamente penalidades dissipáveis em jogadores via o filtro RAID_PLAYER_DISPELLABLE. Configure a sobreposição na página de Sobreposição de Dissipação."
L["Auto-Populate"] = "Preencher automaticamente"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "Perfil automático \"%s\" ativado (%s, %d jogadores)"
L["Auto-profile deactivated (profile deleted)"] = "Perfil automático desativado (perfil excluído)"
L["Auto-profile deactivated, using global settings"] = "Perfil automático desativado, usando configurações globais"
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
L["Bar Color"] = "Cor da Barra "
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
L["Blend Mode"] = "Modo de mesclagem"
L["Blessing of the Bronze (Evoker)"] = "Bênção do Bronze (Conjurante)"
L["Blizzard"] = "Blizzard"
L["Blizzard (Default)"] = "Blizzard (Padrão)"
L["Blizzard Click-Casting"] = "Clique-conjuração da Blizzard"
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
L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = "A sobreposição nativa da Blizzard cobre tanto penalidades normais quanto penalidades de chefe (auras privadas), com opções de personalização limitadas."
L["Blocked"] = "Bloqueado"
L["Blocked by you"] = "Bloqueado por você"
L["Blocked: contained formatting codes"] = "Bloqueado: continha códigos de formatação"
L["Blocked: contains a filtered word"] = "Bloqueado: contém uma palavra filtrada"
L["Blocked: empty"] = "Bloqueado: vazio"
L["Blocked: too long"] = "Bloqueado: muito longo"
L["Border"] = "Borda"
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
L["Both"] = "Ambos"
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Tanto %s quanto %s estão configurados para mostrar apelidos nos seus quadros.
 
Qual deles deve decidir os nomes exibidos aqui?]=]
L["Bottom"] = "Parte inferior"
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
L["Buff Filters"] = "Filtros de bônus"
L["Buff Icon"] = "Ícone de bônus"
L["Buff Icons"] = "Ícones de bônus"
L["Buff Icons Click-Through"] = "Clicar através dos ícones de bônus"
L["Buff Tooltips"] = "Dicas de bônus"
L["Buffs"] = "Bônus"
L["Buffs are disabled. Aura Designer is managing your auras."] = "Os bônus estão desativados. O Editor de Auras está gerenciando suas auras."
L["Buffs flagged by Blizzard to show up on raid frames."] = "Bônus marcados pela Blizzard para aparecer nos quadros de raide."
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "Bônus marcados para aparecer nos quadros de raide durante o combate, como curas ao longo do tempo conjuradas em si mesmo."
L["Buffs that can be right-click cancelled."] = "Bônus que podem ser cancelados com clique direito."
L["Buffs that cannot be cancelled by the player."] = "Bônus que não podem ser cancelados pelo jogador."
L["Buffs to Check (Manual Mode)"] = "Bônus a verificar (modo manual)"
L["Buffs:"] = "Bônus:"
L["Building: "] = "Construindo: "
L["Built-in Wizards"] = "Assistentes integrados"
L["By Health %"] = "Por % de vida"
L["Cancel"] = "Cancelar"
L["Cancel Fade on Dispellable Debuff"] = "Cancelar desaparecimento ao dissipar penalidade dissipável"
L["Cancelable"] = "Cancelável"
L["Cannot change frame type during combat."] = "Não é possível alterar o tipo de quadro durante o combate."
L["Cannot delete Default profile."] = "Não é possível excluir o perfil Padrão."
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "Não é possível desativar o modo de teste enquanto os quadros estiverem destravados. Trave os quadros primeiro."
L["Cannot Edit"] = "Não é possível editar"
L["Cannot enter test mode during combat."] = "Não é possível entrar no modo de teste durante o combate."
L["Cannot toggle arena mode during combat"] = "Não é possível alternar o modo de arena durante o combate"
L["Cannot toggle test mode during combat."] = "Não é possível alternar o modo de teste durante o combate."
L["Cannot unlock - container doesn't exist!"] = "Não é possível destravar - o contêiner não existe!"
L["Cannot unlock - failed to create mover frame!"] = "Não é possível destravar - falha ao criar o quadro de movimentação!"
L["Cannot unlock frames during combat."] = "Não é possível destravar os quadros durante o combate."
L["Cannot use this action in combat."] = "Não é possível usar esta ação em combate."
L["Cast on DOWN"] = "Conjurar ao PRESSIONAR"
L["Cast on mouse down"] = "Conjurar ao pressionar o botão do mouse"
L["Categories"] = "Categorias"
L["Category Filters"] = "Filtros de categoria"
L["CC effects like stuns, roots, and incapacitates."] = "Efeitos de controle de grupo, como atordoamentos, enraizamentos e incapacitações."
L["Center"] = "Centro"
L["Center (Horizontal)"] = "Centro (Horizontal)"
L["Center (Vertical)"] = "Centro (Vertical)"
L["Center of Group"] = "Centro do grupo"
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Alterar o idioma do addon requer recarregar a interface para ter efeito.
 
Recarregar agora?]=]
L["Channel:"] = "Canal:"
L["Character"] = "Personagem"
L["Character / text"] = "Personagem / texto"
L["Character Import"] = "Importação de personagem"
L["Chase"] = "Perseguir"
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "Escolha como o DandersFrames lê os dados de aura para bônus, penalidades, defensivos e detecção de dissipação."
L["Choose Icon"] = "Escolher ícone"
L["Choose whether to enable the frame border overlay."] = "Escolha se deseja ativar a sobreposição de borda do quadro."
L["Choose which groups to display."] = "Escolha quais grupos exibir."
L["Clamp Mode"] = "Modo de limitação"
L["Class"] = "Classe"
L["Class Color"] = "Cor da classe"
L["Class Color Alpha"] = "Opacidade da cor da classe"
L["Class Colors"] = "Cores de classes"
L["Class Filter"] = "Filtro de classe"
L["Class Power"] = "Poder de classe"
L["Class Power Pips"] = "Pips de Poder da Classe"
L["Class Priority"] = "Prioridade de classe"
L["Clear"] = "Limpar"
L["Clear All"] = "Limpar tudo"
L["Clear All Bindings"] = "Limpar todos os atalhos"
L["Clear Blizzard Bindings"] = "Limpar atalhos da Blizzard"
L["Clear Log"] = "Limpar registro"
L["Cleared %d override(s) from layout \"%s\":"] = "%d substituição(ões) removida(s) do layout \"%s\":"
L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "Remove a substituição de predefinição do Editor de Auras deste layout, para que ele siga sua predefinição global do Editor de Auras."
L["Click"] = "Clicar"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "Clique em %sEditar Configurações%s em um perfil para personalizá-lo. Isso o leva às abas de configurações com um aviso de edição no topo. Durante a edição, qualquer configuração alterada é armazenada como uma substituição apenas para esse perfil."
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "Clique em %sSair da Edição%s quando terminar. Suas substituições são salvas no perfil. Se você alterar uma configuração de volta para corresponder ao global, a substituição é removida automaticamente."
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "Clique em uma amostra de cor para abrir o seletor de cores. Essas configurações são compartilhadas entre os quadros de grupo e raide."
L["Click a setting to link it to your wizard"] = "Clique em uma configuração para vinculá-la ao seu assistente"
L["Click item slot to bind"] = "Clique no slot do item para vincular"
L["Click macro to bind"] = "Clicar em macro para vincular"
L["Click or drag a spell onto the frame to place it"] = "Clique ou arraste um feitiço para o quadro para posicioná-lo"
L["Click spell to bind"] = "Clique no feitiço para vincular"
L["Click to bind..."] = "Clique para vincular..."
L["Click to cycle through steps"] = "Clique para percorrer as etapas"
L["Click to edit"] = "Clique para editar"
L["Click to edit range"] = "Clique para editar o intervalo"
L["Click to open settings"] = "Clique para abrir as configurações"
L["Click to set branch target"] = "Clique para definir o alvo da ramificação"
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Clique para sincronizar as configurações de %s do Grupo e da Raide.
As alterações em um modo serão aplicadas automaticamente ao outro.]=]
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Clique para sincronizar as configurações de %s do Grupo e da Raide.
As alterações em um modo serão aplicadas automaticamente ao outro.]=]
L["Click to toggle"] = "Clique para alternar"
L["Click-cast profile: %s"] = "Perfil de clique-conjuração: %s"
L["Click-Casting"] = "Clique-conjuração"
L["Click-Casting Addon Conflict"] = "Conflito de addons de clique-conjuração"
L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "O clique-conjuração em um quadro de unidade é acionado ao pressionar o botão do mouse (down) em vez de soltá-lo (up). Aplica-se apenas a cliques do mouse nos quadros — atalhos de teclado não são afetados."
L["Click-Through Icons"] = "Clicar através dos ícones"
L["Clip Border to Frame"] = "Recortar borda no quadro"
L["Clip Health Bar"] = "Recortar barra de vida"
L["Close"] = "Fechar"
L["Color"] = "Cor"
L["Color and opacity of the empty/inactive pips."] = "Cor e opacidade dos pips vazios/inativos."
L["Color Bar by Duration"] = "Colorir barra por duração"
L["Color by Aura Type"] = "Colorir por tipo de aura"
L["Color by Dispel Type"] = "Colorir por tipo de dissipação"
L["Color by Time"] = "Colorir por tempo"
L["Color by Time Remaining"] = "Colorir por tempo restante"
L["Color Duration by Time"] = "Colorir duração por tempo"
L["Color Mode"] = "Modo de cor"
L["Color Name Text"] = "Colorir texto do nome"
L["Color Picker"] = "Seletor de cor"
L["Color shown when in combat to indicate the handle is locked."] = "Cor exibida em combate para indicar que a alça está travada."
L["Colors"] = "Cores"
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
L["Compact"] = "Compacto"
L["Compatible (%d)"] = "Compatível (%d)"
L["Compatible Bindings"] = "Atalhos compatíveis"
L["Compatible Only"] = "Somente compatíveis"
L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "Ativa ou desativa completamente o sistema de quadros de Grupo ou Raide. Modos desativados nunca são criados, não consumindo desempenho em segundo plano. Requer recarregar a interface para aplicar."
L["Confirm"] = "Confirmar"
L["Console"] = "Console"
L["Container"] = "Contêiner"
L["Contains"] = "Contém"
L["Contains: matches any character whose name contains this text."] = "Contém: corresponde a qualquer personagem cujo nome contenha este texto."
L["Content"] = "Conteúdo"
L["Content type filters configured in Party tab."] = "Filtros de tipo de conteúdo configurados na aba Grupo."
L["Content Types"] = "Tipos de conteúdo"
L["Content:"] = "Conteúdo:"
L["Controls Blizzard's debuff filtering (affects our display too)."] = "Controla a filtragem de penalidades da Blizzard (também afeta nossa exibição)."
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "Controla como vários ícones defensivos são organizados ao usar o modo de aura Direto."
L["Copied %d settings from %s to %s."] = "%d configurações copiadas de %s para %s."
L["Copied settings from %s to %s."] = "Configurações copiadas de %s para %s."
L["Copies these settings from %s to %s."] = "Copia essas configurações de %s para %s."
L["Copy"] = "Copiar"
L["Copy %s Settings"] = "Copiar configurações de %s"
L["Copy %s settings to %s?"] = "Copiar configurações de %s para %s?"
L["Copy all settings between Party and Raid modes."] = "Copiar todas as configurações entre os modos Grupo e Raide."
L["COPY APPEARANCE FROM"] = "COPIAR APARÊNCIA DE"
L["Copy Layout"] = "Copiar layout"
L["Copy Settings"] = "Copiar configurações"
L["Copy Settings to %s"] = "Copiar configurações para %s"
L["Copy the string below to share this wizard:"] = "Copie a string abaixo para compartilhar este assistente:"
L["Copy this string to share your profile:"] = "Copie esta cadeia de texto para compartilhar seu perfil"
L["Copy To"] = "Copiar para"
L["Copy to Clipboard"] = "Copiar para a área de transferência"
L["Copy to Party"] = "Copiar para o Grupo"
L["Copy to Raid"] = "Copiar para a Raide"
L["Corner Length"] = "Somente cantos"
L["Corners Only"] = "Somente cantos"
L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Cobre tanto penalidades normais quanto penalidades de chefe (auras privadas). Personalização limitada."
L["Create"] = "Criar"
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "Crie e gerencie assistentes de configuração que guiam os usuários na configuração de opções do addon. Os assistentes podem ser compartilhados com outras pessoas por meio de strings de importação/exportação."
L["Create Custom Macro"] = "Criar macro personalizada"
L["Create Empty"] = "Criar vazio"
L["Create Layout"] = "Criar layout"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "Crie layouts abaixo para diferentes intervalos de jogadores dentro de cada tipo de conteúdo. Os layouts armazenam apenas as configurações que %sdiferem%s das suas configurações globais — tudo o mais é herdado automaticamente."
L["Create Macro"] = "Criar macro"
L["Create New Profile"] = "Criar novo perfil"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "Crie grupos de quadros separados para fixar jogadores específicos, como tanques, curadores ou membros-chave da raide. Arraste jogadores da equipe do seu grupo para adicioná-los."
L["Created new profile: %s"] = "Novo perfil criado: %s"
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
L["Custom Color"] = "Cor personalizada"
L["Custom Dead Background"] = "Fundo personalizado para morto"
L["Custom Dispel Colors"] = "Cores de dissipação personalizadas"
L["Custom Health Color"] = "Cor de vida personalizada"
L["Custom Macro"] = "Macro personalizada"
L["Custom Sound Path"] = "Caminho de som personalizado"
L["Custom Spell ID"] = "ID de Feitiço Personalizado"
L["Custom Static Text"] = "Texto estático personalizado"
L["Customise"] = "Personalizar"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "Personalize as cores de classe usadas em todo o DandersFrames. As alterações se aplicam a barras de vida, texto de nome, bordas e todos os outros elementos coloridos por classe."
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "Personalize as cores da barra de recurso por tipo de poder. Compartilhado entre os quadros de grupo e raide."
L["Cut"] = "Cortar"
L["Cycle Next CC Profile"] = "Alternar para o próximo perfil de CC"
L["Cycle Next Profile"] = "Alternar para o próximo perfil"
L["Damage"] = "Dano"
L["Damager"] = "Dano"
L["DandersFrames Auto-Profile Overrides:"] = "Substituições de perfil automático do DandersFrames:"
L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = "DandersFrames para dissipações normais, Blizzard para penalidades de chefe (auras privadas). Recomendado."
L["DandersFrames Mode"] = "Modo DandersFrames"
L["DandersFrames Overlay"] = "Sobreposição do DandersFrames"
L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "A sobreposição do DandersFrames trata todas as penalidades normais dissipáveis com personalização total. Penalidades de chefe (auras privadas) não são cobertas."
L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "A sobreposição do DandersFrames é exibida para penalidades normais dissipáveis. A sobreposição da Blizzard é ativada somente quando uma penalidade de chefe (aura privada) está presente — auras privadas são invisíveis para addons, portanto apenas a Blizzard pode exibi-las."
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
L["DEBUFF BLACKLIST"] = "LISTA NEGRA DE PENALIDADES"
L["Debuff Filters"] = "Filtros de penalidades"
L["Debuff Icon"] = "Ícone de penalidade"
L["Debuff Icons"] = "Ícones de penalidades"
L["Debuff Icons Click-Through"] = "Clicar através dos ícones de penalidades"
L["Debuff Tooltips"] = "Dicas de penalidades"
L["Debuffs"] = "Penalidades"
L["Debuffs relevant during combat in a raid context."] = "Penalidades relevantes durante o combate em um contexto de raide."
L["Debuffs relevant in a raid context."] = "Penalidades relevantes em um contexto de raide."
L["Debuffs your current character can dispel."] = "Penalidades que seu personagem atual pode dissipar."
L["Debuffs:"] = "Penalidades:"
L["Debug"] = "Debug"
L["Debug Console"] = "Console de depuração"
L["Debug Log Export (Filtered)"] = "Exportação de registro de depuração (filtrado)"
L["Debug logging %s"] = "Registro de depuração %s"
L["Debug mode %s"] = "Modo de depuração %s"
L["Debug Mode (print to chat)"] = "Modo de depuração (imprimir no chat)"
L["Decimal Places"] = "Casas decimais"
L["Deduplication"] = "Remoção de duplicatas"
L["Default"] = "Padrão"
L["Default (Slot Order)"] = "Padrão (ordem do slot)"
L["Default Frame Level"] = "Nível de quadro padrão"
L["Default Frame Strata"] = "Camada de quadro padrão"
L["Default Icon Size"] = "Tamanho padrão do ícone"
L["Default Scale"] = "Escala padrão"
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "Bônus defensivos de outros jogadores, como Supressão de Dor ou Bênção do Sacrifício."
L["Defensive Icon"] = "Ícone defensivo"
L["Defensive Icon Alpha"] = "Opacidade do ícone defensivo"
L["Defensive Icon Click-Through"] = "Clicar através do ícone defensivo"
L["Defensive Icon Tooltips"] = "Dicas do ícone defensivo"
L["Defensives"] = "Defensivos"
L["Del"] = "Excluir"
L["Delete"] = "Excluir"
L["Delete Current Profile"] = "Excluir perfil atual"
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
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Excluir macro '%s'?

Quaisquer atalhos que usem esta macro serão removidos.]=]
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Excluir macro '%s'?

Quaisquer atalhos que usem esta macro serão removidos.]=]
L["Delete preset \"%s\"? Anything using it reverts to Default."] = "Excluir predefinição \"%s\"? Qualquer coisa que a utilize voltará para o Padrão."
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Excluir o perfil '%s'?

Isso não pode ser desfeito.]=]
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Excluir o perfil '%s'?

Isso não pode ser desfeito.]=]
L["Delete Step"] = "Excluir etapa"
L["Delete Text Element"] = "Excluir Elemento de Texto"
L["Delete this text element?"] = "Excluir este elemento de texto?"
L["Deleted profile: %s"] = "Perfil excluído: %s"
L["Demon Hunter"] = "Caçador de Demônios"
L["Desaturate When Missing"] = "Dessaturar quando ausente"
L["Description"] = "Descrição"
L["Description (optional)"] = "Descrição (opcional)"
L["Detailed"] = "Detalhado"
L["DF Dash"] = "Traço DF"
L["DF Pulsate"] = "Pulsação DF"
L["Dialog"] = "Diálogo"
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
L["Disable While Mounted"] = "Desativar enquanto montado"
L["Disable while mounted/flying"] = "Desativar enquanto montado/voando"
L["Disabled"] = "Desativado"
L["disabled"] = "desativado"
L["Disabled — WoW API Change"] = "Desativado — Alteração na API do WoW"
L["Discovered"] = "Descoberto"
L["Disease"] = "Doença"
L["Dispel Detection"] = "Detecção de dissipação"
L["Dispel Overlay"] = "Sobreposição de dissipação"
L["Dispel Overlay Alpha"] = "Opacidade da Sobreposição de Dissipação"
L["Dispel Overlays"] = "Sobreposições de dissipação"
L["Dispel Type Colors"] = "Cores por tipo de dissipação"
L["Dispel Type Icon"] = "Ícone de tipo de dissipação"
L["Dispellable By Me"] = "Dissipável por mim"
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "Dissipável por mim: apenas penalidades que você pode dissipar. Tudo Dissipável: qualquer penalidade que possa ser dissipada."
L["Display"] = "Exibir"
L["Display labels above or beside each raid group."] = "Exibe rótulos acima ou ao lado de cada grupo de raide."
L["Display Mode"] = "Modo de exibição"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "Exibe recursos específicos de classe (Poder Sagrado, Chi, Pontos de Combo, Fragmentos de Alma, Cargas Arcanas, Essência) como pips coloridos no seu quadro do jogador."
L["DND"] = "NP"
L["Done"] = "Concluído"
L["Don't show this warning again"] = "Não mostrar este aviso novamente"
L["Down"] = "Baixo"
L["DPS"] = "DPS"
L["Drag"] = "Arrastar"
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
L["Duration Color"] = "Cor da duração"
L["Duration Font"] = "Fonte da duração"
L["Duration in seconds for the Pull Timer quick action."] = "Duração em segundos para a ação rápida do Cronômetro de Pull."
L["Duration Offset X"] = "Deslocamento X da duração"
L["Duration Offset Y"] = "Deslocamento Y da duração"
L["Duration Outline"] = "Contorno da duração"
L["Duration Position"] = "Posição da duração"
L["Duration Scale"] = "Escala da duração"
L["Duration Text"] = "Texto da duração"
L["Duration Text Color"] = "Cor do texto da duração"
L["Echo to Chat"] = "Repetir no chat"
L["Edge Glow (All Sides)"] = "Brilho na borda (todos os lados)"
L["Edit"] = "Editar"
L["Edit Binding"] = "Editar atalho"
L["Edit Copy"] = "Editar cópia"
L["Edit Layout Range"] = "Editar intervalo do layout"
L["Edit Macro"] = "Editar macro"
L["Edit Settings"] = "Editar configurações"
L["Edit Steps"] = "Editar etapas"
L["Editing"] = "Editando"
L["Editing:"] = "Editando:"
L["Editing: %s"] = "Editando: %s"
L["Effects"] = "Efeitos"
L["Ellipsis"] = "Reticências"
L["Ellipsis (...)"] = "Reticências (...)"
L["Enable"] = "Ativar"
L["Enable (set to true)"] = "Ativar (definir como verdadeiro)"
L["Enable AFK Icon"] = "Ativar ícone de LDT"
L["Enable Alert When Expiring"] = "Ativar alerta ao expirar"
L["Enable Aura Designer"] = "Ativar Editor de Auras"
L["Enable BG Carrier Icon"] = "Ativar ícone de portador de bandeira"
L["Enable Binding Tooltips"] = "Ativar dicas de atalhos"
L["Enable Boss Debuffs"] = "Ativar penalidades de chefe"
L["Enable Buff Tooltips"] = "Ativar dicas de bônus"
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
L["Enable Status Text"] = "Ativar texto de status"
L["Enable Summon Icon"] = "Ativar ícone de invocação"
L["Enable Target Marker Icon"] = "Ativar ícone de marcador de alvo"
L["Enable Targeted Spells"] = "Ativar Feitiços Alvo"
L["Enable Test Mode"] = "Ativar modo de teste"
L["Enable Text Designer"] = "Ativar Editor de Texto"
L["Enable the checkbox above to use"] = "Ative a caixa de seleção acima para usar"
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
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "Digite qualquer ID de feitiço para verificação de alcance. Pressione Enter para aplicar. Deixe vazio para usar a seleção do menu suspenso."
L["Enter name for copy of '%s':"] = "Digite o nome para a cópia de '%s':"
L["Enter new name for '%s':"] = "Digite o novo nome para '%s':"
L["Enter new profile name:"] = "Digite o novo nome do perfil:"
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "Digite os caminhos de textura do WoW (as extensões de arquivo são removidas automaticamente). Deixe vazio para usar os Ícones DF como alternativa."
L["Errors Only"] = "Somente erros"
L["Evoker"] = "Conjurante"
L["Exact name"] = "Nome exato"
L["Exact: matches only this character. Add a realm as Name-Realm."] = "Exato: corresponde apenas a este personagem. Adicione um reino como Nome-Reino."
L["Exclude Self"] = "Excluir a si mesmo"
L["Exit Editing"] = "Sair da edição"
L["Expand sections to toggle features. Click label text to jump to its settings page."] = "Expanda as seções para ativar ou desativar recursos. Clique no texto do rótulo para ir à sua página de configurações."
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
L["Export failed. Please try again or check for errors."] = "Falha na exportação. Tente novamente ou verifique se há erros."
L["Export Settings"] = "Exportar configurações"
L["Export Wizard"] = "Exportar assistente"
L["External"] = "Externo"
L["External Defensives"] = "Defesas Externas"
L["Faction"] = "Facção"
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "Desaparece quadros ou elementos quando a vida de uma unidade está acima do limite definido (ex: 100% ou 80%)."
L["Fade Out Duration"] = "Duração do desaparecimento"
L["Fading"] = "Desaparecimento"
L["Favourite"] = "Favorito"
L["FD"] = "FM"
L["Fill Color"] = "Cor de preenchimento"
L["Fill Direction"] = "Direção de preenchimento"
L["Fill Pulsate"] = "Pulsar preenchimento"
L["Finish"] = "Concluir"
L["First question"] = "Primeira pergunta"
L["First Unit"] = "Primeira unidade"
L["Fixed at 20 players (Mythic)"] = "Fixo em 20 jogadores (Mítico)"
L["Flash"] = "Flash"
L["Flat Grid Settings"] = "Configurações de grade plana"
L["Floating Bar"] = "Barra flutuante"
L["Floating Bar Anchor"] = "Âncora da barra flutuante"
L["Floating Bar Position"] = "Posição da barra flutuante"
L["Focus"] = "Concentração"
L["Font"] = "Fonte"
L["Font Outline"] = "Contorno da fonte"
L["Font Settings"] = "Configurações de fonte"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "Configurações de fonte para ícones exibidos como texto (Invocação, Ressurreição, LDT, etc.)"
L["Font Size"] = "Tamanho da fonte"
L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "Fonte usada neste painel de configurações. Não afeta o texto dos quadros no jogo — use as páginas de Texto de Vida, Texto de Nome e Texto de Status para isso."
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "Para itens/macros que precisam de @cursor, @mouseover, etc. Consome o atalho e impede o uso na barra de ação."
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "Para placas de identificação e unidades do mundo. %sNão funciona com atalhos da barra de ação.%s"
L["Format"] = "Formato"
L["Frame"] = "Quadro"
L["Frame Alpha"] = "Opacidade do quadro"
L["Frame Alpha (Above Threshold)"] = "Opacidade do quadro (acima do limite)"
L["Frame Alpha (Out of Range)"] = "Opacidade do quadro (fora de alcance)"
L["Frame Border Overlay"] = "Sobreposição da borda do quadro"
L["Frame Count"] = "Contagem de quadros"
L["Frame Display"] = "Exibição do quadro"
L["Frame Growth"] = "Crescimento do quadro"
L["Frame Height"] = "Altura do quadro"
L["Frame Level"] = "Nível do quadro"
L["Frame Level Offset"] = "Deslocamento do nível do quadro"
L["Frame Modes"] = "Modos de quadro"
L["Frame opacity when health is above the threshold."] = "Opacidade do quadro quando a vida estiver acima do limite."
L["Frame Padding"] = "Preenchimento do quadro"
L["FRAME PREVIEW"] = "PRÉ-VISUALIZAÇÃO DO QUADRO"
L["Frame Scale"] = "Escala do quadro"
L["Frame Size"] = "Tamanho do quadro"
L["Frame Spacing"] = "Espaçamento entre quadros"
L["Frame Strata"] = "Camada do quadro"
L["Frame Style"] = "Estilo do quadro"
L["Frame Tooltips"] = "Dicas do quadro"
L["Frame Type"] = "Tipo de quadro"
L["Frame Width"] = "Largura do quadro"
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
L["FrameSort Integration"] = "Integração com FrameSort"
L["Friendly Boss NPCs"] = "PNJs de chefe amigáveis"
L["Friendly Only"] = "Somente amigáveis"
L["Friends"] = "Amigos"
L["Full"] = "Completo"
L["Full customisation. Does not cover boss debuffs (private auras)."] = "Personalização total. Não cobre penalidades de chefe (auras privadas)."
L["Full Frame"] = "Quadro completo"
L["Fully Combat Safe: Frames will update normally during combat."] = "Totalmente seguro em combate: os quadros serão atualizados normalmente durante o combate."
L["Fury"] = "Fúria"
L["G1"] = "G1"
L["Gaining Aggro Text"] = "Texto ao ganhar ameaça"
L["Game Default"] = "Padrão do jogo"
L["Gap Between Pips"] = "Espaçamento entre Pips"
L["General"] = "Geral"
L["General Import"] = "Importação geral"
L["Generate Export String"] = "Gerar cadeia de exportação"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "Possui sua própria sobreposição de borda independente. Várias bordas personalizadas podem ficar visíveis ao mesmo tempo."
L["Ghost"] = "Fantasma"
L["Global"] = "Global"
L["Global Defaults"] = "Padrões globais"
L["Global Font Settings"] = "Configurações globais de fonte"
L["Global Fonts"] = "Fontes globais"
L["Global Keybind:"] = "Atalho global:"
L["Glow"] = "Brilho"
L["Glow (ADD)"] = "Brilho (ADD)"
L["Glow Alpha"] = "Opacidade do brilho"
L["Glow Color"] = "Cor do brilho"
L["Glow Style"] = "Estilo do brilho"
L["Go Back"] = "Voltar"
L["Goes to: %s"] = "Vai para: %s"
L["Gradient"] = "Gradiente"
L["Gradient Color Alpha"] = "Opacidade da cor do gradiente"
L["Gradient Direction"] = "Direção do gradiente"
L["Gradient End Colour"] = "Cor final do gradiente"
L["Gradient Intensity"] = "Intensidade do gradiente"
L["Gradient Opacity"] = "Opacidade do gradiente"
L["Gradient Position"] = "Posição do gradiente"
L["Gradient Size"] = "Tamanho do gradiente"
L["Gradient Start Colour"] = "Cor inicial do gradiente"
L["Grid"] = "Grade"
L["Grid Alignment"] = "Alinhamento da grade"
L["Grid Layout"] = "Layout em grade"
L["Grid Size"] = "Tamanho da grade"
L["Group"] = "Grupo"
L["Group 1"] = "Grupo 1"
L["Group Alignment"] = "Alinhamento do grupo"
L["Group Display Order"] = "Ordem de exibição do grupo"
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
L["Groups Grow From"] = "Grupos crescem a partir de"
L["Groups Per Column"] = "Grupos por coluna"
L["Groups Per Row"] = "Grupos por linha"
L["Growth"] = "Crescimento"
L["GROWTH"] = "CRESCIMENTO"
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
L["Has Aggro Text"] = "Texto com ameaça"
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
L["Heal Absorb"] = "Absorção de cura"
L["Heal Absorb Amount"] = "Quantidade de absorção de cura"
L["Heal Prediction"] = "Previsão de cura"
L["Heal Prediction Color"] = "Cor da previsão de cura"
L["Healer"] = "Curador"
L["Healers"] = "Curadores"
L["Health"] = "Vida"
L["Health Bar"] = "Barra de vida"
L["Health Bar Alpha"] = "Opacidade da barra de vida"
L["Health Bar Color"] = "Cor da Barra de Vida"
L["Health Bar Texture"] = "Textura da barra de vida"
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
L["Here's what we'll set up:"] = "Aqui está o que vamos configurar:"
L["Hidden"] = "Oculto"
L["Hide % Symbol"] = "Ocultar símbolo %"
L["Hide Above (seconds)"] = "Ocultar acima de (segundos)"
L["Hide Above Threshold"] = "Ocultar acima do limite"
L["Hide Auras"] = "Ocultar auras"
L["Hide Blizzard Party Frames"] = "Ocultar quadros de grupo da Blizzard"
L["Hide Blizzard Player Frame"] = "Ocultar quadro do jogador da Blizzard"
L["Hide Blizzard Raid Frames"] = "Ocultar quadros de raide da Blizzard"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "Oculta os bônus da barra de bônus quando eles já estiverem sendo exibidos pela Barra Defensiva ou pelo Editor de Auras."
L["Hide Casts Targeting You"] = "Ocultar conjurações que miram em você"
L["Hide Cooldown Swipe"] = "Ocultar varredura de recarga"
L["Hide Drag Overlay"] = "Ocultar sobreposição de arrastar"
L["Hide duplicate buffs"] = "Ocultar bônus duplicados"
L["Hide Duration Above Threshold"] = "Ocultar duração acima do limite"
L["Hide from Main Frames"] = "Ocultar dos quadros principais"
L["Hide from Main Frames Tooltip"] = "Remove os membros fixados deste conjunto dos seus quadros de grupo/raide principais, para que apareçam apenas no conjunto fixado. Aplica-se fora de combate. Sua configuração de ordenação de quadros é preservada."
L["Hide Icon (Text Only)"] = "Ocultar ícone (somente texto)"
L["Hide in Combat"] = "Ocultar em combate"
L["Hide items when 0"] = "Ocultar itens quando 0"
L["Hide Legacy Text"] = "Ocultar texto legado"
L["Hide Mover"] = "Ocultar movedor"
L["Hide Out-of-Combat Casts"] = "Ocultar conjurações fora de combate"
L["Hide raid buffs from buff bar"] = "Ocultar bônus de raide da barra de bônus"
L["Hide Self from Party Frames"] = "Ocultar a si mesmo dos quadros de grupo"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "Oculta bônus e penalidades específicos dos seus quadros. Clique em um feitiço para alternar sua inclusão na lista negra. As auras na lista negra não aparecerão nas barras de bônus nem nos indicadores do Editor de Auras."
L["Hide Status Icons"] = "Ocultar ícones de status"
L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Oculta o texto de nome/vida/status embutido nos quadros de unidade para que apenas os elementos do Editor de Texto sejam renderizados. Usado durante testes — desative para restaurar seus widgets de texto existentes."
L["Hide Tooltip on Mouseover"] = "Ocultar dica ao passar o mouse"
L["Hide when 0"] = "Ocultar quando 0"
L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Oculta e cancela o registro de todos os eventos nos quadros de grupo padrão da Blizzard para que não consumam desempenho."
L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Oculta e cancela o registro de todos os eventos nos quadros de raide padrão da Blizzard para que não consumam desempenho."
L["Hides Blizzard frames but keeps them active for aura filtering."] = "Oculta os quadros da Blizzard, mas os mantém ativos para a filtragem de auras."
L["Hides the default Blizzard player portrait and health bar."] = "Oculta o retrato e a barra de vida padrão do jogador da Blizzard."
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "Oculta a alça durante o combate. Se desativado, a alça muda de cor para indicar que está bloqueada."
L["High"] = "Alto"
L["High Health (100%)"] = "Vida alta (100%)"
L["High Threat (Yellow)"] = "Ameaça alta (Amarelo)"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "Valores mais altos renderizam a barra acima de outros elementos. A borda do quadro está no nível 10."
L["Highest Threat (Orange)"] = "Ameaça mais alta (Laranja)"
L["Highlight"] = "Destaque"
L["Highlight Color"] = "Cor de destaque"
L["Highlight Dispellable"] = "Destacar dissipável"
L["Highlight for User"] = "Destacar para o usuário"
L["Highlight for user to configure"] = "Destacar para o usuário configurar"
L["Highlight Important Spells"] = "Destacar Feitiços Importantes"
L["Highlight Settings"] = "Configurações de destaque"
L["Highlight Settings (comma-separated dbKeys)"] = "Configurações de destaque (dbKeys separadas por vírgula)"
L["Highlight Style"] = "Estilo de destaque"
L["Highlight the bar when the enemy is casting at you."] = "Destaca a barra quando o inimigo está conjurando em você."
L["Highlighted Units"] = "Unidades destacadas"
L["Highlights"] = "Destaques"
L["Highlights: %s"] = "Destaques: %s"
L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Baluarte Sagrado e Arma Sagrada compartilham a mesma assinatura de aura e não podem ser rastreadas separadamente. Ambos os bônus ativarão este único indicador."
L["Horizontal"] = "Horizontal"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "Âncoras horizontais posicionam os pips da esquerda para a direita. Âncoras esquerda/direita organizam os pips verticalmente ao longo da lateral do quadro."
L["Horizontal Spacing"] = "Espaçamento horizontal"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "Horizontal: os jogadores se empilham verticalmente, os grupos crescem da esquerda para a direita."
L["Hostile Only"] = "Somente hostis"
L["Hover Highlight"] = "Destaque ao passar o mouse"
L["Hover Settings"] = "Configurações ao passar o mouse"
L["How it works"] = "Como funciona"
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "Com que frequência verificar o alcance (segundos). Menor = mais responsivo, porém maior uso de CPU. Padrão: 0.5s"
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
L["Icons Per Row"] = "Ícones por linha"
L["Identity & Roster"] = "Identidade e lista"
L["Ignore"] = "Ignorar"
L["Ignore Full Health Fade"] = "Ignorar desaparecimento com vida cheia"
L["Import"] = "Importar"
L["Import All"] = "Importar tudo"
L["Import All (%d)"] = "Importar tudo (%d)"
L["Import Buffs Tab Defaults"] = "Importar padrões da aba de bônus"
L["Import Click Casting Profile"] = "Importar perfil de clique-conjuração"
L["Import Current Text Settings"] = "Importar configurações de texto atuais"
L["Import failed"] = "Falha na importação"
L["Import from Buffs Tab"] = "Importar da aba de bônus"
L["Import Selected"] = "Importar selecionados"
L["Import Settings"] = "Importar configurações"
L["Import String"] = "Importar cadeia de texto"
L["Import Wizard"] = "Importar assistente"
L["Import WoW Macros"] = "Importar macros do WoW"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "Importe suas configurações existentes da aba de bônus como padrões para todas as auras. As configurações compatíveis serão aplicadas automaticamente."
L["Import/Export"] = "Importar/Exportar"
L["Important Spells"] = "Feitiços Importantes"
L["Important Spells Only"] = "Somente Feitiços Importantes"
L["Imported Profile"] = "Perfil importado"
L["Imported!"] = "Importado!"
L["In Combat Only"] = "Somente em combate"
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "No modo Direto, todos os defensivos grandes e externos ativos são exibidos por unidade (não apenas um). Ajuste a contagem máxima e o layout na página do Ícone Defensivo."
L["in Hybrid or Blizzard mode."] = "no modo Híbrido ou Blizzard."
L["In Range Text"] = "Texto dentro do alcance"
L["Incoming Heal"] = "Cura recebida"
L["Incoming Heal From Me Only"] = "Cura recebida apenas de mim"
L["Incompatible Bindings"] = "Atalhos incompatíveis"
L["Indicators"] = "Indicadores"
L["Indicators & Icons"] = "Indicadores e ícones"
L["INFERRED TRACKING"] = "RASTREAMENTO INFERIDO"
L["Info (All)"] = "Informação (Tudo)"
L["Inherit (Frame)"] = "Herdar (quadro)"
L["Inherit (Global)"] = "Herdar (Global)"
L["Inherited value: %s"] = "Valor herdado: %s"
L["In-Range / OOR Text"] = "Texto dentro/fora do alcance"
L["Insanity"] = "Insanidade"
L["Inset"] = "Recuo"
L["Inside (Bottom)"] = "Dentro (Inferior)"
L["Inside (Top)"] = "Dentro (Superior)"
L["Instanced / PvP"] = "Instanciado / JcJ"
L["Integration"] = "Integração"
L["Integration (advanced):"] = "Integração (avançado):"
L["Integrations"] = "Integrações"
L["Interrupt Settings"] = "Configurações de interrupção"
L["Interrupt Text"] = "Texto de interrupção"
L["Interrupted Flash Duration"] = "Duração do flash de interrupção"
L["Interrupted Visual"] = "Visual de interrupção"
L["Interruptible Color"] = "Cor de interrompível"
L["Interruptible First"] = "Interrompível primeiro"
L["is secret-tracked"] = "é rastreado como secreto"
L["item"] = "item"
L["items"] = "itens"
L["Items"] = "Itens"
L["Join a raid group (2-5 players works best)"] = "Entre em um grupo de raide (2-5 jogadores funciona melhor)"
L["Just Reload"] = "Apenas recarregar"
L["Keep Buffs"] = "Manter bônus"
L["Keep when offline/left"] = "Manter quando desconectado/saiu"
L["Keep when offline/left Tooltip"] = "Manter quando desconectado/saiu"
L["Label (optional)"] = "Rótulo (opcional)"
L["Label Color"] = "Cor do rótulo"
L["Label Format"] = "Formato do rótulo"
L["Label Name"] = "Nome do rótulo"
L["Label Position"] = "Posição do rótulo"
L["Label:"] = "Rótulo:"
L["Language"] = "Idioma"
L["Last Unit"] = "Última unidade"
L["Later"] = "Mais tarde"
L["Layout"] = "Layout"
L["Layout (Direct Mode)"] = "Layout (modo Direto)"
L["Layout Direction"] = "Direção do layout"
L["Layout Group"] = "Grupo de layout"
L["Layout Groups"] = "Grupos de layout"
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
L["Left-click: Bind"] = "Clique esquerdo: Vincular"
L["Let Masque Control Aura Borders"] = "Deixar o Masque controlar as bordas das auras"
L["Let me configure it myself"] = "Deixe-me configurar eu mesmo"
L["Level"] = "Nível"
L["Limited Options"] = "Opções limitadas"
L["Line"] = "Linha"
L["Link: %s"] = "Vínculo: %s"
L["Linked Settings"] = "Configurações vinculadas"
L["List"] = "Lista"
L["Live Log"] = "Registro ao vivo"
L["Live Testing"] = "Teste ao vivo"
L["Loading..."] = "Carregando..."
L["LOADOUT ASSIGNMENTS"] = "ATRIBUIÇÕES DE EQUIPAMENTOS"
L["Loadout expects: %s"] = "Equipamento esperado: %s"
L["Lock"] = "Travar"
L["Lock Frames"] = "Travar quadros"
L["Lock Position"] = "Travar posição"
L["Log entries: %d"] = "Entradas de registro: %d"
L["Log Viewer"] = "Visualizador de registro"
L["Logged Categories"] = "Categorias registradas"
L["Loop Interval (sec)"] = "Intervalo de repetição (seg)"
L["Low"] = "Baixo"
L["Low Health (0%)"] = "Vida baixa (0%)"
L["Lunar Power"] = "Poder Astral"
L["Macro Options:"] = "Opções de macro:"
L["Macro Text:"] = "Texto da macro:"
L["Macros"] = "Macros"
L["Maelstrom"] = "Voragem"
L["Mage"] = "Mago"
L["Magic"] = "Magia"
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "Recargas defensivas importantes, como Escudo Divino, Bloco de Gelo ou Pele de Árvore."
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "Torna os ícones transparentes a cliques para addons externos de clique-conjuração. Não é necessário para a funcionalidade de clique-conjuração integrada do DF."
L["Makes this binding work everywhere, consuming the keybind."] = "Faz com que este atalho funcione em qualquer lugar, consumindo a tecla de atalho."
L["Mana"] = "Mana"
L["Manage"] = "Gerenciar"
L["Manage Profiles"] = "Gerenciar perfis"
L["Marching Ants"] = "Formigas em marcha"
L["Mark nicknames"] = "Marcar apelidos"
L["Mark of the Wild (Druid)"] = "Marca do Indomado (Druida)"
L["Marker style"] = "Estilo de marcador"
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[O addon Masque não está instalado.

O Masque permite personalizar ícones de bônus/penalidades com texturas personalizadas. Instale o Masque pelo CurseForge para ativar.]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[O addon Masque não está instalado.

O Masque permite personalizar ícones de bônus/penalidades com texturas personalizadas. Instale o Masque pelo CurseForge para ativar.]=]
L["Masque Integration"] = "Integração com Masque"
L["Master"] = "Geral"
L["Match"] = "Correspondência"
L["Match Frame Height"] = "Igualar altura do quadro"
L["Match Frame Width"] = "Igualar largura do quadro"
L["Match Health Bar Width/Height"] = "Igualar largura/altura da barra de vida"
L["Match Owner Height"] = "Igualar altura do dono"
L["Match Owner Width"] = "Igualar largura do dono"
L["Matched (not applied)"] = "Correspondido (não aplicado)"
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
L["Medium"] = "Média"
L["Medium Health (50%)"] = "Vida média (50%)"
L["Melee DPS"] = "DPS corpo a corpo"
L["Members"] = "Membros"
L["MEMBERS"] = "INTEGRANTES"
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
L["Monk"] = "Monge"
L["Monochrome"] = "Monocromático"
L["Monochrome Outline"] = "Contorno monocromático"
L["Monochrome Thick Outline"] = "Contorno monocromático espesso"
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "Move o brilho para o lado oposto (lado sem vida em vez do lado de vida máxima)."
L["Multi Select"] = "Seleção múltipla"
L["Music"] = "Música"
L["My added"] = "Meus adicionados"
L["My Group First"] = "Meu grupo primeiro"
L["My Heals"] = "Minhas curas"
L["My Heals Color"] = "Cor das minhas curas"
L["My Wizards"] = "Meus assistentes"
L["Mythic"] = "Mítico"
L["Mythic has fixed range"] = "Mítico tem intervalo fixo"
L["Name"] = "Nome"
L["Name Alpha"] = "Opacidade do nome"
L["Name already exists"] = "O nome já existe"
L["Name Anchor"] = "Âncora do nome"
L["Name Color"] = "Cor do nome"
L["Name precedence"] = "Precedência de nome"
L["Name Text"] = "Texto do nome"
L["Name Text Alpha"] = "Opacidade do texto do nome"
L["Name Text Color"] = "Cor do texto do nome"
L["Name the duplicated preset:"] = "Nomeie a predefinição duplicada:"
L["Name the new preset:"] = "Nomeie a nova predefinição:"
L["Name X Offset"] = "Deslocamento X do nome"
L["Name Y Offset"] = "Deslocamento Y do nome"
L["Name:"] = "Nome:"
L["Names on frames decided by"] = "Nomes nos quadros decididos por"
L["Needs re-link"] = "Precisa reconectar"
L["New"] = "Novo"
L["New Binding"] = "Novo atalho"
L["New Feature: Frame Border Overlay"] = "Novo recurso: Sobreposição de borda do quadro"
L["New Option"] = "Nova opção"
L["New question"] = "Nova pergunta"
L["Newest First"] = "Mais recentes primeiro"
L["Next"] = "Próximo"
L["Nickname"] = "Apelido"
L["Nicknames"] = "Apelidos"
L["No"] = "Não"
L["No %s effects configured."] = "Nenhum efeito de %s configurado."
L["No action selected"] = "Nenhuma ação selecionada"
L["No auto-profile is currently active or being edited."] = "Nenhum perfil automático está atualmente ativo ou sendo editado."
L["No B.net friends found."] = "Nenhum amigo do B.net encontrado."
L["No Boss Debuffs"] = "Sem penalidades de chefe"
L["no branch"] = "sem ramo"
L["No built-in wizards available yet. Check back after updates!"] = "Ainda não há assistentes integrados disponíveis. Volte depois das atualizações!"
L["No changelog available."] = "Nenhum registro de alterações disponível."
L["No characters found."] = "Nenhum personagem encontrado."
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "Ainda não há assistentes personalizados. Clique em “Novo assistente” para criar um!"
L["No data to export"] = "Nenhum dado para exportar"
L["No default profile set"] = "Nenhum perfil padrão definido"
L["No dispel overlay is displayed."] = "Nenhuma sobreposição de dissipação é exibida."
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[Nenhum efeito configurado ainda.
Clique em '+ Adicionar Indicador' para começar.]=]
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[Nenhum efeito configurado ainda.
Clique em '+ Adicionar Indicador' para começar.]=]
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
L["No saved position to reset to."] = "Nenhuma posição salva para redefinir."
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "Nenhum arquivo de som selecionado. Escolha um som no menu ou digite um caminho personalizado."
L["No spells available for this class"] = "Nenhum feitiço disponível para esta classe"
L["No text elements yet. Click '+ Add Text Element' to create one."] = "Nenhum elemento de texto ainda. Clique em '+ Adicionar Elemento de Texto' para criar um."
L["No thanks"] = "Não, obrigado"
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "Nenhum assistente selecionado. Vá para a aba “Meus assistentes” para selecionar ou criar um assistente primeiro."
L["None"] = "Nenhum"
L["None (no clamping)"] = "Nenhum (sem limitação)"
L["None / Physical"] = "Nenhum / Físico"
L["None active (using global settings)"] = "Nenhum ativo (usando configurações globais)"
L["Normal (BLEND)"] = "Normal (BLEND)"
L["Normal Dispels"] = "Dissipações normais"
L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "O Northern Sky Raid Tools também pode mostrar apelidos nos quadros do DandersFrames. Escolha qual deles decide os nomes exibidos aqui."
L["Not Available on Raid Frames"] = "Não disponível nos quadros de raide"
L["Not Cancelable"] = "Não cancelável"
L["Not in a raid group"] = "Não está em um grupo de raide"
L["Not Now"] = "Agora não"
L["Not Set"] = "Não definido"
L["Note: Cmd + Left Click unavailable on Mac"] = "Nota: Cmd + Clique esquerdo indisponível no Mac"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "Nota: os tamanhos de fonte não são alterados. Ajuste os tamanhos na página de cada elemento."
L["Nothing is displayed for dispellable debuffs."] = "Nada é exibido para penalidades dissipáveis."
L["Notice"] = "Aviso"
L["Notifications"] = "Notificações"
L["Notify me when a newer version is available"] = "Notificar-me quando uma versão mais nova estiver disponível"
L["Off"] = "Desativado"
L["Off Mode"] = "Modo desativado"
L["Offline"] = "Desconectado"
L["Offset X"] = "Deslocamento X"
L["Offset Y"] = "Deslocamento Y"
L["OK"] = "OK"
L["Oldest First"] = "Mais antigos primeiro"
L["Only changed settings will be saved"] = "Somente as configurações alteradas serão salvas"
L["Only Dispellable Debuffs"] = "Somente penalidades dissipáveis"
L["Only My Buffs"] = "Somente meus bônus"
L["Only show buffs that you cast. Applies to all buff filters."] = "Mostra somente bônus que você conjurou. Aplica-se a todos os filtros de bônus."
L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "Mostrar apenas conjurações de inimigos que estão em combate. Filtra mobs ociosos conjurando por perto."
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
L["Open Aura Blacklist"] = "Abrir lista negra de auras"
L["Open Aura Designer"] = "Abrir Editor de Auras"
L["Open Cast History"] = "Abrir histórico de conjuração"
L["Open Edit Mode"] = "Abrir modo de edição"
L["Open edit mode to preview the Blizzard dispel overlay."] = "Abra o modo de edição para pré-visualizar a sobreposição de dissipação da Blizzard."
L["Open Personal Targeted Spells"] = "Abrir Feitiços Alvo Pessoal"
L["Open Settings"] = "Abrir configurações"
L["Open Settings Tab"] = "Abrir aba de configurações"
L["Open the Profiles tab to manage profiles"] = "Abra a aba Perfis para gerenciar perfis"
L["Open Unit Menu"] = "Abrir menu de unidade"
L["Open World"] = "Mundo aberto"
L["Opens tab: %s"] = "Abre a aba: %s"
L["Option A"] = "Opção A"
L["Option B"] = "Opção B"
L["Options"] = "Opções"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "Opções: [S] = Configuração de Vínculo [->] = Ramificação [x] = Excluir"
L["Or enter Icon ID:"] = "Ou digite o ID do ícone:"
L["Orientation"] = "Orientação"
L["Other"] = "Outro"
L["Other (%d)"] = "Outro (%d)"
L["Other Frames"] = "Outros quadros"
L["Others' Heals"] = "Curas de outros"
L["Others' Heals Color"] = "Cor das curas de outros"
L["Out of Combat"] = "Fora de combate"
L["Out of combat"] = "Fora de combate"
L["Out of Combat Only"] = "Somente fora de combate"
L["Out of Range"] = "Fora de alcance"
L["Out of Range Text"] = "Texto fora de alcance"
L["Outline"] = "Contorno"
L["Overlapping rule"] = "Regra sobreposta"
L["Overlaps with \"%s\""] = "Sobrepõe-se a \"%s\""
L["Overlaps with \"%s\" (%d-%d)"] = "Sobrepõe-se a \"%s\" (%d-%d)"
L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "Sobrepõe-se à(s) regra(s) %s. Para os nomes compartilhados, a regra mais alta na lista prevalece."
L["Overlay (on health bar)"] = "Sobreposição (na barra de vida)"
L["Overlay Source"] = "Origem da sobreposição"
L["Overridden"] = "Substituído"
L["Overridden by Auto Layout"] = "Substituído pelo layout automático"
L["Overridden in this layout"] = "Substituído neste layout"
L["Override Border"] = "Substituir borda"
L["Override Details"] = "Detalhes da substituição"
L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "Substitui o idioma de exibição do addon. Automático segue o idioma do seu cliente WoW. As traduções são contribuídas pela comunidade e podem estar incompletas."
L["Overriding inherited value"] = "Substituindo valor herdado"
L["Owner's Class Color"] = "Cor de classe do dono"
L["Pain"] = "Dor"
L["Paladin"] = "Paladino"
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
L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = "Os quadros de grupo estão desativados no momento. As alterações aqui serão aplicadas após reativar Grupo na aba Geral e recarregar."
L["Party frames are disabled. Enable them in General settings to use party test mode."] = "Os quadros de grupo estão desativados. Ative-os nas configurações Gerais para usar o modo de teste de grupo."
L[ [=[Party Frames
Drag to move]=] ] = [=[Quadros de grupo
Arraste para mover]=]
L["Party Position"] = "Posição do grupo"
L["Party to Raid"] = "Grupo para Raide"
L["Party: %s"] = "Grupo: %s"
L["Paste a profile string to import:"] = "Cole uma cadeia de texto de perfil para importar:"
L["Paste the wizard export string below:"] = "Cole a string de exportação do assistente abaixo:"
L["Pattern:"] = "Padrão:"
L["Per-aura overrides"] = "Substituições por aura"
L["Percent"] = "Porcentagem"
L["Percentage"] = "Porcentagem"
L["Permanent Mover"] = "Movimentador permanente"
L["Per-setting reset is not available for Aura Designer"] = "A restauração por configuração não está disponível para o Editor de Auras."
L["Persist (sec)"] = "Persistir (seg)"
L["Personal Targeted"] = "Alvo Pessoais"
L["Personal Targeted Spells"] = "Feitiços Alvo Pessoais"
L["Pet Frame Settings"] = "Configurações dos quadros de ajudantes"
L["Pet Frames"] = "Quadros de ajudantes"
L["Pet frames are grouped together in a separate container."] = "Os quadros de ajudantes são agrupados em um contêiner separado."
L["Pet frames are positioned relative to their owner's frame."] = "Os quadros de ajudantes são posicionados em relação ao quadro do seu dono."
L["Pet Spacing"] = "Espaçamento dos ajudantes"
L["Phased"] = "Defasado"
L["Phased Icon"] = "Ícone de defasagem"
L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Escolha abaixo uma predefinição do Editor de Texto para este layout. 'Herdar (Global)' segue a sua global."
L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Escolha abaixo uma predefinição do Editor de Auras para este layout. 'Herdar (Global)' segue a sua global."
L["Picked setting: %s%s%s from tab %s%s%s"] = "Configuração escolhida: %s%s%s da aba %s%s%s"
L["Pinned"] = "Fixado"
L["pinned"] = "fixado"
L["Pinned %d"] = "Fixado %d"
L["Pinned Frames"] = "Quadros fixados"
L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "Quadros fixados são um recurso de grupo/raide. Deixe ativado para mantê-los ocultos em arenas e campos de batalha, onde a constante troca de unidades pode prejudicar o desempenho. Aplica-se aos conjuntos fixados tanto de grupo quanto de raide."
L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "Os quadros fixados são baseados nos seus quadros de Grupo ou Raide — escolha qual abaixo. Altere qualquer configuração para substituí-la nestes quadros; use o botão de redefinir ao lado de uma configuração substituída para revertê-la ao valor herdado."
L["Pinned Units"] = "Unidades fixadas"
L["Pip Color"] = "Cor dos Pips"
L["Pip Height"] = "Altura dos Pips"
L["Pixel-Perfect Scaling"] = "Escala em pixel perfeito"
L["Place %s at %s"] = "Posicionar %s em %s"
L["Placed"] = "Posicionado"
L["PLACED ON FRAME"] = "POSICIONADO NO QUADRO"
L["PLACEMENT"] = "POSICIONAMENTO"
L["Play Once"] = "Reproduzir uma vez"
L["Player Dispellable"] = "Dissipável pelo jogador"
L["Player Frames"] = "Quadros de jogador"
L["Player Range"] = "Intervalo de jogadores"
L["Players Grow From"] = "Jogadores crescem a partir de"
L["Players Per Column"] = "Jogadores por coluna"
L["Players Per Row"] = "Jogadores por linha"
L["Players stack horizontally, groups grow top-to-bottom."] = [=[Os jogadores se empilham horizontalmente, os grupos crescem de cima para baixo.
]=]
L["Players stack vertically, groups grow left-to-right."] = "Os jogadores se empilham verticalmente, os grupos crescem da esquerda para a direita."
L["Please enter a profile name."] = "Por favor, digite um nome de perfil."
L["Please select an action!"] = "Por favor, selecione uma ação!"
L["Poison"] = "Veneno"
L["Position"] = "Posição"
L["Position & anchors"] = "Posição e âncoras"
L["Position managed by: %s"] = "Posição gerenciada por: %s"
L["Position Overridden"] = "Posição substituída"
L["Position reset."] = "Posição redefinida."
L["Power"] = "Poder"
L["Power %"] = "% de poder"
L["Power Bar Alpha"] = "Opacidade da barra de recurso"
L["Power Deficit"] = "Déficit de poder"
L["Power Type"] = "Tipo de poder"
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
L["Press key/click/scroll..."] = "Pressione tecla/clique/role..."
L["Preview"] = "Prévia"
L["Preview placeholder (visual mockup)"] = "Espaço reservado de pré-visualização (modelo visual)"
L["Preview Scale"] = "Escala de pré-visualização"
L["Preview Sound"] = "Pré-visualizar som"
L["Preview:"] = "Prévia:"
L["Priest"] = "Sacerdote"
L["Priority"] = "Prioridade"
L["Priority:"] = "Prioridade:"
L["Private Aura Dispel Overlay"] = "Sobreposição de dissipação de aura privada"
L["Private Aura Dispels"] = "Dissipações de aura privada"
L["Private Aura Overlay Setup"] = "Configuração de sobreposição de aura privada"
L["Proc"] = "Proc"
L["Proc Start Flash"] = "Flash de início de proc"
L["Profile \"%s\" has no overrides."] = "O perfil \"%s\" não possui substituições."
L["Profile '%s' already exists."] = "O perfil '%s' já existe."
L["Profile Actions"] = "Ações do perfil"
L["Profile imported successfully!"] = "Perfil importado com sucesso!"
L["Profile matched to loadout"] = "Perfil associado ao equipamento"
L["Profile Name"] = "Nome do perfil"
L["Profile not found"] = "Perfil não encontrado"
L["Profile Settings"] = "Configurações do perfil"
L["Profile:"] = "Perfil:"
L["Profile: %s"] = "Perfil: %s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Perfil: %s%s%s
%s%d compatível%s   %s%d incompatível%s   %s%d total%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Perfil: %s%s%s
%s%d compatível%s   %s%d incompatível%s   %s%d total%s]=]
L["Profiles"] = "Perfis"
L["Pull Timer"] = "Cronômetro de Pull"
L["Pull Timer Duration"] = "Duração do Cronômetro de Pull"
L["Pulsate"] = "Pulsar"
L["Pulsate Backing Frame"] = "Pulsar quadro de fundo"
L["Pulsate Border"] = "Borda pulsante"
L["Pulse"] = "Pulso"
L["Pulse Animation"] = "Animação de pulso"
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
L["Rage"] = "Raiva"
L["Raid"] = "Raide"
L["RAID"] = "RAIDE"
L["Raid Auto Layouts"] = "Layouts automáticos de raide"
L["Raid Buffs"] = "Bônus de raide"
L["Raid Debuffs"] = "Penalidades de raide"
L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "Os quadros de raide estão desativados no momento. As alterações aqui serão aplicadas após reativar Raide na aba Geral e recarregar."
L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "Os quadros de raide estão desativados. Ative-os nas configurações Gerais para usar o modo de teste de raide."
L["Raid frames centered."] = "Quadros de raide centralizados."
L["Raid Group Labels"] = "Rótulos de grupo de raide"
L["Raid In Combat"] = "Raide em combate"
L["Raid Layout Mode"] = "Modo de layout de raide"
L["Raid Position"] = "Posição de raide"
L["Raid position reset."] = "Posição da raide redefinida."
L["Raid Role (MT/MA)"] = "Função de raide (TP/AP)"
L["Raid Role Icon (MT/MA)"] = "Ícone de função de raide (TP/AP)"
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
L["Ranged DPS"] = "DPS à distância"
L["Ready Check"] = "Verificação de prontidão"
L["Ready Check Icon"] = "Ícone de verificação de prontidão"
L["Ready to copy"] = "Pronto para copiar"
L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "Reconstrói a lista de elementos a partir do seu texto embutido atual de nome, vida e status. Isso substitui todos os elementos existentes do Editor de Texto para este modo."
L["Received nicknames"] = "Apelidos recebidos"
L["Received only"] = "Apenas recebidos"
L["Recommended"] = "Recomendado"
L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "Recomendado: ative 'Todas as Penalidades' para ver todas as penalidades relevantes, especialmente para curandeiros."
L["Recovered %d raid settings from interrupted auto layout editing session."] = "%d configurações de raide recuperadas de uma sessão de edição de layout automático interrompida."
L["Reduced Max Health"] = "Vida máxima reduzida"
L["Refresh"] = "Atualizar"
L["Reload & Disable Blizzard Party"] = "Recarregar e desativar Grupo da Blizzard"
L["Reload & Disable Blizzard Raid"] = "Recarregar e desativar Raide da Blizzard"
L["Reload & Enable Blizzard Party"] = "Recarregar e ativar Grupo da Blizzard"
L["Reload & Enable Blizzard Raid"] = "Recarregar e ativar Raide da Blizzard"
L["Reload Later"] = "Recarregar mais tarde"
L["Reload Now"] = "Recarregar agora"
L["Reload Required"] = "Recarregamento necessário"
L["Reload UI"] = "Recarregar IU"
L["Remove all bindings from the current profile."] = "Remove todos os atalhos do perfil atual."
L["Remove Offline"] = "Remover desconectados"
L["Remove this pinned set? Its members and settings will be lost."] = "Remover este conjunto fixado? Seus membros e configurações serão perdidos."
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "Remove todas as substituições do Editor de Auras deste layout automático, restaurando-o para corresponder ao seu perfil global."
L["Removes your player frame from the DandersFrames party display."] = "Remove seu quadro de jogador da exibição de grupo do DandersFrames."
L["Rename"] = "Renomear"
L["Rename preset:"] = "Renomear predefinição:"
L["Rendering"] = "Renderização"
L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "Renderiza o texto com suavização signed-distance-field para bordas mais nítidas em qualquer tamanho. Aplica-se apenas aos estilos Nenhum e Contorno (não a Monocromático, Espesso ou Sombra)."
L["Replace"] = "Substituir"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "Substitui o seletor de cores da Blizzard pelo seletor de cores do DandersFrames neste addon."
L["Replace Buffs"] = "Substituir bônus"
L["Request"] = "Solicitação"
L["Res + Mass"] = "Ressurreição + Massa"
L["Res + Mass + Combat"] = "Ressurreição + Massa + Combate"
L["Reset"] = "Restaurar"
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
L["Reset All Aura Configs"] = "Redefinir todas as configurações de aura"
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
L["Reset Border to Inherited"] = "Redefinir borda para herdado"
L["Reset Colors to Default"] = "Redefinir cores para o padrão"
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Redefinir o perfil atual para o padrão?
Isso redefinirá AMBAS as configurações de Grupo e Raide.]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Redefinir o perfil atual para o padrão?
Isso redefinirá AMBAS as configurações de Grupo e Raide.]=]
L["Reset Page"] = "Redefinir página"
L["Reset Position"] = "Redefinir posição"
L["Reset Position to Global"] = "Redefinir posição para global"
L["Reset Profile to Defaults"] = "Redefinir perfil para o padrão"
L["Reset to Defaults"] = "Restaurar Padrão"
L["Reset to Global"] = "Redefinir para Global"
L["Reset to Global Order"] = "Redefinir para a ordem global"
L["Reset to inherited value"] = "Redefinir para valor herdado"
L["Reset: %s"] = "Redefinir: %s"
L["Resource Bar"] = "Barra de recurso"
L["Resource Bar Settings"] = "Configurações da barra de recurso"
L["Resource Colors"] = "Cores de recurso"
L["Rested Indicator"] = "Indicador de descanso"
L["Resurrection"] = "Ressurreição"
L["Resurrection Icon"] = "Ícone de ressurreição"
L["Resurrection Icon Tooltips"] = "Dicas do ícone de ressurreição"
L["Reverse Fill"] = "Inverter preenchimento"
L["Reverse Fill Direction"] = "Inverter direção de preenchimento"
L["Reverse Order"] = "Ordem inversa"
L["Reverse Overlay Fill"] = "Inverter preenchimento da sobreposição"
L["Reverse Position"] = "Posição inversa"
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
L["Right-click: Edit/View"] = "Clique direito: Editar/Visualizar"
L["Ripple"] = "Ondulação"
L["Rogue"] = "Ladino"
L["Role"] = "Função"
L["Role Colors"] = "Cores de função"
L["Role Icon"] = "Ícone de função"
L["Role Priority"] = "Prioridade de função"
L["Row Spacing"] = "Espaçamento de linha"
L["Rows"] = "Linhas"
L["Rows Grow From"] = "Linhas crescem a partir de"
L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "A regra #%d (%s) está mais acima na lista e já corresponde a esses nomes, então esta regra nunca se aplica. Mova-a acima de #%d para usá-la."
L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "As regras são verificadas de cima para baixo — a primeira que corresponder a um nome prevalece. Arraste uma linha pela alça para alterar a prioridade."
L["Run"] = "Executar"
L["Run Overlay Setup Wizard"] = "Executar assistente de configuração da sobreposição"
L["Run Script"] = "Executar Script"
L["Run Setup Wizard"] = "Executar assistente de configuração"
L["Runic Power"] = "Poder Rúnico"
L["Runtime"] = "Tempo de execução"
L["Save"] = "Salvar"
L["Save & Close"] = "Salvar e fechar"
L["Save Changes"] = "Salvar alterações"
L["Saved nicknames"] = "Apelidos salvos"
L["Scale"] = "Escala"
L["Script Runner"] = "Executador de Script"
L["Search fonts..."] = "Buscar fontes..."
L["Search sounds..."] = "Buscar sons..."
L["Search spells..."] = "Buscar feitiços..."
L["Search textures..."] = "Buscar texturas..."
L["Search..."] = "Buscar..."
L["Seconds"] = "Segundos"
L["See Also:"] = "Veja também:"
L["Segment Reveal"] = "Revelação de segmento"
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
L["Self Position"] = "Posição própria"
L["Self-Target Color"] = "Cor de alvo próprio"
L["Separate Melee & Ranged DPS"] = "Separar DPS corpo a corpo e à distância"
L["Separate Pet Group"] = "Grupo de ajudantes separado"
L["Separator"] = "Separador"
L["Set a font and outline style, then click Apply to update ALL text elements."] = "Defina uma fonte e estilo de contorno, depois clique em Aplicar para atualizar TODOS os elementos de texto."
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
L["Settings to Apply"] = "Configurações a aplicar"
L["Setup"] = "Configuração"
L["Setup Wizards"] = "Assistentes de configuração"
L["Shadow"] = "Sombra"
L["Shadow Color"] = "Cor da sombra"
L["Shadow Colour"] = "Cor da sombra"
L["Shadow offset and colour are controlled in General > Global Fonts."] = "O deslocamento e a cor da sombra são controlados em Geral > Fontes globais."
L["Shadow Offset X"] = "Deslocamento X da sombra"
L["Shadow Offset Y"] = "Deslocamento Y da sombra"
L["Shadow Settings"] = "Configurações de sombra"
L["Shadow settings are controlled in General > Global Fonts."] = "As configurações de sombra são controladas em Geral > Fontes globais."
L["Shadow Size"] = "Tamanho da sombra"
L["Shadow X Offset"] = "Deslocamento X da sombra"
L["Shadow Y Offset"] = "Deslocamento Y da sombra"
L["Shaman"] = "Xamã"
L["Share now"] = "Compartilhar agora"
L["Share via"] = "Compartilhar via"
L["Shared"] = "Compartilhado"
L["Shared Border"] = "Borda compartilhada"
L["Sharing & Sync"] = "Compartilhamento e sincronização"
L["Shields & Heals"] = "Escudos e curas"
L["Shift+Left Click"] = "Shift+Clique esquerdo"
L["Shift+Right Click"] = "Shift+Clique direito"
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
L["Show Debuffs"] = "Exibir penalidades"
L["Show Dispel Icon"] = "Mostrar ícone de dissipação"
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
L["Show in content types:"] = "Mostrar nos tipos de conteúdo:"
L["Show in Solo Mode"] = "Mostrar no modo solo"
L["Show Interrupted Visual"] = "Mostrar visual de interrupção"
L["Show Label"] = "Mostrar rótulo"
L["Show LFG Eye for Cross-Instance"] = "Mostrar olho de BPG para entre instâncias"
L["Show Main Assist"] = "Mostrar assistente principal"
L["Show Main Tank"] = "Mostrar tanque principal"
L["Show Minimap Button"] = "Mostrar botão do minimapa"
L["Show On Current Health Only"] = "Mostrar somente na vida atual"
L["Show on Hover Only"] = "Mostrar somente ao passar o mouse"
L["Show only friendly boss units that can be healed"] = "Mostrar apenas unidades de chefe amigáveis que podem ser curadas"
L["Show Overheal"] = "Mostrar cura excedente"
L["Show Overlay For"] = "Mostrar sobreposição para"
L["Show Overshield Glow"] = "Mostrar brilho de escudo excedente"
L["Show Party/Raid Side Menu"] = "Mostrar menu lateral de Grupo/Raide"
L["Show Pets"] = "Mostrar ajudantes"
L["Show rested indicators when in a rested area (inn, city)."] = "Mostra indicadores de descanso quando em uma área de descanso (estalagem, cidade)."
L["Show Shadow"] = "Mostrar sombra"
L["Show Spell Name"] = "Mostrar nome do feitiço"
L["Show Stacks"] = "Mostrar aplicações"
L["Show Tank"] = "Mostrar tanque"
L["Show Target Name"] = "Mostrar nome do alvo"
L["Show the animated ZZZ icon on the player frame."] = "Mostra o ícone animado de ZZZ no quadro do jogador."
L["Show the DF color picker when any addon opens a color picker."] = "Mostra o seletor de cores do DF quando qualquer addon abre um seletor de cores."
L["Show Timer"] = "Mostrar temporizador"
L["Show Untargeted Casts"] = "Mostrar conjurações sem alvo"
L["Show When Missing"] = "Mostrar quando ausente"
L["Show X Mark"] = "Mostrar marca X"
L["Show:"] = "Exibir:"
L["Shows a border ring around the entire frame when a boss debuff is active."] = "Mostra um anel de borda ao redor de todo o quadro quando uma penalidade de chefe está ativa."
L["Shows a colored border/glow when a dispellable debuff is present."] = "Mostra uma borda/brilho colorido quando uma penalidade dissipável está presente."
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "Mostra um brilho na vida máxima quando a absorção excede o limite de restrição."
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "Mostra um ícone quando um inimigo está lançando um feitiço que tem como alvo um membro do grupo/raide."
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "Mostra um ícone quando membros do grupo têm uma recarga defensiva ativa (Supressão de Dor, Cascaferro, etc.)."
L["Shows crossed swords on a party/raid member who is in combat."] = "Mostra espadas cruzadas em um membro do grupo/raide que está em combate."
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "Mostra efeitos que reduzem a cura recebida (como acúmulos de Necrótica)."
L["Shows icon when party members are missing raid buffs."] = "Mostra um ícone quando membros do grupo estão sem os bônus de raide."
L["Shows incoming targeted spells on YOU in the center of your screen."] = "Mostra feitiços direcionados a VOCÊ no centro da tela."
L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "É exibido em um membro do grupo/raide amigável que está carregando um objetivo de campo de batalha (bandeira, orbe). Ativo somente dentro de campos de batalha."
L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "Mostra a roda de sinalização e o menu de gerenciamento de grupo quando os quadros da Blizzard estão desativados."
L["Shows the ping wheel & party management menu."] = "Mostra a roda de marcação e o menu de gerenciamento de grupo."
L["Sides Axis"] = "Eixo dos lados"
L["Sides Only"] = "Somente os lados"
L["Single Select"] = "Seleção única"
L["Size"] = "Tamanho"
L["Size & Orientation"] = "Tamanho e orientação"
L["Size & Spacing"] = "Tamanho e espaçamento"
L["Skip for now"] = "Pular por agora"
L["Skyfury (Shaman)"] = "Fúria Celeste (Xamã)"
L["Smart Res:"] = "Ressurreição inteligente:"
L["Smart Resurrection"] = "Ressurreição inteligente"
L["Smooth Bar Animation"] = "Animação de barra suave"
L["Snap to Grid"] = "Ajustar à grade"
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "Encaixa tamanhos e bordas em pixels exatos para uma renderização nítida."
L["Solid"] = "Sólido"
L["Solid (BLEND)"] = "Sólido (BLEND)"
L["Solid Border"] = "Borda sólida"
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
L["Sorted with Group"] = "Ordenado com o grupo"
L["Sorting"] = "Ordenação"
L["Sound"] = "Som"
L["Sound Alert"] = "Alerta sonoro"
L["Sound Alerts"] = "Alertas sonoros"
L["Sound alerts only work when you are in a group."] = "Os alertas sonoros só funcionam quando você está em um grupo."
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
L["Specialization data not available."] = "Dados de especialização não disponíveis."
L["Spell Name"] = "Nome do feitiço"
L["Spell:"] = "Feitiço:"
L["Spells"] = "Feitiços"
L["Spells flagged as important by Blizzard."] = "Feitiços marcados como importantes pela Blizzard."
L["Split (Mine + Others)"] = "Dividido (Minhas + de outros)"
L["Square"] = "Quadrado"
L["Stack Anchor"] = "Âncora de aplicações"
L["Stack Count"] = "Contagem de aplicações"
L["Stack Font"] = "Fonte das aplicações"
L["Stack Minimum"] = "Mínimo de aplicações"
L["Stack Offset X"] = "Deslocamento X das aplicações"
L["Stack Offset Y"] = "Deslocamento Y das aplicações"
L["Stack Outline"] = "Contorno das aplicações"
L["Stack Scale"] = "Escala das aplicações"
L["Stack Text"] = "Texto das aplicações"
L["Stack Text Color"] = "Cor do texto das aplicações"
L["Standalone"] = "Independente"
L["Standard Buffs are also visible on frames."] = "Os bônus padrão também estão visíveis nos quadros."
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
L["Starts with"] = "Começa com"
L["Starts with: matches any character whose name begins with this text."] = "Começa com: corresponde a qualquer personagem cujo nome comece com este texto."
L["State Overrides"] = "Substituições de estado"
L["Static"] = "Estático"
L["Static (No Reorder)"] = "Estático (sem reordenação)"
L["Status"] = "Status"
L["Status Icon Text Settings"] = "Configurações do Texto do Ícone de Status"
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
L["Style"] = "Estilo"
L["Suffix"] = "Sufixo"
L["Summary"] = "Resumo"
L["Summary Step"] = "Etapa de resumo"
L["Summon"] = "Invocação"
L["Summon Icon"] = "Ícone de invocação"
L["Switched to profile: %s"] = "Trocado para o perfil: %s"
L["Symbiotic Relationship"] = "Relação simbiótica"
L["Sync"] = "Sincronizar"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Sincronizar as configurações de %s?

Isso copiará as configurações atuais de %s para %s e as manterá sincronizadas.]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Sincronizar as configurações de %s?

Isso copiará as configurações atuais de %s para %s e as manterá sincronizadas.]=]
L["Sync from WoW"] = "Sincronizar do WoW"
L["Sync with %s"] = "Sincronizar com %s"
L["Sync: %s"] = "Sincronização: %s"
L["Synced with %s"] = "Sincronizado com %s"
L["Synced: %s"] = "Sincronizado: %s"
L["Tank"] = "Tanque"
L["Tanking (Red)"] = "Tankando (Vermelho)"
L["Tanking Text"] = "Texto de tankagem"
L["Tanks"] = "Tanques"
L["Target Marker Icon"] = "Ícone de marcador de alvo"
L["Target Name"] = "Nome do alvo"
L["Target Name Class Color"] = "Cor de classe do nome do alvo"
L["Target on cast"] = "Definir como alvo ao conjurar"
L["Target Order"] = "Ordem de alvo"
L["Target Type:"] = "Tipo de alvo:"
L["Target Unit"] = "Selecionar unidade"
L["Target unit when click-casting"] = "Definir unidade como alvo ao usar clique-conjuração"
L["Targeted List"] = "Lista de Alvejados"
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
L["Test"] = "Testar"
L["Test Count"] = "Contagem de teste"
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
L["Text Elements"] = "Elementos de texto"
L["Text Format"] = "Formato de texto"
L["Text Group"] = "Grupo de texto"
L["Text Groups"] = "Grupos de texto"
L["Text Position"] = "Posição do texto"
L["Text Scale"] = "Escala do texto"
L["Texts"] = "Textos"
L["Texture"] = "Textura"
L["Texture & Colors"] = "Textura e cores"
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
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[O novo perfil altera quais modos de quadro estão ativados. É necessário recarregar a interface para aplicar isso.
 
Recarregar agora?]=]
L["These defaults apply to all text elements that haven't been individually customized."] = "Esses padrões se aplicam a todos os elementos de texto que não foram personalizados individualmente."
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "Essas configurações se aplicam ao usar o estilo de contorno 'Sombra'. Use deslocamentos maiores para sombras mais dramáticas."
L["Thick Outline"] = "Contorno grosso"
L["Thickness"] = "Espessura"
L["This allows normal clicking on unit frames to select targets while traveling."] = "Isso permite o clique normal nos quadros de unidade para selecionar alvos enquanto viaja."
L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "Este amigo do Battle.net não pôde ser correspondido após uma atualização. Remova esta regra e adicione-o novamente."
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
L["This includes druid flight form, but not ground mounts."] = "Isso inclui a forma de voo de druida, mas não montarias terrestres."
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "Esta é uma lista selecionada pela Blizzard. Feitiços adicionais não podem ser incluídos, pois estes são os únicos feitiços permitidos pela Blizzard. Se mais forem permitidos no futuro, serão adicionados a esta lista."
L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "Isso apenas altera quem controla os nomes nos quadros do DandersFrames - você pode alterar isso depois nas configurações de Apelidos."
L["this option"] = "esta opção"
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "Esta sobreposição é renderizada pela Blizzard e possui personalização limitada. É separada da sobreposição do DandersFrames acima."
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Este perfil foi criado para %s%s%s.
Alguns atalhos podem não ser compatíveis com %s%s%s.]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Este perfil foi criado para %s%s%s.
Alguns atalhos podem não ser compatíveis com %s%s%s.]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "Esta configuração difere do valor do perfil global. Clique no botão de redefinir para reverter."
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "Esta configuração está sendo substituída pelo perfil de layout automático ativo. Para alterá-la, edite o perfil na aba Layouts Automáticos."
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "Esta etapa mostra automaticamente uma revisão de todas as respostas do usuário. É sempre a última etapa."
L["This warning will not appear again after confirming."] = "Este aviso não aparecerá novamente após a confirmação."
L["This will clear all of your custom blacklist toggles."] = "Isso limpará todas as suas alternâncias personalizadas de lista negra."
L["Threat %"] = "% de ameaça"
L["Threat & Range"] = "Ameaça e alcance"
L["Threat Colors"] = "Cores de ameaça"
L["Threat on Current Target"] = "Ameaça no alvo atual"
L["Threshold Mode"] = "Modo de limite"
L["Time Remaining"] = "Tempo restante"
L["Timing"] = "Tempo"
L["Tint"] = "Tonalidade"
L["Tint Color"] = "Cor da tonalidade"
L["Tint Entire Bar"] = "Tingir barra inteira"
L["Tint Opacity"] = "Opacidade da tonalidade"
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
L["Too many to show here."] = "Muitos para exibir aqui."
L["Tooltips"] = "Dicas"
L["Top"] = "Parte superior"
L["Top Edge"] = "Borda superior"
L["Top Left"] = "Superior esquerdo"
L["Top Right"] = "Superior direito"
L["Top to Bottom"] = "De cima para baixo"
L["Total:"] = "Total:"
L["Track Highest Duration"] = "Rastrear maior duração"
L["Track Lowest Duration"] = "Rastrear menor duração"
L["Trigger"] = "Gatilho"
L["Trigger Mode"] = "Modo de gatilho"
L["TRIGGERED BY"] = "ACIONADO POR"
L["Truncate Mode"] = "Modo de truncamento"
L["Truncation"] = "Truncamento"
L["Type"] = "Tipo"
L["Type /dfarena again to disable"] = "Digite /dfarena novamente para desativar"
L["Type:"] = "Tipo:"
L["UI Scale:"] = "Escala da interface:"
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "Categorias desmarcadas não são registradas de forma alguma. Desative categorias ruidosas antes de reproduzir um bug para manter o buffer focado."
L["Uninterruptible Color"] = "Cor de não interrompível"
L["Unit Frame"] = "Quadro de unidade"
L["Unit Frame Sorting"] = "Ordenação do quadro de unidade"
L["Unit Selection"] = "Seleção de unidade"
L["Units at or above this health percent are faded."] = "Unidades com essa porcentagem de vida ou acima dela desaparecem."
L["Units Per Row"] = "Unidades por linha"
L["Unknown"] = "Desconhecido"
L["Unknown error"] = "Erro desconhecido"
L["Unlock"] = "Destravar"
L["Unlock Frames"] = "Destravar quadros"
L["Unnamed"] = "Sem nome"
L["Up"] = "Cima"
L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "Uso: /df clearoverride <chave|prefixo|all>  (veja /df overrides para as chaves)"
L["Use"] = "Usar"
L["USE"] = "USAR"
L["Use %s"] = "Usar %s"
L["Use %s nicknames"] = "Usar apelidos de %s"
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
L["Use FrameSort Addon"] = "Usar addon FrameSort"
L["Use Group-Based Layout"] = "Usar layout baseado em grupo"
L["Use recommended defaults"] = "Usar padrões recomendados"
L["Use Role Color"] = "Usar cor de função"
L["Use Seconds Instead of Percent"] = "Usar segundos em vez de porcentagem"
L["Use the + button above to add your first element."] = "Use o botão + acima para adicionar seu primeiro elemento."
L["Uses a single border per frame. Highest priority wins."] = "Usa uma única borda por quadro. A maior prioridade prevalece."
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "Usa rastreamento de conjuração para identificar feitiços que o WoW marca como secretos. Rastreia apenas suas próprias conjurações."
L["Uses party frame settings/position"] = "Usa as configurações/posição do quadro de grupo"
L["Using highest duration trigger"] = "Usando o gatilho de maior duração"
L["Using lowest duration trigger"] = "Usando o gatilho de menor duração"
L["Using spec default"] = "Usando o padrão da especialização"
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
L["Warlock"] = "Bruxo"
L["Warn About Untrackable Duplicates"] = "Avisar sobre duplicatas não rastreáveis"
L["Warnings + Errors"] = "Avisos + Erros"
L["Warrior"] = "Guerreiro"
L["Weight"] = "Peso"
L["What should '%s' do with this setting?"] = "O que '%s' deve fazer com esta configuração?"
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
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "Quando você entra em um conteúdo correspondente, as substituições do layout são aplicadas sobre suas configurações globais. Se nenhum layout corresponder, as configurações globais são usadas como estão."
L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "Em qual canal de áudio os sons de alerta são reproduzidos. Geral mantém os alertas audíveis mesmo com Efeitos sonoros ou Música mudos."
L["Which aura data source would you like to use?"] = "Qual fonte de dados de aura você gostaria de usar?"
L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "Quais curas recebidas a barra exibe: todas as fontes, apenas as suas, ou apenas de outros."
L["While editing, each setting shows its override status:"] = "Durante a edição, cada configuração mostra seu status de substituição:"
L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "Enquanto estiver em um grupo de raide, você só pode editar o layout ativo. Saia do grupo de raide para editar outros layouts."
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
L["X Color"] = "X Cor"
L["X Mark"] = "X Marca"
L["X Position"] = "Posição X"
L["X Size"] = "X Tamanho"
L["Y Position"] = "Posição Y"
L["Yellow=high, Orange=highest, Red=tanking."] = "Amarelo=Alto, LAranja=Muito Alto, Vermelho=Tankando."
L["Yes"] = "Sim"
L["Yes, set it up"] = "Sim, configure-o"
L["You are not in a guild."] = "Você não está em um grêmio."
L["Your nickname (broadcast)"] = "Seu apelido (transmissão)"
L["YOUR PROFILES"] = "SEUS PERFIS"
L["Z to A"] = "Z ao A"
L["Zoom Icon"] = "Ampliar ícone"

