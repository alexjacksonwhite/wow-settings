-- Populate DF_AllLocales["zhCN"] so Core.lua's ADDON_LOADED handler
-- can apply this locale's translations as an overlay if the user's
-- languageOverride selects it. No AceLocale interaction here — the
-- overlay step happens once the SavedVariable is actually populated,
-- which is only guaranteed at ADDON_LOADED time (not file-scope).
DF_AllLocales = DF_AllLocales or {}
DF_AllLocales.zhCN = {}
local L = DF_AllLocales.zhCN
L["    Show Frame Glow"] = "    显示框体发光"
L["    Show ZZZ Icon"] = "    显示 ZZZ 图标"
L["— (shared across specs)"] = "— (跨专精共享)"
L["— click to edit"] = "— 点击编辑"
L[" filter"] = " 个筛选器"
L[" filters"] = " 个筛选器"
L[" indicator"] = "指示器"
L[" indicators"] = "指示器"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ 注意: 点击穿透的图标不会显示鼠标提示"
L["' profile."] = "' 配置。"
L[" then "] = " 然后 "
L["\"%s\" will be overwritten."] = [=["%s" 将被覆盖。
]=]
L["%"] = "%"
L["%d - %d players"] = "%d - %d 个玩家"
--[[Translation missing --]]
--[[ L["%d bindings"] = "%d bindings"--]] 
L["%d binds"] = "%d 个绑定"
L["%d blacklisted"] = "已拉黑 %d 个"
--[[Translation missing --]]
--[[ L["%d changed from default"] = "%d changed from default"--]] 
--[[Translation missing --]]
--[[ L["%d custom"] = "%d custom"--]] 
L["%d filters"] = "%d 个筛选器"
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
L["%d of %d IDs"] = "%d / %d 个 ID"
--[[Translation missing --]]
--[[ L["%d of %d on"] = "%d of %d on"--]] 
--[[Translation missing --]]
--[[ L["%d of %d parts linked"] = "%d of %d parts linked"--]] 
--[[Translation missing --]]
--[[ L["%d of %d spells"] = "%d of %d spells"--]] 
L["%d of %d tracked"] = "已追踪 %d / %d"
L["%d overridden"] = "已覆盖 %d 项"
L["%d override"] = "%d 个覆盖"
L["%d overrides"] = "%d 个覆盖"
L["%d players"] = "%d 个玩家"
L["%d received"] = "已收到 %d 个"
L["%d rules"] = "%d 条规则"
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
L["%d spells"] = "%d 个法术"
--[[Translation missing --]]
--[[ L["%d spells, from your Triggers"] = "%d spells, from your Triggers"--]] 
--[[Translation missing --]]
--[[ L["%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."] = "%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."--]] 
L["%d%% and above"] = "%d%% 及以上"
L["%d-%d players"] = "%d - %d 个玩家"
L["%d-%d%%"] = "%d-%d%%"
L["%d-%ds"] = "%d-%d 秒"
L["%ds and above"] = "%d 秒及以上"
--[[Translation missing --]]
--[[ L["%s - %s half"] = "%s - %s half"--]] 
--[[Translation missing --]]
--[[ L["%s - %s quarter"] = "%s - %s quarter"--]] 
--[[Translation missing --]]
--[[ L["%s - Full ring"] = "%s - Full ring"--]] 
L["%s - Position"] = "%s - 位置"
L["%s (%s only)"] = "%s（仅 %s）"
L["%s (%s)"] = "%s (%s)"
L["%s (Copy)"] = "%s （副本）"
L["%s (currently %s)"] = "%s (当前 %s)"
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

Editing a filter changes it everywhere it is used.]=] ] = [=[%s 是光环的列表。你在此页面中构建它们，随后每个显示项会在自己的页面上选取需要用到的:

%s
%s
%s — 位于筛选器组内

%s 的运作方式不同: 这些类别是暴雪固定设定的，你需要在减益进度条页面中选取它们。光环设计器减益组也使用相同的类别。

编辑筛选器会在其被使用的所有位置同步生效。]=]
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s 是光环的列表。你在此页面中构建它们，随后每个显示项会在自己的页面上选取需要用到的:

%s
%s
%s — 位于筛选器组内

%s 的运作方式不同: 这些类别是暴雪固定设定的，你需要在减益进度条页面中选取它们。光环设计器减益组也使用相同的类别。

