-- Populate DF_AllLocales["ruRU"] so Core.lua's ADDON_LOADED handler
-- can apply this locale's translations as an overlay if the user's
-- languageOverride selects it. No AceLocale interaction here — the
-- overlay step happens once the SavedVariable is actually populated,
-- which is only guaranteed at ADDON_LOADED time (not file-scope).
DF_AllLocales = DF_AllLocales or {}
DF_AllLocales.ruRU = {}
local L = DF_AllLocales.ruRU
L["    Show Frame Glow"] = "    Свечение рамки"
L["    Show ZZZ Icon"] = "    Иконка отдыха (Zzz)"
L["— (shared across specs)"] = "- (общие для специализаций)"
L["— click to edit"] = "- нажмите для изменения"
L[" filter"] = " фильтр"
L[" filters"] = " фильтры"
L[" indicator"] = " индикатор"
L[" indicators"] = " индикаторы"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ Примечание: на сквозных иконках подсказки не отображаются."
L["' profile."] = "' профиль."
L[" then "] = " затем "
L["\"%s\" will be overwritten."] = "\"%s\" будет перезаписан."
L["%"] = "%"
L["%d - %d players"] = "%d - %d игроков"
L["%d binds"] = "Привязок: %d"
L["%d blacklisted"] = "%d в черном списке"
L["%d filters"] = "Фильтров: %d"
L["%d of %d IDs"] = "%d из %d ID"
L["%d of %d tracked"] = "%d из %d отслеживается"
L["%d overridden"] = "%d переопределено"
L["%d override"] = "%d переопределение"
L["%d overrides"] = "%d переопределений"
L["%d players"] = "%d игроков"
L["%d received"] = "%d получено"
L["%d rules"] = "%d правил"
L["%d spells"] = "Заклинаний: %d"
L["%d%% and above"] = "%d%% и выше"
L["%d-%d players"] = "%d-%d игроков"
L["%d-%d%%"] = "%d-%d%%"
L["%d-%ds"] = "%d-%d сек."
L["%ds and above"] = "%d сек. и выше"
L["%s - Position"] = "%s - Позиция"
L["%s (%s only)"] = "%s (только %s)"
L["%s (%s)"] = "%s (%s)"
L["%s (Copy)"] = "%s (Копия)"
L["%s (currently %s)"] = "%s (сейчас %s)"
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s - это списки аур. Вы создаете их на этой странице, а затем каждый индикатор выбирает нужные на своей собственной странице:

%s
%s
%s - внутри группы фильтров

%s работают иначе: эти категории созданы Blizzard, они фиксированы, и вы выбираете их на странице панели дебаффов. Группы дебаффов в Aura Designer используют те же категории.

Редактирование фильтра меняет его везде, где он используется.]=]
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s - это списки аур. Вы создаете их на этой странице, а затем каждый индикатор выбирает нужные на своей собственной странице:

%s
%s
%s - внутри группы фильтров

%s работают иначе: эти категории созданы Blizzard, они фиксированы, и вы выбираете их на странице панели дебаффов. Группы дебаффов в Aura Designer используют те же категории.

