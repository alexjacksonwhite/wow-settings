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
L["— click to edit"] = "— 点击编辑"
L[" indicator"] = "指示器"
L[" indicators"] = "指示器"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ 注意: 点击穿透的图标不会显示鼠标提示"
L["\"%s\" will be overwritten."] = [=["%s" 将被覆盖。
]=]
L["%d - %d players"] = "%d - %d 个玩家"
L["%d binds"] = "%d 个绑定"
L["%d blacklisted"] = "已拉黑 %d 个"
--[[Translation missing --]]
--[[ L["%d overridden"] = "%d overridden"--]] 
L["%d override"] = "%d 个覆盖"
L["%d overrides"] = "%d 个覆盖"
L["%d players"] = "%d 个玩家"
--[[Translation missing --]]
--[[ L["%d received"] = "%d received"--]] 
L["%d rules"] = "%d 条规则"
L["%d-%d players"] = "%d - %d 个玩家"
--[[Translation missing --]]
--[[ L["%s - Position"] = "%s - Position"--]] 
L["%s (Copy)"] = "%s （副本）"
L["%s (currently %s)"] = "%s (当前 %s)"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "检测到 %s 。你想使用哪个点击施法插件？"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "检测到 %s 。你想使用哪个点击施法插件？"
L["%s settings reset to defaults."] = "%s 设置重置为默认值。"
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%s全局：80%s %s——设置与全局一致，未覆盖储存%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%s已修改%s %s——设置与全局设置不同。点击%s %s重置%s %s以恢复。%s"
L["(none)"] = "(无)"
L["(offline)"] = "(离线)"
L["(skipped)"] = "(跳过)"
L["[Linked]"] = "[已链接]"
L["[Override]"] = "[覆盖]"
L["[Unassigned]"] = "[未分配]"
L["+ Add"] = "+ 添加"
L["+ Add aura"] = "+ 添加光环"
L["+ Add Indicator"] = "+ 添加指示器"
L["+ Add Layout"] = "+ 添加布局"
L["+ Add Option"] = "+添加选项"
L["+ Add Step"] = "+ 添加步骤"
L["+ Add Trigger"] = "+添加触发器"
L["+ Create Group"] = "+ 创建组"
L["+ New"] = "+ 新建"
L["+ New Wizard"] = "+ 新建向导"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = "• 在查看某些增益或减益效果时遇到困难？• 这个向导可以帮助你选择正确的光环设置"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = "• 难以看清某些增益或减益效果？• 此向导可帮助你选择合适的光环设置"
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
• Manual lets you fine-tune every filter option]=] ] = "• 推荐默认设置适合大多数玩家 • 手动模式可让你微调每一个过滤选项"
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• 推荐默认设置适合大多数玩家
• 手动模式可让你微调每一个过滤选项]=]
L["0=Auto, Higher=On top of more elements"] = "0=自动, 数值越高=覆盖更多元素"
L["1"] = "1"
L["1 = High"] = "1 = 高"
--[[Translation missing --]]
--[[ L["1 received"] = "1 received"--]] 
--[[Translation missing --]]
--[[ L["1 rule"] = "1 rule"--]] 
L["1. Open ElvUI config with %s/ec%s"] = "1. 使用 %s/ec%s 打开 ElvUI 配置"
L["10 = Low"] = "10 = 低"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. 前往 %s单位框体%s（左侧边栏）"
L["20 players (fixed)"] = "20 名玩家 (固定)"
L["3. Click %sGeneral%s at the top"] = "3. 点击顶部的 %s一般%s"
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. 向下滚动至 %s禁用暴雪框体%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. 在 %s分组单位%s 下，取消勾选 %s小队%s 和 %s团队%s"
L["6. Click the reload button when prompted"] = "6. 出现提示时点击重新加载按钮"
--[[Translation missing --]]
--[[ L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=]--]] 
L["A layout with this name already exists in %s"] = "%s 中已存在同名布局"
L["A newer version is available (%s). Get it on CurseForge."] = "有新版本可用（%s）。请在 CurseForge 获取。"
L["a placed indicator to remove it from the frame"] = "预览框架中的某个指示器可从框架中移除"
L["a placed indicator to reposition it on the frame"] = "预览框架中的某个指示器可重新摆放位置"
L["A profile with this name already exists"] = "同名配置已存在"
L["A to Z"] = "A 到 Z"
--[[Translation missing --]]
--[[ L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=]--]] 
--[[Translation missing --]]
--[[ L["Abbreviate"] = "Abbreviate"--]] 
L["Abbreviate (K/M)"] = "缩写 (千/百万)"
L["Above Health Bar"] = "生命条上方"
L["Above Owner"] = "主人上方"
L["Above Party"] = "小队上方"
L["Above Raid"] = "团队上方"
--[[Translation missing --]]
--[[ L["Absorb Amount"] = "Absorb Amount"--]] 
L["Absorb Shield"] = "吸收护盾"
L["Absorbs"] = "吸收"
--[[Translation missing --]]
--[[ L["Accept from"] = "Accept from"--]] 
L["Actions"] = "动作"
--[[Translation missing --]]
--[[ L["active"] = "active"--]] 
L["Active"] = "生效中"
L["Active Bindings"] = "当前绑定"
L["Active Bindings (%d)"] = "当前绑定 (%d)"
L["ACTIVE INDICATORS"] = "活跃的指示器"
L["Active:"] = "生效:"
L["Actually, disable it"] = "算了，禁用它"
L["Add"] = "增加"
L["Add #showtooltip"] = "添加 #showtooltip"
L["Add /stopcasting"] = "添加 /stopcasting"
L["Add a nickname"] = "添加一个昵称"
--[[Translation missing --]]
--[[ L["Add from"] = "Add from"--]] 
L["Add from:"] = "添加自："
--[[Translation missing --]]
--[[ L["Add Group"] = "Add Group"--]] 
--[[Translation missing --]]
--[[ L["Add Item"] = "Add Item"--]] 
L["Add Layout"] = "添加布局"
L["Add New Binding"] = "新增绑定"
L["Add Offline Player"] = "添加离线玩家"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[可从名单加入玩家
或使用下方快速新增按钮]=]
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[可从名单加入玩家
或使用下方快速新增按钮]=]
--[[Translation missing --]]
--[[ L["Add Text Element"] = "Add Text Element"--]] 
--[[Translation missing --]]
--[[ L["Added"] = "Added"--]] 
L["Additive (ADD)"] = "叠加 (ADD)"
L["Addon Language"] = "插件语言"
--[[Translation missing --]]
--[[ L["Addon nicknames conflict"] = "Addon nicknames conflict"--]] 
L["Advanced"] = "高级"
L["Affected Elements"] = "受影响的元素"
L["AFK"] = "暂离"
L["AFK Icon"] = "暂离图标"
--[[Translation missing --]]
--[[ L["Aggro"] = "Aggro"--]] 
--[[Translation missing --]]
--[[ L["AGGRO"] = "AGGRO"--]] 
--[[Translation missing --]]
--[[ L["Aggro Flag"] = "Aggro Flag"--]] 
L["Aggro Highlight"] = "仇恨高亮"
L["Aggro Settings"] = "仇恨设置"
L["Alert if anyone is missing the buff"] = "当有玩家缺失该增益时警告"
L["Alert only if nobody has the buff"] = "当所有玩家未拥有该增益时警告"
L["Alert When Expiring"] = "当即将过期时警告"
--[[Translation missing --]]
--[[ L["Alignment"] = "Alignment"--]] 
L["All"] = "所有"
L["ALL (AND)"] = "全部 (AND)"
L["All Buffs"] = "所有增益"
L["All Debuffs"] = "所有减益"
L["All Dispellable"] = "所有可驱散的"
--[[Translation missing --]]
--[[ L["All Incoming"] = "All Incoming"--]] 
--[[Translation missing --]]
--[[ L["All nicknames"] = "All nicknames"--]] 
L["All players in a unified grid. Sorting applies raid-wide."] = "所有玩家在统一网格中。排序应用于整个团队。"
L["ALL triggers must be active"] = "所有触发器都必须处于激活状态"
L["Alpha"] = "透明度"
L["Alphabetical"] = "字母顺序"
L["Alphabetical (within class/role)"] = "按字母排序 (职业/角色内)"
--[[Translation missing --]]
--[[ L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."--]] 
L["Always"] = "始终生效"
L["Always First"] = "始终第一"
L["Always Green"] = "始终绿色"
L["Always Last"] = "始终最后"
--[[Translation missing --]]
--[[ L["Ambience"] = "Ambience"--]] 
L["an indicator on the frame to expand its settings"] = "预览框架中的某个指示器展开对应设置"
L["Anchor"] = "锚点"
L["Anchor Point"] = "锚点位置"
L["Anchor Position"] = "锚点坐标"
L["Anchor To"] = "锚定到"
--[[Translation missing --]]
--[[ L["and"] = "and"--]] 
--[[Translation missing --]]
--[[ L["Angle  <name>"] = "Angle  <name>"--]] 
--[[Translation missing --]]
--[[ L["Animate Health"] = "Animate Health"--]] 
--[[Translation missing --]]
--[[ L["Animate Targeted List"] = "Animate Targeted List"--]] 
L["Animated Border"] = "动画边框"
--[[Translation missing --]]
--[[ L["Animation Colour"] = "Animation Colour"--]] 
L["Animation Frequency"] = "动画频率"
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
L["ANY (OR)"] = "任意 (OR)"
--[[Translation missing --]]
--[[ L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Any debuff that can be dispelled, regardless of whether you can dispel it."--]] 
L["Any Target"] = "任意目标"
L["ANY trigger activates the effect"] = "任意一个触发器激活即可生效"
L["Appearance"] = "外观"
L["Apply"] = "应用"
--[[Translation missing --]]
--[[ L["Apply to"] = "Apply to"--]] 
L["Apply to All"] = "应用到全部"
L["Apply to Frames:"] = "应用到框体:"
L["Arcane Intellect (Mage)"] = "奥术智慧 (法师)"
--[[Translation missing --]]
--[[ L["are independent of Aura Filters."] = "are independent of Aura Filters."--]] 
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
--[[ L["Asterisk  name*"] = "Asterisk  name*"--]] 
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "将控件附加到容器、第一个可见单位或最后一个可见单位。"
L["Attach To"] = "附着到"
L["Attached + Overflow"] = "附着 + 溢出"
L["Attached to Health"] = "附着于生命值"
L["Attached to Owner"] = "附着于主人"
L["Aura Blacklist"] = "光环黑名单"
--[[Translation missing --]]
--[[ L["Aura Blacklist reset to defaults."] = "Aura Blacklist reset to defaults."--]] 
L["Aura Data Source"] = "光环数据源"
L["Aura Designer"] = "光环设计器"
L["Aura Designer Alpha"] = "光环设计器透明度"
L["Aura Designer is active alongside Buffs."] = "光环设计器与增益同时启用"
L["Aura Designer is disabled"] = "光环设计器已禁用"
--[[Translation missing --]]
--[[ L["Aura Designer Preset"] = "Aura Designer Preset"--]] 
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "光环编辑器支持治疗专精与增辉唤魔师。您可通过上方下拉菜单手动选择专精，以预先配置指示器。"
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "光环编辑器支持治疗专精与增辉唤魔师。您可通过上方下拉菜单手动选择专精，以预先配置指示器。"
L["Aura Filter Setup"] = "光环过滤器设置"
L["Aura Filters"] = "光环过滤器"
L["Aura Filters only affect the"] = "光环过滤器只影响"
L["Auras"] = "光环"
L["Auras Alpha"] = "光环透明度"
--[[Translation missing --]]
--[[ L["Auras displayed in the"] = "Auras displayed in the"--]] 
L["Auto (%s)"] = "自动 (%s)"
L["Auto (detect class)"] = "自动（检测职业）"
L["Auto (detect spec)"] = "自动检测专精"
L["Auto (detect)"] = "自动（检测）"
L["Auto (Spec Default)"] = "自动 (专精默认)"
L["Auto (use client language)"] = "自动(使用客户端语言)"
L["Auto Layouts"] = "自动布局"
--[[Translation missing --]]
--[[ L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."--]] 
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "自动布局仅适用于团队模式。请切换到团队模式，根据内容类型和队伍人数配置自动布局切换。"
L["Auto Layouts module not loaded."] = "自动布局模块未加载"
L["Auto-add DPS"] = "自动添加 DPS"
L["Auto-add Healers"] = "自动添加治疗"
L["Auto-add Tanks"] = "自动添加坦克"
L["Auto-create disabled"] = "自动创建已禁用"
L["Auto-Create Profiles"] = "自动创建配置"
L["Auto-create profiles for loadouts"] = "为配装方案自动创建配置"
L["Auto-detect (your class's buff)"] = "自动检测 (你的职业增益)"
L["Auto-Fit Border to Frame Size"] = "边框自动适应框体大小"
L["Automatically add players by role when they join your group."] = "当玩家加入队伍时按角色自动添加"
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "通过 RAID_PLAYER_DISPELLABLE 过滤器自动侦测玩家可驱散的减益效果。可在 “驱散覆盖” 页面设置覆盖效果。"
L["Auto-Populate"] = "自动填充"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "自动配置 \"%s\" 已激活 (%s, %d 名玩家)"
L["Auto-profile deactivated (profile deleted)"] = "自动配置已禁用（配置已被删除）"
L["Auto-profile deactivated, using global settings"] = "自动配置已禁用，使用全局设置"
--[[Translation missing --]]
--[[ L["Auto-share on group join"] = "Auto-share on group join"--]] 
L["Auto-Switch by Spec"] = "按专精自动切换"
L["Auto-switched to profile: %s"] = "已自动切换至配置: %s"
L["Auto-switching disabled"] = "自动切换已关闭"
L["Available Profiles"] = "可用配置"
L["A-Z"] = "按字母排序"
L["B.net"] = "战网"
L["Back"] = "返回"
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
Both: Shows both]=] ] = [=[仅背景: 普通纯色背景
仅缺失生命值: 在缺失生命值处显示彩色条
两者: 同时显示]=]
L["Background Texture"] = "背景材质"
L["Bar"] = "条形"
L["Bar Color"] = "条颜色"
--[[Translation missing --]]
--[[ L["Bar Height"] = "Bar Height"--]] 
--[[Translation missing --]]
--[[ L["Bar Style"] = "Bar Style"--]] 
L["Bar Texture"] = "条材质"
--[[Translation missing --]]
--[[ L["Bar Width"] = "Bar Width"--]] 
L["Bars"] = "状态条"
L["Bars & Overlays"] = "状态条 & 覆盖层"
--[[Translation missing --]]
--[[ L["Based on"] = "Based on"--]] 
L["Battle Shout (Warrior)"] = "战斗怒吼 (战士)"
L["Battlegrounds"] = "战场"
L["Before You Enable"] = "启用前须知"
--[[Translation missing --]]
--[[ L["Before you turn it on"] = "Before you turn it on"--]] 
--[[Translation missing --]]
--[[ L["Behavior"] = "Behavior"--]] 
L["Below Health Bar"] = "生命条下方"
L["Below Owner"] = "主人下方"
L["Below Party"] = "小队下方"
L["Below Raid"] = "团队下方"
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
L["Bleed / Enrage"] = "流血 / 狂暴"
--[[Translation missing --]]
--[[ L["Blend"] = "Blend"--]] 
L["Blend %"] = "混合 %"
L["Blend Mode"] = "混合模式"
L["Blessing of the Bronze (Evoker)"] = "青铜祝福 (唤魔师)"
L["Blizzard"] = "暴雪"
L["Blizzard (Default)"] = "暴雪（默认）"
L["Blizzard Click-Casting"] = "暴雪点击施法"
L["Blizzard Frame Settings"] = "暴雪框体设置"
L["Blizzard Frames"] = "暴雪框体"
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
• Can be fine-tuned for best results]=] ] = "暴雪模式：・同步暴雪默认框架的增益与减益效果・需要正确配置暴雪团队框架设置・在大型团队中性能消耗略高 直接 API：・可自主控制框架显示内容・部分过滤器可能遗漏某些增益或减益效果・部分可能显示多余效果・可精细调整以获得最佳效果"
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[暴雪模式（Blizzard）： 
• 镜像暴雪默认框架中的增益/减益效果
• 需要正确配置暴雪团队界面设置
• 在大型团队中性能消耗略高

直接 API（Direct API）：
• 让你完全控制框架上显示的内容
• 部分过滤条件可能会遗漏某些增益/减益效果
• 也可能显示一些不需要的效果
• 可通过精细调整获得最佳效果]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[暴雪内置的点击施法可能与
DandersFrames 的点击施法设置冲突。

建议清除暴雪在你使用
DandersFrames 绑定的框体上的绑定。]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = "暴雪内置的点击施法可能会与 DandersFrames 的点击施法设置冲突。建议您在使用 DandersFrames 绑定的框架上清除暴雪的按键绑定。"
L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = "暴雪原生覆盖层包含普通的减益和首领减益（私有光环），且个性化受到限制。"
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
L["Border"] = "边框"
L["Border Alpha"] = "边框透明度"
--[[Translation missing --]]
--[[ L["Border Animation"] = "Border Animation"--]] 
--[[Translation missing --]]
--[[ L["Border Blend Mode"] = "Border Blend Mode"--]] 
L["Border Color"] = "边框颜色"
--[[Translation missing --]]
--[[ L["Border Color Source"] = "Border Color Source"--]] 
--[[Translation missing --]]
--[[ L["Border Gradient"] = "Border Gradient"--]] 
L["Border Inset"] = "边框内缩"
L["Border Mode:"] = "边框模式："
--[[Translation missing --]]
--[[ L["Border Offset X"] = "Border Offset X"--]] 
--[[Translation missing --]]
--[[ L["Border Offset Y"] = "Border Offset Y"--]] 
L["Border Opacity"] = "边框不透明度"
L["Border Scale"] = "边框缩放"
--[[Translation missing --]]
--[[ L["Border Shadow"] = "Border Shadow"--]] 
L["Border Size"] = "边框大小"
L["Border Style"] = "边框样式"
--[[Translation missing --]]
--[[ L["Border Texture"] = "Border Texture"--]] 
L["Border Thickness"] = "边框厚度"
L["Boss Debuffs"] = "首领减益"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "首领减益 (私有光环) 是暴雪对插件隐藏的特殊减益"
--[[Translation missing --]]
--[[ L["Boss Debuffs only trigger"] = "Boss Debuffs only trigger"--]] 
--[[Translation missing --]]
--[[ L["Boss NPCs"] = "Boss NPCs"--]] 
L["Both"] = "两者"
--[[Translation missing --]]
--[[ L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=]--]] 
L["Bottom"] = "底部"
L["Bottom Edge"] = "底部边缘"
L["Bottom Left"] = "左下"
L["Bottom Right"] = "右下"
L["Bottom to Top"] = "从下到上"
L["Bounce"] = "弹跳"
L["Bound: %s"] = "已绑定: %s"
--[[Translation missing --]]
--[[ L["Brackets  [name]"] = "Brackets  [name]"--]] 
L["Branch"] = "分支"
L["Branching Rules"] = "分支规则"
--[[Translation missing --]]
--[[ L["Buff Bar"] = "Buff Bar"--]] 
L["BUFF BLACKLIST"] = "增益黑名单"
L["Buff Filters"] = "增益过滤器"
L["Buff Icon"] = "增益图标"
L["Buff Icons"] = "增益图标"
L["Buff Icons Click-Through"] = "增益图标点击穿透"
L["Buff Tooltips"] = "增益鼠标提示"
L["Buffs"] = "增益"
L["Buffs are disabled. Aura Designer is managing your auras."] = "增益效果已禁用。光环设计器正在管理你的光环。"
L["Buffs flagged by Blizzard to show up on raid frames."] = "被暴雪标记、会显示在团队框体中的增益"
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "设置为在战斗中显示于团队框架的增益效果，例如自身施放的持续治疗效果。"
L["Buffs that can be right-click cancelled."] = "可被右键点击取消的增益"
L["Buffs that cannot be cancelled by the player."] = "无法被玩家取消的增益"
L["Buffs to Check (Manual Mode)"] = "要检查的增益 (手动模式)"
--[[Translation missing --]]
--[[ L["Buffs:"] = "Buffs:"--]] 
L["Building: "] = "正在构建："
L["Built-in Wizards"] = "内置向导"
L["By Health %"] = "按生命值百分比"
L["Cancel"] = "取消"
L["Cancel Fade on Dispellable Debuff"] = "可驱散减益时取消淡出"
L["Cancelable"] = "可取消的增益"
--[[Translation missing --]]
--[[ L["Cannot change frame type during combat."] = "Cannot change frame type during combat."--]] 
L["Cannot delete Default profile."] = "无法删除默认配置。"
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "框体未锁定时无法禁用测试模式，请先锁定框体。"
L["Cannot Edit"] = "无法编辑"
L["Cannot enter test mode during combat."] = "无法在战斗中进入测试模式。"
L["Cannot toggle arena mode during combat"] = "战斗中无法切换竞技场模式"
L["Cannot toggle test mode during combat."] = "战斗中无法切换测试模式。"
L["Cannot unlock - container doesn't exist!"] = "无法解锁 - 框架容器不存在！"
L["Cannot unlock - failed to create mover frame!"] = "无法解锁 - 创建移动框体失败！"
L["Cannot unlock frames during combat."] = "战斗中无法解锁框体。"
L["Cannot use this action in combat."] = "战斗中无法使用此操作。"
L["Cast on DOWN"] = "按下时施法"
L["Cast on mouse down"] = "鼠标按下时施法"
L["Categories"] = "类别"
L["Category Filters"] = "分类过滤"
L["CC effects like stuns, roots, and incapacitates."] = "例如昏迷、定身、瘫痪等群体控制效果。"
L["Center"] = "居中"
L["Center (Horizontal)"] = "居中 (水平)"
L["Center (Vertical)"] = "居中 (垂直)"
L["Center of Group"] = "分组居中"
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = "更改插件语言需要重新加载UI才能生效。需要现在重新加载吗？"
L["Channel:"] = "通道："
L["Character"] = "角色"
--[[Translation missing --]]
--[[ L["Character / text"] = "Character / text"--]] 
L["Character Import"] = "角色导入"
--[[Translation missing --]]
--[[ L["Chase"] = "Chase"--]] 
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "决定 DandersFrames 如何读取增益效果、减益效果、防御性技能以及用于驱散检测的光环数据。"
L["Choose Icon"] = "选择图标"
L["Choose whether to enable the frame border overlay."] = "选择是否启用框体边框叠加层。"
L["Choose which groups to display."] = "选择要显示的分组"
L["Clamp Mode"] = "限制模式"
L["Class"] = "职业"
L["Class Color"] = "职业颜色"
L["Class Color Alpha"] = "职业颜色透明度"
L["Class Colors"] = "职业颜色"
L["Class Filter"] = "职业过滤"
L["Class Power"] = "职业资源"
L["Class Power Pips"] = "职业资源点"
L["Class Priority"] = "职业优先级"
L["Clear"] = "清除"
L["Clear All"] = "清除所有"
L["Clear All Bindings"] = "清除所有绑定"
L["Clear Blizzard Bindings"] = "清除暴雪绑定"
L["Clear Log"] = "清除日志"
--[[Translation missing --]]
--[[ L["Cleared %d override(s) from layout \"%s\":"] = "Cleared %d override(s) from layout \"%s\":"--]] 
--[[Translation missing --]]
--[[ L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."--]] 
L["Click"] = "点击"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "点击布局旁的 %s编辑设置%s 按钮，这会跳转至一个顶部带有一个编辑提示信息的选项卡，以此让你进行自定义。在编辑过程中，你所做的任何更改都将仅作为该布局的设置进行保存。"
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "完成编辑后，请点击 %s退出编辑%s 按钮。你的自定义设置将保存至布局配置中。如果你将某个设置恢复至与全局设置一致的状态，那么该自定义设置将自动被移除。"
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "点击色块打开颜色选择器，这些设置在小队和团队框体间共享"
L["Click a setting to link it to your wizard"] = "点击一个设置以将其关联到向导"
L["Click item slot to bind"] = "点击物品栏位绑定"
L["Click macro to bind"] = "点击宏绑定"
L["Click or drag a spell onto the frame to place it"] = "点击或拖动法术到框体上以放置"
L["Click spell to bind"] = "点击法术绑定"
L["Click to bind..."] = "点击绑定..."
L["Click to cycle through steps"] = "点击以循环切换步骤"
L["Click to edit"] = "点击编辑"
L["Click to edit range"] = "点击编辑距离"
--[[Translation missing --]]
--[[ L["Click to open settings"] = "Click to open settings"--]] 
L["Click to set branch target"] = "点击以设置分支目标"
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = "点击以同步 小队 & 团队 %s 设置。在一个模式中所做的更改将会自动应用到另一个模式中。"
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = "点击以同步 小队 & 团队 %s 设置。在一个模式中所做的更改将会自动应用到另一个模式中。"
L["Click to toggle"] = "点击切换"
L["Click-cast profile: %s"] = "点击施法配置: %s"
L["Click-Casting"] = "点击施法"
L["Click-Casting Addon Conflict"] = "点击施法插件冲突"
--[[Translation missing --]]
--[[ L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."--]] 
L["Click-Through Icons"] = "点击穿透图标"
L["Clip Border to Frame"] = "将边框裁剪至框体"
--[[Translation missing --]]
--[[ L["Clip Health Bar"] = "Clip Health Bar"--]] 
L["Close"] = "关闭"
L["Color"] = "颜色"
L["Color and opacity of the empty/inactive pips."] = "空/未激活资源点的颜色和透明度"
L["Color Bar by Duration"] = "按持续时间为条着色"
--[[Translation missing --]]
--[[ L["Color by Aura Type"] = "Color by Aura Type"--]] 
L["Color by Dispel Type"] = "按驱散类型着色"
L["Color by Time"] = "按时间着色"
L["Color by Time Remaining"] = "按剩余时间着色"
L["Color Duration by Time"] = "按时间变化为持续时间着色"
L["Color Mode"] = "颜色模式"
L["Color Name Text"] = "名字文本颜色"
L["Color Picker"] = "颜色选择器"
L["Color shown when in combat to indicate the handle is locked."] = "战斗中显示的颜色，用于表示控件已锁定。"
L["Colors"] = "颜色"
L["Column Growth"] = "列增长"
L["Column Spacing"] = "列间距"
L["Columns"] = "列"
L["Columns Grow From"] = "列增长方向"
L["Combat"] = "战斗"
L["Combat Color"] = "战斗颜色"
--[[Translation missing --]]
--[[ L["Combat Icon"] = "Combat Icon"--]] 
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "战斗限制: 所有分组不会更新战斗中加入的新玩家"
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "战斗限制: 你的队伍不会更新战斗中加入的新玩家"
L["Combat Mode"] = "战斗生效模式"
L["Combat Only"] = "仅战斗中"
--[[Translation missing --]]
--[[ L["Compact"] = "Compact"--]] 
L["Compatible (%d)"] = "导入兼容项 (%d)"
L["Compatible Bindings"] = "兼容的绑定"
L["Compatible Only"] = "仅导入兼容项"
L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "启用或禁用小队或团队框体。禁用时不会创建它们，并且性能开销为零。需要重新加载UI才能生效。"
L["Confirm"] = "确认"
L["Console"] = "控制台"
L["Container"] = "容器"
L["Contains"] = "包含"
L["Contains: matches any character whose name contains this text."] = "包含：匹配名称中包含此文本的任何角色。"
--[[Translation missing --]]
--[[ L["Content"] = "Content"--]] 
L["Content type filters configured in Party tab."] = "内容类型过滤器在小队标签中配置"
L["Content Types"] = "内容类型"
L["Content:"] = "内容："
L["Controls Blizzard's debuff filtering (affects our display too)."] = "控制暴雪的减益过滤 (也影响我们的显示)"
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "控制在使用直接光环模式时多个防御图标的排列方式。"
L["Copied %d settings from %s to %s."] = "已将 %d 项设置从 %s 复制到 %s。"
L["Copied settings from %s to %s."] = "已将设置从 %s 复制到 %s。"
L["Copies these settings from %s to %s."] = "将本栏目下的设置从 %s 复制到 %s。"
L["Copy"] = "复制"
L["Copy %s Settings"] = "复制%s设置"
L["Copy %s settings to %s?"] = "确定要将 %s 设定复制到 %s 吗？"
L["Copy all settings between Party and Raid modes."] = "在小队和团队模式之间复制所有设置"
L["COPY APPEARANCE FROM"] = "复制外观来源"
L["Copy Layout"] = "复制布局"
L["Copy Settings"] = "复制设置"
L["Copy Settings to %s"] = "复制设置到 %s"
L["Copy the string below to share this wizard:"] = "复制下方配置字符串进行分享:"
L["Copy this string to share your profile:"] = "复制此字符串以分享你的配置："
L["Copy To"] = "复制到"
L["Copy to Clipboard"] = "复制到剪贴板"
L["Copy to Party"] = "复制到小队"
L["Copy to Raid"] = "复制到团队"
--[[Translation missing --]]
--[[ L["Corner Length"] = "Corner Length"--]] 
L["Corners Only"] = "仅边角"
--[[Translation missing --]]
--[[ L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Covers both normal debuffs and boss debuffs (private auras). Limited customisation."--]] 
L["Create"] = "创建"
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "创建并管理设置向导，引导用户配置插件设置。向导可通过导入/导出字符串与他人共享。"
L["Create Custom Macro"] = "创建自定义宏"
L["Create Empty"] = "创建空配置"
L["Create Layout"] = "创建布局"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "在不同游戏内容、不同玩家人数的情况下创建独立的布局。该布局仅存储与全局设置不同的设置——其他所有内容均自动继承。"
L["Create Macro"] = "创建宏"
L["Create New Profile"] = "创建新配置"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "创建独立框体组以固定特定玩家如坦克、治疗或关键团队成员，从队伍花名册拖动玩家添加"
L["Created new profile: %s"] = "已创建配置: %s"
L["Crisp Font Rendering (SDF)"] = "清晰字体渲染（有向距离场）"
L["Crowd Control"] = "群体控制"
L["Current / Max"] = "当前 / 最大"
L["Current Health"] = "当前生命值"
--[[Translation missing --]]
--[[ L["Current HP"] = "Current HP"--]] 
--[[Translation missing --]]
--[[ L["Current Power"] = "Current Power"--]] 
L["Current Profile"] = "当前配置"
L["CURRENT STATUS"] = "当前状态"
--[[Translation missing --]]
--[[ L["Currently can't track: %s"] = "Currently can't track: %s"--]] 
L["Currently: Percent. Click for Seconds."] = "当前：百分比。点击切换为秒。"
L["Currently: Seconds. Click for Percent."] = "当前：秒。点击切换为百分比。"
L["Curse"] = "诅咒"
L["Cursor"] = "光标"
L["Custom"] = "自定义"
L["Custom Border"] = "自定义边框"
L["Custom buff and frame effect indicators"] = "自定义增益和框体效果指示器"
L["Custom Color"] = "自定义颜色"
L["Custom Dead Background"] = "自定义死亡背景"
L["Custom Dispel Colors"] = "自定义驱散颜色"
L["Custom Health Color"] = "自定义生命值颜色"
L["Custom Macro"] = "自定义宏"
L["Custom Sound Path"] = "自定义声音路径"
L["Custom Spell ID"] = "自定义法术 ID"
--[[Translation missing --]]
--[[ L["Custom Static Text"] = "Custom Static Text"--]] 
L["Customise"] = "自定义"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "自定义 DandersFrames 中使用的职业颜色，更改应用于生命条、名字文本、边框和所有其他职业着色元素"
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "按能量类型自定义资源条颜色，在小队和团队框体间共享"
L["Cut"] = "剪切"
L["Cycle Next CC Profile"] = "切换到下一个点击施法配置"
L["Cycle Next Profile"] = "切换到下一个配置"
L["Damage"] = "伤害"
L["Damager"] = "伤害输出者"
L["DandersFrames Auto-Profile Overrides:"] = "DandersFrames 自动配置覆盖："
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
L["Darken Amount"] = "变暗程度"
L["Darken Behind Gradient"] = "渐变后方变暗"
L["Darken Effect"] = "变暗效果"
L["Dashed Border"] = "虚线边框"
L["Dead"] = "死亡"
L["Dead / Offline / Ghost"] = "死亡 / 离线 / 灵魂"
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "已死亡 + 战斗中：施放战复（复生等技能）"
L["Dead + Out of combat: Cast Mass Res or normal Res"] = "已死亡 + 战斗外：施放群体复活或单体复活"
L["Dead Background Color"] = "死亡背景颜色"
L["Dead/Offline Fading"] = "死亡/离线淡出"
L["Death Knight"] = "死亡骑士"
--[[Translation missing --]]
--[[ L["Debuff Bar"] = "Debuff Bar"--]] 
L["DEBUFF BLACKLIST"] = "减益黑名单"
L["Debuff Filters"] = "减益过滤器"
L["Debuff Icon"] = "减益图标"
L["Debuff Icons"] = "减益图标"
L["Debuff Icons Click-Through"] = "减益图标点击穿透"
L["Debuff Tooltips"] = "减益鼠标提示"
L["Debuffs"] = "减益"
L["Debuffs relevant during combat in a raid context."] = "团队场景下战斗中相关的减益效果。"
L["Debuffs relevant in a raid context."] = "团队场景下相关的减益效果。"
--[[Translation missing --]]
--[[ L["Debuffs your current character can dispel."] = "Debuffs your current character can dispel."--]] 
--[[Translation missing --]]
--[[ L["Debuffs:"] = "Debuffs:"--]] 
L["Debug"] = "调试"
L["Debug Console"] = "调试控制台"
L["Debug Log Export (Filtered)"] = "调试日志导出（已过滤）"
L["Debug logging %s"] = "调试日志记录 %s"
L["Debug mode %s"] = "调试模式 %s"
L["Debug Mode (print to chat)"] = "调试模式 (输出到聊天)"
--[[Translation missing --]]
--[[ L["Decimal Places"] = "Decimal Places"--]] 
L["Deduplication"] = "去重"
--[[Translation missing --]]
--[[ L["Default"] = "Default"--]] 
L["Default (Slot Order)"] = "预设（位置顺序）"
L["Default Frame Level"] = "默认框体层级"
L["Default Frame Strata"] = "默认框架层级"
L["Default Icon Size"] = "默认图标大小"
L["Default Scale"] = "默认缩放"
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "来自其他玩家的防御性增益，例如 痛苦压制 或 神圣牺牲。"
L["Defensive Icon"] = "防御图标"
L["Defensive Icon Alpha"] = "防御图标透明度"
L["Defensive Icon Click-Through"] = "防御图标点击穿透"
L["Defensive Icon Tooltips"] = "防御图标鼠标提示"
L["Defensives"] = "减伤"
L["Del"] = "删除"
L["Delete"] = "删除"
L["Delete Current Profile"] = "删除当前配置"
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
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = "删除宏 \"%s\"？任何使用该宏的点击施法绑定将会被移除。"
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = "删除宏 \"%s\"？任何使用该宏的点击施法绑定将会被移除。"
--[[Translation missing --]]
--[[ L["Delete preset \"%s\"? Anything using it reverts to Default."] = "Delete preset \"%s\"? Anything using it reverts to Default."--]] 
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = "删除配置 '%s'？此操作不可撤销。"
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = "删除配置 '%s'？此操作不可撤销。"
L["Delete Step"] = "删除步骤"
--[[Translation missing --]]
--[[ L["Delete Text Element"] = "Delete Text Element"--]] 
--[[Translation missing --]]
--[[ L["Delete this text element?"] = "Delete this text element?"--]] 
L["Deleted profile: %s"] = "已删除配置: %s"
L["Demon Hunter"] = "恶魔猎手"
L["Desaturate When Missing"] = "缺失时去饱和"
L["Description"] = "描述"
L["Description (optional)"] = "描述（可选）"
--[[Translation missing --]]
--[[ L["Detailed"] = "Detailed"--]] 
--[[Translation missing --]]
--[[ L["DF Dash"] = "DF Dash"--]] 
--[[Translation missing --]]
--[[ L["DF Pulsate"] = "DF Pulsate"--]] 
L["Dialog"] = "对话框"
L["Direct API"] = "直接 API（Direct API）"
L["Direction"] = "方向"
--[[Translation missing --]]
--[[ L["Disable"] = "Disable"--]] 
L["Disable (set to false)"] = "禁用（设为 false）"
L["Disable Blizzard Party Frames"] = "禁用暴雪小队框体"
L["Disable Blizzard Raid Frames"] = "禁用暴雪团队框体"
L["Disable Buffs"] = "禁用增益"
L["Disable in Combat"] = "战斗中禁用"
L["Disable in PvP"] = "PvP时禁用"
L["Disable Only While Flying"] = "仅在飞行时禁用"
L["Disable only while flying"] = "仅在飞行时禁用"
L["Disable Overlay"] = "禁用叠加层"
--[[Translation missing --]]
--[[ L["Disable Test Mode"] = "Disable Test Mode"--]] 
L["Disable While Mounted"] = "骑乘时禁用"
L["Disable while mounted/flying"] = "骑乘/飞行时禁用"
L["Disabled"] = "已禁用"
L["disabled"] = "已禁用"
--[[Translation missing --]]
--[[ L["Disabled — WoW API Change"] = "Disabled — WoW API Change"--]] 
--[[Translation missing --]]
--[[ L["Discovered"] = "Discovered"--]] 
L["Disease"] = "疾病"
L["Dispel Detection"] = "驱散侦测"
L["Dispel Overlay"] = "驱散覆盖层"
L["Dispel Overlay Alpha"] = "驱散覆盖层透明度"
--[[Translation missing --]]
--[[ L["Dispel Overlays"] = "Dispel Overlays"--]] 
L["Dispel Type Colors"] = "驱散类型颜色"
L["Dispel Type Icon"] = "驱散类型图标"
L["Dispellable By Me"] = "我可驱散的"
--[[Translation missing --]]
--[[ L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."--]] 
L["Display"] = "显示"
L["Display labels above or beside each raid group."] = "在每个团队分组上方或旁边显示标签"
L["Display Mode"] = "显示模式"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "在玩家框体上以彩色资源点显示职业特有资源 (神圣能量、真气、连击点、灵魂碎片、奥术充能、精华)"
--[[Translation missing --]]
--[[ L["DND"] = "DND"--]] 
L["Done"] = "完成"
L["Don't show this warning again"] = "不再显示此警告"
L["Down"] = "下"
L["DPS"] = "DPS"
L["Drag"] = "拖拽"
L["Drag to reorder groups. Top = first."] = "拖动重新排序分组，顶部 = 第一"
L["Drag to reorder. Top = first."] = "拖动重新排序，顶部 = 第一"
--[[Translation missing --]]
--[[ L["Draw above frame border"] = "Draw above frame border"--]] 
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
L["Duration Color"] = "持续时间颜色"
L["Duration Font"] = "持续时间字体"
L["Duration in seconds for the Pull Timer quick action."] = "拉怪倒计时快捷操作的持续时间（秒）。"
L["Duration Offset X"] = "持续时间 X 偏移"
L["Duration Offset Y"] = "持续时间 Y 偏移"
L["Duration Outline"] = "持续时间描边"
L["Duration Position"] = "持续时间位置"
L["Duration Scale"] = "持续时间缩放"
L["Duration Text"] = "持续时间文本"
L["Duration Text Color"] = "持续时间文字颜色"
L["Echo to Chat"] = "输出到聊天"
L["Edge Glow (All Sides)"] = "边缘发光 (四周)"
L["Edit"] = "编辑"
L["Edit Binding"] = "编辑绑定"
L["Edit Copy"] = "编辑副本"
L["Edit Layout Range"] = "编辑布局范围"
L["Edit Macro"] = "编辑宏"
L["Edit Settings"] = "编辑设置"
L["Edit Steps"] = "编辑步"
L["Editing"] = "编辑中"
L["Editing:"] = "编辑中:"
L["Editing: %s"] = "编辑中: %s"
L["Effects"] = "视听效果"
--[[Translation missing --]]
--[[ L["Ellipsis"] = "Ellipsis"--]] 
L["Ellipsis (...)"] = "省略号 (...)"
L["Enable"] = "启用"
L["Enable (set to true)"] = "启用（设为 true）"
L["Enable AFK Icon"] = "启用暂离图标"
--[[Translation missing --]]
--[[ L["Enable Alert When Expiring"] = "Enable Alert When Expiring"--]] 
L["Enable Aura Designer"] = "启用光环设计器"
L["Enable BG Carrier Icon"] = "启用战场搬运者图标"
L["Enable Binding Tooltips"] = "启用按键绑定鼠标提示"
L["Enable Boss Debuffs"] = "启用首领减益"
L["Enable Buff Tooltips"] = "启用增益鼠标提示"
L["Enable Buffs"] = "启用增益"
L["Enable Class Power Pips"] = "启用职业资源点"
--[[Translation missing --]]
--[[ L["Enable Combat Icon"] = "Enable Combat Icon"--]] 
L["Enable Custom Sorting"] = "启用自定义排序"
L["Enable Dead Fade"] = "启用死亡淡出"
L["Enable Debuff Tooltips"] = "启用减益鼠标提示"
L["Enable Debug Logging"] = "启用调试日志"
L["Enable Defensive Icon"] = "启用防御图标"
L["Enable Defensive Icon Tooltips"] = "启用防御图标鼠标提示"
L["Enable Dispel Overlay"] = "启用驱散覆盖层"
L["Enable Element-Specific Alpha"] = "启用元素特定透明度"
--[[Translation missing --]]
--[[ L["Enable Expiring"] = "Enable Expiring"--]] 
L["Enable Expiring Indicators"] = "启用即将过期指示器"
L["Enable Frame Border Overlay"] = "启用框体边框叠加层"
L["Enable Frame Tooltips"] = "启用框体鼠标提示"
L["Enable Group Labels"] = "启用分组标签"
L["Enable Heal Prediction"] = "启用治疗预测"
L["Enable Health Threshold Fade"] = "启用生命阈值淡出"
L["Enable Leader Icon"] = "启用队长图标"
L["Enable Missing Buff Icon"] = "启用缺失增益图标"
--[[Translation missing --]]
--[[ L["Enable Missing Trigger"] = "Enable Missing Trigger"--]] 
L["Enable Nicknames"] = "启用昵称"
L["Enable Offscreen Nameplates"] = "启用屏幕外姓名板"
L["Enable Overlay"] = "启用叠加层"
L["Enable Party Frames"] = "启用小队框体"
L["Enable Permanent Mover"] = "启用常驻移动器"
L["Enable Personal Targeted Spells"] = "启用个人目标法术"
L["Enable Pet Frames"] = "启用宠物框体"
L["Enable Phased Icon"] = "启用跨位面图标"
L["Enable Raid Auto-Switching Layouts"] = "启用团队模式自动切换布局"
L["Enable Raid Frames"] = "启用团队框体"
L["Enable Raid Role Icon"] = "启用团队角色图标"
L["Enable Raid Target Icon"] = "启用团队标记图标"
L["Enable Ready Check Icon"] = "启用就位确认图标"
L["Enable Resource Bar"] = "启用资源条"
L["Enable Resurrection Icon"] = "启用复活图标"
L["Enable Resurrection Icon Tooltips"] = "启用复活图标鼠标提示"
L["Enable Sound Alert"] = "启用声音警告"
L["Enable Spec Auto-Switch"] = "启用专精自动切换"
L["Enable Status Text"] = "启用状态文本"
L["Enable Summon Icon"] = "启用召唤图标"
--[[Translation missing --]]
--[[ L["Enable Target Marker Icon"] = "Enable Target Marker Icon"--]] 
L["Enable Targeted Spells"] = "启用目标法术"
--[[Translation missing --]]
--[[ L["Enable Test Mode"] = "Enable Test Mode"--]] 
L["Enable Text Designer"] = "启用文本设计器"
L["Enable the checkbox above to use"] = "勾选上方复选框以使用"
L["Enable Vehicle Icon"] = "启用载具图标"
L["enabled"] = "启用"
L["Enabled"] = "启用"
--[[Translation missing --]]
--[[ L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "Enabled filters are combined â buffs matching any selected filter will be shown."--]] 
--[[Translation missing --]]
--[[ L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "Enabled filters are combined â debuffs matching any selected filter will be shown."--]] 
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[启用: 玩家按团队分组 (1-8) 组织。
禁用: 所有玩家在一个平铺网格中。]=]
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[启用: 玩家按团队分组 (1-8) 组织。
禁用: 所有玩家在一个平铺网格中。]=]
--[[Translation missing --]]
--[[ L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=]--]] 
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
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "输入任意法术 ID 进行距离检查，按回车应用，留空使用下拉选择"
L["Enter name for copy of '%s':"] = "请输入 '%s' 的副本名称："
L["Enter new name for '%s':"] = "请输入 '%s' 的新名称："
L["Enter new profile name:"] = "请输入新的配置名称："
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "输入 WoW 材质路径 (文件扩展名会自动去除)，留空则使用 DF 图标作为备选"
L["Errors Only"] = "仅错误"
L["Evoker"] = "唤魔师"
L["Exact name"] = "精确名称"
L["Exact: matches only this character. Add a realm as Name-Realm."] = "精确名称：对角色进行完整匹配。添加其所在服务器形如 名称-服务器。"
--[[Translation missing --]]
--[[ L["Exclude Self"] = "Exclude Self"--]] 
L["Exit Editing"] = "退出编辑"
L["Expand sections to toggle features. Click label text to jump to its settings page."] = "展开选项卡可切换功能。点击标签文字可跳转至对应的设置页面。"
L["Expire Alert"] = "过期警告"
L["Expiring"] = "过期提醒"
L["Expiring Alpha"] = "即将到期透明度"
L["Expiring Alpha Override"] = "即将到期透明度覆写"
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
L["Expiring Color"] = "过期颜色"
L["Expiring Color Override"] = "过期时进行着色覆盖"
--[[Translation missing --]]
--[[ L["Expiring Effects"] = "Expiring Effects"--]] 
--[[Translation missing --]]
--[[ L["Expiring Fill Color"] = "Expiring Fill Color"--]] 
L["Expiring Indicator"] = "即将过期指示器"
L["Expiring indicator tracks the trigger with the least time remaining."] = "过期指示器追踪剩余时间最少的触发器。"
L["Expiring indicator tracks the trigger with the most time remaining."] = "过期指示器追踪剩余时间最多的触发器。"
L["Expiring Threshold (%)"] = "过期阈值 (%)"
L["Expiring Threshold (seconds)"] = "过期阈值 (秒)"
L["Export"] = "导出"
L["Export failed. Please try again or check for errors."] = "导出失败。请重试或检查错误。"
L["Export Settings"] = "导出设置"
L["Export Wizard"] = "导出向导"
L["External"] = "外部"
L["External Defensives"] = "外部防御技能"
--[[Translation missing --]]
--[[ L["Faction"] = "Faction"--]] 
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "当单位生命值高于设定阈值时淡出框体或元素 (例如 100% 或 80%)"
--[[Translation missing --]]
--[[ L["Fade Out Duration"] = "Fade Out Duration"--]] 
L["Fading"] = "淡出"
--[[Translation missing --]]
--[[ L["Favourite"] = "Favourite"--]] 
L["FD"] = "假死"
L["Fill Color"] = "填充颜色"
L["Fill Direction"] = "填充方向"
L["Fill Pulsate"] = "填充脉动"
L["Finish"] = "完成"
L["First question"] = "第一个问题"
L["First Unit"] = "第一个单位"
L["Fixed at 20 players (Mythic)"] = "固定为 20 名玩家（史诗难度）"
--[[Translation missing --]]
--[[ L["Flash"] = "Flash"--]] 
L["Flat Grid Settings"] = "平铺网格设置"
L["Floating Bar"] = "浮动条"
L["Floating Bar Anchor"] = "浮动条锚点"
L["Floating Bar Position"] = "浮动条位置"
L["Focus"] = "集中值"
L["Font"] = "字体"
L["Font Outline"] = "字体描边"
L["Font Settings"] = "字体设置"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "以文本显示的图标的字体设置 (召唤、复活、暂离等)"
L["Font Size"] = "字体大小"
L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "设置面板所使用的字体。不影响游戏内的框体文本——相关文本请使用生命值文本、姓名文本和状态文本页面。"
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "用于需要 @cursor、@mouseover 等的物品/宏，会占用按键绑定并阻止动作条使用"
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "适用于姓名板和世界单位。%s不适用于动作条绑定。%s"
--[[Translation missing --]]
--[[ L["Format"] = "Format"--]] 
L["Frame"] = "框体"
L["Frame Alpha"] = "框体透明度"
L["Frame Alpha (Above Threshold)"] = "框体透明度 (高于阈值)"
L["Frame Alpha (Out of Range)"] = "框体透明度 (超出距离)"
L["Frame Border Overlay"] = "框体边框叠加层"
L["Frame Count"] = "框体数量"
L["Frame Display"] = "框体显示"
L["Frame Growth"] = "框体增长"
L["Frame Height"] = "框体高度"
L["Frame Level"] = "框体层级"
L["Frame Level Offset"] = "框体层级偏移"
L["Frame Modes"] = "框体模式"
L["Frame opacity when health is above the threshold."] = "生命值高于阈值时的框体透明度"
L["Frame Padding"] = "框体内边距"
L["FRAME PREVIEW"] = "框体预览"
L["Frame Scale"] = "框体缩放"
L["Frame Size"] = "框体大小"
L["Frame Spacing"] = "框体间距"
L["Frame Strata"] = "框体层级"
--[[Translation missing --]]
--[[ L["Frame Style"] = "Frame Style"--]] 
L["Frame Tooltips"] = "框体鼠标提示"
--[[Translation missing --]]
--[[ L["Frame Type"] = "Frame Type"--]] 
L["Frame Width"] = "框体宽度"
L["FRAME-LEVEL EFFECTS"] = "框体层级效果"
--[[Translation missing --]]
--[[ L["Frames & Layout"] = "Frames & Layout"--]] 
L["Frames centered on screen."] = "框体已在屏幕上居中。"
L["Frames Grow From"] = "框体增长方向"
L["Frames locked."] = "框体已锁定。"
L["Frames unlocked. Drag to move, right-click to lock."] = "框体已解锁。拖动可移动，右键锁定。"
L["Frames: %s"] = "框体：%s"
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[检测到 FrameSort 插件。启用以允许 FrameSort 控制框架排序。

%s实验功能：%s 此功能为新增功能，在某些情况下可能无法完美运行。请反馈任何问题。]=]
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[检测到 FrameSort 插件。启用以允许 FrameSort 控制框架排序。

%s实验功能：%s 此功能为新增功能，在某些情况下可能无法完美运行。请反馈任何问题。]=]
L["FrameSort Integration"] = "FrameSort 集成"
--[[Translation missing --]]
--[[ L["Friendly Boss NPCs"] = "Friendly Boss NPCs"--]] 
L["Friendly Only"] = "仅友方目标"
L["Friends"] = "好友"
--[[Translation missing --]]
--[[ L["Full"] = "Full"--]] 
--[[Translation missing --]]
--[[ L["Full customisation. Does not cover boss debuffs (private auras)."] = "Full customisation. Does not cover boss debuffs (private auras)."--]] 
L["Full Frame"] = "整个框体"
L["Fully Combat Safe: Frames will update normally during combat."] = "完全战斗安全: 框体在战斗中正常更新"
L["Fury"] = "恶魔之怒"
L["G1"] = "G1"
--[[Translation missing --]]
--[[ L["Gaining Aggro Text"] = "Gaining Aggro Text"--]] 
L["Game Default"] = "游戏默认"
L["Gap Between Pips"] = "资源点间距"
L["General"] = "常规"
L["General Import"] = "常规导入"
L["Generate Export String"] = "生成配置字符串"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "拥有独立的边框叠加层，多个自定义边框可同时显示。"
L["Ghost"] = "灵魂"
L["Global"] = "全局"
--[[Translation missing --]]
--[[ L["Global Defaults"] = "Global Defaults"--]] 
L["Global Font Settings"] = "全局字体设置"
L["Global Fonts"] = "全局字体"
L["Global Keybind:"] = "全局按键绑定:"
L["Glow"] = "发光"
L["Glow (ADD)"] = "发光 (ADD)"
L["Glow Alpha"] = "发光透明度"
L["Glow Color"] = "发光颜色"
L["Glow Style"] = "发光样式"
L["Go Back"] = "返回"
L["Goes to: %s"] = "跳转至: %s"
L["Gradient"] = "渐变"
L["Gradient Color Alpha"] = "渐变颜色透明度"
--[[Translation missing --]]
--[[ L["Gradient Direction"] = "Gradient Direction"--]] 
--[[Translation missing --]]
--[[ L["Gradient End Colour"] = "Gradient End Colour"--]] 
L["Gradient Intensity"] = "渐变强度"
L["Gradient Opacity"] = "渐变不透明度"
L["Gradient Position"] = "渐变位置"
L["Gradient Size"] = "渐变大小"
--[[Translation missing --]]
--[[ L["Gradient Start Colour"] = "Gradient Start Colour"--]] 
L["Grid"] = "网格"
--[[Translation missing --]]
--[[ L["Grid Alignment"] = "Grid Alignment"--]] 
L["Grid Layout"] = "网格布局"
--[[Translation missing --]]
--[[ L["Grid Size"] = "Grid Size"--]] 
L["Group"] = "分组"
L["Group 1"] = "分组 1"
--[[Translation missing --]]
--[[ L["Group Alignment"] = "Group Alignment"--]] 
L["Group Display Order"] = "分组显示顺序"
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
--[[Translation missing --]]
--[[ L["Group Number"] = "Group Number"--]] 
L["Group Position"] = "分组位置"
L["Group Roster"] = "队伍名单"
L["Group Settings"] = "分组设置"
L["Group Spacing"] = "分组间距"
L["Group Visibility"] = "分组可见性"
L["Group X Offset"] = "分组 X 偏移"
L["Group Y Offset"] = "分组 Y 偏移"
L["Groups Grow From"] = "分组增长方向"
L["Groups Per Column"] = "每列分组数"
L["Groups Per Row"] = "每行队伍数"
L["Growth"] = "增长"
L["GROWTH"] = "增长方向"
L["Growth Direction"] = "增长方向"
L["GUI reset to default size, scale, and position."] = "界面已重置为默认大小、缩放和位置。"
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "引导式设置，用于配置在框体上显示哪些增益和减益效果。"
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "引导式设置，用于配置高亮首领减益效果的框体边框叠加层。"
L["Guild"] = "公会"
L["Handle Color"] = "控件颜色"
L["Handle Height"] = "控件高度"
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "只有将鼠标悬停在控件位置时可见，且拥有平滑的淡入淡出效果。"
L["Handle Position"] = "控件位置"
L["Handle Width"] = "控件宽度"
--[[Translation missing --]]
--[[ L["Has Aggro Text"] = "Has Aggro Text"--]] 
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = "同时启用多个点击施法插件可能会导致冲突和发生异常行为。%s请自行承担风险！%s"
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = "同时启用多个点击施法插件可能会导致冲突和发生异常行为。%s请自行承担风险！%s"
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = "遇到增益或减益效果的问题？运行向导以获取帮助。"
L["Heal Absorb"] = "治疗吸收"
--[[Translation missing --]]
--[[ L["Heal Absorb Amount"] = "Heal Absorb Amount"--]] 
L["Heal Prediction"] = "治疗预测"
L["Heal Prediction Color"] = "治疗预测颜色"
L["Healer"] = "治疗"
L["Healers"] = "治疗"
L["Health"] = "生命"
L["Health Bar"] = "生命条"
L["Health Bar Alpha"] = "生命条透明度"
L["Health Bar Color"] = "生命条颜色"
L["Health Bar Texture"] = "生命条材质"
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
L["Here's what we'll set up:"] = "这将会进行设置："
L["Hidden"] = "隐藏"
L["Hide % Symbol"] = "隐藏百分比符号"
L["Hide Above (seconds)"] = "隐藏阈值 (秒)"
L["Hide Above Threshold"] = "剩余时间大于阈值时隐藏"
L["Hide Auras"] = "隐藏光环"
L["Hide Blizzard Party Frames"] = "隐藏暴雪小队框体"
L["Hide Blizzard Player Frame"] = "隐藏暴雪玩家框体"
L["Hide Blizzard Raid Frames"] = "隐藏暴雪团队框体"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "如果增益效果已在“减伤条”或“光环设计器”中显示，则从增益条中隐藏。"
--[[Translation missing --]]
--[[ L["Hide Casts Targeting You"] = "Hide Casts Targeting You"--]] 
L["Hide Cooldown Swipe"] = "隐藏冷却旋转"
--[[Translation missing --]]
--[[ L["Hide Drag Overlay"] = "Hide Drag Overlay"--]] 
L["Hide duplicate buffs"] = "隐藏重复的增益"
L["Hide Duration Above Threshold"] = "超过阈值时隐藏持续时间"
--[[Translation missing --]]
--[[ L["Hide from Main Frames"] = "Hide from Main Frames"--]] 
--[[Translation missing --]]
--[[ L["Hide from Main Frames Tooltip"] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."--]] 
L["Hide Icon (Text Only)"] = "隐藏图标（只显示文字）"
L["Hide in Combat"] = "战斗中隐藏"
--[[Translation missing --]]
--[[ L["Hide items when 0"] = "Hide items when 0"--]] 
--[[Translation missing --]]
--[[ L["Hide Legacy Text"] = "Hide Legacy Text"--]] 
--[[Translation missing --]]
--[[ L["Hide Mover"] = "Hide Mover"--]] 
--[[Translation missing --]]
--[[ L["Hide Out-of-Combat Casts"] = "Hide Out-of-Combat Casts"--]] 
L["Hide raid buffs from buff bar"] = "从增益栏隐藏团队增益"
L["Hide Self from Party Frames"] = "从小队框体中隐藏自己"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "在框体中隐藏特定的增益效果和减益效果。点击一个法术可加入至黑名单。被列入黑名单的光环将不会出现在增益效果条或光环设计器的指示器中。"
--[[Translation missing --]]
--[[ L["Hide Status Icons"] = "Hide Status Icons"--]] 
--[[Translation missing --]]
--[[ L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."--]] 
L["Hide Tooltip on Mouseover"] = "鼠标悬停时隐藏提示"
--[[Translation missing --]]
--[[ L["Hide when 0"] = "Hide when 0"--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard party frames so they consume no performance."--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."--]] 
L["Hides Blizzard frames but keeps them active for aura filtering."] = "隐藏暴雪框体但保持其活跃以进行光环过滤"
L["Hides the default Blizzard player portrait and health bar."] = "隐藏默认的暴雪玩家头像和生命条"
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "战斗中隐藏控件。若禁用，控件会变色以表示已锁定。"
L["High"] = "高"
L["High Health (100%)"] = "满血 (100%)"
L["High Threat (Yellow)"] = "高仇恨 (黄色)"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "数值越高，条渲染在更多元素之上，框体边框在层级 10"
L["Highest Threat (Orange)"] = "最高仇恨 (橙色)"
L["Highlight"] = "高亮"
L["Highlight Color"] = "高亮颜色"
L["Highlight Dispellable"] = "高亮可驱散"
L["Highlight for User"] = "为用户高亮"
L["Highlight for user to configure"] = "高亮以供用户配置"
L["Highlight Important Spells"] = "高亮重要法术"
L["Highlight Settings"] = "高亮设置"
L["Highlight Settings (comma-separated dbKeys)"] = "高亮设置（以逗号分隔的 dbKeys）"
L["Highlight Style"] = "高亮样式"
--[[Translation missing --]]
--[[ L["Highlight the bar when the enemy is casting at you."] = "Highlight the bar when the enemy is casting at you."--]] 
L["Highlighted Units"] = "高亮单位"
L["Highlights"] = "高亮"
L["Highlights: %s"] = "高亮: %s"
--[[Translation missing --]]
--[[ L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."--]] 
L["Horizontal"] = "水平"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "水平锚点从左到右排列资源点，左/右锚点沿框体侧面垂直堆叠资源点"
L["Horizontal Spacing"] = "水平间距"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "水平: 玩家垂直堆叠，分组从左到右增长"
L["Hostile Only"] = "仅敌方目标"
L["Hover Highlight"] = "悬停高亮"
L["Hover Settings"] = "悬停设置"
L["How it works"] = "工作原理"
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "检查距离的频率 (秒)。越低=响应越快但 CPU 占用越高。默认: 0.5秒"
L["How would you like to configure the filters?"] = "你希望如何配置过滤器？"
L["HP"] = "生命值"
--[[Translation missing --]]
--[[ L["HP Deficit"] = "HP Deficit"--]] 
--[[Translation missing --]]
--[[ L["HP Percent"] = "HP Percent"--]] 
L["Hunter"] = "猎人"
L["Hybrid"] = "混合"
L["Hybrid Mode"] = "混合模式"
L["I understand, enable it"] = "我了解了，确定启用"
L["I, II, III..."] = "I, II, III..."
L["Icon"] = "图标"
--[[Translation missing --]]
--[[ L["Icon Effects"] = "Icon Effects"--]] 
L["Icon Height"] = "图标高度"
L["Icon Offset X"] = "图标偏移 X"
L["Icon Offset Y"] = "图标偏移 Y"
L["Icon Opacity"] = "图标不透明度"
L["Icon Position"] = "图标位置"
L["Icon Ratio"] = "图标比例"
L["Icon Size"] = "图标大小"
L["Icon size, scale & border"] = "图标大小、缩放与边框"
L["Icon Spacing"] = "图示间距"
L["Icon Style"] = "图标样式"
--[[Translation missing --]]
--[[ L["Icon Text Settings"] = "Icon Text Settings"--]] 
L["Icon Width"] = "图标宽度"
L["Icons"] = "图标"
L["Icons Alpha"] = "图标透明度"
L["Icons Per Row"] = "每行图标数"
--[[Translation missing --]]
--[[ L["Identity & Roster"] = "Identity & Roster"--]] 
L["Ignore"] = "忽略"
L["Ignore Full Health Fade"] = "满血时忽略淡出"
L["Import"] = "导入"
L["Import All"] = "全部导入"
L["Import All (%d)"] = "全部导入 (%d)"
L["Import Buffs Tab Defaults"] = "导入增益选项卡默认值"
L["Import Click Casting Profile"] = "导入点击施法配置"
--[[Translation missing --]]
--[[ L["Import Current Text Settings"] = "Import Current Text Settings"--]] 
L["Import failed"] = "导入失败"
L["Import from Buffs Tab"] = "从增益选项卡导入"
L["Import Selected"] = "导入所选配置项"
L["Import Settings"] = "导入设置"
L["Import String"] = "导入字符串"
L["Import Wizard"] = "导入向导"
L["Import WoW Macros"] = "导入魔兽宏"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "导入你现有的增益面板设定作为所有光环的默认值。兼容的设定将自动应用。"
L["Import/Export"] = "导入/导出"
L["Important Spells"] = "重要法术"
L["Important Spells Only"] = "仅重要法术"
L["Imported Profile"] = "已导入的配置"
L["Imported!"] = "已导入！"
L["In Combat Only"] = "仅战斗中"
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "在直接模式下，每个单位会显示所有启用中的大型与外部减伤（不只一个）。可在「减伤图标」页面调整最大数量与布局。"
--[[Translation missing --]]
--[[ L["in Hybrid or Blizzard mode."] = "in Hybrid or Blizzard mode."--]] 
--[[Translation missing --]]
--[[ L["In Range Text"] = "In Range Text"--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal"] = "Incoming Heal"--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal From Me Only"] = "Incoming Heal From Me Only"--]] 
L["Incompatible Bindings"] = "不兼容的绑定"
L["Indicators"] = "指示器"
L["Indicators & Icons"] = "指示器 & 图标"
L["INFERRED TRACKING"] = "推断追踪"
L["Info (All)"] = "信息 (全部)"
L["Inherit (Frame)"] = "继承（框体）"
--[[Translation missing --]]
--[[ L["Inherit (Global)"] = "Inherit (Global)"--]] 
--[[Translation missing --]]
--[[ L["Inherited value: %s"] = "Inherited value: %s"--]] 
--[[Translation missing --]]
--[[ L["In-Range / OOR Text"] = "In-Range / OOR Text"--]] 
L["Insanity"] = "狂乱值"
L["Inset"] = "内缩"
L["Inside (Bottom)"] = "内部 (底部)"
L["Inside (Top)"] = "内部 (顶部)"
L["Instanced / PvP"] = "副本 / PvP"
L["Integration"] = "集成"
L["Integration (advanced):"] = "集成（高级）："
L["Integrations"] = "集成"
L["Interrupt Settings"] = "打断设置"
--[[Translation missing --]]
--[[ L["Interrupt Text"] = "Interrupt Text"--]] 
--[[Translation missing --]]
--[[ L["Interrupted Flash Duration"] = "Interrupted Flash Duration"--]] 
L["Interrupted Visual"] = "打断视觉效果"
--[[Translation missing --]]
--[[ L["Interruptible Color"] = "Interruptible Color"--]] 
--[[Translation missing --]]
--[[ L["Interruptible First"] = "Interruptible First"--]] 
L["is secret-tracked"] = "被秘密追踪"
--[[Translation missing --]]
--[[ L["item"] = "item"--]] 
--[[Translation missing --]]
--[[ L["items"] = "items"--]] 
L["Items"] = "物品"
L["Join a raid group (2-5 players works best)"] = "加入一个团队（2-5 名玩家效果最佳）"
--[[Translation missing --]]
--[[ L["Just Reload"] = "Just Reload"--]] 
L["Keep Buffs"] = "保留增益"
L["Keep when offline/left"] = "离线/离队时保留"
--[[Translation missing --]]
--[[ L["Keep when offline/left Tooltip"] = "Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."--]] 
--[[Translation missing --]]
--[[ L["Label (optional)"] = "Label (optional)"--]] 
L["Label Color"] = "标签颜色"
L["Label Format"] = "标签格式"
L["Label Name"] = "标签名称"
L["Label Position"] = "标签位置"
L["Label:"] = "标签："
L["Language"] = "语言"
L["Last Unit"] = "最后一个单位"
--[[Translation missing --]]
--[[ L["Later"] = "Later"--]] 
L["Layout"] = "布局"
L["Layout (Direct Mode)"] = "布局 (直接模式)"
L["Layout Direction"] = "布局方向"
L["Layout Group"] = "布局组"
L["Layout Groups"] = "布局组"
L["Layout Mode"] = "布局模式"
L["Layout Name"] = "布局名称"
L["Layout:"] = "布局："
L["Leader Icon"] = "队长图标"
L["Left"] = "左"
L["Left Click"] = "左键单击"
L["Left Edge"] = "左侧边缘"
L["Left of Health Bar"] = "生命条左侧"
L["Left of Owner"] = "主人左侧"
L["Left of Party"] = "小队左侧"
L["Left of Raid"] = "团队左侧"
L["Left to Right"] = "从左到右"
L["Left-click to add/edit binding"] = "左键单击以添加/修改绑定"
L["Left-click: Bind"] = "左键单击：绑定"
L["Let Masque Control Aura Borders"] = "让 Masque 控制光环边框"
L["Let me configure it myself"] = "让我自己进行配置"
--[[Translation missing --]]
--[[ L["Level"] = "Level"--]] 
L["Limited Options"] = "选项受限"
L["Line"] = "线条"
L["Link: %s"] = "链接: %s"
L["Linked Settings"] = "已链接的设置"
L["List"] = "列表"
--[[Translation missing --]]
--[[ L["Live Log"] = "Live Log"--]] 
--[[Translation missing --]]
--[[ L["Live Testing"] = "Live Testing"--]] 
L["Loading..."] = "加载中..."
L["LOADOUT ASSIGNMENTS"] = "配装分配"
L["Loadout expects: %s"] = "配装方案要求: %s"
L["Lock"] = "锁定"
L["Lock Frames"] = "锁定框体"
L["Lock Position"] = "锁定位置"
--[[Translation missing --]]
--[[ L["Log entries: %d"] = "Log entries: %d"--]] 
L["Log Viewer"] = "日志查看器"
L["Logged Categories"] = "日志类别"
L["Loop Interval (sec)"] = "循环间隔（秒）"
L["Low"] = "低"
L["Low Health (0%)"] = "空血 (0%)"
L["Lunar Power"] = "星界能量"
L["Macro Options:"] = "宏选项："
L["Macro Text:"] = "宏文本:"
L["Macros"] = "宏"
L["Maelstrom"] = "漩涡值"
L["Mage"] = "法师"
L["Magic"] = "魔法"
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "主要减伤技能，比如圣盾术、寒冰屏障、树皮术。"
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "使图标可点击穿透以配合外部点击施法插件，DF 内置点击施法不需要"
L["Makes this binding work everywhere, consuming the keybind."] = "让此绑定全局生效，并占用该按键。"
L["Mana"] = "法力值"
L["Manage"] = "管理"
L["Manage Profiles"] = "管理配置"
L["Marching Ants"] = "虚线"
--[[Translation missing --]]
--[[ L["Mark nicknames"] = "Mark nicknames"--]] 
L["Mark of the Wild (Druid)"] = "野性印记 (德鲁伊)"
--[[Translation missing --]]
--[[ L["Marker style"] = "Marker style"--]] 
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[Masque 插件未安装。

Masque 允许你用自定义材质美化增益/减益图标。从 CurseForge 安装 Masque 以启用。]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[未安装 Masque 插件。
 
Masque 可让你使用自定义材质为增益/减益图标更换皮肤。请从 CurseForge 安装 Masque 以启用此功能。]=]
L["Masque Integration"] = "Masque 集成"
--[[Translation missing --]]
--[[ L["Master"] = "Master"--]] 
L["Match"] = "匹配规则"
L["Match Frame Height"] = "匹配框体高度"
L["Match Frame Width"] = "匹配框体宽度"
L["Match Health Bar Width/Height"] = "匹配生命条宽度/高度"
L["Match Owner Height"] = "匹配主人高度"
L["Match Owner Width"] = "匹配主人宽度"
L["Matched (not applied)"] = "已匹配（未应用）"
--[[Translation missing --]]
--[[ L["Max Bars"] = "Max Bars"--]] 
L["Max Buffs"] = "最大增益数"
L["Max Debuffs"] = "最大减益数"
L["Max Health"] = "最大生命值"
--[[Translation missing --]]
--[[ L["Max HP"] = "Max HP"--]] 
--[[Translation missing --]]
--[[ L["Max HP Reduction %"] = "Max HP Reduction %"--]] 
L["Max Icons"] = "最大图标数"
L["Max Length (0=off)"] = "最大长度 (0=关闭)"
L["Max Log Entries"] = "最大日志条目数"
L["Max Name Length"] = "最大名字长度"
L["Max Slots"] = "最大槽位数"
--[[Translation missing --]]
--[[ L["Max Text Width"] = "Max Text Width"--]] 
L["Medium"] = "中"
L["Medium Health (50%)"] = "半血 (50%)"
L["Melee DPS"] = "近战DPS"
--[[Translation missing --]]
--[[ L["Members"] = "Members"--]] 
L["MEMBERS"] = "成员"
L["Min Stacks to Show"] = "显示的最小层数"
--[[Translation missing --]]
--[[ L["Minimal"] = "Minimal"--]] 
L["Minimap"] = "小地图"
L["Minimum Log Level"] = "最低日志级别"
L["Missing Buff"] = "缺失增益"
L["Missing Buff Alpha"] = "缺失增益透明度"
L["Missing Buffs"] = "缺失增益"
L["Missing Health"] = "已损失的生命值"
L["Missing Health Alpha"] = "缺失生命值透明度"
L["Missing Health Color"] = "缺失生命值颜色"
L["Missing Health Only"] = "仅缺失生命值"
L["Missing Health Texture"] = "缺失生命值材质"
--[[Translation missing --]]
--[[ L["Missing Trigger"] = "Missing Trigger"--]] 
--[[Translation missing --]]
--[[ L["Mod"] = "Mod"--]] 
L["Mode"] = "模式"
L["Modified"] = "已修改"
L["Monk"] = "武僧"
L["Monochrome"] = "单色"
--[[Translation missing --]]
--[[ L["Monochrome Outline"] = "Monochrome Outline"--]] 
--[[Translation missing --]]
--[[ L["Monochrome Thick Outline"] = "Monochrome Thick Outline"--]] 
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "将发光移到另一侧 (无生命值侧而非满生命值侧)"
L["Multi Select"] = "多选"
--[[Translation missing --]]
--[[ L["Music"] = "Music"--]] 
--[[Translation missing --]]
--[[ L["My added"] = "My added"--]] 
L["My Group First"] = "我的分组优先"
--[[Translation missing --]]
--[[ L["My Heals"] = "My Heals"--]] 
--[[Translation missing --]]
--[[ L["My Heals Color"] = "My Heals Color"--]] 
L["My Wizards"] = "我的向导"
L["Mythic"] = "史诗难度"
L["Mythic has fixed range"] = "史诗难度距离固定"
L["Name"] = "名字"
L["Name Alpha"] = "名字透明度"
L["Name already exists"] = "名称已存在"
L["Name Anchor"] = "名字锚点"
L["Name Color"] = "名字颜色"
--[[Translation missing --]]
--[[ L["Name precedence"] = "Name precedence"--]] 
L["Name Text"] = "名字文本"
L["Name Text Alpha"] = "名字文本透明度"
L["Name Text Color"] = "姓名文本颜色"
--[[Translation missing --]]
--[[ L["Name the duplicated preset:"] = "Name the duplicated preset:"--]] 
--[[Translation missing --]]
--[[ L["Name the new preset:"] = "Name the new preset:"--]] 
L["Name X Offset"] = "名字 X 偏移"
L["Name Y Offset"] = "名字 Y 偏移"
L["Name:"] = "名称:"
--[[Translation missing --]]
--[[ L["Names on frames decided by"] = "Names on frames decided by"--]] 
--[[Translation missing --]]
--[[ L["Needs re-link"] = "Needs re-link"--]] 
L["New"] = "新建"
L["New Binding"] = "新建绑定"
L["New Feature: Frame Border Overlay"] = "新功能：框体边框叠加层"
L["New Option"] = "新选项"
L["New question"] = "新问题"
--[[Translation missing --]]
--[[ L["Newest First"] = "Newest First"--]] 
L["Next"] = "下一步"
L["Nickname"] = "昵称"
L["Nicknames"] = "昵称"
L["No"] = "否"
L["No %s effects configured."] = "尚未配置 %s 效果。"
L["No action selected"] = "未选择动作"
L["No auto-profile is currently active or being edited."] = "当前没有激活或正在编辑的自动配置。"
L["No B.net friends found."] = "未找到战网好友。"
L["No Boss Debuffs"] = "无首领减益"
L["no branch"] = "无分支"
L["No built-in wizards available yet. Check back after updates!"] = "尚无内置向导。请在更新后再查看！"
L["No changelog available."] = "目前没有更新日志。"
--[[Translation missing --]]
--[[ L["No characters found."] = "No characters found."--]] 
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "尚无自定义向导。点击“新建向导”创建一个！"
L["No data to export"] = "没有可导出的数据"
L["No default profile set"] = "未设置默认配置"
--[[Translation missing --]]
--[[ L["No dispel overlay is displayed."] = "No dispel overlay is displayed."--]] 
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = "尚未配置任何视听效果。请点击 “+ 添加指示器” 进行配置。"
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[尚未配置任何视听效果。
请点击 “+ 添加指示器” 进行配置。]=]
--[[Translation missing --]]
--[[ L["No group members found."] = "No group members found."--]] 
--[[Translation missing --]]
--[[ L["No groups yet. Click '+ Add Group' to create one."] = "No groups yet. Click '+ Add Group' to create one."--]] 
L["No item equipped"] = "没有装备可用物品"
--[[Translation missing --]]
--[[ L["No items yet"] = "No items yet"--]] 
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[目前尚未创建布局组。
点击「+ 创建组」开始。]=]
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[目前尚未创建布局组。
点击「+ 创建组」开始。]=]
L["No layout set. Using global settings."] = "未创建布局，正在使用全局设置。"
L["No loadout detected"] = "未检测到配装"
L["No macros match the current filter."] = "没有宏匹配当前筛选"
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[暂无宏。
点击「+ 新建」创建或「导入」从魔兽导入。]=]
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[暂无宏。
点击「+ 新建」创建或「导入」从魔兽导入。]=]
--[[Translation missing --]]
--[[ L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "No matching text elements. Try a different filter or click '+ Add Text Element'."--]] 
L["No members yet"] = "尚无成员"
L["No nickname rules yet. Add one above."] = "暂无昵称规则。请在上方添加。"
--[[Translation missing --]]
--[[ L["No nicknames received yet."] = "No nicknames received yet."--]] 
--[[Translation missing --]]
--[[ L["No override matching \"%s\" on layout \"%s\"."] = "No override matching \"%s\" on layout \"%s\"."--]] 
L["No saved position to reset to."] = "没有可重置的已保存位置。"
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "未选择音效文件。请从下拉菜单中选择音效或输入自定义路径。"
L["No spells available for this class"] = "该职业没有可用法术"
--[[Translation missing --]]
--[[ L["No text elements yet. Click '+ Add Text Element' to create one."] = "No text elements yet. Click '+ Add Text Element' to create one."--]] 
L["No thanks"] = "不，谢谢"
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "未选择向导。请先前往“我的向导”选项卡选择或创建向导。"
L["None"] = "无"
L["None (no clamping)"] = "无 (不限制)"
L["None / Physical"] = "无 / 物理"
L["None active (using global settings)"] = "无激活项（使用全局设置）"
L["Normal (BLEND)"] = "普通 (BLEND)"
L["Normal Dispels"] = "普通驱散"
--[[Translation missing --]]
--[[ L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."--]] 
--[[Translation missing --]]
--[[ L["Not Available on Raid Frames"] = "Not Available on Raid Frames"--]] 
L["Not Cancelable"] = "不可取消的增益"
L["Not in a raid group"] = "不在团队中"
--[[Translation missing --]]
--[[ L["Not Now"] = "Not Now"--]] 
L["Not Set"] = "未设置"
L["Note: Cmd + Left Click unavailable on Mac"] = "注意：Command + 左键单击在Mac上不可用"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "注意: 字体大小不会改变，请在各元素页面中调整大小"
--[[Translation missing --]]
--[[ L["Nothing is displayed for dispellable debuffs."] = "Nothing is displayed for dispellable debuffs."--]] 
L["Notice"] = "提示"
L["Notifications"] = "通知"
L["Notify me when a newer version is available"] = "当有新版本可用时通知我"
L["Off"] = "关闭"
--[[Translation missing --]]
--[[ L["Off Mode"] = "Off Mode"--]] 
--[[Translation missing --]]
--[[ L["Offline"] = "Offline"--]] 
L["Offset X"] = "偏移 X"
L["Offset Y"] = "偏移 Y"
L["OK"] = "确定"
--[[Translation missing --]]
--[[ L["Oldest First"] = "Oldest First"--]] 
L["Only changed settings will be saved"] = "只有更改后的设置才会被保存。"
L["Only Dispellable Debuffs"] = "仅可驱散减益"
L["Only My Buffs"] = "仅显示我的增益"
L["Only show buffs that you cast. Applies to all buff filters."] = "只显示你施放的增益，适用于所有增益过滤器。"
--[[Translation missing --]]
--[[ L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."--]] 
L["Only Show When Tanking"] = "仅在拉怪时显示"
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[自动布局运行时
只能编辑当前启用的布局。]=]
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[自动布局运行时
只能编辑当前启用的布局。]=]
--[[Translation missing --]]
--[[ L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."--]] 
L["OOC"] = "战斗外"
--[[Translation missing --]]
--[[ L["OOR"] = "OOR"--]] 
--[[Translation missing --]]
--[[ L["Open Aura Blacklist"] = "Open Aura Blacklist"--]] 
L["Open Aura Designer"] = "打开光环设计器"
L["Open Cast History"] = "打开施法历史"
--[[Translation missing --]]
--[[ L["Open Edit Mode"] = "Open Edit Mode"--]] 
--[[Translation missing --]]
--[[ L["Open edit mode to preview the Blizzard dispel overlay."] = "Open edit mode to preview the Blizzard dispel overlay."--]] 
--[[Translation missing --]]
--[[ L["Open Personal Targeted Spells"] = "Open Personal Targeted Spells"--]] 
L["Open Settings"] = "打开设置页面"
L["Open Settings Tab"] = "打开设置选项卡"
L["Open the Profiles tab to manage profiles"] = "打开配置文件选项卡对配置进行管理"
L["Open Unit Menu"] = "打开单位菜单"
L["Open World"] = "开放世界"
L["Opens tab: %s"] = "打开选项卡: %s"
L["Option A"] = "选项A"
L["Option B"] = "选项B"
L["Options"] = "选项"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "选项：    [S] = 链接设置    [->] = 分支    [x] = 删除"
L["Or enter Icon ID:"] = "或输入图标 ID:"
L["Orientation"] = "方向"
L["Other"] = "其它"
L["Other (%d)"] = "其它 (%d)"
L["Other Frames"] = "其他框体"
--[[Translation missing --]]
--[[ L["Others' Heals"] = "Others' Heals"--]] 
--[[Translation missing --]]
--[[ L["Others' Heals Color"] = "Others' Heals Color"--]] 
--[[Translation missing --]]
--[[ L["Out of Combat"] = "Out of Combat"--]] 
L["Out of combat"] = "脱离战斗"
L["Out of Combat Only"] = "仅非战斗时"
L["Out of Range"] = "超出距离"
--[[Translation missing --]]
--[[ L["Out of Range Text"] = "Out of Range Text"--]] 
L["Outline"] = "描边"
--[[Translation missing --]]
--[[ L["Overlapping rule"] = "Overlapping rule"--]] 
L["Overlaps with \"%s\""] = "与 \"%s\" 重叠"
L["Overlaps with \"%s\" (%d-%d)"] = "与 \"%s\" 重叠 (%d-%d)"
--[[Translation missing --]]
--[[ L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."--]] 
L["Overlay (on health bar)"] = "覆盖 (在生命条上)"
L["Overlay Source"] = "覆盖层来源"
--[[Translation missing --]]
--[[ L["Overridden"] = "Overridden"--]] 
L["Overridden by Auto Layout"] = "被自动布局覆盖"
L["Overridden in this layout"] = "在此布局中已覆盖"
--[[Translation missing --]]
--[[ L["Override Border"] = "Override Border"--]] 
L["Override Details"] = "覆盖细节"
L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "覆盖插件的显示语言。自动跟随你的魔兽世界客户端语言。翻译文本由社区贡献，并且可能不完整。"
--[[Translation missing --]]
--[[ L["Overriding inherited value"] = "Overriding inherited value"--]] 
L["Owner's Class Color"] = "主人的职业颜色"
L["Pain"] = "痛苦值"
L["Paladin"] = "圣骑士"
--[[Translation missing --]]
--[[ L["Parentheses  (name)"] = "Parentheses  (name)"--]] 
L["Parse String"] = "解析字符串"
L["Party"] = "小队"
L["PARTY"] = "小队"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = "小队 & 团队的 %s 设置已进行同步。点击以停止同步。"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = "小队 & 团队的 %s 设置已进行同步。点击以停止同步。"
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
L["Party to Raid"] = "复制小队配置到团队"
L["Party: %s"] = "小队: %s"
L["Paste a profile string to import:"] = "粘贴一个配置字符串以导入:"
L["Paste the wizard export string below:"] = "请在下方粘贴向导导出字符串："
L["Pattern:"] = "模式:"
L["Per-aura overrides"] = "每光环覆写设置"
L["Percent"] = "百分比"
L["Percentage"] = "百分比"
L["Permanent Mover"] = "常驻移动器"
L["Per-setting reset is not available for Aura Designer"] = "光环设计器不支持重置单项设置"
L["Persist (sec)"] = "持续 (秒)"
L["Personal Targeted"] = "个人目标"
L["Personal Targeted Spells"] = "个人目标法术"
L["Pet Frame Settings"] = "宠物框体设置"
L["Pet Frames"] = "宠物框体"
L["Pet frames are grouped together in a separate container."] = "宠物框体在独立容器中分组"
L["Pet frames are positioned relative to their owner's frame."] = "宠物框体相对于主人框体定位"
L["Pet Spacing"] = "宠物间距"
L["Phased"] = "跨位面"
L["Phased Icon"] = "跨位面图标"
--[[Translation missing --]]
--[[ L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
L["Picked setting: %s%s%s from tab %s%s%s"] = "已选取设置: %s%s%s，来自选项卡 %s%s%s"
--[[Translation missing --]]
--[[ L["Pinned"] = "Pinned"--]] 
--[[Translation missing --]]
--[[ L["pinned"] = "pinned"--]] 
--[[Translation missing --]]
--[[ L["Pinned %d"] = "Pinned %d"--]] 
L["Pinned Frames"] = "固定框体"
--[[Translation missing --]]
--[[ L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."--]] 
--[[Translation missing --]]
--[[ L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."--]] 
--[[Translation missing --]]
--[[ L["Pinned Units"] = "Pinned Units"--]] 
L["Pip Color"] = "资源点颜色"
L["Pip Height"] = "资源点高度"
L["Pixel-Perfect Scaling"] = "像素完美缩放"
L["Place %s at %s"] = "将 %s 放置于 %s"
L["Placed"] = "已放置"
L["PLACED ON FRAME"] = "放置于框体上"
L["PLACEMENT"] = "位置"
--[[Translation missing --]]
--[[ L["Play Once"] = "Play Once"--]] 
--[[Translation missing --]]
--[[ L["Player Dispellable"] = "Player Dispellable"--]] 
--[[Translation missing --]]
--[[ L["Player Frames"] = "Player Frames"--]] 
L["Player Range"] = "玩家人数范围"
L["Players Grow From"] = "玩家增长方向"
L["Players Per Column"] = "每列玩家数"
L["Players Per Row"] = "每行玩家数"
--[[Translation missing --]]
--[[ L["Players stack horizontally, groups grow top-to-bottom."] = "Players stack horizontally, groups grow top-to-bottom."--]] 
--[[Translation missing --]]
--[[ L["Players stack vertically, groups grow left-to-right."] = "Players stack vertically, groups grow left-to-right."--]] 
L["Please enter a profile name."] = "请输入配置名称。"
L["Please select an action!"] = "请选择一个动作!"
L["Poison"] = "中毒"
L["Position"] = "位置"
L["Position & anchors"] = "位置与锚点"
L["Position managed by: %s"] = "位置由以下模块管理： %s"
--[[Translation missing --]]
--[[ L["Position Overridden"] = "Position Overridden"--]] 
L["Position reset."] = "位置已重置。"
--[[Translation missing --]]
--[[ L["Power"] = "Power"--]] 
--[[Translation missing --]]
--[[ L["Power %"] = "Power %"--]] 
L["Power Bar Alpha"] = "能量条透明度"
--[[Translation missing --]]
--[[ L["Power Deficit"] = "Power Deficit"--]] 
L["Power Type"] = "能量类型"
--[[Translation missing --]]
--[[ L["Power Type String"] = "Power Type String"--]] 
L["Power Word: Fortitude (Priest)"] = "真言术：韧 (牧师)"
L["Pre-configure players before they join the group"] = "在玩家加入队伍前提前添加到高亮单位名单中"
--[[Translation missing --]]
--[[ L["Prefix"] = "Prefix"--]] 
L["Preset:"] = "预设："
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[按任意键、鼠标按钮或滚轮
(可配合修饰键)]=]
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[按任意键、鼠标按钮或滚轮
(可配合修饰键)]=]
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "按 Ctrl+A 全选，然后 Ctrl+C 复制"
L["Press Ctrl+C to copy, then Escape to close"] = "按 Ctrl+C 复制，按 Esc 关闭"
L["Press key/click/scroll..."] = "按键/点击/滚轮..."
L["Preview"] = "预览"
--[[Translation missing --]]
--[[ L["Preview placeholder (visual mockup)"] = "Preview placeholder (visual mockup)"--]] 
L["Preview Scale"] = "预览尺寸缩放"
L["Preview Sound"] = "试听"
L["Preview:"] = "预览:"
L["Priest"] = "牧师"
L["Priority"] = "优先级"
L["Priority:"] = "优先级:"
--[[Translation missing --]]
--[[ L["Private Aura Dispel Overlay"] = "Private Aura Dispel Overlay"--]] 
L["Private Aura Dispels"] = "私有光环驱散"
L["Private Aura Overlay Setup"] = "私密光环叠加层设置"
--[[Translation missing --]]
--[[ L["Proc"] = "Proc"--]] 
--[[Translation missing --]]
--[[ L["Proc Start Flash"] = "Proc Start Flash"--]] 
L["Profile \"%s\" has no overrides."] = "配置 \"%s\" 没有覆盖项。"
L["Profile '%s' already exists."] = "配置 '%s' 已存在"
L["Profile Actions"] = "配置操作"
L["Profile imported successfully!"] = "配置导入成功！"
L["Profile matched to loadout"] = "配置已匹配配装方案"
L["Profile Name"] = "配置名称"
L["Profile not found"] = "未找到配置"
L["Profile Settings"] = "点击施法配置设置"
L["Profile:"] = "配置:"
L["Profile: %s"] = "配置：%s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[配置：%s%s%s 

%s%d 兼容%s  %s%d 不兼容%s  %s%d 总计%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[配置：%s%s%s 

%s%d 兼容%s  %s%d 不兼容%s  %s%d 总计%s]=]
L["Profiles"] = "配置文件"
L["Pull Timer"] = "拉怪倒计时"
L["Pull Timer Duration"] = "拉怪倒计时时长"
L["Pulsate"] = "脉动"
--[[Translation missing --]]
--[[ L["Pulsate Backing Frame"] = "Pulsate Backing Frame"--]] 
L["Pulsate Border"] = "脉冲边框"
L["Pulse"] = "脉冲"
L["Pulse Animation"] = "脉冲动画"
--[[Translation missing --]]
--[[ L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."--]] 
L["Question"] = "问题"
L["Question:"] = "问题："
L["Quick Bind"] = "快捷绑定"
L["Quick Bind Mode"] = "快捷绑定模式"
L["Quick Macro"] = "快捷宏"
L["Quick Macro Builder"] = "快捷宏构建器"
L["QUICK PRESETS"] = "预设"
L["Quick Switch CC Profile"] = "快速切换点击施法配置"
L["Quick Switch Profile"] = "快速切换DF配置"
--[[Translation missing --]]
--[[ L["Race"] = "Race"--]] 
--[[Translation missing --]]
--[[ L["Race / Level / Faction"] = "Race / Level / Faction"--]] 
L["Rage"] = "怒气"
L["Raid"] = "团队"
L["RAID"] = "团队"
L["Raid Auto Layouts"] = "团队模式自动布局"
L["Raid Buffs"] = "团队增益"
L["Raid Debuffs"] = "团队减益"
--[[Translation missing --]]
--[[ L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."--]] 
--[[Translation missing --]]
--[[ L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "Raid frames are disabled. Enable them in General settings to use raid test mode."--]] 
L["Raid frames centered."] = "团队框体已居中。"
L["Raid Group Labels"] = "团队分组标签"
L["Raid In Combat"] = "战斗中的团队增益"
L["Raid Layout Mode"] = "团队布局模式"
--[[Translation missing --]]
--[[ L["Raid Position"] = "Raid Position"--]] 
L["Raid position reset."] = "团队位置已重置。"
L["Raid Role (MT/MA)"] = "团队角色 (MT/MA)"
L["Raid Role Icon (MT/MA)"] = "团队角色图标 (MT/MA)"
L["Raid Target Icon"] = "团队标记图标"
L["Raid to Party"] = "复制团队配置到小队"
--[[Translation missing --]]
--[[ L["Raid/Party"] = "Raid/Party"--]] 
L["Raid: %s"] = "团队: %s"
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[团队: 分组布局在每组内排序。
平铺网格布局对所有玩家一起排序。]=]
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[团队: 分组布局在每组内排序。
平铺网格布局对所有玩家一起排序。]=]
L["Raids"] = "团队副本"
L["Raids, battlegrounds (1-40)"] = "团队、战场（1-40人）"
--[[Translation missing --]]
--[[ L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."--]] 
--[[Translation missing --]]
--[[ L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."--]] 
L["Range Check Interval"] = "距离检查间隔"
L["Range Check Spell"] = "距离检查法术"
L["Ranged DPS"] = "远程DPS"
L["Ready Check"] = "就位确认"
L["Ready Check Icon"] = "就位确认图标"
L["Ready to copy"] = "准备复制"
--[[Translation missing --]]
--[[ L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."--]] 
--[[Translation missing --]]
--[[ L["Received nicknames"] = "Received nicknames"--]] 
--[[Translation missing --]]
--[[ L["Received only"] = "Received only"--]] 
L["Recommended"] = "推荐"
--[[Translation missing --]]
--[[ L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."--]] 
L["Recovered %d raid settings from interrupted auto layout editing session."] = "已从中断的自动布局编辑会话中恢复 %d 项团队设置。"
L["Reduced Max Health"] = "生命值上限扣除"
L["Refresh"] = "刷新"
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
L["Reload UI"] = "重新加载UI"
L["Remove all bindings from the current profile."] = "从当前配置中移除所有绑定。"
L["Remove Offline"] = "移除离线玩家"
--[[Translation missing --]]
--[[ L["Remove this pinned set? Its members and settings will be lost."] = "Remove this pinned set? Its members and settings will be lost."--]] 
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "移除此自动布局中的所有“光环设计器”覆盖项，使其恢复与全局配置一致。"
L["Removes your player frame from the DandersFrames party display."] = "从 DandersFrames 小队显示中移除你的玩家框体"
L["Rename"] = "重命名"
--[[Translation missing --]]
--[[ L["Rename preset:"] = "Rename preset:"--]] 
L["Rendering"] = "渲染"
L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "使用有向距离场平滑渲染文本，无论大小都能获得更清晰的边缘。仅适用于“无”和“轮廓”样式（不适用于单色、粗体或阴影）。"
L["Replace"] = "替换"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "用 DandersFrames 颜色选择器替换暴雪的颜色选择器"
L["Replace Buffs"] = "替换增益"
--[[Translation missing --]]
--[[ L["Request"] = "Request"--]] 
L["Res + Mass"] = "复活 + 群体复活"
L["Res + Mass + Combat"] = "复活 + 群体复活 + 战复"
L["Reset"] = "重置"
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
L["Reset All Aura Configs"] = "重置所有光环设置"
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

%sThis cannot be undone.%s]=] ] = "确认将所有绑定重置为默认？这将会变为：左键单击 = 目标单位 • 右键单击 = 打开菜单。%s此操作不可撤销。%s"
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = "确认将所有绑定重置为默认？这将会变为：左键单击 = 目标单位 • 右键单击 = 打开菜单。%s此操作不可撤销。%s"
L["Reset All to Default"] = "全部重置为默认"
L["Reset Aura Designer to Global"] = "将光环设计器重置为全局设置"
--[[Translation missing --]]
--[[ L["Reset Border to Inherited"] = "Reset Border to Inherited"--]] 
--[[Translation missing --]]
--[[ L["Reset Colors to Default"] = "Reset Colors to Default"--]] 
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[确定要将当前配置恢复为默认？
这将同时重置小队和团队的设定。]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[确定要将当前配置恢复为默认？
这将同时重置小队和团队的设定。]=]
L["Reset Page"] = "重置本页面"
L["Reset Position"] = "重置位置"
--[[Translation missing --]]
--[[ L["Reset Position to Global"] = "Reset Position to Global"--]] 
L["Reset Profile to Defaults"] = "将配置重置为默认"
L["Reset to Defaults"] = "重置为默认"
L["Reset to Global"] = "重置为全局"
L["Reset to Global Order"] = "重置为全局排序"
--[[Translation missing --]]
--[[ L["Reset to inherited value"] = "Reset to inherited value"--]] 
--[[Translation missing --]]
--[[ L["Reset: %s"] = "Reset: %s"--]] 
L["Resource Bar"] = "资源条"
L["Resource Bar Settings"] = "资源条设置"
L["Resource Colors"] = "资源颜色"
L["Rested Indicator"] = "休息状态"
L["Resurrection"] = "复活"
L["Resurrection Icon"] = "复活图标"
L["Resurrection Icon Tooltips"] = "复活图标鼠标提示"
L["Reverse Fill"] = "反向填充"
L["Reverse Fill Direction"] = "反向填充方向"
L["Reverse Order"] = "反向排序"
L["Reverse Overlay Fill"] = "反向覆盖填充"
L["Reverse Position"] = "反向位置"
L["Right"] = "右"
L["Right Click"] = "右键单击"
L["Right Edge"] = "右侧边缘"
--[[Translation missing --]]
--[[ L["Right Edge is not available in the Blizzard API."] = "Right Edge is not available in the Blizzard API."--]] 
L["Right of Health Bar"] = "生命条右侧"
L["Right of Owner"] = "主人右侧"
L["Right of Party"] = "小队右侧"
L["Right of Raid"] = "团队右侧"
L["Right to Left"] = "从右到左"
L["Right-click"] = "右键单击"
L["Right-click: Edit/View"] = "右键单击：编辑/浏览"
--[[Translation missing --]]
--[[ L["Ripple"] = "Ripple"--]] 
L["Rogue"] = "潜行者"
--[[Translation missing --]]
--[[ L["Role"] = "Role"--]] 
L["Role Colors"] = "职责颜色"
L["Role Icon"] = "角色图标"
L["Role Priority"] = "角色优先级"
L["Row Spacing"] = "行间距"
L["Rows"] = "行"
L["Rows Grow From"] = "行增长方向"
--[[Translation missing --]]
--[[ L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."--]] 
--[[Translation missing --]]
--[[ L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."--]] 
L["Run"] = "运行"
L["Run Overlay Setup Wizard"] = "运行叠加层设置向导"
L["Run Script"] = "运行脚本"
L["Run Setup Wizard"] = "运行向导"
L["Runic Power"] = "符文能量"
L["Runtime"] = "运行时"
L["Save"] = "保存"
L["Save & Close"] = "保存并关闭"
L["Save Changes"] = "保存更改"
--[[Translation missing --]]
--[[ L["Saved nicknames"] = "Saved nicknames"--]] 
L["Scale"] = "缩放"
L["Script Runner"] = "脚本运行器"
L["Search fonts..."] = "搜索字体..."
L["Search sounds..."] = "搜索声音..."
L["Search spells..."] = "搜索法术..."
L["Search textures..."] = "搜索材质..."
L["Search..."] = "搜索..."
L["Seconds"] = "秒"
L["See Also:"] = "另见:"
--[[Translation missing --]]
--[[ L["Segment Reveal"] = "Segment Reveal"--]] 
L["Select a destination"] = "选择目标位置"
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
L["Selected: %d"] = "已选择: %d"
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[选择一个选项将禁用其他插件
并重新加载你的界面。]=]
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[选择一个选项将禁用其他插件
并重新加载你的界面。]=]
--[[Translation missing --]]
--[[ L["Selection"] = "Selection"--]] 
L["Selection Highlight"] = "选中高亮"
L["Selection Settings"] = "选中设置"
L["Self Position"] = "自身位置"
--[[Translation missing --]]
--[[ L["Self-Target Color"] = "Self-Target Color"--]] 
L["Separate Melee & Ranged DPS"] = "分离近战和远程 DPS"
L["Separate Pet Group"] = "独立宠物分组"
--[[Translation missing --]]
--[[ L["Separator"] = "Separator"--]] 
L["Set a font and outline style, then click Apply to update ALL text elements."] = "设置字体和描边样式，然后点击应用以更新所有文本元素"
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
L["Settings to Apply"] = "待应用的设置"
--[[Translation missing --]]
--[[ L["Setup"] = "Setup"--]] 
L["Setup Wizards"] = "设置向导"
L["Shadow"] = "阴影"
L["Shadow Color"] = "阴影颜色"
--[[Translation missing --]]
--[[ L["Shadow Colour"] = "Shadow Colour"--]] 
--[[Translation missing --]]
--[[ L["Shadow offset and colour are controlled in General > Global Fonts."] = "Shadow offset and colour are controlled in General > Global Fonts."--]] 
--[[Translation missing --]]
--[[ L["Shadow Offset X"] = "Shadow Offset X"--]] 
--[[Translation missing --]]
--[[ L["Shadow Offset Y"] = "Shadow Offset Y"--]] 
L["Shadow Settings"] = "阴影设置"
L["Shadow settings are controlled in General > Global Fonts."] = "阴影设置在 常规 > 全局字体 中控制"
--[[Translation missing --]]
--[[ L["Shadow Size"] = "Shadow Size"--]] 
L["Shadow X Offset"] = "阴影 X 偏移"
L["Shadow Y Offset"] = "阴影 Y 偏移"
L["Shaman"] = "萨满祭司"
--[[Translation missing --]]
--[[ L["Share now"] = "Share now"--]] 
--[[Translation missing --]]
--[[ L["Share via"] = "Share via"--]] 
L["Shared"] = "共享"
L["Shared Border"] = "共享边框"
--[[Translation missing --]]
--[[ L["Sharing & Sync"] = "Sharing & Sync"--]] 
--[[Translation missing --]]
--[[ L["Shields & Heals"] = "Shields & Heals"--]] 
L["Shift+Left Click"] = "Shift+左键单击"
L["Shift+Right Click"] = "Shift+右键单击"
--[[Translation missing --]]
--[[ L["Shortest Remaining"] = "Shortest Remaining"--]] 
--[[Translation missing --]]
--[[ L["Show"] = "Show"--]] 
L["Show a pulsing yellow glow around the frame."] = "在框体周围显示脉冲黄色发光"
L["Show All Roles Out of Combat"] = "非战斗时显示所有角色"
--[[Translation missing --]]
--[[ L["Show Arrow Prefix"] = "Show Arrow Prefix"--]] 
--[[Translation missing --]]
--[[ L["Show Arrow Suffix"] = "Show Arrow Suffix"--]] 
L["Show as Text"] = "显示为文本"
L["Show Auras"] = "显示光环"
L["Show Background"] = "显示背景"
L["Show Border"] = "显示边框"
L["Show Buffs"] = "显示增益"
L["Show Cooldown Swipe"] = "显示冷却旋转"
L["Show Debuffs"] = "显示减益"
L["Show Dispel Icon"] = "显示驱散图标"
L["Show DPS"] = "显示 DPS"
L["Show Duration"] = "显示持续时间"
L["Show Duration Numbers"] = "显示持续时间数字"
L["Show Duration Text"] = "显示持续时间文本"
L["Show every buff with no filtering."] = "显示所有未经过滤的增益。"
L["Show every debuff with no filtering."] = "显示所有未经过滤的减益。"
L["Show Expiring Border"] = "显示即将过期边框"
L["Show Expiring Tint"] = "显示即将过期着色"
L["Show for Roles"] = "按角色显示"
L["Show Frame Border"] = "显示框体边框"
L["Show Gradient"] = "显示渐变"
L["Show Group Label"] = "显示分组标签"
L["Show Healer"] = "显示治疗"
--[[Translation missing --]]
--[[ L["Show Heals From"] = "Show Heals From"--]] 
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "显示玩家和队员宠物的生命条，锚定到主人框体，主人死亡时宠物框体隐藏"
L["Show Health Percentage"] = "显示生命值百分比"
--[[Translation missing --]]
--[[ L["Show Icon"] = "Show Icon"--]] 
L["Show in content types:"] = "在内容类型中显示:"
L["Show in Solo Mode"] = "在单人模式中显示"
L["Show Interrupted Visual"] = "显示打断视觉效果"
L["Show Label"] = "显示标签"
L["Show LFG Eye for Cross-Instance"] = "显示跨副本的随机队伍图标"
L["Show Main Assist"] = "显示主助攻"
L["Show Main Tank"] = "显示主坦克"
L["Show Minimap Button"] = "显示小地图按钮"
L["Show On Current Health Only"] = "仅在当前生命值上显示"
L["Show on Hover Only"] = "仅悬停时显示"
--[[Translation missing --]]
--[[ L["Show only friendly boss units that can be healed"] = "Show only friendly boss units that can be healed"--]] 
L["Show Overheal"] = "显示过量治疗"
L["Show Overlay For"] = "显示覆盖层"
L["Show Overshield Glow"] = "显示超量护盾发光"
L["Show Party/Raid Side Menu"] = "显示小队/团队侧边菜单"
--[[Translation missing --]]
--[[ L["Show Pets"] = "Show Pets"--]] 
L["Show rested indicators when in a rested area (inn, city)."] = "在休息区域 (旅馆、城市) 时显示休息状态"
L["Show Shadow"] = "显示阴影"
--[[Translation missing --]]
--[[ L["Show Spell Name"] = "Show Spell Name"--]] 
L["Show Stacks"] = "显示层数"
L["Show Tank"] = "显示坦克"
--[[Translation missing --]]
--[[ L["Show Target Name"] = "Show Target Name"--]] 
L["Show the animated ZZZ icon on the player frame."] = "在玩家框体上显示动画 ZZZ 图标"
L["Show the DF color picker when any addon opens a color picker."] = "当任何插件打开颜色选择器时显示 DF 颜色选择器"
L["Show Timer"] = "显示计时器"
--[[Translation missing --]]
--[[ L["Show Untargeted Casts"] = "Show Untargeted Casts"--]] 
L["Show When Missing"] = "缺失时显示"
L["Show X Mark"] = "显示 X 标记"
L["Show:"] = "显示:"
L["Shows a border ring around the entire frame when a boss debuff is active."] = "当首领减益效果生效时，在整个框体周围显示边框环。"
L["Shows a colored border/glow when a dispellable debuff is present."] = "当存在可驱散减益时显示彩色边框/发光"
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "当吸收超过限制值时在满血处显示发光效果"
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "当敌人对小队/团队成员施法时显示图标"
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "当队员有防御冷却技能激活时显示图标 (痛苦压制、铁木树皮等)"
--[[Translation missing --]]
--[[ L["Shows crossed swords on a party/raid member who is in combat."] = "Shows crossed swords on a party/raid member who is in combat."--]] 
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "显示减少治疗效果 (如死疽层数)"
L["Shows icon when party members are missing raid buffs."] = "当队员缺少团队增益时显示图标"
L["Shows incoming targeted spells on YOU in the center of your screen."] = "在屏幕中央显示针对你的目标法术"
L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "在友方小队/团队成员携带战场目标（旗帜、球）时显示。仅在战场启用。"
--[[Translation missing --]]
--[[ L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "Shows the ping wheel & party management menu when Blizzard frames are disabled."--]] 
L["Shows the ping wheel & party management menu."] = "显示标记轮盘和队伍管理菜单"
--[[Translation missing --]]
--[[ L["Sides Axis"] = "Sides Axis"--]] 
--[[Translation missing --]]
--[[ L["Sides Only"] = "Sides Only"--]] 
L["Single Select"] = "单选"
L["Size"] = "大小"
L["Size & Orientation"] = "大小与方向"
L["Size & Spacing"] = "大小与间距"
L["Skip for now"] = "暂时跳过"
L["Skyfury (Shaman)"] = "天怒图腾 (萨满)"
L["Smart Res:"] = "智能复活:"
L["Smart Resurrection"] = "智能复活"
L["Smooth Bar Animation"] = "平滑条动画"
--[[Translation missing --]]
--[[ L["Snap to Grid"] = "Snap to Grid"--]] 
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "将大小和边框对齐到精确像素以获得清晰渲染"
--[[Translation missing --]]
--[[ L["Solid"] = "Solid"--]] 
L["Solid (BLEND)"] = "实色 (BLEND)"
L["Solid Border"] = "实线边框"
L["Solo Mode"] = "单人模式"
L["Solo mode %s"] = "单人模式 %s"
L["Solo Mode: Show your player frame when not in a group."] = "单人模式: 不在队伍中时显示你的玩家框体"
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[部分绑定使用了你当前职业
或专精不可用的法术。]=]
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[部分绑定使用了你当前职业
或专精不可用的法术。]=]
L["Sort by Class (within role)"] = "按职业排序 (角色内)"
L["Sort Order"] = "排序方式"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[按角色、职业和名字排序队员。

排序顺序: 自身位置 > 角色 > 职业 > 名字]=]
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[按角色、职业和名字排序队员。

排序顺序: 自身位置 > 角色 > 职业 > 名字]=]
L["Sorted with Group"] = "随队伍排序"
L["Sorting"] = "排序"
L["Sound"] = "声音"
L["Sound Alert"] = "声音警告"
L["Sound Alerts"] = "声音警告"
--[[Translation missing --]]
--[[ L["Sound alerts only work when you are in a group."] = "Sound alerts only work when you are in a group."--]] 
L["Sound Channel"] = "声道"
--[[Translation missing --]]
--[[ L["Sound Effects"] = "Sound Effects"--]] 
L["Sound file could not be played: %s"] = "无法播放音效文件: %s"
--[[Translation missing --]]
--[[ L["Source"] = "Source"--]] 
L["Source Mode"] = "数据源"
L["Spacing"] = "间距"
L["Spacing X"] = "间距 X"
L["Spacing Y"] = "间距 Y"
L["Spark"] = "火花"
L["Spec Default"] = "专精默认"
L["Spec:"] = "专精:"
L["Specialization data not available."] = "专精数据不可用"
--[[Translation missing --]]
--[[ L["Spell Name"] = "Spell Name"--]] 
L["Spell:"] = "法术:"
L["Spells"] = "法术"
L["Spells flagged as important by Blizzard."] = "被暴雪标记为重要的法术。"
--[[Translation missing --]]
--[[ L["Split (Mine + Others)"] = "Split (Mine + Others)"--]] 
L["Square"] = "方形"
L["Stack Anchor"] = "层数锚点"
L["Stack Count"] = "层数"
L["Stack Font"] = "层数字体"
L["Stack Minimum"] = "最少显示层数"
L["Stack Offset X"] = "层数偏移 X"
L["Stack Offset Y"] = "层数偏移 Y"
L["Stack Outline"] = "层数描边"
L["Stack Scale"] = "层数缩放"
L["Stack Text"] = "层数文字"
L["Stack Text Color"] = "层数文字颜色"
--[[Translation missing --]]
--[[ L["Standalone"] = "Standalone"--]] 
L["Standard Buffs are also visible on frames."] = "标准增益也会显示在框体上。"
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
L["Starts with"] = "前缀"
L["Starts with: matches any character whose name begins with this text."] = "前缀：匹配名称以该文本开头的任何角色。"
--[[Translation missing --]]
--[[ L["State Overrides"] = "State Overrides"--]] 
L["Static"] = "静态"
--[[Translation missing --]]
--[[ L["Static (No Reorder)"] = "Static (No Reorder)"--]] 
--[[Translation missing --]]
--[[ L["Status"] = "Status"--]] 
L["Status Icon Text Settings"] = "状态图标文本设置"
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
L["Style"] = "样式"
--[[Translation missing --]]
--[[ L["Suffix"] = "Suffix"--]] 
L["Summary"] = "摘要"
L["Summary Step"] = "摘要步骤"
L["Summon"] = "召唤"
L["Summon Icon"] = "召唤图标"
L["Switched to profile: %s"] = "已切换到配置: %s"
--[[Translation missing --]]
--[[ L["Symbiotic Relationship"] = "Symbiotic Relationship"--]] 
L["Sync"] = "同步"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[同步 %s 设定？
这将把当前的 %s 设定复制到 %s 并保持它们同步。]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[同步 %s 设定？
这将把当前的 %s 设定复制到 %s 并保持它们同步。]=]
L["Sync from WoW"] = "从魔兽同步"
L["Sync with %s"] = "与 %s 同步"
L["Sync: %s"] = "同步：%s"
L["Synced with %s"] = "已同步至 %s"
L["Synced: %s"] = "已同步：%s"
L["Tank"] = "坦克"
L["Tanking (Red)"] = "正在拉怪 (红色)"
--[[Translation missing --]]
--[[ L["Tanking Text"] = "Tanking Text"--]] 
L["Tanks"] = "坦克"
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
L["Target Type:"] = "目标类型:"
L["Target Unit"] = "目标单位"
--[[Translation missing --]]
--[[ L["Target unit when click-casting"] = "Target unit when click-casting"--]] 
--[[Translation missing --]]
--[[ L["Targeted List"] = "Targeted List"--]] 
--[[Translation missing --]]
--[[ L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "Targeted List is a Party-only feature. Switch to Party mode to configure."--]] 
L["Targeted Spell Alpha"] = "目标法术透明度"
L["Targeted Spell Click-Through"] = "目标法术点击穿透"
L["Targeted Spells"] = "目标法术"
L["Targeted Spells (on frames)"] = "目标法术（框体上）"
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
L["Targeting Fallback:"] = "备选目标:"
L["Targeting: %s"] = "目标：%s"
L["Test"] = "测试"
--[[Translation missing --]]
--[[ L["Test Count"] = "Test Count"--]] 
L["Test Mode"] = "测试模式"
L["Test mode disabled."] = "测试模式已禁用"
L["Test mode enabled."] = "测试模式已启用"
L["Test mode ended — entering combat."] = "测试模式结束——进入战斗"
L["Test Mode: %s"] = "测试模式：%s"
L["Text"] = "文本"
--[[Translation missing --]]
--[[ L["Text Alpha"] = "Text Alpha"--]] 
L["Text Color"] = "文本颜色"
L["Text Colors:"] = "文本颜色:"
L["Text Designer"] = "文本设计器"
L["Text Designer is disabled"] = "文本设计器已禁用"
--[[Translation missing --]]
--[[ L["Text Designer Preset"] = "Text Designer Preset"--]] 
--[[Translation missing --]]
--[[ L["Text Elements"] = "Text Elements"--]] 
L["Text Format"] = "文本格式"
--[[Translation missing --]]
--[[ L["Text Group"] = "Text Group"--]] 
--[[Translation missing --]]
--[[ L["Text Groups"] = "Text Groups"--]] 
--[[Translation missing --]]
--[[ L["Text Position"] = "Text Position"--]] 
L["Text Scale"] = "文本缩放"
--[[Translation missing --]]
--[[ L["Texts"] = "Texts"--]] 
L["Texture"] = "材质"
L["Texture & Colors"] = "材质&颜色"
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
--[[Translation missing --]]
--[[ L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L["These defaults apply to all text elements that haven't been individually customized."] = "These defaults apply to all text elements that haven't been individually customized."--]] 
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "这些设置在使用「阴影」描边样式时生效，使用更大的偏移获得更明显的阴影"
L["Thick Outline"] = "粗描边"
L["Thickness"] = "厚度"
--[[Translation missing --]]
--[[ L["This allows normal clicking on unit frames to select targets while traveling."] = "This allows normal clicking on unit frames to select targets while traveling."--]] 
--[[Translation missing --]]
--[[ L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "This Battle.net friend could not be matched after an update. Remove this rule and add them again."--]] 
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
--[[Translation missing --]]
--[[ L["This includes druid flight form, but not ground mounts."] = "This includes druid flight form, but not ground mounts."--]] 
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "这是由暴雪精心筛选的的列表。由于这些都是唯一被暴雪允许的法术，无法进行额外添加。如果未来允许，将会有更多法术添加至此列表。"
--[[Translation missing --]]
--[[ L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."--]] 
L["this option"] = "此选项"
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "此覆盖层由暴雪渲染，并且个性化功能受到限制。它与上方的 DandersFrames 覆盖层是分开的。"
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[此配置是为 %s%s%s 创建的。
某些绑定可能与 %s%s%s 不兼容。]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[此配置是为 %s%s%s 创建的。
某些绑定可能与 %s%s%s 不兼容。]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "此设定与全局配置不同。点击重置按钮以恢复。"
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "此设定正被启用的自动布局配置覆盖。如需修改，请在自动布局选项卡中编辑相应配置。"
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "此步骤会自动显示用户所有回答的汇总，它始终是最后一步。"
L["This warning will not appear again after confirming."] = "确认后此警告将不再出现"
--[[Translation missing --]]
--[[ L["This will clear all of your custom blacklist toggles."] = "This will clear all of your custom blacklist toggles."--]] 
--[[Translation missing --]]
--[[ L["Threat %"] = "Threat %"--]] 
--[[Translation missing --]]
--[[ L["Threat & Range"] = "Threat & Range"--]] 
L["Threat Colors"] = "仇恨颜色"
--[[Translation missing --]]
--[[ L["Threat on Current Target"] = "Threat on Current Target"--]] 
L["Threshold Mode"] = "阈值模式"
L["Time Remaining"] = "剩余时间"
L["Timing"] = "时序"
L["Tint"] = "着色"
L["Tint Color"] = "着色颜色"
--[[Translation missing --]]
--[[ L["Tint Entire Bar"] = "Tint Entire Bar"--]] 
L["Tint Opacity"] = "着色不透明度"
--[[Translation missing --]]
--[[ L["To blacklist specific auras, see the Aura Blacklist tab."] = "To blacklist specific auras, see the Aura Blacklist tab."--]] 
L[ [=[to customise
this profile's settings]=] ] = "可自定义该布局下的设置"
L[ [=[to customise
this profile's settings]=] ] = "可自定义该布局下的设置"
L["To fix the ElvUI compatibility issue:"] = "要修复 ElvUI 兼容性问题："
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "重新定位: 解锁框体 (/df unlock) 并拖动定位器。"
L["Toggle Solo Mode"] = "单人模式开关"
L["Toggle Test Mode"] = "测试模式开关"
--[[Translation missing --]]
--[[ L["Too many to show here."] = "Too many to show here."--]] 
L["Tooltips"] = "鼠标提示"
L["Top"] = "顶部"
L["Top Edge"] = "顶部边缘"
L["Top Left"] = "左上"
L["Top Right"] = "右上"
L["Top to Bottom"] = "从上到下"
L["Total:"] = "总计："
L["Track Highest Duration"] = "追踪最长持续时间"
L["Track Lowest Duration"] = "追踪最短持续时间"
L["Trigger"] = "触发器"
L["Trigger Mode"] = "触发模式"
L["TRIGGERED BY"] = "触发来源"
L["Truncate Mode"] = "截断模式"
L["Truncation"] = "截断"
L["Type"] = "类型"
L["Type /dfarena again to disable"] = "再次输入 /dfarena 以禁用"
L["Type:"] = "类型："
L["UI Scale:"] = "UI缩放"
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "未勾选的类别不会在日志中输出。复现错误前，请先禁用不相关的日志类别，避免日志过多导致缓冲区失去焦点。"
--[[Translation missing --]]
--[[ L["Uninterruptible Color"] = "Uninterruptible Color"--]] 
L["Unit Frame"] = "单位框体"
L["Unit Frame Sorting"] = "单位框体排序"
L["Unit Selection"] = "单位选择"
L["Units at or above this health percent are faded."] = "生命值达到或超过此百分比的单位将被淡出"
L["Units Per Row"] = "每行单位数"
L["Unknown"] = "未知"
L["Unknown error"] = "未知错误"
L["Unlock"] = "解锁"
L["Unlock Frames"] = "解锁框体"
L["Unnamed"] = "未命名"
L["Up"] = "上"
--[[Translation missing --]]
--[[ L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"--]] 
L["Use"] = "使用"
L["USE"] = "使用"
L["Use %s"] = "使用%s"
--[[Translation missing --]]
--[[ L["Use %s nicknames"] = "Use %s nicknames"--]] 
L["Use /df overrides for full details in chat"] = "使用 /df overrides 在聊天框中查看完整详情"
--[[Translation missing --]]
--[[ L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "Use /df overrides for the full list — active layout, or Edit one to inspect it."--]] 
L["Use Class Color"] = "使用职业颜色"
L["Use Current (%s)"] = "使用当前值 (%s)"
L["Use Current Value"] = "使用当前值"
L["Use Custom Colors"] = "使用自定义颜色"
L["Use Custom Pip Color"] = "使用自定义资源点颜色"
L["Use DandersFrames"] = "使用 DandersFrames"
L["Use DF Color Picker"] = "使用 DF 颜色选择器"
L["Use DF Color Picker for All Addons"] = "为所有插件使用 DF 颜色选择器"
L["Use FrameSort Addon"] = "使用 FrameSort 插件"
L["Use Group-Based Layout"] = "使用分组布局"
L["Use recommended defaults"] = "使用推荐默认设置"
--[[Translation missing --]]
--[[ L["Use Role Color"] = "Use Role Color"--]] 
L["Use Seconds Instead of Percent"] = "使用 秒 而不是 百分比"
--[[Translation missing --]]
--[[ L["Use the + button above to add your first element."] = "Use the + button above to add your first element."--]] 
L["Uses a single border per frame. Highest priority wins."] = "每个框体使用单一边框，优先级最高者生效。"
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "使用施法追踪来识别被魔兽世界标记为秘密的法术，仅追踪你自己的施法。"
L["Uses party frame settings/position"] = "使用小队框体的设置/位置"
L["Using highest duration trigger"] = "使用最长持续时间的触发器"
L["Using lowest duration trigger"] = "使用最短持续时间的触发器"
L["Using spec default"] = "使用专精预设"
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
L["Warlock"] = "术士"
--[[Translation missing --]]
--[[ L["Warn About Untrackable Duplicates"] = "Warn About Untrackable Duplicates"--]] 
L["Warnings + Errors"] = "警告 + 错误"
L["Warrior"] = "战士"
L["Weight"] = "权重"
L["What should '%s' do with this setting?"] = "'%s' 应如何处理此设置？"
L["When \"%s\" selected:"] = "当选择 \"%s\" 时："
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "关闭自动检测时，手动选择要监控的团队增益"
L["When disabled: Click spell to open Binding Editor."] = "禁用后，点击法术选项卡中的任意法术后打开绑定编辑器。"
L["When enabled, a new profile will be automatically"] = "启用后，将自动"
L["When enabled, all pips use a single custom color instead of the class-specific default."] = "启用后，所有资源点使用单一自定义颜色而非职业特定默认颜色"
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "启用后，所有角色图标在非战斗时显示，以下过滤器仅在战斗中生效"
--[[Translation missing --]]
--[[ L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."--]] 
L["When enabled, click-casting bindings will be"] = "启用后，点击施法绑定将"
--[[Translation missing --]]
--[[ L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."--]] 
--[[Translation missing --]]
--[[ L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."--]] 
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "启用后，Masque 美化光环图标和边框，DF 边框设置将被禁用"
L["When enabled, shows incoming heals even if they would overheal."] = "启用后，即使会过量治疗也会显示即将到来的治疗"
L["When enabled, the group you are in will always be displayed first."] = "启用后，你所在的分组将始终优先显示"
L["When enabled: Click spell, press key to bind instantly."] = "启用后，点击法术选项卡中的任意法术后按下任意键可直接绑定。"
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "当你游玩相匹配的内容时，该内容下的布局的自定义设置会覆盖你全局设置。如果没有匹配的布局，则会直接使用全局设置。"
--[[Translation missing --]]
--[[ L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."--]] 
L["Which aura data source would you like to use?"] = "你想使用哪种光环数据源？"
--[[Translation missing --]]
--[[ L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "Which incoming heals the bar shows: all sources, only yours, or only from others."--]] 
L["While editing, each setting shows its override status:"] = "编辑时，每项设置都会显示其覆盖状态："
--[[Translation missing --]]
--[[ L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."--]] 
L["Whitelist buffs take priority for the expiring indicator."] = "白名单增益效果在过期指示器中优先显示。"
L["WHITELISTED"] = "白名单"
L["Whole Alpha Pulse"] = "整体透明度脉动"
L["Width"] = "宽度"
L["Width / Length"] = "宽度 / 长度"
L["Will auto-create on switch"] = "切换时将自动创建"
L["Will replace existing Mythic layout"] = "将替换现有的史诗难度布局"
--[[Translation missing --]]
--[[ L["Wipe"] = "Wipe"--]] 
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
L["Would you like to set up your aura filters?"] = "是否要设置光环过滤规则？"
L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "魔兽世界 12.0.5 版本移除了对暴雪团队框体光环数据的插件访问权限。暴雪源已不再可用，DandersFrames 现已自动切换至 直接API。"
--[[Translation missing --]]
--[[ L["Wrap"] = "Wrap"--]] 
L["X Color"] = "X 颜色"
L["X Mark"] = "X 标记"
--[[Translation missing --]]
--[[ L["X Position"] = "X Position"--]] 
L["X Size"] = "X 大小"
--[[Translation missing --]]
--[[ L["Y Position"] = "Y Position"--]] 
L["Yellow=high, Orange=highest, Red=tanking."] = "黄色=高仇恨，橙色=最高仇恨，红色=正在拉怪"
L["Yes"] = "是"
L["Yes, set it up"] = "是，开始设置"
L["You are not in a guild."] = "你目前没有公会。"
--[[Translation missing --]]
--[[ L["Your nickname (broadcast)"] = "Your nickname (broadcast)"--]] 
L["YOUR PROFILES"] = "你的配置"
L["Z to A"] = "Z 到 A"
--[[Translation missing --]]
--[[ L["Zoom Icon"] = "Zoom Icon"--]] 