编辑筛选器会在其被使用的所有位置同步生效。]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "检测到 %s 。你想使用哪个点击施法插件？"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "检测到 %s 。你想使用哪个点击施法插件？"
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
L["%s or %s"] = "%s 或 %s"
--[[Translation missing --]]
--[[ L["%s reset to defaults in profile %s."] = "%s reset to defaults in profile %s."--]] 
L["%s settings reset to defaults."] = "%s 设置重置为默认值。"
--[[Translation missing --]]
--[[ L["%s shown"] = "%s shown"--]] 
--[[Translation missing --]]
--[[ L["%s style: %s"] = "%s style: %s"--]] 
--[[Translation missing --]]
--[[ L["%s: %s position"] = "%s: %s position"--]] 
--[[Translation missing --]]
--[[ L["%s: %s size & style"] = "%s: %s size & style"--]] 
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%s全局：80%s %s——设置与全局一致，未覆盖保存%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%s已修改%s %s——设置与全局设置不同。点击%s %s重置%s %s以恢复。%s"
--[[Translation missing --]]
--[[ L["%s's settings for every linked part are copied to %s now."] = "%s's settings for every linked part are copied to %s now."--]] 
L["(%d found)"] = "(找到 %d 个)"
L["(click header to edit)"] = "(点击标题以编辑)"
L["(Empty)"] = "(空)"
L["(Global: %s)"] = "(全局: %s)"
L["(missing)"] = "(缺失)"
L["(none)"] = "(无)"
L["(offline)"] = "(离线)"
L["(skipped)"] = "(跳过)"
L["..."] = "..."
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=['？

这将复制你当前的设置，然后在此基础上应用所选的导入类别。]=]
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=['？

这将复制你当前的设置，然后在此基础上应用所选的导入类别。]=]
L["[Char]"] = "[角色]"
L["[Cus]"] = "[自定义]"
L["[Gen]"] = "[通用]"
L["[Linked]"] = "[已链接]"
L["[Override]"] = "[覆盖]"
L["[Party]"] = "[小队]"
L["[Raid]"] = "[团队]"
L["[Unassigned]"] = "[未分配]"
L["+ Add"] = "+ 添加"
L["+ Add aura"] = "+ 添加光环"
L["+ Add Indicator"] = "+ 添加指示器"
L["+ Add Layout"] = "+ 添加布局"
L["+ Add Option"] = "+添加选项"
L["+ Add Step"] = "+ 添加步骤"
L["+ Add Trigger"] = "+添加触发器"
L["+ Create Group"] = "+ 创建组"
L["+ Drop Item"] = "+ 拖放物品"
L["+ Import Filter"] = "+ 导入筛选器"
L["+ New"] = "+ 新建"
L["+ New Buff Filter"] = "+ 新建增益筛选器"
L["+ New Wizard"] = "+ 新建向导"
L["+%d triggers"] = "+%d 个触发器"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = [=[• 难以看清某些增益或减益效果？
• 此向导可帮助你选择合适的光环设置]=]
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = [=[• 难以看清某些增益或减益效果？
• 此向导可帮助你选择合适的光环设置]=]
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• 名字文本
• 生命值文本
• 状态文本 (死亡/离线)
• 增益层数与持续时间
• 减益层数与持续时间
• 宠物框体文本
• 目标法术持续时间
• 防御图标持续时间
• 状态图标文本 (复活、召唤等)
• 分组标签 (团队)]=]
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
• Pinned Frames]=] ] = [=[• 名字文本
• 生命值文本
• 状态文本 (死亡/离线)
• 增益层数与持续时间
• 减益层数与持续时间
• 宠物框体文本
• 指向性法术持续时间
• 防御图标持续时间
• 状态图标文本 (复活、召唤等)
• 组标签 (团队)
• 指向性列表
• 个人指向性法术
• 光环设计器指示器
• 已固定框体]=]
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• 名字文本
• 生命值文本
• 状态文本 (死亡/离线)
• 增益层数与持续时间
• 减益层数与持续时间
• 宠物框体文本
• 目标法术持续时间
• 防御图标持续时间
• 状态图标文本 (复活、召唤等)
• 分组标签 (团队)]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• 推荐默认设置适合大多数玩家 
• 手动模式可让你微调每一个筛选选项]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• 推荐默认设置适合大多数玩家 
• 手动模式可让你微调每一个筛选选项]=]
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
• Pinned Frames]=] ] = [=[• 文本设计器 (名字、生命值、状态与自定义文本)
• 增益层数与持续时间
• 减益层数与持续时间
• 宠物框体文本
• 指向性法术持续时间
• 防御图标持续时间
• 所有图标文本 (复活、召唤等)
• 组标签 (团队)
• 指向性列表
• 个人指向性法术
• 光环设计器指示器
• 已固定框体]=]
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
• Pinned Frames]=] ] = [=[• 文本设计器 (名字、生命值、状态与自定义文本)
• 增益层数与持续时间
• 减益层数与持续时间
• 宠物框体文本
• 指向性法术持续时间
• 防御图标持续时间
• 所有图标文本 (复活、召唤等)
• 组标签 (团队)
• 指向性列表
• 个人指向性法术
• 光环设计器指示器
• 已固定框体]=]
L["0=Auto, Higher=On top of more elements"] = "0=自动, 数值越高=覆盖更多元素"
L["1"] = "1"
L["1 = High"] = "1 = 高"
L["1 filter"] = "1 个筛选器"
L["1 received"] = "已收到 1 个"
L["1 rule"] = "1 条规则"
L["1. Open ElvUI config with %s/ec%s"] = "1. 使用 %s/ec%s 打开 ElvUI 配置"
L["10 = Low"] = "10 = 低"
L["12.1 AuraContainer factory (build, filters, capability gate)"] = "12.1 光环容器工厂 (构建、筛选器、能力门控)"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. 前往 %s单位框体%s（左侧边栏）"
L["20 (Fixed)"] = "20 (固定)"
L["20 players (fixed)"] = "20 名玩家 (固定)"
L["25 icons from Google Material Symbols (Apache 2.0)"] = "来自 Google Material Symbols 的 25 个图标 (Apache 2.0)"
--[[Translation missing --]]
--[[ L["2D Portrait"] = "2D Portrait"--]] 
L["3. Click %sGeneral%s at the top"] = "3. 点击顶部的 %s一般%s"
--[[Translation missing --]]
--[[ L["3D Model"] = "3D Model"--]] 
--[[Translation missing --]]
--[[ L["3D Portrait"] = "3D Portrait"--]] 
--[[Translation missing --]]
--[[ L["3D Rotation"] = "3D Rotation"--]] 
--[[Translation missing --]]
--[[ L["3D Zoom"] = "3D Zoom"--]] 
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. 向下滚动至 %s禁用暴雪框体%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. 在 %s分组单位%s 下，取消勾选 %s小队%s 和 %s团队%s"
L["6. Click the reload button when prompted"] = "6. 出现提示时点击重新加载按钮"
L["A bar that drains as it expires"] = "随着到期而消退的进度条"
L["A condition group is empty and is being ignored."] = "某个条件组为空，已被忽略。"
--[[Translation missing --]]
--[[ L["a debuff shows if it fits any ticked Show row."] = "a debuff shows if it fits any ticked Show row."--]] 
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[有几点需要了解:

- 仅限小队 — 不支持团队框体。

- 如果两名成员的职业、职责、种族和性别均相同，将无法区分，也不会显示图标 (系统会以名字形式提示你)。

- 该功能依赖暴雪官方未支持的游戏行为。暴雪可能随时更改这一行为 — 一旦发生，此功能将直接失效且无法修复。此功能能否持续可用没有保证。]=]
--[[Translation missing --]]
--[[ L["A filter cannot drive this effect."] = "A filter cannot drive this effect."--]] 
--[[Translation missing --]]
--[[ L["A frame links to one other frame, so this replaces their current links."] = "A frame links to one other frame, so this replaces their current links."--]] 
L["A layout with this name already exists in %s"] = "%s 中已存在同名布局"
L["A newer version is available (%s). Get it on CurseForge."] = "有新版本可用（%s）。请在 CurseForge 获取。"
L["A page in this category has an overridden setting."] = "此类别中的某个页面存在被覆盖的设置。"
--[[Translation missing --]]
--[[ L["A page in this category has settings the layout changes."] = "A page in this category has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."] = "A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."--]] 
L["a placed indicator to remove it from the frame"] = "预览框体中的某个指示器可从框体中移除"
L["a placed indicator to reposition it on the frame"] = "预览框体中的某个指示器可重新摆放位置"
--[[Translation missing --]]
--[[ L["A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."] = "A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."--]] 
L["A profile with this name already exists"] = "同名配置已存在"
L["A resurrection is being cast on this player."] = "有一个复活法术正在对该玩家施放。"
--[[Translation missing --]]
--[[ L["A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."] = "A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."--]] 
--[[Translation missing --]]
--[[ L["A ring holds at most %d bars."] = "A ring holds at most %d bars."--]] 
L["A row of icons that arranges itself as auras come and go."] = "一排随光环出现和消失而自动排列的图标。"
L["A short guide to filters and the displays that use them."] = "关于筛选器及使用它们的显示项的简要指南。"
L["A small coloured square"] = "一个彩色小方块"
L["A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."] = "图标转角处的小标记。相比改变颜色，它在图标缩小时仍能保持清晰可辨，且不会与驱散边框冲突。"
L["A to Z"] = "A 到 Z"
--[[Translation missing --]]
--[[ L["A UI reload is needed"] = "A UI reload is needed"--]] 
L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = [=[由于魔兽世界 API 的变更，插件无法再检测敌人的法术目标针对的是哪一位队伍或团队的成员。因此，团队框体下的目标法术功能已无法使用并已被禁用。

而个人目标法术功能仍然有效，仍会提醒有法术正对你施放。]=]
L["Abbreviate"] = "缩写"
L["Abbreviate (K/M)"] = "缩写 (千/百万)"
L["Above Health Bar"] = "生命条上方"
L["Above Owner"] = "主人上方"
L["Above Party"] = "小队上方"
L["Above Raid"] = "团队上方"
L["Absorb Amount"] = "吸收量"
L["Absorb Shield"] = "吸收护盾"
L["Absorbs"] = "吸收"
L["Accept from"] = "接受来源"
L["Accepted Text"] = "已接受文本"
L["Actions"] = "动作"
L["active"] = "启用"
L["Active"] = "生效中"
L["Active Bindings"] = "当前绑定"
L["Active Bindings (%d)"] = "当前绑定 (%d)"
L["ACTIVE INDICATORS"] = "活跃的指示器"
L["Active:"] = "生效:"
L["Actually, disable it"] = "算了，禁用它"
L["Add"] = "增加"
L["Add #showtooltip"] = "添加 #showtooltip"
L["Add /stopcasting"] = "添加 /stopcasting"
L["ADD A DEBUFF GROUP"] = "添加减益组"
L["ADD A LAYOUT GROUP"] = "添加布局组"
L["Add a nickname"] = "添加一个昵称"
L["ADD AN INDICATOR"] = "添加指示器"
L["Add aura"] = "添加光环"
--[[Translation missing --]]
--[[ L["Add Bar"] = "Add Bar"--]] 
L["Add Color Stop"] = "添加颜色节点"
L["Add Filter"] = "添加筛选器"
L["Add from"] = "添加自"
--[[Translation missing --]]
--[[ L["Add from a Filter"] = "Add from a Filter"--]] 
--[[Translation missing --]]
--[[ L["Add from a Spell"] = "Add from a Spell"--]] 
L["Add from Database"] = "从数据库添加"
L["Add from:"] = "添加自："
L["Add Group"] = "添加组"
--[[Translation missing --]]
--[[ L["Add Indicator"] = "Add Indicator"--]] 
L["Add Item"] = "添加项目"
L["Add Layout"] = "添加布局"
L["Add New Binding"] = "添加新绑定"
L["Add Nickname"] = "添加昵称"
L["Add Offline Player"] = "添加离线玩家"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[可从名单加入玩家
或使用下方快速添加按钮]=]
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[可从名单加入玩家
或使用下方快速添加按钮]=]
--[[Translation missing --]]
--[[ L["Add players here to watch only them."] = "Add players here to watch only them."--]] 
--[[Translation missing --]]
--[[ L["Add Ring"] = "Add Ring"--]] 
L["Add Text Element"] = "添加文本元素"
--[[Translation missing --]]
--[[ L["Add to my frames"] = "Add to my frames"--]] 
L["Add Trigger"] = "添加触发器"
L["Added"] = "已添加"
L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."] = "已添加 #%d 作为未知法术 ID — 若该 ID 有效，名称和图标将会显示。"
L["Added %s."] = "已添加 %s。"
--[[Translation missing --]]
--[[ L["Additional Filters"] = "Additional Filters"--]] 
L["Additive (ADD)"] = "叠加 (ADD)"
L["Addon Language"] = "插件语言"
L["Addon nicknames conflict"] = "插件昵称冲突"
L["Adjust For Frame Border"] = "根据框体边框调整"
L["ADVANCED"] = "高级"
L["Advanced"] = "高级"
--[[Translation missing --]]
--[[ L["Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."] = "Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."--]] 
L["Affected Elements"] = "受影响的元素"
L["AFK"] = "暂离"
L["AFK Icon"] = "暂离图标"
L["Aggro"] = "仇恨"
L["AGGRO"] = "仇恨"
L["Aggro Flag"] = "仇恨标记"
L["Aggro Highlight"] = "仇恨高亮"
L["Aggro Settings"] = "仇恨设置"
L["Alert Below (%)"] = "低于此百分比时警报 (%)"
L["Alert Below (seconds)"] = "低于此秒数时警报 (秒)"
L["Alert if anyone is missing the buff"] = "当有玩家缺失该增益时警告"
L["Alert only if nobody has the buff"] = "当所有玩家未拥有该增益时警告"
L["Alert Text"] = "警报文本"
L["Alert When Expiring"] = "当即将过期时警告"
L["Alignment"] = "对齐方式"
L["All"] = "所有"
L["All %s movers are turned off under DandersFrames in /mover config."] = "所有 %s 的移动器均已在 DandersFrames 的 /mover 配置中关闭。"
L["ALL (AND)"] = "全部 (AND)"
--[[Translation missing --]]
--[[ L["All Addons"] = "All Addons"--]] 
--[[Translation missing --]]
--[[ L["All bindings, custom macros and saved consumables in the profile, and its options"] = "All bindings, custom macros and saved consumables in the profile, and its options"--]] 
L["All buffs"] = "所有增益"
L["All Buffs"] = "所有增益"
L["All Categories"] = "所有类别"
L["All Classes"] = "所有职业"
--[[Translation missing --]]
--[[ L["All Content"] = "All Content"--]] 
L["All Debuffs"] = "所有减益"
L["All Dispellable"] = "所有可驱散的"
L["All Frames"] = "所有框体"
L["All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."] = "“所有框体”会在鼠标悬停于其中任意一个框体上时同时提升整组框体的显示层级，使整个队伍保持清晰可读并可点击。"
--[[Translation missing --]]
--[[ L["All good. Nothing needs your attention."] = "All good. Nothing needs your attention."--]] 
L["All Incoming"] = "所有传入"
L["All macros already imported."] = "所有宏均已导入。"
L["All nicknames"] = "所有昵称"
--[[Translation missing --]]
--[[ L["All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"] = "All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"--]] 
L["All players in a unified grid. Sorting applies raid-wide."] = "所有玩家在统一网格中。排序应用于整个团队。"
--[[Translation missing --]]
--[[ L["All Spells"] = "All Spells"--]] 
L["ALL triggers must be active"] = "所有触发器都必须处于激活状态"
--[[Translation missing --]]
--[[ L["All unit frame settings and positions, including the Unit Frames Settings page"] = "All unit frame settings and positions, including the Unit Frames Settings page"--]] 
L["Alpha"] = "透明度"
L["Alphabetical"] = "字母顺序"
L["Alphabetical (within class/role)"] = "按字母排序 (职业/职责内)"
L["Already added."] = "已添加。"
--[[Translation missing --]]
--[[ L["Already added. Remove it from the list below to change it."] = "Already added. Remove it from the list below to change it."--]] 
L["Already in this filter."] = "已在此筛选器中。"
L["Already tracked in Any Buff."] = "已在“任意增益”中追踪。"
L["Already tracked in My Buffs."] = "已在“我的增益”中追踪。"
--[[Translation missing --]]
--[[ L["Also checked with auto-detect on, for the buffs your class can cast."] = "Also checked with auto-detect on, for the buffs your class can cast."--]] 
L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "点击施法此单位时也将其设为你的目标。此设置会覆盖全局的“点击施法时的目标单位”设置。"
L["Also used by: %s"] = "同时被使用于: %s"
L["Always"] = "始终生效"
L["Always First"] = "始终第一"
L["Always Green"] = "始终绿色"
L["Always Last"] = "始终最后"
--[[Translation missing --]]
--[[ L["Always separate"] = "Always separate"--]] 
L["Ambience"] = "环境音"
L["An icon, square or bar, wherever you put it"] = "无论放在何处的图标、方块或进度条"
L["an indicator on the frame to expand its settings"] = "预览框体中的某个指示器展开对应设置"
L["Anchor"] = "锚点"
L["Anchor Point"] = "锚点位置"
L["Anchor Position"] = "锚点坐标"
L["Anchor To"] = "锚定到"
L["Anchor To Frames"] = "锚定至框体"
L["Anchor To Party Frames"] = "锚定至小队框体"
L["Anchor To Raid Frames"] = "锚定至团队框体"
L["AND"] = "且"
L["and"] = "和"
L["Angle  <name>"] = "尖括号  <名字>"
--[[Translation missing --]]
--[[ L["Animate"] = "Animate"--]] 
L["Animate Health"] = "生命值动画"
L["Animate Targeted List"] = "目标列表动画"
L["Animated Border"] = "动画边框"
--[[Translation missing --]]
--[[ L["Animation Blend Mode"] = "Animation Blend Mode"--]] 
L["Animation Color"] = "动画颜色"
L["Animation Colour"] = "动画颜色"
L["Animation Frequency"] = "动画频率"
L["Animation Inset"] = "动画内缩"
L["Animation Length"] = "动画长度"
L["Animation Offset X"] = "动画偏移 X"
L["Animation Offset Y"] = "动画偏移 Y"
L["Animation Particles"] = "动画粒子"
L["Animation Scale"] = "动画缩放"
L["Animation Thickness"] = "动画粗细"
L["Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."] = "动画按每个边框单独运行，在较大规模的团队中可能影响帧率。请仅在高优先级警报上谨慎使用。"
--[[Translation missing --]]
--[[ L["Another effect"] = "Another effect"--]] 
--[[Translation missing --]]
--[[ L["Any"] = "Any"--]] 
L["ANY (OR)"] = "任意 (OR)"
L["Any Buff"] = "任意增益"
L["Any buff in the spell database, from any caster — including your own."] = "法术数据库中的任意增益，来自任意施法者 — 包括你自己。"
L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "任何可被驱散的减益，无论你自己是否能够驱散它。"
--[[Translation missing --]]
--[[ L["any debuff with a dispel type."] = "any debuff with a dispel type."--]] 
L["Any Dispel Type"] = "任意驱散类型"
--[[Translation missing --]]
--[[ L["Any look, driven by one spell"] = "Any look, driven by one spell"--]] 
L["Any Target"] = "任意目标"
L["ANY trigger activates the effect"] = "任意一个触发器激活即可生效"
L["Appearance"] = "外观"
L["Apply"] = "应用"
L["Apply to"] = "应用于"
L["Apply to All"] = "应用到全部"
L["Apply to Frames:"] = "应用到框体:"
L["Arcane Intellect (Mage)"] = "奥术智慧 (法师)"
L["are independent of Aura Filters."] = "独立于光环筛选器。"
L["are secret-tracked"] = "被秘密追踪"
L["Are you sure?"] = "你确定吗?"
L["Arena"] = "竞技场"
L["Arena header will show using raid1-5 unit IDs"] = "竞技场头部将使用 raid1-5 单位 ID 显示"
L["Arena mode %sDISABLED%s"] = "竞技场模式 %s已禁用%s"
L["Arena mode %sENABLED%s for testing"] = "竞技场模式已 %s启用%s 用于测试"
L["Arrange Groups In"] = "分组排列方式"
L["Arrange In"] = "排列方式"
L["Arrange Players In"] = "玩家排列方式"
--[[Translation missing --]]
--[[ L["Arrangement"] = "Arrangement"--]] 
L["Assist"] = "协助"
L["Assist Text"] = "协助文本"
L["Asterisk  name*"] = "星号  名字*"
L["At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."] = "至少必须保留一个已勾选的法术 ID。取消勾选该法术本身即可停止追踪它。"
--[[Translation missing --]]
--[[ L["At most %d rings."] = "At most %d rings."--]] 
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "将控件附加到容器、第一个可见单位或最后一个可见单位。"
L["Attach To"] = "附着到"
--[[Translation missing --]]
--[[ L["Attached"] = "Attached"--]] 
--[[Translation missing --]]
--[[ L["Attached (into health)"] = "Attached (into health)"--]] 
--[[Translation missing --]]
--[[ L["Attached (overflows)"] = "Attached (overflows)"--]] 
--[[Translation missing --]]
--[[ L["Attached (wraps back)"] = "Attached (wraps back)"--]] 
L["Attached + Overflow"] = "附着 + 溢出"
L["Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."] = "“附加”会将每个宠物放置在其主人框体旁边，方便一起查看。“独立宠物组”则将所有宠物集中到一个可自由放置的区块中。本页面其余内容将根据你的选择而变化。"
L["Attached to Health"] = "附着于生命值"
L["Attached to Owner"] = "附着于主人"
L["Attack Ping"] = "攻击信号"
L["Aura Blacklist"] = "光环黑名单"
L["Aura Blacklist reset to defaults."] = "光环黑名单已重置为默认值。"
--[[Translation missing --]]
--[[ L["Aura Colors"] = "Aura Colors"--]] 
L["Aura Data Source"] = "光环数据源"
L["Aura Designer"] = "光环设计器"
L["Aura Designer (incl. sounds)"] = "光环设计器 (含音效)"
L["Aura Designer Alpha"] = "光环设计器透明度"
L["Aura Designer filter groups and effects can use any of these filters."] = "光环设计器筛选器组和效果可以使用以上任意一种筛选器。"
L["Aura Designer is active alongside Buffs."] = "光环设计器与增益同时启用"
L["Aura Designer is disabled"] = "光环设计器已禁用"
L["Aura Designer Preset"] = "光环设计器预设"
--[[Translation missing --]]
--[[ L["Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."] = "Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."--]] 
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[光环编辑器支持治疗专精与增辉唤魔师。

您可通过上方下拉菜单手动选择专精，以预先配置指示器。]=]
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[光环编辑器支持治疗专精与增辉唤魔师。

您可通过上方下拉菜单手动选择专精，以预先配置指示器。]=]
L["Aura Designer Template"] = "光环设计器模板"
L["Aura Designer Tooltips"] = "光环设计器提示框"
L["Aura Duration Update Rate"] = "光环持续时间更新频率"
L["Aura Filter Setup"] = "光环筛选器设置"
L["Aura Filters"] = "光环筛选器"
L["Aura Filters only affect the"] = "光环筛选器只影响"
--[[Translation missing --]]
--[[ L["Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."] = "Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."--]] 
L["Aura row drivers: rebuild vs tuning vs style, retargets"] = "光环行驱动逻辑: 重建 vs 调整 vs 样式，重新定位"
L["Auras"] = "光环"
L["Auras Alpha"] = "光环透明度"
L["Auras displayed in the"] = "显示于以下位置的光环:"
--[[Translation missing --]]
--[[ L["Auto"] = "Auto"--]] 
L["Auto (%s)"] = "自动 (%s)"
L["Auto (detect class)"] = "自动（检测职业）"
L["Auto (detect spec)"] = "自动检测专精"
L["Auto (detect)"] = "自动（检测）"
L["Auto (Spec Default)"] = "自动 (专精默认)"
--[[Translation missing --]]
--[[ L["Auto (texture's own)"] = "Auto (texture's own)"--]] 
L["Auto (use client language)"] = "自动(使用客户端语言)"
L["Auto Layout"] = "自动布局"
--[[Translation missing --]]
--[[ L["Auto Layout \"%s\" is active"] = "Auto Layout \"%s\" is active"--]] 
L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."] = "自动布局“%s”当前处于启用状态。请前往自动布局页面将其解锁，方可移动其中的框体。"
L["Auto Layouts"] = "自动布局"
L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "自动布局只能改变已固定框体是否显示 (启用)。其他所有已固定框体设置在各布局间共享。"
--[[Translation missing --]]
--[[ L["Auto Layouts change your raid frames by content. Party frames are not affected."] = "Auto Layouts change your raid frames by content. Party frames are not affected."--]] 
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "自动布局仅适用于团队模式。请切换到团队模式，根据内容类型和队伍人数配置自动布局切换。"
L["Auto Layouts is disabled"] = "自动布局已禁用"
L["Auto Layouts module not loaded."] = "自动布局模块未加载"
L["Auto-add DPS"] = "自动添加 DPS"
L["Auto-add Healers"] = "自动添加治疗"
L["Auto-add Tanks"] = "自动添加坦克"
L["Auto-create disabled"] = "自动创建已禁用"
L["Auto-Create Profiles"] = "自动创建配置"
L["Auto-create profiles disabled. Profiles will not be created for new loadouts."] = "自动创建配置已禁用。系统将不再为新的天赋方案创建配置。"
L["Auto-create profiles enabled."] = "已启用自动创建配置。"
L["Auto-create profiles for loadouts"] = "为配装方案自动创建配置"
L["Auto-created profile: %s"] = "已自动创建配置: %s"
L["Auto-detect (your class's buff)"] = "自动检测 (你的职业增益)"
L["Auto-Fit Border to Frame Size"] = "边框自动适应框体大小"
--[[Translation missing --]]
--[[ L["Automatic"] = "Automatic"--]] 
L["Automatically add players by role when they join your group."] = "当玩家加入队伍时按职责自动添加"
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "通过 RAID_PLAYER_DISPELLABLE 筛选器自动检测玩家可驱散的减益。可在\"驱散叠加层\"页面配置显示效果。"
L["Auto-Populate"] = "自动填充"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "自动配置 \"%s\" 已激活 (%s, %d 名玩家)"
L["Auto-profile deactivated (profile deleted)"] = "自动配置已禁用（配置已被删除）"
L["Auto-profile deactivated, using global settings"] = "自动配置已禁用，使用全局设置"
L["Auto-profile evaluation and runtime overlay"] = "自动配置评估与运行时叠加层"
L["Auto-Profile Overrides"] = "自动配置覆盖"
L["Auto-share on group join"] = "加入队伍时自动共享"
L["Auto-Switch by Spec"] = "按专精自动切换"
L["Auto-switched to profile: %s"] = "已自动切换至配置: %s"
L["Auto-switching disabled"] = "自动切换已关闭"
L["Available Profiles"] = "可用配置"
L["A-Z"] = "按字母排序"
L["B.net"] = "战网"
L["Back"] = "返回"
--[[Translation missing --]]
--[[ L["Back to Effects"] = "Back to Effects"--]] 
L["Back to List"] = "返回列表"
L["Background"] = "背景"
L["Background Alpha"] = "背景透明度"
L["Background Color"] = "背景颜色"
L["Background Fill"] = "背景填充"
L["Background Mode"] = "背景模式"
L["Background Only"] = "仅背景"
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[仅背景: 普通纯色背景
仅缺失生命值: 在缺失生命值处显示彩色条
两者: 同时显示]=]
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[仅背景：普通纯色背景
仅缺失生命值：在生命值缺失的位置显示彩色条
两者：同时显示两者]=]
L["Background Texture"] = "背景材质"
L["Bar"] = "条形"
L["Bar Color"] = "条颜色"
L["Bar Height"] = "进度条高度"
L["Bar Style"] = "进度条样式"
L["Bar Texture"] = "条材质"
L["Bar Width"] = "进度条宽度"
L["Bars"] = "状态条"
L["Bars & Overlays"] = "状态条 & 覆盖层"
--[[Translation missing --]]
--[[ L["Bars in this ring"] = "Bars in this ring"--]] 
--[[Translation missing --]]
--[[ L["Bars or Ring, ring size and portrait."] = "Bars or Ring, ring size and portrait."--]] 
--[[Translation missing --]]
--[[ L["Bars Text Template"] = "Bars Text Template"--]] 
L["Based on"] = "基于"
L["Battle Shout (Warrior)"] = "战斗怒吼 (战士)"
L["Battlegrounds"] = "战场"
L["Before You Enable"] = "启用前须知"
L["Before you turn it on"] = "在你启用之前"
L["Behavior"] = "行为"
--[[Translation missing --]]
--[[ L["Behaviour"] = "Behaviour"--]] 
--[[Translation missing --]]
--[[ L["Behind the Bars"] = "Behind the Bars"--]] 
L["Below Health Bar"] = "生命条下方"
L["Below Owner"] = "主人下方"
L["Below Party"] = "小队下方"
L["Below Raid"] = "团队下方"
--[[Translation missing --]]
--[[ L["Bevel"] = "Bevel"--]] 
L["BG Carrier"] = "战场搬运者"
L["BG Carrier Icon"] = "战场搬运者图标"
L["Big Defensives"] = "重要防御技能"
L["Bind Action"] = "绑定动作"
L["Bind Item"] = "绑定物品"
L["Bind Spell"] = "绑定法术"
L["Binding Tooltips"] = "绑定提示"
L["Binding:"] = "绑定:"
L["Bindings only cast their assigned spell"] = "绑定仅施放其指定的法术"
L["BINDS"] = "点击施法"
--[[Translation missing --]]
--[[ L["Binds"] = "Binds"--]] 
--[[Translation missing --]]
--[[ L["Bleed"] = "Bleed"--]] 
L["Bleed / Enrage"] = "流血 / 狂暴"
--[[Translation missing --]]
--[[ L["Bleed effects."] = "Bleed effects."--]] 
L["Blend"] = "混合"
L["Blend %"] = "混合 %"
L["Blend Colors Smoothly"] = "平滑混合颜色"
L["Blend Mode"] = "混合模式"
--[[Translation missing --]]
--[[ L["Blessing of Kings"] = "Blessing of Kings"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Might"] = "Blessing of Might"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Salvation (Paladin)"] = "Blessing of Salvation (Paladin)"--]] 
L["Blessing of the Bronze (Evoker)"] = "青铜祝福 (唤魔师)"
--[[Translation missing --]]
--[[ L["Blessing of Wisdom"] = "Blessing of Wisdom"--]] 
L["Blink"] = "闪烁"
L["Blizzard"] = "暴雪"
L["Blizzard (Default)"] = "暴雪（默认）"
L["Blizzard Click-Casting"] = "暴雪点击施法"
L["Blizzard click-casting profile reset to default."] = "暴雪点击施法配置已重置为默认值。"
--[[Translation missing --]]
--[[ L["Blizzard Flags"] = "Blizzard Flags"--]] 
L["Blizzard Frame Settings"] = "暴雪框体设置"
L["Blizzard Frames"] = "暴雪框体"
L["Blizzard Mode"] = "暴雪模式"
L["Blizzard Overlay"] = "暴雪叠加层"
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
• Can be fine-tuned for best results]=] ] = [=[暴雪模式（Blizzard）：
 • 镜像暴雪默认框体中的增益/减益效果
 • 需要正确配置暴雪团队界面设置
 • 在大型团队中性能消耗略高 
 
直接 API（Direct API）：
• 让你完全控制框架上显示的内容
• 部分筛选器可能会遗漏某些增益/减益效果
• 也可能显示一些不需要的效果
• 可通过精细调整获得最佳效果]=]
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[暴雪模式（Blizzard）：
 • 镜像暴雪默认框体中的增益/减益效果
 • 需要正确配置暴雪团队界面设置
 • 在大型团队中性能消耗略高 
 
直接 API（Direct API）：
• 让你完全控制框架上显示的内容
• 部分筛选器可能会遗漏某些增益/减益效果
• 也可能显示一些不需要的效果
• 可通过精细调整获得最佳效果]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[暴雪内置的点击施法可能会与 
DandersFrames 的点击施法设置冲突。

建议您在使用 DandersFrames 
绑定的框体上清除暴雪的按键绑定。]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[暴雪内置的点击施法可能会与 
DandersFrames 的点击施法设置冲突。

建议您在使用 DandersFrames 
绑定的框体上清除暴雪的按键绑定。]=]
L["Blizzard's debuff categories"] = "暴雪的减益分类"
L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = "暴雪原生覆盖层包含普通的减益和首领减益（私有光环），且个性化受到限制。"
L["Blocked"] = "已屏蔽"
L["Blocked by you"] = "被你屏蔽"
L["Blocked: contained formatting codes"] = "已屏蔽: 包含格式代码"
L["Blocked: contains a filtered word"] = "已屏蔽: 包含过滤词"
L["Blocked: empty"] = "已屏蔽: 为空"
L["Blocked: too long"] = "已屏蔽: 过长"
L["Blue"] = "蓝色"
L["Border"] = "边框"
L["Border & Tint"] = "边框与色调"
L["Border Alpha"] = "边框透明度"
L["Border Animation"] = "边框动画"
L["Border Blend Mode"] = "边框混合模式"
L["Border Color"] = "边框颜色"
L["Border Color Source"] = "边框颜色来源"
L["Border Gradient"] = "边框渐变"
L["Border Inset"] = "边框内缩"
L["Border Mode:"] = "边框模式："
L["Border Offset X"] = "边框偏移 X"
L["Border Offset Y"] = "边框偏移 Y"
L["Border Opacity"] = "边框不透明度"
L["Border Scale"] = "边框缩放"
L["Border Shadow"] = "边框阴影"
L["Border Size"] = "边框大小"
L["Border Style"] = "边框样式"
L["Border Texture"] = "边框材质"
L["Border Thickness"] = "边框厚度"
--[[Translation missing --]]
--[[ L["BOSS"] = "BOSS"--]] 
--[[Translation missing --]]
--[[ L["Boss"] = "Boss"--]] 
--[[Translation missing --]]
--[[ L["Boss %d"] = "Boss %d"--]] 
--[[Translation missing --]]
--[[ L["Boss Color"] = "Boss Color"--]] 
L["Boss Debuffs"] = "首领减益"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "首领减益 (私有光环) 是暴雪对插件隐藏的特殊减益"
L["Boss Debuffs only trigger"] = "仅首领减益触发"
--[[Translation missing --]]
--[[ L["Boss Layout"] = "Boss Layout"--]] 
L["Boss NPCs"] = "首领 NPC"
L["Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."] = "首领、职责及优先减益本就会排在该行最前方。此选项还会将它们放大并加以标记，使其无需单独放置即可一目了然。"
L["Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."] = "首领、职责及优先减益即便超过持续时间阈值也会保持可见。"
L["Both"] = "两者"
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[%s 和 %s 均设置为在你的框体上显示昵称。

应由哪一个来决定此处显示的名称?]=]
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[%s 和 %s 均设置为在你的框体上显示昵称。

应由哪一个来决定此处显示的名称?]=]
--[[Translation missing --]]
--[[ L["Both Directions"] = "Both Directions"--]] 
--[[Translation missing --]]
--[[ L["Both frames match. Change either one and the other follows."] = "Both frames match. Change either one and the other follows."--]] 
--[[Translation missing --]]
--[[ L["Both frames put it in the same place. Moving it on either frame moves it on both."] = "Both frames put it in the same place. Moving it on either frame moves it on both."--]] 
--[[Translation missing --]]
--[[ L["Both frames share its size and style. Change it on either frame and both change."] = "Both frames share its size and style. Change it on either frame and both change."--]] 
L["Bottom"] = "底部"
L["Bottom Center"] = "底部居中"
L["Bottom Edge"] = "底部边缘"
L["Bottom Left"] = "左下"
L["Bottom Right"] = "右下"
L["Bottom to Top"] = "从下到上"
L["Bounce"] = "弹跳"
L["Bound: %s"] = "已绑定: %s"
L["Brackets  [name]"] = "方括号  [名字]"
L["Branch"] = "分支"
L["Branching Rules"] = "分支规则"
--[[Translation missing --]]
--[[ L["Brewmaster Stagger"] = "Brewmaster Stagger"--]] 
L["Buff Bar"] = "增益进度条"
L["BUFF BLACKLIST"] = "增益黑名单"
L["Buff Dropped"] = "增益消失"
L["Buff Filters"] = "增益筛选器"
L["Buff Icon"] = "增益图标"
L["Buff Icons"] = "增益图标"
L["Buff Icons Click-Through"] = "增益图标点击穿透"
L["Buff Tooltips"] = "增益鼠标提示"
L["Buffs"] = "增益"
L["Buffs are disabled. Aura Designer is managing your auras."] = "增益效果已禁用。光环设计器正在管理你的光环。"
L["Buffs flagged by Blizzard to show up on raid frames."] = "被暴雪标记、会显示在团队框体中的增益"
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "设置为在战斗中显示于团队框体的增益效果，例如自身施放的持续治疗效果。"
L["Buffs from your own class, and only when you cast them."] = "来自你自己职业的增益，且仅限于你自己施放的时候。"
L["Buffs kept alongside Aura Designer."] = "与光环设计器共存的增益。"
L["Buffs that belong to none of the filters above."] = "不属于以上任何筛选器的增益。"
L["Buffs that can be right-click cancelled."] = "可被右键点击取消的增益"
L["Buffs that cannot be cancelled by the player."] = "无法被玩家取消的增益"
L["Buffs to Check (Manual Mode)"] = "要检查的增益 (手动模式)"
L["Buffs turned off — Aura Designer is replacing them."] = "增益显示已关闭 — 由光环设计器接管。"
L["Buffs:"] = "增益:"
L["Bug Fixes"] = "问题修复"
L["Build and edit your buff filters in the Filter Designer."] = "在筛选器设计器中构建和编辑你的增益筛选器。"
--[[Translation missing --]]
--[[ L["Building the list of settings..."] = "Building the list of settings..."--]] 
L["Building: "] = "正在构建："
L["Built-In Filters"] = "内置筛选器"
L["Built-in filters are curated"] = "内置筛选器是精心编排的"
L["Built-in filters can't be renamed or deleted."] = "内置筛选器无法重命名或删除。"
L["Built-in Wizards"] = "内置向导"
L["By Health %"] = "按生命值百分比"
--[[Translation missing --]]
--[[ L["By Me"] = "By Me"--]] 
L["By Power Type"] = "按能量类型"
L["Cancel"] = "取消"
L["Cancel Fade on Dispellable Debuff"] = "可驱散减益时取消淡出"
L["Cancelable"] = "可取消的增益"
L["Cannot change frame type during combat."] = "战斗中无法更改框体类型。"
L["Cannot delete Default profile."] = "无法删除默认配置。"
L["Cannot delete the default profile"] = "无法删除默认配置"
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "框体未锁定时无法禁用测试模式，请先锁定框体。"
L["Cannot Edit"] = "无法编辑"
L["Cannot enter test mode during combat."] = "无法在战斗中进入测试模式。"
L["Cannot rename the default profile"] = "无法重命名默认配置"
L["Cannot switch profiles during combat"] = "战斗中无法切换配置"
L["Cannot toggle arena mode during combat"] = "战斗中无法切换竞技场模式"
L["Cannot toggle test mode during combat."] = "战斗中无法切换测试模式。"
L["Cannot unlock - container doesn't exist!"] = "无法解锁 - 框体容器不存在！"
L["Cannot unlock - failed to create mover frame!"] = "无法解锁 - 创建移动框体失败！"
L["Cannot unlock frames during combat."] = "战斗中无法解锁框体。"
L["Cannot use this action in combat."] = "战斗中无法使用此操作。"
L["Carrier Text"] = "携带者文本"
L["cast a resurrection spell instead."] = "改为施放复活法术。"
--[[Translation missing --]]
--[[ L["Cast Bar"] = "Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Cast Bar Alpha"] = "Cast Bar Alpha"--]] 
--[[Translation missing --]]
--[[ L["Cast By You"] = "Cast By You"--]] 
L["Cast on DOWN"] = "按下时施法"
L["Cast on mouse down"] = "鼠标按下时施法"
--[[Translation missing --]]
--[[ L["Caster Name"] = "Caster Name"--]] 
L["Casting Text"] = "施法文本"
L["CATEGORIES"] = "类别"
L["Categories"] = "类别"
L["Categories shown here are hidden from the main debuff bar automatically."] = "此处显示的类别会自动从主减益进度条中隐藏。"
L["Category Filters"] = "分类筛选器"
L["CC effects like stuns, roots, and incapacitates."] = "例如昏迷、定身、瘫痪等群体控制效果。"
L["Center"] = "居中"
L["Center (Horizontal)"] = "居中 (水平)"
L["Center (Vertical)"] = "居中 (垂直)"
L["Center Left"] = "左侧居中"
L["Center Mode"] = "居中模式"
L["Center of Group"] = "分组居中"
L["Center Right"] = "右侧居中"
L["Change this layout's name, or the player range that activates it."] = "更改此布局的名称，或激活它所需的玩家人数范围。"
--[[Translation missing --]]
--[[ L["Changed from default"] = "Changed from default"--]] 
--[[Translation missing --]]
--[[ L["Changed from preset"] = "Changed from preset"--]] 
--[[Translation missing --]]
--[[ L["Changed in this section"] = "Changed in this section"--]] 
--[[Translation missing --]]
--[[ L["Changed Settings"] = "Changed Settings"--]] 
L["Changelog"] = "更新日志"
--[[Translation missing --]]
--[[ L["Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."] = "Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."--]] 
L["Changes the Blizzard game setting 'nameplateShowOffscreen', which decides whether enemies outside your view still get a nameplate. This feature spots casts by watching the game's enemy nameplates, so with the setting off an enemy casting behind you is missed until you turn to face it — even if you have it targeted. Note that this is a game setting, not a DandersFrames one: it applies to your whole account and changes the game's nameplates everywhere."] = "更改暴雪的游戏设置“nameplateShowOffscreen”，该设置决定视野外的敌人是否仍会显示姓名板。此功能通过监视游戏内敌人姓名板来检测施法，因此若该设置关闭，背后敌人的施法将不会被检测到，直到你转身面对它 — 即使已将其设为目标也是如此。请注意这是一项游戏设置，而非 DandersFrames 的设置: 它会作用于你的整个账号，并在所有场合改变游戏姓名板的行为。"
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[更改插件语言需要重新加载 UI 才能生效。

需要现在重新加载吗？]=]
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[更改插件语言需要重新加载 UI 才能生效。

需要现在重新加载吗？]=]
--[[Translation missing --]]
--[[ L[ [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=] ] = [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=]--]] 
L["Channel"] = "频道"
L["Channel:"] = "频道："
L["Character"] = "角色"
L["Character / text"] = "角色 / 文本"
L["Character Import"] = "角色导入"
L["Character Imports"] = "角色导入"
--[[Translation missing --]]
--[[ L["Charged Pip"] = "Charged Pip"--]] 
L["Chase"] = "追逐"
--[[Translation missing --]]
--[[ L["Choose an aura first."] = "Choose an aura first."--]] 
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "决定 DandersFrames 如何读取增益效果、减益效果、防御性技能以及用于驱散检测的光环数据。"
L["Choose Icon"] = "选择图标"
--[[Translation missing --]]
--[[ L["Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."] = "Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."--]] 
L["Choose whether to enable the frame border overlay."] = "选择是否启用框体边框叠加层。"
--[[Translation missing --]]
--[[ L["Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."] = "Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."--]] 
L["Choose which groups to display."] = "选择要显示的分组"
L["Circle"] = "圆形"
L["Clamp Mode"] = "限制模式"
L["Class"] = "职业"
--[[Translation missing --]]
--[[ L["Class / Reaction"] = "Class / Reaction"--]] 
--[[Translation missing --]]
--[[ L["Class Buffs (WoW Forever)"] = "Class Buffs (WoW Forever)"--]] 
L["Class Color"] = "职业颜色"
L["Class Color Alpha"] = "职业颜色透明度"
L["Class Colors"] = "职业颜色"
--[[Translation missing --]]
--[[ L["Class Cooldowns"] = "Class Cooldowns"--]] 
L["Class Filter"] = "职业筛选器"
--[[Translation missing --]]
--[[ L["Class Icon"] = "Class Icon"--]] 
--[[Translation missing --]]
--[[ L["Class Options"] = "Class Options"--]] 
L["Class Power"] = "职业资源"
L["Class Power Pips"] = "职业资源点"
L["Class Priority"] = "职业优先级"
--[[Translation missing --]]
--[[ L["Classes"] = "Classes"--]] 
--[[Translation missing --]]
--[[ L["Classes and Cooldowns"] = "Classes and Cooldowns"--]] 
L["Classic"] = "经典"
--[[Translation missing --]]
--[[ L["Classification"] = "Classification"--]] 
--[[Translation missing --]]
--[[ L["Classification Border"] = "Classification Border"--]] 
--[[Translation missing --]]
--[[ L["Classification Colors"] = "Classification Colors"--]] 
L["Clear"] = "清除"
L["Clear All"] = "清除所有"
L["Clear All Bindings"] = "清除所有绑定"
L["Clear Assignment"] = "清除指定"
L["Clear Blizzard Bindings"] = "清除暴雪绑定"
L["Clear Log"] = "清除日志"
L["Clear Log After (Days, 0 = Never)"] = "清除日志间隔 (天, 0 = 永不)"
L["clear stuck auto-layout overrides"] = "清除卡住的自动布局覆盖"
L["Cleared %d override(s) from layout \"%s\":"] = "已清除布局\"%s\"中的 %d 项覆盖:"
L["Clearing is permanent — Blizzard's click-casting bindings cannot be restored afterwards."] = "清除操作不可撤销 — 暴雪的点击施法绑定清除后无法恢复。"
L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "清除此布局的光环设计器预设覆盖，使其跟随你的全局光环设计器预设。"
L["Click"] = "点击"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "点击布局旁的 %s编辑设置%s 按钮，这会跳转至一个顶部带有一个编辑提示信息的选项卡，以此让你进行自定义。在编辑过程中，你所做的任何更改都将仅作为该布局的设置进行保存。"
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "完成编辑后，请点击 %s退出编辑%s 按钮。你的自定义设置将保存至布局配置中。如果你将某个设置恢复至与全局设置一致的状态，那么该自定义设置将自动被移除。"
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "点击色块打开颜色选择器，这些设置在小队和团队框体间共享"
L["Click a setting to link it to your wizard"] = "点击一个设置以将其关联到向导"
--[[Translation missing --]]
--[[ L["Click and hold to reset to the default"] = "Click and hold to reset to the default"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to the preset"] = "Click and hold to reset to the preset"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to your global value"] = "Click and hold to reset to your global value"--]] 
--[[Translation missing --]]
--[[ L["Click casting is not available."] = "Click casting is not available."--]] 
L["Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"] = "点击图标以复制路径 • 图标为白色，可使用 SetVertexColor() 进行染色"
L["Click item slot to bind"] = "点击物品栏位绑定"
L["Click macro to bind"] = "点击宏绑定"
L["Click or drag a spell onto the frame to place it"] = "点击或拖动法术到框体上以放置"
L["Click 'Save' to add current color"] = "点击\"保存\"以添加当前颜色"
L["Click spell to bind"] = "点击法术绑定"
L["Click to assign a profile that activates"] = "点击以指定一个自动启用的配置"
L["Click to assign a specific profile"] = "点击以指定特定配置"
L["Click to bind..."] = "点击绑定..."
L["Click to change assignment"] = "点击以更改指定"
L["Click to copy texture path"] = "点击以复制材质路径"
L["Click to cycle through steps"] = "点击以循环切换步骤"
L["Click to edit"] = "点击编辑"
L["Click to edit range"] = "点击编辑距离"
L["Click to open settings"] = "点击以打开设置"
L["Click to open the position panel"] = "点击以打开位置面板"
L["Click to set branch target"] = "点击以设置分支目标"
--[[Translation missing --]]
--[[ L["Click to show the full banner on the page again."] = "Click to show the full banner on the page again."--]] 
--[[Translation missing --]]
--[[ L["Click to stop watching this player."] = "Click to stop watching this player."--]] 
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[点击以同步 小队 & 团队 %s 设置。
在一个模式中所做的更改将会自动应用到另一个模式中。]=]
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[点击以同步 小队 & 团队 %s 设置。
在一个模式中所做的更改将会自动应用到另一个模式中。]=]
L["Click to toggle"] = "点击切换"
--[[Translation missing --]]
--[[ L["Click to watch this player."] = "Click to watch this player."--]] 
--[[Translation missing --]]
--[[ L["Click-cast bindings for every frame."] = "Click-cast bindings for every frame."--]] 
--[[Translation missing --]]
--[[ L["Click-Cast Profile"] = "Click-Cast Profile"--]] 
L["Click-cast profile: %s"] = "点击施法配置: %s"
L["Click-Cast Profiles"] = "点击施法配置"
--[[Translation missing --]]
--[[ L["Click-cast profiles are managed on the Profiles page."] = "Click-cast profiles are managed on the Profiles page."--]] 
--[[Translation missing --]]
--[[ L["Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."] = "Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."--]] 
L["Click-Casting"] = "点击施法"
L["Click-Casting Addon Conflict"] = "点击施法插件冲突"
L["Click-casting binding apply, hover, PreClick state"] = "点击施法绑定应用、悬停、PreClick 状态"
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[点击施法的更改需要重载界面才能生效。

是否立即重载?]=]
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[点击施法的更改需要重载界面才能生效。

是否立即重载?]=]
--[[Translation missing --]]
--[[ L["Click-casting conflicts with %s"] = "Click-casting conflicts with %s"--]] 
--[[Translation missing --]]
--[[ L["Click-casting conflicts with another addon"] = "Click-casting conflicts with another addon"--]] 
L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "在单位框体上点击施法时，会在按下鼠标按键 (down) 而非松开 (up) 时触发。此设置仅作用于框体上的鼠标点击 — 键盘绑定不受影响。"
L["Click-casting will be disabled only while flying."] = "点击施法将仅在飞行时被禁用。"
L["Click-casting will be disabled while mounted/flying."] = "点击施法将在骑乘/飞行时被禁用。"
L["Click-casting will no longer change your target."] = "点击施法将不再更改你的目标。"
L["Click-casting will now also target the unit you cast on."] = "点击施法现在也会将施法目标设为你的目标。"
L["Click-casting will stay active while flying."] = "点击施法在飞行时将保持启用。"
L["Click-casting will stay active while mounted/flying."] = "点击施法在骑乘/飞行时将保持启用。"
L["Click-Through Icons"] = "点击穿透图标"
L["Clip Border to Frame"] = "将边框裁剪至框体"
L["Clip Health Bar"] = "裁剪生命值条"
L["Clock"] = "时钟"
L["Close"] = "关闭"
--[[Translation missing --]]
--[[ L["Closed"] = "Closed"--]] 
--[[Translation missing --]]
--[[ L["Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."] = "Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."--]] 
L["Cmd + Left Click unavailable on Mac"] = "Mac 上不支持 Cmd + 左键点击"
--[[Translation missing --]]
--[[ L["Collapse All"] = "Collapse All"--]] 
L["Color"] = "颜色"
L["Color already saved"] = "颜色已保存"
L["Color and opacity of the empty/inactive pips."] = "空/未激活资源点的颜色和透明度"
L["Color Bar by Duration"] = "按持续时间为条着色"
L["Color by Aura Type"] = "按光环类型着色"
--[[Translation missing --]]
--[[ L["Color by Class"] = "Color by Class"--]] 
L["Color by Dispel Type"] = "按驱散类型着色"
L["Color by Time"] = "按时间着色"
L["Color by Time Remaining"] = "按剩余时间着色"
L["Color deleted: %s"] = "已删除颜色: %s"
L["Color Duration by Time"] = "按时间变化为持续时间着色"
L["Color Mode"] = "颜色模式"
L["Color Name Text"] = "名字文本颜色"
L["Color Picker"] = "颜色选择器"
L["Color picker hook installed"] = "已安装取色器钩子"
L["Color picker hook removed"] = "已移除取色器钩子"
L["Color saved: %s"] = "已保存颜色: %s"
L["Color shown when in combat to indicate the handle is locked."] = "战斗中显示的颜色，用于表示控件已锁定。"
--[[Translation missing --]]
--[[ L["Color the frame's border by the unit's classification, using the Classification Colors."] = "Color the frame's border by the unit's classification, using the Classification Colors."--]] 
L["Color this stop by each unit's own class."] = "根据每个单位自身的职业为该节点着色。"
L["Colors"] = "颜色"
L["Colors appear here when you apply them"] = "应用后颜色将显示在此处"
L["Colors page"] = "颜色页面"
L["Colour picker handover to/from Blizzard's picker"] = "取色器与暴雪取色器之间的交接"
L["Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."] = "各驱散类型对应的颜色，用于驱散叠加层及减益图标边框 (当“按驱散类型着色”启用时)。重置将恢复游戏默认颜色。"
L["Column Growth"] = "列增长"
L["Column Spacing"] = "列间距"
L["Columns"] = "列"
L["Columns Grow From"] = "列增长方向"
L["Combat"] = "战斗"
L["Combat Color"] = "战斗颜色"
L["Combat Icon"] = "战斗图标"
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "战斗限制: 所有分组不会更新战斗中加入的新玩家"
--[[Translation missing --]]
--[[ L["Combat Limitation: Players who join during combat appear when combat ends."] = "Combat Limitation: Players who join during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: Players who join your group during combat appear when combat ends."] = "Combat Limitation: Players who join your group during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."] = "Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."--]] 
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "战斗限制: 你的队伍不会更新战斗中加入的新玩家"
L["Combat Mode"] = "战斗生效模式"
L["Combat Only"] = "仅战斗中"
--[[Translation missing --]]
--[[ L["Coming in a later update."] = "Coming in a later update."--]] 
--[[Translation missing --]]
--[[ L["Coming soon"] = "Coming soon"--]] 
L["Command + Left Click bindings do not work on macOS. "] = "Command + 左键点击 的绑定在 macOS 上不起作用。"
L["Compact"] = "紧凑"
L["Compatible (%d)"] = "导入兼容项 (%d)"
L["Compatible Bindings"] = "兼容的绑定"
L["Compatible Only"] = "仅导入兼容项"
L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "启用或禁用小队或团队框体。禁用时不会创建它们，并且性能开销为零。需要重新加载 UI 才能生效。"
L["Condition"] = "条件"
L["Confirm"] = "确认"
L["Conflict warning disabled. Both addons will remain enabled."] = "冲突警告已禁用。两个插件都将保持启用。"
L["Console"] = "控制台"
L["console page"] = "控制台页面"
L["Consumables"] = "消耗品"
L["Consumables (Drag items here)"] = "消耗品 (将物品拖到此处)"
L["Container"] = "容器"
L["Contains"] = "包含"
L["Contains: matches any character whose name contains this text."] = "包含：匹配名称中包含此文本的任何角色。"
L["Content"] = "内容"
L["Content type filters configured in Party tab."] = "内容类型筛选器在小队标签中配置"
L["Content Types"] = "内容类型"
L["Content:"] = "内容："
L["Control"] = "控制"
L["Controls Blizzard's debuff filtering (affects our display too)."] = "控制暴雪的减益过滤 (也影响我们的显示)"
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "控制在使用直接光环模式时多个防御图标的排列方式。"
L["Controls how multiple defensive icons are arranged."] = "控制多个防御图标的排列方式。"
--[[Translation missing --]]
--[[ L["Cooldown Icons"] = "Cooldown Icons"--]] 
L["Copied %d settings from %s to %s."] = "已将 %d 项设置从 %s 复制到 %s。"
L["Copied settings from %s to %s."] = "已将设置从 %s 复制到 %s。"
L["Copied: "] = "已复制: "
L["Copies these settings from %s to %s."] = "将本栏目下的设置从 %s 复制到 %s。"
L["Copy"] = "复制"
L["Copy %s Settings"] = "复制%s设置"
--[[Translation missing --]]
--[[ L["Copy %s settings from %s to %s?"] = "Copy %s settings from %s to %s?"--]] 
L["Copy %s settings to %s?"] = "确定要将 %s 设置复制到 %s 吗？"
--[[Translation missing --]]
--[[ L["Copy All"] = "Copy All"--]] 
L["Copy all settings between Party and Raid modes."] = "在小队和团队模式之间复制所有设置"
L["COPY APPEARANCE FROM"] = "复制外观来源"
--[[Translation missing --]]
--[[ L["Copy as Text"] = "Copy as Text"--]] 
--[[Translation missing --]]
--[[ L["Copy from..."] = "Copy from..."--]] 
L["Copy hex to clipboard"] = "复制十六进制值到剪贴板"
L["Copy Layout"] = "复制布局"
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[将小队设置复制到团队?

此操作会用你当前的小队设置覆盖所有团队设置。]=]
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[将小队设置复制到团队?

此操作会用你当前的小队设置覆盖所有团队设置。]=]
L["Copy Profile"] = "复制配置"
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[将团队设置复制到小队?

此操作会用你当前的团队设置覆盖所有小队设置]=]
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[将团队设置复制到小队?

此操作会用你当前的团队设置覆盖所有小队设置]=]
L["Copy Settings"] = "复制设置"
L["Copy Settings to %s"] = "复制设置到 %s"
L["Copy the string below to share this wizard:"] = "复制下方配置字符串进行分享:"
L["Copy this string to share this filter. It will import as a custom filter."] = "复制此字符串以分享该筛选器。导入后将成为自定义筛选器。"
L["Copy this string to share this filter:"] = "复制以下字符串以分享此筛选器:"
L["Copy this string to share your profile:"] = "复制此字符串以分享你的配置："
L["Copy To"] = "复制到"
L["Copy to Clipboard"] = "复制到剪贴板"
L["Copy to Party"] = "复制到小队"
L["Copy to Raid"] = "复制到团队"
--[[Translation missing --]]
--[[ L["Copy to..."] = "Copy to..."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of each icon."] = "Corner and offsets of each icon."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of the PvP and elite/rare icons."] = "Corner and offsets of the PvP and elite/rare icons."--]] 
L["Corner Length"] = "转角长度"
L["Corners Only"] = "仅边角"
L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "同时涵盖普通减益和首领减益 (私密光环)。自定义程度有限。"
L["Create"] = "创建"
L["Create a simple macro without opening the full editor."] = "无需打开完整编辑器即可创建一个简单的宏。"
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "创建并管理设置向导，引导用户配置插件设置。向导可通过导入/导出字符串与他人共享。"
L["Create Custom Macro"] = "创建自定义宏"
L["Create Empty"] = "创建空配置"
L["Create Filter"] = "创建筛选器"
L["Create Layout"] = "创建布局"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "在不同游戏内容、不同玩家人数的情况下创建独立的布局。该布局仅存储与全局设置%s不同%s的设置——其他所有内容均自动继承。"
L["Create Macro"] = "创建宏"
L["Create New Profile"] = "创建新配置"
L["Create new profile '"] = "创建新配置 '"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."] = "创建独立的框体组，用于固定坦克、治疗或团队核心成员等特定玩家，或用于追踪 NPC 框体。使用\"成员\"标签页添加玩家。"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "创建独立框体组以固定特定玩家如坦克、治疗或关键团队成员，从队伍花名册拖动玩家添加"
--[[Translation missing --]]
--[[ L["Create, duplicate, rename or delete a template."] = "Create, duplicate, rename or delete a template."--]] 
L["Created new profile: %s"] = "已创建配置: %s"
L["Created profile: %s"] = "已创建配置: %s"
L["created when you switch to a talent loadout that"] = "在你切换到符合以下条件的天赋方案时创建:"
L["Crisp Font Rendering (SDF)"] = "清晰字体渲染（有向距离场）"
L["Crowd Control"] = "群体控制"
L["Current / Max"] = "当前 / 最大"
L["Current Health"] = "当前生命值"
L["Current HP"] = "当前生命值"
L["Current Power"] = "当前能量"
L["Current Profile"] = "当前配置"
L["CURRENT STATUS"] = "当前状态"
--[[Translation missing --]]
--[[ L["Current: %s"] = "Current: %s"--]] 
L["Currently can't track: %s"] = "当前无法追踪: %s"
L["Currently: Percent. Click for Seconds."] = "当前：百分比。点击切换为秒。"
L["Currently: Seconds. Click for Percent."] = "当前：秒。点击切换为百分比。"
L["Curse"] = "诅咒"
--[[Translation missing --]]
--[[ L["Curse debuffs, whoever can dispel them."] = "Curse debuffs, whoever can dispel them."--]] 
L["Cursor"] = "光标"
L["Custom"] = "自定义"
L["Custom Border"] = "自定义边框"
L["Custom buff and frame effect indicators"] = "自定义增益和框体效果指示器"
L["Custom Buff Filters"] = "自定义增益筛选器"
L["Custom Color"] = "自定义颜色"
L["Custom Dead Background"] = "自定义死亡背景"
L["Custom Dispel Colors"] = "自定义驱散颜色"
L["Custom Health Color"] = "自定义生命值颜色"
L["Custom Macro"] = "自定义宏"
L["Custom Macros"] = "自定义宏"
L["Custom name, health and status text"] = "自定义名称、生命值和状态文本"
L["Custom Power Color"] = "自定义能量颜色"
L["Custom Sound Path"] = "自定义声音路径"
L["Custom Spell ID"] = "自定义法术 ID"
L["Custom Static Text"] = "自定义静态文本"
L["Custom Text"] = "自定义文本"
L["Customise"] = "自定义"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "自定义 DandersFrames 中使用的职业颜色，更改应用于生命条、名字文本、边框和所有其他职业着色元素"
L["Customize duration colors on the %s."] = "自定义 %s 上的持续时间颜色。"
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "按能量类型自定义资源条颜色，在小队和团队框体间共享"
L["Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."] = "自定义边框\"颜色来源\"设为“职责”时所使用的职责颜色。适用于坦克、治疗和输出的指定。"
L["Cut"] = "剪切"
L["Cycle Next CC Profile"] = "切换到下一个点击施法配置"
L["Cycle Next Profile"] = "切换到下一个配置"
L["Damage"] = "伤害"
L["Damager"] = "伤害输出"
L["DandersFrames Auto-Profile Overrides:"] = "DandersFrames 自动配置覆盖："
L["DandersFrames Color Picker"] = "DandersFrames 取色器"
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames 不支持当前游戏版本。

此版本专为《魔兽世界》12.1 制作。请从 CurseForge 或 Wago 安装与你的客户端匹配的版本。]=]
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames 不支持当前游戏版本。