Редактирование фильтра меняет его везде, где он используется.]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "Обнаружен %s. Какой аддон для каста по клику вы хотите использовать?"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "Обнаружен %s. Какой аддон для каста по клику вы хотите использовать?"
L["%s or %s"] = "%s или %s"
L["%s settings reset to defaults."] = "Настройки %s сброшены по умолчанию."
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%sОбщие: 80%s %s- Значение совпадает с общим, переопределение не сохранено%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%sИзменено%s %s- Значение отличается от общего. Нажмите%s %sсброс%s, %sчтобы вернуть.%s"
L["(%d found)"] = "(найдено: %d)"
L["(click header to edit)"] = "(нажмите на заголовок для редактирования)"
L["(Empty)"] = "(Пусто)"
L["(Global: %s)"] = "(Общий: %s)"
L["(missing)"] = "(отсутствует)"
L["(none)"] = "(нет)"
L["(offline)"] = "(не в сети)"
L["(skipped)"] = "(пропущено)"
L["..."] = "..."
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=['?

Это скопирует ваши текущие настройки, а затем применит выбранные категории импорта поверх них.]=]
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=['?

Это скопирует ваши текущие настройки, а затем применит выбранные категории импорта поверх них.]=]
L["[Char]"] = "[Перс]"
L["[Cus]"] = "[Польз]"
L["[Gen]"] = "[Общ]"
L["[Linked]"] = "[Связано]"
L["[Override]"] = "[Переопределение]"
L["[Party]"] = "[Группа]"
L["[Raid]"] = "[Рейд]"
L["[Unassigned]"] = "[Не назначено]"
L["+ Add"] = "+ Добавить"
L["+ Add aura"] = "+ Добавить ауру"
L["+ Add Indicator"] = "+ Добавить индикатор"
L["+ Add Layout"] = "+ Добавить макет"
L["+ Add Option"] = "+ Добавить опцию"
L["+ Add Step"] = "+ Добавить шаг"
L["+ Add Trigger"] = "+ Добавить триггер"
L["+ Create Group"] = "+ Создать группу"
L["+ Drop Item"] = "+ Предмет добычи"
L["+ Import Filter"] = "+ Импортировать фильтр"
L["+ New"] = "+ Новый"
L["+ New Buff Filter"] = "+ Новый фильтр баффов"
L["+ New Wizard"] = "+ Новый мастер настройки"
L["+%d triggers"] = "+%d триггеров"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = "Возникли проблемы с отображением определенных баффов или дебаффов? • Этот мастер-настройки поможет вам выбрать правильные настройки ауры."
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = "Возникли проблемы с отображением определенных баффов или дебаффов? • Этот мастер-настройки поможет вам выбрать правильные настройки ауры."
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• Текст имени
• Текст здоровья
• Текст статуса (Мертв/Не в сети)
• Стаки и время бафов
• Стаки и время дебаффов
• Текст фрейма питомца
• Время произнесения заклинания в цель
• Время действия защитных иконок
• Текст иконок статуса (Воскр., Призыв и т.д.)
• Метки групп (Рейд)]=]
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
• Pinned Frames]=] ] = "• Текст имени • Текст здоровья • Текст статуса (Мертв/Оффлайн) • Заряды и время баффов • Заряды и время дебаффов • Текст фрейма питомца • Время применяемого заклинания цели • Время защитных эффектов • Текст иконки статуса (Воскр., Призыв и т.д.) • Метки групп (Рейд) • Список целей • Личное применяемое заклинание цели • Индикаторы конструктора аур • Закрепленные фреймы"
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• Текст имени
• Текст здоровья
• Текст статуса (Мертв/Оффлайн)
• Стаки и время бафов
• Стаки и время дебаффов
• Текст фрейма питомца
• Время произнесения заклинания в цель
• Время действия защитных иконок
• Текст иконок статуса (Воскр., Призыв и т.д.)
• Метки групп (Рейд)]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• Рекомендуемые настройки подходят большинству игроков
• Ручной режим позволяет точно настроить каждый фильтр]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• Рекомендуемые настройки подходят большинству игроков
• Ручной режим позволяет точно настроить каждый фильтр]=]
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
• Pinned Frames]=] ] = [=[• Конструктор текста (имя, здоровье, статус и свой текст)
• Стак и длительность баффа
• Стак и длительность дебаффа
• Текст фрейма питомца
• Длительность заклинания в цели
• Длительность защитной иконки
• Текст всех иконок (воскрешение, призыв и т.д.)
• Метки групп (Рейд)
• Список целей
• Личное заклинание в цели
• Индикаторы Aura Designer
• Закрепленные фреймы]=]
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
• Pinned Frames]=] ] = [=[• Конструктор текста (имя, здоровье, статус и свой текст)
• Стак и длительность баффа
• Стак и длительность дебаффа
• Текст фрейма питомца
• Длительность заклинания в цели
• Длительность защитной иконки
• Текст всех иконок (воскрешение, призыв и т.д.)
• Метки групп (Рейд)
• Список целей
• Личное заклинание в цели
• Индикаторы Aura Designer
• Закрепленные фреймы]=]
L["0=Auto, Higher=On top of more elements"] = "0=Авто, чем выше - тем больше элементов перекрывается"
L["1"] = "1"
L["1 = High"] = "1 = Высокий"
L["1 filter"] = "1 фильтр"
L["1 received"] = "1 получено"
L["1 rule"] = "1 правило"
L["1. Open ElvUI config with %s/ec%s"] = "1. Откройте настройки ElvUI через %s/ec%s"
L["10 = Low"] = "10 = Низкий"
L["12.1 AuraContainer factory (build, filters, capability gate)"] = "12.1 Фабрика AuraContainer (сборка, фильтры, шлюз возможностей)"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. Перейдите в %sРамки юнитов%s (меню слева)"
L["20 (Fixed)"] = "20 (Фиксировано)"
L["20 players (fixed)"] = "20 игроков (фикс.)"
L["25 icons from Google Material Symbols (Apache 2.0)"] = "25 иконок из Google Material Symbols (Apache 2.0)"
L["3. Click %sGeneral%s at the top"] = "3. Нажмите %sОбщие%s сверху"
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. Прокрутите вниз до %sОтключенные рамки Blizzard%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. В разделе %sГруппы%s снимите галочки с %sГруппа%s и %sРейд%s"
L["6. Click the reload button when prompted"] = "6. Нажмите кнопку перезагрузки при появлении запроса"
--[[Translation missing --]]
--[[ L["A bar that drains as it expires"] = "A bar that drains as it expires"--]] 
--[[Translation missing --]]
--[[ L["A condition group is empty and is being ignored."] = "A condition group is empty and is being ignored."--]] 
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[Несколько вещей, о которых нужно знать:
- Только группа - рейдовые фреймы не поддерживаются.
- Если у двух участников совпадают класс, роль, раса и пол, их невозможно различить, и иконка не отобразится (вы получите предупреждение по имени).
- Работа функции основана на поведении интерфейса Blizzard, которое официально не поддерживается. Blizzard может изменить его в любой момент - в этом случае функция просто перестанет работать, и исправить это не получится. Гарантии её долгосрочной работы нет.
]=]
L["A layout with this name already exists in %s"] = "Макет с таким названием уже существует в %s"
L["A newer version is available (%s). Get it on CurseForge."] = "Доступна более новая версия (%s). Скачайте её на CurseForge."
--[[Translation missing --]]
--[[ L["A page in this category has an overridden setting."] = "A page in this category has an overridden setting."--]] 
L["a placed indicator to remove it from the frame"] = "размещенный индикатор, чтобы удалить его из рамки"
L["a placed indicator to reposition it on the frame"] = "размещенный индикатор, чтобы изменить его положение"
L["A profile with this name already exists"] = "Профиль с таким названием уже существует"
--[[Translation missing --]]
--[[ L["A resurrection is being cast on this player."] = "A resurrection is being cast on this player."--]] 
--[[Translation missing --]]
--[[ L["A row of icons that arranges itself as auras come and go."] = "A row of icons that arranges itself as auras come and go."--]] 
--[[Translation missing --]]
--[[ L["A short guide to filters and the displays that use them."] = "A short guide to filters and the displays that use them."--]] 
--[[Translation missing --]]
--[[ L["A small coloured square"] = "A small coloured square"--]] 
--[[Translation missing --]]
--[[ L["A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."] = "A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."--]] 
L["A to Z"] = "От А до Я"
L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = "Изменение WoW API теперь мешает аддонам определять, кого из участников группы или рейда выбрал целью противник. Отображение заклинаний, нацеленных на участников группы (Group-frame Targeted Spells), больше не может работать и было отключено. Отображение личных заклинаний (Personal Targeted Spells) по-прежнему работает и будет предупреждать вас о заклинаниях, применяемых против вас."
L["Abbreviate"] = "Сократить"
L["Abbreviate (K/M)"] = "Сокращать (K/M)"
L["Above Health Bar"] = "Над полосой здоровья"
L["Above Owner"] = "Над владельцем"
L["Above Party"] = "Над группой"
L["Above Raid"] = "Над рейдом"
L["Absorb Amount"] = "Объем поглощения"
L["Absorb Shield"] = "Щит поглощения"
L["Absorbs"] = "Поглощение"
L["Accept from"] = "Принимать от"
--[[Translation missing --]]
--[[ L["Accepted Text"] = "Accepted Text"--]] 
L["Actions"] = "Действия"
L["active"] = "активен"
L["Active"] = "Активен"
L["Active Bindings"] = "Активные привязки"
L["Active Bindings (%d)"] = "Активные привязки (%d)"
L["ACTIVE INDICATORS"] = "АКТИВНЫЕ ИНДИКАТОРЫ"
L["Active:"] = "Активно:"
L["Actually, disable it"] = "На самом деле, отключить"
L["Add"] = "Добавить"
L["Add #showtooltip"] = "Добавить #showtooltip"
L["Add /stopcasting"] = "Добавить /stopcasting"
--[[Translation missing --]]
--[[ L["ADD A DEBUFF GROUP"] = "ADD A DEBUFF GROUP"--]] 
--[[Translation missing --]]
--[[ L["ADD A LAYOUT GROUP"] = "ADD A LAYOUT GROUP"--]] 
L["Add a nickname"] = "Добавить имя персонажа"
--[[Translation missing --]]
--[[ L["ADD AN INDICATOR"] = "ADD AN INDICATOR"--]] 
--[[Translation missing --]]
--[[ L["Add aura"] = "Add aura"--]] 
--[[Translation missing --]]
--[[ L["Add Color Stop"] = "Add Color Stop"--]] 
--[[Translation missing --]]
--[[ L["Add Filter"] = "Add Filter"--]] 
L["Add from"] = "Добавить из"
--[[Translation missing --]]
--[[ L["Add from Database"] = "Add from Database"--]] 
L["Add from:"] = "Добавить из:"
L["Add Group"] = "Добавить группу"
L["Add Item"] = "Добавить предмет"
L["Add Layout"] = "Добавить макет"
L["Add New Binding"] = "Добавить новую привязку"
--[[Translation missing --]]
--[[ L["Add Nickname"] = "Add Nickname"--]] 
L["Add Offline Player"] = "Добавить игрока не в сети"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = "Добавьте игроков из списка состава или используйте кнопки быстрого добавления"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = "Добавьте игроков из списка состава или используйте кнопки быстрого добавления"
L["Add Text Element"] = "Добавить текстовый элемент"
--[[Translation missing --]]
--[[ L["Add Trigger"] = "Add Trigger"--]] 
L["Added"] = "Добавить"
--[[Translation missing --]]
--[[ L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."] = "Added #%d as an unknown spell ID — name and icon will show if the ID is valid."--]] 
--[[Translation missing --]]
--[[ L["Added %s."] = "Added %s."--]] 
L["Additive (ADD)"] = "Аддитивное (ADD)"
L["Addon Language"] = "Язык аддона"
L["Addon nicknames conflict"] = "Обнаружен конфликт никнеймов в аддоне"
--[[Translation missing --]]
--[[ L["Adjust For Frame Border"] = "Adjust For Frame Border"--]] 
--[[Translation missing --]]
--[[ L["ADVANCED"] = "ADVANCED"--]] 
L["Advanced"] = "Расширенные"
L["Affected Elements"] = "Затронутые элементы"
L["AFK"] = "АФК"
L["AFK Icon"] = "Иконка АФК"
--[[Translation missing --]]
--[[ L["Aggro"] = "Aggro"--]] 
--[[Translation missing --]]
--[[ L["AGGRO"] = "AGGRO"--]] 
--[[Translation missing --]]
--[[ L["Aggro Flag"] = "Aggro Flag"--]] 
L["Aggro Highlight"] = "Подсветка угрозы"
L["Aggro Settings"] = "Настройки угрозы"
--[[Translation missing --]]
--[[ L["Alert Below (%)"] = "Alert Below (%)"--]] 
--[[Translation missing --]]
--[[ L["Alert Below (seconds)"] = "Alert Below (seconds)"--]] 
L["Alert if anyone is missing the buff"] = "Оповещать, если баф отсутствует на ком-либо"
L["Alert only if nobody has the buff"] = "Оповещать, только если бафа нет ни на ком"
--[[Translation missing --]]
--[[ L["Alert Text"] = "Alert Text"--]] 
L["Alert When Expiring"] = "Оповещать об истечении"
--[[Translation missing --]]
--[[ L["Alignment"] = "Alignment"--]] 
L["All"] = "Все"
--[[Translation missing --]]
--[[ L["All %s movers are turned off under DandersFrames in /mover config."] = "All %s movers are turned off under DandersFrames in /mover config."--]] 
L["ALL (AND)"] = "ВСЕ (И)"
L["All Buffs"] = "Все бафы"
--[[Translation missing --]]
--[[ L["All buffs"] = "All buffs"--]] 
--[[Translation missing --]]
--[[ L["All Categories"] = "All Categories"--]] 
--[[Translation missing --]]
--[[ L["All Classes"] = "All Classes"--]] 
L["All Debuffs"] = "Все дебаффы"
L["All Dispellable"] = "Все рассеиваемые"
--[[Translation missing --]]
--[[ L["All Frames"] = "All Frames"--]] 
--[[Translation missing --]]
--[[ L["All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."] = "All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."--]] 
--[[Translation missing --]]
--[[ L["All Incoming"] = "All Incoming"--]] 
--[[Translation missing --]]
--[[ L["All macros already imported."] = "All macros already imported."--]] 
--[[Translation missing --]]
--[[ L["All nicknames"] = "All nicknames"--]] 
L["All players in a unified grid. Sorting applies raid-wide."] = "Все игроки в единой сетке. Сортировка применяется ко всему рейду."
L["ALL triggers must be active"] = "ДОЛЖНЫ быть активны ВСЕ триггеры"
L["Alpha"] = "Прозрачность"
L["Alphabetical"] = "По алфавиту"
L["Alphabetical (within class/role)"] = "По алфавиту (внутри класса/роли)"
--[[Translation missing --]]
--[[ L["Already added."] = "Already added."--]] 
--[[Translation missing --]]
--[[ L["Already in this filter."] = "Already in this filter."--]] 
--[[Translation missing --]]
--[[ L["Already tracked in Any Buff."] = "Already tracked in Any Buff."--]] 
--[[Translation missing --]]
--[[ L["Already tracked in My Buffs."] = "Already tracked in My Buffs."--]] 
--[[Translation missing --]]
--[[ L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."--]] 
--[[Translation missing --]]
--[[ L["Also used by: %s"] = "Also used by: %s"--]] 
L["Always"] = "Всегда"
L["Always First"] = "Всегда первый"
L["Always Green"] = "Всегда зеленый"
L["Always Last"] = "Всегда последний"
--[[Translation missing --]]
--[[ L["Ambience"] = "Ambience"--]] 
--[[Translation missing --]]
--[[ L["An icon, square or bar, wherever you put it"] = "An icon, square or bar, wherever you put it"--]] 
L["an indicator on the frame to expand its settings"] = "индикатор на рамке, чтобы развернуть его настройки"
L["Anchor"] = "Привязка"
L["Anchor Point"] = "Точка привязки"
L["Anchor Position"] = "Позиция привязки"
L["Anchor To"] = "Привязать к"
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
--[[ L["Animate Health"] = "Animate Health"--]] 
--[[Translation missing --]]
--[[ L["Animate Targeted List"] = "Animate Targeted List"--]] 
L["Animated Border"] = "Анимированная рамка"
--[[Translation missing --]]
--[[ L["Animation Color"] = "Animation Color"--]] 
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
L["ANY (OR)"] = "ЛЮБОЙ (ИЛИ)"
--[[Translation missing --]]
--[[ L["Any Buff"] = "Any Buff"--]] 
--[[Translation missing --]]
--[[ L["Any buff in the spell database, from any caster — including your own."] = "Any buff in the spell database, from any caster — including your own."--]] 
--[[Translation missing --]]
--[[ L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Any debuff that can be dispelled, regardless of whether you can dispel it."--]] 
--[[Translation missing --]]
--[[ L["Any Dispel Type"] = "Any Dispel Type"--]] 
L["Any Target"] = "Любая цель"
L["ANY trigger activates the effect"] = "ЛЮБОЙ триггер активирует эффект"
L["Appearance"] = "Внешний вид"
L["Apply"] = "Применить"
--[[Translation missing --]]
--[[ L["Apply to"] = "Apply to"--]] 
L["Apply to All"] = "Применить ко всем"
L["Apply to Frames:"] = "Применить к рамкам:"
L["Arcane Intellect (Mage)"] = "Чародейский интеллект (Маг)"
--[[Translation missing --]]
--[[ L["are independent of Aura Filters."] = "are independent of Aura Filters."--]] 
L["are secret-tracked"] = "отслеживаются скрыто"
L["Are you sure?"] = "Вы уверены?"
L["Arena"] = "Арена"
L["Arena header will show using raid1-5 unit IDs"] = "Заголовок арены будет отображаться с использованием Unit ID raid1-5"
L["Arena mode %sDISABLED%s"] = "Режим арены %sОТКЛЮЧЕН%s"
L["Arena mode %sENABLED%s for testing"] = "Режим арены %sВКЛЮЧЕН%s для тестирования"
L["Arrange Groups In"] = "Расположить группы в"
L["Arrange In"] = "Расположить в"
L["Arrange Players In"] = "Расположить игроков в"
--[[Translation missing --]]
--[[ L["Assist"] = "Assist"--]] 
--[[Translation missing --]]
--[[ L["Assist Text"] = "Assist Text"--]] 
--[[Translation missing --]]
--[[ L["Asterisk  name*"] = "Asterisk  name*"--]] 
--[[Translation missing --]]
--[[ L["At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."] = "At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."--]] 
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "Прикрепите якорь к контейнеру, первому или последнему видимому юниту."
L["Attach To"] = "Прикрепить к"
L["Attached + Overflow"] = "Прикреплено + Переполнение"
--[[Translation missing --]]
--[[ L["Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."] = "Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."--]] 
L["Attached to Health"] = "Привязано к полосе здоровья"
L["Attached to Owner"] = "Привязано к владельцу"
--[[Translation missing --]]
--[[ L["Attack Ping"] = "Attack Ping"--]] 
L["Aura Blacklist"] = "Черный список аур"
--[[Translation missing --]]
--[[ L["Aura Blacklist reset to defaults."] = "Aura Blacklist reset to defaults."--]] 
L["Aura Data Source"] = "Источник данных аур"
L["Aura Designer"] = "Конструктор аур"
--[[Translation missing --]]
--[[ L["Aura Designer (incl. sounds)"] = "Aura Designer (incl. sounds)"--]] 
L["Aura Designer Alpha"] = "Конструктор аур (Альфа)"
--[[Translation missing --]]
--[[ L["Aura Designer filter groups and effects can use any of these filters."] = "Aura Designer filter groups and effects can use any of these filters."--]] 
L["Aura Designer is active alongside Buffs."] = "Конструктор аур активен вместе с бафами."
L["Aura Designer is disabled"] = "Конструктор аур отключен"
--[[Translation missing --]]
--[[ L["Aura Designer Preset"] = "Aura Designer Preset"--]] 
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "Конструктор аур поддерживает специализации лекарей и «Насыщателей» (пробудителей). Вы можете вручную выбрать специализацию в выпадающем списке выше, чтобы заранее настроить индикаторы."
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "Конструктор аур поддерживает специализации лекарей и «Насыщателей» (пробудителей). Вы можете вручную выбрать специализацию в выпадающем списке выше, чтобы заранее настроить индикаторы."
--[[Translation missing --]]
--[[ L["Aura Designer Template"] = "Aura Designer Template"--]] 
--[[Translation missing --]]
--[[ L["Aura Designer Tooltips"] = "Aura Designer Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Aura Duration Update Rate"] = "Aura Duration Update Rate"--]] 
L["Aura Filter Setup"] = "Настройка фильтров аур"
L["Aura Filters"] = "Фильтры аур"
--[[Translation missing --]]
--[[ L["Aura Filters only affect the"] = "Aura Filters only affect the"--]] 
--[[Translation missing --]]
--[[ L["Aura row drivers: rebuild vs tuning vs style, retargets"] = "Aura row drivers: rebuild vs tuning vs style, retargets"--]] 
L["Auras"] = "Ауры"
L["Auras Alpha"] = "Прозрачность аур"
--[[Translation missing --]]
--[[ L["Auras displayed in the"] = "Auras displayed in the"--]] 
L["Auto (%s)"] = "Авто (%s)"
L["Auto (detect class)"] = "Авто (опред. класс)"
L["Auto (detect spec)"] = "Авто (опред. специализацию)"
L["Auto (detect)"] = "Авто (определение)"
L["Auto (Spec Default)"] = "Авто (спец. по умолчанию)"
--[[Translation missing --]]
--[[ L["Auto (use client language)"] = "Auto (use client language)"--]] 
--[[Translation missing --]]
--[[ L["Auto Layout"] = "Auto Layout"--]] 
--[[Translation missing --]]
--[[ L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."] = "Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."--]] 
L["Auto Layouts"] = "Авто-макеты"
--[[Translation missing --]]
--[[ L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."--]] 
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "Авто-макеты - функция только для рейдов. Переключитесь в режим рейда, чтобы настроить автоматическую смену макета в зависимости от типа контента и размера группы."
--[[Translation missing --]]
--[[ L["Auto Layouts is disabled"] = "Auto Layouts is disabled"--]] 
L["Auto Layouts module not loaded."] = "Модуль авто-макетов не загружен."
L["Auto-add DPS"] = "Авто-добавление ДД"
L["Auto-add Healers"] = "Авто-добавление лекарей"
L["Auto-add Tanks"] = "Авто-добавление танков"
L["Auto-create disabled"] = "Авто-создание отключено"
L["Auto-Create Profiles"] = "Авто-создание профилей"
--[[Translation missing --]]
--[[ L["Auto-create profiles disabled. Profiles will not be created for new loadouts."] = "Auto-create profiles disabled. Profiles will not be created for new loadouts."--]] 
--[[Translation missing --]]
--[[ L["Auto-create profiles enabled."] = "Auto-create profiles enabled."--]] 
L["Auto-create profiles for loadouts"] = "Создавать профили для наборов талантов"
--[[Translation missing --]]
--[[ L["Auto-created profile: %s"] = "Auto-created profile: %s"--]] 
L["Auto-detect (your class's buff)"] = "Авто-определение (баф вашего класса)"
L["Auto-Fit Border to Frame Size"] = "Подгонять рамку под размер фрейма"
L["Automatically add players by role when they join your group."] = "Автоматически добавлять игроков по ролям, когда они вступают в группу."
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "Автоматически обнаруживает дебаффы, которые вы можете рассеять (фильтр RAID_PLAYER_DISPELLABLE). Настройте это на странице «Рассеивание»."
L["Auto-Populate"] = "Авто-заполнение"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "Авто-профиль \"%s\" активирован (%s, %d игроков)"
L["Auto-profile deactivated (profile deleted)"] = "Авто-профиль деактивирован (профиль удален)"
L["Auto-profile deactivated, using global settings"] = "Авто-профиль деактивирован, используются общие настройки"
--[[Translation missing --]]
--[[ L["Auto-profile evaluation and runtime overlay"] = "Auto-profile evaluation and runtime overlay"--]] 
--[[Translation missing --]]
--[[ L["Auto-Profile Overrides"] = "Auto-Profile Overrides"--]] 
--[[Translation missing --]]
--[[ L["Auto-share on group join"] = "Auto-share on group join"--]] 
L["Auto-Switch by Spec"] = "Авто-смена по специализации"
L["Auto-switched to profile: %s"] = "Автоматическое переключение на профиль: %s"
L["Auto-switching disabled"] = "Авто-переключение отключено"
L["Available Profiles"] = "Доступные профили"
L["A-Z"] = "А-Я"
--[[Translation missing --]]
--[[ L["B.net"] = "B.net"--]] 
L["Back"] = "Назад"
L["Back to List"] = "Вернуться к списку"
L["Background"] = "Фон"
L["Background Alpha"] = "Прозрачность фона"
L["Background Color"] = "Цвет фона"
L["Background Fill"] = "Заполнение фона"
L["Background Mode"] = "Режим фона"
L["Background Only"] = "Только фон"
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = "Только фон: Обычный сплошной фон. Только недостающее здоровье: Цветная полоса в месте потери здоровья. Оба варианта: Отображать и то, и другое"
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = "Только фон: Обычный сплошной фон. Только недостающее здоровье: Цветная полоса в месте потери здоровья. Оба варианта: Отображать и то, и другое"
L["Background Texture"] = "Текстура фона"
L["Bar"] = "Полоса"
L["Bar Color"] = "Цвет полосы"
--[[Translation missing --]]
--[[ L["Bar Height"] = "Bar Height"--]] 
--[[Translation missing --]]
--[[ L["Bar Style"] = "Bar Style"--]] 
L["Bar Texture"] = "Текстура полосы"
--[[Translation missing --]]
--[[ L["Bar Width"] = "Bar Width"--]] 
L["Bars"] = "Полосы"
--[[Translation missing --]]
--[[ L["Bars & Overlays"] = "Bars & Overlays"--]] 
--[[Translation missing --]]
--[[ L["Based on"] = "Based on"--]] 
L["Battle Shout (Warrior)"] = "Боевой крик (Воин)"
L["Battlegrounds"] = "Поля боя"
L["Before You Enable"] = "Прежде чем включить"
--[[Translation missing --]]
--[[ L["Before you turn it on"] = "Before you turn it on"--]] 
--[[Translation missing --]]
--[[ L["Behavior"] = "Behavior"--]] 
L["Below Health Bar"] = "Под полосой здоровья"
L["Below Owner"] = "Под владельцем"
L["Below Party"] = "Под группой"
L["Below Raid"] = "Под рейдом"
--[[Translation missing --]]
--[[ L["BG Carrier"] = "BG Carrier"--]] 
--[[Translation missing --]]
--[[ L["BG Carrier Icon"] = "BG Carrier Icon"--]] 
L["Big Defensives"] = "Сильные защитные способности"
L["Bind Action"] = "Назначить действие"
L["Bind Item"] = "Назначить предмет"
L["Bind Spell"] = "Назначить заклинание"
L["Binding Tooltips"] = "Подсказки назначений"
L["Binding:"] = "Назначение:"
L["Bindings only cast their assigned spell"] = "Назначения применяют только выбранное заклинание"
L["BINDS"] = "КЛАВИШИ"
L["Bleed / Enrage"] = "Кровотечение / Иступление"
--[[Translation missing --]]
--[[ L["Blend"] = "Blend"--]] 
L["Blend %"] = "% смешивания"
--[[Translation missing --]]
--[[ L["Blend Colors Smoothly"] = "Blend Colors Smoothly"--]] 
L["Blend Mode"] = "Режим смешивания"
L["Blessing of the Bronze (Evoker)"] = "Дар бронзовых драконов (Пробудитель)"
--[[Translation missing --]]
--[[ L["Blink"] = "Blink"--]] 
L["Blizzard"] = "Blizzard"
L["Blizzard (Default)"] = "Blizzard (По умолчанию)"
L["Blizzard Click-Casting"] = "Назначение клавиш Blizzard"
--[[Translation missing --]]
--[[ L["Blizzard click-casting profile reset to default."] = "Blizzard click-casting profile reset to default."--]] 
L["Blizzard Frame Settings"] = "Настройки фреймов Blizzard"
L["Blizzard Frames"] = "Фреймы Blizzard"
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
• Can be fine-tuned for best results]=] ] = [=[Blizzard: • Дублирует баффы/дебаффы из стандартных фреймов Blizzard • Требует корректной настройки параметров рейда в Blizzard • Чуть сильнее нагружает систему в больших группах
Прямой API: • Позволяет полностью контролировать отображение на ваших фреймах • Некоторые фильтры могут пропускать определенные баффы/дебаффы • Другие могут показывать лишние эффекты • Можно тонко настроить для достижения лучших результатов]=]
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[Blizzard: • Дублирует баффы/дебаффы из стандартных фреймов Blizzard • Требует корректной настройки параметров рейда в Blizzard • Чуть сильнее нагружает систему в больших группах
Прямой API: • Позволяет полностью контролировать отображение на ваших фреймах • Некоторые фильтры могут пропускать определенные баффы/дебаффы • Другие могут показывать лишние эффекты • Можно тонко настроить для достижения лучших результатов]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = "Встроенное «назначение клавиш» Blizzard может конфликтовать с настройками DandersFrames. Рекомендуется очистить стандартные привязки Blizzard для фреймов, на которых вы используете DandersFrames."
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = "Встроенное «назначение клавиш» Blizzard может конфликтовать с настройками DandersFrames. Рекомендуется очистить стандартные привязки Blizzard для фреймов, на которых вы используете DandersFrames."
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
--[[Translation missing --]]
--[[ L["Blue"] = "Blue"--]] 
L["Border"] = "Граница"
--[[Translation missing --]]
--[[ L["Border & Tint"] = "Border & Tint"--]] 
--[[Translation missing --]]
--[[ L["Border Alpha"] = "Border Alpha"--]] 
--[[Translation missing --]]
--[[ L["Border Animation"] = "Border Animation"--]] 
--[[Translation missing --]]
--[[ L["Border Blend Mode"] = "Border Blend Mode"--]] 
L["Border Color"] = "Цвет границы"
--[[Translation missing --]]
--[[ L["Border Color Source"] = "Border Color Source"--]] 
--[[Translation missing --]]
--[[ L["Border Gradient"] = "Border Gradient"--]] 
L["Border Inset"] = "Отступ границы"
L["Border Mode:"] = "Режим границы:"
--[[Translation missing --]]
--[[ L["Border Offset X"] = "Border Offset X"--]] 
--[[Translation missing --]]
--[[ L["Border Offset Y"] = "Border Offset Y"--]] 
L["Border Opacity"] = "Непрозрачность границы"
L["Border Scale"] = "Масштаб границы"
--[[Translation missing --]]
--[[ L["Border Shadow"] = "Border Shadow"--]] 
L["Border Size"] = "Размер границы"
--[[Translation missing --]]
--[[ L["Border Style"] = "Border Style"--]] 
--[[Translation missing --]]
--[[ L["Border Texture"] = "Border Texture"--]] 
L["Border Thickness"] = "Толщина границы"
L["Boss Debuffs"] = "Дебаффы боссов"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "Дебаффы боссов (Скрытые ауры) - это особые эффекты, которые Blizzard скрывает от аддонов."
--[[Translation missing --]]
--[[ L["Boss Debuffs only trigger"] = "Boss Debuffs only trigger"--]] 
--[[Translation missing --]]
--[[ L["Boss NPCs"] = "Boss NPCs"--]] 
--[[Translation missing --]]
--[[ L["Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."] = "Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."--]] 
--[[Translation missing --]]
--[[ L["Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."] = "Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."--]] 
L["Both"] = "Оба"
--[[Translation missing --]]
--[[ L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=]--]] 
L["Bottom"] = "Внизу"
--[[Translation missing --]]
--[[ L["Bottom Center"] = "Bottom Center"--]] 
L["Bottom Edge"] = "Нижний край"
L["Bottom Left"] = "Внизу слева"
L["Bottom Right"] = "Внизу справа"
L["Bottom to Top"] = "Снизу вверх"
L["Bounce"] = "Отскок"
L["Bound: %s"] = "Назначено: %s"
--[[Translation missing --]]
--[[ L["Brackets  [name]"] = "Brackets  [name]"--]] 
L["Branch"] = "Ветка"
L["Branching Rules"] = "Условия ветвления"
--[[Translation missing --]]
--[[ L["Buff Bar"] = "Buff Bar"--]] 
L["BUFF BLACKLIST"] = "СПИСОК ИГНОРИРУЕМЫХ БАФФОВ"
--[[Translation missing --]]
--[[ L["Buff Dropped"] = "Buff Dropped"--]] 
L["Buff Filters"] = "Фильтр баффов"
L["Buff Icon"] = "Иконка баффа"
L["Buff Icons"] = "Иконки баффов"
L["Buff Icons Click-Through"] = "Клик сквозь иконки баффов"
L["Buff Tooltips"] = "Подсказка баффов"
L["Buffs"] = "Баффы"
L["Buffs are disabled. Aura Designer is managing your auras."] = "Баффы отключены. Управление аурами передано в конструктор аур."
L["Buffs flagged by Blizzard to show up on raid frames."] = "Баффы, отмеченные Blizzard для отображения на рейдовых фреймах."
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "Баффы, отображаемые на рейдовых фреймах в бою (например, ваши HoT-эффекты)."
--[[Translation missing --]]
--[[ L["Buffs from your own class, and only when you cast them."] = "Buffs from your own class, and only when you cast them."--]] 
--[[Translation missing --]]
--[[ L["Buffs kept alongside Aura Designer."] = "Buffs kept alongside Aura Designer."--]] 
--[[Translation missing --]]
--[[ L["Buffs that belong to none of the filters above."] = "Buffs that belong to none of the filters above."--]] 
L["Buffs that can be right-click cancelled."] = "Баффы, которые можно отменить нажатием ПКМ."
L["Buffs that cannot be cancelled by the player."] = "Баффы, которые игрок не может отменить."
L["Buffs to Check (Manual Mode)"] = "Проверка баффов (ручной режим)"
--[[Translation missing --]]
--[[ L["Buffs turned off — Aura Designer is replacing them."] = "Buffs turned off — Aura Designer is replacing them."--]] 
--[[Translation missing --]]
--[[ L["Buffs:"] = "Buffs:"--]] 
--[[Translation missing --]]
--[[ L["Bug Fixes"] = "Bug Fixes"--]] 
--[[Translation missing --]]
--[[ L["Build and edit your buff filters in the Filter Designer."] = "Build and edit your buff filters in the Filter Designer."--]] 
L["Building: "] = "Сборка: "
--[[Translation missing --]]
--[[ L["Built-In Filters"] = "Built-In Filters"--]] 
--[[Translation missing --]]
--[[ L["Built-in filters are curated"] = "Built-in filters are curated"--]] 
--[[Translation missing --]]
--[[ L["Built-in filters can't be renamed or deleted."] = "Built-in filters can't be renamed or deleted."--]] 
L["Built-in Wizards"] = "Встроенные помощники"
L["By Health %"] = "По % здоровья"
--[[Translation missing --]]
--[[ L["By Power Type"] = "By Power Type"--]] 
L["Cancel"] = "Отмена"
L["Cancel Fade on Dispellable Debuff"] = "Отменять 'Уход в тень' при дебаффе, который можно снять"
L["Cancelable"] = "Можно отменить"
--[[Translation missing --]]
--[[ L["Cannot change frame type during combat."] = "Cannot change frame type during combat."--]] 
L["Cannot delete Default profile."] = "Нельзя удалить профиль по умолчанию."
--[[Translation missing --]]
--[[ L["Cannot delete the default profile"] = "Cannot delete the default profile"--]] 
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "Нельзя отключить тестовый режим, пока рамки разблокированы. Сначала закрепите рамки."
L["Cannot Edit"] = "Редактирование невозможно"
L["Cannot enter test mode during combat."] = "Нельзя войти в тестовый режим во время боя."
--[[Translation missing --]]
--[[ L["Cannot rename the default profile"] = "Cannot rename the default profile"--]] 
--[[Translation missing --]]
--[[ L["Cannot switch profiles during combat"] = "Cannot switch profiles during combat"--]] 
L["Cannot toggle arena mode during combat"] = "Нельзя переключить режим арены во время боя"
L["Cannot toggle test mode during combat."] = "Нельзя переключить тестовый режим во время боя."
L["Cannot unlock - container doesn't exist!"] = "Не удалось разблокировать - контейнер не существует!"
L["Cannot unlock - failed to create mover frame!"] = "Не удалось разблокировать - ошибка создания рамки перемещения!"
L["Cannot unlock frames during combat."] = "Нельзя разблокировать рамки во время боя."
L["Cannot use this action in combat."] = "Это действие недоступно в бою."
--[[Translation missing --]]
--[[ L["Carrier Text"] = "Carrier Text"--]] 
--[[Translation missing --]]
--[[ L["cast a resurrection spell instead."] = "cast a resurrection spell instead."--]] 
L["Cast on DOWN"] = "Применять при нажатии"
--[[Translation missing --]]
--[[ L["Cast on mouse down"] = "Cast on mouse down"--]] 
--[[Translation missing --]]
--[[ L["Casting Text"] = "Casting Text"--]] 
--[[Translation missing --]]
--[[ L["CATEGORIES"] = "CATEGORIES"--]] 
L["Categories"] = "Категории"
--[[Translation missing --]]
--[[ L["Categories shown here are hidden from the main debuff bar automatically."] = "Categories shown here are hidden from the main debuff bar automatically."--]] 
L["Category Filters"] = "Фильтры категорий"
L["CC effects like stuns, roots, and incapacitates."] = "Эффекты контроля (CC), такие как оглушение, корни и паралич."
L["Center"] = "Центр"
L["Center (Horizontal)"] = "Центр (горизонтально)"
L["Center (Vertical)"] = "Центр (вертикально)"
--[[Translation missing --]]
--[[ L["Center Left"] = "Center Left"--]] 
--[[Translation missing --]]
--[[ L["Center Mode"] = "Center Mode"--]] 
L["Center of Group"] = "Центр группы"
--[[Translation missing --]]
--[[ L["Center Right"] = "Center Right"--]] 
--[[Translation missing --]]
--[[ L["Change this layout's name, or the player range that activates it."] = "Change this layout's name, or the player range that activates it."--]] 
--[[Translation missing --]]
--[[ L["Changelog"] = "Changelog"--]] 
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
--[[ L["Channel"] = "Channel"--]] 
--[[Translation missing --]]
--[[ L["Channel:"] = "Channel:"--]] 
L["Character"] = "Персонаж"
--[[Translation missing --]]
--[[ L["Character / text"] = "Character / text"--]] 
L["Character Import"] = "Импорт персонажа"
--[[Translation missing --]]
--[[ L["Character Imports"] = "Character Imports"--]] 
--[[Translation missing --]]
--[[ L["Chase"] = "Chase"--]] 
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "Выберите, как DandersFrames считывает данные аур для баффов, дебаффов, защитных умений и обнаружения диспела."
L["Choose Icon"] = "Выбрать иконку"
L["Choose whether to enable the frame border overlay."] = "Включить отображение границ фреймов."
L["Choose which groups to display."] = "Выберите, какие группы отображать."
--[[Translation missing --]]
--[[ L["Circle"] = "Circle"--]] 
L["Clamp Mode"] = "Режим фиксации"
L["Class"] = "Класс"
L["Class Color"] = "Цвет класса"
L["Class Color Alpha"] = "Прозрачность цвета класса"
L["Class Colors"] = "Цвета классов"
L["Class Filter"] = "Фильтр классов"
L["Class Power"] = "Ресурс класса"
L["Class Power Pips"] = "Деления ресурса класса"
L["Class Priority"] = "Приоритет классов"
--[[Translation missing --]]
--[[ L["Classic"] = "Classic"--]] 
L["Clear"] = "Сбр."
L["Clear All"] = "Очистить всё"
L["Clear All Bindings"] = "Очистить все назначения клавиш"
--[[Translation missing --]]
--[[ L["Clear Assignment"] = "Clear Assignment"--]] 
L["Clear Blizzard Bindings"] = "Очистить назначения клавиш Blizzard"
L["Clear Log"] = "Очистить журнал"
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
L["Click"] = "Клик"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "Нажмите %sИзменить настройки%s в профиле, чтобы настроить его. Вы перейдете на вкладки настроек с баннером редактирования вверху. Во время редактирования любое измененное значение будет сохранено как приоритетное только для этого профиля."
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "Нажмите %sВыйти из редактирования%s по завершении. Ваши изменения будут сохранены в профиле. Если вы вернете настройку к глобальному значению, приоритет будет автоматически удален."
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "Нажмите на образец цвета, чтобы открыть палитру. Эти настройки применяются одновременно к фреймам группы и рейда."
L["Click a setting to link it to your wizard"] = "Нажмите на настройку, чтобы привязать её к мастеру настройки"
--[[Translation missing --]]
--[[ L["Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"] = "Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"--]] 
L["Click item slot to bind"] = "Нажмите на ячейку предмета, чтобы назначить клавишу"
L["Click macro to bind"] = "Нажмите на макрос, чтобы назначить клавишу"
L["Click or drag a spell onto the frame to place it"] = "Нажмите или перетащите заклинание на фрейм, чтобы разместить его"
--[[Translation missing --]]
--[[ L["Click 'Save' to add current color"] = "Click 'Save' to add current color"--]] 
L["Click spell to bind"] = "Нажмите на заклинание, чтобы назначить клавишу"
--[[Translation missing --]]
--[[ L["Click to assign a profile that activates"] = "Click to assign a profile that activates"--]] 
--[[Translation missing --]]
--[[ L["Click to assign a specific profile"] = "Click to assign a specific profile"--]] 
L["Click to bind..."] = "Нажмите, чтобы назначить..."
--[[Translation missing --]]
--[[ L["Click to change assignment"] = "Click to change assignment"--]] 
--[[Translation missing --]]
--[[ L["Click to copy texture path"] = "Click to copy texture path"--]] 
L["Click to cycle through steps"] = "Нажмите, чтобы переключаться между шагами"
L["Click to edit"] = "Нажмите, чтобы изменить"
L["Click to edit range"] = "Нажмите, чтобы изменить диапазон"
--[[Translation missing --]]
--[[ L["Click to open settings"] = "Click to open settings"--]] 
--[[Translation missing --]]
--[[ L["Click to open the position panel"] = "Click to open the position panel"--]] 
L["Click to set branch target"] = "Нажмите, чтобы установить цель ветвления"
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = "Нажмите, чтобы синхронизировать настройки %s для группы и рейда. Изменения в одном режиме будут автоматически применены к другому."
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = "Нажмите, чтобы синхронизировать настройки %s для группы и рейда. Изменения в одном режиме будут автоматически применены к другому."
L["Click to toggle"] = "Нажмите, чтобы переключить"
L["Click-cast profile: %s"] = "Профиль заклинаний по клику: %s"
--[[Translation missing --]]
--[[ L["Click-Cast Profiles"] = "Click-Cast Profiles"--]] 
L["Click-Casting"] = "Заклинания по клику"
L["Click-Casting Addon Conflict"] = "Конфликт аддонов для заклинаний по клику"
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
L["Click-Through Icons"] = "Иконки, пропускающие клики"
L["Clip Border to Frame"] = "Ограничить границы рамкой"
--[[Translation missing --]]
--[[ L["Clip Health Bar"] = "Clip Health Bar"--]] 
--[[Translation missing --]]
--[[ L["Clock"] = "Clock"--]] 
L["Close"] = "Закрыть"
--[[Translation missing --]]
--[[ L["Cmd + Left Click unavailable on Mac"] = "Cmd + Left Click unavailable on Mac"--]] 
L["Color"] = "Цвет"
--[[Translation missing --]]
--[[ L["Color already saved"] = "Color already saved"--]] 
L["Color and opacity of the empty/inactive pips."] = "Цвет и прозрачность пустых/неактивных делений."
L["Color Bar by Duration"] = "Цвет полосы по длительности"
--[[Translation missing --]]
--[[ L["Color by Aura Type"] = "Color by Aura Type"--]] 
L["Color by Dispel Type"] = "Цвет по типу рассеивания"
L["Color by Time"] = "Цвет по времени"
L["Color by Time Remaining"] = "Цвет по оставшемуся времени"
--[[Translation missing --]]
--[[ L["Color deleted: %s"] = "Color deleted: %s"--]] 
L["Color Duration by Time"] = "Цвет длительности по времени"
L["Color Mode"] = "Режим цвета"
L["Color Name Text"] = "Цвет текста имени"
L["Color Picker"] = "Выбор цвета"
--[[Translation missing --]]
--[[ L["Color picker hook installed"] = "Color picker hook installed"--]] 
--[[Translation missing --]]
--[[ L["Color picker hook removed"] = "Color picker hook removed"--]] 
--[[Translation missing --]]
--[[ L["Color saved: %s"] = "Color saved: %s"--]] 
L["Color shown when in combat to indicate the handle is locked."] = "Цвет, отображаемый в бою, указывающий на то, что панель заблокирована."
--[[Translation missing --]]
--[[ L["Color this stop by each unit's own class."] = "Color this stop by each unit's own class."--]] 
L["Colors"] = "Цвета"
--[[Translation missing --]]
--[[ L["Colors appear here when you apply them"] = "Colors appear here when you apply them"--]] 
--[[Translation missing --]]
--[[ L["Colors page"] = "Colors page"--]] 
--[[Translation missing --]]
--[[ L["Colour picker handover to/from Blizzard's picker"] = "Colour picker handover to/from Blizzard's picker"--]] 
--[[Translation missing --]]
--[[ L["Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."] = "Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."--]] 
L["Column Growth"] = "Рост колонок"
L["Column Spacing"] = "Межстрочный интервал колонок"
L["Columns"] = "Колонки"
L["Columns Grow From"] = "Колонки растут от"
L["Combat"] = "Бой"
L["Combat Color"] = "Цвет в бою"
--[[Translation missing --]]
--[[ L["Combat Icon"] = "Combat Icon"--]] 
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "Ограничение боя: Состав всех групп не будет обновляться, если игроки присоединятся во время боя."
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "Ограничение боя: Состав вашей группы не будет обновляться, если игроки присоединятся во время боя."
L["Combat Mode"] = "Режим боя"
L["Combat Only"] = "Только в бою"
--[[Translation missing --]]
--[[ L["Command + Left Click bindings do not work on macOS. "] = "Command + Left Click bindings do not work on macOS. "--]] 
--[[Translation missing --]]
--[[ L["Compact"] = "Compact"--]] 
L["Compatible (%d)"] = "Совместимо (%d)"
L["Compatible Bindings"] = "Совместимые назначения клавиш"
L["Compatible Only"] = "Только совместимые"
--[[Translation missing --]]
--[[ L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."--]] 
--[[Translation missing --]]
--[[ L["Condition"] = "Condition"--]] 
L["Confirm"] = "Подтвердить"
--[[Translation missing --]]
--[[ L["Conflict warning disabled. Both addons will remain enabled."] = "Conflict warning disabled. Both addons will remain enabled."--]] 
L["Console"] = "Консоль"
--[[Translation missing --]]
--[[ L["console page"] = "console page"--]] 
--[[Translation missing --]]
--[[ L["Consumables"] = "Consumables"--]] 
--[[Translation missing --]]
--[[ L["Consumables (Drag items here)"] = "Consumables (Drag items here)"--]] 
L["Container"] = "Контейнер"
--[[Translation missing --]]
--[[ L["Contains"] = "Contains"--]] 
--[[Translation missing --]]
--[[ L["Contains: matches any character whose name contains this text."] = "Contains: matches any character whose name contains this text."--]] 
--[[Translation missing --]]
--[[ L["Content"] = "Content"--]] 
L["Content type filters configured in Party tab."] = "Фильтры типов контента настроены во вкладке «Группа»."
L["Content Types"] = "Типы контента"
L["Content:"] = "Контент:"
--[[Translation missing --]]
--[[ L["Control"] = "Control"--]] 
L["Controls Blizzard's debuff filtering (affects our display too)."] = "Управляет стандартной фильтрацией отрицательных эффектов Blizzard (также влияет на наше отображение)."
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "Управляет расположением нескольких иконок защитных способностей при использовании режима аур «Напрямую»."
--[[Translation missing --]]
--[[ L["Controls how multiple defensive icons are arranged."] = "Controls how multiple defensive icons are arranged."--]] 
L["Copied %d settings from %s to %s."] = "Скопировано настроек (%d) из %s в %s."
L["Copied settings from %s to %s."] = "Настройки скопированы из %s в %s."
--[[Translation missing --]]
--[[ L["Copied: "] = "Copied: "--]] 
L["Copies these settings from %s to %s."] = "Копирует эти настройки из %s в %s."
L["Copy"] = "Копировать"
L["Copy %s Settings"] = "Копировать настройки: %s"
L["Copy %s settings to %s?"] = "Скопировать настройки %s в %s?"
L["Copy all settings between Party and Raid modes."] = "Копировать все настройки между режимами группы и рейда."
L["COPY APPEARANCE FROM"] = "СКОПИРОВАТЬ ВНЕШНИЙ ВИД ИЗ"
--[[Translation missing --]]
--[[ L["Copy hex to clipboard"] = "Copy hex to clipboard"--]] 
L["Copy Layout"] = "Копировать макет"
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
L["Copy Settings"] = "Коп. настройки"
L["Copy Settings to %s"] = "Копировать настройки в %s"
L["Copy the string below to share this wizard:"] = "Скопируйте строку ниже, чтобы поделиться этим мастером настройки:"
--[[Translation missing --]]
--[[ L["Copy this string to share this filter. It will import as a custom filter."] = "Copy this string to share this filter. It will import as a custom filter."--]] 
--[[Translation missing --]]
--[[ L["Copy this string to share this filter:"] = "Copy this string to share this filter:"--]] 
L["Copy this string to share your profile:"] = "Скопируйте эту строку, чтобы поделиться своим профилем:"
L["Copy To"] = "Копировать в"
L["Copy to Clipboard"] = "Копировать в буфер обмена"
L["Copy to Party"] = "Коп. в настр. гр."
L["Copy to Raid"] = "Коп. в настр. рейда"
--[[Translation missing --]]
--[[ L["Corner Length"] = "Corner Length"--]] 
L["Corners Only"] = "Только углы"
--[[Translation missing --]]
--[[ L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Covers both normal debuffs and boss debuffs (private auras). Limited customisation."--]] 
L["Create"] = "Создать"
--[[Translation missing --]]
--[[ L["Create a simple macro without opening the full editor."] = "Create a simple macro without opening the full editor."--]] 
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "Создание и управление мастерами настройки, которые помогают пользователям конфигурировать аддон. Мастерами можно делиться с другими через строки импорта/экспорта."
L["Create Custom Macro"] = "Создать свой макрос"
L["Create Empty"] = "Создать пустой"
--[[Translation missing --]]
--[[ L["Create Filter"] = "Create Filter"--]] 
L["Create Layout"] = "Создать макет"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "Создавайте макеты ниже для разного количества игроков в каждом типе контента. Макеты хранят только те настройки, которые %sотличаются%s от глобальных - всё остальное наследуется автоматически."
L["Create Macro"] = "Создать макрос"
L["Create New Profile"] = "Создать новый профиль"
--[[Translation missing --]]
--[[ L["Create new profile '"] = "Create new profile '"--]] 
--[[Translation missing --]]
--[[ L["Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."] = "Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."--]] 
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "Создавайте отдельные группы фреймов, чтобы закрепить определенных игроков, например танков, целителей или ключевых участников рейда. Перетаскивайте игроков из списка группы, чтобы добавить их."
L["Created new profile: %s"] = "Создан новый профиль: %s"
--[[Translation missing --]]
--[[ L["Created profile: %s"] = "Created profile: %s"--]] 
--[[Translation missing --]]
--[[ L["created when you switch to a talent loadout that"] = "created when you switch to a talent loadout that"--]] 
--[[Translation missing --]]
--[[ L["Crisp Font Rendering (SDF)"] = "Crisp Font Rendering (SDF)"--]] 
L["Crowd Control"] = "Контроль (CC)"
L["Current / Max"] = "Текущее / Макс."
L["Current Health"] = "Текущее здоровье"
--[[Translation missing --]]
--[[ L["Current HP"] = "Current HP"--]] 
--[[Translation missing --]]
--[[ L["Current Power"] = "Current Power"--]] 
L["Current Profile"] = "Текущий профиль"
L["CURRENT STATUS"] = "ТЕКУЩИЙ СТАТУС"
--[[Translation missing --]]
--[[ L["Currently can't track: %s"] = "Currently can't track: %s"--]] 
L["Currently: Percent. Click for Seconds."] = "Сейчас: Проценты. Нажмите для переключения на секунды."
L["Currently: Seconds. Click for Percent."] = "Сейчас: Секунды. Нажмите для переключения на проценты."
L["Curse"] = "Проклятие"
L["Cursor"] = "Курсор"
L["Custom"] = "Пользовательский"
L["Custom Border"] = "Своя граница"
L["Custom buff and frame effect indicators"] = "Пользовательские индикаторы баффов и эффектов фреймов"
--[[Translation missing --]]
--[[ L["Custom Buff Filters"] = "Custom Buff Filters"--]] 
L["Custom Color"] = "Свой цвет"
L["Custom Dead Background"] = "Свой фон для мертвых целей"
L["Custom Dispel Colors"] = "Свои цвета рассеивания"
L["Custom Health Color"] = "Свой цвет здоровья"
L["Custom Macro"] = "Свой макрос"
--[[Translation missing --]]
--[[ L["Custom Macros"] = "Custom Macros"--]] 
--[[Translation missing --]]
--[[ L["Custom name, health and status text"] = "Custom name, health and status text"--]] 
--[[Translation missing --]]
--[[ L["Custom Power Color"] = "Custom Power Color"--]] 
L["Custom Sound Path"] = "Путь к своему звуку"
L["Custom Spell ID"] = "ID своего заклинания"
--[[Translation missing --]]
--[[ L["Custom Static Text"] = "Custom Static Text"--]] 
--[[Translation missing --]]
--[[ L["Custom Text"] = "Custom Text"--]] 
L["Customise"] = "Настроить"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "Настройка цветов классов в DandersFrames. Изменения коснутся полос здоровья, имен, границ и других элементов с цветом класса."
--[[Translation missing --]]
--[[ L["Customize duration colors on the %s."] = "Customize duration colors on the %s."--]] 
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "Настройка цветов полос ресурса для каждого типа энергии. Применяется к фреймам группы и рейда."
--[[Translation missing --]]
--[[ L["Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."] = "Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."--]] 
L["Cut"] = "Вырезать"
L["Cycle Next CC Profile"] = "След. профиль контроля (CC)"
L["Cycle Next Profile"] = "Следующий профиль"
L["Damage"] = "Урон"
--[[Translation missing --]]
--[[ L["Damager"] = "Damager"--]] 
L["DandersFrames Auto-Profile Overrides:"] = "Приоритеты авто-профилей DandersFrames:"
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
--[[ L["DandersFrames Overlay"] = "DandersFrames Overlay"--]] 
--[[Translation missing --]]
--[[ L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."--]] 
--[[Translation missing --]]
--[[ L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."--]] 
--[[Translation missing --]]
--[[ L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."] = "DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."--]] 
L["Darken Amount"] = "Степень затемнения"
L["Darken Behind Gradient"] = "Затемнение за градиентом"
L["Darken Effect"] = "Эффект затемнения"
L["Dashed Border"] = "Пунктирная граница"
--[[Translation missing --]]
--[[ L["Dead"] = "Dead"--]] 
--[[Translation missing --]]
--[[ L["Dead / Offline / Ghost"] = "Dead / Offline / Ghost"--]] 
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "Мертв + В бою: Воскрешение в бою (БР)"
L["Dead + Out of combat: Cast Mass Res or normal Res"] = "Мертв + Вне боя: Массовое или обычное воскрешение"
L["Dead Background Color"] = "Цвет фона мертвых целей"
L["Dead/Offline Fading"] = "Прозрачность мертвых/не в сети игроков"
L["Death Knight"] = "Рыцарь смерти"
--[[Translation missing --]]
--[[ L["Debuff Bar"] = "Debuff Bar"--]] 
--[[Translation missing --]]
--[[ L["Debuff Blacklist"] = "Debuff Blacklist"--]] 
L["DEBUFF BLACKLIST"] = "ЧЕРНЫЙ СПИСОК ДЕБАФФОВ"
L["Debuff Filters"] = "Фильтры дебаффов"
--[[Translation missing --]]
--[[ L["Debuff Group"] = "Debuff Group"--]] 
--[[Translation missing --]]
--[[ L["DEBUFF GROUPS"] = "DEBUFF GROUPS"--]] 
L["Debuff Icon"] = "Иконка дебаффа"
L["Debuff Icons"] = "Иконки дебаффов"
L["Debuff Icons Click-Through"] = "Иконки дебаффов, пропускающие клики"
--[[Translation missing --]]
--[[ L["Debuff rows are set up on the Debuffs tab."] = "Debuff rows are set up on the Debuffs tab."--]] 
L["Debuff Tooltips"] = "Подсказки дебаффов"
L["Debuffs"] = "Дебаффы"
--[[Translation missing --]]
--[[ L["Debuffs applied by dungeon and raid bosses."] = "Debuffs applied by dungeon and raid bosses."--]] 
--[[Translation missing --]]
--[[ L["Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."] = "Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."--]] 
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags as high priority."] = "Debuffs Blizzard flags as high priority."--]] 
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags as important for your role."] = "Debuffs Blizzard flags as important for your role."--]] 
L["Debuffs relevant during combat in a raid context."] = "Дебаффы, важные во время боя в рейде."
L["Debuffs relevant in a raid context."] = "Дебаффы, важные в контексте рейда."
--[[Translation missing --]]
--[[ L["Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."] = "Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."--]] 
--[[Translation missing --]]
--[[ L["Debuffs that can be dispelled. Which dispels count is set just below."] = "Debuffs that can be dispelled. Which dispels count is set just below."--]] 
--[[Translation missing --]]
--[[ L["Debuffs your current character can dispel."] = "Debuffs your current character can dispel."--]] 
--[[Translation missing --]]
--[[ L["Debuffs:"] = "Debuffs:"--]] 
L["Debug"] = "Отладка"
--[[Translation missing --]]
--[[ L["debug commands"] = "debug commands"--]] 
L["Debug Console"] = "Консоль отладки"
--[[Translation missing --]]
--[[ L["Debug console module not loaded."] = "Debug console module not loaded."--]] 
L["Debug Log Export (Filtered)"] = "Экспорт журнала отладки (с фильтром)"
--[[Translation missing --]]
--[[ L["Debug Log Export (part %d of %d)"] = "Debug Log Export (part %d of %d)"--]] 
--[[Translation missing --]]
--[[ L["Debug logging"] = "Debug logging"--]] 
L["Debug logging %s"] = "Журнал отладки: %s"
L["Debug mode %s"] = "Режим отладки: %s"
L["Debug Mode (print to chat)"] = "Режим отладки (вывод в чат)"
--[[Translation missing --]]
--[[ L["Decimal Places"] = "Decimal Places"--]] 
--[[Translation missing --]]
--[[ L["Declined Text"] = "Declined Text"--]] 
L["Deduplication"] = "Удаление дубликатов"
--[[Translation missing --]]
--[[ L["Default"] = "Default"--]] 
L["Default (Slot Order)"] = "По умолчанию (по порядку слотов)"
L["Default Frame Level"] = "Уровень фрейма по умолчанию"
L["Default Frame Strata"] = "Слой фрейма по умолчанию"
L["Default Icon Size"] = "Размер иконок по умолчанию"
L["Default Scale"] = "Масштаб по умолчанию"
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "Защитные эффекты от других игроков (например, Подавление боли или Жертвенное благословение)."
--[[Translation missing --]]
--[[ L["Defensive Filters"] = "Defensive Filters"--]] 
L["Defensive Icon"] = "Иконка защиты"
L["Defensive Icon Alpha"] = "Прозрачность иконки защиты"
L["Defensive Icon Click-Through"] = "Иконка защиты, пропускающая клики"
L["Defensive Icon Tooltips"] = "Подсказки иконок защиты"
L["Defensives"] = "Защитные способности"
--[[Translation missing --]]
--[[ L["Defensives:"] = "Defensives:"--]] 
L["Del"] = "Удал."
L["Delete"] = "Удалить"
--[[Translation missing --]]
--[[ L["Delete Binding"] = "Delete Binding"--]] 
--[[Translation missing --]]
--[[ L["Delete binding for %s?"] = "Delete binding for %s?"--]] 
L["Delete Current Profile"] = "Удалить текущий профиль"
--[[Translation missing --]]
--[[ L["Delete Filter"] = "Delete Filter"--]] 
--[[Translation missing --]]
--[[ L["Delete filter \"%s\"? It will also be removed from every profile that uses it."] = "Delete filter \"%s\"? It will also be removed from every profile that uses it."--]] 
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = "Удалить импортированный макрос '%s'? Все назначения клавиш, использующие этот макрос, будут удалены. (Оригинальный макрос WoW затронут не будет)"
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = "Удалить импортированный макрос '%s'? Все назначения клавиш, использующие этот макрос, будут удалены. (Оригинальный макрос WoW затронут не будет)"
L["Delete Layout"] = "Удалить макет"
L["Delete layout \"%s\"?"] = "Удалить макет \"%s\"?"
--[[Translation missing --]]
--[[ L["Delete Macro"] = "Delete Macro"--]] 
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = "Удалить макрос '%s'? Все назначения клавиш, использующие этот макрос, будут удалены."
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = "Удалить макрос '%s'? Все назначения клавиш, использующие этот макрос, будут удалены."
--[[Translation missing --]]
--[[ L["Delete preset \"%s\"? Anything using it reverts to Default."] = "Delete preset \"%s\"? Anything using it reverts to Default."--]] 
--[[Translation missing --]]
--[[ L["Delete Profile"] = "Delete Profile"--]] 
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = "Удалить профиль '%s'? Это действие нельзя отменить."
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = "Удалить профиль '%s'? Это действие нельзя отменить."
L["Delete Step"] = "Удалить шаг"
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
L["Deleted profile: %s"] = "Профиль удален: %s"
L["Demon Hunter"] = "Охотник на демонов"
L["Desaturate When Missing"] = "Обесцвечивать при отсутствии"
L["Description"] = "Описание"
L["Description (optional)"] = "Описание (необязательно)"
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
L["Dialog"] = "Диалог"
--[[Translation missing --]]
--[[ L["Different color in pandemic window"] = "Different color in pandemic window"--]] 
--[[Translation missing --]]
--[[ L["Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."] = "Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."--]] 
L["Direct API"] = "Прямой API"
L["Direction"] = "Направление"
--[[Translation missing --]]
--[[ L["Disable"] = "Disable"--]] 
L["Disable (set to false)"] = "Отключить (установить false)"
--[[Translation missing --]]
--[[ L["Disable Blizzard Party Frames"] = "Disable Blizzard Party Frames"--]] 
--[[Translation missing --]]
--[[ L["Disable Blizzard Raid Frames"] = "Disable Blizzard Raid Frames"--]] 
L["Disable Buffs"] = "Отключить баффы"
L["Disable in Combat"] = "Отключить в бою"
--[[Translation missing --]]
--[[ L["Disable in PvP"] = "Disable in PvP"--]] 
--[[Translation missing --]]
--[[ L["Disable Only While Flying"] = "Disable Only While Flying"--]] 
--[[Translation missing --]]
--[[ L["Disable only while flying"] = "Disable only while flying"--]] 
L["Disable Overlay"] = "Отключить наложение"
--[[Translation missing --]]
--[[ L["Disable Test Mode"] = "Disable Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Disable this if you want to use the same profile"] = "Disable this if you want to use the same profile"--]] 
L["Disable While Mounted"] = "Отключить верхом"
L["Disable while mounted/flying"] = "Отключить верхом или в полете"
L["Disabled"] = "Отключено"
L["disabled"] = "отключено"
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
L["Disease"] = "Болезнь"
--[[Translation missing --]]
--[[ L["Dispel"] = "Dispel"--]] 
--[[Translation missing --]]
--[[ L["Dispel Border Inset"] = "Dispel Border Inset"--]] 
L["Dispel Detection"] = "Обнаружение диспела"
L["Dispel Overlay"] = "Наложение диспела"
L["Dispel Overlay Alpha"] = "Прозрачность наложения диспела"
--[[Translation missing --]]
--[[ L["Dispel overlay binds and colour resolution"] = "Dispel overlay binds and colour resolution"--]] 
--[[Translation missing --]]
--[[ L["Dispel Overlays"] = "Dispel Overlays"--]] 
--[[Translation missing --]]
--[[ L["Dispel Symbol"] = "Dispel Symbol"--]] 
--[[Translation missing --]]
--[[ L["Dispel Text"] = "Dispel Text"--]] 
L["Dispel Type Colors"] = "Цвета по типу диспела"
L["Dispel Type Icon"] = "Иконка типа диспела"
L["Dispellable By Me"] = "Я могу рассеять"
--[[Translation missing --]]
--[[ L["Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."] = "Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."--]] 
--[[Translation missing --]]
--[[ L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."--]] 
--[[Translation missing --]]
--[[ L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."] = "Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."--]] 
--[[Translation missing --]]
--[[ L["Dispellable Debuffs"] = "Dispellable Debuffs"--]] 
L["Display"] = "Отображение"
L["Display labels above or beside each raid group."] = "Отображать метки над или рядом с каждой рейдовой группой."
L["Display Mode"] = "Режим отображения"
--[[Translation missing --]]
--[[ L["DISPLAYS"] = "DISPLAYS"--]] 
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "Отображает специфические ресурсы класса (Энергия Света, Энергия Ци, Приемы серии, Осколки душ, Чародейские заряды, Сущность) в виде цветных делений на фрейме игрока."
--[[Translation missing --]]
--[[ L["DND"] = "DND"--]] 
--[[Translation missing --]]
--[[ L["Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."] = "Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."--]] 
--[[Translation missing --]]
--[[ L["doesn't have a profile assigned."] = "doesn't have a profile assigned."--]] 
L["Done"] = "Готово"
L["Don't show this warning again"] = "Больше не показывать это предупреждение"
L["Down"] = "Вниз"
L["DPS"] = "Урон"
--[[Translation missing --]]
--[[ L["DPS Icon Path"] = "DPS Icon Path"--]] 
L["Drag"] = "Перетащить"
--[[Translation missing --]]
--[[ L["Drag to move"] = "Drag to move"--]] 
L["Drag to reorder groups. Top = first."] = "Перетащите, чтобы изменить порядок групп. Верхняя = первая."
L["Drag to reorder. Top = first."] = "Перетащите, чтобы изменить порядок. Верхний = первый."
--[[Translation missing --]]
--[[ L["Draw above frame border"] = "Draw above frame border"--]] 
L["Drop on an anchor point to move %s"] = "Отпустите на точке привязки, чтобы переместить %s"
L["Drop on an anchor point to place %s"] = "Отпустите на точке привязки, чтобы разместить %s"
L["Druid"] = "Друид"
L["Dungeons"] = "Подземелья"
L["Duplicate"] = "Дублировать"
L["Duplicate Current"] = "Дублировать текущий"
L["Duplicated profile '%s' to '%s'."] = "Профиль '%s' продублирован в '%s'."
L["Duration"] = "Длительность"
L["Duration & stack display"] = "Отображение длительности и стаков"
L["Duration Anchor"] = "Точка привязки длительности"
--[[Translation missing --]]
--[[ L["Duration Bar"] = "Duration Bar"--]] 
L["Duration Color"] = "Цвет длительности"
L["Duration Font"] = "Шрифт длительности"
--[[Translation missing --]]
--[[ L["Duration Format"] = "Duration Format"--]] 
L["Duration in seconds for the Pull Timer quick action."] = "Длительность в секундах для быстрого действия «Таймер пулла»."
L["Duration Offset X"] = "Смещение длительности по X"
L["Duration Offset Y"] = "Смещение длительности по Y"
L["Duration Outline"] = "Контур длительности"
L["Duration Position"] = "Позиция длительности"
L["Duration Scale"] = "Масштаб длительности"
L["Duration Text"] = "Текст длительности"
L["Duration Text Color"] = "Цвет текста длительности"
--[[Translation missing --]]
--[[ L["Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."] = "Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."--]] 
L["Echo to Chat"] = "Выводить в чат"
L["Edge Glow (All Sides)"] = "Свечение краев (со всех сторон)"
L["Edit"] = "Изменить"
L["Edit Binding"] = "Изменить назначение клавиши"
L["Edit Copy"] = "Изменить копию"
--[[Translation missing --]]
--[[ L["Edit Layout"] = "Edit Layout"--]] 
L["Edit Layout Range"] = "Изменить диапазон макета"
L["Edit Macro"] = "Изменить макрос"
L["Edit Settings"] = "Изменить настройки"
L["Edit Steps"] = "Изменить шаги"
--[[Translation missing --]]
--[[ L["Edit this filter"] = "Edit this filter"--]] 
L["Editing"] = "Редактирование"
--[[Translation missing --]]
--[[ L["Editing built-in filter"] = "Editing built-in filter"--]] 
--[[Translation missing --]]
--[[ L["Editing custom filter"] = "Editing custom filter"--]] 
L["Editing:"] = "Редактирование:"
L["Editing: %s"] = "Редактирование: %s"
--[[Translation missing --]]
--[[ L["Edits apply there too."] = "Edits apply there too."--]] 
L["Effects"] = "Эффекты"
--[[Translation missing --]]
--[[ L["Ellipsis"] = "Ellipsis"--]] 
L["Ellipsis (...)"] = "Многоточие (...)"
--[[Translation missing --]]
--[[ L["Empty import string"] = "Empty import string"--]] 
L["Enable"] = "Включить"
L["Enable (set to true)"] = "Включить (установить true)"
L["Enable AFK Icon"] = "Включить иконку АФК"
--[[Translation missing --]]
--[[ L["Enable Alert When Expiring"] = "Enable Alert When Expiring"--]] 
--[[Translation missing --]]
--[[ L["Enable Anyway"] = "Enable Anyway"--]] 
L["Enable Aura Designer"] = "Включить конструктор аур"
--[[Translation missing --]]
--[[ L["Enable BG Carrier Icon"] = "Enable BG Carrier Icon"--]] 
L["Enable Binding Tooltips"] = "Включить подсказки назначений клавиш"
L["Enable Boss Debuffs"] = "Включить дебаффы боссов"
L["Enable Buff Tooltips"] = "Включить подсказки баффов"
--[[Translation missing --]]
--[[ L["Enable Buff-Dropped Sound"] = "Enable Buff-Dropped Sound"--]] 
L["Enable Buffs"] = "Включить баффы"
L["Enable Class Power Pips"] = "Включить деления ресурса класса"
--[[Translation missing --]]
--[[ L["Enable Combat Icon"] = "Enable Combat Icon"--]] 
L["Enable Custom Sorting"] = "Включить свою сортировку"
L["Enable Dead Fade"] = "Включить прозрачность мертвых"
L["Enable Debuff Tooltips"] = "Включить подсказки дебаффов"
L["Enable Debug Logging"] = "Включить журнал отладки"
L["Enable Defensive Icon"] = "Включить иконку защиты"
L["Enable Defensive Icon Tooltips"] = "Включить подсказки иконки защиты"
L["Enable Dispel Overlay"] = "Включить наложение диспела"
--[[Translation missing --]]
--[[ L["Enable Duration Bar"] = "Enable Duration Bar"--]] 
L["Enable Element-Specific Alpha"] = "Включить прозрачность для отдельных элементов"
--[[Translation missing --]]
--[[ L["Enable Expiring"] = "Enable Expiring"--]] 
L["Enable Expiring Indicators"] = "Включить индикаторы истекающих эффектов"
L["Enable Frame Border Overlay"] = "Включить наложение границ фрейма"
L["Enable Frame Tooltips"] = "Включить подсказки фреймов"
L["Enable Group Labels"] = "Включить метки групп"
L["Enable Heal Prediction"] = "Включить предсказание исцеления"
L["Enable Health Threshold Fade"] = "Включить прозрачность при пороге здоровья"
L["Enable Leader Icon"] = "Включить иконку лидера"
L["Enable Missing Buff Icon"] = "Включить иконку отсутствующего баффа"
--[[Translation missing --]]
--[[ L["Enable Missing Trigger"] = "Enable Missing Trigger"--]] 
--[[Translation missing --]]
--[[ L["Enable Nicknames"] = "Enable Nicknames"--]] 
L["Enable Offscreen Nameplates"] = "Включить индикаторы вне экрана"
L["Enable Overlay"] = "Включить наложение"
--[[Translation missing --]]
--[[ L["Enable Party Frames"] = "Enable Party Frames"--]] 
L["Enable Permanent Mover"] = "Включить постоянную рамку перемещения"
L["Enable Personal Targeted Spells"] = "Включить заклинания, нацеленные на себя"
L["Enable Pet Frames"] = "Включить фреймы питомцев"
L["Enable Phased Icon"] = "Включить иконку фазирования"
--[[Translation missing --]]
--[[ L["Enable Ping Icon"] = "Enable Ping Icon"--]] 
L["Enable Raid Auto-Switching Layouts"] = "Включить автопереключение макетов рейда"
--[[Translation missing --]]
--[[ L["Enable Raid Frames"] = "Enable Raid Frames"--]] 
L["Enable Raid Role Icon"] = "Включить иконку роли в рейде"
L["Enable Raid Target Icon"] = "Включить иконку метки рейда"
L["Enable Ready Check Icon"] = "Включить иконку проверки готовности"
L["Enable Resource Bar"] = "Включить полосу ресурса"
L["Enable Resurrection Icon"] = "Включить иконку воскрешения"
L["Enable Resurrection Icon Tooltips"] = "Включить подсказки иконки воскрешения"
L["Enable Sound Alert"] = "Включить звуковое оповещение"
L["Enable Spec Auto-Switch"] = "Включить автопереключение специализации"
--[[Translation missing --]]
--[[ L["Enable Stack-Gained Sound"] = "Enable Stack-Gained Sound"--]] 
L["Enable Status Text"] = "Включить текст состояния"
L["Enable Summon Icon"] = "Включить иконку призыва"
--[[Translation missing --]]
--[[ L["Enable Target Marker Icon"] = "Enable Target Marker Icon"--]] 
L["Enable Targeted Spells"] = "Включить заклинания, нацеленные на игроков"
--[[Translation missing --]]
--[[ L["Enable Test Mode"] = "Enable Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Enable Text Designer"] = "Enable Text Designer"--]] 
L["Enable the checkbox above to use"] = "Активируйте галочку выше, чтобы использовать"
--[[Translation missing --]]
--[[ L["Enable those only while reproducing a layout or sorting bug."] = "Enable those only while reproducing a layout or sorting bug."--]] 
L["Enable Vehicle Icon"] = "Включить иконку транспорта"
L["enabled"] = "включено"
L["Enabled"] = "Включено"
--[[Translation missing --]]
--[[ L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "Enabled filters are combined â buffs matching any selected filter will be shown."--]] 
--[[Translation missing --]]
--[[ L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "Enabled filters are combined â debuffs matching any selected filter will be shown."--]] 
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = "Включено: Игроки распределены по рейдовым группам (1-8). Отключено: Все игроки отображаются единым списком (сеткой)."
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = "Включено: Игроки распределены по рейдовым группам (1-8). Отключено: Все игроки отображаются единым списком (сеткой)."
--[[Translation missing --]]
--[[ L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=]--]] 
L["End"] = "Конец"
L["END"] = "КОНЕЦ"
L["End (Right/Bottom)"] = "Конец (Справа/Снизу)"
L["End of Group"] = "Конец группы"
--[[Translation missing --]]
--[[ L["Ends with"] = "Ends with"--]] 
--[[Translation missing --]]
--[[ L["Ends with: matches any character whose name ends with this text."] = "Ends with: matches any character whose name ends with this text."--]] 
L["Energy"] = "Энергия"
L["Enter a layout name"] = "Введите название макета"
L["Enter a profile name"] = "Введите название профиля"
L["Enter a spell name above..."] = "Введите название заклинания выше..."
--[[Translation missing --]]
--[[ L["Enter a valid spell ID."] = "Enter a valid spell ID."--]] 
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "Введите ID любого заклинания для проверки дистанции. Нажмите Enter для применения. Оставьте пустым, чтобы использовать выбор из списка."
L["Enter name for copy of '%s':"] = "Введите название для копии '%s':"
L["Enter new name for '%s':"] = "Введите новое название для '%s':"
L["Enter new profile name:"] = "Введите название нового профиля:"
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "Введите пути к текстурам WoW (расширения файлов удаляются автоматически). Оставьте пустым, чтобы использовать иконки DF по умолчанию."
--[[Translation missing --]]
--[[ L["Equipment Slots"] = "Equipment Slots"--]] 
--[[Translation missing --]]
--[[ L["Error: %s"] = "Error: %s"--]] 
L["Errors Only"] = "Только ошибки"
L["Evoker"] = "Пробудитель"
--[[Translation missing --]]
--[[ L["Exact name"] = "Exact name"--]] 
--[[Translation missing --]]
--[[ L["Exact: matches only this character. Add a realm as Name-Realm."] = "Exact: matches only this character. Add a realm as Name-Realm."--]] 
--[[Translation missing --]]
--[[ L["Exclamation Mark"] = "Exclamation Mark"--]] 
--[[Translation missing --]]
--[[ L["Exclude Self"] = "Exclude Self"--]] 
L["Exit Editing"] = "Выйти из редактирования"
--[[Translation missing --]]
--[[ L["Expand sections to toggle features. Click label text to jump to its settings page."] = "Expand sections to toggle features. Click label text to jump to its settings page."--]] 
--[[Translation missing --]]
--[[ L["Expiration"] = "Expiration"--]] 
--[[Translation missing --]]
--[[ L["Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."] = "Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."--]] 
--[[Translation missing --]]
--[[ L["Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."] = "Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."--]] 
L["Expire Alert"] = "Оповещение об истечении"
L["Expiring"] = "Истекающие"
L["Expiring Alpha"] = "Прозрачность истекающих"
L["Expiring Alpha Override"] = "Приоритет прозрачности истекающих"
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
L["Expiring Color"] = "Цвет истекающих"
L["Expiring Color Override"] = "Приоритет цвета истекающих"
--[[Translation missing --]]
--[[ L["Expiring Effects"] = "Expiring Effects"--]] 
--[[Translation missing --]]
--[[ L["Expiring Fill Color"] = "Expiring Fill Color"--]] 
L["Expiring Indicator"] = "Индикатор истекающих эффектов"
L["Expiring indicator tracks the trigger with the least time remaining."] = "Индикатор истекающих эффектов отслеживает триггер с наименьшим оставшимся временем."
L["Expiring indicator tracks the trigger with the most time remaining."] = "Индикатор истекающих эффектов отслеживает триггер с наибольшим оставшимся временем."
L["Expiring Threshold (%)"] = "Порог истечения (%)"
L["Expiring Threshold (seconds)"] = "Порог истечения (секунды)"
L["Export"] = "Экспорт"
--[[Translation missing --]]
--[[ L["Export Failed"] = "Export Failed"--]] 
L["Export failed. Please try again or check for errors."] = "Экспорт не удался. Пожалуйста, попробуйте еще раз или проверьте наличие ошибок."
--[[Translation missing --]]
--[[ L["Export failed: %s"] = "Export failed: %s"--]] 
--[[Translation missing --]]
--[[ L["Export Filter"] = "Export Filter"--]] 
--[[Translation missing --]]
--[[ L["Export for"] = "Export for"--]] 
--[[Translation missing --]]
--[[ L["Export Profile"] = "Export Profile"--]] 
L["Export Settings"] = "Экспорт настроек"
L["Export Wizard"] = "Экспорт мастера настройки"
L["External"] = "Внешние"
--[[Translation missing --]]
--[[ L["External API callback fires (OnFramesSorted, etc.)"] = "External API callback fires (OnFramesSorted, etc.)"--]] 
L["External Defensives"] = "Внешние защитные способности"
--[[Translation missing --]]
--[[ L["Externals First"] = "Externals First"--]] 
--[[Translation missing --]]
--[[ L["Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."] = "Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."--]] 
--[[Translation missing --]]
--[[ L["Faction"] = "Faction"--]] 
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "Скрывать фреймы или элементы, когда здоровье цели выше заданного порога (например, 100% или 80%)."
--[[Translation missing --]]
--[[ L["Fade Out Duration"] = "Fade Out Duration"--]] 
L["Fading"] = "Затухание"
--[[Translation missing --]]
--[[ L["Failed to decode import data"] = "Failed to decode import data"--]] 
--[[Translation missing --]]
--[[ L["Failed to install hook (already hooked or API not available)"] = "Failed to install hook (already hooked or API not available)"--]] 
--[[Translation missing --]]
--[[ L["Favourite"] = "Favourite"--]] 
--[[Translation missing --]]
--[[ L["FD"] = "FD"--]] 
L["Fill Color"] = "Цвет заполнения"
L["Fill Direction"] = "Направление заполнения"
L["Fill Pulsate"] = "Пульсация заполнения"
--[[Translation missing --]]
--[[ L["Filter"] = "Filter"--]] 
--[[Translation missing --]]
--[[ L["Filter Designer"] = "Filter Designer"--]] 
--[[Translation missing --]]
--[[ L["Filter Group"] = "Filter Group"--]] 
--[[Translation missing --]]
--[[ L["Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."] = "Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."--]] 
--[[Translation missing --]]
--[[ L["Filter Name"] = "Filter Name"--]] 
--[[Translation missing --]]
--[[ L["Filter registry: custom filter import, scrub and reference rewrites"] = "Filter registry: custom filter import, scrub and reference rewrites"--]] 
--[[Translation missing --]]
--[[ L["FILTERS"] = "FILTERS"--]] 
L["Finish"] = "Готово"
--[[Translation missing --]]
--[[ L["First Party Frame"] = "First Party Frame"--]] 
L["First question"] = "Первый вопрос"
--[[Translation missing --]]
--[[ L["First Raid Frame"] = "First Raid Frame"--]] 
L["First Unit"] = "Первая единица"
--[[Translation missing --]]
--[[ L["Fixed"] = "Fixed"--]] 
L["Fixed at 20 players (Mythic)"] = "Фиксировано на 20 игроках (Эпоха)"
--[[Translation missing --]]
--[[ L["Flash"] = "Flash"--]] 
--[[Translation missing --]]
--[[ L["Flash Speed"] = "Flash Speed"--]] 
L["Flat Grid Settings"] = "Настройки единой сетки"
--[[Translation missing --]]
--[[ L["Flat raid layout and sorting"] = "Flat raid layout and sorting"--]] 
L["Floating Bar"] = "Плавающая панель"
L["Floating Bar Anchor"] = "Якорь плавающей панели"
L["Floating Bar Position"] = "Позиция плавающей панели"
L["Focus"] = "Фокус"
--[[Translation missing --]]
--[[ L["Focus → Mouseover → Target"] = "Focus → Mouseover → Target"--]] 
--[[Translation missing --]]
--[[ L["Follow"] = "Follow"--]] 
--[[Translation missing --]]
--[[ L["Follows one of your filters"] = "Follows one of your filters"--]] 
L["Font"] = "Шрифт"
L["Font Outline"] = "Контур шрифта"
L["Font Settings"] = "Настройки шрифта"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "Настройки шрифта для иконок, отображаемых текстом (призыв, воскрешение, АФК и т.д.)"
L["Font Size"] = "Размер шрифта"
--[[Translation missing --]]
--[[ L["Font sizes are not changed. Adjust sizes in each element's page."] = "Font sizes are not changed. Adjust sizes in each element's page."--]] 
--[[Translation missing --]]
--[[ L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."--]] 
--[[Translation missing --]]
--[[ L["Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."] = "Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."--]] 
--[[Translation missing --]]
--[[ L["for all your loadouts."] = "for all your loadouts."--]] 
--[[Translation missing --]]
--[[ L["For expiry colour, set the %s in Appearance."] = "For expiry colour, set the %s in Appearance."--]] 
--[[Translation missing --]]
--[[ L["For expiry colour, set the %s in Texture & Colors."] = "For expiry colour, set the %s in Texture & Colors."--]] 
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "Для предметов/макросов, требующих @cursor, @mouseover и т.д. Перехватывает клавишу и блокирует её использование на панели команд."
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "Для индикаторов и мировых объектов. %sНе работает с биндами панелей команд.%s"
--[[Translation missing --]]
--[[ L["Format"] = "Format"--]] 
L["Frame"] = "Фрейм"
L["Frame Alpha"] = "Прозрачность фрейма"
L["Frame Alpha (Above Threshold)"] = "Прозрачность фрейма (выше порога)"
L["Frame Alpha (Out of Range)"] = "Прозрачность фрейма (вне зоны действия)"
--[[Translation missing --]]
--[[ L["Frame Alpha (Out of Range, In Combat)"] = "Frame Alpha (Out of Range, In Combat)"--]] 
--[[Translation missing --]]
--[[ L["Frame Alpha (Out of Range, Out of Combat)"] = "Frame Alpha (Out of Range, Out of Combat)"--]] 
L["Frame Border Overlay"] = "Наложение границ фрейма"
--[[Translation missing --]]
--[[ L["Frame Count"] = "Frame Count"--]] 
L["Frame Display"] = "Отображение фрейма"
--[[Translation missing --]]
--[[ L["Frame Fade"] = "Frame Fade"--]] 
L["Frame Growth"] = "Рост фреймов"
L["Frame Height"] = "Высота фрейма"
--[[Translation missing --]]
--[[ L["Frame Layout"] = "Frame Layout"--]] 
L["Frame Level"] = "Уровень фрейма"
L["Frame Level Offset"] = "Смещение уровня фрейма"
--[[Translation missing --]]
--[[ L["Frame Modes"] = "Frame Modes"--]] 
L["Frame opacity when health is above the threshold."] = "Непрозрачность фрейма, когда здоровье выше порога."
--[[Translation missing --]]
--[[ L["Frame opacity while you are out of combat. The preview shows this value while you configure it."] = "Frame opacity while you are out of combat. The preview shows this value while you configure it."--]] 
L["Frame Padding"] = "Внутренние отступы фрейма"
L["FRAME PREVIEW"] = "ПРЕДПРОСМОТР ФРЕЙМА"
L["Frame Scale"] = "Масштаб фрейма"
L["Frame Size"] = "Размер фрейма"
--[[Translation missing --]]
--[[ L["Frame size, spacing, growth direction, container resize"] = "Frame size, spacing, growth direction, container resize"--]] 
L["Frame Spacing"] = "Межфреймовый интервал"
L["Frame Strata"] = "Слой фрейма"
--[[Translation missing --]]
--[[ L["Frame Style"] = "Frame Style"--]] 
L["Frame Tooltips"] = "Подсказки фрейма"
--[[Translation missing --]]
--[[ L["Frame Type"] = "Frame Type"--]] 
L["Frame Width"] = "Ширина фрейма"
--[[Translation missing --]]
--[[ L["Frame-Level Effect"] = "Frame-Level Effect"--]] 
L["FRAME-LEVEL EFFECTS"] = "ЭФФЕКТЫ УРОВНЯ ФРЕЙМА"
--[[Translation missing --]]
--[[ L["Frames & Layout"] = "Frames & Layout"--]] 
L["Frames centered on screen."] = "Фреймы центрированы на экране."
L["Frames Grow From"] = "Фреймы растут от"
L["Frames locked."] = "Фреймы закреплены."
L["Frames unlocked. Drag to move, right-click to lock."] = "Фреймы разблокированы. Тяните для перемещения, ПКМ - для закрепления."
L["Frames: %s"] = "Фреймы: %s"
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = "Обнаружен аддон FrameSort. Включите, чтобы позволить FrameSort управлять порядком фреймов. %sЭкспериментально:%s Это новая функция, которая может работать нестабильно в некоторых ситуациях. Пожалуйста, сообщайте о любых ошибках."
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = "Обнаружен аддон FrameSort. Включите, чтобы позволить FrameSort управлять порядком фреймов. %sЭкспериментально:%s Это новая функция, которая может работать нестабильно в некоторых ситуациях. Пожалуйста, сообщайте о любых ошибках."
--[[Translation missing --]]
--[[ L["FrameSort addon integration"] = "FrameSort addon integration"--]] 
L["FrameSort Integration"] = "Интеграция с FrameSort"
--[[Translation missing --]]
--[[ L["Friendly Boss NPCs"] = "Friendly Boss NPCs"--]] 
L["Friendly Only"] = "Только дружественные"
--[[Translation missing --]]
--[[ L["Friends"] = "Friends"--]] 
--[[Translation missing --]]
--[[ L["From a Filter"] = "From a Filter"--]] 
--[[Translation missing --]]
--[[ L["From Center"] = "From Center"--]] 
--[[Translation missing --]]
--[[ L["Full"] = "Full"--]] 
--[[Translation missing --]]
--[[ L["Full customisation. Does not cover boss debuffs (private auras)."] = "Full customisation. Does not cover boss debuffs (private auras)."--]] 
L["Full Frame"] = "Весь фрейм"
L["Fully Combat Safe: Frames will update normally during combat."] = "Полная безопасность в бою: фреймы будут обновляться в обычном режиме."
L["Fury"] = "Неистовство"
L["G1"] = "Г1"
--[[Translation missing --]]
--[[ L["Gaining Aggro Text"] = "Gaining Aggro Text"--]] 
L["Game Default"] = "По умолчанию"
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
L["Gap Between Pips"] = "Разрыв между делениями"
L["General"] = "Общие"
L["General Import"] = "Общий импорт"
--[[Translation missing --]]
--[[ L["General Imports"] = "General Imports"--]] 
L["Generate Export String"] = "Создать строку экспорта"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "Получает собственное независимое наложение границ. Одновременно могут быть видны несколько пользовательских границ."
--[[Translation missing --]]
--[[ L["Ghost"] = "Ghost"--]] 
--[[Translation missing --]]
--[[ L["Give this aura its own border"] = "Give this aura its own border"--]] 
L["Global"] = "Общие"
--[[Translation missing --]]
--[[ L["Global Defaults"] = "Global Defaults"--]] 
L["Global Font Settings"] = "Общие настройки шрифтов"
L["Global Fonts"] = "Общие шрифты"
--[[Translation missing --]]
--[[ L["Global Frame Fade"] = "Global Frame Fade"--]] 
L["Global Keybind:"] = "Общая клавиша:"
--[[Translation missing --]]
--[[ L["Global: "] = "Global: "--]] 
L["Glow"] = "Свечение"
L["Glow (ADD)"] = "Свечение (ADD)"
L["Glow Alpha"] = "Прозрачность свечения"
L["Glow Color"] = "Цвет свечения"
L["Glow Style"] = "Стиль свечения"
--[[Translation missing --]]
--[[ L["Glyph"] = "Glyph"--]] 
L["Go Back"] = "Назад"
L["Goes to: %s"] = "Назначение: %s"
L["Gradient"] = "Градиент"
L["Gradient Color Alpha"] = "Прозрачность цвета градиента"
--[[Translation missing --]]
--[[ L["Gradient Direction"] = "Gradient Direction"--]] 
--[[Translation missing --]]
--[[ L["Gradient End Color"] = "Gradient End Color"--]] 
--[[Translation missing --]]
--[[ L["Gradient End Colour"] = "Gradient End Colour"--]] 
L["Gradient Intensity"] = "Интенсивность градиента"
L["Gradient Opacity"] = "Непрозрачность градиента"
L["Gradient Position"] = "Позиция градиента"
L["Gradient Size"] = "Размер градиента"
--[[Translation missing --]]
--[[ L["Gradient Start Color"] = "Gradient Start Color"--]] 
--[[Translation missing --]]
--[[ L["Gradient Start Colour"] = "Gradient Start Colour"--]] 
--[[Translation missing --]]
--[[ L["Gray"] = "Gray"--]] 
--[[Translation missing --]]
--[[ L["Green"] = "Green"--]] 
L["Grid"] = "Сетка"
--[[Translation missing --]]
--[[ L["Grid Alignment"] = "Grid Alignment"--]] 
L["Grid Layout"] = "Макет сетки"
--[[Translation missing --]]
--[[ L["Grid Size"] = "Grid Size"--]] 
L["Group"] = "Группа"
--[[Translation missing --]]
--[[ L["Group %d"] = "Group %d"--]] 
--[[Translation missing --]]
--[[ L["Group %d Slot %d"] = "Group %d Slot %d"--]] 
--[[Translation missing --]]
--[[ L["Group %d Slot %d (header)"] = "Group %d Slot %d (header)"--]] 
L["Group 1"] = "Группа 1"
--[[Translation missing --]]
--[[ L["Group Alignment"] = "Group Alignment"--]] 
--[[Translation missing --]]
--[[ L["Group composition changes, throttling, sorting decisions"] = "Group composition changes, throttling, sorting decisions"--]] 
L["Group Display Order"] = "Порядок отображения групп"
--[[Translation missing --]]
--[[ L["Group Frames"] = "Group Frames"--]] 
L["Group Labels"] = "Метки групп"
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = "Метки групп недоступны в режиме единой сетки. Включите «Использовать групповой макет» в настройках фрейма, чтобы использовать метки групп."
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = "Метки групп недоступны в режиме единой сетки. Включите «Использовать групповой макет» в настройках фрейма, чтобы использовать метки групп."
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = "Метки групп доступны только для рейдовых фреймов. Переключитесь в режим «Рейд» с помощью переключателя в верхней части панели настроек, чтобы настроить метки групп."
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = "Метки групп доступны только для рейдовых фреймов. Переключитесь в режим «Рейд» с помощью переключателя в верхней части панели настроек, чтобы настроить метки групп."
L["Group Layout Settings"] = "Настройки макета групп"
L["GROUP NAME"] = "НАЗВАНИЕ ГРУППЫ"
--[[Translation missing --]]
--[[ L["Group Number"] = "Group Number"--]] 
L["Group Position"] = "Позиция группы"
L["Group Roster"] = "Состав группы"
L["Group Settings"] = "Настройки группы"
L["Group Spacing"] = "Межгрупповой интервал"
L["Group Visibility"] = "Видимость группы"
L["Group X Offset"] = "Смещение группы по X"
L["Group Y Offset"] = "Смещение группы по Y"
--[[Translation missing --]]
--[[ L["Groups"] = "Groups"--]] 
--[[Translation missing --]]
--[[ L["Groups Anchor"] = "Groups Anchor"--]] 
--[[Translation missing --]]
--[[ L["Groups Before Wrap"] = "Groups Before Wrap"--]] 
L["Groups Grow From"] = "Группы растут от"
--[[Translation missing --]]
--[[ L["Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."] = "Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."--]] 
L["Groups Per Column"] = "Групп в столбце"
L["Groups Per Row"] = "Групп в ряду"
--[[Translation missing --]]
--[[ L["Grow"] = "Grow"--]] 
L["GROWTH"] = "РОСТ"
L["Growth"] = "Рост"
L["Growth Direction"] = "Направление роста"
L["GUI reset to default size, scale, and position."] = "Интерфейс сброшен к стандартному размеру, масштабу и позиции."
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "Пошаговое руководство по настройке отображения баффов и дебаффов на ваших фреймах."
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "Пошаговое руководство по настройке наложения границ фрейма, подсвечивающего дебаффы боссов."
--[[Translation missing --]]
--[[ L["Guild"] = "Guild"--]] 
L["Handle Color"] = "Цвет регулятора"
L["Handle Height"] = "Высота регулятора"
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "Регулятор невидим, пока вы не наведете на него курсор. Плавно появляется и исчезает."
L["Handle Position"] = "Позиция регулятора"
L["Handle Width"] = "Ширина регулятора"
--[[Translation missing --]]
--[[ L["Harmful"] = "Harmful"--]] 
--[[Translation missing --]]
--[[ L["Has Aggro Text"] = "Has Aggro Text"--]] 
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = "Использование нескольких аддонов для заклинаний по клику может вызвать конфликты и непредсказуемое поведение. %sИспользуйте на свой страх и риск!%s"
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = "Использование нескольких аддонов для заклинаний по клику может вызвать конфликты и непредсказуемое поведение. %sИспользуйте на свой страх и риск!%s"
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = "Проблемы с баффами или дебаффами? Запустите мастер настройки для получения помощи."
--[[Translation missing --]]
--[[ L["Header show/hide and state-driver changes"] = "Header show/hide and state-driver changes"--]] 
L["Heal Absorb"] = "Поглощение исцеления"
--[[Translation missing --]]
--[[ L["Heal Absorb Amount"] = "Heal Absorb Amount"--]] 
L["Heal Prediction"] = "Прогноз исцеления"
L["Heal Prediction Color"] = "Цвет прогноза исцеления"
L["Healer"] = "Лекарь"
--[[Translation missing --]]
--[[ L["Healer Icon Path"] = "Healer Icon Path"--]] 
L["Healers"] = "Лекари"
--[[Translation missing --]]
--[[ L["Healing"] = "Healing"--]] 
L["Health"] = "Здоровье"
L["Health Bar"] = "Полоса здоровья"
L["Health Bar Alpha"] = "Прозрачность полосы здоровья"
L["Health Bar Color"] = "Цвет полосы здоровья"
L["Health Bar Texture"] = "Текстура полосы здоровья"
--[[Translation missing --]]
--[[ L["Health bar value writes, including Reduced Max Health"] = "Health bar value writes, including Reduced Max Health"--]] 
L["Health Deficit"] = "Дефицит здоровья"
L["Health Format"] = "Формат здоровья"
L["Health Gradient"] = "Градиент здоровья"
L["Health Text"] = "Текст здоровья"
L["Health Text Alpha"] = "Прозрачность текста здоровья"
L["Health Text Anchor"] = "Точка привязки текста здоровья"
L["Health Text Color"] = "Цвет текста здоровья"
L["Health Threshold (%)"] = "Порог здоровья (%)"
L["Health Threshold Fading"] = "Затухание по порогу здоровья"
L["Health X Offset"] = "Смещение здоровья по X"
L["Health Y Offset"] = "Смещение здоровья по Y"
L["Height"] = "Высота"
L["Height / Thickness"] = "Высота / Толщина"
--[[Translation missing --]]
--[[ L["Helpful"] = "Helpful"--]] 
L["Here's what we'll set up:"] = "Вот что мы настроим:"
--[[Translation missing --]]
--[[ L["Hex"] = "Hex"--]] 
L["Hidden"] = "Скрыто"
L["Hide % Symbol"] = "Скрыть символ %"
L["Hide Above (seconds)"] = "Скрывать, если больше (сек.)"
L["Hide Above Threshold"] = "Скрывать выше порога"
--[[Translation missing --]]
--[[ L["Hide Auras"] = "Hide Auras"--]] 
L["Hide Blizzard Party Frames"] = "Скрыть рамки группы Blizzard"
L["Hide Blizzard Player Frame"] = "Скрыть рамку игрока Blizzard"
L["Hide Blizzard Raid Frames"] = "Скрыть рейдовые рамки Blizzard"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "Скрывать положительные эффекты из полосы баффов, если они уже отображаются на панели защитных способностей или в конструкторе аур."
--[[Translation missing --]]
--[[ L["Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."] = "Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."--]] 
--[[Translation missing --]]
--[[ L["Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."] = "Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."--]] 
--[[Translation missing --]]
--[[ L["Hide Casts Targeting You"] = "Hide Casts Targeting You"--]] 
L["Hide Cooldown Swipe"] = "Скрыть анимацию перезарядки"
--[[Translation missing --]]
--[[ L["Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."] = "Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."--]] 
--[[Translation missing --]]
--[[ L["Hide Drag Overlay"] = "Hide Drag Overlay"--]] 
L["Hide duplicate buffs"] = "Скрыть дубликаты баффов"
--[[Translation missing --]]
--[[ L["Hide Duplicate Buffs"] = "Hide Duplicate Buffs"--]] 
--[[Translation missing --]]
--[[ L["Hide Duplicate Debuffs"] = "Hide Duplicate Debuffs"--]] 
L["Hide Duration Above Threshold"] = "Скрывать длительность выше порога"
--[[Translation missing --]]
--[[ L["Hide Duration on Permanent Auras"] = "Hide Duration on Permanent Auras"--]] 
--[[Translation missing --]]
--[[ L["Hide from Main Frames"] = "Hide from Main Frames"--]] 
--[[Translation missing --]]
--[[ L["Hide from Main Frames Tooltip"] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."--]] 
L["Hide Icon (Text Only)"] = "Скрыть иконку (только текст)"
L["Hide in Combat"] = "Скрывать в бою"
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
--[[ L["Hide Mover"] = "Hide Mover"--]] 
--[[Translation missing --]]
--[[ L["Hide on Tanks"] = "Hide on Tanks"--]] 
--[[Translation missing --]]
--[[ L["Hide Out-of-Combat Casts"] = "Hide Out-of-Combat Casts"--]] 
--[[Translation missing --]]
--[[ L["Hide Permanent Auras"] = "Hide Permanent Auras"--]] 
L["Hide raid buffs from buff bar"] = "Скрывать рейдовые баффы из полосы баффов"
--[[Translation missing --]]
--[[ L["Hide Raid Buffs from Buff Bar"] = "Hide Raid Buffs from Buff Bar"--]] 
L["Hide Self from Party Frames"] = "Скрыть себя из рамок группы"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "Скрывайте определенные баффы и дебаффы на ваших фреймах. Нажмите на заклинание, чтобы добавить его в черный список. Ауры из черного списка не будут отображаться на панелях баффов или в индикаторах конструктора аур."
--[[Translation missing --]]
--[[ L["Hide Status Icons"] = "Hide Status Icons"--]] 
--[[Translation missing --]]
--[[ L["hide test frames"] = "hide test frames"--]] 
--[[Translation missing --]]
--[[ L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."--]] 
L["Hide Tooltip on Mouseover"] = "Скрывать подсказку при наведении"
--[[Translation missing --]]
--[[ L["Hide when 0"] = "Hide when 0"--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard party frames so they consume no performance."--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."--]] 
L["Hides Blizzard frames but keeps them active for aura filtering."] = "Скрывает стандартные рамки Blizzard, но оставляет их активными для фильтрации аур."
--[[Translation missing --]]
--[[ L["Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."] = "Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."--]] 
--[[Translation missing --]]
--[[ L["Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."] = "Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."--]] 
--[[Translation missing --]]
--[[ L["Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."] = "Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."--]] 
L["Hides the default Blizzard player portrait and health bar."] = "Скрывает стандартный портрет и полосу здоровья игрока Blizzard."
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "Скрывает регулятор во время боя. Если отключено, регулятор меняет цвет, указывая на то, что он заблокирован."
L["High"] = "Высокий"
L["High Health (100%)"] = "Высокое здоровье (100%)"
L["High Threat (Yellow)"] = "Высокая угроза (желтый)"
--[[Translation missing --]]
--[[ L["Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."] = "Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."--]] 
--[[Translation missing --]]
--[[ L["Higher priority wins"] = "Higher priority wins"--]] 
L["Higher values render the bar above other elements. Frame border is at level 10."] = "Более высокие значения отображают полосу поверх других элементов. Уровень границы фрейма - 10."
L["Highest Threat (Orange)"] = "Наивысшая угроза (оранжевый)"
L["Highlight"] = "Подсветка"
L["Highlight Color"] = "Цвет подсветки"
L["Highlight Dispellable"] = "Подсветка рассеиваемых эффектов"
L["Highlight for User"] = "Выделить для пользователя"
L["Highlight for user to configure"] = "Выделить для настройки пользователем"
--[[Translation missing --]]
--[[ L["Highlight Important Debuffs"] = "Highlight Important Debuffs"--]] 
L["Highlight Important Spells"] = "Подсветка важных заклинаний"
L["Highlight Settings"] = "Настройки подсветки"
L["Highlight Settings (comma-separated dbKeys)"] = "Настройки подсветки (dbKeys через запятую)"
L["Highlight Style"] = "Стиль подсветки"
--[[Translation missing --]]
--[[ L["Highlight the bar when the enemy is casting at you."] = "Highlight the bar when the enemy is casting at you."--]] 
L["Highlighted Units"] = "Подсвеченные юниты"
L["Highlights"] = "Подсветка"
--[[Translation missing --]]
--[[ L["Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."] = "Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."--]] 
--[[Translation missing --]]
--[[ L["Highlights each icon once the aura can be refreshed without losing time."] = "Highlights each icon once the aura can be refreshed without losing time."--]] 
L["Highlights: %s"] = "Подсветка: %s"
--[[Translation missing --]]
--[[ L["Hold Alt"] = "Hold Alt"--]] 
--[[Translation missing --]]
--[[ L["Hold Ctrl"] = "Hold Ctrl"--]] 
--[[Translation missing --]]
--[[ L["Hold Shift"] = "Hold Shift"--]] 
--[[Translation missing --]]
--[[ L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."--]] 
L["Horizontal"] = "Горизонтально"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "Горизонтальные привязки располагают деления слева направо. Привязки Слева/Справа располагают деления вертикально вдоль края фрейма."
L["Horizontal Spacing"] = "Горизонтальный интервал"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "Горизонтально: игроки располагаются вертикально, группы растут слева направо."
L["Hostile Only"] = "Только враждебные"
--[[Translation missing --]]
--[[ L["Hover Applies To"] = "Hover Applies To"--]] 
L["Hover Highlight"] = "Подсветка при наведении"
L["Hover Settings"] = "Настройки при наведении"
--[[Translation missing --]]
--[[ L["Hovered Frame Only"] = "Hovered Frame Only"--]] 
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
--[[ L["How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."] = "How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."--]] 
--[[Translation missing --]]
--[[ L["How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."] = "How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."--]] 
L["How it works"] = "Как это работает"
--[[Translation missing --]]
--[[ L["How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."] = "How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."--]] 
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
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "Как часто проверять дистанцию (в секундах). Меньшее значение - быстрее реакция, но выше нагрузка на ЦПУ. По умолчанию: 0.5 сек."
--[[Translation missing --]]
--[[ L["How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."] = "How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."--]] 
--[[Translation missing --]]
--[[ L["How the Filter Designer works"] = "How the Filter Designer works"--]] 
--[[Translation missing --]]
--[[ L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."] = "How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."--]] 
--[[Translation missing --]]
--[[ L["How this renders"] = "How this renders"--]] 
--[[Translation missing --]]
--[[ L["How this works"] = "How this works"--]] 
L["How would you like to configure the filters?"] = "Как бы вы хотели настроить фильтры?"
L["HP"] = "ХП"
--[[Translation missing --]]
--[[ L["HP Deficit"] = "HP Deficit"--]] 
--[[Translation missing --]]
--[[ L["HP Percent"] = "HP Percent"--]] 
L["Hunter"] = "Охотник"
--[[Translation missing --]]
--[[ L["Hybrid"] = "Hybrid"--]] 
--[[Translation missing --]]
--[[ L["Hybrid Mode"] = "Hybrid Mode"--]] 
L["I understand, enable it"] = "Я понимаю, включить"
L["I, II, III..."] = "I, II, III..."
L["Icon"] = "Иконка"
--[[Translation missing --]]
--[[ L["Icon Effects"] = "Icon Effects"--]] 
L["Icon Height"] = "Высота иконки"
L["Icon Offset X"] = "Смещение иконки по X"
L["Icon Offset Y"] = "Смещение иконки по Y"
L["Icon Opacity"] = "Прозрачность иконки"
L["Icon Position"] = "Позиция иконки"
L["Icon Ratio"] = "Соотношение сторон иконки"
L["Icon Size"] = "Размер иконки"
L["Icon size, scale & border"] = "Размер, масштаб и граница иконки"
L["Icon Spacing"] = "Интервал иконок"
L["Icon Style"] = "Стиль иконки"
--[[Translation missing --]]
--[[ L["Icon Text Settings"] = "Icon Text Settings"--]] 
L["Icon Width"] = "Ширина иконки"
L["Icons"] = "Иконки"
L["Icons Alpha"] = "Прозрачность иконок"
--[[Translation missing --]]
--[[ L["Icons and squares you placed yourself. You already chose these, so tooltips add less here."] = "Icons and squares you placed yourself. You already chose these, so tooltips add less here."--]] 
L["Icons Per Row"] = "Иконок в ряду"
--[[Translation missing --]]
--[[ L["Identity & Roster"] = "Identity & Roster"--]] 
--[[Translation missing --]]
--[[ L["Identity gate: park/hide verdicts with reasons, latches, recovery"] = "Identity gate: park/hide verdicts with reasons, latches, recovery"--]] 
L["Ignore"] = "Игнорировать"
L["Ignore Full Health Fade"] = "Игнорировать затухание при полном здоровье"
L["Import"] = "Импорт"
L["Import All"] = "Импортировать всё"
L["Import All (%d)"] = "Импортировать всё (%d)"
--[[Translation missing --]]
--[[ L["Import as Copy"] = "Import as Copy"--]] 
L["Import Buffs Tab Defaults"] = "Импорт настроек по умолчанию для вкладок баффов"
--[[Translation missing --]]
--[[ L["Import cancelled"] = "Import cancelled"--]] 
L["Import Click Casting Profile"] = "Импортировать профиль заклинаний по клику"
--[[Translation missing --]]
--[[ L["Import Current Text Settings"] = "Import Current Text Settings"--]] 
L["Import failed"] = "Импорт не удался"
--[[Translation missing --]]
--[[ L["Import failed. Please try again or check for errors."] = "Import failed. Please try again or check for errors."--]] 
--[[Translation missing --]]
--[[ L["Import failed: %s"] = "Import failed: %s"--]] 
--[[Translation missing --]]
--[[ L["Import Filter"] = "Import Filter"--]] 
--[[Translation missing --]]
--[[ L["Import for"] = "Import for"--]] 
L["Import from Buffs Tab"] = "Импортировать из вкладки баффов"
--[[Translation missing --]]
--[[ L["Import Profile"] = "Import Profile"--]] 
L["Import Selected"] = "Импортировать выбранное"
L["Import Settings"] = "Настройки импорта"
--[[Translation missing --]]
--[[ L[ [=[Import settings into current profile?

]=] ] = [=[Import settings into current profile?

]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Import settings into current profile?

]=] ] = [=[Import settings into current profile?

]=]--]] 
L["Import String"] = "Строка импорта"
L["Import Wizard"] = "Мастер импорта"
L["Import WoW Macros"] = "Импортировать макросы WoW"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "Импортируйте текущие настройки вкладки «Баффы» как стандартные для всех аур. Совместимые параметры будут применены автоматически."
L["Import/Export"] = "Импорт/Экспорт"
--[[Translation missing --]]
--[[ L["Important Debuffs"] = "Important Debuffs"--]] 
L["Important Spells"] = "Важные заклинания"
L["Important Spells Only"] = "Только важные заклинания"
--[[Translation missing --]]
--[[ L["Imported %d macro(s). "] = "Imported %d macro(s). "--]] 
L["Imported Profile"] = "Импортированный профиль"
--[[Translation missing --]]
--[[ L["Imported profile: %s"] = "Imported profile: %s"--]] 
L["Imported!"] = "Импортировано!"
--[[Translation missing --]]
--[[ L["Improvements"] = "Improvements"--]] 
--[[Translation missing --]]
--[[ L["In Any Buff"] = "In Any Buff"--]] 
--[[Translation missing --]]
--[[ L["In Combat Frame Fade"] = "In Combat Frame Fade"--]] 
L["In Combat Only"] = "Только в бою"
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "В режиме «Direct» для каждого юнита отображаются все активные крупные и внешние защитные способности (а не только одна). Настройте максимальное количество и расположение на странице «Иконки защиты»."
--[[Translation missing --]]
--[[ L["in Hybrid or Blizzard mode."] = "in Hybrid or Blizzard mode."--]] 
--[[Translation missing --]]
--[[ L["In My Buffs"] = "In My Buffs"--]] 
--[[Translation missing --]]
--[[ L["In Range Text"] = "In Range Text"--]] 
--[[Translation missing --]]
--[[ L["In Text mode the timer joins the status text and uses its font, colour and position."] = "In Text mode the timer joins the status text and uses its font, colour and position."--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal"] = "Incoming Heal"--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal From Me Only"] = "Incoming Heal From Me Only"--]] 
L["Incompatible Bindings"] = "Несовместимые назначения клавиш"
--[[Translation missing --]]
--[[ L["Indicator Info"] = "Indicator Info"--]] 
L["Indicators"] = "Индикаторы"
--[[Translation missing --]]
--[[ L["Indicators & Icons"] = "Indicators & Icons"--]] 
L["INFERRED TRACKING"] = "КОСВЕННОЕ ОТСЛЕЖИВАНИЕ"
L["Info (All)"] = "Инфо (Все)"
--[[Translation missing --]]
--[[ L["Inherit"] = "Inherit"--]] 
L["Inherit (Frame)"] = "Наследовать (от фрейма)"
--[[Translation missing --]]
--[[ L["Inherit (Global)"] = "Inherit (Global)"--]] 
--[[Translation missing --]]
--[[ L["Inherited value: %s"] = "Inherited value: %s"--]] 
--[[Translation missing --]]
--[[ L["In-Range / OOR Text"] = "In-Range / OOR Text"--]] 
L["Insanity"] = "Безумие"
L["Inset"] = "Вставка"
L["Inside (Bottom)"] = "Внутри (снизу)"
L["Inside (Top)"] = "Внутри (сверху)"
--[[Translation missing --]]
--[[ L["Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."] = "Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."--]] 
L["Instanced / PvP"] = "Подземелья / PvP"
--[[Translation missing --]]
--[[ L["Instanced/PvP"] = "Instanced/PvP"--]] 
--[[Translation missing --]]
--[[ L["instead of Command for left click modifiers."] = "instead of Command for left click modifiers."--]] 
L["Integration"] = "Интеграция"
L["Integration (advanced):"] = "Интеграция (расширенная):"
L["Integrations"] = "Интеграции"
L["Interrupt Settings"] = "Настройки прерываний"
--[[Translation missing --]]
--[[ L["Interrupt Text"] = "Interrupt Text"--]] 
--[[Translation missing --]]
--[[ L["Interrupt Text Position"] = "Interrupt Text Position"--]] 
--[[Translation missing --]]
--[[ L["Interrupted Flash Duration"] = "Interrupted Flash Duration"--]] 
L["Interrupted Visual"] = "Визуал прерывания"
--[[Translation missing --]]
--[[ L["Interrupted: %s"] = "Interrupted: %s"--]] 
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
L["is secret-tracked"] = "отслеживается скрыто"
--[[Translation missing --]]
--[[ L["item"] = "item"--]] 
--[[Translation missing --]]
--[[ L["Item already in list"] = "Item already in list"--]] 
--[[Translation missing --]]
--[[ L["items"] = "items"--]] 
L["Items"] = "Предметы"
L["Join a raid group (2-5 players works best)"] = "Вступите в рейдовую группу (лучше всего - от 2 до 5 игроков)"
--[[Translation missing --]]
--[[ L["Join the DandersFrames Discord"] = "Join the DandersFrames Discord"--]] 
--[[Translation missing --]]
--[[ L["Just Reload"] = "Just Reload"--]] 
--[[Translation missing --]]
--[[ L["Justify H"] = "Justify H"--]] 
--[[Translation missing --]]
--[[ L["Justify V"] = "Justify V"--]] 
L["Keep Buffs"] = "Сохранять баффы"
--[[Translation missing --]]
--[[ L["Keep important debuffs"] = "Keep important debuffs"--]] 
L["Keep when offline/left"] = "Не удалять при выходе из игры или группы"
--[[Translation missing --]]
--[[ L["Keep when offline/left Tooltip"] = "Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."--]] 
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
--[[ L["Label (optional)"] = "Label (optional)"--]] 
L["Label Color"] = "Цвет метки"
L["Label Format"] = "Формат метки"
L["Label Name"] = "Название метки"
L["Label Position"] = "Позиция метки"
L["Label:"] = "Метка:"
--[[Translation missing --]]
--[[ L["Language"] = "Language"--]] 
--[[Translation missing --]]
--[[ L["Last Party Frame"] = "Last Party Frame"--]] 
--[[Translation missing --]]
--[[ L["Last Raid Frame"] = "Last Raid Frame"--]] 
L["Last Unit"] = "Последний юнит"
--[[Translation missing --]]
--[[ L["Later"] = "Later"--]] 
L["Layout"] = "Макет"
L["Layout (Direct Mode)"] = "Макет (прямой режим)"
L["Layout Direction"] = "Направление макета"
L["Layout Group"] = "Группа макета"
L["Layout Groups"] = "Группы макета"
--[[Translation missing --]]
--[[ L["LAYOUT GROUPS"] = "LAYOUT GROUPS"--]] 
L["Layout Mode"] = "Режим макета"
L["Layout Name"] = "Название макета"
L["Layout:"] = "Макет:"
L["Leader Icon"] = "Иконка лидера"
L["Left"] = "Слева"
L["Left Click"] = "ЛКМ"
L["Left Edge"] = "Левый край"
L["Left of Health Bar"] = "Слева от полоски здоровья"
L["Left of Owner"] = "Слева от владельца"
L["Left of Party"] = "Слева от группы"
L["Left of Raid"] = "Слева от рейда"
L["Left to Right"] = "Слева направо"
L["Left-click to add/edit binding"] = "ЛКМ: добавить/изменить назначение"
--[[Translation missing --]]
--[[ L["Left-click to select"] = "Left-click to select"--]] 
--[[Translation missing --]]
--[[ L["Left-Click:"] = "Left-Click:"--]] 
L["Left-click: Bind"] = "ЛКМ: назначить"
L["Let Masque Control Aura Borders"] = "Позволить Masque управлять границами аур"
L["Let me configure it myself"] = "Я настрою всё самостоятельно"
--[[Translation missing --]]
--[[ L["Level"] = "Level"--]] 
--[[Translation missing --]]
--[[ L["Limited Options"] = "Limited Options"--]] 
L["Line"] = "Линия"
--[[Translation missing --]]
--[[ L["Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."] = "Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."--]] 
L["Link: %s"] = "Связь: %s"
--[[Translation missing --]]
--[[ L["LINKED FILTERS"] = "LINKED FILTERS"--]] 
L["Linked Settings"] = "Связанные настройки"
L["List"] = "Список"
--[[Translation missing --]]
--[[ L["list debug commands (on/off toggles debug logging)"] = "list debug commands (on/off toggles debug logging)"--]] 
--[[Translation missing --]]
--[[ L["Live Log"] = "Live Log"--]] 
--[[Translation missing --]]
--[[ L["Live Testing"] = "Live Testing"--]] 
L["Loading..."] = "Загрузка..."
L["LOADOUT ASSIGNMENTS"] = "НАЗНАЧЕНИЯ КОМПЛЕКТОВ"
L["Loadout expects: %s"] = "Комплект ожидает: %s"
L["Lock"] = "Заблокировать"
L["Lock Frames"] = "Закрепить фреймы"
L["Lock Position"] = "Закрепить позицию"
--[[Translation missing --]]
--[[ L["lock/unlock party frames"] = "lock/unlock party frames"--]] 
--[[Translation missing --]]
--[[ L["lock/unlock raid frames"] = "lock/unlock raid frames"--]] 
--[[Translation missing --]]
--[[ L["Locked by Auto Layout"] = "Locked by Auto Layout"--]] 
--[[Translation missing --]]
--[[ L["Log entries: %d"] = "Log entries: %d"--]] 
L["Log Viewer"] = "Просмотр логов"
--[[Translation missing --]]
--[[ L["Logged Categories"] = "Logged Categories"--]] 
--[[Translation missing --]]
--[[ L["Look"] = "Look"--]] 
L["Loop Interval (sec)"] = "Интервал цикла (сек)"
L["Low"] = "Низкий"
L["Low Health (0%)"] = "Низкое здоровье (0%)"
--[[Translation missing --]]
--[[ L["Lua script errors and pcall failures"] = "Lua script errors and pcall failures"--]] 
L["Lunar Power"] = "Энергия луны"
--[[Translation missing --]]
--[[ L["Mac Limitation"] = "Mac Limitation"--]] 
L["Macro Options:"] = "Параметры макроса:"
--[[Translation missing --]]
--[[ L["Macro text exceeds 255 characters"] = "Macro text exceeds 255 characters"--]] 
L["Macro Text:"] = "Текст макроса:"
--[[Translation missing --]]
--[[ L["Macro: "] = "Macro: "--]] 
L["Macros"] = "Макросы"
--[[Translation missing --]]
--[[ L["Maelstrom"] = "Maelstrom"--]] 
L["Mage"] = "Маг"
L["Magic"] = "Магия"
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "Основные защитные способности, такие как «Божественный щит», «Ледяная глыба» или «Дубовая кожа»."
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "Сделать иконки сквозными для сторонних аддонов на клик-каст. Не требуется для встроенной системы Dragonflight."
--[[Translation missing --]]
--[[ L["Makes boss, role and priority debuffs stand out in the normal debuff row."] = "Makes boss, role and priority debuffs stand out in the normal debuff row."--]] 
L["Makes this binding work everywhere, consuming the keybind."] = "Это назначение будет работать везде, перехватывая нажатие клавиши."
L["Mana"] = "Мана"
L["Manage"] = "Управление"
--[[Translation missing --]]
--[[ L["Manage Filters"] = "Manage Filters"--]] 
L["Manage Profiles"] = "Управление профилями"
L["Marching Ants"] = "Бегущие муравьи"
--[[Translation missing --]]
--[[ L["Mark nicknames"] = "Mark nicknames"--]] 
L["Mark of the Wild (Druid)"] = "Знак дикой природы (Друид)"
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
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = "Аддон Masque не установлен. Masque позволяет применять кастомные текстуры к иконкам баффов и дебаффов. Установите Masque с CurseForge, чтобы включить эту функцию."
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = "Аддон Masque не установлен. Masque позволяет применять кастомные текстуры к иконкам баффов и дебаффов. Установите Masque с CurseForge, чтобы включить эту функцию."
L["Masque Integration"] = "Интеграция с Masque"
--[[Translation missing --]]
--[[ L["Master"] = "Master"--]] 
--[[Translation missing --]]
--[[ L["Match"] = "Match"--]] 
--[[Translation missing --]]
--[[ L["Match ALL groups"] = "Match ALL groups"--]] 
--[[Translation missing --]]
--[[ L["Match ANY group"] = "Match ANY group"--]] 
L["Match Frame Height"] = "Соотв. высоте фрейма"
L["Match Frame Width"] = "Соотв. ширине фрейма"
--[[Translation missing --]]
--[[ L["Match Health Bar Height"] = "Match Health Bar Height"--]] 
--[[Translation missing --]]
--[[ L["Match Health Bar Width"] = "Match Health Bar Width"--]] 
L["Match Health Bar Width/Height"] = "Соотв. ширине/высоте полоски здоровья"
--[[Translation missing --]]
--[[ L["Match Icon Size"] = "Match Icon Size"--]] 
L["Match Owner Height"] = "Соотв. высоте владельца"
L["Match Owner Width"] = "Соотв. ширине владельца"
L["Matched (not applied)"] = "Совпало (не применено)"
--[[Translation missing --]]
--[[ L["Material Icons Preview"] = "Material Icons Preview"--]] 
--[[Translation missing --]]
--[[ L["Max Bars"] = "Max Bars"--]] 
L["Max Buffs"] = "Макс. баффов"
L["Max Debuffs"] = "Макс. дебаффов"
L["Max Health"] = "Макс. здоровья"
--[[Translation missing --]]
--[[ L["Max HP"] = "Max HP"--]] 
--[[Translation missing --]]
--[[ L["Max HP Reduction %"] = "Max HP Reduction %"--]] 
L["Max Icons"] = "Макс. иконок"
L["Max Length (0=off)"] = "Макс. длина (0=выкл)"
L["Max Log Entries"] = "Макс. записей в логе"
L["Max Name Length"] = "Макс. длина имени"
L["Max Slots"] = "Макс. слотов"
--[[Translation missing --]]
--[[ L["Max Text Width"] = "Max Text Width"--]] 
--[[Translation missing --]]
--[[ L["Maximum saved colors reached (%d)"] = "Maximum saved colors reached (%d)"--]] 
L["Medium"] = "Средний"
L["Medium Health (50%)"] = "Среднее здоровье (50%)"
L["Melee DPS"] = "Мили ДД"
--[[Translation missing --]]
--[[ L["Members"] = "Members"--]] 
L["MEMBERS"] = "УЧАСТНИКИ"
--[[Translation missing --]]
--[[ L["Menu"] = "Menu"--]] 
--[[Translation missing --]]
--[[ L["Middle"] = "Middle"--]] 
--[[Translation missing --]]
--[[ L["Middle Click"] = "Middle Click"--]] 
L["Min Stacks to Show"] = "Мин. стаков для отображения"
--[[Translation missing --]]
--[[ L["Minimal"] = "Minimal"--]] 
--[[Translation missing --]]
--[[ L["Minimap"] = "Minimap"--]] 
L["Minimum Log Level"] = "Мин. уровень логирования"
--[[Translation missing --]]
--[[ L["Missing Buff"] = "Missing Buff"--]] 
L["Missing Buff Alpha"] = "Прозрачность отсутствующего баффа"
L["Missing Buffs"] = "Отсутствующие баффы"
L["Missing Health"] = "Недостающее здоровье"
L["Missing Health Alpha"] = "Прозрачность недостающего здоровья"
L["Missing Health Color"] = "Цвет недостающего здоровья"
L["Missing Health Only"] = "Только недостающее здоровье"
L["Missing Health Texture"] = "Текстура недостающего здоровья"
--[[Translation missing --]]
--[[ L["Missing Trigger"] = "Missing Trigger"--]] 
--[[Translation missing --]]
--[[ L["Mod"] = "Mod"--]] 
L["Mode"] = "Режим"
L["Modified"] = "Изменено"
--[[Translation missing --]]
--[[ L["Modulate"] = "Modulate"--]] 
L["Monk"] = "Монах"
L["Monochrome"] = "Монохром"
--[[Translation missing --]]
--[[ L["Monochrome Outline"] = "Monochrome Outline"--]] 
--[[Translation missing --]]
--[[ L["Monochrome Thick Outline"] = "Monochrome Thick Outline"--]] 
--[[Translation missing --]]
--[[ L["Most Urgent"] = "Most Urgent"--]] 
--[[Translation missing --]]
--[[ L["Mouse 4"] = "Mouse 4"--]] 
--[[Translation missing --]]
--[[ L["Mouse 5"] = "Mouse 5"--]] 
--[[Translation missing --]]
--[[ L["Mouse 6"] = "Mouse 6"--]] 
--[[Translation missing --]]
--[[ L["Mouse 7"] = "Mouse 7"--]] 
--[[Translation missing --]]
--[[ L["Mouse 8"] = "Mouse 8"--]] 
--[[Translation missing --]]
--[[ L["Mouseover"] = "Mouseover"--]] 
--[[Translation missing --]]
--[[ L["Mouseover → Target (Harmful)"] = "Mouseover → Target (Harmful)"--]] 
--[[Translation missing --]]
--[[ L["Mouseover → Target (Helpful)"] = "Mouseover → Target (Helpful)"--]] 
--[[Translation missing --]]
--[[ L["Mouseover → Target → Self (Helpful)"] = "Mouseover → Target → Self (Helpful)"--]] 
--[[Translation missing --]]
--[[ L["Mouseover Only (Helpful)"] = "Mouseover Only (Helpful)"--]] 
--[[Translation missing --]]
--[[ L["Movement"] = "Movement"--]] 
--[[Translation missing --]]
--[[ L["Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."] = "Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."--]] 
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "Перемещает свечение на противоположную сторону (на сторону пустого, а не полного здоровья)."
L["Multi Select"] = "Множественный выбор"
--[[Translation missing --]]
--[[ L["Multiple bindings on the same key may not work as expected. Save anyway?"] = "Multiple bindings on the same key may not work as expected. Save anyway?"--]] 
--[[Translation missing --]]
--[[ L["Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."--]] 
--[[Translation missing --]]
--[[ L["Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."--]] 
--[[Translation missing --]]
--[[ L["Music"] = "Music"--]] 
--[[Translation missing --]]
--[[ L["My added"] = "My added"--]] 
--[[Translation missing --]]
--[[ L["My Auras First"] = "My Auras First"--]] 
--[[Translation missing --]]
--[[ L["My Buffs"] = "My Buffs"--]] 
L["My Group First"] = "Моя группа первой"
--[[Translation missing --]]
--[[ L["My Heals"] = "My Heals"--]] 
--[[Translation missing --]]
--[[ L["My Heals Color"] = "My Heals Color"--]] 
--[[Translation missing --]]
--[[ L["My Party Frame"] = "My Party Frame"--]] 
--[[Translation missing --]]
--[[ L["My Raid Frame"] = "My Raid Frame"--]] 
L["My Wizards"] = "Мои мастера настройки"
L["Mythic"] = "Эпохальный"
L["Mythic has fixed range"] = "В эпохальном режиме фиксированная дистанция"
L["Name"] = "Имя"
L["Name Alpha"] = "Прозрачность имени"
L["Name already exists"] = "Имя уже существует"
L["Name Anchor"] = "Точка привязки имени"
L["Name Color"] = "Цвет имени"
--[[Translation missing --]]
--[[ L["Name Precedence"] = "Name Precedence"--]] 
--[[Translation missing --]]
--[[ L["Name precedence"] = "Name precedence"--]] 
L["Name Text"] = "Текст имени"
L["Name Text Alpha"] = "Прозрачность текста имени"
L["Name Text Color"] = "Цвет текста имени"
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
L["Name X Offset"] = "Смещение имени по X"
L["Name Y Offset"] = "Смещение имени по Y"
L["Name:"] = "Имя:"
--[[Translation missing --]]
--[[ L["Names on frames decided by"] = "Names on frames decided by"--]] 
--[[Translation missing --]]
--[[ L["Need support? Join our Discord"] = "Need support? Join our Discord"--]] 
--[[Translation missing --]]
--[[ L["Needs re-link"] = "Needs re-link"--]] 
--[[Translation missing --]]
--[[ L["Needs the current game build — these sound triggers aren't available on this client yet."] = "Needs the current game build — these sound triggers aren't available on this client yet."--]] 
--[[Translation missing --]]
--[[ L["Never"] = "Never"--]] 
L["New"] = "Новый"
L["New Binding"] = "Новое назначение"
--[[Translation missing --]]
--[[ L["New Feature"] = "New Feature"--]] 
L["New Feature: Frame Border Overlay"] = "Новая функция: Наложение границ фрейма"
--[[Translation missing --]]
--[[ L["New Features"] = "New Features"--]] 
L["New Option"] = "Новая опция"
--[[Translation missing --]]
--[[ L["New Profile"] = "New Profile"--]] 
L["New question"] = "Новый вопрос"
--[[Translation missing --]]
--[[ L["Newest First"] = "Newest First"--]] 
L["Next"] = "Далее"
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
L["No"] = "Нет"
L["No %s effects configured."] = "Эффекты %s не настроены."
L["No action selected"] = "Действие не выбрано"
L["No auto-profile is currently active or being edited."] = "Нет активных или редактируемых авто-профилей."
--[[Translation missing --]]
--[[ L["No B.net friends found."] = "No B.net friends found."--]] 
--[[Translation missing --]]
--[[ L["No bindings to clear."] = "No bindings to clear."--]] 
--[[Translation missing --]]
--[[ L["No Boss Debuffs"] = "No Boss Debuffs"--]] 
L["no branch"] = "нет ветки"
L["No built-in wizards available yet. Check back after updates!"] = "Встроенные мастера настройки пока недоступны. Проверьте после обновлений!"
--[[Translation missing --]]
--[[ L["No categories selected"] = "No categories selected"--]] 
L["No changelog available."] = "Список изменений недоступен."
--[[Translation missing --]]
--[[ L["No characters found."] = "No characters found."--]] 
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "Пользовательских мастеров еще нет. Нажмите «Новый мастер», чтобы создать его!"
L["No data to export"] = "Нет данных для экспорта"
L["No default profile set"] = "Профиль по умолчанию не установлен"
--[[Translation missing --]]
--[[ L["No dispel overlay is displayed."] = "No dispel overlay is displayed."--]] 
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = "Эффекты еще не настроены. Нажмите '+ Добавить индикатор', чтобы начать."
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[No effects configured yet.
Pick a style above to get started.]=]--]] 
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = "Эффекты еще не настроены. Нажмите '+ Добавить индикатор', чтобы начать."
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[No effects configured yet.
Pick a style above to get started.]=]--]] 
--[[Translation missing --]]
--[[ L["No filters available"] = "No filters available"--]] 
--[[Translation missing --]]
--[[ L["No filters linked yet"] = "No filters linked yet"--]] 
--[[Translation missing --]]
--[[ L["No group members found."] = "No group members found."--]] 
--[[Translation missing --]]
--[[ L["No groups yet. Click '+ Add Group' to create one."] = "No groups yet. Click '+ Add Group' to create one."--]] 
L["No item equipped"] = "Предмет не экипирован"
--[[Translation missing --]]
--[[ L["No items yet"] = "No items yet"--]] 
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = "Группы макетов еще не созданы. Нажмите '+ Создать группу', чтобы начать."
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = "Группы макетов еще не созданы. Нажмите '+ Создать группу', чтобы начать."
L["No layout set. Using global settings."] = "Макет не задан. Используются глобальные настройки."
L["No loadout detected"] = "Набор талантов не обнаружен"
L["No macros match the current filter."] = "Нет макросов, соответствующих фильтру."
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = "Макросов пока нет. Нажмите '+ Новый', чтобы создать макрос, или Импорт, чтобы перенести его из WoW."
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = "Макросов пока нет. Нажмите '+ Новый', чтобы создать макрос, или Импорт, чтобы перенести его из WoW."
--[[Translation missing --]]
--[[ L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "No matching text elements. Try a different filter or click '+ Add Text Element'."--]] 
L["No members yet"] = "Участников еще нет"
--[[Translation missing --]]
--[[ L["No nickname rules yet. Add one above."] = "No nickname rules yet. Add one above."--]] 
--[[Translation missing --]]
--[[ L["No nicknames received yet."] = "No nicknames received yet."--]] 
--[[Translation missing --]]
--[[ L["No override matching \"%s\" on layout \"%s\"."] = "No override matching \"%s\" on layout \"%s\"."--]] 
--[[Translation missing --]]
--[[ L["No profile to export"] = "No profile to export"--]] 
--[[Translation missing --]]
--[[ L["No recent colors yet"] = "No recent colors yet"--]] 
--[[Translation missing --]]
--[[ L["No results found"] = "No results found"--]] 
--[[Translation missing --]]
--[[ L["No saved colors yet"] = "No saved colors yet"--]] 
L["No saved position to reset to."] = "Нет сохраненной позиции для сброса."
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
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "Звуковой файл не выбран. Выберите звук из списка или введите путь вручную."
L["No spells available for this class"] = "Для этого класса нет доступных заклинаний"
--[[Translation missing --]]
--[[ L["No text elements yet. Click '+ Add Text Element' to create one."] = "No text elements yet. Click '+ Add Text Element' to create one."--]] 
L["No thanks"] = "Нет, спасибо"
--[[Translation missing --]]
--[[ L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=]--]] 
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "Мастер не выбран. Перейдите во вкладку «Мои мастера», чтобы выбрать или создать мастера."
--[[Translation missing --]]
--[[ L["Noisy category"] = "Noisy category"--]] 
L["None"] = "Нет"
L["None (no clamping)"] = "Нет (без ограничений)"
L["None / Physical"] = "Нет / Физический"
L["None active (using global settings)"] = "Нет активных (используются глобальные настройки)"
--[[Translation missing --]]
--[[ L["Non-Player Debuffs"] = "Non-Player Debuffs"--]] 
--[[Translation missing --]]
--[[ L["Normal"] = "Normal"--]] 
L["Normal (BLEND)"] = "Обычный (BLEND)"
--[[Translation missing --]]
--[[ L["Normal Dispels"] = "Normal Dispels"--]] 
--[[Translation missing --]]
--[[ L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."--]] 
--[[Translation missing --]]
--[[ L["Not available for Debuffs. Use Layout Groups instead."] = "Not available for Debuffs. Use Layout Groups instead."--]] 
--[[Translation missing --]]
--[[ L["Not Available on Raid Frames"] = "Not Available on Raid Frames"--]] 
--[[Translation missing --]]
--[[ L["Not available while this effect has more than one condition group."] = "Not available while this effect has more than one condition group."--]] 
L["Not Cancelable"] = "Нельзя отменить"
L["Not in a raid group"] = "Не в группе рейда"
--[[Translation missing --]]
--[[ L["not in database"] = "not in database"--]] 
--[[Translation missing --]]
--[[ L["Not in use"] = "Not in use"--]] 
--[[Translation missing --]]
--[[ L["Not Now"] = "Not Now"--]] 
L["Not Set"] = "Не задано"
--[[Translation missing --]]
--[[ L["Not used yet — pick it on a page that shows auras"] = "Not used yet — pick it on a page that shows auras"--]] 
--[[Translation missing --]]
--[[ L["Note"] = "Note"--]] 
L["Note: Cmd + Left Click unavailable on Mac"] = "Примечание: Cmd + ЛКМ недоступно на Mac"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "Примечание: размер шрифта не изменен. Настройте размеры на страницах соответствующих элементов."
--[[Translation missing --]]
--[[ L["Note: Some imported spells may not work with your current class/spec"] = "Note: Some imported spells may not work with your current class/spec"--]] 
--[[Translation missing --]]
--[[ L["Nothing is displayed for dispellable debuffs."] = "Nothing is displayed for dispellable debuffs."--]] 
--[[Translation missing --]]
--[[ L["Nothing ticked — this indicator will not show."] = "Nothing ticked — this indicator will not show."--]] 
L["Notice"] = "Уведомление"
--[[Translation missing --]]
--[[ L["Notifications"] = "Notifications"--]] 
--[[Translation missing --]]
--[[ L["Notify me when a newer version is available"] = "Notify me when a newer version is available"--]] 
L["Off"] = "Выкл."
--[[Translation missing --]]
--[[ L["Off Mode"] = "Off Mode"--]] 
--[[Translation missing --]]
--[[ L["Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."] = "Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."--]] 
--[[Translation missing --]]
--[[ L["Offensive Cooldowns"] = "Offensive Cooldowns"--]] 
--[[Translation missing --]]
--[[ L["Offline"] = "Offline"--]] 
L["Offset X"] = "Смещение по X"
L["Offset Y"] = "Смещение по Y"
L["OK"] = "ОК"
--[[Translation missing --]]
--[[ L["Okay"] = "Okay"--]] 
--[[Translation missing --]]
--[[ L["Oldest First"] = "Oldest First"--]] 
--[[Translation missing --]]
--[[ L["On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."] = "On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."--]] 
--[[Translation missing --]]
--[[ L["Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."] = "Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."--]] 
L["Only changed settings will be saved"] = "Будут сохранены только измененные настройки"
L["Only Dispellable Debuffs"] = "Только рассеиваемые дебаффы"
--[[Translation missing --]]
--[[ L["Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."] = "Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."--]] 
L["Only My Buffs"] = "Только мои баффы"
L["Only show buffs that you cast. Applies to all buff filters."] = "Показывать только наложенные вами эффекты. Применяется ко всем фильтрам баффов."
--[[Translation missing --]]
--[[ L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."--]] 
--[[Translation missing --]]
--[[ L["Only show other players' casts of these buffs."] = "Only show other players' casts of these buffs."--]] 
--[[Translation missing --]]
--[[ L["Only show this effect for other players' casts of the buff."] = "Only show this effect for other players' casts of the buff."--]] 
L["Only Show When Tanking"] = "Показывать только в роли танка"
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = "Во время работы авто-макетов можно редактировать только активный макет."
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = "Во время работы авто-макетов можно редактировать только активный макет."
--[[Translation missing --]]
--[[ L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."--]] 
L["OOC"] = "Вне боя"
--[[Translation missing --]]
--[[ L["OOR"] = "OOR"--]] 
--[[Translation missing --]]
--[[ L["Opacity"] = "Opacity"--]] 
--[[Translation missing --]]
--[[ L["Opacity of every unit frame. Multiplies with the out-of-range and health fades."] = "Opacity of every unit frame. Multiplies with the out-of-range and health fades."--]] 
--[[Translation missing --]]
--[[ L["Open Aura Blacklist"] = "Open Aura Blacklist"--]] 
L["Open Aura Designer"] = "Открыть конструктор аур"
L["Open Cast History"] = "Открыть историю заклинаний"
--[[Translation missing --]]
--[[ L["Open Edit Mode"] = "Open Edit Mode"--]] 
--[[Translation missing --]]
--[[ L["Open edit mode to preview the Blizzard dispel overlay."] = "Open edit mode to preview the Blizzard dispel overlay."--]] 
--[[Translation missing --]]
--[[ L["Open Menu"] = "Open Menu"--]] 
--[[Translation missing --]]
--[[ L["Open Personal Targeted Spells"] = "Open Personal Targeted Spells"--]] 
L["Open Settings"] = "Открыть настройки"
--[[Translation missing --]]
--[[ L["open settings"] = "open settings"--]] 
L["Open Settings Tab"] = "Открыть вкладку настроек"
--[[Translation missing --]]
--[[ L["open the debug console page"] = "open the debug console page"--]] 
L["Open the Profiles tab to manage profiles"] = "Откройте вкладку «Профили» для управления профилями"
--[[Translation missing --]]
--[[ L["Open this setting's own page and highlight it."] = "Open this setting's own page and highlight it."--]] 
L["Open Unit Menu"] = "Открыть меню юнита"
L["Open World"] = "Открытый мир"
--[[Translation missing --]]
--[[ L["Opens it in the Filter Designer, where you can change which auras it holds."] = "Opens it in the Filter Designer, where you can change which auras it holds."--]] 
L["Opens tab: %s"] = "Открывает вкладку: %s"
--[[Translation missing --]]
--[[ L["Option (Alt)"] = "Option (Alt)"--]] 
L["Option A"] = "Вариант А"
L["Option B"] = "Вариант Б"
L["Options"] = "Параметры"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "Опции: [S] = Привязать настр. [->] = Ветка [x] = Удалить"
--[[Translation missing --]]
--[[ L["or "] = "or "--]] 
--[[Translation missing --]]
--[[ L["OR"] = "OR"--]] 
L["Or enter Icon ID:"] = "Или введите ID значка:"
--[[Translation missing --]]
--[[ L["Orange"] = "Orange"--]] 
--[[Translation missing --]]
--[[ L["Order & Limits"] = "Order & Limits"--]] 
--[[Translation missing --]]
--[[ L["Order Applied"] = "Order Applied"--]] 
L["Orientation"] = "Ориентация"
L["Other"] = "Прочее"
L["Other (%d)"] = "Прочее (%d)"
--[[Translation missing --]]
--[[ L["Other debuffs Blizzard flags for raid frames."] = "Other debuffs Blizzard flags for raid frames."--]] 
L["Other Frames"] = "Другие фреймы"
--[[Translation missing --]]
--[[ L["Others' Heals"] = "Others' Heals"--]] 
--[[Translation missing --]]
--[[ L["Others' Heals Color"] = "Others' Heals Color"--]] 
--[[Translation missing --]]
--[[ L["Others Only"] = "Others Only"--]] 
--[[Translation missing --]]
--[[ L["Out of Combat"] = "Out of Combat"--]] 
L["Out of combat"] = "Вне боя"
--[[Translation missing --]]
--[[ L["Out of Combat Frame Fade"] = "Out of Combat Frame Fade"--]] 
L["Out of Combat Only"] = "Только вне боя"
--[[Translation missing --]]
--[[ L["Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."] = "Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."--]] 
L["Out of Range"] = "Вне зоны досягаемости"
--[[Translation missing --]]
--[[ L["Out of Range Text"] = "Out of Range Text"--]] 
L["Outline"] = "Контур"
--[[Translation missing --]]
--[[ L["Outlines the whole frame"] = "Outlines the whole frame"--]] 
--[[Translation missing --]]
--[[ L["Overlapping rule"] = "Overlapping rule"--]] 
L["Overlaps with \"%s\""] = "Перекрывается с \"%s\""
L["Overlaps with \"%s\" (%d-%d)"] = "Перекрывается с \"%s\" (%d-%d)"
--[[Translation missing --]]
--[[ L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."--]] 
L["Overlay (on health bar)"] = "Наложение (на полосе здоровья)"
--[[Translation missing --]]
--[[ L["Overlay Source"] = "Overlay Source"--]] 
--[[Translation missing --]]
--[[ L["Overridden"] = "Overridden"--]] 
L["Overridden by Auto Layout"] = "Переопределено авто-макетом"
L["Overridden in this layout"] = "Переопределено в этом макете"
--[[Translation missing --]]
--[[ L["Override active"] = "Override active"--]] 
--[[Translation missing --]]
--[[ L["Override Border"] = "Override Border"--]] 
L["Override Details"] = "Подробности переопределения"
--[[Translation missing --]]
--[[ L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."--]] 
--[[Translation missing --]]
--[[ L["Overriding inherited value"] = "Overriding inherited value"--]] 
L["Owner's Class Color"] = "Цвет класса владельца"
--[[Translation missing --]]
--[[ L["Pain"] = "Pain"--]] 
L["Paladin"] = "Паладин"
--[[Translation missing --]]
--[[ L["Pandemic"] = "Pandemic"--]] 
--[[Translation missing --]]
--[[ L["Pandemic Color"] = "Pandemic Color"--]] 
--[[Translation missing --]]
--[[ L["Parentheses  (name)"] = "Parentheses  (name)"--]] 
L["Parse String"] = "Анализ строки"
L["Party"] = "Группа"
L["PARTY"] = "ГРУППА"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = "Настройки группы и рейда (%s) синхронизированы. Нажмите, чтобы остановить синхронизацию."
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = "Настройки группы и рейда (%s) синхронизированы. Нажмите, чтобы остановить синхронизацию."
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
L["Party to Raid"] = "Конвертировать группу в рейд"
L["Party: %s"] = "Группа: %s"
--[[Translation missing --]]
--[[ L["Party-only feature"] = "Party-only feature"--]] 
--[[Translation missing --]]
--[[ L["Paste a filter string to import:"] = "Paste a filter string to import:"--]] 
L["Paste a profile string to import:"] = "Вставьте строку профиля для импорта:"
--[[Translation missing --]]
--[[ L["Paste string above, then Parse"] = "Paste string above, then Parse"--]] 
L["Paste the wizard export string below:"] = "Вставьте строку экспорта мастера ниже:"
--[[Translation missing --]]
--[[ L["Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."] = "Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."--]] 
L["Pattern:"] = "Шаблон:"
--[[Translation missing --]]
--[[ L["Pending Text"] = "Pending Text"--]] 
L["Per-aura overrides"] = "Переопределения для каждой ауры"
L["Percent"] = "Процент"
L["Percentage"] = "Проценты"
--[[Translation missing --]]
--[[ L["Performance"] = "Performance"--]] 
L["Permanent Mover"] = "Постоянный фиксатор"
L["Per-setting reset is not available for Aura Designer"] = "Сброс отдельных настроек недоступен для конструктора аур"
L["Persist (sec)"] = "Длительность (сек)"
--[[Translation missing --]]
--[[ L["Persist (seconds)"] = "Persist (seconds)"--]] 
L["Personal Targeted"] = "Личные цели"
L["Personal Targeted Spells"] = "Заклинания по личным целям"
--[[Translation missing --]]
--[[ L["Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"] = "Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"--]] 
--[[Translation missing --]]
--[[ L["Pet Buffs"] = "Pet Buffs"--]] 
--[[Translation missing --]]
--[[ L["Pet frame lifecycle and visibility"] = "Pet frame lifecycle and visibility"--]] 
L["Pet Frame Settings"] = "Настройки фреймов питомцев"
L["Pet Frames"] = "Фреймы питомцев"
L["Pet frames are grouped together in a separate container."] = "Фреймы питомцев сгруппированы в отдельном контейнере."
L["Pet frames are positioned relative to their owner's frame."] = "Фреймы питомцев расположены относительно фреймов их владельцев."
L["Pet Spacing"] = "Отступ питомцев"
L["Phased"] = "В другом фазировании"
L["Phased Icon"] = "Значок фазирования"
--[[Translation missing --]]
--[[ L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."--]] 
L["Picked setting: %s%s%s from tab %s%s%s"] = "Выбрана настройка: %s%s%s из вкладки %s%s%s"
--[[Translation missing --]]
--[[ L["Ping Icon"] = "Ping Icon"--]] 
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
L["Pinned Frames"] = "Закрепленные фреймы"
--[[Translation missing --]]
--[[ L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."--]] 
--[[Translation missing --]]
--[[ L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."--]] 
--[[Translation missing --]]
--[[ L["Pinned frames init, layout changes, boss handler, test mode"] = "Pinned frames init, layout changes, boss handler, test mode"--]] 
--[[Translation missing --]]
--[[ L["Pinned Units"] = "Pinned Units"--]] 
L["Pip Color"] = "Цвет деления"
L["Pip Height"] = "Высота деления"
L["Pixel-Perfect Scaling"] = "Пиксельное масштабирование"
L["Place %s at %s"] = "Разместить %s в %s"
L["Placed"] = "Размещено"
L["PLACED ON FRAME"] = "РАЗМЕЩЕНО НА ФРЕЙМЕ"
--[[Translation missing --]]
--[[ L["Placed on the Frame"] = "Placed on the Frame"--]] 
L["PLACEMENT"] = "РАСПОЛОЖЕНИЕ"
--[[Translation missing --]]
--[[ L["Play Once"] = "Play Once"--]] 
--[[Translation missing --]]
--[[ L["Play when the buff is applied"] = "Play when the buff is applied"--]] 
--[[Translation missing --]]
--[[ L["Player Dispellable"] = "Player Dispellable"--]] 
--[[Translation missing --]]
--[[ L["Player Frames"] = "Player Frames"--]] 
L["Player Range"] = "Дистанция игрока"
L["Players Grow From"] = "Рост списка игроков от"
L["Players Per Column"] = "Игроков в столбце"
L["Players Per Row"] = "Игроков в ряду"
--[[Translation missing --]]
--[[ L["Players stack horizontally, groups grow top-to-bottom."] = "Players stack horizontally, groups grow top-to-bottom."--]] 
--[[Translation missing --]]
--[[ L["Players stack vertically, groups grow left-to-right."] = "Players stack vertically, groups grow left-to-right."--]] 
--[[Translation missing --]]
--[[ L["Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."] = "Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."--]] 
--[[Translation missing --]]
--[[ L["Plays a sound. Nothing changes on the frame."] = "Plays a sound. Nothing changes on the frame."--]] 
--[[Translation missing --]]
--[[ L["Please enter a macro name"] = "Please enter a macro name"--]] 
L["Please enter a profile name."] = "Пожалуйста, введите название профиля."
--[[Translation missing --]]
--[[ L["Please enter a spell name"] = "Please enter a spell name"--]] 
--[[Translation missing --]]
--[[ L["Please enter macro text"] = "Please enter macro text"--]] 
L["Please select an action!"] = "Пожалуйста, выберите действие!"
--[[Translation missing --]]
--[[ L["Please set a binding key first."] = "Please set a binding key first."--]] 
L["Poison"] = "Яд"
--[[Translation missing --]]
--[[ L["Popup and dialog config errors"] = "Popup and dialog config errors"--]] 
L["Position"] = "Позиция"
L["Position & anchors"] = "Позиция и привязки"
L["Position managed by: %s"] = "Позицией управляет: %s"
--[[Translation missing --]]
--[[ L["Position Overridden"] = "Position Overridden"--]] 
L["Position reset."] = "Позиция сброшена."
--[[Translation missing --]]
--[[ L["Power"] = "Power"--]] 
--[[Translation missing --]]
--[[ L["Power %"] = "Power %"--]] 
L["Power Bar Alpha"] = "Прозрачность полосы ресурса"
--[[Translation missing --]]
--[[ L["Power Bar Color"] = "Power Bar Color"--]] 
--[[Translation missing --]]
--[[ L["Power Bar Height"] = "Power Bar Height"--]] 
--[[Translation missing --]]
--[[ L["Power Deficit"] = "Power Deficit"--]] 
--[[Translation missing --]]
--[[ L["Power Externals"] = "Power Externals"--]] 
--[[Translation missing --]]
--[[ L["Power Type"] = "Power Type"--]] 
--[[Translation missing --]]
--[[ L["Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."] = "Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."--]] 
--[[Translation missing --]]
--[[ L["Power Type String"] = "Power Type String"--]] 
L["Power Word: Fortitude (Priest)"] = "Слово силы: Стойкость (Жрец)"
L["Pre-configure players before they join the group"] = "Предварительная настройка игроков до их входа в группу"
--[[Translation missing --]]
--[[ L["Prefix"] = "Prefix"--]] 
--[[Translation missing --]]
--[[ L["Preset:"] = "Preset:"--]] 
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = "Нажмите любую клавишу, кнопку мыши или прокрутите колесико (можно с модификатором)"
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = "Нажмите любую клавишу, кнопку мыши или прокрутите колесико (можно с модификатором)"
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "Нажмите Ctrl+A, чтобы выбрать все, затем Ctrl+C для копирования"
L["Press Ctrl+C to copy, then Escape to close"] = "Нажмите Ctrl+C для копирования, затем Escape, чтобы закрыть"
--[[Translation missing --]]
--[[ L["Press Ctrl+C to copy:"] = "Press Ctrl+C to copy:"--]] 
L["Press key/click/scroll..."] = "Нажмите клавишу/кнопку/прокрутку..."
L["Preview"] = "Предпросмотр"
--[[Translation missing --]]
--[[ L["Preview placeholder (visual mockup)"] = "Preview placeholder (visual mockup)"--]] 
L["Preview Scale"] = "Масштаб предпросмотра"
L["Preview Sound"] = "Прослушать звук"
L["Preview:"] = "Предпросмотр:"
L["Priest"] = "Жрец"
L["Priority"] = "Приоритет"
--[[Translation missing --]]
--[[ L["Priority Debuffs"] = "Priority Debuffs"--]] 
L["Priority:"] = "Приоритет:"
--[[Translation missing --]]
--[[ L["Private Aura Dispel Overlay"] = "Private Aura Dispel Overlay"--]] 
--[[Translation missing --]]
--[[ L["Private Aura Dispels"] = "Private Aura Dispels"--]] 
L["Private Aura Overlay Setup"] = "Настройка наложения личных аур"
--[[Translation missing --]]
--[[ L["Proc"] = "Proc"--]] 
--[[Translation missing --]]
--[[ L["Proc Start Flash"] = "Proc Start Flash"--]] 
L["Profile \"%s\" has no overrides."] = "В профиле \"%s\" нет переопределений."
L["Profile '%s' already exists."] = "Профиль '%s' уже существует."
--[[Translation missing --]]
--[[ L["Profile '%s' does not exist."] = "Profile '%s' does not exist."--]] 
L["Profile Actions"] = "Действия с профилем"
L["Profile imported successfully!"] = "Профиль успешно импортирован!"
--[[Translation missing --]]
--[[ L["Profile imported: %s"] = "Profile imported: %s"--]] 
--[[Translation missing --]]
--[[ L["Profile load, save, switch, full refresh"] = "Profile load, save, switch, full refresh"--]] 
L["Profile matched to loadout"] = "Профиль привязан к набору талантов"
L["Profile Name"] = "Название профиля"
L["Profile not found"] = "Профиль не найден"
L["Profile Settings"] = "Настройки профиля"
--[[Translation missing --]]
--[[ L["Profile switch to '%s' queued (in combat)"] = "Profile switch to '%s' queued (in combat)"--]] 
L["Profile:"] = "Профиль:"
L["Profile: %s"] = "Профиль: %s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = "Профиль: %s%s%s %s%d совместимо%s   %s%d несовместимо%s   %s%d всего%s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = "Профиль: %s%s%s %s%d совместимо%s   %s%d несовместимо%s   %s%d всего%s"
L["Profiles"] = "Профили"
--[[Translation missing --]]
--[[ L["Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."] = "Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."--]] 
L["Pull Timer"] = "Таймер до пулла"
L["Pull Timer Duration"] = "Длительность таймера пулла"
--[[Translation missing --]]
--[[ L["Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."] = "Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."--]] 
L["Pulsate"] = "Пульсация"
--[[Translation missing --]]
--[[ L["Pulsate Backing Frame"] = "Pulsate Backing Frame"--]] 
L["Pulsate Border"] = "Пульсирующая рамка"
L["Pulse"] = "Пульс"
L["Pulse Animation"] = "Анимация пульсации"
--[[Translation missing --]]
--[[ L["Pulse Overlay"] = "Pulse Overlay"--]] 
--[[Translation missing --]]
--[[ L["Pulses the highlight in and out instead of holding it steady."] = "Pulses the highlight in and out instead of holding it steady."--]] 
--[[Translation missing --]]
--[[ L["Purple"] = "Purple"--]] 
--[[Translation missing --]]
--[[ L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."--]] 
L["Question"] = "Вопрос"
L["Question:"] = "Вопрос:"
L["Quick Bind"] = "Быстрое назначение"
L["Quick Bind Mode"] = "Режим быстрого назначения"
L["Quick Macro"] = "Быстрый макрос"
L["Quick Macro Builder"] = "Конструктор быстрых макросов"
--[[Translation missing --]]
--[[ L["QUICK PRESETS"] = "QUICK PRESETS"--]] 
L["Quick Switch CC Profile"] = "Быстрая смена профиля CC"
L["Quick Switch Profile"] = "Быстрая смена профиля"
--[[Translation missing --]]
--[[ L["Race"] = "Race"--]] 
--[[Translation missing --]]
--[[ L["Race / Level / Faction"] = "Race / Level / Faction"--]] 
--[[Translation missing --]]
--[[ L["Racial"] = "Racial"--]] 
--[[Translation missing --]]
--[[ L["Racials"] = "Racials"--]] 
L["Rage"] = "Ярость"
L["Raid"] = "Рейд"
L["RAID"] = "РЕЙД"
L["Raid Auto Layouts"] = "Автоматические макеты рейда"
L["Raid Buffs"] = "Баффы рейда"
--[[Translation missing --]]
--[[ L["Raid container position writes (jumping/stuck-position bug)"] = "Raid container position writes (jumping/stuck-position bug)"--]] 
--[[Translation missing --]]
--[[ L["Raid Cooldowns"] = "Raid Cooldowns"--]] 
L["Raid Debuffs"] = "Дебаффы рейда"
--[[Translation missing --]]
--[[ L["Raid Frames"] = "Raid Frames"--]] 
--[[Translation missing --]]
--[[ L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."--]] 
--[[Translation missing --]]
--[[ L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "Raid frames are disabled. Enable them in General settings to use raid test mode."--]] 
L["Raid frames centered."] = "Рейдовые фреймы отцентрованы."
--[[Translation missing --]]
--[[ L["Raid Group %d"] = "Raid Group %d"--]] 
--[[Translation missing --]]
--[[ L["Raid Group %d (header)"] = "Raid Group %d (header)"--]] 
L["Raid Group Labels"] = "Метки групп рейда"
L["Raid In Combat"] = "Рейд в бою"
L["Raid Layout Mode"] = "Режим макета рейда"
--[[Translation missing --]]
--[[ L["Raid Pinned %d"] = "Raid Pinned %d"--]] 
--[[Translation missing --]]
--[[ L["Raid Position"] = "Raid Position"--]] 
L["Raid position reset."] = "Позиция рейда сброшена."
L["Raid Role (MT/MA)"] = "Роль в рейде (ГТ/ВТ)"
L["Raid Role Icon (MT/MA)"] = "Значок роли (ГТ/ВТ)"
--[[Translation missing --]]
--[[ L["Raid Slot %d"] = "Raid Slot %d"--]] 
L["Raid Target Icon"] = "Значок цели рейда"
L["Raid to Party"] = "Конвертировать рейд в группу"
--[[Translation missing --]]
--[[ L["Raid/Party"] = "Raid/Party"--]] 
L["Raid: %s"] = "Рейд: %s"
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = "Рейд: макет «По группам» сортирует игроков внутри каждой группы. Макет «Сплошная сетка» сортирует всех игроков вместе."
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = "Рейд: макет «По группам» сортирует игроков внутри каждой группы. Макет «Сплошная сетка» сортирует всех игроков вместе."
L["Raids"] = "Рейды"
L["Raids, battlegrounds (1-40)"] = "Рейды, поля боя (1-40)"
--[[Translation missing --]]
--[[ L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."--]] 
--[[Translation missing --]]
--[[ L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."--]] 
L["Range Check Interval"] = "Интервал проверки дистанции"
L["Range Check Spell"] = "Заклинание проверки дистанции"
--[[Translation missing --]]
--[[ L["Range fading checks and cache decisions"] = "Range fading checks and cache decisions"--]] 
L["Ranged DPS"] = "РДД"
L["Ready Check"] = "Проверка готовности"
L["Ready Check Icon"] = "Значок проверки готовности"
L["Ready to copy"] = "Готово к копированию"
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
L["Recovered %d raid settings from interrupted auto layout editing session."] = "Восстановлено %d настроек рейда из прерванного сеанса редактирования макета."
--[[Translation missing --]]
--[[ L["Red"] = "Red"--]] 
--[[Translation missing --]]
--[[ L["Red X"] = "Red X"--]] 
--[[Translation missing --]]
--[[ L["Reduced Max Health"] = "Reduced Max Health"--]] 
L["Refresh"] = "Обновить"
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
L["Reload UI"] = "Перезагрузить интерфейс"
--[[Translation missing --]]
--[[ L["Remove"] = "Remove"--]] 
L["Remove all bindings from the current profile."] = "Удалить все назначения клавиш из текущего профиля."
L["Remove Offline"] = "Удалить отсутствующих (вне сети)"
--[[Translation missing --]]
--[[ L["Remove Pinned Set"] = "Remove Pinned Set"--]] 
--[[Translation missing --]]
--[[ L["Remove this condition group."] = "Remove this condition group."--]] 
--[[Translation missing --]]
--[[ L["Remove this pinned set? Its members and settings will be lost."] = "Remove this pinned set? Its members and settings will be lost."--]] 
--[[Translation missing --]]
--[[ L["Remove this stop"] = "Remove this stop"--]] 
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "Удаляет все переопределения конструктора аур из этого макета, возвращая его к состоянию глобального профиля."
--[[Translation missing --]]
--[[ L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."--]] 
L["Removes your player frame from the DandersFrames party display."] = "Убирает ваш фрейм из отображения группы DandersFrames."
L["Rename"] = "Переименовать"
--[[Translation missing --]]
--[[ L["Rename filter:"] = "Rename filter:"--]] 
--[[Translation missing --]]
--[[ L["Rename preset:"] = "Rename preset:"--]] 
--[[Translation missing --]]
--[[ L["Rename Profile"] = "Rename Profile"--]] 
--[[Translation missing --]]
--[[ L["Rename template:"] = "Rename template:"--]] 
--[[Translation missing --]]
--[[ L["Renamed profile: %s → %s"] = "Renamed profile: %s → %s"--]] 
--[[Translation missing --]]
--[[ L["Rendering"] = "Rendering"--]] 
--[[Translation missing --]]
--[[ L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."--]] 
L["Replace"] = "Заменить"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "Заменить стандартное окно выбора цвета Blizzard на окно от DandersFrames для этого аддона."
L["Replace Buffs"] = "Заменить баффы"
--[[Translation missing --]]
--[[ L["Replace character names with custom nicknames on party and raid frames."] = "Replace character names with custom nicknames on party and raid frames."--]] 
--[[Translation missing --]]
--[[ L["Request"] = "Request"--]] 
L["Res + Mass"] = "Воскр. + Масс."
L["Res + Mass + Combat"] = "Воскр. + Масс. + Бой"
L["Reset"] = "Сброс"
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
L["Reset All Aura Configs"] = "Сбросить конфиг всех аур"
--[[Translation missing --]]
--[[ L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=]--]] 
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = "Сбросить все настройки конструктора аур в этом макете до состояния вашего глобального профиля? Это действие нельзя отменить."
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = "Сбросить все настройки конструктора аур в этом макете до состояния вашего глобального профиля? Это действие нельзя отменить."
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[Сбросить все назначения по умолчанию?

Будет установлено:
• ЛКМ = Цель
• ПКМ = Открыть меню

%sЭто действие нельзя отменить.%s]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[Сбросить все назначения по умолчанию?

Будет установлено:
• ЛКМ = Цель
• ПКМ = Открыть меню

%sЭто действие нельзя отменить.%s]=]
L["Reset All to Default"] = "Сбросить всё по умолчанию"
L["Reset Aura Designer to Global"] = "Сбросить конструктор аур к глобальному профилю"
--[[Translation missing --]]
--[[ L["Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."] = "Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."--]] 
--[[Translation missing --]]
--[[ L["Reset Border to Inherited"] = "Reset Border to Inherited"--]] 
--[[Translation missing --]]
--[[ L["Reset Colors to Default"] = "Reset Colors to Default"--]] 
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Сбросить текущий профиль до настроек по умолчанию?
Это сбросит настройки И группы, И рейда.]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Сбросить текущий профиль до настроек по умолчанию?
Это сбросит настройки И группы, И рейда.]=]
--[[Translation missing --]]
--[[ L["Reset Page"] = "Reset Page"--]] 
--[[Translation missing --]]
--[[ L["reset party + raid profiles to defaults"] = "reset party + raid profiles to defaults"--]] 
L["Reset Position"] = "Сбросить позицию"
--[[Translation missing --]]
--[[ L["Reset Position to Global"] = "Reset Position to Global"--]] 
L["Reset Profile to Defaults"] = "Сбросить профиль до настроек по умолчанию"
--[[Translation missing --]]
--[[ L["reset settings window size/position"] = "reset settings window size/position"--]] 
--[[Translation missing --]]
--[[ L["Reset this setting to its global value."] = "Reset this setting to its global value."--]] 
--[[Translation missing --]]
--[[ L["Reset to Default"] = "Reset to Default"--]] 
L["Reset to Defaults"] = "Сбросить настройки"
L["Reset to Global"] = "Сбросить к глобальным"
L["Reset to Global Order"] = "Сбросить к глобальному порядку"
--[[Translation missing --]]
--[[ L["Reset to inherited value"] = "Reset to inherited value"--]] 
--[[Translation missing --]]
--[[ L["Reset: %s"] = "Reset: %s"--]] 
L["Resource Bar"] = "Полоса ресурса"
L["Resource Bar Settings"] = "Настройки полосы ресурса"
L["Resource Colors"] = "Цвета ресурсов"
L["Rested Indicator"] = "Индикатор отдыха"
--[[Translation missing --]]
--[[ L["Restore this filter's spell list to its defaults. Other filters are not affected."] = "Restore this filter's spell list to its defaults. Other filters are not affected."--]] 
--[[Translation missing --]]
--[[ L["Result: %s"] = "Result: %s"--]] 
L["Resurrection"] = "Воскрешение"
L["Resurrection Icon"] = "Значок воскрешения"
L["Resurrection Icon Tooltips"] = "Подсказки значка воскрешения"
--[[Translation missing --]]
--[[ L["Resurrection Incoming"] = "Resurrection Incoming"--]] 
--[[Translation missing --]]
--[[ L["Resurrection Pending"] = "Resurrection Pending"--]] 
L["Reverse Fill"] = "Обратное заполнение"
L["Reverse Fill Direction"] = "Обратное направление заполнения"
L["Reverse Order"] = "Обратный порядок"
L["Reverse Overlay Fill"] = "Обратное заполнение наложения"
L["Reverse Position"] = "Обратная позиция"
--[[Translation missing --]]
--[[ L["Reverse the sort direction."] = "Reverse the sort direction."--]] 
L["Right"] = "Справа"
L["Right Click"] = "ПКМ"
L["Right Edge"] = "Правый край"
--[[Translation missing --]]
--[[ L["Right Edge is not available in the Blizzard API."] = "Right Edge is not available in the Blizzard API."--]] 
L["Right of Health Bar"] = "Справа от полосы здоровья"
L["Right of Owner"] = "Справа от владельца"
L["Right of Party"] = "Справа от группы"
L["Right of Raid"] = "Справа от рейда"
L["Right to Left"] = "Справа налево"
L["Right-click"] = "ПКМ"
--[[Translation missing --]]
--[[ L["Right-click to delete"] = "Right-click to delete"--]] 
--[[Translation missing --]]
--[[ L["Right-click to save"] = "Right-click to save"--]] 
--[[Translation missing --]]
--[[ L["Right-Click:"] = "Right-Click:"--]] 
L["Right-click: Edit/View"] = "ПКМ: Изменить/Просмотреть"
--[[Translation missing --]]
--[[ L["Ripple"] = "Ripple"--]] 
L["Rogue"] = "Разбойник"
--[[Translation missing --]]
--[[ L["Role"] = "Role"--]] 
--[[Translation missing --]]
--[[ L["Role Colors"] = "Role Colors"--]] 
--[[Translation missing --]]
--[[ L["Role Debuffs"] = "Role Debuffs"--]] 
L["Role Icon"] = "Значок роли"
--[[Translation missing --]]
--[[ L["Role icon show/hide decisions and combat transitions"] = "Role icon show/hide decisions and combat transitions"--]] 
L["Role Priority"] = "Приоритет ролей"
L["Row Spacing"] = "Межстрочный интервал"
L["Rows"] = "Строки"
L["Rows Grow From"] = "Строки растут от"
--[[Translation missing --]]
--[[ L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."--]] 
--[[Translation missing --]]
--[[ L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."--]] 
L["Run"] = "Запуск"
--[[Translation missing --]]
--[[ L["Run %s again to turn this off."] = "Run %s again to turn this off."--]] 
L["Run Overlay Setup Wizard"] = "Запустить мастер настройки наложения"
L["Run Script"] = "Запустить скрипт"
L["Run Setup Wizard"] = "Запустить мастер настройки"
L["Runic Power"] = "Сила рун"
L["Runtime"] = "Время выполнения"
--[[Translation missing --]]
--[[ L["Runtime: %s"] = "Runtime: %s"--]] 
--[[Translation missing --]]
--[[ L["s"] = "s"--]] 
L["Save"] = "Сохранить"
L["Save & Close"] = "Сохранить и закрыть"
--[[Translation missing --]]
--[[ L["Save Anyway"] = "Save Anyway"--]] 
L["Save Changes"] = "Сохранить изменения"
--[[Translation missing --]]
--[[ L["Saved"] = "Saved"--]] 
--[[Translation missing --]]
--[[ L["Saved Nicknames"] = "Saved Nicknames"--]] 
--[[Translation missing --]]
--[[ L["Saved nicknames"] = "Saved nicknames"--]] 
L["Scale"] = "Масштаб"
--[[Translation missing --]]
--[[ L["Screen (Free)"] = "Screen (Free)"--]] 
--[[Translation missing --]]
--[[ L["Script executed successfully."] = "Script executed successfully."--]] 
L["Script Runner"] = "Запуск скриптов"
--[[Translation missing --]]
--[[ L["Scroll Down"] = "Scroll Down"--]] 
--[[Translation missing --]]
--[[ L["Scroll Up"] = "Scroll Up"--]] 
L["Search fonts..."] = "Поиск шрифтов..."
--[[Translation missing --]]
--[[ L["Search Results"] = "Search Results"--]] 
L["Search sounds..."] = "Поиск звуков..."
L["Search spells..."] = "Поиск заклинаний..."
L["Search textures..."] = "Поиск текстур..."
--[[Translation missing --]]
--[[ L["Search unavailable during combat"] = "Search unavailable during combat"--]] 
L["Search..."] = "Поиск..."
L["Seconds"] = "Секунды"
--[[Translation missing --]]
--[[ L["Secure header creation, attributes and re-anchoring"] = "Secure header creation, attributes and re-anchoring"--]] 
--[[Translation missing --]]
--[[ L["Secure position handler trigger and snippet runs"] = "Secure position handler trigger and snippet runs"--]] 
--[[Translation missing --]]
--[[ L["Secure sort handler, snippets and frame registration"] = "Secure sort handler, snippets and frame registration"--]] 
L["See Also:"] = "См. также:"
--[[Translation missing --]]
--[[ L["Segment Reveal"] = "Segment Reveal"--]] 
--[[Translation missing --]]
--[[ L["Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."] = "Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."--]] 
L["Select a destination"] = "Выберите назначение"
L["Select a spell"] = "Выберите заклинание"
L["Select a step to edit"] = "Выберите шаг для редактирования"
L["Select All Text"] = "Выделить весь текст"
L["Select any tab"] = "Выберите любую вкладку"
L["Select Class"] = "Выберите класс"
L["Select indicator..."] = "Выберите индикатор..."
L["Select or create a wizard"] = "Выберите или создайте мастера"
L["Select trigger for %s"] = "Выберите триггер для %s"
L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."] = "Выберите заклинание для проверки дистанции. «Авто» будет использовать стандартное исцеляющее или дружественное заклинание вашей специализации."
L["Select..."] = "Выбрать..."
--[[Translation missing --]]
--[[ L["Selected filters are combined — a buff matching any of them is shown."] = "Selected filters are combined — a buff matching any of them is shown."--]] 
L["Selected: %d"] = "Выбрано: %d"
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[Выбор опции отключит другие аддоны
и перезагрузит интерфейс.]=]
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[Выбор опции отключит другие аддоны
и перезагрузит интерфейс.]=]
--[[Translation missing --]]
--[[ L["Selection"] = "Selection"--]] 
L["Selection Highlight"] = "Подсветка выбора"
L["Selection Settings"] = "Настройки выбора"
--[[Translation missing --]]
--[[ L["Self"] = "Self"--]] 
L["Self Position"] = "Своя позиция"
--[[Translation missing --]]
--[[ L["Self-Target Color"] = "Self-Target Color"--]] 
--[[Translation missing --]]
--[[ L["Separate Combat Fade"] = "Separate Combat Fade"--]] 
--[[Translation missing --]]
--[[ L["Separate In-Combat Fade"] = "Separate In-Combat Fade"--]] 
L["Separate Melee & Ranged DPS"] = "Разделять МДД и РДД"
L["Separate Pet Group"] = "Отдельная группа питомцев"
--[[Translation missing --]]
--[[ L["Separator"] = "Separator"--]] 
L["Set a font and outline style, then click Apply to update ALL text elements."] = "Выберите шрифт и стиль контура, затем нажмите «Применить», чтобы обновить ВСЕ текстовые элементы."
--[[Translation missing --]]
--[[ L["Set Focus"] = "Set Focus"--]] 
--[[Translation missing --]]
--[[ L["Set per indicator. Can't blend colors — always steps."] = "Set per indicator. Can't blend colors — always steps."--]] 
--[[Translation missing --]]
--[[ L["Set the per-dispel-type colours on the %s."] = "Set the per-dispel-type colours on the %s."--]] 
--[[Translation missing --]]
--[[ L["Set up separately for each specialization."] = "Set up separately for each specialization."--]] 
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[Настройка: %s
Текущее значение: %s

Введите значение для установки или выделите для пользователя.]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[Настройка: %s
Текущее значение: %s

Что должно произойти при выборе '%s'?]=]
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[Настройка: %s
Текущее значение: %s

Введите значение для установки или выделите для пользователя.]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[Настройка: %s
Текущее значение: %s

Что должно произойти при выборе '%s'?]=]
L["Settings"] = "Настройки"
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
L["Settings to Apply"] = "Настройки для применения"
--[[Translation missing --]]
--[[ L["Settings to include"] = "Settings to include"--]] 
--[[Translation missing --]]
--[[ L["Settings window internals — slider drag paths, relayout"] = "Settings window internals — slider drag paths, relayout"--]] 
--[[Translation missing --]]
--[[ L["Setup"] = "Setup"--]] 
L["Setup Wizards"] = "Мастера настройки"
L["Shadow"] = "Тень"
L["Shadow Color"] = "Цвет тени"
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
L["Shadow Settings"] = "Настройки тени"
L["Shadow settings are controlled in General > Global Fonts."] = "Настройки тени управляются в разделе Общие > Глобальные шрифты."
--[[Translation missing --]]
--[[ L["Shadow Size"] = "Shadow Size"--]] 
L["Shadow X Offset"] = "Смещение тени по X"
L["Shadow Y Offset"] = "Смещение тени по Y"
L["Shaman"] = "Шаман"
--[[Translation missing --]]
--[[ L["Shape"] = "Shape"--]] 
--[[Translation missing --]]
--[[ L["Share now"] = "Share now"--]] 
--[[Translation missing --]]
--[[ L["Share via"] = "Share via"--]] 
L["Shared"] = "Общие"
--[[Translation missing --]]
--[[ L["Shared across all your specializations."] = "Shared across all your specializations."--]] 
L["Shared Border"] = "Общая рамка"
--[[Translation missing --]]
--[[ L["Shared by all duration text."] = "Shared by all duration text."--]] 
--[[Translation missing --]]
--[[ L["Sharing & Sync"] = "Sharing & Sync"--]] 
--[[Translation missing --]]
--[[ L["Shields & Heals"] = "Shields & Heals"--]] 
L["Shift+Left Click"] = "Shift+ЛКМ"
L["Shift+Right Click"] = "Shift+ПКМ"
--[[Translation missing --]]
--[[ L["Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."] = "Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."--]] 
--[[Translation missing --]]
--[[ L["Shortest Remaining"] = "Shortest Remaining"--]] 
--[[Translation missing --]]
--[[ L["Show"] = "Show"--]] 
L["Show a pulsing yellow glow around the frame."] = "Показывать пульсирующее желтое свечение вокруг фрейма."
L["Show All Roles Out of Combat"] = "Показать все роли вне боя"
--[[Translation missing --]]
--[[ L["Show Arrow Prefix"] = "Show Arrow Prefix"--]] 
--[[Translation missing --]]
--[[ L["Show Arrow Suffix"] = "Show Arrow Suffix"--]] 
L["Show as Text"] = "Показывать текстом"
--[[Translation missing --]]
--[[ L["Show Auras"] = "Show Auras"--]] 
L["Show Background"] = "Показать фон"
L["Show Border"] = "Показать рамку"
L["Show Buffs"] = "Показать баффы"
L["Show Cooldown Swipe"] = "Показать анимацию перезарядки"
--[[Translation missing --]]
--[[ L["Show Corner Marker"] = "Show Corner Marker"--]] 
--[[Translation missing --]]
--[[ L["show DandersFrames users in your group"] = "show DandersFrames users in your group"--]] 
L["Show Debuffs"] = "Показать дебаффы"
L["Show Dispel Icon"] = "Значок рассеивания"
--[[Translation missing --]]
--[[ L["Show Dispel Symbol"] = "Show Dispel Symbol"--]] 
--[[Translation missing --]]
--[[ L["Show Dispel Text"] = "Show Dispel Text"--]] 
L["Show DPS"] = "Показать ДД"
L["Show Duration"] = "Показать длительность"
L["Show Duration Numbers"] = "Числа длительности"
L["Show Duration Text"] = "Текст длительности"
L["Show every buff with no filtering."] = "Показывать все баффы без фильтрации."
L["Show every debuff with no filtering."] = "Показывать все дебаффы без фильтрации."
L["Show Expiring Border"] = "Рамка при истечении"
L["Show Expiring Tint"] = "Заливка при истечении"
L["Show for Roles"] = "Показывать для ролей"
L["Show Frame Border"] = "Рамка фрейма"
L["Show Gradient"] = "Показать градиент"
L["Show Group Label"] = "Метка группы"
L["Show Healer"] = "Показать целителей"
--[[Translation missing --]]
--[[ L["Show Heals From"] = "Show Heals From"--]] 
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "Показывать полосы здоровья питомцев игрока и членов группы/рейда с привязкой к фрейму владельца. Фреймы питомцев скрываются, когда владелец погибает."
L["Show Health Percentage"] = "Процент здоровья"
--[[Translation missing --]]
--[[ L["Show Icon"] = "Show Icon"--]] 
--[[Translation missing --]]
--[[ L["Show In Combat"] = "Show In Combat"--]] 
L["Show in content types:"] = "Показывать в типах контента:"
L["Show in Solo Mode"] = "Показывать в соло-режиме"
--[[Translation missing --]]
--[[ L["Show In-Combat Fade When Hovering"] = "Show In-Combat Fade When Hovering"--]] 
L["Show Interrupted Visual"] = "Визуализация прерывания"
L["Show Label"] = "Показать метку"
L["Show LFG Eye for Cross-Instance"] = "Глаз ЛФГ для межсерверных зон"
L["Show Main Assist"] = "Показать наводчиков (MA)"
L["Show Main Tank"] = "Показать главных танков (MT)"
--[[Translation missing --]]
--[[ L["Show me"] = "Show me"--]] 
L["Show Minimap Button"] = "Кнопка у миникарты"
--[[Translation missing --]]
--[[ L["Show Offscreen Nameplates"] = "Show Offscreen Nameplates"--]] 
--[[Translation missing --]]
--[[ L["Show older releases"] = "Show older releases"--]] 
L["Show On Current Health Only"] = "Только на текущем здоровье"
L["Show on Hover Only"] = "Только при наведении"
--[[Translation missing --]]
--[[ L["Show only friendly boss units that can be healed"] = "Show only friendly boss units that can be healed"--]] 
--[[Translation missing --]]
--[[ L["Show Out of Combat"] = "Show Out of Combat"--]] 
L["Show Overheal"] = "Показать избыточное исцеление"
L["Show Overlay For"] = "Показать наложение для"
L["Show Overshield Glow"] = "Свечение при избытке щитов"
L["Show Party/Raid Side Menu"] = "Боковое меню группы/рейда"
--[[Translation missing --]]
--[[ L["Show Pets"] = "Show Pets"--]] 
--[[Translation missing --]]
--[[ L["Show Power Bar"] = "Show Power Bar"--]] 
L["Show rested indicators when in a rested area (inn, city)."] = "Индикатор отдыха в соответствующих зонах (таверны, города)."
L["Show Shadow"] = "Показать тень"
--[[Translation missing --]]
--[[ L["Show Spell Name"] = "Show Spell Name"--]] 
L["Show Stacks"] = "Показать стаки"
L["Show Tank"] = "Показать танков"
--[[Translation missing --]]
--[[ L["Show Target Name"] = "Show Target Name"--]] 
--[[Translation missing --]]
--[[ L["Show Text"] = "Show Text"--]] 
L["Show the animated ZZZ icon on the player frame."] = "Анимированный значок «ZZZ» на фрейме игрока."
L["Show the DF color picker when any addon opens a color picker."] = "Использовать выбор цвета DF во всех аддонах."
--[[Translation missing --]]
--[[ L["Show the login message"] = "Show the login message"--]] 
L["Show Timer"] = "Показать таймер"
--[[Translation missing --]]
--[[ L["Show Untargeted Casts"] = "Show Untargeted Casts"--]] 
L["Show When Missing"] = "Показывать при отсутствии"
L["Show X Mark"] = "Показать крестик (X)"
L["Show:"] = "Показывать:"
--[[Translation missing --]]
--[[ L["Showing %d of %d effects. Untick any you don't want this indicator to show."] = "Showing %d of %d effects. Untick any you don't want this indicator to show."--]] 
--[[Translation missing --]]
--[[ L["Shows a bar on each icon that drains with the aura's remaining time."] = "Shows a bar on each icon that drains with the aura's remaining time."--]] 
--[[Translation missing --]]
--[[ L["Shows a bar when an enemy is casting a spell targeting a party/raid member."] = "Shows a bar when an enemy is casting a spell targeting a party/raid member."--]] 
L["Shows a border ring around the entire frame when a boss debuff is active."] = "Отображает кольцевую рамку вокруг всего фрейма, когда активен дебафф босса."
L["Shows a colored border/glow when a dispellable debuff is present."] = "Отображает цветную рамку или свечение при наличии рассеиваемого дебаффа."
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "Отображает свечение на полной полосе здоровья, когда объем поглощения превышает лимит."
--[[Translation missing --]]
--[[ L["Shows a group member's ping on the frame of the unit they pinged."] = "Shows a group member's ping on the frame of the unit they pinged."--]] 
--[[Translation missing --]]
--[[ L["Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."] = "Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."--]] 
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "Отображает иконку, когда противник применяет заклинание в участника группы/рейда."
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "Отображает иконку, когда у участников группы активны защитные способности (Подавление боли, Железная кора и т.д.)."
--[[Translation missing --]]
--[[ L["Shows crossed swords on a party/raid member who is in combat."] = "Shows crossed swords on a party/raid member who is in combat."--]] 
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "Отображает эффекты, снижающие входящее исцеление (например, стаки Некроза)."
L["Shows icon when party members are missing raid buffs."] = "Отображает иконку, когда у участников группы отсутствуют рейдовые баффы."
L["Shows incoming targeted spells on YOU in the center of your screen."] = "Отображает заклинания, направленные в ВАС, в центре экрана."
--[[Translation missing --]]
--[[ L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."--]] 
--[[Translation missing --]]
--[[ L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "Shows the ping wheel & party management menu when Blizzard frames are disabled."--]] 
L["Shows the ping wheel & party management menu."] = "Отображает колесо пингов и меню управления группой."
--[[Translation missing --]]
--[[ L["Sides Axis"] = "Sides Axis"--]] 
--[[Translation missing --]]
--[[ L["Sides Only"] = "Sides Only"--]] 
L["Single Select"] = "Одиночный выбор"
L["Size"] = "Размер"
L["Size & Orientation"] = "Размер и ориентация"
L["Size & Spacing"] = "Размер и отступы"
--[[Translation missing --]]
--[[ L["Size Step"] = "Size Step"--]] 
--[[Translation missing --]]
--[[ L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."] = "Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."--]] 
--[[Translation missing --]]
--[[ L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."] = "Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."--]] 
L["Skip for now"] = "Пропустить пока что"
--[[Translation missing --]]
--[[ L["Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."] = "Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."--]] 
L["Skyfury (Shaman)"] = "Небесная ярость (Шаман)"
L["Smart Res:"] = "Умное воскр.:"
L["Smart Resurrection"] = "Умное воскрешение"
--[[Translation missing --]]
--[[ L["Smooth"] = "Smooth"--]] 
L["Smooth Bar Animation"] = "Плавная анимация полос"
--[[Translation missing --]]
--[[ L["Snap to Grid"] = "Snap to Grid"--]] 
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "Привязывает размеры и границы к пикселям для четкости изображения."
--[[Translation missing --]]
--[[ L["Solid"] = "Solid"--]] 
L["Solid (BLEND)"] = "Сплошной (Смешивание)"
L["Solid Border"] = "Сплошная рамка"
--[[Translation missing --]]
--[[ L["Solid Square"] = "Solid Square"--]] 
L["Solo Mode"] = "Соло-режим"
L["Solo mode %s"] = "Соло-режим: %s"
L["Solo Mode: Show your player frame when not in a group."] = "Соло-режим: показывать ваш фрейм, когда вы не в группе."
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Некоторые назначения используют заклинания,
недоступные вашему классу или специализации.]=]
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Некоторые назначения используют заклинания,
недоступные вашему классу или специализации.]=]
L["Sort by Class (within role)"] = "Сортировка по классу (внутри роли)"
L["Sort Order"] = "Порядок сортировки"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Сортировка участников группы по роли, классу и имени.

Порядок: Ваша позиция > Роль > Класс > Имя]=]
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Сортировка участников группы по роли, классу и имени.

Порядок: Ваша позиция > Роль > Класс > Имя]=]
--[[Translation missing --]]
--[[ L["Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."] = "Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."--]] 
L["Sorted with Group"] = "Сортировка вместе с группой"
L["Sorting"] = "Сортировка"
L["Sound"] = "Звук"
L["Sound Alert"] = "Звуковое оповещение"
L["Sound Alerts"] = "Звуковые оповещения"
--[[Translation missing --]]
--[[ L["Sound alerts only work when you are in a group."] = "Sound alerts only work when you are in a group."--]] 
--[[Translation missing --]]
--[[ L["Sound alerts play when anyone gains this buff, including your own casts."] = "Sound alerts play when anyone gains this buff, including your own casts."--]] 
--[[Translation missing --]]
--[[ L["Sound Channel"] = "Sound Channel"--]] 
--[[Translation missing --]]
--[[ L["Sound Effects"] = "Sound Effects"--]] 
L["Sound file could not be played: %s"] = "Не удалось воспроизвести звуковой файл: %s"
--[[Translation missing --]]
--[[ L["Source"] = "Source"--]] 
L["Source Mode"] = "Режим источника"
L["Spacing"] = "Отступ"
L["Spacing X"] = "Отступ по X"
L["Spacing Y"] = "Отступ по Y"
L["Spark"] = "Искрение"
L["Spec Default"] = "Стандарт для специализации"
L["Spec:"] = "Спек:"
--[[Translation missing --]]
--[[ L["Specialization"] = "Specialization"--]] 
L["Specialization data not available."] = "Данные о специализации недоступны."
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
L["Spell:"] = "Заклинание:"
L["Spells"] = "Заклинания"
L["Spells flagged as important by Blizzard."] = "Заклинания, отмеченные Blizzard как важные."
--[[Translation missing --]]
--[[ L["Spells you choose yourself"] = "Spells you choose yourself"--]] 
--[[Translation missing --]]
--[[ L["Split (Mine + Others)"] = "Split (Mine + Others)"--]] 
L["Square"] = "Квадрат"
--[[Translation missing --]]
--[[ L["Square Color"] = "Square Color"--]] 
L["Stack Anchor"] = "Привязка стаков"
L["Stack Count"] = "Количество стаков"
L["Stack Font"] = "Шрифт стаков"
--[[Translation missing --]]
--[[ L["Stack Gained"] = "Stack Gained"--]] 
L["Stack Minimum"] = "Минимум стаков"
L["Stack Offset X"] = "Смещение стаков по X"
L["Stack Offset Y"] = "Смещение стаков по Y"
L["Stack Outline"] = "Контур стаков"
L["Stack Scale"] = "Масштаб стаков"
L["Stack Text"] = "Текст стаков"
L["Stack Text Color"] = "Цвет текста стаков"
L["Standalone"] = "Автономный"
--[[Translation missing --]]
--[[ L["Standard"] = "Standard"--]] 
--[[Translation missing --]]
--[[ L["Standard buff visibility is managed on the Buff Bar page."] = "Standard buff visibility is managed on the Buff Bar page."--]] 
--[[Translation missing --]]
--[[ L["Standard Buffs"] = "Standard Buffs"--]] 
L["Standard Buffs are also visible on frames."] = "Обычные баффы также отображаются на фреймах."
--[[Translation missing --]]
--[[ L["Star"] = "Star"--]] 
L["START"] = "НАЧАЛО"
L["Start"] = "Начало"
L["Start (Left/Top)"] = "Начало (Слева/Сверху)"
L["Start = Left/Top, End = Right/Bottom depending on direction."] = "Начало = Слева/Сверху, Конец = Справа/Снизу в зависимости от направления."
L["Start Delay (sec)"] = "Задержка начала (сек)"
L["Start of Group"] = "Начало группы"
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[Начало: выше или слева от групп.
Центр: посередине группы.
Конец: ниже или справа от групп.]=]
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[Начало: выше или слева от групп.
Центр: посередине группы.
Конец: ниже или справа от групп.]=]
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
L["Status"] = "Статус"
L["Status Icon Text Settings"] = "Настройки текста значка статуса"
--[[Translation missing --]]
--[[ L["Status Icons"] = "Status Icons"--]] 
L["Status Text"] = "Текст статуса"
L["Status Text (Dead/Offline)"] = "Текст статуса (Смерть/Вне сети)"
L["Status Text Alpha"] = "Прозрачность текста статуса"
L["Step %d of %d"] = "Шаг %d из %d"
L["Step 1: Click here with desired key combo"] = "Шаг 1: Нажмите здесь нужную комбинацию клавиш"
L["Step 2: Select Action"] = "Шаг 2: Выберите действие"
L["Step 3: Combat Condition (optional)"] = "Шаг 3: Состояние боя (опционально)"
L["Step Editor"] = "Редактор шагов"
L["Step ID"] = "ID шага"
L["Steps"] = "Шаги"
--[[Translation missing --]]
--[[ L["steps"] = "steps"--]] 
--[[Translation missing --]]
--[[ L["Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."] = "Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."--]] 
L["Style"] = "Стиль"
L["Suffix"] = "Суффикс"
L["Summary"] = "Сводка"
L["Summary Step"] = "Итоговый шаг"
L["Summon"] = "Призыв"
L["Summon Icon"] = "Значок призыва"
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
L["Switched to profile: %s"] = "Переключено на профиль: %s"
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
L["Sync"] = "Синхронизация"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Синхронизировать настройки (%s)?

Текущие настройки (%s) будут скопированы в %s и в дальнейшем будут синхронизироваться.]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Синхронизировать настройки (%s)?

Текущие настройки (%s) будут скопированы в %s и в дальнейшем будут синхронизироваться.]=]
L["Sync from WoW"] = "Синхронизация из WoW"
L["Sync with %s"] = "Синх. с %s"
--[[Translation missing --]]
--[[ L["Sync with Raid"] = "Sync with Raid"--]] 
L["Sync: %s"] = "Синхронизация: %s"
L["Synced with %s"] = "Синхронизировано с %s"
L["Synced: %s"] = "Синхронизировано: %s"
L["Tank"] = "Танк"
--[[Translation missing --]]
--[[ L["Tank Cooldowns"] = "Tank Cooldowns"--]] 
--[[Translation missing --]]
--[[ L["Tank Icon Path"] = "Tank Icon Path"--]] 
--[[Translation missing --]]
--[[ L["Tank Text"] = "Tank Text"--]] 
L["Tanking (Red)"] = "Танкование (Красный)"
--[[Translation missing --]]
--[[ L["Tanking Text"] = "Tanking Text"--]] 
L["Tanks"] = "Танки"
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
--[[ L["Target on cast"] = "Target on cast"--]] 
--[[Translation missing --]]
--[[ L["Target Order"] = "Target Order"--]] 
L["Target Type:"] = "Тип цели:"
L["Target Unit"] = "Цель"
--[[Translation missing --]]
--[[ L["Target unit when click-casting"] = "Target unit when click-casting"--]] 
--[[Translation missing --]]
--[[ L["Targeted List"] = "Targeted List"--]] 
--[[Translation missing --]]
--[[ L["Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"] = "Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"--]] 
--[[Translation missing --]]
--[[ L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "Targeted List is a Party-only feature. Switch to Party mode to configure."--]] 
L["Targeted Spell Alpha"] = "Прозрачность направленных заклинаний"
L["Targeted Spell Click-Through"] = "Направленные заклинания: клик насквозь"
L["Targeted Spells"] = "Направленные заклинания"
L["Targeted Spells (on frames)"] = "Направленные заклинания (на фреймах)"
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
L["Targeting Fallback:"] = "Резервное переключение цели:"
L["Targeting: %s"] = "Цель: %s"
--[[Translation missing --]]
--[[ L["Template Name"] = "Template Name"--]] 
--[[Translation missing --]]
--[[ L["Template:"] = "Template:"--]] 
--[[Translation missing --]]
--[[ L["Templates"] = "Templates"--]] 
--[[Translation missing --]]
--[[ L["Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."] = "Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."--]] 
L["Test"] = "Тест"
--[[Translation missing --]]
--[[ L["Test Count"] = "Test Count"--]] 
--[[Translation missing --]]
--[[ L["Test frames stay visible while frames are unlocked - they will hide when you lock."] = "Test frames stay visible while frames are unlocked - they will hide when you lock."--]] 
L["Test Mode"] = "Тестовый режим"
L["Test mode disabled."] = "Тестовый режим деактивирован"
L["Test mode enabled."] = "Тестовый режим активирован."
L["Test mode ended — entering combat."] = "Тестовый режим завершен - начало боя."
L["Test Mode: %s"] = "Тестовый режим: %s"
L["Text"] = "Текст"
--[[Translation missing --]]
--[[ L["Text Alpha"] = "Text Alpha"--]] 
L["Text Color"] = "Цвет текста"
L["Text Colors:"] = "Цвет текста:"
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
L["Text Format"] = "Формат текста"
--[[Translation missing --]]
--[[ L["Text Group"] = "Text Group"--]] 
--[[Translation missing --]]
--[[ L["Text Groups"] = "Text Groups"--]] 
L["Text Position"] = "Положение текста"
L["Text Scale"] = "Масштаб текста"
L["Texts"] = "Тексты"
L["Texture"] = "Текстура"
L["Texture & Colors"] = "Текстура и Цвет"
--[[Translation missing --]]
--[[ L["Texture and atlas resolution, including missing-file fallback"] = "Texture and atlas resolution, including missing-file fallback"--]] 
--[[Translation missing --]]
--[[ L["That binding already exists."] = "That binding already exists."--]] 
--[[Translation missing --]]
--[[ L["That doesn't look like a filter string."] = "That doesn't look like a filter string."--]] 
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
--[[ L["The binding will be saved, but it will not trigger in-game."] = "The binding will be saved, but it will not trigger in-game."--]] 
--[[Translation missing --]]
--[[ L["The Buff Bar picks its own filters, on its own page."] = "The Buff Bar picks its own filters, on its own page."--]] 
--[[Translation missing --]]
--[[ L["The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."] = "The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."--]] 
--[[Translation missing --]]
--[[ L["The Defensive Icon picks its own filters, on its own page."] = "The Defensive Icon picks its own filters, on its own page."--]] 
--[[Translation missing --]]
--[[ L["The expiry border and tint always step between colors."] = "The expiry border and tint always step between colors."--]] 
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = "На первом изображении показана активная рамка наложения на фрейме. На втором - только стандартный значок дебаффа босса."
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[Наложение рамки фрейма полностью отрисовывается средствами Blizzard и имеет некоторые визуальные артефакты, которые невозможно исправить:

%sОранжевые рамки%s будут отображаться для дебаффов босса, которые %sнельзя рассеять%s. Стандартная цветная рамка отображается только для рассеиваемых дебаффов.

Плавающий %sтекст количества стаков%s может появляться на фрейме отдельно от иконки.

Это наложение не является идеальным решением и в некоторых сражениях может выглядеть некорректно. Используйте на свой страх и риск.]=]
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[Наложение рамки фрейма полностью отрисовывается средствами Blizzard и имеет некоторые визуальные артефакты, которые невозможно исправить:

%sОранжевые рамки%s будут отображаться для дебаффов босса, которые %sнельзя рассеять%s. Стандартная цветная рамка отображается только для рассеиваемых дебаффов.

Плавающий %sтекст количества стаков%s может появляться на фрейме отдельно от иконки.

Это наложение не является идеальным решением и в некоторых сражениях может выглядеть некорректно. Используйте на свой страх и риск.]=]
--[[Translation missing --]]
--[[ L["The frame position is overridden in this layout."] = "The frame position is overridden in this layout."--]] 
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
--[[ L["The same frame changes, driven by a whole filter"] = "The same frame changes, driven by a whole filter"--]] 
--[[Translation missing --]]
--[[ L["The shape each line of frames takes. Rows run left to right, Columns run top to bottom."] = "The shape each line of frames takes. Rows run left to right, Columns run top to bottom."--]] 
--[[Translation missing --]]
--[[ L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=]--]] 
--[[Translation missing --]]
--[[ L["The spell's own artwork"] = "The spell's own artwork"--]] 
--[[Translation missing --]]
--[[ L["The Targeted List is a party-only feature, so it does nothing in raid mode."] = "The Targeted List is a party-only feature, so it does nothing in raid mode."--]] 
--[[Translation missing --]]
--[[ L["Theme Color:"] = "Theme Color:"--]] 
--[[Translation missing --]]
--[[ L["These categories are Blizzard's and cannot be edited."] = "These categories are Blizzard's and cannot be edited."--]] 
--[[Translation missing --]]
--[[ L["These defaults apply to all text elements that haven't been individually customized."] = "These defaults apply to all text elements that haven't been individually customized."--]] 
--[[Translation missing --]]
--[[ L["These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."] = "These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."--]] 
--[[Translation missing --]]
--[[ L["These indicators trigger no matter who casts the buff."] = "These indicators trigger no matter who casts the buff."--]] 
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "Эти настройки применяются при использовании стиля контура «Тень». Используйте большие значения смещения для создания более выразительных теней."
--[[Translation missing --]]
--[[ L["Thick"] = "Thick"--]] 
L["Thick Outline"] = "Толстый контур"
L["Thickness"] = "Толщина"
--[[Translation missing --]]
--[[ L["Thin"] = "Thin"--]] 
--[[Translation missing --]]
--[[ L["This allows normal clicking on unit frames to select targets while traveling."] = "This allows normal clicking on unit frames to select targets while traveling."--]] 
--[[Translation missing --]]
--[[ L["This aura's border always shows. Priority still applies to its other effects."] = "This aura's border always shows. Priority still applies to its other effects."--]] 
--[[Translation missing --]]
--[[ L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "This Battle.net friend could not be matched after an update. Remove this rule and add them again."--]] 
--[[Translation missing --]]
--[[ L["This built-in filter has been changed from its defaults."] = "This built-in filter has been changed from its defaults."--]] 
--[[Translation missing --]]
--[[ L["This category can fill the log very quickly, burying the entries you are looking for."] = "This category can fill the log very quickly, burying the entries you are looking for."--]] 
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[Эта функция добавляет рамку вокруг всего фрейма юнита, когда активны дебаффы босса из категории приватных аур.

Важно: рамка будет появляться для ВСЕХ дебаффов босса, а не только для рассеиваемых. Нерассеиваемые дебаффы отображаются со сплошной рамкой.

Внешний вид рамки контролируется Blizzard и не настраивается - можно изменить только её размер.

Хотите настроить эту функцию сейчас?]=]
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[Эта функция добавляет рамку вокруг всего фрейма юнита, когда активны дебаффы босса из категории приватных аур.

Важно: рамка будет появляться для ВСЕХ дебаффов босса, а не только для рассеиваемых. Нерассеиваемые дебаффы отображаются со сплошной рамкой.

Внешний вид рамки контролируется Blizzard и не настраивается - можно изменить только её размер.

Хотите настроить эту функцию сейчас?]=]
--[[Translation missing --]]
--[[ L["This filter is empty."] = "This filter is empty."--]] 
--[[Translation missing --]]
--[[ L["This filter was exported by a newer version of DandersFrames."] = "This filter was exported by a newer version of DandersFrames."--]] 
--[[Translation missing --]]
--[[ L["This game build does not support refresh-window highlights."] = "This game build does not support refresh-window highlights."--]] 
--[[Translation missing --]]
--[[ L["This includes druid flight form, but not ground mounts."] = "This includes druid flight form, but not ground mounts."--]] 
--[[Translation missing --]]
--[[ L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."--]] 
--[[Translation missing --]]
--[[ L["This is a World of Warcraft client limitation, not an addon bug."] = "This is a World of Warcraft client limitation, not an addon bug."--]] 
--[[Translation missing --]]
--[[ L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."--]] 
L["this option"] = "эта опция"
--[[Translation missing --]]
--[[ L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."--]] 
--[[Translation missing --]]
--[[ L["This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."] = "This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."--]] 
--[[Translation missing --]]
--[[ L["This page has an overridden setting."] = "This page has an overridden setting."--]] 
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Этот профиль был создан для %s%s%s.
Некоторые назначения клавиш могут быть несовместимы с %s%s%s.]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Этот профиль был создан для %s%s%s.
Некоторые назначения клавиш могут быть несовместимы с %s%s%s.]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "Эта настройка отличается от значения в глобальном профиле. Нажмите кнопку сброса, чтобы вернуть исходное значение."
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "Эта настройка перекрывается активным профилем авто-раскладки. Чтобы изменить её, отредактируйте профиль во вкладке «Авто-раскладки»."
--[[Translation missing --]]
--[[ L["This spell has %d spell IDs. Click to choose which ones to track."] = "This spell has %d spell IDs. Click to choose which ones to track."--]] 
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "На этом этапе автоматически отображается обзор всех ответов пользователя. Это всегда последний шаг."
L["This warning will not appear again after confirming."] = "Это предупреждение больше не появится после подтверждения."
--[[Translation missing --]]
--[[ L["This will capture %s everywhere — even away from the frames — and replace its current action:"] = "This will capture %s everywhere — even away from the frames — and replace its current action:"--]] 
--[[Translation missing --]]
--[[ L["This will clear all of your custom blacklist toggles."] = "This will clear all of your custom blacklist toggles."--]] 
--[[Translation missing --]]
--[[ L["Threat %"] = "Threat %"--]] 
--[[Translation missing --]]
--[[ L["Threat & Range"] = "Threat & Range"--]] 
L["Threat Colors"] = "Цвет угрозы"
--[[Translation missing --]]
--[[ L["Threat on Current Target"] = "Threat on Current Target"--]] 
L["Threshold Mode"] = "Режим порога"
--[[Translation missing --]]
--[[ L["Tier Set Auras"] = "Tier Set Auras"--]] 
L["Time Remaining"] = "Оставшееся время"
--[[Translation missing --]]
--[[ L["Timer"] = "Timer"--]] 
--[[Translation missing --]]
--[[ L["Timer Text"] = "Timer Text"--]] 
L["Timing"] = "Тайминг"
L["Tint"] = "Заливка"
L["Tint Color"] = "Цвет заливки"
--[[Translation missing --]]
--[[ L["Tint Entire Bar"] = "Tint Entire Bar"--]] 
L["Tint Opacity"] = "Непрозрачность заливки"
--[[Translation missing --]]
--[[ L["Tip"] = "Tip"--]] 
--[[Translation missing --]]
--[[ L["Tip: Check 'Create New Profile' to import without affecting your current settings."] = "Tip: Check 'Create New Profile' to import without affecting your current settings."--]] 
--[[Translation missing --]]
--[[ L["Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."] = "Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."--]] 
--[[Translation missing --]]
--[[ L["To blacklist specific auras, see the Aura Blacklist tab."] = "To blacklist specific auras, see the Aura Blacklist tab."--]] 
L[ [=[to customise
this profile's settings]=] ] = [=[чтобы настроить
параметры этого профиля]=]
L[ [=[to customise
this profile's settings]=] ] = [=[чтобы настроить
параметры этого профиля]=]
L["To fix the ElvUI compatibility issue:"] = "Чтобы исправить проблему совместимости с ElvUI:"
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "Для перемещения: разблокируйте фреймы (/df unlock) и перетащите индикатор."
L["Toggle Solo Mode"] = "Вкл/Выкл соло-режим"
L["Toggle Test Mode"] = "Вкл/Выкл тестовый режим"
--[[Translation missing --]]
--[[ L["toggle the test mode panel"] = "toggle the test mode panel"--]] 
--[[Translation missing --]]
--[[ L["Too many combinations (%d). Simplify the conditions."] = "Too many combinations (%d). Simplify the conditions."--]] 
L["Too many to show here."] = "Слишком много, чтобы показать здесь."
L["Tooltips"] = "Подсказка"
L["Top"] = "Сверху"
--[[Translation missing --]]
--[[ L["Top Center"] = "Top Center"--]] 
L["Top Edge"] = "Верхний край"
L["Top Left"] = "Вверху слева"
L["Top Right"] = "Вверху справа"
L["Top to Bottom"] = "Сверху вниз"
L["Total:"] = "Всего:"
--[[Translation missing --]]
--[[ L["Tracing is in the debug console - enable the COLORPICKER category."] = "Tracing is in the debug console - enable the COLORPICKER category."--]] 
L["Track Highest Duration"] = "Отслеживать макс. длительность"
L["Track Lowest Duration"] = "Отслеживать мин. длительность"
--[[Translation missing --]]
--[[ L["Tracked IDs"] = "Tracked IDs"--]] 
--[[Translation missing --]]
--[[ L["Tracking %d auras."] = "Tracking %d auras."--]] 
--[[Translation missing --]]
--[[ L["Tracking every buff."] = "Tracking every buff."--]] 
L["Trigger"] = "Триггер"
L["Trigger Mode"] = "Режим триггера"
L["TRIGGERED BY"] = "АКТИВИРУЕТСЯ:"
--[[Translation missing --]]
--[[ L["Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."] = "Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."--]] 
--[[Translation missing --]]
--[[ L["Trinkets & Items"] = "Trinkets & Items"--]] 
L["Truncate Mode"] = "Режим сокращения"
L["Truncation"] = "Сокращение"
--[[Translation missing --]]
--[[ L["Turn it on only while reproducing the bug it relates to."] = "Turn it on only while reproducing the bug it relates to."--]] 
--[[Translation missing --]]
--[[ L["Turn on Others Only for an effect to ignore your own casts."] = "Turn on Others Only for an effect to ignore your own casts."--]] 
--[[Translation missing --]]
--[[ L["Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."] = "Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."--]] 
L["Type"] = "Тип"
L["Type /dfarena again to disable"] = "Введите /dfarena еще раз, чтобы отключить"
L["Type:"] = "Тип:"
L["UI Scale:"] = "Масштаб интерфейса"
--[[Translation missing --]]
--[[ L["Unbind"] = "Unbind"--]] 
--[[Translation missing --]]
--[[ L["Uncategorised Buffs"] = "Uncategorised Buffs"--]] 
--[[Translation missing --]]
--[[ L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."--]] 
--[[Translation missing --]]
--[[ L["under %d%%"] = "under %d%%"--]] 
--[[Translation missing --]]
--[[ L["under %ds"] = "under %ds"--]] 
--[[Translation missing --]]
--[[ L["Uninterruptible Color"] = "Uninterruptible Color"--]] 
L["Unit Frame"] = "Фрейм юнита"
L["Unit Frame Sorting"] = "Сортировка фреймов юнитов"
L["Unit Selection"] = "Выбор юнита"
--[[Translation missing --]]
--[[ L["Units"] = "Units"--]] 
--[[Translation missing --]]
--[[ L["Units + %"] = "Units + %"--]] 
L["Units at or above this health percent are faded."] = "Юниты с уровнем здоровья на этой отметке или выше становятся полупрозрачными."
--[[Translation missing --]]
--[[ L["Units Per Column"] = "Units Per Column"--]] 
L["Units Per Row"] = "Юнитов в ряду"
L["Unknown"] = "Неизвестно"
L["Unknown error"] = "Неизвестная ошибка"
--[[Translation missing --]]
--[[ L["unknown error"] = "unknown error"--]] 
--[[Translation missing --]]
--[[ L["unknown ID"] = "unknown ID"--]] 
--[[Translation missing --]]
--[[ L["Unknown Item"] = "Unknown Item"--]] 
--[[Translation missing --]]
--[[ L["Unknown Spell"] = "Unknown Spell"--]] 
L["Unlock"] = "Разблок."
L["Unlock Frames"] = "Разблокировать фреймы"
--[[Translation missing --]]
--[[ L["Unlock this layout's frames to drag them. Changes save to this layout."] = "Unlock this layout's frames to drag them. Changes save to this layout."--]] 
--[[Translation missing --]]
--[[ L["Unlock to Move"] = "Unlock to Move"--]] 
L["Unnamed"] = "Без названия"
--[[Translation missing --]]
--[[ L["Unsupported Game Version"] = "Unsupported Game Version"--]] 
L["Up"] = "Вверх"
--[[Translation missing --]]
--[[ L["Updated %d macro(s)."] = "Updated %d macro(s)."--]] 
--[[Translation missing --]]
--[[ L["Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."] = "Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."--]] 
--[[Translation missing --]]
--[[ L["Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"] = "Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"--]] 
--[[Translation missing --]]
--[[ L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"--]] 
--[[Translation missing --]]
--[[ L["Use "] = "Use "--]] 
L["Use"] = "Использовать"
L["USE"] = "ИСПОЛЬЗОВАТЬ"
L["Use %s"] = "Использовать %s"
--[[Translation missing --]]
--[[ L["Use %s nicknames"] = "Use %s nicknames"--]] 
--[[Translation missing --]]
--[[ L["Use /df debug overrides for the full list — active layout, or Edit one to inspect it."] = "Use /df debug overrides for the full list — active layout, or Edit one to inspect it."--]] 
L["Use /df overrides for full details in chat"] = "Используйте /df overrides для подробностей в чате"
--[[Translation missing --]]
--[[ L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "Use /df overrides for the full list — active layout, or Edit one to inspect it."--]] 
L["Use Class Color"] = "Цвет класса"
L["Use Current (%s)"] = "Текущий (%s)"
L["Use Current Value"] = "Текущее значение"
L["Use Custom Colors"] = "Свои цвета"
L["Use Custom Pip Color"] = "Свой цвет делений"
L["Use DandersFrames"] = "Использовать DandersFrames"
L["Use DF Color Picker"] = "Использовать выбор цвета DF"
L["Use DF Color Picker for All Addons"] = "Выбор цвета DF для всех аддонов"
--[[Translation missing --]]
--[[ L["Use Existing"] = "Use Existing"--]] 
L["Use FrameSort Addon"] = "Использовать аддон FrameSort"
L["Use Group-Based Layout"] = "Раскладка по группам"
--[[Translation missing --]]
--[[ L["Use In-Combat Fade In Instances"] = "Use In-Combat Fade In Instances"--]] 
L["Use recommended defaults"] = "Использовать настройки по умолчанию"
L["Use Role Color"] = "Используйте цвет роли"
L["Use Seconds Instead of Percent"] = "Секунды вместо процентов"
--[[Translation missing --]]
--[[ L["Use the + button above to add your first element."] = "Use the + button above to add your first element."--]] 
--[[Translation missing --]]
--[[ L["Used by: %s"] = "Used by: %s"--]] 
L["Uses a single border per frame. Highest priority wins."] = "Использует одну рамку на фрейм. Приоритет у высшей по рангу."
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "Отслеживает применение заклинаний, которые WoW помечает как скрытые. Учитывает только ваши заклинания."
L["Uses party frame settings/position"] = "Использовать настройки/положение группы"
L["Using highest duration trigger"] = "По самому длинному триггеру"
L["Using lowest duration trigger"] = "По самому короткому триггеру"
L["Using spec default"] = "По умолчанию для специализации"
--[[Translation missing --]]
--[[ L["Utility"] = "Utility"--]] 
--[[Translation missing --]]
--[[ L["v%s loaded. %s/df%s for settings, %s/df help%s for commands."] = "v%s loaded. %s/df%s for settings, %s/df help%s for commands."--]] 
L["v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."] = "v%s загружена. Введите %s/df%s для настроек или %s/df resetgui%s, если окно за пределами экрана."
L["Valid range"] = "Допустимый диапазон"
L["Value:"] = "Значение:"
L["Vehicle"] = "Транспорт"
L["Vehicle Icon"] = "Иконка транспорта"
L["Vertical"] = "Вертикально"
L["Vertical Spacing"] = "Отступ по вертикали"
L["View Imported Macro"] = "Просмотреть импортированный макрос"
L["Visibility"] = "Видимость"
L["Volume"] = "Громкость"
--[[Translation missing --]]
--[[ L["Waiting for this player to accept the resurrection."] = "Waiting for this player to accept the resurrection."--]] 
L["Warlock"] = "Чернокнижник"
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
L["Warnings + Errors"] = "Предупреждения + Ошибки"
L["Warrior"] = "Воин"
--[[Translation missing --]]
--[[ L["Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."] = "Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."--]] 
L["Weight"] = "Толщина"
--[[Translation missing --]]
--[[ L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=]--]] 
L["What should '%s' do with this setting?"] = "Что '%s' должен сделать с этой настройкой?"
--[[Translation missing --]]
--[[ L["What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."] = "What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."--]] 
--[[Translation missing --]]
--[[ L["What to Export"] = "What to Export"--]] 
--[[Translation missing --]]
--[[ L["What to Import"] = "What to Import"--]] 
L["When \"%s\" selected:"] = "При выборе \"%s\":"
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "Когда автоопределение ВЫКЛ, выберите баффы рейда для отслеживания вручную."
L["When disabled: Click spell to open Binding Editor."] = "Когда выключено: нажмите на заклинание, чтобы открыть редактор назначений."
L["When enabled, a new profile will be automatically"] = "Когда включено, новый профиль будет автоматически"
L["When enabled, all pips use a single custom color instead of the class-specific default."] = "Когда включено, все деления используют один выбранный цвет вместо стандартного цвета класса."
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "Когда включено, все иконки ролей отображаются вне боя. Фильтры ниже применяются только в бою."
--[[Translation missing --]]
--[[ L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."--]] 
L["When enabled, click-casting bindings will be"] = "Когда включено, назначения для клик-каста будут"
--[[Translation missing --]]
--[[ L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."--]] 
--[[Translation missing --]]
--[[ L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."--]] 
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "Когда включено, Masque меняет облик иконок аур и рамок. Настройки рамок DF будут отключены."
L["When enabled, shows incoming heals even if they would overheal."] = "Когда включено, отображает входящее исцеление, даже если оно избыточно (оверхил)."
L["When enabled, the group you are in will always be displayed first."] = "Когда включено, ваша группа всегда будет отображаться первой."
L["When enabled: Click spell, press key to bind instantly."] = "Когда включено: нажмите на заклинание, затем на клавишу для мгновенного назначения."
--[[Translation missing --]]
--[[ L["when switching to this spec"] = "when switching to this spec"--]] 
--[[Translation missing --]]
--[[ L["When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."] = "When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."--]] 
--[[Translation missing --]]
--[[ L["When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."] = "When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."--]] 
--[[Translation missing --]]
--[[ L["When using any spell binding on a dead target,"] = "When using any spell binding on a dead target,"--]] 
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "При входе в соответствующий контент настройки раскладки применяются поверх глобальных. Если совпадений нет, используются стандартные глобальные настройки."
--[[Translation missing --]]
--[[ L["Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."] = "Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."--]] 
--[[Translation missing --]]
--[[ L["Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."] = "Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."--]] 
--[[Translation missing --]]
--[[ L["Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."] = "Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."--]] 
--[[Translation missing --]]
--[[ L["Where this applies"] = "Where this applies"--]] 
--[[Translation missing --]]
--[[ L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."--]] 
L["Which aura data source would you like to use?"] = " какой источник данных аур вы хотите использовать?"
--[[Translation missing --]]
--[[ L["Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."] = "Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."--]] 
--[[Translation missing --]]
--[[ L["Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."] = "Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."--]] 
--[[Translation missing --]]
--[[ L["Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."] = "Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."--]] 
--[[Translation missing --]]
--[[ L["Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."] = "Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."--]] 
--[[Translation missing --]]
--[[ L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "Which incoming heals the bar shows: all sources, only yours, or only from others."--]] 
--[[Translation missing --]]
--[[ L["Which part of the element the text is pinned to. Offset X and Y then nudge it from there."] = "Which part of the element the text is pinned to. Offset X and Y then nudge it from there."--]] 
--[[Translation missing --]]
--[[ L["Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."] = "Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."--]] 
--[[Translation missing --]]
--[[ L["Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."] = "Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."--]] 
L["While editing, each setting shows its override status:"] = "Во время редактирования каждая настройка показывает свой статус перекрытия:"
--[[Translation missing --]]
--[[ L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."--]] 
--[[Translation missing --]]
--[[ L["White"] = "White"--]] 
L["Whitelist buffs take priority for the expiring indicator."] = "Баффы из белого списка имеют приоритет для индикатора истечения времени."
L["WHITELISTED"] = "В БЕЛОМ СПИСКЕ"
L["Whole Alpha Pulse"] = "Пульсация прозрачности всего фрейма"
L["Width"] = "Ширина"
L["Width / Length"] = "Ширина / Длина"
L["Will auto-create on switch"] = "Будет создано автоматически при переключении"
L["Will replace existing Mythic layout"] = "Заменит существующую раскладку для эпохального режима"
--[[Translation missing --]]
--[[ L["Wipe"] = "Wipe"--]] 
L["Wizard"] = "Мастер настройки"
L["Wizard '%s' saved!"] = "Мастер '%s' сохранен!"
L["Wizard Builder"] = "Конструктор мастера"
L["Wizard Details"] = "Детали мастера"
L["Wizard Name:"] = "Название мастера:"
L["Works when hovering frames. Action bars work when not hovering."] = "Работает при наведении на фреймы. Панели команд работают, когда курсор не наведен на фрейм."
L["World bosses, outdoor raids (1-40)"] = "Мировые боссы, рейды в открытом мире (1-40)"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = [=[Хотите ли вы оставить стандартные иконки баффов вместе с
Aura Designer или позволить ему полностью заменить их?]=]
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = [=[Хотите ли вы оставить стандартные иконки баффов вместе с
Aura Designer или позволить ему полностью заменить их?]=]
L["Would you like to set up your aura filters?"] = "Хотите настроить фильтры аур?"
--[[Translation missing --]]
--[[ L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."--]] 
--[[Translation missing --]]
--[[ L["Wrap"] = "Wrap"--]] 
--[[Translation missing --]]
--[[ L["Wrap Spacing"] = "Wrap Spacing"--]] 
L["X Color"] = "Цвет X"
L["X Mark"] = "Метка X"
L["X Position"] = "Позиция X"
L["X Size"] = "Размер X"
L["Y Position"] = "Позиция Y"
--[[Translation missing --]]
--[[ L["Yellow"] = "Yellow"--]] 
L["Yellow=high, Orange=highest, Red=tanking."] = "Желтый = высокая, Оранжевый = высшая, Красный = танкование."
L["Yes"] = "Да"
L["Yes, set it up"] = "Да, настроить"
--[[Translation missing --]]
--[[ L["You already have a filter with that name. Name the imported filter:"] = "You already have a filter with that name. Name the imported filter:"--]] 
--[[Translation missing --]]
--[[ L["You already have a filter with these spells: \"%s\". Import a separate copy anyway?"] = "You already have a filter with these spells: \"%s\". Import a separate copy anyway?"--]] 
L["You are not in a guild."] = "Вы не состоите в гильдии."
--[[Translation missing --]]
--[[ L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."] = "You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."--]] 
--[[Translation missing --]]
--[[ L["You can re-enable this warning by typing: /df debug cc resetconflict"] = "You can re-enable this warning by typing: /df debug cc resetconflict"--]] 
--[[Translation missing --]]
--[[ L["Your bindings were copied to this new profile. You can customize it in the Profiles tab."] = "Your bindings were copied to this new profile. You can customize it in the Profiles tab."--]] 
--[[Translation missing --]]
--[[ L["Your nickname (broadcast)"] = "Your nickname (broadcast)"--]] 
L["YOUR PROFILES"] = "Ваши профили"
--[[Translation missing --]]
--[[ L["Your UI Scale is already pixel-perfect for this resolution."] = "Your UI Scale is already pixel-perfect for this resolution."--]] 
L["Z to A"] = "От Я до А"
L["Zoom Icon"] = "Значок масштабирования"