此版本专为《魔兽世界》12.1 制作。请从 CurseForge 或 Wago 安装与你的客户端匹配的版本。]=]
L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = "普通驱散由 DandersFrames 处理，首领减益 (私密光环) 由暴雪处理。推荐使用。"
L["DandersFrames Mode"] = "DandersFrames 模式"
--[[Translation missing --]]
--[[ L[ [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=] ] = [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=]--]] 
L["DandersFrames Overlay"] = "DandersFrames 叠加层"
L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "DandersFrames 叠加层处理所有可自定义的普通可驱散减益，但不包括首领减益 (私密光环)。"
L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "普通可驱散减益由 DandersFrames 叠加层显示。暴雪叠加层仅在存在首领减益 (私密光环) 时才会激活 — 私密光环对插件不可见，因此只有暴雪本身能够显示它们。"
--[[Translation missing --]]
--[[ L["DandersMover is disabled"] = "DandersMover is disabled"--]] 
L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."] = "DandersMover 已禁用。请在插件列表中重新启用它，或在框体选项中开启“启用常驻移动器”以获得基础拖动手柄。"
L["Darken Amount"] = "变暗程度"
L["Darken Behind Gradient"] = "渐变后方变暗"
L["Darken Effect"] = "变暗效果"
L["Dashed Border"] = "虚线边框"
L["Dead"] = "死亡"
L["Dead / Offline / Ghost"] = "死亡 / 离线 / 灵魂"
--[[Translation missing --]]
--[[ L["Dead / Offline / Ghost / AFK"] = "Dead / Offline / Ghost / AFK"--]] 
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "已死亡 + 战斗中：施放战复（复生等技能）"
L["Dead + Out of combat: Cast Mass Res or normal Res"] = "已死亡 + 战斗外：施放群体复活或单体复活"
L["Dead Background Color"] = "死亡背景颜色"
L["Dead/Offline Fading"] = "死亡/离线淡出"
L["Death Knight"] = "死亡骑士"
--[[Translation missing --]]
--[[ L["Death Knight Runes"] = "Death Knight Runes"--]] 
L["Debuff Bar"] = "减益进度条"
L["Debuff Blacklist"] = "减益黑名单"
L["DEBUFF BLACKLIST"] = "减益黑名单"
L["Debuff Filters"] = "减益筛选器"
L["Debuff Group"] = "减益组"
L["DEBUFF GROUPS"] = "减益组"
L["Debuff Icon"] = "减益图标"
L["Debuff Icons"] = "减益图标"
L["Debuff Icons Click-Through"] = "减益图标点击穿透"
L["Debuff rows are set up on the Debuffs tab."] = "减益行在\"减益\"标签页中设置。"
L["Debuff Tooltips"] = "减益鼠标提示"
L["Debuffs"] = "减益"
--[[Translation missing --]]
--[[ L["Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."] = "Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."--]] 
L["Debuffs applied by dungeon and raid bosses."] = "由地下城和团队副本首领施加的减益。"
L["Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."] = "仅由敌人和环境施加的减益，绝不来自玩家或其宠物。用它可以保留首领和杂兵效果，同时去除如\"心满意足\"或\"自律\"这类玩家施放造成的干扰。"
L["Debuffs Blizzard flags as high priority."] = "被暴雪标记为高优先级的减益。"
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."] = "Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."--]] 
L["Debuffs Blizzard flags as important for your role."] = "暴雪标记为对你的职责很重要的减益。"
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags to show on raid frames in combat."] = "Debuffs Blizzard flags to show on raid frames in combat."--]] 
--[[Translation missing --]]
--[[ L["Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."] = "Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."--]] 
L["Debuffs relevant during combat in a raid context."] = "团队场景下战斗中相关的减益效果。"
L["Debuffs relevant in a raid context."] = "团队场景下相关的减益效果。"
L["Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."] = "可被驱散的减益。使用下方的下拉菜单选择哪些驱散类型计入。"
L["Debuffs that can be dispelled. Which dispels count is set just below."] = "可被驱散的减益。哪些驱散类型计入由下方设置决定。"
--[[Translation missing --]]
--[[ L["Debuffs you or your pet applied. Show adds them; Hide removes them."] = "Debuffs you or your pet applied. Show adds them; Hide removes them."--]] 
L["Debuffs your current character can dispel."] = "你当前角色可以驱散的减益。"
--[[Translation missing --]]
--[[ L["debuffs your current spec can remove."] = "debuffs your current spec can remove."--]] 
L["Debuffs:"] = "减益:"
L["Debug"] = "调试"
L["debug commands"] = "调试命令"
L["Debug Console"] = "调试控制台"
L["Debug console module not loaded."] = "调试控制台模块未加载。"
L["Debug Log Export (Filtered)"] = "调试日志导出（已过滤）"
L["Debug Log Export (part %d of %d)"] = "调试日志导出 (第 %d 部分，共 %d 部分)"
L["Debug logging"] = "调试日志记录"
L["Debug logging %s"] = "调试日志记录 %s"
--[[Translation missing --]]
--[[ L["Debug logging is on"] = "Debug logging is on"--]] 
L["Debug mode %s"] = "调试模式 %s"
L["Debug Mode (print to chat)"] = "调试模式 (输出到聊天)"
L["Decimal Places"] = "小数位数"
--[[Translation missing --]]
--[[ L["Decimals"] = "Decimals"--]] 
L["Declined Text"] = "已拒绝文本"
L["Deduplication"] = "去重"
L["Default"] = "默认"
L["Default (Slot Order)"] = "预设（位置顺序）"
L["Default Frame Level"] = "默认框体层级"
L["Default Frame Strata"] = "默认框体图层"
L["Default Icon Size"] = "默认图标大小"
L["Default Scale"] = "默认缩放"
--[[Translation missing --]]
--[[ L["Default: %s"] = "Default: %s"--]] 
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "来自其他玩家的防御性增益，例如 痛苦压制 或 神圣牺牲。"
L["Defensive Filters"] = "防御技能筛选器"
L["Defensive Icon"] = "防御图标"
L["Defensive Icon Alpha"] = "防御图标透明度"
L["Defensive Icon Click-Through"] = "防御图标点击穿透"
L["Defensive Icon Tooltips"] = "防御图标鼠标提示"
L["Defensives"] = "减伤"
L["Defensives:"] = "防御技能:"
L["Del"] = "删除"
L["Delete"] = "删除"
L["Delete Binding"] = "删除绑定"
L["Delete binding for %s?"] = "删除 %s 的绑定吗？"
L["Delete Current Profile"] = "删除当前配置"
L["Delete Filter"] = "删除筛选器"
L["Delete filter \"%s\"? It will also be removed from every profile that uses it."] = "删除筛选器“%s”吗？ 它也会从所有使用它的配置中移除。"
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[删除导入的宏 '%s'？
所有使用此宏的绑定都将被移除。

(原有的魔兽世界宏不会受到影响)]=]
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[删除导入的宏 '%s'？
所有使用此宏的绑定都将被移除。

(原有的魔兽世界宏不会受到影响)]=]
L["Delete Layout"] = "删除布局"
L["Delete layout \"%s\"?"] = "删除布局 \"%s\"？"
L["Delete Macro"] = "删除宏"
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[删除宏 "%s"？
任何使用该宏的点击施法绑定将会被移除。]=]
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[删除宏 "%s"？
任何使用该宏的点击施法绑定将会被移除。]=]
L["Delete preset \"%s\"? Anything using it reverts to Default."] = "删除预设“%s”吗？ 所有使用它的项目都将恢复为默认值。"
L["Delete Profile"] = "删除配置"
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[删除配置 '%s'？
此操作不可撤销。]=]
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[删除配置 '%s'？
此操作不可撤销。]=]
L["Delete Step"] = "删除步骤"
L["Delete Template"] = "删除模板"
L["Delete template \"%s\"? Anything using it reverts to Default."] = "删除模板“%s”吗？ 所有使用它的项目都将恢复为默认值。"
L["Delete Text Element"] = "删除文本元素"
L["Delete this text element?"] = "删除此文本元素吗？"
L["Deleted Filter"] = "已删除筛选器"
L["Deleted profile: %s"] = "已删除配置: %s"
L["Demon Hunter"] = "恶魔猎手"
--[[Translation missing --]]
--[[ L["Desaturate When Dead"] = "Desaturate When Dead"--]] 
L["Desaturate When Missing"] = "缺失时去饱和"
L["Description"] = "描述"
L["Description (optional)"] = "描述（可选）"
--[[Translation missing --]]
--[[ L["Detach"] = "Detach"--]] 
--[[Translation missing --]]
--[[ L["Detached"] = "Detached"--]] 
--[[Translation missing --]]
--[[ L["Detached or attached, and latency (Player only)."] = "Detached or attached, and latency (Player only)."--]] 
L["Detailed"] = "详细"
L["dev build"] = "开发版本"
L["Dev tools (alpha/beta builds only)"] = "开发者工具 (仅限 Alpha/Beta 版本)"
L["DF Chase"] = "DF 追逐"
L["DF Dash"] = "DF 破折"
L["DF Flash"] = "DF 闪光"
L["DF Pixel"] = "DF 像素"
L["DF Proc"] = "DF 触发"
L["DF Pulsate"] = "DF 脉动"
L["DF Smooth"] = "DF 平滑"
L["DF Stops"] = "DF 节点"
--[[Translation missing --]]
--[[ L["Diagonal Pattern"] = "Diagonal Pattern"--]] 
--[[Translation missing --]]
--[[ L["Diagonal Pattern + Gloss"] = "Diagonal Pattern + Gloss"--]] 
L["Dialog"] = "对话框"
L["Different color in pandemic window"] = "在效果叠加窗口内使用不同颜色"
--[[Translation missing --]]
--[[ L["Dim on Hover"] = "Dim on Hover"--]] 
--[[Translation missing --]]
--[[ L["Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."] = "Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."--]] 
L["Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."] = "使遮罩下方的框体变暗，让驱散颜色在明亮的职业颜色或繁杂的生命值条上仍能清晰呈现。"
L["Direct API"] = "直接 API（Direct API）"
L["Direction"] = "方向"
L["Disable"] = "禁用"
L["Disable (set to false)"] = "禁用（设为 false）"
L["Disable Blizzard Party Frames"] = "禁用暴雪小队框体"
L["Disable Blizzard Raid Frames"] = "禁用暴雪团队框体"
L["Disable Buffs"] = "禁用增益"
L["Disable in Combat"] = "战斗中禁用"
L["Disable in PvP"] = "PvP时禁用"
L["Disable Only While Flying"] = "仅在飞行时禁用"
L["Disable only while flying"] = "仅在飞行时禁用"
L["Disable Overlay"] = "禁用叠加层"
L["Disable Test Mode"] = "禁用测试模式"
L["Disable this if you want to use the same profile"] = "如果你想在小队和团队之间使用相同的配置，请禁用此选项"
L["Disable While Mounted"] = "骑乘时禁用"
L["Disable while mounted/flying"] = "骑乘/飞行时禁用"
L["Disabled"] = "已禁用"
L["disabled"] = "已禁用"
L["Disabled — WoW API Change"] = "已禁用 — WoW API 变更"
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[禁用或启用暴雪框体需要重载界面才能完全生效。

是否立即重载?]=]
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[禁用或启用暴雪框体需要重载界面才能完全生效。

是否立即重载?]=]
L["Discovered"] = "已发现"
L["Disease"] = "疾病"
--[[Translation missing --]]
--[[ L["Disease debuffs, whoever can dispel them."] = "Disease debuffs, whoever can dispel them."--]] 
--[[Translation missing --]]
--[[ L["Dismiss"] = "Dismiss"--]] 
L["Dispel"] = "驱散"
L["Dispel Border Inset"] = "驱散边框内缩"
L["Dispel Detection"] = "驱散检测"
L["Dispel Overlay"] = "驱散叠加层"
L["Dispel Overlay Alpha"] = "驱散叠加层透明度"
L["Dispel overlay binds and colour resolution"] = "驱散叠加层绑定与颜色解析"
L["Dispel Overlays"] = "驱散叠加层"
L["Dispel Symbol"] = "驱散符号"
L["Dispel Text"] = "驱散文本"
--[[Translation missing --]]
--[[ L["Dispel Type"] = "Dispel Type"--]] 
L["Dispel Type Colors"] = "驱散类型颜色"
L["Dispel Type Icon"] = "驱散类型图标"
--[[Translation missing --]]
--[[ L["Dispellable"] = "Dispellable"--]] 
L["Dispellable By Me"] = "我可驱散的"
L["Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."] = "“仅我可驱散”只会点亮你当前天赋专精实际可以驱散的减益。“全部可驱散”则会点亮所有可移除的减益，包括需要他人处理的。"
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "仅我可驱散: 仅显示你能够驱散的减益。全部可驱散: 任何可被驱散的减益。"
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."] = "仅我可驱散: 仅显示你能够驱散的减益。全部可驱散: 任何可被驱散的减益。任意驱散类型: 所有带有驱散类型的减益，即便无法被驱散也一样。"
L["Dispellable Debuffs"] = "可驱散的减益"
--[[Translation missing --]]
--[[ L["Dispels"] = "Dispels"--]] 
L["Display"] = "显示"
L["Display labels above or beside each raid group."] = "在每个团队分组上方或旁边显示标签"
L["Display Mode"] = "显示模式"
L["DISPLAYS"] = "显示"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "在玩家框体上以彩色资源点显示职业特有资源 (神圣能量、真气、连击点、灵魂碎片、奥术充能、精华)"
--[[Translation missing --]]
--[[ L["Divine Spirit (Priest)"] = "Divine Spirit (Priest)"--]] 
L["DND"] = "请勿打扰"
L["Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."] = "在史诗钥石地下城中不生效。战斗中结果可能略有延迟。"
L["doesn't have a profile assigned."] = "尚未指定配置。"
L["Done"] = "完成"
L["Don't show this warning again"] = "不再显示此警告"
--[[Translation missing --]]
--[[ L["Dots Pattern"] = "Dots Pattern"--]] 
L["Down"] = "下"
L["DPS"] = "DPS"
--[[Translation missing --]]
--[[ L["DPS Blessing"] = "DPS Blessing"--]] 
L["DPS Icon Path"] = "DPS 图标路径"
L["Drag"] = "拖拽"
L["Drag to move"] = "拖动以移动"
L["Drag to reorder groups. Top = first."] = "拖动重新排序分组，顶部 = 第一"
L["Drag to reorder. Top = first."] = "拖动重新排序，顶部 = 第一"
--[[Translation missing --]]
--[[ L["Draw a dragon gripping the end of the frame on elite, rare and boss units."] = "Draw a dragon gripping the end of the frame on elite, rare and boss units."--]] 
L["Draw above frame border"] = "绘制于框体边框之上"
--[[Translation missing --]]
--[[ L["Draw the glow around the portrait too when it sits beside the frame."] = "Draw the glow around the portrait too when it sits beside the frame."--]] 
L["Drop on an anchor point to move %s"] = "拖放到锚点以移动 %s"
L["Drop on an anchor point to place %s"] = "拖放到锚点以放置 %s"
L["Druid"] = "德鲁伊"
L["Dungeons"] = "地下城"
L["Duplicate"] = "复制"
L["Duplicate Current"] = "复制当前配置"
L["Duplicated profile '%s' to '%s'."] = "已将配置 '%s' 复制为 '%s'。"
L["Duration"] = "持续时间"
L["Duration & stack display"] = "持续时间与层数显示"
L["Duration Anchor"] = "持续时间锚点"
L["Duration Bar"] = "持续时间条"
L["Duration Color"] = "持续时间颜色"
L["Duration Font"] = "持续时间字体"
L["Duration Format"] = "持续时间格式"
L["Duration in seconds for the Pull Timer quick action."] = "拉怪倒计时快捷操作的持续时间（秒）。"
L["Duration Offset X"] = "持续时间 X 偏移"
L["Duration Offset Y"] = "持续时间 Y 偏移"
L["Duration Outline"] = "持续时间描边"
L["Duration Position"] = "持续时间位置"
L["Duration Scale"] = "持续时间缩放"
L["Duration Text"] = "持续时间文本"
L["Duration Text Color"] = "持续时间文字颜色"
L["Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."] = "每个显示项都会在自己的页面上选取所用的筛选器 — 增益进度条、防御图标以及光环设计器组。此处列出的是当前正在使用它的所有位置，涵盖小队和团队。"
--[[Translation missing --]]
--[[ L["Each frame keeps its own size and style."] = "Each frame keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Each frame places it on its own. Moving it on one frame leaves the other alone."] = "Each frame places it on its own. Moving it on one frame leaves the other alone."--]] 
L["Echo to Chat"] = "输出到聊天"
L["Edge Glow (All Sides)"] = "边缘发光 (四周)"
L["Edit"] = "编辑"
L["Edit Binding"] = "编辑绑定"
--[[Translation missing --]]
--[[ L["Edit Cooldowns"] = "Edit Cooldowns"--]] 
L["Edit Copy"] = "编辑副本"
--[[Translation missing --]]
--[[ L["Edit in Mover"] = "Edit in Mover"--]] 
L["Edit Layout"] = "编辑布局"
L["Edit Layout Range"] = "编辑布局范围"
--[[Translation missing --]]
--[[ L["Edit link"] = "Edit link"--]] 
L["Edit Macro"] = "编辑宏"
L["Edit Settings"] = "编辑设置"
L["Edit Steps"] = "编辑步"
L["Edit this filter"] = "编辑此筛选器"
--[[Translation missing --]]
--[[ L["Edit this list"] = "Edit this list"--]] 
L["Editing"] = "编辑中"
L["Editing built-in filter"] = "正在编辑内置筛选器"
L["Editing custom filter"] = "正在编辑自定义筛选器"
L["Editing:"] = "编辑中:"
L["Editing: %s"] = "编辑中: %s"
L["Edits apply there too."] = "编辑也会应用到那里。"
L["Effects"] = "视听效果"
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
L["Ellipsis"] = "省略号"
L["Ellipsis (...)"] = "省略号 (...)"
L["Empty import string"] = "导入字符串为空"
--[[Translation missing --]]
--[[ L["Empty Pip"] = "Empty Pip"--]] 
L["Enable"] = "启用"
L["Enable (set to true)"] = "启用（设为 true）"
L["Enable AFK Icon"] = "启用暂离图标"
L["Enable Alert When Expiring"] = "启用即将到期警报"
L["Enable Anyway"] = "仍然启用"
L["Enable Aura Designer"] = "启用光环设计器"
L["Enable BG Carrier Icon"] = "启用战场搬运者图标"
L["Enable Binding Tooltips"] = "启用按键绑定鼠标提示"
L["Enable Boss Debuffs"] = "启用首领减益"
L["Enable Buff Tooltips"] = "启用增益鼠标提示"
L["Enable Buff-Dropped Sound"] = "启用增益消失音效"
L["Enable Buffs"] = "启用增益"
--[[Translation missing --]]
--[[ L["Enable Cast Bar"] = "Enable Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Enable Class Power"] = "Enable Class Power"--]] 
L["Enable Class Power Pips"] = "启用职业资源点"
L["Enable Combat Icon"] = "启用战斗图标"
L["Enable Custom Sorting"] = "启用自定义排序"
L["Enable Dead Fade"] = "启用死亡淡出"
L["Enable Debuff Tooltips"] = "启用减益鼠标提示"
L["Enable Debug Logging"] = "启用调试日志"
L["Enable Defensive Icon"] = "启用防御图标"
L["Enable Defensive Icon Tooltips"] = "启用防御图标鼠标提示"
L["Enable Dispel Overlay"] = "启用驱散叠加层"
L["Enable Duration Bar"] = "启用持续时间条"
L["Enable Element-Specific Alpha"] = "启用元素特定透明度"
L["Enable Expiring"] = "启用到期效果"
L["Enable Expiring Indicators"] = "启用即将过期指示器"
L["Enable Frame Border Overlay"] = "启用框体边框叠加层"
--[[Translation missing --]]
--[[ L["Enable Frame Fade"] = "Enable Frame Fade"--]] 
L["Enable Frame Tooltips"] = "启用框体鼠标提示"
L["Enable Group Labels"] = "启用分组标签"
L["Enable Heal Prediction"] = "启用治疗预测"
L["Enable Health Threshold Fade"] = "启用生命阈值淡出"
L["Enable Leader Icon"] = "启用队长图标"
L["Enable Missing Buff Icon"] = "启用缺失增益图标"
L["Enable Missing Trigger"] = "启用缺失触发"
L["Enable Nicknames"] = "启用昵称"
L["Enable Offscreen Nameplates"] = "启用屏幕外姓名板"
L["Enable Overlay"] = "启用叠加层"
L["Enable Party Frames"] = "启用小队框体"
L["Enable Permanent Mover"] = "启用常驻移动器"
L["Enable Personal Targeted Spells"] = "启用个人目标法术"
L["Enable Pet Frames"] = "启用宠物框体"
L["Enable Phased Icon"] = "启用跨位面图标"
L["Enable Ping Icon"] = "启用信号图标"
--[[Translation missing --]]
--[[ L["Enable Power Infusion Helper"] = "Enable Power Infusion Helper"--]] 
L["Enable Raid Auto-Switching Layouts"] = "启用团队模式自动切换布局"
L["Enable Raid Frames"] = "启用团队框体"
L["Enable Raid Role Icon"] = "启用团队职责图标"
L["Enable Raid Target Icon"] = "启用团队标记图标"
L["Enable Ready Check Icon"] = "启用就位确认图标"
L["Enable Resource Bar"] = "启用资源条"
L["Enable Resurrection Icon"] = "启用复活图标"
L["Enable Resurrection Icon Tooltips"] = "启用复活图标鼠标提示"
L["Enable Sound Alert"] = "启用声音警告"
L["Enable Spec Auto-Switch"] = "启用专精自动切换"
L["Enable Stack-Gained Sound"] = "启用层数获得音效"
L["Enable Status Text"] = "启用状态文本"
L["Enable Summon Icon"] = "启用召唤图标"
L["Enable Target Marker Icon"] = "启用目标标记图标"
--[[Translation missing --]]
--[[ L["Enable Targeted List"] = "Enable Targeted List"--]] 
L["Enable Targeted Spells"] = "启用目标法术"
L["Enable Test Mode"] = "启用测试模式"
L["Enable Text Designer"] = "启用文本设计器"
L["Enable the checkbox above to use"] = "勾选上方复选框以使用"
L["Enable those only while reproducing a layout or sorting bug."] = "仅在复现布局或排序问题时启用这些选项。"
L["Enable Vehicle Icon"] = "启用载具图标"
L["enabled"] = "启用"
L["Enabled"] = "启用"
L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "已启用的筛选器会合并生效 — 匹配任意一个所选筛选器的增益都会显示。"
L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "已启用的筛选器会合并生效 — 匹配任意一个所选筛选器的减益都会显示。"
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[启用: 玩家按团队分组 (1-8) 组织。
禁用: 所有玩家在一个平铺网格中。]=]
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[启用: 玩家按团队分组 (1-8) 组织。
禁用: 所有玩家在一个平铺网格中。]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[启用或禁用某个框体模式需要重载界面才能生效。

是否立即重载?]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[启用或禁用某个框体模式需要重载界面才能生效。

是否立即重载?]=]
L["End"] = "末尾"
L["END"] = "末尾"
L["End (Right/Bottom)"] = "末尾 (右/下)"
L["End of Group"] = "分组末尾"
L["Ends with"] = "后缀"
L["Ends with: matches any character whose name ends with this text."] = "后缀：匹配名称以该文本结尾的任何角色。"
L["Energy"] = "能量"
L["Enter a layout name"] = "输入布局名称"
L["Enter a profile name"] = "输入一个配置名称"
L["Enter a spell name above..."] = "在上方输入法术名称..."
L["Enter a valid spell ID."] = "请输入有效的法术 ID。"
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "输入任意法术 ID 进行距离检查，按回车应用，留空使用下拉选择"
L["Enter name for copy of '%s':"] = "请输入 '%s' 的副本名称："
L["Enter new name for '%s':"] = "请输入 '%s' 的新名称："
L["Enter new profile name:"] = "请输入新的配置名称："
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "输入 WoW 材质路径 (文件扩展名会自动去除)，留空则使用 DF 图标作为备选"
L["Equipment Slots"] = "装备栏位"
L["Error: %s"] = "错误: %s"
L["Errors Only"] = "仅错误"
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
L["Evoker"] = "唤魔师"
L["Exact name"] = "精确名称"
L["Exact: matches only this character. Add a realm as Name-Realm."] = "精确名称：对角色进行完整匹配。添加其所在服务器形如 名称-服务器。"
L["Exclamation Mark"] = "感叹号"
L["Exclude Self"] = "排除自己"
L["Exit Editing"] = "退出编辑"
--[[Translation missing --]]
--[[ L["Expand All"] = "Expand All"--]] 
L["Expand sections to toggle features. Click label text to jump to its settings page."] = "展开选项卡可切换功能。点击标签文字可跳转至对应的设置页面。"
L["Expiration"] = "到期"
L["Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."] = "“到期”和“效果叠加窗口”均设置为“着色”。两者覆盖相同区域，因此只会显示其中一个效果。"
L["Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."] = "“到期”和“效果叠加窗口”都会在此内缩值处绘制边框。请为其中一个设置不同的内缩值，以便两者同时可见。"
L["Expire Alert"] = "过期警告"
L["Expiring"] = "过期提醒"
L["Expiring Alpha"] = "即将到期透明度"
L["Expiring Alpha Override"] = "即将到期透明度覆写"
L["Expiring Animation"] = "到期动画"
L["Expiring Animation Frequency"] = "到期动画频率"
L["Expiring Border Alpha"] = "到期边框透明度"
L["Expiring Border Color"] = "到期边框颜色"
L["Expiring Border Inset"] = "到期边框内缩"
L["Expiring Border Thickness"] = "到期边框粗细"
L["Expiring Color"] = "过期颜色"
L["Expiring Color Override"] = "过期时进行着色覆盖"
L["Expiring Effects"] = "到期效果"
L["Expiring Fill Color"] = "到期填充颜色"
L["Expiring Indicator"] = "即将过期指示器"
L["Expiring indicator tracks the trigger with the least time remaining."] = "过期指示器追踪剩余时间最少的触发器。"
L["Expiring indicator tracks the trigger with the most time remaining."] = "过期指示器追踪剩余时间最多的触发器。"
L["Expiring Threshold (%)"] = "过期阈值 (%)"
L["Expiring Threshold (seconds)"] = "过期阈值 (秒)"
L["Export"] = "导出"
L["Export Failed"] = "导出失败"
L["Export failed. Please try again or check for errors."] = "导出失败。请重试或检查错误。"
L["Export failed: %s"] = "导出失败: %s"
L["Export Filter"] = "导出筛选器"
L["Export for"] = "导出给"
L["Export Profile"] = "导出配置"
L["Export Settings"] = "导出设置"
L["Export Wizard"] = "导出向导"
--[[Translation missing --]]
--[[ L["Exports your active click-cast profile: %s"] = "Exports your active click-cast profile: %s"--]] 
L["External"] = "外部"
L["External API callback fires (OnFramesSorted, etc.)"] = "外部 API 回调触发 (OnFramesSorted 等)"
L["External Defensives"] = "外部防御技能"
L["Externals First"] = "外部防御技能优先"
L["Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."] = "外部防御技能优先: 他人对该玩家施放的防御技能优先显示，自己施放的排在最后。最紧急: 剩余时间最短的优先显示。"
L["Faction"] = "阵营"
--[[Translation missing --]]
--[[ L["Fade Color"] = "Fade Color"--]] 
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "当单位生命值高于设置的阈值时淡出框体或元素 (例如 100% 或 80%)"
L["Fade Out Duration"] = "淡出持续时间"
--[[Translation missing --]]
--[[ L["Fade Spirit of Redemption"] = "Fade Spirit of Redemption"--]] 
--[[Translation missing --]]
--[[ L["Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."] = "Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."--]] 
--[[Translation missing --]]
--[[ L["Fade the Zs in and out. Off shows them still."] = "Fade the Zs in and out. Off shows them still."--]] 
--[[Translation missing --]]
--[[ L["Fade When Out of Range"] = "Fade When Out of Range"--]] 
L["Fading"] = "淡出"
--[[Translation missing --]]
--[[ L["Failed"] = "Failed"--]] 
L["Failed to decode import data"] = "解码导入数据失败"
L["Failed to install hook (already hooked or API not available)"] = "安装钩子失败 (已被挂钩或 API 不可用)"
L["Favourite"] = "收藏"
L["FD"] = "假死"
--[[Translation missing --]]
--[[ L["Fill and Cover Corners"] = "Fill and Cover Corners"--]] 
--[[Translation missing --]]
--[[ L["Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."] = "Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."--]] 
L["Fill Color"] = "填充颜色"
--[[Translation missing --]]
--[[ L["Fill counter-clockwise."] = "Fill counter-clockwise."--]] 
L["Fill Direction"] = "填充方向"
L["Fill Pulsate"] = "填充脉动"
--[[Translation missing --]]
--[[ L["Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."] = "Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."--]] 
L["Filter"] = "筛选器"
L["Filter Designer"] = "筛选器设计器"
L["Filter Group"] = "筛选器组"
L["Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."] = "筛选器组与减益组。它们的图标来自筛选器整体匹配，而非逐个手动放置，因此只能通过提示框查看每个图标具体代表什么。"
--[[Translation missing --]]
--[[ L["Filter imported: %s. Find it in the Filter Designer."] = "Filter imported: %s. Find it in the Filter Designer."--]] 
L["Filter Name"] = "筛选器名称"
L["Filter registry: custom filter import, scrub and reference rewrites"] = "筛选器注册表: 自定义筛选器导入、清理与引用重写"
--[[Translation missing --]]
--[[ L["Filter: %s"] = "Filter: %s"--]] 
--[[Translation missing --]]
--[[ L["Filters"] = "Filters"--]] 
L["FILTERS"] = "筛选器"
L["Finish"] = "完成"
--[[Translation missing --]]
--[[ L["Finish editing the auto layout first."] = "Finish editing the auto layout first."--]] 
--[[Translation missing --]]
--[[ L["First frame"] = "First frame"--]] 
--[[Translation missing --]]
--[[ L["First Name"] = "First Name"--]] 
--[[Translation missing --]]
--[[ L["First Name + Last Initial"] = "First Name + Last Initial"--]] 
L["First Party Frame"] = "第一个小队框体"
L["First question"] = "第一个问题"
L["First Raid Frame"] = "第一个团队框体"
L["First Unit"] = "第一个单位"
--[[Translation missing --]]
--[[ L["Fit Inside"] = "Fit Inside"--]] 
--[[Translation missing --]]
--[[ L["Fit to Bar"] = "Fit to Bar"--]] 
--[[Translation missing --]]
--[[ L["FIX"] = "FIX"--]] 
L["Fixed"] = "固定"
L["Fixed at 20 players (Mythic)"] = "固定为 20 名玩家（史诗难度）"
--[[Translation missing --]]
--[[ L["Fixed Health"] = "Fixed Health"--]] 
L["Flash"] = "闪光"
L["Flash Speed"] = "闪光速度"
--[[Translation missing --]]
--[[ L["Flat"] = "Flat"--]] 
L["Flat Grid Settings"] = "平铺网格设置"
L["Flat raid layout and sorting"] = "扁平化团队布局与排序"
--[[Translation missing --]]
--[[ L["Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."] = "Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."--]] 
L["Floating Bar"] = "浮动条"
L["Floating Bar Anchor"] = "浮动条锚点"
L["Floating Bar Position"] = "浮动条位置"
L["Focus"] = "集中值"
--[[Translation missing --]]
--[[ L["FOCUS"] = "FOCUS"--]] 
L["Focus → Mouseover → Target"] = "焦点 → 鼠标悬停 → 目标"
--[[Translation missing --]]
--[[ L["Focus Target"] = "Focus Target"--]] 
--[[Translation missing --]]
--[[ L["Focus Target can only be Blizzard when Focus is."] = "Focus Target can only be Blizzard when Focus is."--]] 
L["Follow"] = "跟随"
--[[Translation missing --]]
--[[ L["Follow the Frame"] = "Follow the Frame"--]] 
--[[Translation missing --]]
--[[ L["Follow Triggers"] = "Follow Triggers"--]] 
--[[Translation missing --]]
--[[ L["Following the Triggers tab. Changing one of these stops that."] = "Following the Triggers tab. Changing one of these stops that."--]] 
L["Follows one of your filters"] = "跟随你的其中一个筛选器"
L["Font"] = "字体"
L["Font Outline"] = "字体描边"
L["Font Settings"] = "字体设置"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "以文本显示的图标的字体设置 (召唤、复活、暂离等)"
L["Font Size"] = "字体大小"
L["Font sizes are not changed. Adjust sizes in each element's page."] = "不会更改字体大小。请在每个元素自己的页面中调整大小。"
L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "设置面板所使用的字体。不影响游戏内的框体文本——相关文本请使用生命值文本、名字文本和状态文本页面。"
L["Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."] = "此设置面板所使用的字体。不影响游戏内框体文本 — 如需调整框体文本，请使用文本设计器。"
--[[Translation missing --]]
--[[ L["Fonts"] = "Fonts"--]] 
--[[Translation missing --]]
--[[ L["Fonts, colors and integrations"] = "Fonts, colors and integrations"--]] 
L["for all your loadouts."] = "适用于你所有的天赋方案。"
L["For expiry colour, set the %s in Appearance."] = "如需设置到期颜色，请在“外观”中设置 %s。"
L["For expiry colour, set the %s in Texture & Colors."] = "如需设置到期颜色，请前往“材质与颜色”设置 %s。"
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "用于需要 @cursor、@mouseover 等的物品/宏，会占用按键绑定并阻止动作条使用"
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "适用于姓名板和世界单位。%s不适用于动作条绑定。%s"
--[[Translation missing --]]
--[[ L["For NPCs Use"] = "For NPCs Use"--]] 
L["Format"] = "格式"
L["Frame"] = "框体"
L["Frame Alpha"] = "框体透明度"
L["Frame Alpha (Above Threshold)"] = "框体透明度 (高于阈值)"
L["Frame Alpha (Out of Range)"] = "框体透明度 (超出距离)"
L["Frame Alpha (Out of Range, In Combat)"] = "框体透明度 (超出距离，战斗中)"
L["Frame Alpha (Out of Range, Out of Combat)"] = "框体透明度 (超出距离，非战斗中)"
--[[Translation missing --]]
--[[ L["Frame Alpha (Spirit of Redemption)"] = "Frame Alpha (Spirit of Redemption)"--]] 
L["Frame Border Overlay"] = "框体边框叠加层"
L["Frame Count"] = "框体数量"
L["Frame Display"] = "框体显示"
L["Frame Fade"] = "框体渐隐"
L["Frame Growth"] = "框体增长"
L["Frame Height"] = "框体高度"
L["Frame Layout"] = "框体布局"
L["Frame Level"] = "框体层级"
L["Frame Level Offset"] = "框体层级偏移"
L["Frame Modes"] = "框体模式"
L["Frame opacity when health is above the threshold."] = "生命值高于阈值时的框体透明度"
L["Frame opacity while you are out of combat. The preview shows this value while you configure it."] = "非战斗状态下的框体不透明度。配置过程中预览将展示此数值。"
L["Frame Padding"] = "框体内边距"
L["FRAME PREVIEW"] = "框体预览"
L["Frame Scale"] = "框体缩放"
L["Frame Size"] = "框体大小"
L["Frame size, spacing, growth direction, container resize"] = "框体大小、间距、增长方向、容器调整大小"
--[[Translation missing --]]
--[[ L["Frame Source"] = "Frame Source"--]] 
L["Frame Spacing"] = "框体间距"
L["Frame Strata"] = "框体层级"
L["Frame Style"] = "框体样式"
L["Frame Tooltips"] = "框体鼠标提示"
L["Frame Type"] = "框体类型"
L["Frame Width"] = "框体宽度"
L["Frame-Level Effect"] = "框体层级效果"
L["FRAME-LEVEL EFFECTS"] = "框体层级效果"
--[[Translation missing --]]
--[[ L["Frames"] = "Frames"--]] 
L["Frames & Layout"] = "框体与布局"
--[[Translation missing --]]
--[[ L["Frames are unlocked"] = "Frames are unlocked"--]] 
L["Frames centered on screen."] = "框体已在屏幕上居中。"
L["Frames Grow From"] = "框体增长方向"
L["Frames locked."] = "框体已锁定。"
L["Frames unlocked. Drag to move, right-click to lock."] = "框体已解锁。拖动可移动，右键锁定。"
L["Frames: %s"] = "框体：%s"
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[检测到 FrameSort 插件。启用以允许 FrameSort 控制框体排序。

%s实验功能：%s 此功能为新增功能，在某些情况下可能无法完美运行。请反馈任何问题。]=]
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[检测到 FrameSort 插件。启用以允许 FrameSort 控制框体排序。

%s实验功能：%s 此功能为新增功能，在某些情况下可能无法完美运行。请反馈任何问题。]=]
L["FrameSort addon integration"] = "FrameSort 插件集成"
L["FrameSort Integration"] = "FrameSort 集成"
--[[Translation missing --]]
--[[ L["Friendly"] = "Friendly"--]] 
L["Friendly Boss NPCs"] = "友方首领 NPC"
L["Friendly Only"] = "仅友方目标"
L["Friends"] = "好友"
L["From a Filter"] = "来自筛选器"
--[[Translation missing --]]
--[[ L["From Any Player"] = "From Any Player"--]] 
L["From Center"] = "从中心"
L["Full"] = "完整"
--[[Translation missing --]]
--[[ L["Full changelog"] = "Full changelog"--]] 
L["Full customisation. Does not cover boss debuffs (private auras)."] = "完全自定义。不涵盖首领减益 (私密光环)。"
L["Full Frame"] = "整个框体"
--[[Translation missing --]]
--[[ L["Full Name"] = "Full Name"--]] 
L["Fully Combat Safe: Frames will update normally during combat."] = "完全战斗安全: 框体在战斗中正常更新"
L["Fury"] = "恶魔之怒"
L["G1"] = "G1"
L["Gaining Aggro Text"] = "获得仇恨文本"
L["Game Default"] = "游戏默认"
L["Gap"] = "间距"
L["Gap between one column of groups and the column beside it."] = "一列小组与相邻一列之间的间距。"
L["Gap between one group and the next along the same row."] = "同一行中相邻两个小组之间的间距。"
L["Gap between one group and the next down the same column."] = "同一列中相邻两个小组之间的间距。"
L["Gap between one row of groups and the row below it."] = "一行小组与下方一行之间的间距。"
L["Gap Between Pips"] = "资源点间距"
L["General"] = "常规"
L["General Import"] = "常规导入"
L["General Imports"] = "常规导入"
L["Generate Export String"] = "生成配置字符串"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "拥有独立的边框叠加层，多个自定义边框可同时显示。"
L["Ghost"] = "灵魂"
L["Give this aura its own border"] = "为此光环设置独立边框"
L["Global"] = "全局"
--[[Translation missing --]]
--[[ L["GLOBAL"] = "GLOBAL"--]] 
L["Global Defaults"] = "全局默认值"
L["Global Font Settings"] = "全局字体设置"
L["Global Fonts"] = "全局字体"
L["Global Frame Fade"] = "全局框体渐隐"
L["Global Keybind:"] = "全局按键绑定:"
L["Global: "] = "全局: "
--[[Translation missing --]]
--[[ L["Global: %s"] = "Global: %s"--]] 
--[[Translation missing --]]
--[[ L["Gloss"] = "Gloss"--]] 
L["Glow"] = "发光"
L["Glow (ADD)"] = "发光 (ADD)"
L["Glow Alpha"] = "发光透明度"
L["Glow Color"] = "发光颜色"
--[[Translation missing --]]
--[[ L["Glow Important Spells"] = "Glow Important Spells"--]] 
L["Glow Style"] = "发光样式"
L["Glyph"] = "雕文"
L["Go Back"] = "返回"
L["Goes to: %s"] = "跳转至: %s"
L["Gradient"] = "渐变"
L["Gradient Color Alpha"] = "渐变颜色透明度"
L["Gradient Direction"] = "渐变方向"
L["Gradient End Color"] = "渐变结束颜色"
L["Gradient End Colour"] = "渐变结束颜色"
L["Gradient Intensity"] = "渐变强度"
L["Gradient Opacity"] = "渐变不透明度"
L["Gradient Position"] = "渐变位置"
L["Gradient Size"] = "渐变大小"
L["Gradient Start Color"] = "渐变起始颜色"
L["Gradient Start Colour"] = "渐变起始颜色"
L["Gray"] = "灰色"
L["Green"] = "绿色"
L["Grid"] = "网格"
L["Grid Alignment"] = "网格对齐"
L["Grid Layout"] = "网格布局"
--[[Translation missing --]]
--[[ L["Grid Pattern"] = "Grid Pattern"--]] 
L["Grid Size"] = "网格大小"
L["Group"] = "分组"
L["Group %d"] = "第 %d 组"
L["Group %d Slot %d"] = "第 %d 组 第 %d 位"
L["Group %d Slot %d (header)"] = "第 %d 组 第 %d 位 (标题栏)"
L["Group 1"] = "分组 1"
L["Group Alignment"] = "组对齐方式"
L["Group composition changes, throttling, sorting decisions"] = "组成员变化、节流、排序决策"
L["Group Display Order"] = "分组显示顺序"
L["Group Frames"] = "分组框体"
L["Group Labels"] = "分组标签"
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[平铺网格布局中不可用分组标签。

在框体设置中启用「使用分组布局」
以使用分组标签。]=]
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[平铺网格布局中不可用分组标签。

在框体设置中启用「使用分组布局」
以使用分组标签。]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[分组标签仅适用于团队框体。

使用设置面板顶部的切换按钮
切换到团队模式以配置分组标签。]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[分组标签仅适用于团队框体。

使用设置面板顶部的切换按钮
切换到团队模式以配置分组标签。]=]
L["Group Layout Settings"] = "分组布局设置"
L["GROUP NAME"] = "分组名称"
L["Group Number"] = "组编号"
L["Group Position"] = "分组位置"
--[[Translation missing --]]
--[[ L["Group Roles"] = "Group Roles"--]] 
L["Group Roster"] = "队伍名单"
L["Group Settings"] = "分组设置"
L["Group Spacing"] = "分组间距"
L["Group Visibility"] = "分组可见性"
L["Group X Offset"] = "分组 X 偏移"
L["Group Y Offset"] = "分组 Y 偏移"
L["Groups"] = "组"
L["Groups Anchor"] = "分组锚点"
L["Groups Before Wrap"] = "换行前的组数"
L["Groups Grow From"] = "分组增长方向"
L["Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."] = "按类别 (首领、控制、可驱散等) 批量选取的减益组，而非逐个法术单独选取。"
L["Groups Per Column"] = "每列分组数"
L["Groups Per Row"] = "每行队伍数"
--[[Translation missing --]]
--[[ L["Groups without assigned roles show everyone."] = "Groups without assigned roles show everyone."--]] 
L["Grow"] = "增长方向"
L["GROWTH"] = "增长方向"
L["Growth"] = "增长"
L["Growth Direction"] = "增长方向"
L["GUI reset to default size, scale, and position."] = "界面已重置为默认大小、缩放和位置。"
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "引导式设置，用于配置在框体上显示哪些增益和减益效果。"
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "引导式设置，用于配置高亮首领减益效果的框体边框叠加层。"
L["Guild"] = "公会"
--[[Translation missing --]]
--[[ L["Half"] = "Half"--]] 
L["Handle Color"] = "控件颜色"
L["Handle Height"] = "控件高度"
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "只有将鼠标悬停在控件位置时可见，且拥有平滑的淡入淡出效果。"
L["Handle Position"] = "控件位置"
L["Handle Width"] = "控件宽度"
L["Harmful"] = "有害"
L["Has Aggro Text"] = "拥有仇恨文本"
--[[Translation missing --]]
--[[ L["Have a Hostile Target"] = "Have a Hostile Target"--]] 
--[[Translation missing --]]
--[[ L["Have a Target"] = "Have a Target"--]] 
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[同时启用多个点击施法插件可能会导致冲突和发生异常行为。

%s请自行承担风险！%s]=]
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[同时启用多个点击施法插件可能会导致冲突和发生异常行为。

%s请自行承担风险！%s]=]
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = "遇到增益或减益效果的问题？运行向导以获取帮助。"
L["Header show/hide and state-driver changes"] = "标题栏显示/隐藏与状态驱动器变更"
L["Heal Absorb"] = "治疗吸收"
L["Heal Absorb Amount"] = "治疗吸收量"
L["Heal Prediction"] = "治疗预测"
L["Heal Prediction Color"] = "治疗预测颜色"
L["Healer"] = "治疗者"
--[[Translation missing --]]
--[[ L["Healer Blessing"] = "Healer Blessing"--]] 
L["Healer Icon Path"] = "治疗图标路径"
L["Healers"] = "治疗者"
L["Healing"] = "治疗"
L["Health"] = "生命"
L["Health Bar"] = "生命条"
L["Health Bar Alpha"] = "生命条透明度"
L["Health Bar Color"] = "生命条颜色"
L["Health Bar Texture"] = "生命条材质"
L["Health bar value writes, including Reduced Max Health"] = "生命值条数值写入，包括“最大生命值降低”"
--[[Translation missing --]]
--[[ L["Health colour mode, so Target can colour by reaction."] = "Health colour mode, so Target can colour by reaction."--]] 
L["Health Deficit"] = "缺失生命值"
L["Health Format"] = "生命值格式"
L["Health Gradient"] = "生命值渐变"
L["Health Text"] = "生命值文本"
L["Health Text Alpha"] = "生命值文本透明度"
L["Health Text Anchor"] = "生命值文本锚点"
L["Health Text Color"] = "生命值文本颜色"
L["Health Threshold (%)"] = "生命阈值 (%)"
L["Health Threshold Fading"] = "生命阈值淡出"
L["Health X Offset"] = "生命值 X 偏移"
L["Health Y Offset"] = "生命值 Y 偏移"
L["Height"] = "高度"
L["Height / Thickness"] = "高度 / 厚度"
--[[Translation missing --]]
--[[ L["Height, colours, texture, interrupt marker."] = "Height, colours, texture, interrupt marker."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours, background."] = "Height, texture, colours, background."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours."] = "Height, texture, colours."--]] 
--[[Translation missing --]]
--[[ L["Hello, %s"] = "Hello, %s"--]] 
L["Helpful"] = "有益"
L["Here's what we'll set up:"] = "这将会进行设置："
L["Hex"] = "十六进制"
L["Hidden"] = "隐藏"
--[[Translation missing --]]
--[[ L["Hide"] = "Hide"--]] 
L["Hide % Symbol"] = "隐藏百分比符号"
L["Hide Above (seconds)"] = "隐藏阈值 (秒)"
L["Hide Above Threshold"] = "剩余时间大于阈值时隐藏"
--[[Translation missing --]]
--[[ L["Hide and Reload"] = "Hide and Reload"--]] 
L["Hide Auras"] = "隐藏光环"
L["Hide Blizzard Party Frames"] = "隐藏暴雪小队框体"
--[[Translation missing --]]
--[[ L["Hide Blizzard Player Cast Bar"] = "Hide Blizzard Player Cast Bar"--]] 
L["Hide Blizzard Player Frame"] = "隐藏暴雪玩家框体"
L["Hide Blizzard Raid Frames"] = "隐藏暴雪团队框体"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "如果增益效果已在“减伤条”或“光环设计器”中显示，则从增益条中隐藏。"
L["Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."] = "隐藏总持续时间超过阈值的增益 — 例如持续一小时的食物和药水增益。启用此选项时，没有持续时间的增益 (永久光环) 也会一并隐藏。"
L["Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."] = "隐藏没有持续时间的增益，例如持续到被取消为止的光环。“隐藏长时间增益”启用时也会一并隐藏这些增益。"
L["Hide Casts Targeting You"] = "隐藏以你为目标的施法"
L["Hide Cooldown Swipe"] = "隐藏冷却旋转"
L["Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."] = "隐藏总持续时间超过阈值的减益。启用此选项时，没有持续时间的减益 (永久光环) 也会一并隐藏。"
--[[Translation missing --]]
--[[ L["Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."] = "Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."--]] 
L["Hide Drag Overlay"] = "隐藏拖动叠加层"
L["Hide duplicate buffs"] = "隐藏重复的增益"
L["Hide Duplicate Buffs"] = "隐藏重复的增益"
L["Hide Duplicate Debuffs"] = "隐藏重复的减益"
--[[Translation missing --]]
--[[ L["Hide Duplicates Between Groups"] = "Hide Duplicates Between Groups"--]] 
L["Hide Duration Above Threshold"] = "超过阈值时隐藏持续时间"
L["Hide Duration on Permanent Auras"] = "隐藏永久光环的持续时间"
L["Hide from Main Frames"] = "在主框体中隐藏"
L["Hide from Main Frames Tooltip"] = "在主框体提示框中隐藏"
L["Hide Icon (Text Only)"] = "隐藏图标（只显示文字）"
L["Hide in Combat"] = "战斗中隐藏"
L["Hide In Combat"] = "战斗中隐藏"
L["Hide Intro Flash"] = "隐藏开场闪光"
L["Hide items when 0"] = "为 0 时隐藏项目"
L["Hide Legacy Text"] = "隐藏旧版文本"
L["Hide Long Buffs"] = "隐藏长时间增益"
L["Hide Long Debuffs"] = "隐藏长时间减益"
L["Hide Longer Than (minutes)"] = "隐藏长于此时长 (分钟)"
--[[Translation missing --]]
--[[ L["Hide Longer Than (seconds)"] = "Hide Longer Than (seconds)"--]] 
L["Hide Mover"] = "隐藏移动锚点"
--[[Translation missing --]]
--[[ L["Hide notice"] = "Hide notice"--]] 
L["Hide on Tanks"] = "在坦克身上隐藏"
--[[Translation missing --]]
--[[ L["Hide Out of Combat"] = "Hide Out of Combat"--]] 
L["Hide Out-of-Combat Casts"] = "隐藏非战斗施法"
L["Hide Permanent Auras"] = "隐藏永久光环"
L["Hide raid buffs from buff bar"] = "从增益栏隐藏团队增益"
L["Hide Raid Buffs from Buff Bar"] = "在增益条中隐藏团队增益"
--[[Translation missing --]]
--[[ L["Hide rows remove debuffs either way."] = "Hide rows remove debuffs either way."--]] 
L["Hide Self from Party Frames"] = "从小队框体中隐藏自己"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "在框体中隐藏特定的增益效果和减益效果。点击一个法术可加入至黑名单。被列入黑名单的光环将不会出现在增益效果条或光环设计器的指示器中。"
L["Hide Status Icons"] = "隐藏状态图标"
L["hide test frames"] = "隐藏测试框体"
L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "隐藏单位框体上内置的名字/生命值/状态文本，使仅有文本设计器元素渲染。用于测试 — 关闭后将恢复你现有的文本组件。"
--[[Translation missing --]]
--[[ L["Hide tip"] = "Hide tip"--]] 
L["Hide Tooltip on Mouseover"] = "鼠标悬停时隐藏提示"
--[[Translation missing --]]
--[[ L["Hide warning"] = "Hide warning"--]] 
--[[Translation missing --]]
--[[ L["Hide When"] = "Hide When"--]] 
L["Hide when 0"] = "为 0 时隐藏"
--[[Translation missing --]]
--[[ L["Hide When Empty"] = "Hide When Empty"--]] 
--[[Translation missing --]]
--[[ L["Hide When Not Casting"] = "Hide When Not Casting"--]] 
--[[Translation missing --]]
--[[ L["Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."] = "Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."--]] 
L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "隐藏并取消注册默认暴雪小队框体上的所有事件，使其不再消耗性能。"
L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "隐藏并取消注册默认暴雪团队框体上的所有事件，使其不再消耗性能。"
L["Hides Blizzard frames but keeps them active for aura filtering."] = "隐藏暴雪框体但保持其活跃以进行光环过滤"
L["Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."] = "隐藏已在其他位置显示的增益 — 例如由光环设计器指示器或防御进度条显示的 — 以避免重复出现。"
L["Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."] = "隐藏光环设计器组已经显示的减益，以避免重复出现。"
L["Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."] = "隐藏闲置 NPC 站立时随意施放的环境法术: 无目标的施法，来自不处于战斗状态的敌人。指向你或队伍成员的施法始终会显示，因此团灭再开的首个施法绝不会被隐藏。"
--[[Translation missing --]]
--[[ L["Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."] = "Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."--]] 
L["Hides the default Blizzard player portrait and health bar."] = "隐藏默认的暴雪玩家头像和生命条"
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "战斗中隐藏控件。若禁用，控件会变色以表示已锁定。"
--[[Translation missing --]]
--[[ L["Hiding %d"] = "Hiding %d"--]] 
L["High"] = "高"
L["High Health (100%)"] = "满血 (100%)"
L["High Threat (Yellow)"] = "高仇恨 (黄色)"
L["Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."] = "数值越大，绘制层级越靠上。DandersFrames 中所有的框体层级都使用同一套从单位框体起算的刻度，因此可以直接进行比较。"
L["Higher priority wins"] = "更高优先级生效"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "数值越高，条渲染在更多元素之上，框体边框在层级 10"
L["Highest Threat (Orange)"] = "最高仇恨 (橙色)"
L["Highlight"] = "高亮"
--[[Translation missing --]]
--[[ L["Highlight Animation"] = "Highlight Animation"--]] 
L["Highlight Color"] = "高亮颜色"
L["Highlight Dispellable"] = "高亮可驱散"
L["Highlight for User"] = "为用户高亮"
L["Highlight for user to configure"] = "高亮以供用户配置"
L["Highlight Important Debuffs"] = "高亮重要减益"
L["Highlight Important Spells"] = "高亮重要法术"
L["Highlight Settings"] = "高亮设置"
L["Highlight Settings (comma-separated dbKeys)"] = "高亮设置（以逗号分隔的 dbKeys）"
--[[Translation missing --]]
--[[ L["Highlight Shadow"] = "Highlight Shadow"--]] 
L["Highlight Style"] = "高亮样式"
L["Highlight the bar when the enemy is casting at you."] = "当敌人正在对你施法时高亮进度条。"
L["Highlighted Units"] = "高亮单位"
L["Highlights"] = "高亮"
L["Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."] = "当某个光环可以在不损失剩余时间的情况下刷新时将其高亮。何时可以刷新由游戏决定，且因法术而异 — 无法被刷新的光环永远不会被高亮。"
L["Highlights each icon once the aura can be refreshed without losing time."] = "当光环可以在不损失时间的情况下刷新时高亮对应图标。"
L["Highlights: %s"] = "高亮: %s"
L["Hold Alt"] = "按住 Alt"
L["Hold Ctrl"] = "按住 Ctrl"
L["Hold Shift"] = "按住 Shift"
L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "神圣壁垒与神圣武器拥有相同的光环标识，无法单独追踪。这两个增益效果将共同触发此指示器。"
--[[Translation missing --]]
--[[ L["Home"] = "Home"--]] 
L["Horizontal"] = "水平"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "水平锚点从左到右排列资源点，左/右锚点沿框体侧面垂直堆叠资源点"
L["Horizontal Spacing"] = "水平间距"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "水平: 玩家垂直堆叠，分组从左到右增长"
--[[Translation missing --]]
--[[ L["Hostile"] = "Hostile"--]] 
L["Hostile Only"] = "仅敌方目标"
L["Hover Applies To"] = "悬停作用于"
L["Hover Highlight"] = "悬停高亮"
L["Hover Settings"] = "悬停设置"
L["Hovered Frame Only"] = "仅悬停的框体"
--[[Translation missing --]]
--[[ L["How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."] = "How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."--]] 
--[[Translation missing --]]
--[[ L["How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."] = "How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."--]] 
--[[Translation missing --]]
--[[ L["How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."] = "How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."--]] 
L["How far inside the frame edge the dispel border sits. Negative values push it outward, ringing the frame rather than hugging it."] = "驱散边框相对于框体边缘的内缩距离。负值会使其向外突出，环绕框体外侧而非贴合框体。"
L["How far inside the frame edge the highlight sits. Negative values push it outward, so it rings the frame instead of hugging it — useful when the highlight would otherwise sit under auras or text."] = "高亮效果相对于框体边缘的内缩距离。负值会使其向外突出，环绕框体外侧而非贴合框体 — 在高亮可能被光环或文本遮挡时很有用。"
L["How far inside the icon edge the highlight sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "高亮效果相对于图标边缘的内缩距离。负值会使其向外突出，环绕图标外侧而非贴合图标。"
L["How far inside the icon edge the reveal sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "显现效果相对于图标边缘的内缩距离。负值会使其向外突出，环绕图标外侧而非贴合图标。"
L["How far the dispel-type ring sits inside the icon edge. Negative values push it outward into a halo around the icon instead."] = "驱散类型光环相对于图标边缘的内缩距离。负值会使其向外突出，形成围绕图标的光晕。"
L["How far the effect runs along each edge from the corner before stopping. Small values leave four short brackets instead of a full outline."] = "效果从转角沿每条边延伸的距离。较小的数值会呈现为四段短括号，而非完整的轮廓线。"
--[[Translation missing --]]
--[[ L["How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."] = "How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."--]] 
L["How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."] = "效果运行的速度。在“DF 破折”模式下，此值决定虚线沿边缘移动的速度，0 表示静止不动。在其他模式下则是脉动频率，0 表示使用该效果自身的默认速度。"
L["How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."] = "移动效果的粗细程度。与边框粗细相互独立 — 动画绘制于独立图层，因此可以比其下方的边框更粗或更细。"
L["How it works"] = "工作原理"
--[[Translation missing --]]
--[[ L["How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."] = "How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."--]] 
--[[Translation missing --]]
--[[ L["How large the mock frame is drawn here. Changes nothing in game."] = "How large the mock frame is drawn here. Changes nothing in game."--]] 
L["How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."] = "每段移动线条的长度。数值较小时呈现为跳动的火花，数值较大时呈现为一条扫过的尾迹。"
--[[Translation missing --]]
--[[ L["How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."] = "How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."--]] 
L["How many groups sit in a column before a new column starts. At 8, every group shares one column."] = "一列容纳多少个小组后才会开始新的一列。设为 8 时，所有小组共用一列。"
L["How many groups sit on a row before a new row starts. At 8, every group shares one row."] = "一行容纳多少个小组后才会开始新的一行。设为 8 时，所有小组共用一行。"
L["How many separate lights travel around the border. More reads as busier and costs a little more to draw."] = "有多少条独立的光点沿边框移动。数量越多视觉上越繁忙，绘制开销也略高。"
L["How much larger an important debuff renders. 1.00 keeps it the same size as the rest of the row."] = "重要减益放大显示的倍率。1.00 表示与该行其他图标保持相同大小。"
L["How often aura countdown text refreshes. Smooth updates ten times a second, Performance once a second. Normal keeps the standard rate."] = "光环倒计时文本的刷新频率。“平滑”为每秒十次，“性能”为每秒一次。“普通”保持标准频率。"
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "检查距离的频率 (秒)。越低=响应越快但 CPU 占用越高。默认: 0.5秒"
--[[Translation missing --]]
--[[ L["HOW SHOULD IT SHOW?"] = "HOW SHOULD IT SHOW?"--]] 
L["How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."] = "边框颜色与其背后内容的混合方式。“混合”为正常模式。“叠加”会使颜色变亮并产生发光效果。“调制”会使颜色变暗。“禁用”完全忽略透明度，以纯色平铺绘制。"
--[[Translation missing --]]
--[[ L["How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."] = "How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."--]] 
L["How the Filter Designer works"] = "筛选器设计器的工作原理"
L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."] = "在“锚点”决定文本框位置之后，文本在自己框内的排布方式。仅在文本宽度留有余量时可见 — 锚点才是用来移动整个元素位置的设置。"
--[[Translation missing --]]
--[[ L["How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."] = "How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."--]] 
L["How this renders"] = "渲染方式"
L["How this works"] = "工作原理"
--[[Translation missing --]]
--[[ L["How visible the frame stays while the priest is in Spirit of Redemption."] = "How visible the frame stays while the priest is in Spirit of Redemption."--]] 
L["How would you like to configure the filters?"] = "你希望如何配置筛选器？"
L["HP"] = "生命值"
L["HP Deficit"] = "生命值缺失"
L["HP Percent"] = "生命值百分比"
L["Hunter"] = "猎人"
L["Hybrid"] = "混合"
L["Hybrid Mode"] = "混合模式"
L["I understand, enable it"] = "我了解了，确定启用"
L["I, II, III..."] = "I, II, III..."
L["Icon"] = "图标"
L["Icon Effects"] = "图标效果"
L["Icon Height"] = "图标高度"
L["Icon Offset X"] = "图标偏移 X"
L["Icon Offset Y"] = "图标偏移 Y"
L["Icon Opacity"] = "图标不透明度"
L["Icon Position"] = "图标位置"
L["Icon Ratio"] = "图标比例"
--[[Translation missing --]]
--[[ L["Icon side, spell name and timer sides, offsets."] = "Icon side, spell name and timer sides, offsets."--]] 
L["Icon Size"] = "图标大小"
--[[Translation missing --]]
--[[ L["Icon size, how many, rows, borders, timers."] = "Icon size, how many, rows, borders, timers."--]] 
L["Icon size, scale & border"] = "图标大小、缩放与边框"
L["Icon Spacing"] = "图标间距"
L["Icon Style"] = "图标样式"
L["Icon Text Settings"] = "图标文本设置"
L["Icon Width"] = "图标宽度"
L["Icons"] = "图标"
L["Icons Alpha"] = "图标透明度"
L["Icons and squares you placed yourself. You already chose these, so tooltips add less here."] = "你自己手动放置的图标和方块。既然是你自己选定的，提示框在此处的作用相对有限。"
L["Icons Per Row"] = "每行图标数"
--[[Translation missing --]]
--[[ L["Identical on both frames."] = "Identical on both frames."--]] 
L["Identity & Roster"] = "身份与名册"
L["Identity gate: park/hide verdicts with reasons, latches, recovery"] = "身份门控: 暂存/隐藏判定的原因、锁存、恢复"
L["Ignore"] = "忽略"
L["Ignore Full Health Fade"] = "满血时忽略淡出"
L["Import"] = "导入"
L["Import All"] = "全部导入"
L["Import All (%d)"] = "全部导入 (%d)"
L["Import as Copy"] = "作为副本导入"
L["Import Buffs Tab Defaults"] = "导入增益选项卡默认值"
L["Import cancelled"] = "已取消导入"
L["Import Click Casting Profile"] = "导入点击施法配置"
L["Import Current Text Settings"] = "导入当前文本设置"
L["Import failed"] = "导入失败"
L["Import failed. Please try again or check for errors."] = "导入失败。请重试或检查是否有错误。"
L["Import failed: %s"] = "导入失败: %s"
L["Import Filter"] = "导入筛选器"
L["Import for"] = "导入给"
L["Import from Buffs Tab"] = "从增益选项卡导入"
L["Import Profile"] = "导入配置"
L["Import Selected"] = "导入所选配置项"
L["Import Settings"] = "导入设置"
L[ [=[Import settings into current profile?

]=] ] = [=[将设置导入当前配置吗?

]=]
L[ [=[Import settings into current profile?

]=] ] = [=[将设置导入当前配置吗?

]=]
L["Import String"] = "导入字符串"
L["Import Wizard"] = "导入向导"
L["Import WoW Macros"] = "导入魔兽宏"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "导入你现有的增益面板设置作为所有光环的默认值。兼容的设置将自动应用。"
L["Import/Export"] = "导入/导出"
--[[Translation missing --]]
--[[ L["Important"] = "Important"--]] 
L["Important Debuffs"] = "重要减益"
--[[Translation missing --]]
--[[ L["Important Glow"] = "Important Glow"--]] 
L["Important Spells"] = "重要法术"
L["Important Spells Only"] = "仅重要法术"
L["Imported %d macro(s). "] = "已导入 %d 个宏。"
L["Imported Profile"] = "已导入的配置"
L["Imported profile: %s"] = "已导入配置: %s"
L["Imported!"] = "已导入！"
--[[Translation missing --]]
--[[ L["IMPROVED"] = "IMPROVED"--]] 
L["Improvements"] = "改进"
--[[Translation missing --]]
--[[ L["In a Group"] = "In a Group"--]] 
--[[Translation missing --]]
--[[ L["In a Pet Battle"] = "In a Pet Battle"--]] 
--[[Translation missing --]]
--[[ L["In a Vehicle"] = "In a Vehicle"--]] 
--[[Translation missing --]]
--[[ L["In an Instance"] = "In an Instance"--]] 
L["In Any Buff"] = "在“任意增益”中"
--[[Translation missing --]]
--[[ L["In Combat"] = "In Combat"--]] 
L["In Combat Frame Fade"] = "战斗中框体渐隐"
L["In Combat Only"] = "仅战斗中"
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "在直接模式下，每个单位会显示所有启用中的大型与外部减伤（不只一个）。可在「减伤图标」页面调整最大数量与布局。"
--[[Translation missing --]]
--[[ L["In Front of the Bars"] = "In Front of the Bars"--]] 
L["in Hybrid or Blizzard mode."] = "处于混合模式或暴雪模式时。"
L["In My Buffs"] = "在“我的增益”中"
L["In Range Text"] = "在范围内文本"
L["In Text mode the timer joins the status text and uses its font, colour and position."] = "在文本模式下，计时器会并入状态文本，并使用其字体、颜色和位置。"
--[[Translation missing --]]
--[[ L["Include Portrait"] = "Include Portrait"--]] 
--[[Translation missing --]]
--[[ L["Include Realm Name"] = "Include Realm Name"--]] 
L["Incoming Heal"] = "传入治疗"
L["Incoming Heal From Me Only"] = "仅显示来自我的传入治疗"
L["Incompatible Bindings"] = "不兼容的绑定"
--[[Translation missing --]]
--[[ L["Indexing settings..."] = "Indexing settings..."--]] 
L["Indicator Info"] = "指示器信息"
L["Indicators"] = "指示器"
L["Indicators & Icons"] = "指示器 & 图标"
L["INFERRED TRACKING"] = "推断追踪"
L["Info (All)"] = "信息 (全部)"
L["Inherit"] = "继承"
L["Inherit (Frame)"] = "继承（框体）"
L["Inherit (Global)"] = "继承 (全局)"
L["Inherited value: %s"] = "继承值: %s"
--[[Translation missing --]]
--[[ L["Initials"] = "Initials"--]] 
L["In-Range / OOR Text"] = "范围内 / 范围外文本"
L["Insanity"] = "狂乱值"
L["Inset"] = "内缩"
L["Inside (Bottom)"] = "内部 (底部)"
L["Inside (Top)"] = "内部 (顶部)"
--[[Translation missing --]]
--[[ L["Inside cards: %d per row"] = "Inside cards: %d per row"--]] 
L["Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."] = "在地下城、团队副本、竞技场和战场中，框体会在整个场景内保持战斗中的不透明度 — 拉怪间隔也不会渐隐。"
--[[Translation missing --]]
--[[ L["Inside Left"] = "Inside Left"--]] 
--[[Translation missing --]]
--[[ L["Inside Right"] = "Inside Right"--]] 
L["Instanced / PvP"] = "副本 / PvP"
L["Instanced/PvP"] = "副本/PvP"
L["instead of Command for left click modifiers."] = "用于左键点击修饰键，替代 Command 键。"
L["Integration"] = "集成"
L["Integration (advanced):"] = "集成（高级）："
L["Integrations"] = "集成"
--[[Translation missing --]]
--[[ L["Interface"] = "Interface"--]] 
L["Interrupt Settings"] = "打断设置"
L["Interrupt Text"] = "打断文本"
L["Interrupt Text Position"] = "打断文本位置"
--[[Translation missing --]]
--[[ L["Interrupted"] = "Interrupted"--]] 
--[[Translation missing --]]
--[[ L["Interrupted / Failed"] = "Interrupted / Failed"--]] 
L["Interrupted Flash Duration"] = "被打断闪光持续时间"
L["Interrupted Visual"] = "打断视觉效果"
L["Interrupted: %s"] = "已打断: %s"
--[[Translation missing --]]
--[[ L["Interruptible"] = "Interruptible"--]] 
L["Interruptible Color"] = "可被打断颜色"
L["Interruptible First"] = "可被打断优先"
L["Invalid format (expected !DFC1! or DF01: header)"] = "格式无效 (应为 !DFC1! 或 DF01: 开头)"
L["Invalid profile data"] = "无效的配置数据"
L["is already bound to:"] = "已绑定至:"
L["is secret-tracked"] = "被秘密追踪"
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
L["item"] = "项"
L["Item already in list"] = "该项目已在列表中"
L["items"] = "项"
L["Items"] = "物品"
L["Join a raid group (2-5 players works best)"] = "加入一个团队（2-5 名玩家效果最佳）"
L["Join the DandersFrames Discord"] = "加入 DandersFrames Discord"
L["Just Reload"] = "仅重载界面"
L["Justify H"] = "水平对齐"
L["Justify V"] = "垂直对齐"
L["Keep Buffs"] = "保留增益"
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border"] = "Keep Health Bar Inside Border"--]] 
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"] = "Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"--]] 
L["Keep important debuffs"] = "保留重要减益"
L["Keep when offline/left"] = "离线/离队时保留"
L["Keep when offline/left Tooltip"] = "离线/离队时保留 提示框"
--[[Translation missing --]]
--[[ L["Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."] = "Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."--]] 
--[[Translation missing --]]
--[[ L["Keeps the link but shares nothing. Each frame keeps its current settings."] = "Keeps the link but shares nothing. Each frame keeps its current settings."--]] 
L["Keeps the resource bar exactly as long as the health bar, following the frame when it resizes. The matched size slider greys out while this is on; Thickness stays yours. Because the bar is pinned by its ends, the Anchor only takes effect along the other axis."] = "使能量条与生命值条保持完全相同的长度，并随框体调整大小而联动。启用此选项时，匹配大小的滑块将变为灰色不可用; “粗细”仍可自行设置。由于进度条的两端已被固定，锚点仅会在另一个轴向上生效。"
L["Keeps the resource bar the same width as the health bar it sits under, so it stays lined up when you resize the frame. The Width slider below greys out while this is on."] = "使能量条与其下方的生命值条保持相同宽度，因此调整框体大小时两者始终对齐。启用此选项时，下方的“宽度”滑块将变为灰色不可用。"
L["Keeps the wash inside the filled part of the health bar, so it shrinks as the unit takes damage instead of covering the empty section too."] = "使遮罩仅限于生命值条已填充的部分，因此单位受到伤害时遮罩会随之缩小，而不会同时覆盖已损失的空白部分。"
L["Key Already Bound"] = "按键已被绑定"
L["Key Used Elsewhere"] = "按键已用于其他用途"
--[[Translation missing --]]
--[[ L["Kick Not Ready"] = "Kick Not Ready"--]] 
L["Label (optional)"] = "标签 (可选)"
L["Label Color"] = "标签颜色"
L["Label Format"] = "标签格式"
L["Label Name"] = "标签名称"
L["Label Position"] = "标签位置"
L["Label:"] = "标签："
L["Language"] = "语言"
L["Last Party Frame"] = "最后一个小队框体"
L["Last Raid Frame"] = "最后一个团队框体"
L["Last Unit"] = "最后一个单位"
L["Later"] = "稍后"
--[[Translation missing --]]
--[[ L["Layer"] = "Layer"--]] 
--[[Translation missing --]]
--[[ L["Layer 2: Pattern"] = "Layer 2: Pattern"--]] 
--[[Translation missing --]]
--[[ L["Layer 3: Shading"] = "Layer 3: Shading"--]] 
L["Layout"] = "布局"
L["Layout (Direct Mode)"] = "布局 (直接模式)"
L["Layout Direction"] = "布局方向"
L["Layout Group"] = "布局组"
L["Layout Groups"] = "布局组"
L["LAYOUT GROUPS"] = "布局组"
L["Layout Mode"] = "布局模式"
L["Layout Name"] = "布局名称"
L["Layout:"] = "布局："
--[[Translation missing --]]
--[[ L["Layout: %s"] = "Layout: %s"--]] 
L["Leader Icon"] = "队长图标"
--[[Translation missing --]]
--[[ L["Leans the texture's stripes the other way."] = "Leans the texture's stripes the other way."--]] 
L["Left"] = "左"
L["Left Click"] = "左键单击"
L["Left Edge"] = "左侧边缘"
L["Left of Health Bar"] = "生命条左侧"
L["Left of Owner"] = "主人左侧"
L["Left of Party"] = "小队左侧"
L["Left of Raid"] = "团队左侧"
L["Left to Right"] = "从左到右"
L["Left-click to add/edit binding"] = "左键单击以添加/修改绑定"
L["Left-click to select"] = "左键点击以选择"
L["Left-Click:"] = "左键点击:"
L["Left-click: Bind"] = "左键单击：绑定"
L["Let Masque Control Aura Borders"] = "让 Masque 控制光环边框"
L["Let me configure it myself"] = "让我自己进行配置"
L["Level"] = "等级"
--[[Translation missing --]]
--[[ L["Level (Difficulty Color)"] = "Level (Difficulty Color)"--]] 
L["Limited Options"] = "选项受限"
L["Line"] = "线条"
L["Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."] = "低于此级别的日志行完全不会被记录，因此提高该级别可以让长时间的记录保持清晰易读，避免无关信息挤掉你需要的内容。再次降低该级别只会影响此后记录的内容。"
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
L["Link: %s"] = "链接: %s"
--[[Translation missing --]]
--[[ L["Linked by default"] = "Linked by default"--]] 
L["LINKED FILTERS"] = "已链接的筛选器"
--[[Translation missing --]]
--[[ L["Linked Frames"] = "Linked Frames"--]] 
--[[Translation missing --]]
--[[ L["Linked frames, back to just the default Player and Target link"] = "Linked frames, back to just the default Player and Target link"--]] 
L["Linked Settings"] = "已链接的设置"
--[[Translation missing --]]
--[[ L["Linked to %s — %s. Linked settings changed here also change %s."] = "Linked to %s — %s. Linked settings changed here also change %s."--]] 
--[[Translation missing --]]
--[[ L["linked with"] = "linked with"--]] 
L["List"] = "列表"
L["list debug commands (on/off toggles debug logging)"] = "列出调试命令 (开/关可切换调试日志记录)"
L["Live Log"] = "实时日志"
L["Live Testing"] = "实时测试"
L["Loading..."] = "加载中..."
L["LOADOUT ASSIGNMENTS"] = "配装分配"
L["Loadout expects: %s"] = "配装方案要求: %s"
L["Lock"] = "锁定"
L["Lock Frames"] = "锁定框体"
L["Lock Position"] = "锁定位置"
--[[Translation missing --]]
--[[ L["Lock them so they can't be dragged by accident."] = "Lock them so they can't be dragged by accident."--]] 
L["lock/unlock party frames"] = "锁定/解锁小队框体"
L["lock/unlock raid frames"] = "锁定/解锁团队框体"
L["Locked by Auto Layout"] = "已被自动布局锁定"
L["Log entries: %d"] = "日志条目: %d"
L["Log Viewer"] = "日志查看器"
L["Logged Categories"] = "日志类别"
--[[Translation missing --]]
--[[ L["Login Message"] = "Login Message"--]] 
L["Look"] = "外观"
L["Loop Interval (sec)"] = "循环间隔（秒）"
L["Low"] = "低"
L["Low Health (0%)"] = "空血 (0%)"
L["Lua script errors and pcall failures"] = "Lua 脚本错误与 pcall 失败"
L["Lunar Power"] = "星界能量"
L["Mac Limitation"] = "Mac 限制"
L["Macro Options:"] = "宏选项："
L["Macro text exceeds 255 characters"] = "宏文本超过 255 个字符"
L["Macro Text:"] = "宏文本:"
L["Macro: "] = "宏: "
L["Macros"] = "宏"
L["Maelstrom"] = "漩涡值"
L["Mage"] = "法师"
L["Magic"] = "魔法"
--[[Translation missing --]]
--[[ L["Magic debuffs, whoever can dispel them."] = "Magic debuffs, whoever can dispel them."--]] 
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "主要减伤技能，比如圣盾术、寒冰屏障、树皮术。"
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "使图标可点击穿透以配合外部点击施法插件，DF 内置点击施法不需要"
--[[Translation missing --]]
--[[ L["Make Own Template"] = "Make Own Template"--]] 
L["Makes boss, role and priority debuffs stand out in the normal debuff row."] = "使首领、职责及优先减益在普通减益行中更加醒目。"
L["Makes this binding work everywhere, consuming the keybind."] = "让此绑定全局生效，并占用该按键。"
L["Mana"] = "法力值"
L["Manage"] = "管理"
L["Manage Filters"] = "管理筛选器"
--[[Translation missing --]]
--[[ L["Manage modules"] = "Manage modules"--]] 
L["Manage Profiles"] = "管理配置"
L["Marching Ants"] = "虚线"
L["Mark nicknames"] = "标记昵称"
L["Mark of the Wild (Druid)"] = "野性印记 (德鲁伊)"
L["Marker"] = "标记"
L["Marker Color"] = "标记颜色"
L["Marker Corner"] = "标记转角"
L["Marker Offset X"] = "标记偏移 X"
L["Marker Offset Y"] = "标记偏移 Y"
L["Marker Size"] = "标记大小"
L["Marker style"] = "标记样式"
L["Marker Symbol Color"] = "标记符号颜色"
--[[Translation missing --]]
--[[ L["Markers"] = "Markers"--]] 
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[Masque 插件未安装。

Masque 允许你用自定义材质美化增益/减益图标。从 CurseForge 安装 Masque 以启用。]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[未安装 Masque 插件。
 
Masque 可让你使用自定义材质为增益/减益图标更换皮肤。请从 CurseForge 安装 Masque 以启用此功能。]=]
L["Masque Integration"] = "Masque 集成"
L["Master"] = "主控"
L["Match"] = "匹配规则"
L["Match ALL groups"] = "匹配所有组"
L["Match ANY group"] = "匹配任意组"
L["Match Frame Height"] = "匹配框体高度"
L["Match Frame Width"] = "匹配框体宽度"
L["Match Health Bar Height"] = "匹配生命值条高度"
L["Match Health Bar Width"] = "匹配生命值条宽度"
L["Match Health Bar Width/Height"] = "匹配生命条宽度/高度"
L["Match Icon Size"] = "匹配图标大小"
L["Match Owner Height"] = "匹配主人高度"
L["Match Owner Width"] = "匹配主人宽度"
L["Matched (not applied)"] = "已匹配（未应用）"
L["Material Icons Preview"] = "材质图标预览"
L["Max Bars"] = "最大进度条数"
L["Max Buffs"] = "最大增益数"
L["Max Debuffs"] = "最大减益数"
L["Max Health"] = "最大生命值"
L["Max HP"] = "最大生命值"
L["Max HP Reduction %"] = "最大生命值降低 %"
L["Max Icons"] = "最大图标数"
L["Max Length (0=off)"] = "最大长度 (0=关闭)"
L["Max Log Entries"] = "最大日志条目数"
L["Max Name Length"] = "最大名字长度"
L["Max Slots"] = "最大槽位数"
--[[Translation missing --]]
--[[ L["Max Symbols"] = "Max Symbols"--]] 
L["Max Text Width"] = "最大文本宽度"
L["Maximum saved colors reached (%d)"] = "已达到已保存颜色数量上限 (%d)"
L["Medium"] = "中"
L["Medium Health (50%)"] = "半血 (50%)"
L["Melee DPS"] = "近战 DPS"
L["Members"] = "成员"
L["MEMBERS"] = "成员"
L["Menu"] = "菜单"
L["Middle"] = "中间"
L["Middle Click"] = "中键点击"
L["Min Stacks to Show"] = "显示的最小层数"
L["Minimal"] = "极简"
L["Minimap"] = "小地图"
L["Minimum Log Level"] = "最低日志级别"
--[[Translation missing --]]
--[[ L["Minutes"] = "Minutes"--]] 
--[[Translation missing --]]
--[[ L["Mirror"] = "Mirror"--]] 
--[[Translation missing --]]
--[[ L["Mirror All"] = "Mirror All"--]] 
--[[Translation missing --]]
--[[ L["Mirrored"] = "Mirrored"--]] 
L["Missing Buff"] = "缺失增益"
L["Missing Buff Alpha"] = "缺失增益透明度"
L["Missing Buffs"] = "缺失增益"
L["Missing Health"] = "已损失的生命值"
L["Missing Health Alpha"] = "缺失生命值透明度"
L["Missing Health Color"] = "缺失生命值颜色"
--[[Translation missing --]]
--[[ L["Missing Health Gradient"] = "Missing Health Gradient"--]] 
L["Missing Health Only"] = "仅缺失生命值"
L["Missing Health Texture"] = "缺失生命值材质"
--[[Translation missing --]]
--[[ L["Missing textures"] = "Missing textures"--]] 
L["Missing Trigger"] = "缺失触发"
L["Mod"] = "修饰键"
L["Mode"] = "模式"
L["Modified"] = "已修改"
L["Modulate"] = "调制"
--[[Translation missing --]]
--[[ L["Modules"] = "Modules"--]] 
--[[Translation missing --]]
--[[ L["Modules page"] = "Modules page"--]] 
L["Monk"] = "武僧"
L["Monochrome"] = "单色"
L["Monochrome Outline"] = "单色轮廓"
L["Monochrome Thick Outline"] = "单色粗轮廓"
L["Most Urgent"] = "最紧急"
--[[Translation missing --]]
--[[ L["Mounted"] = "Mounted"--]] 
L["Mouse 4"] = "鼠标 4"
L["Mouse 5"] = "鼠标 5"
L["Mouse 6"] = "鼠标 6"
L["Mouse 7"] = "鼠标 7"
L["Mouse 8"] = "鼠标 8"
L["Mouseover"] = "鼠标悬停"
L["Mouseover → Target (Harmful)"] = "鼠标悬停 → 目标 (有害)"
L["Mouseover → Target (Helpful)"] = "鼠标悬停 → 目标 (有益)"
L["Mouseover → Target → Self (Helpful)"] = "鼠标悬停 → 目标 → 自己 (有益)"
L["Mouseover Only (Helpful)"] = "仅鼠标悬停 (有益)"
--[[Translation missing --]]
--[[ L["Move this ring one step in."] = "Move this ring one step in."--]] 
--[[Translation missing --]]
--[[ L["Move this ring one step out."] = "Move this ring one step out."--]] 
L["Movement"] = "移动"
L["Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."] = "使效果相对于边缘向内或向外移动，与边框本身独立。向外推可使发光效果溢出框体之外。"
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "将发光移到另一侧 (无生命值侧而非满生命值侧)"
--[[Translation missing --]]
--[[ L["Moves the lower piece (the tail) left or right on its own."] = "Moves the lower piece (the tail) left or right on its own."--]] 
--[[Translation missing --]]
--[[ L["Moving frames needs it. Enable DandersMover in the AddOns list, then reload."] = "Moving frames needs it. Enable DandersMover in the AddOns list, then reload."--]] 
L["Multi Select"] = "多选"
L["Multiple bindings on the same key may not work as expected. Save anyway?"] = "同一按键上存在多个绑定，可能无法按预期工作。仍要保存吗？"
L["Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "多个效果会为背景着色。当前生效的增益将显示; 若同时有多个生效，优先级最高的绘制在最上层，半透明色调会相互混合。"
L["Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "多个效果会为生命值条着色。当前生效的增益将显示; 若同时有多个生效，优先级最高的绘制在最上层，半透明色调会相互混合。"
--[[Translation missing --]]
--[[ L["Multiply (MOD)"] = "Multiply (MOD)"--]] 
L["Music"] = "音乐"
L["My added"] = "我添加的"
L["My Auras First"] = "我的光环优先"
L["My Buffs"] = "我的增益"
L["My Group First"] = "我的分组优先"
L["My Heals"] = "我的治疗"
L["My Heals Color"] = "我的治疗颜色"
L["My Party Frame"] = "我的小队框体"
L["My Raid Frame"] = "我的团队框体"
L["My Wizards"] = "我的向导"
L["Mythic"] = "史诗难度"
L["Mythic has fixed range"] = "史诗难度距离固定"
L["Name"] = "名字"
L["Name Alpha"] = "名字透明度"
L["Name already exists"] = "名称已存在"
L["Name Anchor"] = "名字锚点"
L["Name Color"] = "名字颜色"
--[[Translation missing --]]
--[[ L["Name Format"] = "Name Format"--]] 
L["Name Precedence"] = "名称优先级"
L["Name precedence"] = "名称优先级"
L["Name Text"] = "名字文本"
L["Name Text Alpha"] = "名字文本透明度"
L["Name Text Color"] = "名字文本颜色"
L["Name the duplicated filter:"] = "为复制的筛选器命名:"
L["Name the duplicated preset:"] = "为复制的预设命名:"
L["Name the duplicated template:"] = "为复制的模板命名:"
L["Name the new filter:"] = "为新筛选器命名:"
L["Name the new preset:"] = "为新预设命名:"
L["Name the new template:"] = "为新模板命名:"
L["Name X Offset"] = "名字 X 偏移"
L["Name Y Offset"] = "名字 Y 偏移"
L["Name:"] = "名称:"
L["Names on frames decided by"] = "框体上的名称由以下方式决定"
L["Need support? Join our Discord"] = "需要支持? 加入我们的 Discord"
--[[Translation missing --]]
--[[ L["Needs attention"] = "Needs attention"--]] 
L["Needs re-link"] = "需要重新链接"
L["Needs the current game build — these sound triggers aren't available on this client yet."] = "需要当前的游戏版本 — 这些音效触发器在此客户端上尚不可用。"
--[[Translation missing --]]
--[[ L["Neutral"] = "Neutral"--]] 
L["Never"] = "从不"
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
L["New"] = "新建"
L["New Binding"] = "新建绑定"
L["New Feature"] = "新功能"
L["New Feature: Frame Border Overlay"] = "新功能：框体边框叠加层"
L["New Features"] = "新功能"
L["New Option"] = "新选项"
L["New Profile"] = "新建配置"
L["New question"] = "新问题"
L["Newest First"] = "最新优先"
L["Next"] = "下一步"
L["Next Part"] = "下一部分"
L["Nickname"] = "昵称"
L["Nickname Settings"] = "昵称设置"
L["Nicknames"] = "昵称"
L["Nicknames are account-wide — shared across every character and profile, on both Party and Raid."] = "昵称为账号范围共享 — 在小队和团队中的所有角色和配置间共享。"
L["No"] = "否"
L["No %s effects configured."] = "尚未配置 %s 效果。"
L["No action selected"] = "未选择动作"
L["No auto-profile is currently active or being edited."] = "当前没有激活或正在编辑的自动配置。"
L["No B.net friends found."] = "未找到战网好友。"
--[[Translation missing --]]
--[[ L["No bars"] = "No bars"--]] 
L["No bindings to clear."] = "没有可清除的绑定。"
L["No Boss Debuffs"] = "无首领减益"
L["no branch"] = "无分支"
--[[Translation missing --]]
--[[ L["No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."] = "No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."--]] 
L["No built-in wizards available yet. Check back after updates!"] = "尚无内置向导。请在更新后再查看！"
L["No categories selected"] = "未选择类别"
L["No changelog available."] = "目前没有更新日志。"
L["No characters found."] = "未找到角色。"
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "尚无自定义向导。点击“新建向导”创建一个！"
L["No data to export"] = "没有可导出的数据"
L["No default profile set"] = "未设置默认配置"
L["No dispel overlay is displayed."] = "未显示驱散叠加层。"
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Add one from a spell or a filter above.]=] ] = [=[No effects configured yet.
Add one from a spell or a filter above.]=]--]] 
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = "尚未配置任何视听效果。请点击 “+ 添加指示器” 进行配置。"
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[尚未配置任何效果。
请在上方选择一种样式以开始。]=]
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[尚未配置任何视听效果。
请点击 “+ 添加指示器” 进行配置。]=]
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[尚未配置任何效果。
请在上方选择一种样式以开始。]=]
L["No filters available"] = "没有可用的筛选器"
L["No filters linked yet"] = "尚未链接筛选器"
--[[Translation missing --]]
--[[ L["No frames are linked. Use Link Two Frames to link two."] = "No frames are linked. Use Link Two Frames to link two."--]] 
L["No group members found."] = "未找到队伍成员。"
L["No groups yet. Click '+ Add Group' to create one."] = "暂无分组。点击“+ 添加组”以创建一个。"
L["No item equipped"] = "没有装备可用物品"
L["No items yet"] = "暂无项目"
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[目前尚未创建布局组。
点击"+ 创建组"开始。]=]
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[目前尚未创建布局组。
点击"+ 创建组"开始。]=]
L["No layout set. Using global settings."] = "未创建布局，正在使用全局设置。"
L["No loadout detected"] = "未检测到配装"
L["No macros match the current filter."] = "没有宏匹配当前筛选"
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[暂无宏。
点击"+ 新建"创建或"导入"从魔兽导入。]=]
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[暂无宏。
点击"+ 新建"创建或"导入"从魔兽导入。]=]
L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "没有匹配的文本元素。请尝试其他筛选条件，或点击“+ 添加文本元素”。"
L["No members yet"] = "尚无成员"
L["No nickname rules yet. Add one above."] = "暂无昵称规则。请在上方添加。"
L["No nicknames received yet."] = "尚未收到昵称。"
L["No override matching \"%s\" on layout \"%s\"."] = "在布局“%s”上未找到与“%s”匹配的覆盖项。"
--[[Translation missing --]]
--[[ L["No position settings"] = "No position settings"--]] 
L["No profile to export"] = "没有可导出的配置"
L["No recent colors yet"] = "暂无最近使用的颜色"
L["No results found"] = "未找到结果"
L["No saved colors yet"] = "暂无已保存的颜色"
L["No saved position to reset to."] = "没有可重置的已保存位置。"
L["No script to run."] = "没有可运行的脚本。"
L[ [=[No settings found.
Try different keywords.]=] ] = [=[未找到相关设置。
请尝试使用不同的关键词。]=]
L[ [=[No settings found.
Try different keywords.]=] ] = [=[未找到相关设置。
请尝试使用不同的关键词。]=]
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "未选择音效文件。请从下拉菜单中选择音效或输入自定义路径。"
L["No spells available for this class"] = "该职业没有可用法术"
L["No text elements yet. Click '+ Add Text Element' to create one."] = "尚无文本元素。点击“+ 添加文本元素”以创建一个。"
L["No thanks"] = "不，谢谢"
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[未找到此天赋专精的可追踪法术。

你可以使用上方的下拉菜单选择其他天赋专精。]=]
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[未找到此天赋专精的可追踪法术。

你可以使用上方的下拉菜单选择其他天赋专精。]=]
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "未选择向导。请先前往“我的向导”选项卡选择或创建向导。"
L["Noisy category"] = "嘈杂类别"
L["None"] = "无"
L["None (no clamping)"] = "无 (不限制)"
L["None / Physical"] = "无 / 物理"
L["None active (using global settings)"] = "无激活项（使用全局设置）"
--[[Translation missing --]]
--[[ L["Non-Player"] = "Non-Player"--]] 
L["Non-Player Debuffs"] = "非玩家施放的减益"
L["Normal"] = "普通"
L["Normal (BLEND)"] = "普通 (BLEND)"
L["Normal Dispels"] = "普通驱散"
L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools (NSRT) 还可以在 DandersFrames 的框体上显示昵称。请选择由哪个插件决定此处显示。"
L["Not available for Debuffs. Use Layout Groups instead."] = "不适用于减益。请改用布局组。"
--[[Translation missing --]]
--[[ L["Not available on a Power Infusion Helper signal."] = "Not available on a Power Infusion Helper signal."--]] 
L["Not Available on Raid Frames"] = "在团队框体上不可用"
L["Not available while this effect has more than one condition group."] = "当此效果拥有多个条件组时不可用。"
L["Not Cancelable"] = "不可取消的增益"
--[[Translation missing --]]
--[[ L["Not everything is listed: a few controls and ordered lists are not tracked here."] = "Not everything is listed: a few controls and ordered lists are not tracked here."--]] 
--[[Translation missing --]]
--[[ L["Not for filters"] = "Not for filters"--]] 
L["Not in a raid group"] = "不在团队中"
L["not in database"] = "不在数据库中"
L["Not in use"] = "未使用"
--[[Translation missing --]]
--[[ L["Not Interruptible"] = "Not Interruptible"--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame has its own."] = "Not linked. Each frame has its own."--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame keeps its own setting."] = "Not linked. Each frame keeps its own setting."--]] 
--[[Translation missing --]]
--[[ L["Not needed"] = "Not needed"--]] 
L["Not Now"] = "暂不"
--[[Translation missing --]]
--[[ L["Not reset: %s"] = "Not reset: %s"--]] 
L["Not Set"] = "未设置"
L["Not used yet — pick it on a page that shows auras"] = "尚未使用 — 请在显示光环的页面中选取它"
L["Note"] = "注意"
L["Note: Cmd + Left Click unavailable on Mac"] = "注意：Command + 左键单击在 Mac 上不可用"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "注意: 字体大小不会改变，请在各元素页面中调整大小"
L["Note: Some imported spells may not work with your current class/spec"] = "注意: 部分导入的法术可能不适用于你当前的职业/天赋专精"
L["Nothing is displayed for dispellable debuffs."] = "对于可驱散的减益未设置任何显示内容。"
L["Nothing ticked — this indicator will not show."] = "未勾选任何内容 — 此指示器将不会显示。"
L["Notice"] = "提示"
L["Notifications"] = "通知"
L["Notify me when a newer version is available"] = "当有新版本可用时通知我"
L["Off"] = "关闭"
--[[Translation missing --]]
--[[ L["Off (Stretch)"] = "Off (Stretch)"--]] 
L["Off Mode"] = "关闭模式"
--[[Translation missing --]]
--[[ L["Off: the helper watches everyone. Your list is kept for next time."] = "Off: the helper watches everyone. Your list is kept for next time."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper works wherever you are."] = "Off: the helper works wherever you are."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper's effects only appear while your Power Infusion is off cooldown."] = "Off: the helper's effects only appear while your Power Infusion is off cooldown."--]] 
--[[Translation missing --]]
--[[ L["Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."] = "Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."--]] 
L["Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."] = "关闭: 该光环与框体共用同一个边框。若两个光环同时争用它，优先级更高的一方将显示。"
L["Offensive Cooldowns"] = "进攻类技能"
L["Offline"] = "离线"
L["Offset X"] = "偏移 X"
L["Offset Y"] = "偏移 Y"
L["OK"] = "确定"
L["Okay"] = "好的"
L["Oldest First"] = "最早优先"
--[[Translation missing --]]
--[[ L["On"] = "On"--]] 
--[[Translation missing --]]
--[[ L["On the Health Ring"] = "On the Health Ring"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar"] = "On Top of Health Bar"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."] = "On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."--]] 
L["On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."] = "开启: 它会与其他边框并列绘制自己独立的边框。为它们设置不同的内缩值，即可实现层层嵌套而非相互遮挡。"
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
L["Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."] = "只有“全部减益”才会显示所有减益: 即便将所有类别组合起来，仍会遗漏部分减益。"
L["Only changed settings will be saved"] = "只有更改后的设置才会被保存。"
L["Only Dispellable Debuffs"] = "仅可驱散减益"
--[[Translation missing --]]
--[[ L["Only for position and direction."] = "Only for position and direction."--]] 
L["Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."] = "仅在“你自己”担任坦克时高亮威胁值。作为治疗或输出时，此高亮将完全关闭。"
--[[Translation missing --]]
--[[ L["Only in a Raid Group"] = "Only in a Raid Group"--]] 
L["Only My Buffs"] = "仅显示我的增益"
--[[Translation missing --]]
--[[ L["Only on My Frame"] = "Only on My Frame"--]] 
--[[Translation missing --]]
--[[ L["Only plays while the helper is showing."] = "Only plays while the helper is showing."--]] 
L["Only show buffs that you cast. Applies to all buff filters."] = "只显示你施放的增益，适用于所有增益筛选器。"
L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "仅显示处于战斗状态的敌人的施法。可过滤掉附近闲置的怪物施法。"
L["Only show other players' casts of these buffs."] = "仅显示其他玩家施放这些增益的情况。"
L["Only show this effect for other players' casts of the buff."] = "仅在其他玩家施放该增益时显示此效果。"
--[[Translation missing --]]
--[[ L["Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."] = "Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."--]] 
--[[Translation missing --]]
--[[ L["Only show this while the mouse is over the frame, fading in and out."] = "Only show this while the mouse is over the frame, fading in and out."--]] 
L["Only Show When Tanking"] = "仅在担任坦克时显示"
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[自动布局运行时
只能编辑当前启用的布局。]=]
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[自动布局运行时
只能编辑当前启用的布局。]=]
L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "只能将施法者身上的光环加入黑名单。由于暴雪的限制，目标身上的光环无法加入黑名单。"
--[[Translation missing --]]
--[[ L["Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."] = "Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only the current profile, %s, is reset. Your other profiles are untouched."] = "Only the current profile, %s, is reset. Your other profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only used when the frames wrap into more than one row"] = "Only used when the frames wrap into more than one row"--]] 
--[[Translation missing --]]
--[[ L["Only watch these players"] = "Only watch these players"--]] 
L["OOC"] = "战斗外"
L["OOR"] = "范围外"
L["Opacity"] = "不透明度"
L["Opacity of every unit frame. Multiplies with the out-of-range and health fades."] = "所有单位框体的不透明度。会与超出距离渐隐和生命值渐隐效果相乘叠加。"
--[[Translation missing --]]
--[[ L["Open"] = "Open"--]] 
L["Open Aura Blacklist"] = "打开光环黑名单"
L["Open Aura Designer"] = "打开光环设计器"
L["Open Cast History"] = "打开施法历史"
L["Open Edit Mode"] = "打开编辑模式"
L["Open edit mode to preview the Blizzard dispel overlay."] = "打开编辑模式以预览暴雪驱散叠加层。"
--[[Translation missing --]]
--[[ L["Open it in the Filter Designer."] = "Open it in the Filter Designer."--]] 
L["Open Menu"] = "打开菜单"
L["Open Personal Targeted Spells"] = "打开个人指向性法术"
L["Open Settings"] = "打开设置页面"
L["open settings"] = "打开设置"
L["Open Settings Tab"] = "打开设置选项卡"
L["open the debug console page"] = "打开调试控制台页面"
L["Open the Profiles tab to manage profiles"] = "打开配置选项卡以管理配置"
L["Open this setting's own page and highlight it."] = "打开此设置自己的页面并将其高亮显示。"
L["Open Unit Menu"] = "打开单位菜单"
L["Open World"] = "开放世界"
L["Opens it in the Filter Designer, where you can change which auras it holds."] = "在筛选器设计器中打开它，你可以在其中更改它所包含的光环。"
L["Opens tab: %s"] = "打开选项卡: %s"
L["Option (Alt)"] = "Option (Alt)"
L["Option A"] = "选项 A"
L["Option B"] = "选项 B"
L["Options"] = "选项"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "选项：    [S] = 链接设置    [->] = 分支    [x] = 删除"
L["or "] = "或 "
L["OR"] = "或"
L["Or enter Icon ID:"] = "或输入图标 ID:"
L["Orange"] = "橙色"
L["Order & Limits"] = "顺序与限制"
L["Order Applied"] = "已应用的顺序"
L["Orientation"] = "方向"
L["Other"] = "其他"
L["Other (%d)"] = "其他 (%d)"
--[[Translation missing --]]
--[[ L["Other characters using this profile switch to Default at their next login."] = "Other characters using this profile switch to Default at their next login."--]] 
L["Other debuffs Blizzard flags for raid frames."] = "暴雪为团队框体标记的其他减益。"
L["Other Frames"] = "其他框体"
L["Others' Heals"] = "他人的治疗"
L["Others' Heals Color"] = "他人的治疗颜色"
L["Others Only"] = "仅他人"
L["Out of Combat"] = "非战斗中"
L["Out of combat"] = "脱离战斗"
L["Out of Combat Frame Fade"] = "非战斗中框体渐隐"
L["Out of Combat Only"] = "仅非战斗时"
L["Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."] = "非战斗状态下，鼠标所在的框体会使用战斗中的不透明度，以便你仍能清晰查看并与其互动。"
L["Out of Range"] = "超出距离"
--[[Translation missing --]]
--[[ L["Out of range and out of combat fading."] = "Out of range and out of combat fading."--]] 
L["Out of Range Text"] = "超出范围文本"
--[[Translation missing --]]
--[[ L["Outer"] = "Outer"--]] 
--[[Translation missing --]]
--[[ L["Outer: the portrait's side, on the edge away from the frame."] = "Outer: the portrait's side, on the edge away from the frame."--]] 
L["Outline"] = "描边"
L["Outlines the whole frame"] = "为整个框体添加轮廓"
--[[Translation missing --]]
--[[ L["Overflow (%)"] = "Overflow (%)"--]] 
--[[Translation missing --]]
--[[ L["overlap"] = "overlap"--]] 
L["Overlapping rule"] = "重叠规则"
L["Overlaps with \"%s\""] = "与 \"%s\" 重叠"
L["Overlaps with \"%s\" (%d-%d)"] = "与 \"%s\" 重叠 (%d-%d)"
L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "与规则 %s 存在重叠。对于它们共有的名称，列表中位置更靠上的规则生效。"
L["Overlay (on health bar)"] = "覆盖 (在生命条上)"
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
L["Overlay Source"] = "覆盖层来源"
L["Overridden"] = "已覆盖"
L["Overridden by Auto Layout"] = "被自动布局覆盖"
L["Overridden in this layout"] = "在此布局中已覆盖"
L["Override active"] = "覆盖生效中"
L["Override Border"] = "覆盖边框"
L["Override Details"] = "覆盖细节"
L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "覆盖插件的显示语言。自动跟随你的魔兽世界客户端语言。翻译文本由社区贡献，并且可能不完整。"
L["Overriding inherited value"] = "正在覆盖继承值"
L["Owner's Class Color"] = "主人的职业颜色"
--[[Translation missing --]]
--[[ L["Padding"] = "Padding"--]] 
--[[Translation missing --]]
--[[ L["Page Tips"] = "Page Tips"--]] 
L["Pain"] = "痛苦值"
L["Paladin"] = "圣骑士"
--[[Translation missing --]]
--[[ L["Paladin Blessing"] = "Paladin Blessing"--]] 
L["Pandemic"] = "效果叠加窗口"
L["Pandemic Color"] = "效果叠加窗口颜色"
L["Parentheses  (name)"] = "圆括号  (名字)"
--[[Translation missing --]]
--[[ L["Parse a string first."] = "Parse a string first."--]] 
L["Parse String"] = "解析字符串"
--[[Translation missing --]]
--[[ L["Part"] = "Part"--]] 
L["Party"] = "小队"
L["PARTY"] = "小队"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = "小队 & 团队的 %s 设置已进行同步。点击以停止同步。"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = "小队 & 团队的 %s 设置已进行同步。点击以停止同步。"
--[[Translation missing --]]
--[[ L["Party and raid frames: layout, bars, auras and indicators."] = "Party and raid frames: layout, bars, auras and indicators."--]] 
L["Party Frames"] = "小队框体"
L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = "小队框体当前已禁用。此处的更改将在“常规”标签页中重新启用小队并重载界面后生效。"
L["Party frames are disabled. Enable them in General settings to use party test mode."] = "小队框体已禁用。请在常规设置中启用它们以使用小队测试模式。"
L[ [=[Party Frames
Drag to move]=] ] = [=[小队框体
拖动以移动]=]
L["Party Pinned %d"] = "小队已固定 %d"
L["Party Position"] = "小队位置"
L["Party Slot %d"] = "小队第 %d 位"
L["Party to Raid"] = "复制小队配置到团队"
L["Party: %s"] = "小队: %s"
L["Party-only feature"] = "仅限小队的功能"
L["Paste a filter string to import:"] = "粘贴筛选器字符串以导入:"
L["Paste a profile string to import:"] = "粘贴一个配置字符串以导入:"
--[[Translation missing --]]
--[[ L["Paste a string first."] = "Paste a string first."--]] 
--[[Translation missing --]]
--[[ L["Paste any DandersFrames string: a profile, a click-cast profile or a filter."] = "Paste any DandersFrames string: a profile, a click-cast profile or a filter."--]] 
L["Paste string above, then Parse"] = "在上方粘贴字符串，然后点击解析"
L["Paste the wizard export string below:"] = "请在下方粘贴向导导出字符串："
L["Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."] = "路径相对于你的 WoW 文件夹，且必须以 Interface\\ 开头。粘贴完整路径也可以 — “Interface”之前的部分会被自动剥离。留空则使用 DF 图标。"
L["Pattern:"] = "模式:"
L["Pending Text"] = "待处理文本"
L["Per-aura overrides"] = "每光环覆写设置"
L["Percent"] = "百分比"
L["Percentage"] = "百分比"
L["Performance"] = "性能"
L["Permanent Mover"] = "常驻移动器"
L["Per-setting reset is not available for Aura Designer"] = "光环设计器不支持重置单项设置"
L["Persist (sec)"] = "持续 (秒)"
L["Persist (seconds)"] = "持续保留 (秒)"
L["Personal Targeted"] = "个人目标"
L["Personal Targeted Spells"] = "个人目标法术"
L["Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"] = "个人指向性法术: 施法拾取、目标变更，以及施法被跳过的原因"
--[[Translation missing --]]
--[[ L["PET"] = "PET"--]] 
--[[Translation missing --]]
--[[ L["Pet"] = "Pet"--]] 
L["Pet Buffs"] = "宠物增益"
L["Pet frame lifecycle and visibility"] = "宠物框体生命周期与可见性"
L["Pet Frame Settings"] = "宠物框体设置"
L["Pet Frames"] = "宠物框体"
L["Pet frames are grouped together in a separate container."] = "宠物框体在独立容器中分组"
L["Pet frames are positioned relative to their owner's frame."] = "宠物框体相对于主人框体定位"
L["Pet Spacing"] = "宠物间距"
L["Phased"] = "跨位面"
L["Phased Icon"] = "跨位面图标"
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
L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "在下方为此布局选择一个文本设计器预设。“继承 (全局)”将跟随你的全局设置。"
L["Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "在下方为此布局选择一个文本设计器模板。“继承 (全局)”将跟随你的全局设置。"
L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "在下方为此布局选择一个光环设计器预设。“继承 (全局)”将跟随你的全局设置。"
L["Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "在下方为此布局选择一个光环设计器模板。“继承 (全局)”将跟随你的全局设置。"
--[[Translation missing --]]
--[[ L["Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."] = "Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."--]] 
--[[Translation missing --]]
--[[ L["Pick two frames, then Link."] = "Pick two frames, then Link."--]] 
L["Picked setting: %s%s%s from tab %s%s%s"] = "已选取设置: %s%s%s，来自选项卡 %s%s%s"
--[[Translation missing --]]
--[[ L["Pill"] = "Pill"--]] 
--[[Translation missing --]]
--[[ L["Pin"] = "Pin"--]] 
--[[Translation missing --]]
--[[ L["Pin settings in popout"] = "Pin settings in popout"--]] 
L["Ping Icon"] = "信号图标"
--[[Translation missing --]]
--[[ L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=]--]] 
L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[团队中的信号图标需要在后台运行隐藏的暴雪团队框体。需要重载界面才能生效。

是否立即重载?]=]
L["Pinned"] = "已固定"
L["pinned"] = "已固定"
L["Pinned %d"] = "已固定 %d"
L["Pinned Frames"] = "固定框体"
L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "已固定框体是小队/团队专属功能。保持启用可在竞技场和战场中将其隐藏，因为频繁的单位变动可能影响性能。此设置同时适用于小队和团队的固定集合。"
L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "已固定框体基于你的小队或团队框体 — 请在下方选择基于哪一个。更改任意设置即可为这些框体单独覆盖该设置; 使用被覆盖设置旁边的重置按钮可将其还原为继承值。"
L["Pinned frames init, layout changes, boss handler, test mode"] = "已固定框体初始化、布局变更、首领处理器、测试模式"
L["Pinned Units"] = "已固定的单位"
L["Pip Color"] = "资源点颜色"
--[[Translation missing --]]
--[[ L["Pip Gap"] = "Pip Gap"--]] 
L["Pip Height"] = "资源点高度"
--[[Translation missing --]]
--[[ L["Pips"] = "Pips"--]] 
--[[Translation missing --]]
--[[ L["Pixel-Perfect"] = "Pixel-Perfect"--]] 
L["Pixel-Perfect Scaling"] = "像素完美缩放"
L["Place %s at %s"] = "将 %s 放置于 %s"
L["Placed"] = "已放置"
L["PLACED ON FRAME"] = "放置于框体上"
L["Placed on the Frame"] = "放置于框体上"
--[[Translation missing --]]
--[[ L["Placement"] = "Placement"--]] 
L["PLACEMENT"] = "位置"
L["Play Once"] = "播放一次"
L["Play when the buff is applied"] = "在增益施加时播放"
--[[Translation missing --]]
--[[ L["Player"] = "Player"--]] 
--[[Translation missing --]]
--[[ L["PLAYER"] = "PLAYER"--]] 
--[[Translation missing --]]
--[[ L["Player (in raid)"] = "Player (in raid)"--]] 
--[[Translation missing --]]
--[[ L["Player and Target show different icons (resting, combat, leader)."] = "Player and Target show different icons (resting, combat, leader)."--]] 
L["Player Dispellable"] = "玩家可驱散"
L["Player Frames"] = "玩家框体"
L["Player Range"] = "玩家人数范围"
--[[Translation missing --]]
--[[ L["Player, target, target of target, focus, pet and boss frames."] = "Player, target, target of target, focus, pet and boss frames."--]] 
--[[Translation missing --]]
--[[ L["Players"] = "Players"--]] 
L["Players Grow From"] = "玩家增长方向"
L["Players Per Column"] = "每列玩家数"
L["Players Per Row"] = "每行玩家数"
L["Players stack horizontally, groups grow top-to-bottom."] = "玩家水平排列，各组自上而下增长。"
L["Players stack vertically, groups grow left-to-right."] = "玩家垂直排列，各组自左向右增长。"
L["Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."] = "你手动添加的玩家 (通过拖动、职责按钮或“添加离线玩家”) 将始终保持固定。此设置仅影响按职责自动添加的成员: 保持启用可在其离线或离队后继续保留，关闭则会将其从集合中移除。"
L["Plays a sound. Nothing changes on the frame."] = "播放音效。框体本身不会有任何变化。"
--[[Translation missing --]]
--[[ L["Plays your chosen sound when a group member's cooldown makes them worth infusing."] = "Plays your chosen sound when a group member's cooldown makes them worth infusing."--]] 
L["Please enter a macro name"] = "请输入宏名称"
L["Please enter a profile name."] = "请输入配置名称。"
L["Please enter a spell name"] = "请输入法术名称"
L["Please enter macro text"] = "请输入宏文本"
L["Please select an action!"] = "请选择一个动作!"
L["Please set a binding key first."] = "请先设置绑定按键。"
L["Poison"] = "中毒"
--[[Translation missing --]]
--[[ L["Poison debuffs, whoever can dispel them."] = "Poison debuffs, whoever can dispel them."--]] 
L["Popup and dialog config errors"] = "弹窗与对话框配置错误"
--[[Translation missing --]]
--[[ L["Portrait"] = "Portrait"--]] 
--[[Translation missing --]]
--[[ L["Portrait Alpha"] = "Portrait Alpha"--]] 
--[[Translation missing --]]
--[[ L["Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."] = "Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."--]] 
L["Position"] = "位置"
L["Position & anchors"] = "位置与锚点"
--[[Translation missing --]]
--[[ L["Position & Direction"] = "Position & Direction"--]] 
L["Position managed by: %s"] = "位置由以下模块管理： %s"
--[[Translation missing --]]
--[[ L["position mirrored"] = "position mirrored"--]] 
--[[Translation missing --]]
--[[ L["position mirrored, size and style shared"] = "position mirrored, size and style shared"--]] 
L["Position Overridden"] = "位置已覆盖"
L["Position reset."] = "位置已重置。"
--[[Translation missing --]]
--[[ L["position shared"] = "position shared"--]] 
--[[Translation missing --]]
--[[ L["position, size and style shared"] = "position, size and style shared"--]] 
--[[Translation missing --]]
--[[ L["Positions mirror. %s keeps its own size and style."] = "Positions mirror. %s keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Potions"] = "Potions"--]] 
L["Power"] = "能量"
L["Power %"] = "能量 %"
L["Power Bar Alpha"] = "能量条透明度"
L["Power Bar Color"] = "能量条颜色"
L["Power Bar Height"] = "能量条高度"
L["Power Deficit"] = "能量缺失"
L["Power Externals"] = "外部能量增益"
--[[Translation missing --]]
--[[ L["Power Infusion"] = "Power Infusion"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion Helper"] = "Power Infusion Helper"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion, their cooldown, or one per cooldown they have up."] = "Power Infusion, their cooldown, or one per cooldown they have up."--]] 
L["Power Type"] = "能量类型"
L["Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."] = "“能量类型”会为每种资源赋予其游戏内固有颜色 — 蓝色法力、黄色能量、红色怒气。“职业”则按单位的职业为每条进度条着色，“自定义”对所有人使用同一固定颜色。"
L["Power Type String"] = "能量类型字符串"
L["Power Word: Fortitude (Priest)"] = "真言术：韧 (牧师)"
L["Pre-configure players before they join the group"] = "在玩家加入队伍前提前添加到高亮单位名单中"
L["Prefix"] = "前缀"
L["Preset:"] = "预设："
--[[Translation missing --]]
--[[ L["Preset: %s"] = "Preset: %s"--]] 
--[[Translation missing --]]
--[[ L["Presets"] = "Presets"--]] 
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[按任意键、鼠标按钮或滚轮
(可配合修饰键)]=]
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[按任意键、鼠标按钮或滚轮
(可配合修饰键)]=]
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "按 Ctrl+A 全选，然后 Ctrl+C 复制"
L["Press Ctrl+C to copy, then Escape to close"] = "按 Ctrl+C 复制，按 Esc 关闭"
L["Press Ctrl+C to copy:"] = "按 Ctrl+C 复制:"
L["Press key/click/scroll..."] = "按键/点击/滚轮..."
L["Preview"] = "预览"
--[[Translation missing --]]
--[[ L["Preview Frames"] = "Preview Frames"--]] 
L["Preview placeholder (visual mockup)"] = "预览占位 (视觉示意)"
L["Preview Scale"] = "预览尺寸缩放"
L["Preview Sound"] = "试听"
L["Preview:"] = "预览:"
L["Priest"] = "牧师"
L["Priority"] = "优先级"
L["Priority Debuffs"] = "优先减益"
L["Priority:"] = "优先级:"
L["Private Aura Dispel Overlay"] = "私密光环驱散叠加层"
L["Private Aura Dispels"] = "私有光环驱散"
L["Private Aura Overlay Setup"] = "私密光环叠加层设置"
L["Proc"] = "触发"
L["Proc Start Flash"] = "触发起始闪光"
--[[Translation missing --]]
--[[ L["Profile"] = "Profile"--]] 
L["Profile \"%s\" has no overrides."] = "配置 \"%s\" 没有覆盖项。"
L["Profile '%s' already exists."] = "配置 '%s' 已存在"
L["Profile '%s' does not exist."] = "配置“%s”不存在。"
L["Profile Actions"] = "配置操作"
L["Profile imported successfully!"] = "配置导入成功！"
L["Profile imported: %s"] = "已导入配置: %s"
L["Profile load, save, switch, full refresh"] = "配置加载、保存、切换、完全刷新"
L["Profile matched to loadout"] = "配置已匹配配装方案"
L["Profile Name"] = "配置名称"
L["Profile not found"] = "未找到配置"
--[[Translation missing --]]
--[[ L["Profile reset to defaults: %s"] = "Profile reset to defaults: %s"--]] 
L["Profile Settings"] = "配置设置"
L["Profile switch to '%s' queued (in combat)"] = "已排队切换至配置“%s” (战斗中)"
L["Profile:"] = "配置:"
L["Profile: %s"] = "配置：%s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[配置：%s%s%s 

%s%d 兼容%s  %s%d 不兼容%s  %s%d 总计%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[配置：%s%s%s 

%s%d 兼容%s  %s%d 不兼容%s  %s%d 总计%s]=]
L["Profiles"] = "配置"
--[[Translation missing --]]
--[[ L["Profiles From Another Game Version"] = "Profiles From Another Game Version"--]] 
L["Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."] = "配置同时包含小队和团队设置。无论当前选择的是哪个模式标签页，导出和导入始终作用于整个配置。使用每列中的“导出给”和“导入给”复选框来选择包含哪个模式的设置。"
--[[Translation missing --]]
--[[ L["Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."] = "Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."--]] 
L["Pull Timer"] = "拉怪倒计时"
L["Pull Timer Duration"] = "拉怪倒计时时长"
L["Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."] = "将边框向内拉 (正值) 或向外推 (负值)。粗细决定线条的厚度，内缩决定其距边缘的距离，偏移则使整个边框整体横向滑动。"
L["Pulsate"] = "脉动"
L["Pulsate Backing Frame"] = "背景框体脉动"
L["Pulsate Border"] = "脉冲边框"
L["Pulse"] = "脉冲"
L["Pulse Animation"] = "脉冲动画"
L["Pulse Overlay"] = "脉冲叠加层"
L["Pulses the highlight in and out instead of holding it steady."] = "使高亮效果以脉冲方式忽明忽暗，而非保持稳定。"
--[[Translation missing --]]
--[[ L["Purgeable"] = "Purgeable"--]] 
L["Purple"] = "紫色"
L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "在敌人即将攻击的小队成员身上显示一个图标，方便你对即将到来的危险作出反应。其原理是通过职业、职责、种族和性别，将敌人的目标匹配到你的队伍成员。"
--[[Translation missing --]]
--[[ L["PvP Icon"] = "PvP Icon"--]] 
--[[Translation missing --]]
--[[ L["Quarter"] = "Quarter"--]] 
L["Question"] = "问题"
L["Question:"] = "问题："
L["Quick Bind"] = "快捷绑定"
L["Quick Bind Mode"] = "快捷绑定模式"
L["Quick Macro"] = "快捷宏"
L["Quick Macro Builder"] = "快捷宏构建器"
L["QUICK PRESETS"] = "预设"
L["Quick Switch CC Profile"] = "快速切换点击施法配置"
L["Quick Switch Profile"] = "快速切换 DF 配置"
L["Race"] = "种族"
L["Race / Level / Faction"] = "种族 / 等级 / 阵营"
L["Racial"] = "种族天赋"
L["Racials"] = "种族天赋"
L["Rage"] = "怒气"
L["Raid"] = "团队"
L["RAID"] = "团队"
L["Raid Auto Layouts"] = "团队模式自动布局"
L["Raid Buffs"] = "团队增益"
L["Raid container position writes (jumping/stuck-position bug)"] = "团队容器位置写入 (跳动/位置卡住问题)"
L["Raid Cooldowns"] = "团队技能冷却"
L["Raid Debuffs"] = "团队减益"
L["Raid Frames"] = "团队框体"
L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "团队框体当前已禁用。此处的更改将在“常规”标签页中重新启用团队并重载界面后生效。"
L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "团队框体已禁用。请在常规设置中启用它们以使用团队测试模式。"
L["Raid frames centered."] = "团队框体已居中。"
L["Raid Group %d"] = "团队第 %d 组"
L["Raid Group %d (header)"] = "团队第 %d 组 (标题栏)"
L["Raid Group Labels"] = "团队分组标签"
L["Raid In Combat"] = "战斗中的团队增益"
L["Raid Layout Mode"] = "团队布局模式"
L["Raid Pinned %d"] = "团队已固定 %d"
L["Raid Position"] = "团队位置"
L["Raid position reset."] = "团队位置已重置。"
L["Raid Role (MT/MA)"] = "团队职责 (MT/MA)"
L["Raid Role Icon (MT/MA)"] = "团队职责图标 (MT/MA)"
L["Raid Slot %d"] = "团队第 %d 位"
L["Raid Target Icon"] = "团队标记图标"
L["Raid to Party"] = "复制团队配置到小队"
L["Raid/Party"] = "团队/小队"
L["Raid: %s"] = "团队: %s"
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[团队: 分组布局在每组内排序。
平铺网格布局对所有玩家一起排序。]=]
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[团队: 分组布局在每组内排序。
平铺网格布局对所有玩家一起排序。]=]
L["Raids"] = "团队副本"
L["Raids, battlegrounds (1-40)"] = "团队、战场（1-40人）"
L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "如果叠加层在窄而宽的框体上被框体文本遮挡，请提高层级或框体层级。"
L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "如果首领减益图标在小尺寸图标下渲染于框体之后，请将其提高至“高”。"
--[[Translation missing --]]
--[[ L["Range"] = "Range"--]] 
L["Range Check Interval"] = "距离检查间隔"
L["Range Check Spell"] = "距离检查法术"
L["Range fading checks and cache decisions"] = "距离渐隐检测与缓存决策"
L["Ranged DPS"] = "远程 DPS"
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
L["Ready Check"] = "就位确认"
L["Ready Check Icon"] = "就位确认图标"
--[[Translation missing --]]
--[[ L["Ready to add"] = "Ready to add"--]] 
L["Ready to copy"] = "准备复制"
L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "根据你当前内置的名字、生命值和状态文本重新构建元素列表。此操作将替换此模式下所有现有的文本设计器元素。"
L["Received Nicknames"] = "已收到的昵称"
L["Received nicknames"] = "已收到的昵称"
L["Received only"] = "仅接收"
L["Recent"] = "最近"
L["Recolours the frame background"] = "重新着色框体背景"
L["Recolours the frame itself"] = "重新着色框体本身"
L["Recolours the health bar"] = "重新着色生命值条"
L["Recolours the health numbers"] = "重新着色生命值数字"
L["Recolours the player's name"] = "重新着色玩家姓名"
L["Recommendation:"] = "建议:"
L["Recommended"] = "推荐"
L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "建议: 启用“全部减益”以查看所有相关减益，对治疗职业尤其重要。"
L["Recovered %d raid settings from interrupted auto layout editing session."] = "已从中断的自动布局编辑会话中恢复 %d 项团队设置。"
L["Red"] = "红色"
L["Red X"] = "红色 X"
--[[Translation missing --]]
--[[ L["Redid: %s"] = "Redid: %s"--]] 
--[[Translation missing --]]
--[[ L["Redo"] = "Redo"--]] 
L["Reduced Max Health"] = "生命值上限扣除"
L["Refresh"] = "刷新"
L["Reload"] = "重载界面"
L["Reload & Disable Blizzard Party"] = "重载界面并禁用暴雪小队框体"
L["Reload & Disable Blizzard Raid"] = "重载界面并禁用暴雪团队框体"
L["Reload & Enable Blizzard Party"] = "重载界面并启用暴雪小队框体"
L["Reload & Enable Blizzard Raid"] = "重载界面并启用暴雪团队框体"
L["Reload Later"] = "稍后重载"
L["Reload Now"] = "立即重载"
L["Reload Required"] = "需要重载界面"
L["Reload separators and init confirmation"] = "重新加载分隔符并初始化确认"
--[[Translation missing --]]
--[[ L["Reload to finish turning on Unit Frames."] = "Reload to finish turning on Unit Frames."--]] 
L["Reload UI"] = "重新加载UI"
--[[Translation missing --]]
--[[ L["Remaining"] = "Remaining"--]] 
--[[Translation missing --]]
--[[ L["Remaining / Total"] = "Remaining / Total"--]] 
L["Remove"] = "移除"
L["Remove all bindings from the current profile."] = "从当前配置中移除所有绑定。"
L["Remove Offline"] = "移除离线玩家"
L["Remove Pinned Set"] = "移除固定集合"
--[[Translation missing --]]
--[[ L["Remove this bar."] = "Remove this bar."--]] 
L["Remove this condition group."] = "移除此条件组。"
L["Remove this pinned set? Its members and settings will be lost."] = "移除此固定集合吗? 其成员和设置都将丢失。"
--[[Translation missing --]]
--[[ L["Remove this ring."] = "Remove this ring."--]] 
L["Remove this stop"] = "移除此节点"
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "移除此自动布局中的所有“光环设计器”覆盖项，使其恢复与全局配置一致。"
--[[Translation missing --]]
--[[ L["Removes this link. Both frames keep the settings they have now. Nothing is reset."] = "Removes this link. Both frames keep the settings they have now. Nothing is reset."--]] 
L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."] = "将该集合的已固定成员从你的主小队/团队框体中移除，使其仅出现在固定集合中。此设置在非战斗状态下生效，你的框体排序设置不受影响。"
--[[Translation missing --]]
--[[ L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."--]] 
L["Removes your player frame from the DandersFrames party display."] = "从 DandersFrames 小队显示中移除你的玩家框体"
L["Rename"] = "重命名"
--[[Translation missing --]]
--[[ L["Rename Current Profile"] = "Rename Current Profile"--]] 
L["Rename filter:"] = "重命名筛选器:"
L["Rename preset:"] = "重命名预设:"
L["Rename Profile"] = "重命名配置"
L["Rename template:"] = "重命名模板:"
--[[Translation missing --]]
--[[ L["Renamed profile '%s' to '%s'."] = "Renamed profile '%s' to '%s'."--]] 
L["Renamed profile: %s → %s"] = "已重命名配置: %s → %s"
L["Rendering"] = "渲染"
L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "使用有向距离场平滑渲染文本，无论大小都能获得更清晰的边缘。仅适用于“无”和“轮廓”样式（不适用于单色、粗体或阴影）。"
L["Replace"] = "替换"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "用 DandersFrames 颜色选择器替换暴雪的颜色选择器"
L["Replace Buffs"] = "替换增益"
L["Replace character names with custom nicknames on party and raid frames."] = "在小队和团队框体上，用自定义昵称替换角色名字。"
L["Request"] = "请求"
L["Res + Mass"] = "复活 + 群体复活"
L["Res + Mass + Combat"] = "复活 + 群体复活 + 战复"
L["Reset"] = "重置"
L["Reset %d %s settings to defaults."] = "已将 %d 个 %s 设置重置为默认值。"
L["Reset %s settings on %s mode to defaults. Other settings are not affected."] = "将 %s 模式下的 %s 设置重置为默认值。其他设置不受影响。"
L["Reset %s settings to defaults. This cannot be undone."] = "将 %s 设置重置为默认值。此操作无法撤销。"
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=]--]] 
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[将 %s 设置重置为默认值吗?

%s

此操作无法撤销。]=]
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=]--]] 
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[将 %s 设置重置为默认值吗?

此操作无法撤销。]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[将 %s 设置重置为默认值吗?

此操作仅影响当前 %s 模式下的 %s 设置。此操作无法撤销。]=]
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[将 %s 设置重置为默认值吗?

%s

此操作无法撤销。]=]
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[将 %s 设置重置为默认值吗?

此操作无法撤销。]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[将 %s 设置重置为默认值吗?

此操作仅影响当前 %s 模式下的 %s 设置。此操作无法撤销。]=]
--[[Translation missing --]]
--[[ L["Reset %s?"] = "Reset %s?"--]] 
L["Reset All Aura Configs"] = "重置所有光环设置"
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[将所有光环配置重置为默认值吗?

此操作无法撤销。]=]
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[将所有光环配置重置为默认值吗?

此操作无法撤销。]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[确定要将此自动布局中的所有“光环设计器”设置重置为与全局配置一致吗？

此操作不可撤销。]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[确定要将此自动布局中的所有“光环设计器”设置重置为与全局配置一致吗？

此操作不可撤销。]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[确认将所有绑定重置为默认？
这将会变为：
• 左键单击 = 目标单位 
• 右键单击 = 打开菜单

%s此操作不可撤销。%s]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[确认将所有绑定重置为默认？
这将会变为：
• 左键单击 = 目标单位 
• 右键单击 = 打开菜单

%s此操作不可撤销。%s]=]
L["Reset All to Default"] = "全部重置为默认"
L["Reset Aura Designer to Global"] = "将光环设计器重置为全局设置"
L["Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."] = "将绑定重置为默认值 (目标 + 菜单)。已移除 %d 个自定义绑定。"
L["Reset Border to Inherited"] = "将边框重置为继承值"
L["Reset Colors to Default"] = "将颜色重置为默认值"
--[[Translation missing --]]
--[[ L[ [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=] ] = [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=]--]] 
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[确定要将当前配置恢复为默认？
这将同时重置小队和团队的设置。]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[确定要将当前配置恢复为默认？
这将同时重置小队和团队的设置。]=]
L["Reset Page"] = "重置本页面"
L["reset party + raid profiles to defaults"] = "将小队+团队配置重置为默认值"
L["Reset Position"] = "重置位置"
L["Reset Position to Global"] = "将位置重置为全局值"
L["Reset Profile to Defaults"] = "将配置重置为默认"
L["reset settings window size/position"] = "重置设置窗口大小/位置"
L["Reset this setting to its global value."] = "将此设置重置为全局值。"
L["Reset to Default"] = "重置为默认值"
L["Reset to Defaults"] = "重置为默认"
L["Reset to Global"] = "重置为全局"
L["Reset to Global Order"] = "重置为全局排序"
L["Reset to inherited value"] = "重置为继承值"
L["Reset: %s"] = "重置: %s"
--[[Translation missing --]]
--[[ L["Resolve"] = "Resolve"--]] 
L["Resource Bar"] = "资源条"
L["Resource Bar Settings"] = "资源条设置"
L["Resource Colors"] = "资源颜色"
L["Rested Indicator"] = "休息状态"
--[[Translation missing --]]
--[[ L["Resting Icon"] = "Resting Icon"--]] 
L["Restore this filter's spell list to its defaults. Other filters are not affected."] = "将此筛选器的法术列表恢复为默认值。其他筛选器不受影响。"
--[[Translation missing --]]
--[[ L["Result"] = "Result"--]] 
L["Result: %s"] = "结果: %s"
L["Resurrection"] = "复活"
L["Resurrection Icon"] = "复活图标"
L["Resurrection Icon Tooltips"] = "复活图标鼠标提示"
L["Resurrection Incoming"] = "复活传入"
L["Resurrection Pending"] = "复活待处理"
L["Reverse Fill"] = "反向填充"
L["Reverse Fill Direction"] = "反向填充方向"
L["Reverse Order"] = "反向排序"
L["Reverse Overlay Fill"] = "反向覆盖填充"
L["Reverse Position"] = "反向位置"
L["Reverse the sort direction."] = "反转排序方向。"
L["Right"] = "右"
L["Right Click"] = "右键单击"
L["Right Edge"] = "右侧边缘"
L["Right Edge is not available in the Blizzard API."] = "暴雪 API 不支持“右侧边缘”。"
L["Right of Health Bar"] = "生命条右侧"
L["Right of Owner"] = "主人右侧"
L["Right of Party"] = "小队右侧"
L["Right of Raid"] = "团队右侧"
L["Right to Left"] = "从右到左"
L["Right-click"] = "右键单击"
L["Right-click to delete"] = "右键点击以删除"
L["Right-click to save"] = "右键点击以保存"
L["Right-Click:"] = "右键点击:"
L["Right-click: Edit/View"] = "右键单击：编辑/浏览"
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
L["Ripple"] = "波纹"
L["Rogue"] = "潜行者"
L["Role"] = "职责"
L["Role Colors"] = "职责颜色"
L["Role Debuffs"] = "职责减益"
L["Role Icon"] = "职责图标"
L["Role icon show/hide decisions and combat transitions"] = "职责图标显示/隐藏决策与战斗状态切换"
L["Role Priority"] = "职责优先级"
--[[Translation missing --]]
--[[ L["Roles"] = "Roles"--]] 
--[[Translation missing --]]
--[[ L["Rounded Box"] = "Rounded Box"--]] 
--[[Translation missing --]]
--[[ L["Rounded Corners"] = "Rounded Corners"--]] 
L["Row Spacing"] = "行间距"
L["Rows"] = "行"
L["Rows Grow From"] = "行增长方向"
L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "规则 #%d (%s) 在列表中位置更靠前，已经匹配这些名称，因此该规则永远不会生效。请将其移动到 #%d 之上以启用。"
L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "规则按从上到下的顺序检查 — 第一个匹配名称的规则生效。拖动某一行的把手可调整优先级。"
L["Run"] = "运行"
L["Run %s again to turn this off."] = "再次运行 %s 以关闭此功能。"
L["Run Overlay Setup Wizard"] = "运行叠加层设置向导"
L["Run Script"] = "运行脚本"
L["Run Setup Wizard"] = "运行向导"
L["Runic Power"] = "符文能量"
L["Runtime"] = "运行时"
L["Runtime: %s"] = "运行时长: %s"
L["s"] = "秒"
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
L["Save"] = "保存"
L["Save & Close"] = "保存并关闭"
L["Save Anyway"] = "仍然保存"
L["Save Changes"] = "保存更改"
L["Saved"] = "已保存"
L["Saved Nicknames"] = "已保存的昵称"
L["Saved nicknames"] = "保存的昵称"
L["Scale"] = "缩放"
--[[Translation missing --]]
--[[ L["Scale the settings window."] = "Scale the settings window."--]] 
L["Screen (Free)"] = "屏幕 (自由)"
L["Script executed successfully."] = "脚本已成功执行。"
L["Script Runner"] = "脚本运行器"
L["Scroll Down"] = "向下滚动"
L["Scroll Up"] = "向上滚动"
--[[Translation missing --]]
--[[ L["Search every setting..."] = "Search every setting..."--]] 
L["Search fonts..."] = "搜索字体..."
L["Search Results"] = "搜索结果"
L["Search sounds..."] = "搜索声音..."
L["Search spells..."] = "搜索法术..."
L["Search textures..."] = "搜索材质..."
L["Search unavailable during combat"] = "战斗中无法搜索"
L["Search..."] = "搜索..."
--[[Translation missing --]]
--[[ L["Second frame"] = "Second frame"--]] 
L["Seconds"] = "秒"
L["Secure header creation, attributes and re-anchoring"] = "安全标题创建、属性设置与重新锚定"
L["Secure position handler trigger and snippet runs"] = "安全位置处理器触发与代码片段运行"
L["Secure sort handler, snippets and frame registration"] = "安全排序处理器、代码片段与框体注册"
L["See Also:"] = "另见:"
L["Segment Reveal"] = "分段显现"
--[[Translation missing --]]
--[[ L["Select"] = "Select"--]] 
L["Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."] = "选择一个减益将其从此进度条中隐藏。这些是游戏允许我们隐藏的唯一减益。"
L["Select a destination"] = "选择目标位置"
--[[Translation missing --]]
--[[ L["Select a filter"] = "Select a filter"--]] 
L["Select a spell"] = "选择一个法术"
L["Select a step to edit"] = "选择要编辑的步骤"
L["Select All Text"] = "全选文本"
L["Select any tab"] = "选择任意选项卡"
L["Select Class"] = "选择职业"
L["Select indicator..."] = "选择指示器.."
L["Select or create a wizard"] = "选择或创建向导"
L["Select trigger for %s"] = "为 %s 选择触发器"
L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."] = "选择用于距离检查的法术，自动将使用你专精的默认治疗/友方法术"
L["Select..."] = "选择..."
L["Selected filters are combined — a buff matching any of them is shown."] = "所选筛选器会合并生效 — 匹配其中任意一个的增益都会显示。"
L["Selected: %d"] = "已选择: %d"
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[选择一个选项将禁用其他插件
并重新加载你的界面。]=]
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[选择一个选项将禁用其他插件
并重新加载你的界面。]=]
L["Selection"] = "选择"
L["Selection Highlight"] = "选中高亮"
L["Selection Settings"] = "选中设置"
--[[Translation missing --]]
--[[ L["Selection, hover, aggro and threat highlights."] = "Selection, hover, aggro and threat highlights."--]] 
L["Self"] = "自己"
L["Self Position"] = "自身位置"
L["Self-Target Color"] = "自我目标颜色"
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
L["Separate Combat Fade"] = "独立的战斗渐隐"
L["Separate In-Combat Fade"] = "独立的战斗中渐隐"
L["Separate Melee & Ranged DPS"] = "分离近战和远程 DPS"
L["Separate Pet Group"] = "独立宠物分组"
L["Separator"] = "分隔符"
--[[Translation missing --]]
--[[ L["Set 3D Portrait to 3D Model to change this."] = "Set 3D Portrait to 3D Model to change this."--]] 
L["Set a font and outline style, then click Apply to update ALL text elements."] = "设置字体和描边样式，然后点击应用以更新所有文本元素"
--[[Translation missing --]]
--[[ L["Set by the active auto layout"] = "Set by the active auto layout"--]] 
--[[Translation missing --]]
--[[ L["Set by this auto layout"] = "Set by this auto layout"--]] 
L["Set Focus"] = "设置焦点"
--[[Translation missing --]]
--[[ L["Set for this pinned set"] = "Set for this pinned set"--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Bars to change this."] = "Set Frame Style to Bars to change this."--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Ring to change this."] = "Set Frame Style to Ring to change this."--]] 
L["Set per indicator. Can't blend colors — always steps."] = "按指示器单独设置。无法混合颜色 — 始终以阶梯方式切换。"
L["Set the per-dispel-type colours on the %s."] = "在 %s 上设置各驱散类型对应的颜色。"
--[[Translation missing --]]
--[[ L["Set up its Triggers, then add effects the same way as any other pool."] = "Set up its Triggers, then add effects the same way as any other pool."--]] 
L["Set up separately for each specialization."] = "为每个天赋专精单独设置。"
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[设置：%s
当前值：%s

输入要设置的数值，或为用户高亮显示。]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[设置：%s
当前值：%s

选择“%s”时应执行什么操作？]=]
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[设置：%s
当前值：%s

输入要设置的数值，或为用户高亮显示。]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[设置：%s
当前值：%s

选择“%s”时应执行什么操作？]=]
L["Settings"] = "设置"
L["Settings Font"] = "设置选项字体"
L["Settings Font Outline"] = "设置选项字体描边"
L["Settings on this page apply globally — changes persist across both the Party and Raid sections."] = "本页面的设置为全局生效——变更将同时作用于小队和团队。"
L["Settings Panel Appearance"] = "设置面板外观"
L["Settings search: breadcrumb resolution and navigation failures"] = "设置搜索: 路径解析与导航失败"
--[[Translation missing --]]
--[[ L["Settings that start out different on each frame."] = "Settings that start out different on each frame."--]] 
L["Settings to Apply"] = "待应用的设置"
L["Settings to include"] = "要包含的设置"
L["Settings window internals — slider drag paths, relayout"] = "设置窗口内部机制 — 滑块拖动路径、重新布局"
L["Setup"] = "设置"
--[[Translation missing --]]
--[[ L["Setup wizard strings are no longer supported."] = "Setup wizard strings are no longer supported."--]] 
L["Setup Wizards"] = "设置向导"
L["Shadow"] = "阴影"
L["Shadow Color"] = "阴影颜色"
L["Shadow Colour"] = "阴影颜色"
L["Shadow offset and colour are controlled in General > Global Fonts."] = "阴影偏移与颜色在“常规 > 全局字体”中控制。"
L["Shadow offset and colour are set in %s."] = "阴影偏移与颜色在 %s 中设置。"
L["Shadow Offset X"] = "阴影偏移 X"
L["Shadow Offset Y"] = "阴影偏移 Y"
L["Shadow Settings"] = "阴影设置"
L["Shadow settings are controlled in General > Global Fonts."] = "阴影设置在 常规 > 全局字体 中控制"
L["Shadow Size"] = "阴影大小"
L["Shadow X Offset"] = "阴影 X 偏移"
L["Shadow Y Offset"] = "阴影 Y 偏移"
L["Shaman"] = "萨满祭司"
L["Shape"] = "形状"
--[[Translation missing --]]
--[[ L["Shapes"] = "Shapes"--]] 
L["Share now"] = "立即分享"
L["Share via"] = "分享方式"
L["Shared"] = "共享"
L["Shared across all your specializations."] = "在你所有的天赋专精间共享。"
L["Shared Border"] = "共享边框"
L["Shared by all duration text."] = "由所有持续时间文本共享。"
--[[Translation missing --]]
--[[ L["Shared UI kit"] = "Shared UI kit"--]] 
--[[Translation missing --]]
--[[ L["Shared, but flipped left to right, so the frames face each other."] = "Shared, but flipped left to right, so the frames face each other."--]] 
L["Sharing & Sync"] = "分享与同步"
L["Shields & Heals"] = "护盾与治疗"
L["Shift+Left Click"] = "Shift+左键单击"
L["Shift+Right Click"] = "Shift+右键单击"
L["Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."] = "缩短进度条使其位于框体边框内侧，而非贯穿整个长度。关闭此选项可使进度条与生命值条长度完全一致，框体边框将覆盖其两端。"
L["Shortest Remaining"] = "剩余时间最短"
L["Show"] = "显示"
--[[Translation missing --]]
--[[ L["SHOW"] = "SHOW"--]] 
L["Show a pulsing yellow glow around the frame."] = "在框体周围显示脉冲黄色发光"
--[[Translation missing --]]
--[[ L["Show a soft gold glow around the outside of the frame."] = "Show a soft gold glow around the outside of the frame."--]] 
L["Show All Roles Out of Combat"] = "非战斗时显示所有职责"
--[[Translation missing --]]
--[[ L["Show All Textures"] = "Show All Textures"--]] 
L["Show Arrow Prefix"] = "显示箭头前缀"
L["Show Arrow Suffix"] = "显示箭头后缀"
L["Show as Text"] = "显示为文本"
L["Show Auras"] = "显示光环"
L["Show Background"] = "显示背景"
L["Show Border"] = "显示边框"
L["Show Buffs"] = "显示增益"
--[[Translation missing --]]
--[[ L["Show Caster Name"] = "Show Caster Name"--]] 
L["Show Cooldown Swipe"] = "显示冷却旋转"
L["Show Corner Marker"] = "显示转角标记"
L["show DandersFrames users in your group"] = "显示队伍中使用 DandersFrames 的玩家"
L["Show Debuffs"] = "显示减益"
L["Show Dispel Icon"] = "显示驱散图标"
L["Show Dispel Symbol"] = "显示驱散符号"
L["Show Dispel Text"] = "显示驱散文本"
L["Show DPS"] = "显示 DPS"
L["Show Duration"] = "显示持续时间"
L["Show Duration Numbers"] = "显示持续时间数字"
L["Show Duration Text"] = "显示持续时间文本"
--[[Translation missing --]]
--[[ L["Show Empower Stages"] = "Show Empower Stages"--]] 
L["Show every buff with no filtering."] = "显示所有未经过滤的增益。"
L["Show every debuff with no filtering."] = "显示所有未经过滤的减益。"
--[[Translation missing --]]
--[[ L["Show every debuff. Tick Hide on a category to take it away."] = "Show every debuff. Tick Hide on a category to take it away."--]] 
L["Show Expiring Border"] = "显示即将过期边框"
L["Show Expiring Tint"] = "显示即将过期着色"
L["Show for Roles"] = "按职责显示"
L["Show Frame Border"] = "显示框体边框"
L["Show Gradient"] = "显示渐变"
L["Show Group Label"] = "显示分组标签"
L["Show Healer"] = "显示治疗"
L["Show Heals From"] = "显示治疗来源"
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "显示玩家和队员宠物的生命条，锚定到主人框体，主人死亡时宠物框体隐藏"
L["Show Health Percentage"] = "显示生命值百分比"
--[[Translation missing --]]
--[[ L["Show Hover State"] = "Show Hover State"--]] 
L["Show Icon"] = "显示图标"
L["Show In Combat"] = "战斗中显示"
L["Show in content types:"] = "在内容类型中显示:"
L["Show in Solo Mode"] = "在单人模式中显示"
L["Show In-Combat Fade When Hovering"] = "悬停时显示战斗中渐隐效果"
L["Show Interrupted Visual"] = "显示打断视觉效果"
--[[Translation missing --]]
--[[ L["Show Kick-Ready Mark"] = "Show Kick-Ready Mark"--]] 
L["Show Label"] = "显示标签"
--[[Translation missing --]]
--[[ L["Show Latency"] = "Show Latency"--]] 
L["Show LFG Eye for Cross-Instance"] = "显示跨副本的随机队伍图标"
L["Show Main Assist"] = "显示主助攻"
L["Show Main Tank"] = "显示主坦克"
L["Show me"] = "展示给我"
L["Show Minimap Button"] = "显示小地图按钮"
L["Show Offscreen Nameplates"] = "显示屏幕外姓名板"
L["Show older releases"] = "显示旧版本"
L["Show On Current Health Only"] = "仅在当前生命值上显示"
--[[Translation missing --]]
--[[ L["Show on Hover"] = "Show on Hover"--]] 
L["Show on Hover Only"] = "仅悬停时显示"
L["Show only friendly boss units that can be healed"] = "仅显示可被治疗的友方首领单位"
L["Show Out of Combat"] = "非战斗中显示"
L["Show Overheal"] = "显示过量治疗"
L["Show Overlay For"] = "显示覆盖层"
L["Show Overshield Glow"] = "显示超量护盾发光"
L["Show Party/Raid Side Menu"] = "显示小队/团队侧边菜单"
L["Show Pets"] = "显示宠物"
--[[Translation missing --]]
--[[ L["Show Placeholder Frames in Test Mode"] = "Show Placeholder Frames in Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Show Portrait"] = "Show Portrait"--]] 
L["Show Power Bar"] = "显示能量条"
L["Show rested indicators when in a rested area (inn, city)."] = "在休息区域 (旅馆、城市) 时显示休息状态"
L["Show Shadow"] = "显示阴影"
--[[Translation missing --]]
--[[ L["Show Spark"] = "Show Spark"--]] 
L["Show Spell Name"] = "显示法术名称"
--[[Translation missing --]]
--[[ L["Show Spell Target"] = "Show Spell Target"--]] 
L["Show Stacks"] = "显示层数"
--[[Translation missing --]]
--[[ L["Show Tail"] = "Show Tail"--]] 
L["Show Tank"] = "显示坦克"
L["Show Target Name"] = "显示目标名称"
L["Show Text"] = "显示文本"
L["Show the animated ZZZ icon on the player frame."] = "在玩家框体上显示动画 ZZZ 图标"
L["Show the DF color picker when any addon opens a color picker."] = "当任何插件打开颜色选择器时显示 DF 颜色选择器"
--[[Translation missing --]]
--[[ L["Show the dragon and the border on this classification."] = "Show the dragon and the border on this classification."--]] 
L["Show the login message"] = "显示登录消息"
--[[Translation missing --]]
--[[ L["Show the triggering cooldown's icon"] = "Show the triggering cooldown's icon"--]] 
L["Show Timer"] = "显示计时器"
L["Show Untargeted Casts"] = "显示未指定目标的施法"
--[[Translation missing --]]
--[[ L["Show When"] = "Show When"--]] 
L["Show When Missing"] = "缺失时显示"
--[[Translation missing --]]
--[[ L["Show when Power Infusion is on Cooldown"] = "Show when Power Infusion is on Cooldown"--]] 
L["Show X Mark"] = "显示 X 标记"
L["Show:"] = "显示:"
L["Showing %d of %d effects. Untick any you don't want this indicator to show."] = "正在显示 %d / %d 个效果。取消勾选任何不希望此指示器显示的效果。"
--[[Translation missing --]]
--[[ L["Showing %s settings in the current profile. Click a row to jump to the setting."] = "Showing %s settings in the current profile. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."] = "Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Shown"] = "Shown"--]] 
L["Shows a bar on each icon that drains with the aura's remaining time."] = "在每个图标上显示一条随光环剩余时间消退的进度条。"
L["Shows a bar when an enemy is casting a spell targeting a party/raid member."] = "当敌人正在对小队/团队成员施放指向性法术时显示一条进度条。"
L["Shows a border ring around the entire frame when a boss debuff is active."] = "当首领减益效果生效时，在整个框体周围显示边框环。"
L["Shows a colored border/glow when a dispellable debuff is present."] = "当存在可驱散减益时显示彩色边框/发光"
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "当吸收超过限制值时在满血处显示发光效果"
--[[Translation missing --]]
--[[ L["Shows a glow at the end of the health bar when the absorb is bigger than the missing health."] = "Shows a glow at the end of the health bar when the absorb is bigger than the missing health."--]] 
L["Shows a group member's ping on the frame of the unit they pinged."] = "在队伍成员发出信号所指向的单位框体上显示其信号标记。"
L["Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."] = "在每个减益上显示其驱散类型对应的简短符号 — 法术为“魔”，中毒为“毒”等。符号文字会跟随你的客户端语言，使用游戏本身的官方用词。"
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "当敌人对小队/团队成员施法时显示图标"
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "当队员有防御冷却技能激活时显示图标 (痛苦压制、铁木树皮等)"
L["Shows crossed swords on a party/raid member who is in combat."] = "在处于战斗状态的小队/团队成员身上显示交叉的剑形图标。"
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "显示减少治疗效果 (如死疽层数)"
L["Shows icon when party members are missing raid buffs."] = "当队员缺少团队增益时显示图标"
L["Shows incoming targeted spells on YOU in the center of your screen."] = "在屏幕中央显示针对你的目标法术"
L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "在友方小队/团队成员携带战场目标（旗帜、球）时显示。仅在战场启用。"
L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "在暴雪框体被禁用时显示信号轮盘与小队管理菜单。"
L["Shows the ping wheel & party management menu."] = "显示信号轮盘和队伍管理菜单"
--[[Translation missing --]]
--[[ L["Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."] = "Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."--]] 
--[[Translation missing --]]
--[[ L["Side"] = "Side"--]] 
--[[Translation missing --]]
--[[ L["Side Menu"] = "Side Menu"--]] 
L["Sides Axis"] = "边缘轴"
L["Sides Only"] = "仅边缘"
--[[Translation missing --]]
--[[ L["Single Bar"] = "Single Bar"--]] 
L["Single Select"] = "单选"
L["Size"] = "大小"
L["Size & Orientation"] = "大小与方向"
--[[Translation missing --]]
--[[ L["Size & Position"] = "Size & Position"--]] 
L["Size & Spacing"] = "大小与间距"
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
L["Size Step"] = "放大倍率"
--[[Translation missing --]]
--[[ L["Size, colours and what it shows."] = "Size, colours and what it shows."--]] 
--[[Translation missing --]]
--[[ L["Size, style (3D, 2D, class), zoom, border."] = "Size, style (3D, 2D, class), zoom, border."--]] 
--[[Translation missing --]]
--[[ L["Sized as %s"] = "Sized as %s"--]] 
--[[Translation missing --]]
--[[ L["Sizes and positions are not copied from group frames."] = "Sizes and positions are not copied from group frames."--]] 
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."] = "将每个宠物框体的大小与其主人对齐，使两者在调整单位框体大小时保持一致。启用此选项时，下方的“高度”滑块将变为灰色不可用。"
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."] = "将每个宠物框体的大小与其主人对齐，使两者在调整单位框体大小时保持一致。启用此选项时，下方的“宽度”滑块将变为灰色不可用。"
L["Skip for now"] = "暂时跳过"
L["Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."] = "跳过队伍中坦克身上的高亮显示 — 坦克本就应该拥有仇恨，因此高亮他们只是噪音。其他所有人仍会正常显示。"
L["Skyfury (Shaman)"] = "天怒图腾 (萨满)"
--[[Translation missing --]]
--[[ L["Skyriding"] = "Skyriding"--]] 
--[[Translation missing --]]
--[[ L["Slide In"] = "Slide In"--]] 
L["Smart Res:"] = "智能复活:"
L["Smart Resurrection"] = "智能复活"
L["Smooth"] = "平滑"
L["Smooth Bar Animation"] = "平滑条动画"
L["Snap to Grid"] = "吸附到网格"
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "将大小和边框对齐到精确像素以获得清晰渲染"
--[[Translation missing --]]
--[[ L["Soft Edge"] = "Soft Edge"--]] 
--[[Translation missing --]]
--[[ L["Softens the end of the fill."] = "Softens the end of the fill."--]] 
L["Solid"] = "实心"
L["Solid (BLEND)"] = "实色 (BLEND)"
L["Solid Border"] = "实线边框"
L["Solid Square"] = "实心方块"
--[[Translation missing --]]
--[[ L["Solo"] = "Solo"--]] 
L["Solo Mode"] = "单人模式"
L["Solo mode %s"] = "单人模式 %s"
L["Solo Mode: Show your player frame when not in a group."] = "单人模式: 不在队伍中时显示你的玩家框体"
--[[Translation missing --]]
--[[ L["Some bars in this ring overlap and draw over each other."] = "Some bars in this ring overlap and draw over each other."--]] 
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[部分绑定使用了你当前职业
或专精不可用的法术。]=]
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[部分绑定使用了你当前职业
或专精不可用的法术。]=]
--[[Translation missing --]]
--[[ L["Some changes only take effect after a reload."] = "Some changes only take effect after a reload."--]] 
--[[Translation missing --]]
--[[ L[ [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=] ] = [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=]--]] 
--[[Translation missing --]]
--[[ L["Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."] = "Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."--]] 
L["Sort by Class (within role)"] = "按职业排序 (职责内)"
L["Sort Order"] = "排序方式"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[按职责、职业和名字排序队员。

排序顺序: 自身位置 > 职责 > 职业 > 名字]=]
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[按职责、职业和名字排序队员。

排序顺序: 自身位置 > 职责 > 职业 > 名字]=]
L["Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."] = "将你自己的光环排在其他玩家之前。在“默认”(已经将你的光环排在最前) 和“应用顺序”(保持固定顺序) 模式下不可用。"
L["Sorted with Group"] = "随队伍排序"
L["Sorting"] = "排序"
L["Sound"] = "声音"
L["Sound Alert"] = "声音警告"
L["Sound Alerts"] = "声音警告"
L["Sound alerts only work when you are in a group."] = "音效提醒仅在你处于队伍中时生效。"
L["Sound alerts play when anyone gains this buff, including your own casts."] = "任何人获得此增益时都会播放音效提醒，包括你自己的施法。"
L["Sound Channel"] = "声道"
L["Sound Effects"] = "音效"
L["Sound file could not be played: %s"] = "无法播放音效文件: %s"
L["Source"] = "来源"
L["Source Mode"] = "数据源"
--[[Translation missing --]]
--[[ L["Space inside this ring, between it and the ring or portrait within."] = "Space inside this ring, between it and the ring or portrait within."--]] 
L["Spacing"] = "间距"
L["Spacing X"] = "间距 X"
L["Spacing Y"] = "间距 Y"
L["Spark"] = "火花"
--[[Translation missing --]]
--[[ L["Spec & Character"] = "Spec & Character"--]] 
L["Spec Default"] = "专精默认"
--[[Translation missing --]]
--[[ L["Spec Icon"] = "Spec Icon"--]] 
L["Spec:"] = "专精:"
L["Specialization"] = "专精"
L["Specialization data not available."] = "专精数据不可用"
L["Spell database may be outdated."] = "法术数据库可能已过期。"
L["Spell database: %s (build %d)"] = "法术数据库: %s (版本 %d)"
L["Spell Group"] = "法术组"
L["Spell Icon"] = "法术图标"
L["Spell ID"] = "法术 ID:"
L["Spell IDs: %s"] = "法术 ID: %s"
L["Spell Name"] = "法术名称"
L["Spell Name Position"] = "法术名称位置"
L["Spell:"] = "法术:"
L["Spells"] = "法术"
L["Spells flagged as important by Blizzard."] = "被暴雪标记为重要的法术。"
L["Spells you choose yourself"] = "你自行选择的法术"
--[[Translation missing --]]
--[[ L["Spirit of Redemption Fading"] = "Spirit of Redemption Fading"--]] 
L["Split (Mine + Others)"] = "拆分 (我的 + 他人的)"
L["Square"] = "方形"
L["Square Color"] = "方块颜色"
L["Stack Anchor"] = "层数锚点"
L["Stack Count"] = "层数"
L["Stack Font"] = "层数字体"
L["Stack Gained"] = "获得层数"
L["Stack Minimum"] = "最少显示层数"
L["Stack Offset X"] = "层数偏移 X"
L["Stack Offset Y"] = "层数偏移 Y"
L["Stack Outline"] = "层数描边"
L["Stack Scale"] = "层数缩放"
L["Stack Text"] = "层数文字"
L["Stack Text Color"] = "层数文字颜色"
L["Standalone"] = "独立"
L["Standard"] = "标准"
L["Standard buff visibility is managed on the Buff Bar page."] = "标准增益的可见性在“增益进度条”页面中管理。"
L["Standard Buffs"] = "标准增益"
L["Standard Buffs are also visible on frames."] = "标准增益也会显示在框体上。"
L["Star"] = "星形"
L["START"] = "起始"
L["Start"] = "起始"
L["Start (Left/Top)"] = "起始 (左/上)"
L["Start = Left/Top, End = Right/Bottom depending on direction."] = "起始 = 左/上，末尾 = 右/下，取决于方向"
L["Start Delay (sec)"] = "开始延迟（秒）"
L["Start of Group"] = "分组起始"
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[起始: 分组上方/左侧。
居中: 分组中间。
末尾: 分组下方/右侧。]=]
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[起始: 分组上方/左侧。
居中: 分组中间。
末尾: 分组下方/右侧。]=]
L["Starts at"] = "起始于"
L["Starts with"] = "前缀"
L["Starts with: matches any character whose name begins with this text."] = "前缀：匹配名称以该文本开头的任何角色。"
L["State Overrides"] = "状态覆盖"
L["Static"] = "静态"
L["Static (No Reorder)"] = "静态 (不重新排序)"
L["Status"] = "状态"
L["Status Icon Text Settings"] = "状态图标文本设置"
L["Status Icons"] = "状态图标"
L["Status Text"] = "状态文本"
L["Status Text (Dead/Offline)"] = "状态文本 (死亡/离线)"
L["Status Text Alpha"] = "状态文本透明度"
L["Step %d of %d"] = "第 %d 步，共 %d 步"
L["Step 1: Click here with desired key combo"] = "步骤 1: 用所需按键组合点击此处"
L["Step 2: Select Action"] = "步骤 2: 选择动作"
L["Step 3: Combat Condition (optional)"] = "步骤 3: 战斗条件 (可选)"
L["Step Editor"] = "步骤编辑器"
L["Step ID"] = "步骤 ID"
L["Steps"] = "步骤"
L["steps"] = "步"
--[[Translation missing --]]
--[[ L["Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."] = "Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."--]] 
L["Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."] = "使此处追踪的团队增益不再占用普通增益行中的位置，因此仅会出现在“缺失增益”图标处。"
L["Style"] = "样式"
L["Suffix"] = "后缀"
L["Summary"] = "摘要"
L["Summary Step"] = "摘要步骤"
L["Summon"] = "召唤"
L["Summon Icon"] = "召唤图标"
L["Support / diagnostics"] = "支持/诊断"
L["Support DandersFrames Development"] = "支持 DandersFrames 的开发"
L["Support DandersFrames on Patreon"] = "在 Patreon 上支持 DandersFrames"
L["Support with Patreon"] = "通过 Patreon 支持"
L["Support with PayPal"] = "通过 PayPal 支持"
--[[Translation missing --]]
--[[ L["Switch this on under Triggers first — the helper is not watching it."] = "Switch this on under Triggers first — the helper is not watching it."--]] 
L["Switched to profile: %s"] = "已切换到配置: %s"
L["Switched to profile: %s (%s)"] = "已切换至配置: %s (%s)"
L["Switches to a second color while the buff is inside its refresh window — the moment when recasting wastes none of the remaining time. The game sets this window per spell, so there is no threshold to choose. Buffs you cannot refresh never have one."] = "当增益进入其刷新窗口时切换至第二种颜色 — 此时重新施放不会浪费任何剩余时间。该窗口由游戏针对每个法术单独设定，因此没有可供选择的阈值。无法刷新的增益永远不会有此窗口。"
L["Symbiotic Relationship"] = "共生关系"
L["Symbol Opacity"] = "符号不透明度"
L["Symbol Position"] = "符号位置"
L["Symbol Size"] = "符号大小"
L["Sync"] = "同步"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[同步 %s 设置？
这将把当前的 %s 设置复制到 %s 并保持它们同步。]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[同步 %s 设置？
这将把当前的 %s 设置复制到 %s 并保持它们同步。]=]
L["Sync from WoW"] = "从魔兽同步"
L["Sync with %s"] = "与 %s 同步"
L["Sync with Raid"] = "与团队同步"
L["Sync: %s"] = "同步：%s"
L["Synced with %s"] = "已同步至 %s"
L["Synced: %s"] = "已同步：%s"
--[[Translation missing --]]
--[[ L["Tail Offset X"] = "Tail Offset X"--]] 
--[[Translation missing --]]
--[[ L["Take Class Power off the rings to change this."] = "Take Class Power off the rings to change this."--]] 
L["Tank"] = "坦克"
--[[Translation missing --]]
--[[ L["Tank Blessing"] = "Tank Blessing"--]] 
L["Tank Cooldowns"] = "坦克技能冷却"
L["Tank Icon Path"] = "坦克图标路径"
L["Tank Text"] = "坦克文本"
L["Tanking (Red)"] = "坦克中 (红色)"
L["Tanking Text"] = "坦职文本"
L["Tanks"] = "坦克"
--[[Translation missing --]]
--[[ L["Tapped"] = "Tapped"--]] 
--[[Translation missing --]]
--[[ L["TARGET"] = "TARGET"--]] 
L["Target"] = "目标"
L["Target Marker Icon"] = "目标标记图标"
L["Target Name"] = "目标名称"
L["Target Name Class Color"] = "目标名称职业颜色"
L["Target Name Position"] = "目标名称位置"
--[[Translation missing --]]
--[[ L["Target of Target"] = "Target of Target"--]] 
--[[Translation missing --]]
--[[ L["Target of Target can only be Blizzard when Target is."] = "Target of Target can only be Blizzard when Target is."--]] 
L["Target on cast"] = "施法时指定目标"
--[[Translation missing --]]
--[[ L["Target only exists when you have a target, so its rules usually differ."] = "Target only exists when you have a target, so its rules usually differ."--]] 
L["Target Order"] = "目标顺序"
L["Target Type:"] = "目标类型:"
L["Target Unit"] = "目标单位"
L["Target unit when click-casting"] = "点击施法时的目标单位"
L["Targeted List"] = "指向性列表"
L["Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"] = "指向性列表施法拾取 + 施法被丢弃的原因、停止、打断者查找"
L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "指向性列表是小队专属功能。请切换到小队模式进行配置。"
L["Targeted Spell Alpha"] = "目标法术透明度"
L["Targeted Spell Click-Through"] = "目标法术点击穿透"
L["Targeted Spells"] = "目标法术"
L["Targeted Spells (on frames)"] = "目标法术（框体上）"
L["Targeted Spells can't tell %s apart (identical class/race/sex/role) — their casts won't show on frames."] = "指向性法术无法区分 %s (职业/种族/性别/职责完全相同) — 他们的施法不会显示在框体上。"
L["Targeted Spells guesses who an enemy is targeting from their class, role, race, and sex. Members who share all four can't be told apart and won't show an icon."] = "指向性法术根据敌人的职业、职责、种族和性别推测其目标。四项完全相同的成员将无法区分，也不会显示图标。"
L["Targeted Spells is back"] = "指向性法术回归了"
L[ [=[Targeted Spells isn't available on raid frames — too many members share the same class, role, race, and sex to tell them apart.

Personal Targeted Spells still works for casts targeting you.]=] ] = [=[指向性法术在团队框体上不可用 — 由于成员数量过多且共享相同职业、职责、种族和性别的情况较多，难以区分。

个人指向性法术在以你为目标的施法上仍然有效。]=]
--[[Translation missing --]]
--[[ L["Targeting"] = "Targeting"--]] 
L["Targeting Fallback:"] = "备选目标:"
L["Targeting: %s"] = "目标：%s"
L["Template Name"] = "模板名称"
L["Template:"] = "模板:"
L["Templates"] = "模板"
L["Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."] = "模板可用于小队、团队、自动布局和已固定框体。"
L["Test"] = "测试"
L["Test Count"] = "测试数量"
L["Test frames stay visible while frames are unlocked - they will hide when you lock."] = "解锁框体期间测试框体将保持可见 — 锁定后会自动隐藏。"
L["Test Mode"] = "测试模式"
L["Test mode disabled."] = "测试模式已禁用"
L["Test mode enabled."] = "测试模式已启用"
L["Test mode ended — entering combat."] = "测试模式结束——进入战斗"
--[[Translation missing --]]
--[[ L["Test mode is on"] = "Test mode is on"--]] 
L["Test Mode: %s"] = "测试模式：%s"
L["Text"] = "文本"
L["Text Alpha"] = "文本透明度"
L["Text Color"] = "文本颜色"
L["Text Colors:"] = "文本颜色:"
L["Text Designer"] = "文本设计器"
L["Text Designer is disabled"] = "文本设计器已禁用"
L["Text Designer Preset"] = "文本设计器预设"
L["Text Designer render and mirror state"] = "文本设计器渲染与镜像状态"
L["Text Designer Template"] = "文本设计器模板"
L["Text Elements"] = "文本元素"
L["Text Font"] = "文本字体"
L["Text Format"] = "文本格式"
L["Text Group"] = "文本组"
L["Text Groups"] = "文本组"
L["Text Position"] = "文本位置"
L["Text Scale"] = "文本缩放"
L["Texts"] = "文本"
L["Texture"] = "材质"
L["Texture & Colors"] = "材质&颜色"
L["Texture and atlas resolution, including missing-file fallback"] = "材质与图集解析，包括缺失文件的回退处理"
--[[Translation missing --]]
--[[ L["Texture Layers"] = "Texture Layers"--]] 
--[[Translation missing --]]
--[[ L["Texture, colour, overshield glow."] = "Texture, colour, overshield glow."--]] 
--[[Translation missing --]]
--[[ L["Texture, colour."] = "Texture, colour."--]] 
L["That binding already exists."] = "该绑定已存在。"
--[[Translation missing --]]
--[[ L["That doesn't look like a DandersFrames string."] = "That doesn't look like a DandersFrames string."--]] 
L["That doesn't look like a filter string."] = "这看起来不像是筛选器字符串。"
--[[Translation missing --]]
--[[ L["That filter can't be exported."] = "That filter can't be exported."--]] 
L["That filter string is corrupt or incomplete."] = "该筛选器字符串已损坏或不完整。"
L["That filter string is too large."] = "该筛选器字符串过大。"
L["That's a click casting string. Import it from the Click Casting page instead."] = "这是一个点击施法字符串。请改用“点击施法”页面进行导入。"
L["That's a profile string. Import it from the Profiles page instead."] = "这是一个配置字符串。请改用“配置”页面进行导入。"
L["That's a setup wizard string, not a filter."] = "这是一个设置向导字符串，而非筛选器。"
L["The Aura Designer bar."] = "光环设计器进度条。"
--[[Translation missing --]]
--[[ L["The Aura Designer template."] = "The Aura Designer template."--]] 
--[[Translation missing --]]
--[[ L["The bar runs the whole side while it matches the health bar"] = "The bar runs the whole side while it matches the health bar"--]] 
L["The binding will be saved, but it will not trigger in-game."] = "该绑定将被保存，但在游戏中不会触发。"
L["The Buff Bar picks its own filters, on its own page."] = "增益进度条会在自己的页面中选取所用的筛选器。"
L["The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."] = "增益进度条用于显示光环。光环设计器则让框体对光环作出反应 — 改变生命值条颜色、为框体加边框、闪烁转角图标、播放音效。可按法术或按筛选器单独设置。"
--[[Translation missing --]]
--[[ L["The buff they actually used — one of them, if several are up at once."] = "The buff they actually used — one of them, if several are up at once."--]] 
--[[Translation missing --]]
--[[ L["The corner it starts from, growth direction, offsets."] = "The corner it starts from, growth direction, offsets."--]] 
--[[Translation missing --]]
--[[ L["The Default profile can't be renamed."] = "The Default profile can't be renamed."--]] 
L["The Defensive Icon picks its own filters, on its own page."] = "防御图标会在自己的页面中选取所用的筛选器。"
L["The expiry border and tint always step between colors."] = "到期边框和着色始终以颜色阶梯方式切换。"
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = "第一张图展示了框体上激活的叠加层边框，第二张图仅展示标准首领减益图标。"
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[框体边框叠加层完全由暴雪渲染，存在一些无法修复的视觉问题：
 
对于%s不可驱散%s的首领减益效果，会显示%s橙色边框%s。只有可驱散的减益效果才会显示标准的彩色边框。
 
框体上可能会出现独立于图标之外的浮动%s层数文字%s。
 
该叠加层并非完美的解决方案，在某些遭遇战中可能显示不佳。启用前请自行承担风险。]=]
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[框体边框叠加层完全由暴雪渲染，存在一些无法修复的视觉问题：
 
对于%s不可驱散%s的首领减益效果，会显示%s橙色边框%s。只有可驱散的减益效果才会显示标准的彩色边框。
 
框体上可能会出现独立于图标之外的浮动%s层数文字%s。
 
该叠加层并非完美的解决方案，在某些遭遇战中可能显示不佳。启用前请自行承担风险。]=]
L["The frame position is overridden in this layout."] = "该框体位置已在此布局中被覆盖。"
--[[Translation missing --]]
--[[ L["The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."] = "The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."--]] 
--[[Translation missing --]]
--[[ L["The innermost ring is at the top."] = "The innermost ring is at the top."--]] 
--[[Translation missing --]]
--[[ L["The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."] = "The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."--]] 
--[[Translation missing --]]
--[[ L["The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."] = "The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."--]] 
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[新配置会更改哪些框体模式处于启用状态。需要重载界面才能应用此更改。

是否立即重载?]=]
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[新配置会更改哪些框体模式处于启用状态。需要重载界面才能应用此更改。

是否立即重载?]=]
L["The one-line greeting printed to chat when you log in. Takes effect at your next login."] = "登录时在聊天中打印的一行问候语。将在你下次登录时生效。"
--[[Translation missing --]]
--[[ L["The Party and Raid Aura Designer and Text Designer setups"] = "The Party and Raid Aura Designer and Text Designer setups"--]] 
--[[Translation missing --]]
--[[ L["The preview frames are still showing."] = "The preview frames are still showing."--]] 
--[[Translation missing --]]
--[[ L["The profiler hook is on"] = "The profiler hook is on"--]] 
--[[Translation missing --]]
--[[ L["The rings, and which side each bar sits on."] = "The rings, and which side each bar sits on."--]] 
L["The same frame changes, driven by a whole filter"] = "同样的框体变化，由整个筛选器统一驱动"
--[[Translation missing --]]
--[[ L["The same picture on everyone worth infusing."] = "The same picture on everyone worth infusing."--]] 
--[[Translation missing --]]
--[[ L["The setting is shared. Editing it on either frame changes both."] = "The setting is shared. Editing it on either frame changes both."--]] 
L["The shape each line of frames takes. Rows run left to right, Columns run top to bottom."] = "每一行框体所采用的排列形状。“行”从左到右排列，“列”从上到下排列。"
--[[Translation missing --]]
--[[ L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=]--]] 
L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = "每个团队小组所采用的排列形状。“列”模式下五名玩家向下堆叠，各小组横向排开; “行”模式下玩家横向排列，各小组向下堆叠。下方的“换行前的组数”统计的是小组数量，而非玩家数量。"
L["The spell's own artwork"] = "法术自身的图标"
L["The Targeted List is a party-only feature, so it does nothing in raid mode."] = "指向性列表是小队专属功能，因此在团队模式下不起作用。"
--[[Translation missing --]]
--[[ L["The Text Designer template, fonts and colours."] = "The Text Designer template, fonts and colours."--]] 
--[[Translation missing --]]
--[[ L["The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"] = "The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"--]] 
--[[Translation missing --]]
--[[ L["Their cooldown"] = "Their cooldown"--]] 
L["Theme Color:"] = "主题颜色:"
L["These categories are Blizzard's and cannot be edited."] = "这些类别属于暴雪，无法编辑。"
L["These defaults apply to all text elements that haven't been individually customized."] = "这些默认值适用于所有尚未单独自定义的文本元素。"
L["These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."] = "这些效果会先播放一次性的爆发动画，再进入循环。启用此选项可跳过爆发动画，直接进入循环。"
--[[Translation missing --]]
--[[ L["These frames are anchored to another frame, so dragging opens DandersMover instead."] = "These frames are anchored to another frame, so dragging opens DandersMover instead."--]] 
--[[Translation missing --]]
--[[ L["These go back to their defaults:"] = "These go back to their defaults:"--]] 
L["These indicators trigger no matter who casts the buff."] = "无论是谁施放该增益，这些指示器都会触发。"
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "这些设置在使用「阴影」描边样式时生效，使用更大的偏移获得更明显的阴影"
--[[Translation missing --]]
--[[ L["These usually differ between the two frames. You can still link them."] = "These usually differ between the two frames. You can still link them."--]] 
--[[Translation missing --]]
--[[ L["They show alongside DandersFrames. Hiding them takes a UI reload."] = "They show alongside DandersFrames. Hiding them takes a UI reload."--]] 
L["Thick"] = "粗"
L["Thick Outline"] = "粗描边"
L["Thickness"] = "厚度"
--[[Translation missing --]]
--[[ L["Thickness, colour, glow."] = "Thickness, colour, glow."--]] 
L["Thin"] = "细"
L["This allows normal clicking on unit frames to select targets while traveling."] = "这允许在移动过程中通过正常点击单位框体来选择目标。"
--[[Translation missing --]]
--[[ L["This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."] = "This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."--]] 
L["This aura's border always shows. Priority still applies to its other effects."] = "该光环的边框始终显示。优先级仍会作用于它的其他效果。"
L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "更新后无法匹配到此战网好友。请移除该规则并重新添加。"
L["This built-in filter has been changed from its defaults."] = "此内置筛选器已从默认值修改。"
--[[Translation missing --]]
--[[ L["This cannot be undone."] = "This cannot be undone."--]] 
L["This category can fill the log very quickly, burying the entries you are looking for."] = "此类别可能会非常快地填满日志，掩盖你正在寻找的条目。"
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

Would you like to set up this feature now?]=] ] = [=[此功能会在私密光环首领减益效果生效时，在整个单位框体周围添加边框。
 
重要提示：边框将出现在所有首领减益效果上，而不仅是可驱散的效果。不可驱散的减益效果会显示实线边框。
 
边框的外观由暴雪控制，无法自定义——只能调整大小。
 
是否要现在设置此功能？]=]
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[此功能会在私密光环首领减益效果生效时，在整个单位框体周围添加边框。
 
重要提示：边框将出现在所有首领减益效果上，而不仅是可驱散的效果。不可驱散的减益效果会显示实线边框。
 
边框的外观由暴雪控制，无法自定义——只能调整大小。
 
是否要现在设置此功能？]=]
L["This filter is empty."] = "该筛选器为空。"
L["This filter was exported by a newer version of DandersFrames."] = "此筛选器由更新版本的 DandersFrames 导出。"
L["This game build does not support refresh-window highlights."] = "此游戏版本不支持刷新窗口高亮。"
--[[Translation missing --]]
--[[ L["This icon only. It can show less than the Triggers tab watches, never more."] = "This icon only. It can show less than the Triggers tab watches, never more."--]] 
L["This includes druid flight form, but not ground mounts."] = "这包括德鲁伊的飞行形态，但不包括陆地坐骑。"
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "这是由暴雪精心筛选的的列表。由于这些都是唯一被暴雪允许的法术，无法进行额外添加。如果未来允许，将会有更多法术添加至此列表。"
L["This is a World of Warcraft client limitation, not an addon bug."] = "这是《魔兽世界》客户端本身的限制，并非插件的错误。"
--[[Translation missing --]]
--[[ L["This layout changes the order. Use the reset button to go back to your global order."] = "This layout changes the order. Use the reset button to go back to your global order."--]] 
--[[Translation missing --]]
--[[ L["This layout moves the frames."] = "This layout moves the frames."--]] 
--[[Translation missing --]]
--[[ L["This layout: %s"] = "This layout: %s"--]] 
--[[Translation missing --]]
--[[ L["This list can't be built during combat."] = "This list can't be built during combat."--]] 
L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "此设置仅改变谁来控制 DandersFrames 框体上的名字 — 你可以稍后在昵称设置中更改它。"
L["this option"] = "此选项"
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "此覆盖层由暴雪渲染，并且个性化功能受到限制。它与上方的 DandersFrames 覆盖层是分开的。"
L["This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."] = "此页面用于设计 %s — 即你想要看到的增益列表。你可以修改我们内置的列表，也可以自行构建。然后在 %s、%s 或 %s 中选取想要的项目。%s 属于暴雪 — 无法编辑，需在 %s 页面中选取。"
L["This page has an overridden setting."] = "此页面存在被覆盖的设置。"
--[[Translation missing --]]
--[[ L["This page has settings the layout changes."] = "This page has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["This part has nothing to place, so only its size and style can be linked."] = "This part has nothing to place, so only its size and style can be linked."--]] 
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[此配置是为 %s%s%s 创建的。
某些绑定可能与 %s%s%s 不兼容。]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[此配置是为 %s%s%s 创建的。
某些绑定可能与 %s%s%s 不兼容。]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "此设置与全局配置不同。点击重置按钮以恢复。"
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "此设置正被启用的自动布局配置覆盖。如需修改，请在自动布局选项卡中编辑相应配置。"
L["This spell has %d spell IDs. Click to choose which ones to track."] = "此法术拥有 %d 个法术 ID。点击以选择要追踪的 ID。"
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "此步骤会自动显示用户所有回答的汇总，它始终是最后一步。"
L["This warning will not appear again after confirming."] = "确认后此警告将不再出现"
L["This will capture %s everywhere — even away from the frames — and replace its current action:"] = "这将在所有场合捕获 %s — 即使不在框体上 — 并替换其当前的行为:"
L["This will clear all of your custom blacklist toggles."] = "这将清除你所有的自定义黑名单开关。"
--[[Translation missing --]]
--[[ L["Thorns (Druid)"] = "Thorns (Druid)"--]] 
--[[Translation missing --]]
--[[ L["Thorns on Tanks Only"] = "Thorns on Tanks Only"--]] 
--[[Translation missing --]]
--[[ L["Threat"] = "Threat"--]] 
L["Threat %"] = "威胁值 %"
L["Threat & Range"] = "仇恨与距离"
L["Threat Colors"] = "仇恨颜色"
L["Threat on Current Target"] = "对当前目标的威胁值"
L["Threshold Mode"] = "阈值模式"
--[[Translation missing --]]
--[[ L["Threshold Unit"] = "Threshold Unit"--]] 
L["Tier Set Auras"] = "套装光环"
--[[Translation missing --]]
--[[ L["Tile"] = "Tile"--]] 
--[[Translation missing --]]
--[[ L["Tile Size"] = "Tile Size"--]] 
L["Time Remaining"] = "剩余时间"
L["Timer"] = "计时器"
--[[Translation missing --]]
--[[ L["Timer Color"] = "Timer Color"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset X"] = "Timer Offset X"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset Y"] = "Timer Offset Y"--]] 
L["Timer Text"] = "计时器文本"
L["Timing"] = "时序"
L["Tint"] = "着色"
L["Tint Color"] = "着色颜色"
L["Tint Entire Bar"] = "为整个进度条着色"
L["Tint Opacity"] = "着色不透明度"
L["Tip"] = "提示"
L["Tip: Check 'Create New Profile' to import without affecting your current settings."] = "提示: 勾选“创建新配置”即可在不影响当前设置的情况下进行导入。"
L["Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."] = "提示: 若要在此分辨率下获得最清晰的效果，请将界面缩放设为 %.4f — 输入 /console UIScale %.4f 即可应用 (该值可能低于游戏内滑块的最小值)。"
L["To blacklist specific auras, see the Aura Blacklist tab."] = "如需将特定光环加入黑名单，请查看光环黑名单标签页。"
--[[Translation missing --]]
--[[ L["To change this, edit the layout in Auto Layouts."] = "To change this, edit the layout in Auto Layouts."--]] 
L[ [=[to customise
this profile's settings]=] ] = "可自定义该布局下的设置"
L[ [=[to customise
this profile's settings]=] ] = "可自定义该布局下的设置"
L["To fix the ElvUI compatibility issue:"] = "要修复 ElvUI 兼容性问题："
--[[Translation missing --]]
--[[ L["To keep a copy, export it first: %s > %s."] = "To keep a copy, export it first: %s > %s."--]] 
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "重新定位: 解锁框体 (/df unlock) 并拖动定位器。"
L["Toggle Solo Mode"] = "单人模式开关"
L["Toggle Test Mode"] = "测试模式开关"
L["toggle the test mode panel"] = "切换测试模式面板"
--[[Translation missing --]]
--[[ L["toggle the unit frames test mode panel"] = "toggle the unit frames test mode panel"--]] 
L["Too many combinations (%d). Simplify the conditions."] = "组合数量过多 (%d)。请简化条件。"
L["Too many to show here."] = "数量过多，无法在此显示。"
L["Tooltips"] = "鼠标提示"
L["Top"] = "顶部"
L["Top Center"] = "顶部居中"
L["Top Edge"] = "顶部边缘"
L["Top Left"] = "左上"
L["Top Right"] = "右上"
L["Top to Bottom"] = "从上到下"
--[[Translation missing --]]
--[[ L["TOT"] = "TOT"--]] 
--[[Translation missing --]]
--[[ L["ToT"] = "ToT"--]] 
L["Total:"] = "总计："
L["Tracing is in the debug console - enable the COLORPICKER category."] = "追踪功能位于调试控制台中 — 请启用 COLORPICKER 类别。"
L["Track Highest Duration"] = "追踪最长持续时间"
L["Track Lowest Duration"] = "追踪最短持续时间"
L["Tracked IDs"] = "已追踪的 ID"
L["Tracking %d auras."] = "正在追踪 %d 个光环。"
L["Tracking every buff."] = "追踪所有增益。"
L["Trigger"] = "触发器"
L["Trigger Mode"] = "触发模式"
L["TRIGGERED BY"] = "触发来源"
--[[Translation missing --]]
--[[ L["Triggers"] = "Triggers"--]] 
L["Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."] = "在四周裁剪匹配到的尺寸。用于清除光环设计器边框指示器，因为框体自身的边框内缩并不会将其纳入考虑。负值会将进度条向外推出到生命值条边缘之外。"
--[[Translation missing --]]
--[[ L["Trinkets"] = "Trinkets"--]] 
L["Trinkets & Items"] = "饰品与物品"
L["Truncate Mode"] = "截断模式"
L["Truncation"] = "截断"
--[[Translation missing --]]
--[[ L["Tube"] = "Tube"--]] 
L["Turn it on only while reproducing the bug it relates to."] = "仅在复现与其相关的问题时启用。"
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
L["Turn on Others Only for an effect to ignore your own casts."] = "启用“仅他人”可使某效果忽略你自己的施法。"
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
L["Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."] = "启用除“嘈杂类别”以外的所有类别；嘈杂类别在布局和排序期间会每帧记录大量日志行。"
--[[Translation missing --]]
--[[ L["Two click-casting addons on the same frames fight over every click."] = "Two click-casting addons on the same frames fight over every click."--]] 
L["Type"] = "类型"
L["Type /dfarena again to disable"] = "再次输入 /dfarena 以禁用"
L["Type:"] = "类型："
L["UI Scale:"] = "UI缩放"
L["Unbind"] = "解除绑定"
L["Uncategorised Buffs"] = "未分类的增益"
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "未勾选的类别不会在日志中输出。复现错误前，请先禁用不相关的日志类别，避免日志过多导致缓冲区失去焦点。"
L["under %d%%"] = "低于 %d%%"
--[[Translation missing --]]
--[[ L["Under %dm"] = "Under %dm"--]] 
--[[Translation missing --]]
--[[ L["Under %ds"] = "Under %ds"--]] 
L["under %ds"] = "低于 %d 秒"
--[[Translation missing --]]
--[[ L["Undid: %s"] = "Undid: %s"--]] 
--[[Translation missing --]]
--[[ L["Undo"] = "Undo"--]] 
L["Uninterruptible Color"] = "不可打断颜色"
--[[Translation missing --]]
--[[ L["Unit Colors"] = "Unit Colors"--]] 
L["Unit Frame"] = "单位框体"
L["Unit Frame Sorting"] = "单位框体排序"
--[[Translation missing --]]
--[[ L["Unit Frames"] = "Unit Frames"--]] 
--[[Translation missing --]]
--[[ L["Unit Frames handles the Blizzard player frame."] = "Unit Frames handles the Blizzard player frame."--]] 
--[[Translation missing --]]
--[[ L["Unit Frames is not loaded."] = "Unit Frames is not loaded."--]] 
--[[Translation missing --]]
--[[ L["Unit Icons"] = "Unit Icons"--]] 
L["Unit Selection"] = "单位选择"
--[[Translation missing --]]
--[[ L["Unit State"] = "Unit State"--]] 
L["Units"] = "单位"
L["Units + %"] = "单位 + %"
L["Units at or above this health percent are faded."] = "生命值达到或超过此百分比的单位将被淡出"
L["Units Per Column"] = "每列单位数"
L["Units Per Row"] = "每行单位数"
L["Unknown"] = "未知"
L["Unknown error"] = "未知错误"
L["unknown error"] = "未知错误"
L["unknown ID"] = "未知 ID"
L["Unknown Item"] = "未知物品"
L["Unknown Spell"] = "未知法术"
--[[Translation missing --]]
--[[ L["Unlink"] = "Unlink"--]] 
--[[Translation missing --]]
--[[ L[ [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=] ] = [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=]--]] 
L["Unlock"] = "解锁"
L["Unlock Frames"] = "解锁框体"
L["Unlock this layout's frames to drag them. Changes save to this layout."] = "解锁此布局的框体以拖动它们。更改将保存到此布局。"
L["Unlock to Move"] = "解锁以移动"
L["Unnamed"] = "未命名"
L["Unsupported Game Version"] = "不支持的游戏版本"
--[[Translation missing --]]
--[[ L["Untick a class to stop watching its cooldowns."] = "Untick a class to stop watching its cooldowns."--]] 
--[[Translation missing --]]
--[[ L["Untick Always to choose conditions. Any ticked condition shows the frame."] = "Untick Always to choose conditions. Any ticked condition shows the frame."--]] 
L["Up"] = "上"
--[[Translation missing --]]
--[[ L["Update available"] = "Update available"--]] 
L["Updated %d macro(s)."] = "已更新 %d 个宏。"
--[[Translation missing --]]
--[[ L["Updates"] = "Updates"--]] 
L["Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."] = "即时更新，包括战斗中和史诗钥石地下城中。每个缺失的已追踪增益都会显示自己的图标。"
L["Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"] = "用法: /df clearoverride <key|prefix|all>  (键名请参见 /df debug overrides)"
L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "用法: /df clearoverride <key|prefix|all>  (键名请参见 /df overrides)"
L["Use "] = "使用"
L["Use"] = "使用"
L["USE"] = "使用"
L["Use %s"] = "使用%s"
L["Use %s nicknames"] = "使用 %s 昵称"
L["Use /df debug overrides for the full list — active layout, or Edit one to inspect it."] = "使用 /df debug overrides 查看完整列表 — 当前激活的布局，或编辑某一项以检查它。"
L["Use /df overrides for full details in chat"] = "使用 /df overrides 在聊天框中查看完整详情"
L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "使用 /df overrides 查看完整列表 — 当前激活的布局，或编辑某一项以检查它。"
L["Use Class Color"] = "使用职业颜色"
L["Use Current (%s)"] = "使用当前值 (%s)"
L["Use Current Value"] = "使用当前值"
L["Use Custom Colors"] = "使用自定义颜色"
L["Use Custom Pip Color"] = "使用自定义资源点颜色"
L["Use DandersFrames"] = "使用 DandersFrames"
L["Use DF Color Picker"] = "使用 DF 颜色选择器"
L["Use DF Color Picker for All Addons"] = "为所有插件使用 DF 颜色选择器"
L["Use Existing"] = "使用现有的"
L["Use FrameSort Addon"] = "使用 FrameSort 插件"
L["Use Group-Based Layout"] = "使用分组布局"
L["Use In-Combat Fade In Instances"] = "在副本中使用战斗中渐隐"
L["Use recommended defaults"] = "使用推荐默认设置"
L["Use Role Color"] = "使用职责颜色"
L["Use Seconds Instead of Percent"] = "使用 秒 而不是 百分比"
L["Use the + button above to add your first element."] = "使用上方的 + 按钮添加你的第一个元素。"
--[[Translation missing --]]
--[[ L["Use the reset button to go back to your global value."] = "Use the reset button to go back to your global value."--]] 
L["Used by: %s"] = "被使用于: %s"
L["Uses a single border per frame. Highest priority wins."] = "每个框体使用单一边框，优先级最高者生效。"
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "使用施法追踪来识别被魔兽世界标记为秘密的法术，仅追踪你自己的施法。"
L["Uses party frame settings/position"] = "使用小队框体的设置/位置"
L["Using highest duration trigger"] = "使用最长持续时间的触发器"
L["Using lowest duration trigger"] = "使用最短持续时间的触发器"
L["Using spec default"] = "使用专精预设"
L["Utility"] = "实用技能"
L["v%s loaded. %s/df%s for settings, %s/df help%s for commands."] = "v%s 已加载。设置请输入 %s/df%s，命令请输入 %s/df help%s。"
L["v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."] = "v%s 已加载。输入 %s/df%s 打开设置，若窗口移出屏幕，请输入 %s/df resetgui%s。"
L["Valid range"] = "有效距离"
L["Value:"] = "数值："
L["Vehicle"] = "载具"
L["Vehicle Icon"] = "载具图标"
L["Vertical"] = "垂直"
L["Vertical Spacing"] = "垂直间距"
L["View Imported Macro"] = "查看导入的宏"
L["Visibility"] = "可见性"
L["Volume"] = "音量"
L["Waiting for this player to accept the resurrection."] = "正在等待该玩家接受复活。"
L["Warlock"] = "术士"
L["Warn About Untrackable Duplicates"] = "对无法追踪的重复项发出警告"
L["Warning"] = "警告"
L["Warning Ping"] = "警告信号"
L["Warning Sign"] = "警告标志"
L["WARNING: This will permanently overwrite settings in your '"] = "警告: 此操作将永久覆盖你的 '"
L["Warnings + Errors"] = "警告 + 错误"
L["Warrior"] = "战士"
L["Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."] = "自动追踪你自己职业提供的团队增益，并在你切换角色时随之调整。关闭此选项可在下方手动选择要追踪的增益。"
L["Weight"] = "权重"
--[[Translation missing --]]
--[[ L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=]--]] 
L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = "当你的小组换行至多于一行时会发生的情况。此选项需要将“分组锚点”设为居中位置。默认: 所有小组保持居中排列，因此会随着团队人数增加而向两侧扩展。固定: 最初的小组保持原位，额外的小组会出现在其中一侧。"
L["What should '%s' do with this setting?"] = "'%s' 应如何处理此设置？"
--[[Translation missing --]]
--[[ L["What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."] = "What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."--]] 
L["What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."] = "提示框依附的对象。“游戏默认”将其交还给暴雪自身的放置方式; “光标”跟随鼠标; “单位框体”将其固定在你所悬停的框体上。"
L["What to Export"] = "要导出的内容"
L["What to Import"] = "要导入的内容"
--[[Translation missing --]]
--[[ L["What's new in %s"] = "What's new in %s"--]] 
L["When \"%s\" selected:"] = "当选择 \"%s\" 时："
--[[Translation missing --]]
--[[ L["When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."] = "When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."--]] 
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "关闭自动检测时，手动选择要监控的团队增益"
L["When disabled: Click spell to open Binding Editor."] = "禁用后，点击法术选项卡中的任意法术后打开绑定编辑器。"
L["When enabled, a new profile will be automatically"] = "启用后，将自动"
--[[Translation missing --]]
--[[ L["When enabled, a spark at the end of the health bar shows when incoming heals would overheal."] = "When enabled, a spark at the end of the health bar shows when incoming heals would overheal."--]] 
L["When enabled, all pips use a single custom color instead of the class-specific default."] = "启用后，所有资源点使用单一自定义颜色而非职业特定默认颜色"
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "启用后，所有职责图标在非战斗时显示，以下筛选器仅在战斗中生效"
L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "启用后，对框体上的法术进行点击施法时也会将该单位设为你的目标。可在绑定编辑器中为单个绑定单独覆盖此设置。"
L["When enabled, click-casting bindings will be"] = "启用后，点击施法绑定将"
L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "启用后，点击施法绑定将在你处于飞行状态时暂时禁用。"
L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "启用后，点击施法绑定将在你骑乘或处于德鲁伊飞行形态时暂时禁用。"
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "启用后，Masque 美化光环图标和边框，DF 边框设置将被禁用"
L["When enabled, shows incoming heals even if they would overheal."] = "启用后，即使会过量治疗也会显示即将到来的治疗"
L["When enabled, the group you are in will always be displayed first."] = "启用后，你所在的分组将始终优先显示"
L["When enabled: Click spell, press key to bind instantly."] = "启用后，点击法术选项卡中的任意法术后按下任意键可直接绑定。"
--[[Translation missing --]]
--[[ L["When it shows."] = "When it shows."--]] 
--[[Translation missing --]]
--[[ L["When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."] = "When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."--]] 
L["when switching to this spec"] = "切换到此天赋专精时"
--[[Translation missing --]]
--[[ L["When the frame shows (combat, group, target)."] = "When the frame shows (combat, group, target)."--]] 
L["When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."] = "此提示框在你处于战斗状态时的显示时机，与非战斗设置相互独立。设为“从不”则战斗中不会有任何按键能唤出它。若已经处于悬停状态时按下或松开某个“按住”按键，提示框会立即随之响应。"
L["When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."] = "此提示框在你处于非战斗状态时的显示时机。“始终”在悬停时显示; “按住”选项需要按住对应按键; “从不”则完全不显示。"
L["When using any spell binding on a dead target,"] = "在对已死亡目标使用任意法术绑定时，"
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "当你游玩相匹配的内容时，该内容下的布局的自定义设置会覆盖你全局设置。如果没有匹配的布局，则会直接使用全局设置。"
--[[Translation missing --]]
--[[ L["Where incoming heals sit on the bar."] = "Where incoming heals sit on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where it sits, offsets."] = "Where it sits, offsets."--]] 
--[[Translation missing --]]
--[[ L["Where its text and markers sit, left and right offsets."] = "Where its text and markers sit, left and right offsets."--]] 
--[[Translation missing --]]
--[[ L["Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."] = "Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."--]] 
L["Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."] = "边框颜色的来源。“静态”使用下方指定的颜色; “职业”和“职责”则从单位本身读取，使边框无需查看名字即可告诉你正在查看谁。"
L["Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."] = "着色遮罩在框体上的位置。“完整”覆盖整条进度条; 边缘选项则保留中间区域，使你仍能看清下方的生命值和文本。"
L["Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."] = "驱散显示相对于其他框体元素的层级位置。提高层级可绘制于吸收和治疗预测之上，降低层级则位于其下方。“仅在当前生命值上显示”会忽略此设置，始终位于它们下方。"
--[[Translation missing --]]
--[[ L["Where the shield sits on the bar."] = "Where the shield sits on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where the tooltip opens."] = "Where the tooltip opens."--]] 
--[[Translation missing --]]
--[[ L["Where things sit on the frame: which side, which corner, offsets, and which way icons grow."] = "Where things sit on the frame: which side, which corner, offsets, and which way icons grow."--]] 
L["Where this applies"] = "应用范围"
--[[Translation missing --]]
--[[ L["WHERE?"] = "WHERE?"--]] 
--[[Translation missing --]]
--[[ L["whether click-casting is on, and the settings every click-casting profile shares"] = "whether click-casting is on, and the settings every click-casting profile shares"--]] 
--[[Translation missing --]]
--[[ L["whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"] = "whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"--]] 
--[[Translation missing --]]
--[[ L["whether Unit Frames is on, and text templates under other names"] = "whether Unit Frames is on, and text templates under other names"--]] 
L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "警报音效播放所使用的音频频道。“主音量”可确保即便“音效”或“音乐”被静音，警报仍然可以听到。"
L["Which aura data source would you like to use?"] = "你想使用哪种光环数据源？"
--[[Translation missing --]]
--[[ L["WHICH AURA?"] = "WHICH AURA?"--]] 
--[[Translation missing --]]
--[[ L["Which buffs show (Player shows yours, Target shows all)."] = "Which buffs show (Player shows yours, Target shows all)."--]] 
L["Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."] = "小组从框体区域的哪个角落开始排列，以及填充方向。该区域始终按全部八个小组的大小预留，因此未使用的空间会留在对侧。"
--[[Translation missing --]]
--[[ L["Which debuffs show (Target shows enemy debuffs)."] = "Which debuffs show (Target shows enemy debuffs)."--]] 
--[[Translation missing --]]
--[[ L["Which debuffs the Dispellable row means."] = "Which debuffs the Dispellable row means."--]] 
--[[Translation missing --]]
--[[ L["Which edge it sits on, offsets."] = "Which edge it sits on, offsets."--]] 
L["Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."] = "小组内的玩家从哪一端开始填充。人数不足五人的小组会在另一端留出空位。"
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."] = "某个显示项使用哪些筛选器是按模式分别设置的，因此小队和团队保持各自独立的选择。而自定义筛选器所包含的法术是账号内所有配置共享的。"
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."] = "某个显示项使用哪些筛选器是按模式分别设置的，因此小队和团队保持各自独立的选择。但筛选器“包含”的内容并不按模式区分: 编辑其法术会同时影响两者。"
--[[Translation missing --]]
--[[ L["Which icon?"] = "Which icon?"--]] 
L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "该进度条显示哪些传入治疗: 所有来源、仅你自己，或仅他人。"
--[[Translation missing --]]
--[[ L["WHICH KIND OF GROUP?"] = "WHICH KIND OF GROUP?"--]] 
L["Which part of the element the text is pinned to. Offset X and Y then nudge it from there."] = "文本被固定在元素的哪个部位。之后可通过“偏移 X”和“偏移 Y”从该处进行微调。"
--[[Translation missing --]]
--[[ L["Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."] = "Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."--]] 
L["Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."] = "提示框相对于上方物体的悬挂锚点。在“游戏默认”下呈灰色不可用，因为此时由暴雪自行放置。"
--[[Translation missing --]]
--[[ L["Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."] = "Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."--]] 
--[[Translation missing --]]
--[[ L["Which side of the frame it is on, offsets."] = "Which side of the frame it is on, offsets."--]] 
L["Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."] = "整个宠物区块位于你的小队或团队框体的哪一侧。可使用下方的偏移值从该处进行微调。"
L["While editing, each setting shows its override status:"] = "编辑时，每项设置都会显示其覆盖状态："
L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "在团队队伍中时，你只能编辑当前激活的布局。退出团队队伍后即可编辑其他布局。"
L["White"] = "白色"
L["Whitelist buffs take priority for the expiring indicator."] = "白名单增益效果在过期指示器中优先显示。"
L["WHITELISTED"] = "白名单"
--[[Translation missing --]]
--[[ L["Who Cast It"] = "Who Cast It"--]] 
--[[Translation missing --]]
--[[ L["Who is worth casting Power Infusion on, and how that shows on the frame."] = "Who is worth casting Power Infusion on, and how that shows on the frame."--]] 
L["Whole Alpha Pulse"] = "整体透明度脉动"
L["Width"] = "宽度"
L["Width / Length"] = "宽度 / 长度"
--[[Translation missing --]]
--[[ L["Width, height, scale and frame fading."] = "Width, height, scale and frame fading."--]] 
--[[Translation missing --]]
--[[ L["Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."] = "Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."--]] 
L["Will auto-create on switch"] = "切换时将自动创建"
L["Will replace existing Mythic layout"] = "将替换现有的史诗难度布局"
L["Wipe"] = "清除"
L["Wizard"] = "向导"
L["Wizard '%s' saved!"] = "向导“%s”已保存！"
L["Wizard Builder"] = "向导编辑器"
L["Wizard Details"] = "向导详情"
L["Wizard Name:"] = "向导名称："
L["Works when hovering frames. Action bars work when not hovering."] = "悬停框体时生效，未悬停时动作条正常工作"
L["World bosses, outdoor raids (1-40)"] = "世界首领、野外团队（1-40人）"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = "你是想保留原有的增益图标并与 Aura Designer 同时使用，还是让 Aura Designer 完全取代它们？"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = "你想保留标准增益图标并与 Aura Designer 一起显示，还是让 Aura Designer 完全替代它们？"
L["Would you like to set up your aura filters?"] = "是否要设置光环筛选器？"
L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "魔兽世界 12.0.5 版本移除了对暴雪团队框体光环数据的插件访问权限。暴雪源已不再可用，DandersFrames 现已自动切换至 直接 API。"
L["Wrap"] = "换行"
L["Wrap Spacing"] = "换行间距"
L["X Color"] = "X 颜色"
L["X Mark"] = "X 标记"
L["X Position"] = "X 位置"
L["X Size"] = "X 大小"
L["Y Position"] = "Y 位置"
L["Yellow"] = "黄色"
L["Yellow=high, Orange=highest, Red=tanking."] = "黄色=高仇恨，橙色=最高仇恨，红色=坦克中"
L["Yes"] = "是"
L["Yes, set it up"] = "是，开始设置"
L["You already have a filter with that name. Name the imported filter:"] = "已存在同名的筛选器。请为导入的筛选器命名:"
L["You already have a filter with these spells: \"%s\". Import a separate copy anyway?"] = "已存在包含这些法术的筛选器: “%s”。仍要作为单独副本导入吗?"
L["You are not in a guild."] = "你目前没有公会。"
L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."] = "你可以启用或禁用已显示的法术，但无法添加新的。请创建自定义筛选器以添加你自己的法术。"
L["You can re-enable this warning by typing: /df debug cc resetconflict"] = "你可以通过输入以下命令重新启用此警告: /df debug cc resetconflict"
L["Your bindings were copied to this new profile. You can customize it in the Profiles tab."] = "你的绑定已复制到此新配置。你可以在“配置”标签页中自定义它。"
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."] = "Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."--]] 
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."] = "Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."--]] 
--[[Translation missing --]]
--[[ L["Your modules"] = "Your modules"--]] 
L["Your nickname (broadcast)"] = "你的昵称 (广播)"
L["YOUR PROFILES"] = "你的配置"
L["Your UI Scale is already pixel-perfect for this resolution."] = "你的界面缩放在此分辨率下已经是像素级完美了。"
--[[Translation missing --]]
--[[ L["You're using %s. Running both may show two sets of frames, so turn one off."] = "You're using %s. Running both may show two sets of frames, so turn one off."--]] 
L["Z to A"] = "Z 到 A"
L["Zoom Icon"] = "缩放图标"

