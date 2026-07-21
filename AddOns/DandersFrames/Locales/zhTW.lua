-- Populate DF_AllLocales["zhTW"] so Core.lua's ADDON_LOADED handler
-- can apply this locale's translations as an overlay if the user's
-- languageOverride selects it. No AceLocale interaction here — the
-- overlay step happens once the SavedVariable is actually populated,
-- which is only guaranteed at ADDON_LOADED time (not file-scope).
DF_AllLocales = DF_AllLocales or {}
DF_AllLocales.zhTW = {}
local L = DF_AllLocales.zhTW
L["    Show Frame Glow"] = "    顯示框體發光"
L["    Show ZZZ Icon"] = "    顯示 ZZZ 圖示"
L["— click to edit"] = "— 點選編輯"
L[" indicator"] = "指示器"
L[" indicators"] = "指示器"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ 注意: 點選穿透的圖示不會顯示滑鼠提示"
L["\"%s\" will be overwritten."] = [=["%s" 將被覆蓋。
]=]
L["%d - %d players"] = "%d - %d 個玩家"
L["%d binds"] = "%d 個綁定"
L["%d blacklisted"] = "已拉黑 %d 個"
L["%d overridden"] = "%d 已覆蓋"
L["%d override"] = "%d 個覆蓋"
L["%d overrides"] = "%d 個覆蓋"
L["%d players"] = "%d 個玩家"
L["%d received"] = "%d 已收到 "
L["%d rules"] = "%d 規則"
L["%d-%d players"] = "%d - %d 個玩家"
L["%s - Position"] = "%s - 座標"
L["%s (Copy)"] = "%s （副本）"
L["%s (currently %s)"] = "%s (目前 %s)"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s 偵測。

您想使用哪個點擊施法插件？]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "檢測到 %s 。你想使用哪個點選施法插件？"
L["%s settings reset to defaults."] = "%s 設定重置為預設值。"
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%s全域：80%s %s——設定與全域一致，未覆蓋儲存%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%s已修改%s %s——設定與全域設定不同。點選%s %s重置%s %s以恢復。%s"
L["(none)"] = "（無）"
L["(offline)"] = "(離線)"
L["(skipped)"] = "(跳過)"
L["[Linked]"] = "[已連結]"
L["[Override]"] = "[覆寫]"
L["[Unassigned]"] = "[未指定]"
L["+ Add"] = "+ 新增"
L["+ Add aura"] = "+ 新增光環"
L["+ Add Indicator"] = "+ 新增指示器"
L["+ Add Layout"] = "+ 新增布局"
L["+ Add Option"] = "+新增選項"
L["+ Add Step"] = "+ 新增步驟"
L["+ Add Trigger"] = "+新增觸發器"
L["+ Create Group"] = "+ 建立組"
L["+ New"] = "+ 新增"
L["+ New Wizard"] = "+ 新增精靈"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = [=[• 看不清楚某些增益或減益效果？
• 此精靈能協助您選擇合適的光環設定]=]
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = "• 在檢視某些增益或減益效果時遇到困難？• 這個精靈可以幫助你選擇正確的光環設定"
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• 名稱文字
• 血量文字
• 狀態文字（死亡/離線）
• 增益層數與持續時間
• 減益層數與持續時間
• 寵物框體文字
• 指定法術持續時間
• 減傷圖示持續時間
• 狀態圖示文字（復活、召喚等）
• 群組標籤（團隊）]=]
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
• Pinned Frames]=] ] = "名稱文字 - 血量文字 - 狀態文字（死亡／離線） - 增益層數與持續時間 - 減益層數與持續時間 - 寵物框架文字 - 目標法術持續時間 - 防禦圖示持續時間 - 狀態圖示文字（復活、召喚等） - 團隊標籤（團本） - 目標列表 - 個人目標法術 - 光環設計器指示器 - 固定框架"
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• 名字文字
• 生命值文字
• 狀態文字 (死亡/離線)
• 增益層數與持續時間
• 減益層數與持續時間
• 寵物框體文字
• 目標法術持續時間
• 防禦圖示持續時間
• 狀態圖示文字 (復活、召喚等)
• 分組標籤 (團隊)]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• 建議的預設值適合大多數玩家
• 手動模式可讓您微調每個過濾選項]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = "• 推薦預設設定適合大多數玩家 • 手動模式可讓你微調每一個過濾選項"
L["0=Auto, Higher=On top of more elements"] = "0=自動, 數值越高=覆蓋更多元素"
L["1"] = "1"
L["1 = High"] = "1 = 高"
L["1 received"] = "收到 1"
L["1 rule"] = "1 規則"
L["1. Open ElvUI config with %s/ec%s"] = "1. 使用 %s/ec%s 開啟 ElvUI 設定"
L["10 = Low"] = "10 = 低"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. 前往 %s單位框體%s（左側選單）"
L["20 players (fixed)"] = "20 名玩家 (固定)"
L["3. Click %sGeneral%s at the top"] = "3. 點選頂部的 %s一般%s"
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. 向下捲動到 %s停用暴雪框體%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. 在 %s群組單位%s 底下，取消勾選 %s小隊%s 與 %s團隊%s"
L["6. Click the reload button when prompted"] = "6. 出現提示時點選重新載入按鈕"
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[有幾件事要注意：只適用於隊伍，不支援團隊框架。如果兩個成員的職業、職責、種族和性別都相同，系統就無法區分他們，也就不會顯示圖示，但會用名字提醒你。

另外，這功能依賴暴雪目前的未正式支援行為。暴雪可能隨時更改；一旦改了，這個功能就會直接失效，而且沒有修正方法。也就是說，這功能不保證長期可用。]=]
L["A layout with this name already exists in %s"] = "%s 中已存在同名的佈局"
L["A newer version is available (%s). Get it on CurseForge."] = "有新版本可用（%s）。請前往 CurseForge 下載。"
L["a placed indicator to remove it from the frame"] = "預覽框架中的某個指示器可從框架中移除"
L["a placed indicator to reposition it on the frame"] = "預覽框架中的某個指示器可重新擺放位置"
L["A profile with this name already exists"] = "已存在同名的設定檔"
L["A to Z"] = "A 到 Z"
L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = "WoW 的 API 變更使插件無法偵測敵人正在鎖定哪一位隊伍或團隊成員。群組框架上的「Targeted Spells」功能因此無法再運作，已被停用；不過「Personal Targeted Spells」顯示仍可使用，並會在敵人對你施法時提醒你。"
L["Abbreviate"] = "簡化"
L["Abbreviate (K/M)"] = "縮寫 (千/百萬)"
L["Above Health Bar"] = "生命條上方"
L["Above Owner"] = "主人上方"
L["Above Party"] = "小隊上方"
L["Above Raid"] = "團隊上方"
L["Absorb Amount"] = "吸收量"
L["Absorb Shield"] = "吸收護盾"
L["Absorbs"] = "吸收"
L["Accept from"] = "接受自"
L["Actions"] = "動作"
L["active"] = "作用中"
L["Active"] = "使用中"
L["Active Bindings"] = "目前綁定"
L["Active Bindings (%d)"] = "目前綁定 (%d)"
L["ACTIVE INDICATORS"] = "活躍的指示器"
L["Active:"] = "生效:"
L["Actually, disable it"] = "其實，停用它"
L["Add"] = "新增"
L["Add #showtooltip"] = "新增 #showtooltip"
L["Add /stopcasting"] = "新增 /stopcasting"
L["Add a nickname"] = "新增一個暱稱"
L["Add from"] = "新增自"
L["Add from:"] = "新增自:"
L["Add Group"] = "新增群組"
L["Add Item"] = "新增項目"
L["Add Layout"] = "新增布局"
L["Add New Binding"] = "新增綁定"
L["Add Offline Player"] = "新增離線玩家"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[可從名單加入玩家
或使用下方快速新增按鈕]=]
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[從名冊新增玩家
或使用快速新增按鈕]=]
L["Add Text Element"] = "新增文字元素"
L["Added"] = "已新增"
L["Additive (ADD)"] = "疊加 (ADD)"
L["Addon Language"] = "插件語言"
L["Addon nicknames conflict"] = "插件暱稱衝突"
L["Advanced"] = "高階"
L["Affected Elements"] = "受影響的元素"
L["AFK"] = "暫離"
L["AFK Icon"] = "暫離圖示"
L["Aggro"] = "仇恨"
L["AGGRO"] = "仇恨"
L["Aggro Flag"] = "仇恨標記"
L["Aggro Highlight"] = "仇恨高亮"
L["Aggro Settings"] = "仇恨設定"
L["Alert if anyone is missing the buff"] = "當有玩家缺失該增益時警告"
L["Alert only if nobody has the buff"] = "當所有玩家未擁有該增益時警告"
L["Alert When Expiring"] = "當即將過期時警告"
L["Alignment"] = "對齊"
L["All"] = "所有"
L["ALL (AND)"] = "全部 (AND)"
L["All Buffs"] = "所有增益"
L["All Debuffs"] = "所有減益"
L["All Dispellable"] = "所有可驅散的"
L["All Incoming"] = "全部接收的"
L["All nicknames"] = "所有暱稱"
L["All players in a unified grid. Sorting applies raid-wide."] = "所有玩家在統一網格中。排序應用於整個團隊。"
L["ALL triggers must be active"] = "所有觸發條件都必須成立"
L["Alpha"] = "透明度"
L["Alphabetical"] = "依字母順序"
L["Alphabetical (within class/role)"] = "按字母排序 (職業/角色內)"
L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "也會在你對這個單位使用點擊施法時將其設為目標。這會覆蓋全域的「點擊施法時將單位設為目標」設定。"
L["Always"] = "始終生效"
L["Always First"] = "始終第一"
L["Always Green"] = "始終綠色"
L["Always Last"] = "始終最後"
L["Ambience"] = "環境"
L["an indicator on the frame to expand its settings"] = "預覽框架中的某個指示器展開對應設定"
L["Anchor"] = "錨點"
L["Anchor Point"] = "錨點位置"
L["Anchor Position"] = "錨點座標"
L["Anchor To"] = "錨定到"
L["and"] = "和"
--[[Translation missing --]]
--[[ L["Angle  <name>"] = "Angle  <name>"--]] 
--[[Translation missing --]]
--[[ L["Animate Health"] = "Animate Health"--]] 
--[[Translation missing --]]
--[[ L["Animate Targeted List"] = "Animate Targeted List"--]] 
L["Animated Border"] = "動畫邊框"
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
L["ANY (OR)"] = "任一 (OR)"
--[[Translation missing --]]
--[[ L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Any debuff that can be dispelled, regardless of whether you can dispel it."--]] 
L["Any Target"] = "任意目標"
L["ANY trigger activates the effect"] = "任一觸發條件成立即啟動效果"
L["Appearance"] = "外觀"
L["Apply"] = "應用"
--[[Translation missing --]]
--[[ L["Apply to"] = "Apply to"--]] 
L["Apply to All"] = "應用到全部"
L["Apply to Frames:"] = "應用到框體:"
L["Arcane Intellect (Mage)"] = "奧術智慧 (法師)"
--[[Translation missing --]]
--[[ L["are independent of Aura Filters."] = "are independent of Aura Filters."--]] 
L["are secret-tracked"] = "為秘密追蹤值"
L["Are you sure?"] = "你確定嗎?"
L["Arena"] = "競技場"
L["Arena header will show using raid1-5 unit IDs"] = "競技場標頭將使用 raid1-5 單位 ID 顯示"
L["Arena mode %sDISABLED%s"] = "競技場模式 %s已停用%s"
L["Arena mode %sENABLED%s for testing"] = "競技場模式已 %s啟用%s 以供測試"
L["Arrange Groups In"] = "分組排列方式"
L["Arrange In"] = "排列方式"
L["Arrange Players In"] = "玩家排列方式"
--[[Translation missing --]]
--[[ L["Asterisk  name*"] = "Asterisk  name*"--]] 
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "將把手附加到容器、第一個可見單位或最後一個可見單位。"
L["Attach To"] = "附著到"
L["Attached + Overflow"] = "附著 + 溢位"
L["Attached to Health"] = "附著於生命值"
L["Attached to Owner"] = "附著於主人"
L["Aura Blacklist"] = "光環黑名單"
--[[Translation missing --]]
--[[ L["Aura Blacklist reset to defaults."] = "Aura Blacklist reset to defaults."--]] 
L["Aura Data Source"] = "光環資料來源"
L["Aura Designer"] = "光環設計器"
L["Aura Designer Alpha"] = "光環設計器透明度"
L["Aura Designer is active alongside Buffs."] = "光環設計器與增益同時啟用"
L["Aura Designer is disabled"] = "光環設計器已禁用"
--[[Translation missing --]]
--[[ L["Aura Designer Preset"] = "Aura Designer Preset"--]] 
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[光環設計器支援治療專精及強化喚能師。

您可以使用上方的下拉式選單手動選擇專精，以預先設定指示器。]=]
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "光環編輯器支援治療專精與增輝喚魔師。您可透過上方下拉選單手動選擇專精，以預先設定指示器。"
L["Aura Filter Setup"] = "光環過濾器設定"
L["Aura Filters"] = "光環過濾器"
--[[Translation missing --]]
--[[ L["Aura Filters only affect the"] = "Aura Filters only affect the"--]] 
L["Auras"] = "光環"
L["Auras Alpha"] = "光環透明度"
--[[Translation missing --]]
--[[ L["Auras displayed in the"] = "Auras displayed in the"--]] 
L["Auto (%s)"] = "自動 (%s)"
L["Auto (detect class)"] = "自動（檢測職業）"
L["Auto (detect spec)"] = "自動檢測專精"
L["Auto (detect)"] = "自動（偵測）"
L["Auto (Spec Default)"] = "自動 (專精預設)"
--[[Translation missing --]]
--[[ L["Auto (use client language)"] = "Auto (use client language)"--]] 
L["Auto Layouts"] = "自動佈局"
--[[Translation missing --]]
--[[ L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."--]] 
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "自動佈局僅適用於團隊模式。請切換到團隊模式，根據內容型別和隊伍人數設定自動佈局切換。"
L["Auto Layouts module not loaded."] = "自動佈局模組未載入"
L["Auto-add DPS"] = "自動新增 DPS"
L["Auto-add Healers"] = "自動新增治療"
L["Auto-add Tanks"] = "自動新增坦克"
L["Auto-create disabled"] = "自動建立已停用"
L["Auto-Create Profiles"] = "自動建立設定檔"
L["Auto-create profiles for loadouts"] = "為配裝方案自動建立設定檔"
L["Auto-detect (your class's buff)"] = "自動檢測 (你的職業增益)"
L["Auto-Fit Border to Frame Size"] = "邊框自動配合框體大小"
L["Automatically add players by role when they join your group."] = "當玩家加入隊伍時按角色自動新增"
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "透過 RAID_PLAYER_DISPELLABLE 過濾器自動偵測玩家可驅散的減益效果。可在 “驅散覆蓋” 頁面設定覆蓋效果。"
L["Auto-Populate"] = "自動填充"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "自動設定檔「%s」已啟用 (%s，%d 位玩家)"
L["Auto-profile deactivated (profile deleted)"] = "自動設定檔已停用（設定檔已刪除）"
L["Auto-profile deactivated, using global settings"] = "自動設定檔已停用，改用全域設定"
--[[Translation missing --]]
--[[ L["Auto-share on group join"] = "Auto-share on group join"--]] 
L["Auto-Switch by Spec"] = "按專精自動切換"
L["Auto-switched to profile: %s"] = "已自動切換至設定檔：%s"
L["Auto-switching disabled"] = "自動切換已關閉"
L["Available Profiles"] = "可用設定檔"
L["A-Z"] = "A 到 Z"
--[[Translation missing --]]
--[[ L["B.net"] = "B.net"--]] 
L["Back"] = "返回"
L["Back to List"] = "返回清單"
L["Background"] = "背景"
L["Background Alpha"] = "背景透明度"
L["Background Color"] = "背景顏色"
L["Background Fill"] = "背景填充"
L["Background Mode"] = "背景模式"
L["Background Only"] = "僅背景"
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[僅背景：普通的純色背景
僅損失生命值：在損失生命值的位置顯示彩色條
兩者都有：兩者同時顯示]=]
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[僅背景: 普通純色背景
僅缺失生命值: 在缺失生命值處顯示彩色條
兩者: 同時顯示]=]
L["Background Texture"] = "背景材質"
L["Bar"] = "長條"
L["Bar Color"] = "條顏色"
--[[Translation missing --]]
--[[ L["Bar Height"] = "Bar Height"--]] 
--[[Translation missing --]]
--[[ L["Bar Style"] = "Bar Style"--]] 
L["Bar Texture"] = "條材質"
--[[Translation missing --]]
--[[ L["Bar Width"] = "Bar Width"--]] 
L["Bars"] = "狀態條"
--[[Translation missing --]]
--[[ L["Bars & Overlays"] = "Bars & Overlays"--]] 
--[[Translation missing --]]
--[[ L["Based on"] = "Based on"--]] 
L["Battle Shout (Warrior)"] = "戰鬥怒吼 (戰士)"
L["Battlegrounds"] = "戰場"
L["Before You Enable"] = "啟用前須知"
--[[Translation missing --]]
--[[ L["Before you turn it on"] = "Before you turn it on"--]] 
--[[Translation missing --]]
--[[ L["Behavior"] = "Behavior"--]] 
L["Below Health Bar"] = "生命條下方"
L["Below Owner"] = "主人下方"
L["Below Party"] = "小隊下方"
L["Below Raid"] = "團隊下方"
--[[Translation missing --]]
--[[ L["BG Carrier"] = "BG Carrier"--]] 
--[[Translation missing --]]
--[[ L["BG Carrier Icon"] = "BG Carrier Icon"--]] 
L["Big Defensives"] = "重要防禦技能"
L["Bind Action"] = "綁定動作"
L["Bind Item"] = "綁定物品"
L["Bind Spell"] = "綁定法術"
L["Binding Tooltips"] = "綁定提示框"
L["Binding:"] = "綁定:"
L["Bindings only cast their assigned spell"] = "綁定只會施放其指定的法術"
L["BINDS"] = "點選施法"
L["Bleed / Enrage"] = "流血 / 狂暴"
--[[Translation missing --]]
--[[ L["Blend"] = "Blend"--]] 
L["Blend %"] = "混合百分比"
L["Blend Mode"] = "混合模式"
L["Blessing of the Bronze (Evoker)"] = "青銅祝福 (喚魔師)"
L["Blizzard"] = "暴雪"
L["Blizzard (Default)"] = "暴雪（預設）"
L["Blizzard Click-Casting"] = "暴雪點選施法"
L["Blizzard Frame Settings"] = "暴雪框體設定"
L["Blizzard Frames"] = "暴雪框體"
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
• Can be fine-tuned for best results]=] ] = [=[暴雪：
• 鏡射預設暴雪框體的增益/減益
• 需正確設定暴雪團隊選項
• 在大型隊伍中效能負擔較大

直接 API：
• 讓您能控制框體上顯示的內容
• 部分過濾器可能會漏掉某些增益/減益
• 其他過濾器則可能顯示不需要的效果
• 可微調以取得最佳效果]=]
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = "暴雪模式：・同步暴雪預設框架的增益與減益效果・需要正確設定暴雪團隊框架設定・在大型團隊中效能消耗略高 直接 API：・可自主控制框架顯示內容・部分過濾器可能遺漏某些增益或減益效果・部分可能顯示多餘效果・可精細調整以獲得最佳效果"
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[暴雪內建的點擊施法可能會與
DandersFrames 的點擊施法設定衝突。

建議清除您在使用 DandersFrames 綁定的框體上
所設定的暴雪綁定。]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[暴雪內建的點選施法可能與
DandersFrames 的點選施法設定衝突。

建議清除暴雪在你使用
DandersFrames 綁定的框體上的綁定。]=]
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
L["Border"] = "邊框"
--[[Translation missing --]]
--[[ L["Border Alpha"] = "Border Alpha"--]] 
--[[Translation missing --]]
--[[ L["Border Animation"] = "Border Animation"--]] 
--[[Translation missing --]]
--[[ L["Border Blend Mode"] = "Border Blend Mode"--]] 
L["Border Color"] = "邊框顏色"
--[[Translation missing --]]
--[[ L["Border Color Source"] = "Border Color Source"--]] 
--[[Translation missing --]]
--[[ L["Border Gradient"] = "Border Gradient"--]] 
L["Border Inset"] = "邊框內縮"
L["Border Mode:"] = "邊框模式："
--[[Translation missing --]]
--[[ L["Border Offset X"] = "Border Offset X"--]] 
--[[Translation missing --]]
--[[ L["Border Offset Y"] = "Border Offset Y"--]] 
L["Border Opacity"] = "邊框不透明度"
L["Border Scale"] = "邊框縮放"
--[[Translation missing --]]
--[[ L["Border Shadow"] = "Border Shadow"--]] 
L["Border Size"] = "邊框大小"
--[[Translation missing --]]
--[[ L["Border Style"] = "Border Style"--]] 
--[[Translation missing --]]
--[[ L["Border Texture"] = "Border Texture"--]] 
L["Border Thickness"] = "邊框厚度"
L["Boss Debuffs"] = "首領減益"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "首領減益 (私有光環) 是暴雪對插件隱藏的特殊減益"
--[[Translation missing --]]
--[[ L["Boss Debuffs only trigger"] = "Boss Debuffs only trigger"--]] 
--[[Translation missing --]]
--[[ L["Boss NPCs"] = "Boss NPCs"--]] 
L["Both"] = "兩者"
--[[Translation missing --]]
--[[ L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=]--]] 
L["Bottom"] = "底部"
L["Bottom Edge"] = "底部邊緣"
L["Bottom Left"] = "左下"
L["Bottom Right"] = "右下"
L["Bottom to Top"] = "從下到上"
L["Bounce"] = "彈跳"
L["Bound: %s"] = "已綁定：%s"
--[[Translation missing --]]
--[[ L["Brackets  [name]"] = "Brackets  [name]"--]] 
L["Branch"] = "分支"
L["Branching Rules"] = "分支規則"
--[[Translation missing --]]
--[[ L["Buff Bar"] = "Buff Bar"--]] 
L["BUFF BLACKLIST"] = "增益黑名單"
L["Buff Filters"] = "增益篩選器"
L["Buff Icon"] = "增益圖示"
L["Buff Icons"] = "增益圖示"
L["Buff Icons Click-Through"] = "增益圖示點選穿透"
L["Buff Tooltips"] = "增益滑鼠提示"
L["Buffs"] = "增益"
L["Buffs are disabled. Aura Designer is managing your auras."] = "增益效果已禁用。光環設計器正在管理你的光環。"
L["Buffs flagged by Blizzard to show up on raid frames."] = "被暴雪標記為應顯示在團隊框體上的增益效果。"
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "設定為在戰鬥中顯示於團隊框架的增益效果，例如自身施放的持續治療效果。"
L["Buffs that can be right-click cancelled."] = "可被右鍵點選取消的增益"
L["Buffs that cannot be cancelled by the player."] = "無法被玩家取消的增益"
L["Buffs to Check (Manual Mode)"] = "要檢查的增益 (手動模式)"
--[[Translation missing --]]
--[[ L["Buffs:"] = "Buffs:"--]] 
L["Building: "] = "建構中："
L["Built-in Wizards"] = "內建精靈"
L["By Health %"] = "按生命值百分比"
L["Cancel"] = "取消"
L["Cancel Fade on Dispellable Debuff"] = "可驅散減益時取消淡出"
L["Cancelable"] = "可取消的增益"
--[[Translation missing --]]
--[[ L["Cannot change frame type during combat."] = "Cannot change frame type during combat."--]] 
L["Cannot delete Default profile."] = "無法刪除預設設定檔。"
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "框體未鎖定時無法禁用測試模式，請先鎖定框體。"
L["Cannot Edit"] = "無法編輯"
L["Cannot enter test mode during combat."] = "無法在戰鬥中進入測試模式。"
L["Cannot toggle arena mode during combat"] = "戰鬥中無法切換競技場模式"
L["Cannot toggle test mode during combat."] = "戰鬥中無法切換測試模式。"
L["Cannot unlock - container doesn't exist!"] = "無法解鎖 - 容器不存在！"
L["Cannot unlock - failed to create mover frame!"] = "無法解鎖 - 建立移動框體失敗！"
L["Cannot unlock frames during combat."] = "戰鬥中無法解鎖框體。"
L["Cannot use this action in combat."] = "戰鬥中無法使用此動作。"
L["Cast on DOWN"] = "按下時施法"
--[[Translation missing --]]
--[[ L["Cast on mouse down"] = "Cast on mouse down"--]] 
L["Categories"] = "類別"
L["Category Filters"] = "分類過濾"
L["CC effects like stuns, roots, and incapacitates."] = "例如昏迷、定身、癱瘓等群體控制效果。"
L["Center"] = "置中"
L["Center (Horizontal)"] = "置中 (水平)"
L["Center (Vertical)"] = "置中 (垂直)"
L["Center of Group"] = "分組置中"
--[[Translation missing --]]
--[[ L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L["Channel:"] = "Channel:"--]] 
L["Character"] = "角色"
--[[Translation missing --]]
--[[ L["Character / text"] = "Character / text"--]] 
L["Character Import"] = "角色匯入"
--[[Translation missing --]]
--[[ L["Chase"] = "Chase"--]] 
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "決定 DandersFrames 如何讀取增益效果、減益效果、防禦性技能以及用於驅散檢測的光環資料。"
L["Choose Icon"] = "選擇圖示"
L["Choose whether to enable the frame border overlay."] = "選擇是否啟用框體邊框覆蓋層。"
L["Choose which groups to display."] = "選擇要顯示的分組"
L["Clamp Mode"] = "限制模式"
L["Class"] = "職業"
L["Class Color"] = "職業顏色"
L["Class Color Alpha"] = "職業顏色透明度"
L["Class Colors"] = "職業顏色"
L["Class Filter"] = "職業過濾"
L["Class Power"] = "職業資源"
L["Class Power Pips"] = "職業資源點"
L["Class Priority"] = "職業優先順序"
L["Clear"] = "清除"
L["Clear All"] = "清除所有"
L["Clear All Bindings"] = "清除所有綁定"
L["Clear Blizzard Bindings"] = "清除暴雪綁定"
L["Clear Log"] = "清除日誌"
--[[Translation missing --]]
--[[ L["Cleared %d override(s) from layout \"%s\":"] = "Cleared %d override(s) from layout \"%s\":"--]] 
--[[Translation missing --]]
--[[ L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."--]] 
L["Click"] = "點選"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "點選佈局旁的 %s編輯設定%s 按鈕，這會跳轉至一個頂部帶有一個編輯提示資訊的選項卡，以此讓你進行自訂。在編輯過程中，你所做的任何更改都將僅作為該佈局的設定進行儲存。"
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "完成編輯後，請點選 %s退出編輯%s 按鈕。你的自訂設定將儲存至佈局設定中。如果你將某個設定恢復至與全域設定一致的狀態，那麼該自訂設定將自動被移除。"
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "點選色塊開啟顏色選擇器，這些設定在小隊和團隊框體間共享"
L["Click a setting to link it to your wizard"] = "點選設定項以將其連結到你的精靈"
L["Click item slot to bind"] = "點選物品欄位綁定"
L["Click macro to bind"] = "點選巨集綁定"
L["Click or drag a spell onto the frame to place it"] = "點選或拖曳法術到框體上以放置"
L["Click spell to bind"] = "點選法術綁定"
L["Click to bind..."] = "點選綁定..."
L["Click to cycle through steps"] = "點選以循環切換步驟"
L["Click to edit"] = "點選編輯"
L["Click to edit range"] = "點選編輯距離"
--[[Translation missing --]]
--[[ L["Click to open settings"] = "Click to open settings"--]] 
L["Click to set branch target"] = "點選以設定分支目標"
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[點擊同步小隊與團隊的 %s 設定。
其中一種模式的變更會自動套用到另一種。 ]=]
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = "點選以同步 小隊 & 團隊 %s 設定。在一個模式中所做的更改將會自動應用到另一個模式中。"
L["Click to toggle"] = "點選以切換"
L["Click-cast profile: %s"] = "點選施法設定檔：%s"
L["Click-Casting"] = "點選施法"
L["Click-Casting Addon Conflict"] = "點選施法插件衝突"
--[[Translation missing --]]
--[[ L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."--]] 
L["Click-Through Icons"] = "點選穿透圖示"
L["Clip Border to Frame"] = "將邊框裁切至框體範圍"
--[[Translation missing --]]
--[[ L["Clip Health Bar"] = "Clip Health Bar"--]] 
L["Close"] = "關閉"
L["Color"] = "顏色"
L["Color and opacity of the empty/inactive pips."] = "空/未啟用資源點的顏色和透明度"
L["Color Bar by Duration"] = "依持續時間為長條上色"
--[[Translation missing --]]
--[[ L["Color by Aura Type"] = "Color by Aura Type"--]] 
L["Color by Dispel Type"] = "按驅散型別著色"
L["Color by Time"] = "依時間上色"
L["Color by Time Remaining"] = "按剩餘時間著色"
L["Color Duration by Time"] = "依時間為持續時間文字上色"
L["Color Mode"] = "顏色模式"
L["Color Name Text"] = "名稱文字顏色"
L["Color Picker"] = "顏色選擇器"
L["Color shown when in combat to indicate the handle is locked."] = "戰鬥中顯示的顏色，用來表示把手已鎖定。"
L["Colors"] = "顏色"
L["Column Growth"] = "列增長"
L["Column Spacing"] = "欄間距"
L["Columns"] = "列"
L["Columns Grow From"] = "列增長方向"
L["Combat"] = "戰鬥"
L["Combat Color"] = "戰鬥顏色"
--[[Translation missing --]]
--[[ L["Combat Icon"] = "Combat Icon"--]] 
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "戰鬥限制: 所有分組不會更新戰鬥中加入的新玩家"
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "戰鬥限制: 你的隊伍不會更新戰鬥中加入的新玩家"
L["Combat Mode"] = "戰鬥生效模式"
L["Combat Only"] = "僅戰鬥中"
--[[Translation missing --]]
--[[ L["Compact"] = "Compact"--]] 
L["Compatible (%d)"] = "相容 (%d)"
L["Compatible Bindings"] = "相容的綁定"
L["Compatible Only"] = "僅顯示相容項目"
--[[Translation missing --]]
--[[ L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."--]] 
L["Confirm"] = "確認"
L["Console"] = "控制檯"
L["Container"] = "容器"
--[[Translation missing --]]
--[[ L["Contains"] = "Contains"--]] 
--[[Translation missing --]]
--[[ L["Contains: matches any character whose name contains this text."] = "Contains: matches any character whose name contains this text."--]] 
--[[Translation missing --]]
--[[ L["Content"] = "Content"--]] 
L["Content type filters configured in Party tab."] = "內容型別過濾器在小隊標籤中設定"
L["Content Types"] = "內容型別"
L["Content:"] = "內容："
L["Controls Blizzard's debuff filtering (affects our display too)."] = "控制暴雪的減益過濾 (也影響我們的顯示)"
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "控制在直接光環模式下，多個防禦圖示的排列方式。"
L["Copied %d settings from %s to %s."] = "已將 %d 項設定從 %s 複製到 %s。"
L["Copied settings from %s to %s."] = "已將設定從 %s 複製到 %s。"
L["Copies these settings from %s to %s."] = "將本欄目下的設定從 %s 複製到 %s。"
L["Copy"] = "複製"
L["Copy %s Settings"] = "複製%s設定"
L["Copy %s settings to %s?"] = "要將 %s 設定複製到 %s 嗎？"
L["Copy all settings between Party and Raid modes."] = "在小隊和團隊模式之間複製所有設定"
L["COPY APPEARANCE FROM"] = "從以下來源複製外觀"
L["Copy Layout"] = "複製佈局"
L["Copy Settings"] = "複製設定"
L["Copy Settings to %s"] = "複製設定到 %s"
L["Copy the string below to share this wizard:"] = "複製下方設定字串進行分享:"
L["Copy this string to share your profile:"] = "複製以下字串以分享你的設定檔："
L["Copy To"] = "複製到"
L["Copy to Clipboard"] = "複製到剪貼簿"
L["Copy to Party"] = "複製到小隊"
L["Copy to Raid"] = "複製到團隊"
--[[Translation missing --]]
--[[ L["Corner Length"] = "Corner Length"--]] 
L["Corners Only"] = "僅邊角"
--[[Translation missing --]]
--[[ L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Covers both normal debuffs and boss debuffs (private auras). Limited customisation."--]] 
L["Create"] = "建立"
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "建立並管理設定精靈，引導使用者完成插件設定。精靈可透過匯入/匯出字串與他人分享。"
L["Create Custom Macro"] = "建立自訂巨集"
L["Create Empty"] = "建立空白設定檔"
L["Create Layout"] = "建立佈局"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "在不同遊戲內容、不同玩家人數的情況下建立獨立的佈局。該佈局僅儲存與全域設定不同的設定——其他所有內容均自動繼承。"
L["Create Macro"] = "建立巨集"
L["Create New Profile"] = "建立新設定檔"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "建立獨立框體組以固定特定玩家如坦克、治療或關鍵團隊成員，從隊伍花名冊拖動玩家新增"
L["Created new profile: %s"] = "已建立新設定檔：%s"
--[[Translation missing --]]
--[[ L["Crisp Font Rendering (SDF)"] = "Crisp Font Rendering (SDF)"--]] 
L["Crowd Control"] = "群體控制"
L["Current / Max"] = "目前 / 最大"
L["Current Health"] = "目前生命值"
--[[Translation missing --]]
--[[ L["Current HP"] = "Current HP"--]] 
--[[Translation missing --]]
--[[ L["Current Power"] = "Current Power"--]] 
L["Current Profile"] = "目前設定檔"
L["CURRENT STATUS"] = "目前狀態"
--[[Translation missing --]]
--[[ L["Currently can't track: %s"] = "Currently can't track: %s"--]] 
L["Currently: Percent. Click for Seconds."] = "目前：百分比。點選切換為秒數。"
L["Currently: Seconds. Click for Percent."] = "目前：秒數。點選切換為百分比。"
L["Curse"] = "詛咒"
L["Cursor"] = "游標"
L["Custom"] = "自訂"
L["Custom Border"] = "自訂邊框"
L["Custom buff and frame effect indicators"] = "自訂增益和框體效果指示器"
L["Custom Color"] = "自訂顏色"
L["Custom Dead Background"] = "自訂死亡背景"
L["Custom Dispel Colors"] = "自訂驅散顏色"
L["Custom Health Color"] = "自訂生命值顏色"
L["Custom Macro"] = "自訂巨集"
L["Custom Sound Path"] = "自訂聲音路徑"
L["Custom Spell ID"] = "自訂法術 ID"
--[[Translation missing --]]
--[[ L["Custom Static Text"] = "Custom Static Text"--]] 
L["Customise"] = "自訂"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "自訂 DandersFrames 中使用的職業顏色，更改應用於生命條、名字文字、邊框和所有其他職業著色元素"
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "按能量型別自訂資源條顏色，在小隊和團隊框體間共享"
L["Cut"] = "剪下"
L["Cycle Next CC Profile"] = "切換到下一個 CC 設定檔"
L["Cycle Next Profile"] = "切換到下一個設定檔"
L["Damage"] = "傷害"
--[[Translation missing --]]
--[[ L["Damager"] = "Damager"--]] 
L["DandersFrames Auto-Profile Overrides:"] = "DandersFrames 自動設定檔覆寫："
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
L["Darken Amount"] = "變暗程度"
L["Darken Behind Gradient"] = "漸變後方變暗"
L["Darken Effect"] = "變暗效果"
L["Dashed Border"] = "虛線邊框"
--[[Translation missing --]]
--[[ L["Dead"] = "Dead"--]] 
--[[Translation missing --]]
--[[ L["Dead / Offline / Ghost"] = "Dead / Offline / Ghost"--]] 
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "已死亡 + 戰鬥中：施放戰復（復生等技能）"
L["Dead + Out of combat: Cast Mass Res or normal Res"] = "已死亡 + 戰鬥外：施放群體復活或單體復活"
L["Dead Background Color"] = "死亡背景顏色"
L["Dead/Offline Fading"] = "死亡/離線淡出"
L["Death Knight"] = "死亡騎士"
--[[Translation missing --]]
--[[ L["Debuff Bar"] = "Debuff Bar"--]] 
L["DEBUFF BLACKLIST"] = "減益黑名單"
L["Debuff Filters"] = "減益過濾器"
L["Debuff Icon"] = "減益圖示"
L["Debuff Icons"] = "減益圖示"
L["Debuff Icons Click-Through"] = "減益圖示點選穿透"
L["Debuff Tooltips"] = "減益滑鼠提示"
L["Debuffs"] = "減益"
L["Debuffs relevant during combat in a raid context."] = "團隊情境下戰鬥中相關的減益效果。"
L["Debuffs relevant in a raid context."] = "團隊情境下相關的減益效果。"
--[[Translation missing --]]
--[[ L["Debuffs your current character can dispel."] = "Debuffs your current character can dispel."--]] 
--[[Translation missing --]]
--[[ L["Debuffs:"] = "Debuffs:"--]] 
L["Debug"] = "除錯"
L["Debug Console"] = "除錯控制檯"
L["Debug Log Export (Filtered)"] = "除錯日誌匯出（已篩選）"
L["Debug logging %s"] = "除錯日誌記錄 %s"
L["Debug mode %s"] = "除錯模式 %s"
L["Debug Mode (print to chat)"] = "除錯模式 (輸出到聊天)"
--[[Translation missing --]]
--[[ L["Decimal Places"] = "Decimal Places"--]] 
L["Deduplication"] = "去重"
--[[Translation missing --]]
--[[ L["Default"] = "Default"--]] 
L["Default (Slot Order)"] = "預設（欄位順序）"
L["Default Frame Level"] = "預設框體層級"
L["Default Frame Strata"] = "預設框架層級"
L["Default Icon Size"] = "預設圖示大小"
L["Default Scale"] = "預設縮放"
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "來自其他玩家的防禦性增益，例如 痛苦壓制 或 神聖犧牲。"
L["Defensive Icon"] = "防禦圖示"
L["Defensive Icon Alpha"] = "防禦圖示透明度"
L["Defensive Icon Click-Through"] = "防禦圖示點選穿透"
L["Defensive Icon Tooltips"] = "防禦圖示滑鼠提示"
L["Defensives"] = "防禦技能"
L["Del"] = "刪除"
L["Delete"] = "刪除"
L["Delete Current Profile"] = "刪除目前設定檔"
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[刪除匯入的巨集「%s」？
所有使用此巨集的綁定都將被移除。

(原有的魔獸世界巨集不會受到影響)]=]
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[刪除匯入的巨集「%s」？
所有使用此巨集的綁定都將被移除。

(原有的魔獸世界巨集不會受到影響)]=]
L["Delete Layout"] = "刪除佈局"
L["Delete layout \"%s\"?"] = "刪除佈局 \"%s\"？"
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[刪除巨集「%s」？
所有使用此巨集的綁定都將被移除。]=]
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[刪除巨集「%s」？
所有使用此巨集的綁定都將被移除。]=]
--[[Translation missing --]]
--[[ L["Delete preset \"%s\"? Anything using it reverts to Default."] = "Delete preset \"%s\"? Anything using it reverts to Default."--]] 
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[確定要刪除設定檔「%s」？
此操作無法撤銷。]=]
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[刪除設定檔 '%s'？

此操作無法復原。]=]
L["Delete Step"] = "刪除步驟"
--[[Translation missing --]]
--[[ L["Delete Text Element"] = "Delete Text Element"--]] 
--[[Translation missing --]]
--[[ L["Delete this text element?"] = "Delete this text element?"--]] 
L["Deleted profile: %s"] = "已刪除設定檔：%s"
L["Demon Hunter"] = "惡魔獵手"
L["Desaturate When Missing"] = "缺少時去除飽和度"
L["Description"] = "描述"
L["Description (optional)"] = "描述（可選）"
--[[Translation missing --]]
--[[ L["Detailed"] = "Detailed"--]] 
--[[Translation missing --]]
--[[ L["DF Dash"] = "DF Dash"--]] 
--[[Translation missing --]]
--[[ L["DF Pulsate"] = "DF Pulsate"--]] 
L["Dialog"] = "對話方塊"
L["Direct API"] = "直接 API"
L["Direction"] = "方向"
--[[Translation missing --]]
--[[ L["Disable"] = "Disable"--]] 
L["Disable (set to false)"] = "停用（設為 false）"
--[[Translation missing --]]
--[[ L["Disable Blizzard Party Frames"] = "Disable Blizzard Party Frames"--]] 
--[[Translation missing --]]
--[[ L["Disable Blizzard Raid Frames"] = "Disable Blizzard Raid Frames"--]] 
L["Disable Buffs"] = "停用增益"
L["Disable in Combat"] = "戰鬥中禁用"
--[[Translation missing --]]
--[[ L["Disable in PvP"] = "Disable in PvP"--]] 
--[[Translation missing --]]
--[[ L["Disable Only While Flying"] = "Disable Only While Flying"--]] 
--[[Translation missing --]]
--[[ L["Disable only while flying"] = "Disable only while flying"--]] 
L["Disable Overlay"] = "停用覆蓋層"
--[[Translation missing --]]
--[[ L["Disable Test Mode"] = "Disable Test Mode"--]] 
L["Disable While Mounted"] = "騎乘時停用"
L["Disable while mounted/flying"] = "騎乘/飛行時禁用"
L["Disabled"] = "已禁用"
L["disabled"] = "已停用"
--[[Translation missing --]]
--[[ L["Disabled — WoW API Change"] = "Disabled — WoW API Change"--]] 
--[[Translation missing --]]
--[[ L["Discovered"] = "Discovered"--]] 
L["Disease"] = "疾病"
L["Dispel Detection"] = "驅散偵測"
L["Dispel Overlay"] = "驅散覆蓋層"
L["Dispel Overlay Alpha"] = "驅散覆蓋層透明度"
--[[Translation missing --]]
--[[ L["Dispel Overlays"] = "Dispel Overlays"--]] 
L["Dispel Type Colors"] = "驅散型別顏色"
L["Dispel Type Icon"] = "驅散型別圖示"
L["Dispellable By Me"] = "我可驅散的"
--[[Translation missing --]]
--[[ L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."--]] 
L["Display"] = "顯示"
L["Display labels above or beside each raid group."] = "在每個團隊分組上方或旁邊顯示標籤"
L["Display Mode"] = "顯示模式"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "在玩家框體上以彩色資源點顯示職業特有資源 (神聖能量、真氣、連擊點、靈魂碎片、奧術充能、精華)"
--[[Translation missing --]]
--[[ L["DND"] = "DND"--]] 
L["Done"] = "完成"
L["Don't show this warning again"] = "不再顯示此警告"
L["Down"] = "下"
L["DPS"] = "DPS"
L["Drag"] = "拖拽"
L["Drag to reorder groups. Top = first."] = "拖動重新排序分組，頂部 = 第一"
L["Drag to reorder. Top = first."] = "拖動重新排序，頂部 = 第一"
--[[Translation missing --]]
--[[ L["Draw above frame border"] = "Draw above frame border"--]] 
L["Drop on an anchor point to move %s"] = "放到錨點上以移動 %s"
L["Drop on an anchor point to place %s"] = "放到錨點上以放置 %s"
L["Druid"] = "德魯伊"
L["Dungeons"] = "地下城"
L["Duplicate"] = "複製"
L["Duplicate Current"] = "複製目前設定檔"
L["Duplicated profile '%s' to '%s'."] = "已將設定檔「%s」複製為「%s」。"
L["Duration"] = "持續時間"
L["Duration & stack display"] = "持續時間與層數顯示"
L["Duration Anchor"] = "持續時間錨點"
L["Duration Color"] = "持續時間顏色"
L["Duration Font"] = "持續時間字型"
L["Duration in seconds for the Pull Timer quick action."] = "拉怪計時器快速動作的持續時間（秒）。"
L["Duration Offset X"] = "持續時間 X 偏移"
L["Duration Offset Y"] = "持續時間 Y 偏移"
L["Duration Outline"] = "持續時間描邊"
L["Duration Position"] = "持續時間位置"
L["Duration Scale"] = "持續時間縮放"
L["Duration Text"] = "持續時間文字"
L["Duration Text Color"] = "持續時間文字顏色"
L["Echo to Chat"] = "輸出到聊天"
L["Edge Glow (All Sides)"] = "邊緣發光 (四周)"
L["Edit"] = "編輯"
L["Edit Binding"] = "編輯綁定"
L["Edit Copy"] = "編輯副本"
L["Edit Layout Range"] = "編輯佈局範圍"
L["Edit Macro"] = "編輯巨集"
L["Edit Settings"] = "編輯設定"
L["Edit Steps"] = "編輯步驟"
L["Editing"] = "編輯中"
L["Editing:"] = "編輯中:"
L["Editing: %s"] = "編輯中：%s"
L["Effects"] = "視聽效果"
--[[Translation missing --]]
--[[ L["Ellipsis"] = "Ellipsis"--]] 
L["Ellipsis (...)"] = "省略號 (...)"
L["Enable"] = "啟用"
L["Enable (set to true)"] = "啟用（設為 true）"
L["Enable AFK Icon"] = "啟用暫離圖示"
--[[Translation missing --]]
--[[ L["Enable Alert When Expiring"] = "Enable Alert When Expiring"--]] 
L["Enable Aura Designer"] = "啟用光環設計器"
--[[Translation missing --]]
--[[ L["Enable BG Carrier Icon"] = "Enable BG Carrier Icon"--]] 
L["Enable Binding Tooltips"] = "啟用綁定提示框"
L["Enable Boss Debuffs"] = "啟用首領減益"
L["Enable Buff Tooltips"] = "啟用增益滑鼠提示"
L["Enable Buffs"] = "啟用增益"
L["Enable Class Power Pips"] = "啟用職業資源點"
--[[Translation missing --]]
--[[ L["Enable Combat Icon"] = "Enable Combat Icon"--]] 
L["Enable Custom Sorting"] = "啟用自訂排序"
L["Enable Dead Fade"] = "啟用死亡淡出"
L["Enable Debuff Tooltips"] = "啟用減益滑鼠提示"
L["Enable Debug Logging"] = "啟用除錯日誌"
L["Enable Defensive Icon"] = "啟用防禦圖示"
L["Enable Defensive Icon Tooltips"] = "啟用防禦圖示滑鼠提示"
L["Enable Dispel Overlay"] = "啟用驅散覆蓋層"
L["Enable Element-Specific Alpha"] = "啟用元素特定透明度"
--[[Translation missing --]]
--[[ L["Enable Expiring"] = "Enable Expiring"--]] 
L["Enable Expiring Indicators"] = "啟用即將過期指示器"
L["Enable Frame Border Overlay"] = "啟用框體邊框覆蓋層"
L["Enable Frame Tooltips"] = "啟用框體滑鼠提示"
L["Enable Group Labels"] = "啟用分組標籤"
L["Enable Heal Prediction"] = "啟用治療預測"
L["Enable Health Threshold Fade"] = "啟用生命閾值淡出"
L["Enable Leader Icon"] = "啟用隊長圖示"
L["Enable Missing Buff Icon"] = "啟用缺失增益圖示"
--[[Translation missing --]]
--[[ L["Enable Missing Trigger"] = "Enable Missing Trigger"--]] 
--[[Translation missing --]]
--[[ L["Enable Nicknames"] = "Enable Nicknames"--]] 
L["Enable Offscreen Nameplates"] = "啟用螢幕外姓名板"
L["Enable Overlay"] = "啟用覆蓋層"
--[[Translation missing --]]
--[[ L["Enable Party Frames"] = "Enable Party Frames"--]] 
L["Enable Permanent Mover"] = "啟用常駐移動器"
L["Enable Personal Targeted Spells"] = "啟用個人目標法術"
L["Enable Pet Frames"] = "啟用寵物框體"
L["Enable Phased Icon"] = "啟用跨位面圖示"
L["Enable Raid Auto-Switching Layouts"] = "啟用團隊模式自動切換佈局"
--[[Translation missing --]]
--[[ L["Enable Raid Frames"] = "Enable Raid Frames"--]] 
L["Enable Raid Role Icon"] = "啟用團隊角色圖示"
L["Enable Raid Target Icon"] = "啟用團隊標記圖示"
L["Enable Ready Check Icon"] = "啟用就位確認圖示"
L["Enable Resource Bar"] = "啟用資源條"
L["Enable Resurrection Icon"] = "啟用復活圖示"
L["Enable Resurrection Icon Tooltips"] = "啟用復活圖示滑鼠提示"
L["Enable Sound Alert"] = "啟用聲音警告"
L["Enable Spec Auto-Switch"] = "啟用專精自動切換"
L["Enable Status Text"] = "啟用狀態文字"
L["Enable Summon Icon"] = "啟用召喚圖示"
--[[Translation missing --]]
--[[ L["Enable Target Marker Icon"] = "Enable Target Marker Icon"--]] 
L["Enable Targeted Spells"] = "啟用目標法術"
--[[Translation missing --]]
--[[ L["Enable Test Mode"] = "Enable Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Enable Text Designer"] = "Enable Text Designer"--]] 
L["Enable the checkbox above to use"] = "請啟用上方的核取方塊以使用"
L["Enable Vehicle Icon"] = "啟用載具圖示"
L["enabled"] = "已啟用"
L["Enabled"] = "啟用"
--[[Translation missing --]]
--[[ L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "Enabled filters are combined â buffs matching any selected filter will be shown."--]] 
--[[Translation missing --]]
--[[ L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "Enabled filters are combined â debuffs matching any selected filter will be shown."--]] 
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[開啓：玩家按團隊小組 (1-8) 組織。
停用：所有玩家置於一個平鋪網格中。]=]
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[啟用: 玩家按團隊分組 (1-8) 組織。
禁用: 所有玩家在一個平鋪網格中。]=]
--[[Translation missing --]]
--[[ L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=]--]] 
L["End"] = "末尾"
L["END"] = "結束"
L["End (Right/Bottom)"] = "末尾 (右/下)"
L["End of Group"] = "分組末尾"
--[[Translation missing --]]
--[[ L["Ends with"] = "Ends with"--]] 
--[[Translation missing --]]
--[[ L["Ends with: matches any character whose name ends with this text."] = "Ends with: matches any character whose name ends with this text."--]] 
L["Energy"] = "能量"
L["Enter a layout name"] = "輸入佈局名稱"
L["Enter a profile name"] = "輸入一個佈局名稱"
L["Enter a spell name above..."] = "在上方輸入法術名稱..."
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "輸入任意法術 ID 進行距離檢查，按回車應用，留空使用下拉選擇"
L["Enter name for copy of '%s':"] = "輸入「%s」副本的名稱："
L["Enter new name for '%s':"] = "輸入「%s」的新名稱："
L["Enter new profile name:"] = "輸入新設定檔名稱："
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "輸入 WoW 材質路徑 (副檔名會自動去除)，留空則使用 DF 圖示作為備選"
L["Errors Only"] = "僅錯誤"
L["Evoker"] = "喚魔師"
--[[Translation missing --]]
--[[ L["Exact name"] = "Exact name"--]] 
--[[Translation missing --]]
--[[ L["Exact: matches only this character. Add a realm as Name-Realm."] = "Exact: matches only this character. Add a realm as Name-Realm."--]] 
--[[Translation missing --]]
--[[ L["Exclude Self"] = "Exclude Self"--]] 
L["Exit Editing"] = "退出編輯"
--[[Translation missing --]]
--[[ L["Expand sections to toggle features. Click label text to jump to its settings page."] = "Expand sections to toggle features. Click label text to jump to its settings page."--]] 
L["Expire Alert"] = "過期警告"
L["Expiring"] = "過期提醒"
L["Expiring Alpha"] = "即將到期透明度"
L["Expiring Alpha Override"] = "即將到期透明度覆寫"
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
L["Expiring Color"] = "過期顏色"
L["Expiring Color Override"] = "過期時進行著色覆蓋"
--[[Translation missing --]]
--[[ L["Expiring Effects"] = "Expiring Effects"--]] 
--[[Translation missing --]]
--[[ L["Expiring Fill Color"] = "Expiring Fill Color"--]] 
L["Expiring Indicator"] = "即將過期指示器"
L["Expiring indicator tracks the trigger with the least time remaining."] = "即將到期指示器追蹤剩餘時間最少的觸發條件。"
L["Expiring indicator tracks the trigger with the most time remaining."] = "即將到期指示器追蹤剩餘時間最多的觸發條件。"
L["Expiring Threshold (%)"] = "過期閾值 (%)"
L["Expiring Threshold (seconds)"] = "過期閾值 (秒)"
L["Export"] = "匯出"
L["Export failed. Please try again or check for errors."] = "匯出失敗，請重試或檢查是否有錯誤。"
L["Export Settings"] = "匯出設定"
L["Export Wizard"] = "匯出精靈"
L["External"] = "外部"
L["External Defensives"] = "外部防禦技能"
--[[Translation missing --]]
--[[ L["Faction"] = "Faction"--]] 
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "當單位生命值高於設定閾值時淡出框體或元素 (例如 100% 或 80%)"
--[[Translation missing --]]
--[[ L["Fade Out Duration"] = "Fade Out Duration"--]] 
L["Fading"] = "淡出"
--[[Translation missing --]]
--[[ L["Favourite"] = "Favourite"--]] 
--[[Translation missing --]]
--[[ L["FD"] = "FD"--]] 
L["Fill Color"] = "填充顏色"
L["Fill Direction"] = "填充方向"
L["Fill Pulsate"] = "填充脈動"
L["Finish"] = "完成"
L["First question"] = "第一個問題"
L["First Unit"] = "第一個單位"
L["Fixed at 20 players (Mythic)"] = "固定為 20 人（史詩）"
--[[Translation missing --]]
--[[ L["Flash"] = "Flash"--]] 
L["Flat Grid Settings"] = "平鋪網格設定"
L["Floating Bar"] = "浮動條"
L["Floating Bar Anchor"] = "浮動條錨點"
L["Floating Bar Position"] = "浮動條位置"
L["Focus"] = "集中值"
L["Font"] = "字型"
L["Font Outline"] = "字型描邊"
L["Font Settings"] = "字型設定"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "以文字顯示的圖示的字型設定 (召喚、復活、暫離等)"
L["Font Size"] = "字型大小"
--[[Translation missing --]]
--[[ L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."--]] 
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "用於需要 @cursor、@mouseover 等的物品/巨集，會佔用按鍵綁定並阻止動作條使用"
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "適用於姓名板與世界單位。%s無法與動作條綁定共用。%s"
--[[Translation missing --]]
--[[ L["Format"] = "Format"--]] 
L["Frame"] = "框體"
L["Frame Alpha"] = "框體透明度"
L["Frame Alpha (Above Threshold)"] = "框體透明度 (高於閾值)"
L["Frame Alpha (Out of Range)"] = "框體透明度 (超出距離)"
L["Frame Border Overlay"] = "框體邊框覆蓋層"
--[[Translation missing --]]
--[[ L["Frame Count"] = "Frame Count"--]] 
L["Frame Display"] = "框體顯示"
L["Frame Growth"] = "框體增長"
L["Frame Height"] = "框體高度"
L["Frame Level"] = "框體層級"
L["Frame Level Offset"] = "框體層級偏移"
--[[Translation missing --]]
--[[ L["Frame Modes"] = "Frame Modes"--]] 
L["Frame opacity when health is above the threshold."] = "生命值高於閾值時的框體透明度"
L["Frame Padding"] = "框體內邊距"
L["FRAME PREVIEW"] = "框體預覽"
L["Frame Scale"] = "框體縮放"
L["Frame Size"] = "框體大小"
L["Frame Spacing"] = "框體間距"
L["Frame Strata"] = "框體層級"
--[[Translation missing --]]
--[[ L["Frame Style"] = "Frame Style"--]] 
L["Frame Tooltips"] = "框體滑鼠提示"
--[[Translation missing --]]
--[[ L["Frame Type"] = "Frame Type"--]] 
L["Frame Width"] = "框體寬度"
L["FRAME-LEVEL EFFECTS"] = "框體層級效果"
--[[Translation missing --]]
--[[ L["Frames & Layout"] = "Frames & Layout"--]] 
L["Frames centered on screen."] = "框體置於畫面中央。"
L["Frames Grow From"] = "框體增長方向"
L["Frames locked."] = "框體已鎖定。"
L["Frames unlocked. Drag to move, right-click to lock."] = "框體已解鎖。拖動可移動，右鍵鎖定。"
L["Frames: %s"] = "框體：%s"
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[偵測到 FrameSort 插件。啟用後可讓 FrameSort 控制框體排序。

%s實驗性功能：%s此功能為全新功能，可能無法在所有情境下完美運作，請回報任何問題。]=]
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[偵測到 FrameSort 插件。啟用後可讓 FrameSort 控制框體排序。

%s實驗性功能：%s此功能為新功能，在所有情境下可能未盡完美，如有問題請回報。]=]
L["FrameSort Integration"] = "FrameSort 整合"
--[[Translation missing --]]
--[[ L["Friendly Boss NPCs"] = "Friendly Boss NPCs"--]] 
L["Friendly Only"] = "僅友方目標"
--[[Translation missing --]]
--[[ L["Friends"] = "Friends"--]] 
--[[Translation missing --]]
--[[ L["Full"] = "Full"--]] 
--[[Translation missing --]]
--[[ L["Full customisation. Does not cover boss debuffs (private auras)."] = "Full customisation. Does not cover boss debuffs (private auras)."--]] 
L["Full Frame"] = "整個框體"
L["Fully Combat Safe: Frames will update normally during combat."] = "完全戰鬥安全: 框體在戰鬥中正常更新"
L["Fury"] = "惡魔之怒"
L["G1"] = "G1"
--[[Translation missing --]]
--[[ L["Gaining Aggro Text"] = "Gaining Aggro Text"--]] 
L["Game Default"] = "遊戲預設"
L["Gap Between Pips"] = "資源點間距"
L["General"] = "常規"
L["General Import"] = "一般匯入"
L["Generate Export String"] = "生成設定檔字串"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "取得自己獨立的邊框覆蓋層。多個自訂邊框可同時顯示。"
--[[Translation missing --]]
--[[ L["Ghost"] = "Ghost"--]] 
L["Global"] = "全域"
--[[Translation missing --]]
--[[ L["Global Defaults"] = "Global Defaults"--]] 
L["Global Font Settings"] = "全域字型設定"
L["Global Fonts"] = "全域字型"
L["Global Keybind:"] = "全域按鍵綁定:"
L["Glow"] = "發光"
L["Glow (ADD)"] = "發光 (ADD)"
L["Glow Alpha"] = "發光透明度"
L["Glow Color"] = "發光顏色"
L["Glow Style"] = "發光樣式"
L["Go Back"] = "返回"
L["Goes to: %s"] = "前往：%s"
L["Gradient"] = "漸變"
L["Gradient Color Alpha"] = "漸變顏色透明度"
--[[Translation missing --]]
--[[ L["Gradient Direction"] = "Gradient Direction"--]] 
--[[Translation missing --]]
--[[ L["Gradient End Colour"] = "Gradient End Colour"--]] 
L["Gradient Intensity"] = "漸變強度"
L["Gradient Opacity"] = "漸變不透明度"
L["Gradient Position"] = "漸變位置"
L["Gradient Size"] = "漸變大小"
--[[Translation missing --]]
--[[ L["Gradient Start Colour"] = "Gradient Start Colour"--]] 
L["Grid"] = "網格"
--[[Translation missing --]]
--[[ L["Grid Alignment"] = "Grid Alignment"--]] 
L["Grid Layout"] = "網格佈局"
--[[Translation missing --]]
--[[ L["Grid Size"] = "Grid Size"--]] 
L["Group"] = "分組"
L["Group 1"] = "分組 1"
--[[Translation missing --]]
--[[ L["Group Alignment"] = "Group Alignment"--]] 
L["Group Display Order"] = "分組顯示順序"
L["Group Labels"] = "分組標籤"
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[群組標籤在平面網格版面配置中無法使用。

請在框體設定中啟用「使用群組式版面配置」
以使用群組標籤。]=]
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[平鋪網格佈局中不可用分組標籤。

在框體設定中啟用「使用分組佈局」
以使用分組標籤。]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[群組標籤僅適用於團隊框體。

請使用設定面板頂部的切換開關切換至團隊模式
以設定群組標籤。]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[分組標籤僅適用於團隊框體。

使用設定面板頂部的切換按鈕
切換到團隊模式以設定分組標籤。]=]
L["Group Layout Settings"] = "分組佈局設定"
L["GROUP NAME"] = "群組名稱"
--[[Translation missing --]]
--[[ L["Group Number"] = "Group Number"--]] 
L["Group Position"] = "分組位置"
L["Group Roster"] = "隊伍名冊"
L["Group Settings"] = "分組設定"
L["Group Spacing"] = "分組間距"
L["Group Visibility"] = "分組可見性"
L["Group X Offset"] = "分組 X 偏移"
L["Group Y Offset"] = "分組 Y 偏移"
L["Groups Grow From"] = "分組增長方向"
L["Groups Per Column"] = "每欄群組數"
L["Groups Per Row"] = "每行群組數"
L["Growth"] = "增長"
L["GROWTH"] = "生長方向"
L["Growth Direction"] = "增長方向"
L["GUI reset to default size, scale, and position."] = "介面已重置為預設大小、縮放與位置。"
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "引導式設定，協助設定哪些增益與減益效果會顯示在框體上。"
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "引導式設定，協助設定用於標示首領減益效果的框體邊框覆蓋層。"
--[[Translation missing --]]
--[[ L["Guild"] = "Guild"--]] 
L["Handle Color"] = "把手顏色"
L["Handle Height"] = "控制元件高度"
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "只有將滑鼠懸停在控制元件位置時可見，且擁有平滑的淡入淡出效果。"
L["Handle Position"] = "控制元件位置"
L["Handle Width"] = "控制元件寬度"
--[[Translation missing --]]
--[[ L["Has Aggro Text"] = "Has Aggro Text"--]] 
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[同時啟用多個點擊施法插件
可能導致衝突與非預期行為。

%s使用風險請自行承擔！%s]=]
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = "同時啟用多個點選施法插件可能會導致衝突和發生異常行為。%s請自行承擔風險！%s"
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = "遇到增益或減益效果的問題？執行精靈以獲取幫助。"
L["Heal Absorb"] = "治療吸收"
--[[Translation missing --]]
--[[ L["Heal Absorb Amount"] = "Heal Absorb Amount"--]] 
L["Heal Prediction"] = "治療預測"
L["Heal Prediction Color"] = "治療預測顏色"
L["Healer"] = "治療"
L["Healers"] = "治療"
L["Health"] = "生命"
L["Health Bar"] = "生命條"
L["Health Bar Alpha"] = "生命條透明度"
L["Health Bar Color"] = "生命條顏色"
L["Health Bar Texture"] = "生命條材質"
L["Health Deficit"] = "缺失生命值"
L["Health Format"] = "生命值格式"
L["Health Gradient"] = "生命值漸變"
L["Health Text"] = "生命值文字"
L["Health Text Alpha"] = "生命值文字透明度"
L["Health Text Anchor"] = "生命值文字錨點"
L["Health Text Color"] = "生命值文字顏色"
L["Health Threshold (%)"] = "生命閾值 (%)"
L["Health Threshold Fading"] = "生命閾值淡出"
L["Health X Offset"] = "生命值 X 偏移"
L["Health Y Offset"] = "生命值 Y 偏移"
L["Height"] = "高度"
L["Height / Thickness"] = "高度 / 厚度"
L["Here's what we'll set up:"] = "這將會進行設定："
L["Hidden"] = "隱藏"
L["Hide % Symbol"] = "隱藏百分比符號"
L["Hide Above (seconds)"] = "隱藏閾值 (秒)"
L["Hide Above Threshold"] = "剩餘時間大於閾值時隱藏"
--[[Translation missing --]]
--[[ L["Hide Auras"] = "Hide Auras"--]] 
L["Hide Blizzard Party Frames"] = "隱藏暴雪小隊框體"
L["Hide Blizzard Player Frame"] = "隱藏暴雪玩家框體"
L["Hide Blizzard Raid Frames"] = "隱藏暴雪團隊框體"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "若增益效果已顯示於防禦長條或光環編輯器中，則從增益長條隱藏。"
--[[Translation missing --]]
--[[ L["Hide Casts Targeting You"] = "Hide Casts Targeting You"--]] 
L["Hide Cooldown Swipe"] = "隱藏冷卻旋轉"
--[[Translation missing --]]
--[[ L["Hide Drag Overlay"] = "Hide Drag Overlay"--]] 
L["Hide duplicate buffs"] = "隱藏重複的增益"
L["Hide Duration Above Threshold"] = "超過閾值時隱藏持續時間"
--[[Translation missing --]]
--[[ L["Hide from Main Frames"] = "Hide from Main Frames"--]] 
--[[Translation missing --]]
--[[ L["Hide from Main Frames Tooltip"] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."--]] 
L["Hide Icon (Text Only)"] = "隱藏圖示（僅顯示文字）"
L["Hide in Combat"] = "戰鬥中隱藏"
--[[Translation missing --]]
--[[ L["Hide items when 0"] = "Hide items when 0"--]] 
--[[Translation missing --]]
--[[ L["Hide Legacy Text"] = "Hide Legacy Text"--]] 
--[[Translation missing --]]
--[[ L["Hide Mover"] = "Hide Mover"--]] 
--[[Translation missing --]]
--[[ L["Hide Out-of-Combat Casts"] = "Hide Out-of-Combat Casts"--]] 
L["Hide raid buffs from buff bar"] = "從增益欄隱藏團隊增益"
L["Hide Self from Party Frames"] = "從小隊框體中隱藏自己"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "在框體中隱藏特定的增益效果和減益效果。點選一個法術可加入至黑名單。被列入黑名單的光環將不會出現在增益效果條或光環設計器的指示器中。"
--[[Translation missing --]]
--[[ L["Hide Status Icons"] = "Hide Status Icons"--]] 
--[[Translation missing --]]
--[[ L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."--]] 
L["Hide Tooltip on Mouseover"] = "滑鼠移過時隱藏提示框"
--[[Translation missing --]]
--[[ L["Hide when 0"] = "Hide when 0"--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard party frames so they consume no performance."--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."--]] 
L["Hides Blizzard frames but keeps them active for aura filtering."] = "隱藏暴雪框體但保持其活躍以進行光環過濾"
L["Hides the default Blizzard player portrait and health bar."] = "隱藏預設的暴雪玩家頭像和生命條"
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "戰鬥中隱藏把手。若停用，把手會改變顏色以表示已鎖定。"
L["High"] = "高"
L["High Health (100%)"] = "滿血 (100%)"
L["High Threat (Yellow)"] = "高仇恨 (黃色)"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "數值越高，條渲染在更多元素之上，框體邊框在層級 10"
L["Highest Threat (Orange)"] = "最高仇恨 (橙色)"
L["Highlight"] = "高亮"
L["Highlight Color"] = "高亮顏色"
L["Highlight Dispellable"] = "高亮可驅散"
L["Highlight for User"] = "為使用者高亮顯示"
L["Highlight for user to configure"] = "高亮顯示供使用者設定"
L["Highlight Important Spells"] = "高亮重要法術"
L["Highlight Settings"] = "高亮設定"
L["Highlight Settings (comma-separated dbKeys)"] = "高亮設定（以逗號分隔的 dbKey）"
L["Highlight Style"] = "高亮樣式"
--[[Translation missing --]]
--[[ L["Highlight the bar when the enemy is casting at you."] = "Highlight the bar when the enemy is casting at you."--]] 
L["Highlighted Units"] = "高亮單位"
L["Highlights"] = "高亮"
L["Highlights: %s"] = "高亮: %s"
--[[Translation missing --]]
--[[ L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."--]] 
L["Horizontal"] = "水平"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "水平錨點從左到右排列資源點，左/右錨點沿框體側面垂直堆疊資源點"
L["Horizontal Spacing"] = "水平間距"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "水平: 玩家垂直堆疊，分組從左到右增長"
L["Hostile Only"] = "僅敵方目標"
L["Hover Highlight"] = "懸停高亮"
L["Hover Settings"] = "懸停設定"
L["How it works"] = "工作原理"
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "檢查距離的頻率 (秒)。越低=響應越快但 CPU 佔用越高。預設: 0.5秒"
L["How would you like to configure the filters?"] = "你希望如何設定過濾器？"
L["HP"] = "生命值"
--[[Translation missing --]]
--[[ L["HP Deficit"] = "HP Deficit"--]] 
--[[Translation missing --]]
--[[ L["HP Percent"] = "HP Percent"--]] 
L["Hunter"] = "獵人"
--[[Translation missing --]]
--[[ L["Hybrid"] = "Hybrid"--]] 
--[[Translation missing --]]
--[[ L["Hybrid Mode"] = "Hybrid Mode"--]] 
L["I understand, enable it"] = "我瞭解了，確定啟用"
L["I, II, III..."] = "I, II, III..."
L["Icon"] = "圖示"
--[[Translation missing --]]
--[[ L["Icon Effects"] = "Icon Effects"--]] 
L["Icon Height"] = "圖示高度"
L["Icon Offset X"] = "圖示偏移 X"
L["Icon Offset Y"] = "圖示偏移 Y"
L["Icon Opacity"] = "圖示不透明度"
L["Icon Position"] = "圖示位置"
L["Icon Ratio"] = "圖示比例"
L["Icon Size"] = "圖示大小"
L["Icon size, scale & border"] = "圖示大小、縮放與邊框"
L["Icon Spacing"] = "圖示間距"
L["Icon Style"] = "圖示樣式"
--[[Translation missing --]]
--[[ L["Icon Text Settings"] = "Icon Text Settings"--]] 
L["Icon Width"] = "圖示寬度"
L["Icons"] = "圖示"
L["Icons Alpha"] = "圖示透明度"
L["Icons Per Row"] = "每行圖示數"
--[[Translation missing --]]
--[[ L["Identity & Roster"] = "Identity & Roster"--]] 
L["Ignore"] = "忽略"
L["Ignore Full Health Fade"] = "滿血時忽略淡出"
L["Import"] = "匯入"
L["Import All"] = "全部匯入"
L["Import All (%d)"] = "全部匯入 (%d)"
L["Import Buffs Tab Defaults"] = "匯入增益分頁預設值"
L["Import Click Casting Profile"] = "匯入點選施法設定檔"
--[[Translation missing --]]
--[[ L["Import Current Text Settings"] = "Import Current Text Settings"--]] 
L["Import failed"] = "匯入失敗"
L["Import from Buffs Tab"] = "從增益分頁匯入"
L["Import Selected"] = "匯入所選設定檔項目"
L["Import Settings"] = "匯入設定"
L["Import String"] = "匯入字串"
L["Import Wizard"] = "匯入精靈"
L["Import WoW Macros"] = "匯入魔獸巨集"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "將你現有的增益分頁設定匯入作為所有光環的預設值。相容的設定將自動套用。"
L["Import/Export"] = "匯入/匯出"
L["Important Spells"] = "重要法術"
L["Important Spells Only"] = "僅重要法術"
L["Imported Profile"] = "已匯入的設定檔"
L["Imported!"] = "已匯入！"
L["In Combat Only"] = "僅戰鬥中"
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "在直接模式下，每個單位的所有啟用中大型與外部防禦技能都會顯示（不只一個）。可在防禦圖示頁面調整最大數量與佈局。"
--[[Translation missing --]]
--[[ L["in Hybrid or Blizzard mode."] = "in Hybrid or Blizzard mode."--]] 
--[[Translation missing --]]
--[[ L["In Range Text"] = "In Range Text"--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal"] = "Incoming Heal"--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal From Me Only"] = "Incoming Heal From Me Only"--]] 
L["Incompatible Bindings"] = "不相容的綁定"
L["Indicators"] = "指示器"
--[[Translation missing --]]
--[[ L["Indicators & Icons"] = "Indicators & Icons"--]] 
L["INFERRED TRACKING"] = "推測追蹤"
L["Info (All)"] = "資訊 (全部)"
L["Inherit (Frame)"] = "繼承（框體）"
--[[Translation missing --]]
--[[ L["Inherit (Global)"] = "Inherit (Global)"--]] 
--[[Translation missing --]]
--[[ L["Inherited value: %s"] = "Inherited value: %s"--]] 
--[[Translation missing --]]
--[[ L["In-Range / OOR Text"] = "In-Range / OOR Text"--]] 
L["Insanity"] = "狂亂值"
L["Inset"] = "內縮"
L["Inside (Bottom)"] = "內部 (底部)"
L["Inside (Top)"] = "內部 (頂部)"
L["Instanced / PvP"] = "副本 / PvP"
L["Integration"] = "整合"
L["Integration (advanced):"] = "整合（進階）："
L["Integrations"] = "整合"
L["Interrupt Settings"] = "打斷設定"
--[[Translation missing --]]
--[[ L["Interrupt Text"] = "Interrupt Text"--]] 
--[[Translation missing --]]
--[[ L["Interrupted Flash Duration"] = "Interrupted Flash Duration"--]] 
L["Interrupted Visual"] = "打斷視覺效果"
--[[Translation missing --]]
--[[ L["Interruptible Color"] = "Interruptible Color"--]] 
--[[Translation missing --]]
--[[ L["Interruptible First"] = "Interruptible First"--]] 
L["is secret-tracked"] = "為秘密追蹤值"
--[[Translation missing --]]
--[[ L["item"] = "item"--]] 
--[[Translation missing --]]
--[[ L["items"] = "items"--]] 
L["Items"] = "物品"
L["Join a raid group (2-5 players works best)"] = "加入團隊小組（建議 2-5 位玩家）"
--[[Translation missing --]]
--[[ L["Just Reload"] = "Just Reload"--]] 
L["Keep Buffs"] = "保留增益"
L["Keep when offline/left"] = "離線/離隊時保留"
--[[Translation missing --]]
--[[ L["Keep when offline/left Tooltip"] = "Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."--]] 
--[[Translation missing --]]
--[[ L["Label (optional)"] = "Label (optional)"--]] 
L["Label Color"] = "標籤顏色"
L["Label Format"] = "標籤格式"
L["Label Name"] = "標籤名稱"
L["Label Position"] = "標籤位置"
L["Label:"] = "標籤："
--[[Translation missing --]]
--[[ L["Language"] = "Language"--]] 
L["Last Unit"] = "最後一個單位"
--[[Translation missing --]]
--[[ L["Later"] = "Later"--]] 
L["Layout"] = "佈局"
L["Layout (Direct Mode)"] = "佈局（直接模式）"
L["Layout Direction"] = "佈局方向"
L["Layout Group"] = "佈局群組"
L["Layout Groups"] = "佈局組"
L["Layout Mode"] = "佈局模式"
L["Layout Name"] = "佈局名稱"
L["Layout:"] = "佈局："
L["Leader Icon"] = "隊長圖示"
L["Left"] = "左"
L["Left Click"] = "左鍵單擊"
L["Left Edge"] = "左側邊緣"
L["Left of Health Bar"] = "生命條左側"
L["Left of Owner"] = "主人左側"
L["Left of Party"] = "小隊左側"
L["Left of Raid"] = "團隊左側"
L["Left to Right"] = "從左到右"
L["Left-click to add/edit binding"] = "左鍵單擊以新增/修改綁定"
L["Left-click: Bind"] = "左鍵：綁定"
L["Let Masque Control Aura Borders"] = "讓 Masque 控制光環邊框"
L["Let me configure it myself"] = "讓我自己進行設定"
--[[Translation missing --]]
--[[ L["Level"] = "Level"--]] 
--[[Translation missing --]]
--[[ L["Limited Options"] = "Limited Options"--]] 
L["Line"] = "線條"
L["Link: %s"] = "連結：%s"
L["Linked Settings"] = "已連結的設定"
L["List"] = "列表"
--[[Translation missing --]]
--[[ L["Live Log"] = "Live Log"--]] 
--[[Translation missing --]]
--[[ L["Live Testing"] = "Live Testing"--]] 
L["Loading..."] = "載入中..."
L["LOADOUT ASSIGNMENTS"] = "配裝分配"
L["Loadout expects: %s"] = "配裝方案預期：%s"
L["Lock"] = "鎖定"
L["Lock Frames"] = "鎖定框體"
L["Lock Position"] = "鎖定位置"
--[[Translation missing --]]
--[[ L["Log entries: %d"] = "Log entries: %d"--]] 
L["Log Viewer"] = "日誌檢視器"
--[[Translation missing --]]
--[[ L["Logged Categories"] = "Logged Categories"--]] 
L["Loop Interval (sec)"] = "循環間隔（秒）"
L["Low"] = "低"
L["Low Health (0%)"] = "空血 (0%)"
L["Lunar Power"] = "星界能量"
L["Macro Options:"] = "巨集選項："
L["Macro Text:"] = "巨集文字:"
L["Macros"] = "巨集"
--[[Translation missing --]]
--[[ L["Maelstrom"] = "Maelstrom"--]] 
L["Mage"] = "法師"
L["Magic"] = "魔法"
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "主要減傷技能，比如聖盾術、寒冰屏障、樹皮術。"
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "使圖示可點選穿透以配合外部點選施法插件，DF 內建點選施法不需要"
L["Makes this binding work everywhere, consuming the keybind."] = "使此綁定在任何地方都能作用，並佔用該按鍵。"
L["Mana"] = "法力值"
L["Manage"] = "管理"
L["Manage Profiles"] = "管理設定檔"
L["Marching Ants"] = "虛線"
--[[Translation missing --]]
--[[ L["Mark nicknames"] = "Mark nicknames"--]] 
L["Mark of the Wild (Druid)"] = "野性印記 (德魯伊)"
--[[Translation missing --]]
--[[ L["Marker style"] = "Marker style"--]] 
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[未安裝 Masque 插件。

Masque 可讓您使用自訂材質為增益/減益圖示套用外觀。請從 CurseForge 安裝 Masque 以啟用此功能。]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[Masque 插件未安裝。

Masque 允許你用自訂材質美化增益/減益圖示。從 CurseForge 安裝 Masque 以啟用。]=]
L["Masque Integration"] = "Masque 整合"
--[[Translation missing --]]
--[[ L["Master"] = "Master"--]] 
--[[Translation missing --]]
--[[ L["Match"] = "Match"--]] 
L["Match Frame Height"] = "配合框體高度"
L["Match Frame Width"] = "配合框體寬度"
L["Match Health Bar Width/Height"] = "匹配生命條寬度/高度"
L["Match Owner Height"] = "匹配主人高度"
L["Match Owner Width"] = "匹配主人寬度"
L["Matched (not applied)"] = "已匹配（尚未套用）"
--[[Translation missing --]]
--[[ L["Max Bars"] = "Max Bars"--]] 
L["Max Buffs"] = "最大增益數"
L["Max Debuffs"] = "最大減益數"
L["Max Health"] = "最大生命值"
--[[Translation missing --]]
--[[ L["Max HP"] = "Max HP"--]] 
--[[Translation missing --]]
--[[ L["Max HP Reduction %"] = "Max HP Reduction %"--]] 
L["Max Icons"] = "最大圖示數"
L["Max Length (0=off)"] = "最大長度 (0=關閉)"
L["Max Log Entries"] = "最大日誌條目數"
L["Max Name Length"] = "最大名字長度"
L["Max Slots"] = "最大欄位數"
--[[Translation missing --]]
--[[ L["Max Text Width"] = "Max Text Width"--]] 
L["Medium"] = "中"
L["Medium Health (50%)"] = "半血 (50%)"
L["Melee DPS"] = "近戰DPS"
--[[Translation missing --]]
--[[ L["Members"] = "Members"--]] 
L["MEMBERS"] = "成員"
L["Min Stacks to Show"] = "顯示的最小層數"
--[[Translation missing --]]
--[[ L["Minimal"] = "Minimal"--]] 
--[[Translation missing --]]
--[[ L["Minimap"] = "Minimap"--]] 
L["Minimum Log Level"] = "最低日誌級別"
--[[Translation missing --]]
--[[ L["Missing Buff"] = "Missing Buff"--]] 
L["Missing Buff Alpha"] = "缺失增益透明度"
L["Missing Buffs"] = "缺失增益"
L["Missing Health"] = "已損失的生命值"
L["Missing Health Alpha"] = "缺失生命值透明度"
L["Missing Health Color"] = "缺失生命值顏色"
L["Missing Health Only"] = "僅缺失生命值"
L["Missing Health Texture"] = "缺失生命值材質"
--[[Translation missing --]]
--[[ L["Missing Trigger"] = "Missing Trigger"--]] 
--[[Translation missing --]]
--[[ L["Mod"] = "Mod"--]] 
L["Mode"] = "模式"
L["Modified"] = "已修改"
L["Monk"] = "武僧"
L["Monochrome"] = "單色"
--[[Translation missing --]]
--[[ L["Monochrome Outline"] = "Monochrome Outline"--]] 
--[[Translation missing --]]
--[[ L["Monochrome Thick Outline"] = "Monochrome Thick Outline"--]] 
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "將發光移到另一側 (無生命值側而非滿生命值側)"
L["Multi Select"] = "多選"
--[[Translation missing --]]
--[[ L["Music"] = "Music"--]] 
--[[Translation missing --]]
--[[ L["My added"] = "My added"--]] 
L["My Group First"] = "我的分組優先"
--[[Translation missing --]]
--[[ L["My Heals"] = "My Heals"--]] 
--[[Translation missing --]]
--[[ L["My Heals Color"] = "My Heals Color"--]] 
L["My Wizards"] = "我的精靈"
L["Mythic"] = "史詩難度"
L["Mythic has fixed range"] = "史詩難度有固定範圍"
L["Name"] = "名稱"
L["Name Alpha"] = "名字透明度"
L["Name already exists"] = "名稱已存在"
L["Name Anchor"] = "名字錨點"
L["Name Color"] = "名字顏色"
--[[Translation missing --]]
--[[ L["Name precedence"] = "Name precedence"--]] 
L["Name Text"] = "名字文字"
L["Name Text Alpha"] = "名字文字透明度"
L["Name Text Color"] = "姓名文字顏色"
--[[Translation missing --]]
--[[ L["Name the duplicated preset:"] = "Name the duplicated preset:"--]] 
--[[Translation missing --]]
--[[ L["Name the new preset:"] = "Name the new preset:"--]] 
L["Name X Offset"] = "名字 X 偏移"
L["Name Y Offset"] = "名字 Y 偏移"
L["Name:"] = "名稱:"
--[[Translation missing --]]
--[[ L["Names on frames decided by"] = "Names on frames decided by"--]] 
--[[Translation missing --]]
--[[ L["Needs re-link"] = "Needs re-link"--]] 
L["New"] = "新增"
L["New Binding"] = "新增綁定"
L["New Feature: Frame Border Overlay"] = "新功能：框體邊框覆蓋層"
L["New Option"] = "新選項"
L["New question"] = "新問題"
--[[Translation missing --]]
--[[ L["Newest First"] = "Newest First"--]] 
L["Next"] = "下一步"
--[[Translation missing --]]
--[[ L["Nickname"] = "Nickname"--]] 
--[[Translation missing --]]
--[[ L["Nicknames"] = "Nicknames"--]] 
L["No"] = "否"
L["No %s effects configured."] = "尚未設定 %s 效果。"
L["No action selected"] = "未選擇動作"
L["No auto-profile is currently active or being edited."] = "目前沒有啟用中或正在編輯的自動設定檔。"
--[[Translation missing --]]
--[[ L["No B.net friends found."] = "No B.net friends found."--]] 
--[[Translation missing --]]
--[[ L["No Boss Debuffs"] = "No Boss Debuffs"--]] 
L["no branch"] = "無分支"
L["No built-in wizards available yet. Check back after updates!"] = "目前尚無內建精靈，請於更新後再次查看！"
L["No changelog available."] = "尚無更新紀錄。"
--[[Translation missing --]]
--[[ L["No characters found."] = "No characters found."--]] 
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "尚無自訂精靈，點選「新增精靈」即可建立！"
L["No data to export"] = "沒有可匯出的資料"
L["No default profile set"] = "尚未設定預設設定檔"
--[[Translation missing --]]
--[[ L["No dispel overlay is displayed."] = "No dispel overlay is displayed."--]] 
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[尚未設定任何效果。
點擊「+ 新增指示器」開始設定。]=]
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = "尚未設定任何視聽效果。請點選 “+ 新增指示器” 進行設定。"
--[[Translation missing --]]
--[[ L["No group members found."] = "No group members found."--]] 
--[[Translation missing --]]
--[[ L["No groups yet. Click '+ Add Group' to create one."] = "No groups yet. Click '+ Add Group' to create one."--]] 
L["No item equipped"] = "沒有裝備可用物品"
--[[Translation missing --]]
--[[ L["No items yet"] = "No items yet"--]] 
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[尚未建立版面配置群組。
點擊「+ 建立群組」開始設定。]=]
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[尚未建立任何佈局群組。
點選「+ 建立群組」開始使用。]=]
L["No layout set. Using global settings."] = "未建立佈局，正在使用全域設定。"
L["No loadout detected"] = "未檢測到配裝"
L["No macros match the current filter."] = "沒有巨集符合目前篩選"
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[尚無巨集。
點擊「+ 新建」以建立，或點擊「匯入」以從 WoW 匯入。]=]
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[尚無巨集。
點擊「+ 新建」以建立，或點擊「匯入」以從 WoW 匯入。]=]
--[[Translation missing --]]
--[[ L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "No matching text elements. Try a different filter or click '+ Add Text Element'."--]] 
L["No members yet"] = "尚無成員"
--[[Translation missing --]]
--[[ L["No nickname rules yet. Add one above."] = "No nickname rules yet. Add one above."--]] 
--[[Translation missing --]]
--[[ L["No nicknames received yet."] = "No nicknames received yet."--]] 
--[[Translation missing --]]
--[[ L["No override matching \"%s\" on layout \"%s\"."] = "No override matching \"%s\" on layout \"%s\"."--]] 
L["No saved position to reset to."] = "沒有已儲存的位置可供重置。"
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "尚未選擇音效檔案。請從下拉選單選擇音效，或輸入自訂路徑。"
L["No spells available for this class"] = "此職業沒有可用的法術"
--[[Translation missing --]]
--[[ L["No text elements yet. Click '+ Add Text Element' to create one."] = "No text elements yet. Click '+ Add Text Element' to create one."--]] 
L["No thanks"] = "不，謝謝"
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "尚未選擇精靈，請先前往「我的精靈」分頁選擇或建立精靈。"
L["None"] = "無"
L["None (no clamping)"] = "無 (不限制)"
L["None / Physical"] = "無 / 物理"
L["None active (using global settings)"] = "無使用中項目（採用全域設定）"
L["Normal (BLEND)"] = "普通 (BLEND)"
--[[Translation missing --]]
--[[ L["Normal Dispels"] = "Normal Dispels"--]] 
--[[Translation missing --]]
--[[ L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."--]] 
--[[Translation missing --]]
--[[ L["Not Available on Raid Frames"] = "Not Available on Raid Frames"--]] 
L["Not Cancelable"] = "不可取消的增益"
L["Not in a raid group"] = "不在團隊小組中"
--[[Translation missing --]]
--[[ L["Not Now"] = "Not Now"--]] 
L["Not Set"] = "未設定"
L["Note: Cmd + Left Click unavailable on Mac"] = "注意：Command + 左鍵單擊在Mac上不可用"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "注意: 字型大小不會改變，請在各元素頁面中調整大小"
--[[Translation missing --]]
--[[ L["Nothing is displayed for dispellable debuffs."] = "Nothing is displayed for dispellable debuffs."--]] 
L["Notice"] = "注意"
--[[Translation missing --]]
--[[ L["Notifications"] = "Notifications"--]] 
--[[Translation missing --]]
--[[ L["Notify me when a newer version is available"] = "Notify me when a newer version is available"--]] 
L["Off"] = "關閉"
--[[Translation missing --]]
--[[ L["Off Mode"] = "Off Mode"--]] 
--[[Translation missing --]]
--[[ L["Offline"] = "Offline"--]] 
L["Offset X"] = "偏移 X"
L["Offset Y"] = "偏移 Y"
L["OK"] = "確定"
--[[Translation missing --]]
--[[ L["Oldest First"] = "Oldest First"--]] 
L["Only changed settings will be saved"] = "只有更改後的設定才會被儲存。"
L["Only Dispellable Debuffs"] = "僅可驅散減益"
L["Only My Buffs"] = "僅顯示我的增益"
L["Only show buffs that you cast. Applies to all buff filters."] = "只顯示你施放的增益，適用於所有增益過濾器。"
--[[Translation missing --]]
--[[ L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."--]] 
L["Only Show When Tanking"] = "僅在拉怪時顯示"
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[自動版面配置執行期間，
只有啟用中的版面配置可以編輯。]=]
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[自動佈局運行期間，
只能編輯使用中的佈局。]=]
--[[Translation missing --]]
--[[ L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."--]] 
L["OOC"] = "戰鬥外"
--[[Translation missing --]]
--[[ L["OOR"] = "OOR"--]] 
--[[Translation missing --]]
--[[ L["Open Aura Blacklist"] = "Open Aura Blacklist"--]] 
L["Open Aura Designer"] = "開啟光環設計器"
L["Open Cast History"] = "開啟施法歷史"
--[[Translation missing --]]
--[[ L["Open Edit Mode"] = "Open Edit Mode"--]] 
--[[Translation missing --]]
--[[ L["Open edit mode to preview the Blizzard dispel overlay."] = "Open edit mode to preview the Blizzard dispel overlay."--]] 
--[[Translation missing --]]
--[[ L["Open Personal Targeted Spells"] = "Open Personal Targeted Spells"--]] 
L["Open Settings"] = "開啟設定頁面"
L["Open Settings Tab"] = "開啟設定分頁"
L["Open the Profiles tab to manage profiles"] = "開啟設定檔分頁以管理設定檔"
L["Open Unit Menu"] = "開啟單位選單"
L["Open World"] = "開放世界"
L["Opens tab: %s"] = "開啟分頁：%s"
L["Option A"] = "選項 A"
L["Option B"] = "選項 B"
L["Options"] = "選項"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "選項：    [S] = 連結設定    [->] = 分支    [x] = 刪除"
L["Or enter Icon ID:"] = "或輸入圖示 ID:"
L["Orientation"] = "方向"
L["Other"] = "其它"
L["Other (%d)"] = "其他 (%d)"
L["Other Frames"] = "其他框體"
--[[Translation missing --]]
--[[ L["Others' Heals"] = "Others' Heals"--]] 
--[[Translation missing --]]
--[[ L["Others' Heals Color"] = "Others' Heals Color"--]] 
--[[Translation missing --]]
--[[ L["Out of Combat"] = "Out of Combat"--]] 
L["Out of combat"] = "非戰鬥中"
L["Out of Combat Only"] = "僅非戰鬥時"
L["Out of Range"] = "超出距離"
--[[Translation missing --]]
--[[ L["Out of Range Text"] = "Out of Range Text"--]] 
L["Outline"] = "描邊"
--[[Translation missing --]]
--[[ L["Overlapping rule"] = "Overlapping rule"--]] 
L["Overlaps with \"%s\""] = "與「%s」重疊"
L["Overlaps with \"%s\" (%d-%d)"] = "與「%s」重疊 (%d-%d)"
--[[Translation missing --]]
--[[ L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."--]] 
L["Overlay (on health bar)"] = "覆蓋 (在生命條上)"
--[[Translation missing --]]
--[[ L["Overlay Source"] = "Overlay Source"--]] 
--[[Translation missing --]]
--[[ L["Overridden"] = "Overridden"--]] 
L["Overridden by Auto Layout"] = "已被自動佈局覆寫"
L["Overridden in this layout"] = "已在此佈局中覆寫"
--[[Translation missing --]]
--[[ L["Override Border"] = "Override Border"--]] 
L["Override Details"] = "覆寫詳情"
--[[Translation missing --]]
--[[ L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."--]] 
--[[Translation missing --]]
--[[ L["Overriding inherited value"] = "Overriding inherited value"--]] 
L["Owner's Class Color"] = "主人的職業顏色"
--[[Translation missing --]]
--[[ L["Pain"] = "Pain"--]] 
L["Paladin"] = "聖騎士"
--[[Translation missing --]]
--[[ L["Parentheses  (name)"] = "Parentheses  (name)"--]] 
L["Parse String"] = "解析字串"
L["Party"] = "小隊"
L["PARTY"] = "小隊"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[隊伍與團隊的 %s 設定已同步。
點擊以停止同步。]=]
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = "小隊 & 團隊的 %s 設定已進行同步。點選以停止同步。"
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
L["Party to Raid"] = "複製小隊設定到團隊"
L["Party: %s"] = "小隊：%s"
L["Paste a profile string to import:"] = "貼上一個設定檔字串以匯入："
L["Paste the wizard export string below:"] = "請於下方貼上精靈匯出字串："
L["Pattern:"] = "模式:"
L["Per-aura overrides"] = "個別光環覆寫"
L["Percent"] = "百分比"
L["Percentage"] = "百分比"
L["Permanent Mover"] = "常駐移動器"
L["Per-setting reset is not available for Aura Designer"] = "光環編輯器不支援個別設定重置"
L["Persist (sec)"] = "持續 (秒)"
L["Personal Targeted"] = "個人目標"
L["Personal Targeted Spells"] = "個人鎖定法術"
L["Pet Frame Settings"] = "寵物框體設定"
L["Pet Frames"] = "寵物框體"
L["Pet frames are grouped together in a separate container."] = "寵物框體在獨立容器中分組"
L["Pet frames are positioned relative to their owner's frame."] = "寵物框體相對於主人框體定位"
L["Pet Spacing"] = "寵物間距"
L["Phased"] = "跨位面"
L["Phased Icon"] = "跨位面圖示"
--[[Translation missing --]]
--[[ L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
L["Picked setting: %s%s%s from tab %s%s%s"] = "已選取設定：%s%s%s（來自分頁 %s%s%s）"
--[[Translation missing --]]
--[[ L["Pinned"] = "Pinned"--]] 
--[[Translation missing --]]
--[[ L["pinned"] = "pinned"--]] 
--[[Translation missing --]]
--[[ L["Pinned %d"] = "Pinned %d"--]] 
L["Pinned Frames"] = "固定框體"
--[[Translation missing --]]
--[[ L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."--]] 
--[[Translation missing --]]
--[[ L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."--]] 
--[[Translation missing --]]
--[[ L["Pinned Units"] = "Pinned Units"--]] 
L["Pip Color"] = "資源點顏色"
L["Pip Height"] = "資源點高度"
L["Pixel-Perfect Scaling"] = "像素完美縮放"
L["Place %s at %s"] = "將 %s 放置於 %s"
L["Placed"] = "已放置"
L["PLACED ON FRAME"] = "已放置於框體上"
L["PLACEMENT"] = "放置位置"
--[[Translation missing --]]
--[[ L["Play Once"] = "Play Once"--]] 
--[[Translation missing --]]
--[[ L["Player Dispellable"] = "Player Dispellable"--]] 
--[[Translation missing --]]
--[[ L["Player Frames"] = "Player Frames"--]] 
L["Player Range"] = "玩家人數範圍"
L["Players Grow From"] = "玩家增長方向"
L["Players Per Column"] = "每欄玩家數"
L["Players Per Row"] = "每行玩家數"
--[[Translation missing --]]
--[[ L["Players stack horizontally, groups grow top-to-bottom."] = "Players stack horizontally, groups grow top-to-bottom."--]] 
--[[Translation missing --]]
--[[ L["Players stack vertically, groups grow left-to-right."] = "Players stack vertically, groups grow left-to-right."--]] 
L["Please enter a profile name."] = "請輸入設定檔名稱。"
L["Please select an action!"] = "請選擇一個動作!"
L["Poison"] = "中毒"
L["Position"] = "位置"
L["Position & anchors"] = "位置與錨點"
L["Position managed by: %s"] = "位置由 %s 管理"
--[[Translation missing --]]
--[[ L["Position Overridden"] = "Position Overridden"--]] 
L["Position reset."] = "位置已重置。"
--[[Translation missing --]]
--[[ L["Power"] = "Power"--]] 
--[[Translation missing --]]
--[[ L["Power %"] = "Power %"--]] 
L["Power Bar Alpha"] = "能量條透明度"
--[[Translation missing --]]
--[[ L["Power Deficit"] = "Power Deficit"--]] 
--[[Translation missing --]]
--[[ L["Power Type"] = "Power Type"--]] 
--[[Translation missing --]]
--[[ L["Power Type String"] = "Power Type String"--]] 
L["Power Word: Fortitude (Priest)"] = "真言術：韌 (牧師)"
L["Pre-configure players before they join the group"] = "在玩家加入隊伍前提前新增到高亮單位名單中"
--[[Translation missing --]]
--[[ L["Prefix"] = "Prefix"--]] 
--[[Translation missing --]]
--[[ L["Preset:"] = "Preset:"--]] 
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[按下任意按鍵、滑鼠按鈕或滾輪
（如需要可加上修飾鍵）]=]
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[按任意鍵、滑鼠按鈕或滾輪
(可配合修飾鍵)]=]
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "按 Ctrl+A 全選，然後 Ctrl+C 複製"
L["Press Ctrl+C to copy, then Escape to close"] = "按 Ctrl+C 複製，然後按 Escape 關閉"
L["Press key/click/scroll..."] = "按鍵/點選/滾輪..."
L["Preview"] = "預覽"
--[[Translation missing --]]
--[[ L["Preview placeholder (visual mockup)"] = "Preview placeholder (visual mockup)"--]] 
L["Preview Scale"] = "預覽尺寸縮放"
L["Preview Sound"] = "試聽"
L["Preview:"] = "預覽:"
L["Priest"] = "牧師"
L["Priority"] = "優先順序"
L["Priority:"] = "優先順序:"
--[[Translation missing --]]
--[[ L["Private Aura Dispel Overlay"] = "Private Aura Dispel Overlay"--]] 
--[[Translation missing --]]
--[[ L["Private Aura Dispels"] = "Private Aura Dispels"--]] 
L["Private Aura Overlay Setup"] = "私密光環覆蓋層設定"
--[[Translation missing --]]
--[[ L["Proc"] = "Proc"--]] 
--[[Translation missing --]]
--[[ L["Proc Start Flash"] = "Proc Start Flash"--]] 
L["Profile \"%s\" has no overrides."] = "設定檔「%s」沒有任何覆寫。"
L["Profile '%s' already exists."] = "設定檔「%s」已存在。"
L["Profile Actions"] = "設定檔操作"
L["Profile imported successfully!"] = "設定檔匯入成功！"
L["Profile matched to loadout"] = "設定檔已比對至配裝方案"
L["Profile Name"] = "設定檔名稱"
L["Profile not found"] = "找不到設定檔"
L["Profile Settings"] = "設定檔選項"
L["Profile:"] = "設定檔："
L["Profile: %s"] = "設定檔：%s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[設定檔：%s%s%s
%s%d 相容%s   %s%d 不相容%s   %s%d 總計%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[設定檔：%s%s%s
%s%d 相容%s   %s%d 不相容%s   %s%d 共%s]=]
L["Profiles"] = "設定檔"
L["Pull Timer"] = "拉怪倒計時"
L["Pull Timer Duration"] = "拉怪倒計時時長"
L["Pulsate"] = "脈動"
--[[Translation missing --]]
--[[ L["Pulsate Backing Frame"] = "Pulsate Backing Frame"--]] 
L["Pulsate Border"] = "脈衝邊框"
L["Pulse"] = "脈衝"
L["Pulse Animation"] = "脈衝動畫"
--[[Translation missing --]]
--[[ L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."--]] 
L["Question"] = "問題"
L["Question:"] = "問題："
L["Quick Bind"] = "快捷綁定"
L["Quick Bind Mode"] = "快捷綁定模式"
L["Quick Macro"] = "快捷巨集"
L["Quick Macro Builder"] = "快捷巨集製作工具"
--[[Translation missing --]]
--[[ L["QUICK PRESETS"] = "QUICK PRESETS"--]] 
L["Quick Switch CC Profile"] = "快速切換 CC 設定檔"
L["Quick Switch Profile"] = "快速切換 DF 設定檔"
--[[Translation missing --]]
--[[ L["Race"] = "Race"--]] 
--[[Translation missing --]]
--[[ L["Race / Level / Faction"] = "Race / Level / Faction"--]] 
L["Rage"] = "怒氣"
L["Raid"] = "團隊"
L["RAID"] = "團隊"
L["Raid Auto Layouts"] = "團隊模式自動佈局"
L["Raid Buffs"] = "團隊增益"
L["Raid Debuffs"] = "團隊減益效果"
--[[Translation missing --]]
--[[ L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."--]] 
--[[Translation missing --]]
--[[ L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "Raid frames are disabled. Enable them in General settings to use raid test mode."--]] 
L["Raid frames centered."] = "團隊框體已置中。"
L["Raid Group Labels"] = "團隊分組標籤"
L["Raid In Combat"] = "團隊戰鬥中"
L["Raid Layout Mode"] = "團隊佈局模式"
--[[Translation missing --]]
--[[ L["Raid Position"] = "Raid Position"--]] 
L["Raid position reset."] = "團隊位置已重置。"
L["Raid Role (MT/MA)"] = "團隊角色 (MT/MA)"
L["Raid Role Icon (MT/MA)"] = "團隊角色圖示 (MT/MA)"
L["Raid Target Icon"] = "團隊標記圖示"
L["Raid to Party"] = "複製團隊設定到小隊"
--[[Translation missing --]]
--[[ L["Raid/Party"] = "Raid/Party"--]] 
L["Raid: %s"] = "團隊：%s"
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[團隊：群組版面配置會在每個群組內排序。
平面網格版面配置則會將所有玩家一起排序。]=]
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[團隊: 分組佈局在每組內排序。
平鋪網格佈局對所有玩家一起排序。]=]
L["Raids"] = "團隊副本"
L["Raids, battlegrounds (1-40)"] = "團隊、戰場（1-40人）"
--[[Translation missing --]]
--[[ L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."--]] 
--[[Translation missing --]]
--[[ L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."--]] 
L["Range Check Interval"] = "距離檢查間隔"
L["Range Check Spell"] = "距離檢查法術"
L["Ranged DPS"] = "遠端DPS"
L["Ready Check"] = "就位確認"
L["Ready Check Icon"] = "就位確認圖示"
L["Ready to copy"] = "準備好可供複製"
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
L["Recovered %d raid settings from interrupted auto layout editing session."] = "已從中斷的自動佈局編輯工作階段中復原 %d 項團隊設定。"
--[[Translation missing --]]
--[[ L["Reduced Max Health"] = "Reduced Max Health"--]] 
L["Refresh"] = "重新整理"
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
L["Reload UI"] = "重新載入UI"
L["Remove all bindings from the current profile."] = "從目前設定檔移除所有綁定。"
L["Remove Offline"] = "移除離線玩家"
--[[Translation missing --]]
--[[ L["Remove this pinned set? Its members and settings will be lost."] = "Remove this pinned set? Its members and settings will be lost."--]] 
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "移除此自動佈局中所有光環編輯器覆寫，使其恢復與你的全域設定檔一致。"
L["Removes your player frame from the DandersFrames party display."] = "從 DandersFrames 小隊顯示中移除你的玩家框體"
L["Rename"] = "重新命名"
--[[Translation missing --]]
--[[ L["Rename preset:"] = "Rename preset:"--]] 
--[[Translation missing --]]
--[[ L["Rendering"] = "Rendering"--]] 
--[[Translation missing --]]
--[[ L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."--]] 
L["Replace"] = "取代"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "用 DandersFrames 顏色選擇器替換暴雪的顏色選擇器"
L["Replace Buffs"] = "取代增益"
--[[Translation missing --]]
--[[ L["Request"] = "Request"--]] 
L["Res + Mass"] = "復活 + 大量復活"
L["Res + Mass + Combat"] = "復活 + 大量復活 + 戰鬥復活"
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
L["Reset All Aura Configs"] = "重置所有光環設定"
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[要將此自動版面配置中的所有光環設計器設定重設為與您的全域設定檔相符嗎？

此操作無法復原。]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[要將此自動佈局中所有光環編輯器設定重置為與你的全域設定檔一致嗎？

此操作無法復原。]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[要將所有綁定重設為預設值嗎？

這將會設定：
• 左鍵 = 選取目標
• 右鍵 = 開啟選單

%s此操作無法復原。%s]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = "確認將所有綁定重置為預設？這將會變為：左鍵單擊 = 目標單位 • 右鍵單擊 = 開啟選單。%s此操作不可撤銷。%s"
L["Reset All to Default"] = "全部重置為預設"
L["Reset Aura Designer to Global"] = "將光環編輯器重置為全域設定"
--[[Translation missing --]]
--[[ L["Reset Border to Inherited"] = "Reset Border to Inherited"--]] 
--[[Translation missing --]]
--[[ L["Reset Colors to Default"] = "Reset Colors to Default"--]] 
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[要將目前設定檔重設為預設值嗎？
這將同時重設隊伍與團隊設定。]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[要將目前設定檔重置為預設值嗎？
這將同時重置小隊與團隊設定。]=]
--[[Translation missing --]]
--[[ L["Reset Page"] = "Reset Page"--]] 
L["Reset Position"] = "重置位置"
--[[Translation missing --]]
--[[ L["Reset Position to Global"] = "Reset Position to Global"--]] 
L["Reset Profile to Defaults"] = "將設定檔重置為預設"
L["Reset to Defaults"] = "重置為預設"
L["Reset to Global"] = "重置為全域"
L["Reset to Global Order"] = "重置為全域順序"
--[[Translation missing --]]
--[[ L["Reset to inherited value"] = "Reset to inherited value"--]] 
--[[Translation missing --]]
--[[ L["Reset: %s"] = "Reset: %s"--]] 
L["Resource Bar"] = "資源條"
L["Resource Bar Settings"] = "資源條設定"
L["Resource Colors"] = "資源顏色"
L["Rested Indicator"] = "休息狀態"
L["Resurrection"] = "復活"
L["Resurrection Icon"] = "復活圖示"
L["Resurrection Icon Tooltips"] = "復活圖示滑鼠提示"
L["Reverse Fill"] = "反向填充"
L["Reverse Fill Direction"] = "反向填充方向"
L["Reverse Order"] = "反向排序"
L["Reverse Overlay Fill"] = "反向覆蓋填充"
L["Reverse Position"] = "反向位置"
L["Right"] = "右"
L["Right Click"] = "右鍵單擊"
L["Right Edge"] = "右側邊緣"
--[[Translation missing --]]
--[[ L["Right Edge is not available in the Blizzard API."] = "Right Edge is not available in the Blizzard API."--]] 
L["Right of Health Bar"] = "生命條右側"
L["Right of Owner"] = "主人右側"
L["Right of Party"] = "小隊右側"
L["Right of Raid"] = "團隊右側"
L["Right to Left"] = "從右到左"
L["Right-click"] = "右鍵單擊"
L["Right-click: Edit/View"] = "右鍵單擊：編輯/瀏覽"
--[[Translation missing --]]
--[[ L["Ripple"] = "Ripple"--]] 
L["Rogue"] = "潛行者"
--[[Translation missing --]]
--[[ L["Role"] = "Role"--]] 
--[[Translation missing --]]
--[[ L["Role Colors"] = "Role Colors"--]] 
L["Role Icon"] = "角色圖示"
L["Role Priority"] = "角色優先順序"
L["Row Spacing"] = "行間距"
L["Rows"] = "行"
L["Rows Grow From"] = "行的生長起點"
--[[Translation missing --]]
--[[ L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."--]] 
--[[Translation missing --]]
--[[ L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."--]] 
L["Run"] = "執行"
L["Run Overlay Setup Wizard"] = "執行覆蓋層設定精靈"
L["Run Script"] = "執行腳本"
L["Run Setup Wizard"] = "執行精靈"
L["Runic Power"] = "符文能量"
L["Runtime"] = "執行時間"
L["Save"] = "儲存"
L["Save & Close"] = "儲存並關閉"
L["Save Changes"] = "儲存更改"
--[[Translation missing --]]
--[[ L["Saved nicknames"] = "Saved nicknames"--]] 
L["Scale"] = "縮放"
L["Script Runner"] = "腳本執行器"
L["Search fonts..."] = "搜尋字型..."
L["Search sounds..."] = "搜尋聲音..."
L["Search spells..."] = "搜尋法術..."
L["Search textures..."] = "搜尋材質..."
L["Search..."] = "搜尋..."
L["Seconds"] = "秒"
L["See Also:"] = "另見:"
--[[Translation missing --]]
--[[ L["Segment Reveal"] = "Segment Reveal"--]] 
L["Select a destination"] = "選擇目的地"
L["Select a spell"] = "選擇一個法術"
L["Select a step to edit"] = "選擇要編輯的步驟"
L["Select All Text"] = "全選文字"
L["Select any tab"] = "選擇任意選項卡"
L["Select Class"] = "選擇職業"
L["Select indicator..."] = "選擇指示器..."
L["Select or create a wizard"] = "選擇或建立精靈"
L["Select trigger for %s"] = "選擇 %s 的觸發條件"
L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."] = "選擇用於距離檢查的法術，自動將使用你專精的預設治療/友方法術"
L["Select..."] = "選擇..."
L["Selected: %d"] = "已選擇: %d"
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[選擇一個選項將停用其他插件
並重新載入介面。]=]
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[選擇一個選項將禁用其他插件
並重新載入你的介面。]=]
--[[Translation missing --]]
--[[ L["Selection"] = "Selection"--]] 
L["Selection Highlight"] = "選中高亮"
L["Selection Settings"] = "選中設定"
L["Self Position"] = "自身位置"
--[[Translation missing --]]
--[[ L["Self-Target Color"] = "Self-Target Color"--]] 
L["Separate Melee & Ranged DPS"] = "分離近戰和遠端 DPS"
L["Separate Pet Group"] = "獨立寵物分組"
--[[Translation missing --]]
--[[ L["Separator"] = "Separator"--]] 
L["Set a font and outline style, then click Apply to update ALL text elements."] = "設定字型和描邊樣式，然後點選應用以更新所有文字元素"
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[設定：%s
目前數值：%s

請輸入要設定的數值，或為使用者高亮。]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[設定：%s
目前數值：%s

選擇「%s」時應該執行什麼？]=]
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[設定：%s
目前值：%s

請輸入要設定的值，或為使用者高亮顯示。]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[設定：%s
目前值：%s

選擇「%s」時應該發生什麼？]=]
L["Settings"] = "設定"
--[[Translation missing --]]
--[[ L["Settings Font"] = "Settings Font"--]] 
--[[Translation missing --]]
--[[ L["Settings Font Outline"] = "Settings Font Outline"--]] 
--[[Translation missing --]]
--[[ L["Settings on this page apply globally — changes persist across both the Party and Raid sections."] = "Settings on this page apply globally — changes persist across both the Party and Raid sections."--]] 
--[[Translation missing --]]
--[[ L["Settings Panel Appearance"] = "Settings Panel Appearance"--]] 
L["Settings to Apply"] = "要套用的設定"
--[[Translation missing --]]
--[[ L["Setup"] = "Setup"--]] 
L["Setup Wizards"] = "設定精靈"
L["Shadow"] = "陰影"
L["Shadow Color"] = "陰影顏色"
--[[Translation missing --]]
--[[ L["Shadow Colour"] = "Shadow Colour"--]] 
--[[Translation missing --]]
--[[ L["Shadow offset and colour are controlled in General > Global Fonts."] = "Shadow offset and colour are controlled in General > Global Fonts."--]] 
--[[Translation missing --]]
--[[ L["Shadow Offset X"] = "Shadow Offset X"--]] 
--[[Translation missing --]]
--[[ L["Shadow Offset Y"] = "Shadow Offset Y"--]] 
L["Shadow Settings"] = "陰影設定"
L["Shadow settings are controlled in General > Global Fonts."] = "陰影設定在 常規 > 全域字型 中控制"
--[[Translation missing --]]
--[[ L["Shadow Size"] = "Shadow Size"--]] 
L["Shadow X Offset"] = "陰影 X 偏移"
L["Shadow Y Offset"] = "陰影 Y 偏移"
L["Shaman"] = "薩滿祭司"
--[[Translation missing --]]
--[[ L["Share now"] = "Share now"--]] 
--[[Translation missing --]]
--[[ L["Share via"] = "Share via"--]] 
L["Shared"] = "共用"
L["Shared Border"] = "共用邊框"
--[[Translation missing --]]
--[[ L["Sharing & Sync"] = "Sharing & Sync"--]] 
--[[Translation missing --]]
--[[ L["Shields & Heals"] = "Shields & Heals"--]] 
L["Shift+Left Click"] = "Shift+左鍵單擊"
L["Shift+Right Click"] = "Shift+右鍵單擊"
--[[Translation missing --]]
--[[ L["Shortest Remaining"] = "Shortest Remaining"--]] 
--[[Translation missing --]]
--[[ L["Show"] = "Show"--]] 
L["Show a pulsing yellow glow around the frame."] = "在框體周圍顯示脈衝黃色發光"
L["Show All Roles Out of Combat"] = "非戰鬥時顯示所有角色"
--[[Translation missing --]]
--[[ L["Show Arrow Prefix"] = "Show Arrow Prefix"--]] 
--[[Translation missing --]]
--[[ L["Show Arrow Suffix"] = "Show Arrow Suffix"--]] 
L["Show as Text"] = "顯示為文字"
--[[Translation missing --]]
--[[ L["Show Auras"] = "Show Auras"--]] 
L["Show Background"] = "顯示背景"
L["Show Border"] = "顯示邊框"
L["Show Buffs"] = "顯示增益"
L["Show Cooldown Swipe"] = "顯示冷卻旋轉"
L["Show Debuffs"] = "顯示減益"
L["Show Dispel Icon"] = "顯示驅散圖示"
L["Show DPS"] = "顯示 DPS"
L["Show Duration"] = "顯示持續時間"
L["Show Duration Numbers"] = "顯示持續時間數字"
L["Show Duration Text"] = "顯示持續時間文字"
L["Show every buff with no filtering."] = "顯示所有未經過濾的增益。"
L["Show every debuff with no filtering."] = "顯示所有未經過濾的減益。"
L["Show Expiring Border"] = "顯示即將過期邊框"
L["Show Expiring Tint"] = "顯示即將過期著色"
L["Show for Roles"] = "按角色顯示"
L["Show Frame Border"] = "顯示框體邊框"
L["Show Gradient"] = "顯示漸變"
L["Show Group Label"] = "顯示分組標籤"
L["Show Healer"] = "顯示治療"
--[[Translation missing --]]
--[[ L["Show Heals From"] = "Show Heals From"--]] 
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "顯示玩家和隊員寵物的生命條，錨定到主人框體，主人死亡時寵物框體隱藏"
L["Show Health Percentage"] = "顯示生命值百分比"
--[[Translation missing --]]
--[[ L["Show Icon"] = "Show Icon"--]] 
L["Show in content types:"] = "在內容型別中顯示:"
L["Show in Solo Mode"] = "在單人模式中顯示"
L["Show Interrupted Visual"] = "顯示打斷視覺效果"
L["Show Label"] = "顯示標籤"
L["Show LFG Eye for Cross-Instance"] = "顯示跨副本的隨機隊伍圖示"
L["Show Main Assist"] = "顯示主助攻"
L["Show Main Tank"] = "顯示主坦克"
L["Show Minimap Button"] = "顯示小地圖按鈕"
L["Show On Current Health Only"] = "僅在目前生命值上顯示"
L["Show on Hover Only"] = "僅懸停時顯示"
--[[Translation missing --]]
--[[ L["Show only friendly boss units that can be healed"] = "Show only friendly boss units that can be healed"--]] 
L["Show Overheal"] = "顯示過量治療"
L["Show Overlay For"] = "顯示覆蓋層"
L["Show Overshield Glow"] = "顯示超量護盾發光"
L["Show Party/Raid Side Menu"] = "顯示小隊/團隊側邊選單"
--[[Translation missing --]]
--[[ L["Show Pets"] = "Show Pets"--]] 
L["Show rested indicators when in a rested area (inn, city)."] = "在休息區域 (旅館、城市) 時顯示休息狀態"
L["Show Shadow"] = "顯示陰影"
--[[Translation missing --]]
--[[ L["Show Spell Name"] = "Show Spell Name"--]] 
L["Show Stacks"] = "顯示層數"
L["Show Tank"] = "顯示坦克"
--[[Translation missing --]]
--[[ L["Show Target Name"] = "Show Target Name"--]] 
L["Show the animated ZZZ icon on the player frame."] = "在玩家框體上顯示動畫 ZZZ 圖示"
L["Show the DF color picker when any addon opens a color picker."] = "當任何插件開啟顏色選擇器時顯示 DF 顏色選擇器"
L["Show Timer"] = "顯示計時器"
--[[Translation missing --]]
--[[ L["Show Untargeted Casts"] = "Show Untargeted Casts"--]] 
L["Show When Missing"] = "缺少時顯示"
L["Show X Mark"] = "顯示 X 標記"
L["Show:"] = "顯示:"
L["Shows a border ring around the entire frame when a boss debuff is active."] = "當首領減益效果生效時，在整個框體周圍顯示邊框環。"
L["Shows a colored border/glow when a dispellable debuff is present."] = "當存在可驅散減益時顯示彩色邊框/發光"
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "當吸收超過限制值時在滿血處顯示發光效果"
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "當敵人對小隊/團隊成員施法時顯示圖示"
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "當隊員有防禦冷卻技能啟用時顯示圖示 (痛苦壓制、鐵木樹皮等)"
--[[Translation missing --]]
--[[ L["Shows crossed swords on a party/raid member who is in combat."] = "Shows crossed swords on a party/raid member who is in combat."--]] 
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "顯示減少治療效果 (如死疽層數)"
L["Shows icon when party members are missing raid buffs."] = "當隊員缺少團隊增益時顯示圖示"
L["Shows incoming targeted spells on YOU in the center of your screen."] = "在螢幕中央顯示針對你的目標法術"
--[[Translation missing --]]
--[[ L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."--]] 
--[[Translation missing --]]
--[[ L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "Shows the ping wheel & party management menu when Blizzard frames are disabled."--]] 
L["Shows the ping wheel & party management menu."] = "顯示標記輪盤和隊伍管理選單"
--[[Translation missing --]]
--[[ L["Sides Axis"] = "Sides Axis"--]] 
--[[Translation missing --]]
--[[ L["Sides Only"] = "Sides Only"--]] 
L["Single Select"] = "單選"
L["Size"] = "大小"
L["Size & Orientation"] = "大小與方向"
L["Size & Spacing"] = "大小與間距"
L["Skip for now"] = "暫時略過"
L["Skyfury (Shaman)"] = "天怒圖騰 (薩滿)"
L["Smart Res:"] = "智慧復活:"
L["Smart Resurrection"] = "智慧復活"
L["Smooth Bar Animation"] = "平滑條動畫"
--[[Translation missing --]]
--[[ L["Snap to Grid"] = "Snap to Grid"--]] 
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "將大小和邊框對齊到精確像素以獲得清晰渲染"
--[[Translation missing --]]
--[[ L["Solid"] = "Solid"--]] 
L["Solid (BLEND)"] = "實色 (BLEND)"
L["Solid Border"] = "實線邊框"
L["Solo Mode"] = "單人模式"
L["Solo mode %s"] = "單人模式 %s"
L["Solo Mode: Show your player frame when not in a group."] = "單人模式: 不在隊伍中時顯示你的玩家框體"
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[部分綁定使用的法術
不適用於您目前的職業或專精。]=]
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[部分綁定使用了你目前職業
或專精不可用的法術。]=]
L["Sort by Class (within role)"] = "按職業排序 (角色內)"
L["Sort Order"] = "排序方式"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[依職務、職業與名稱排序隊伍成員。

排序順序：自身位置 > 職務 > 職業 > 名稱]=]
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[按角色、職業和名字排序隊員。

排序順序: 自身位置 > 角色 > 職業 > 名字]=]
L["Sorted with Group"] = "隨隊伍排序"
L["Sorting"] = "排序"
L["Sound"] = "聲音"
L["Sound Alert"] = "聲音警告"
L["Sound Alerts"] = "聲音警告"
--[[Translation missing --]]
--[[ L["Sound alerts only work when you are in a group."] = "Sound alerts only work when you are in a group."--]] 
--[[Translation missing --]]
--[[ L["Sound Channel"] = "Sound Channel"--]] 
--[[Translation missing --]]
--[[ L["Sound Effects"] = "Sound Effects"--]] 
L["Sound file could not be played: %s"] = "無法播放音效檔案：%s"
--[[Translation missing --]]
--[[ L["Source"] = "Source"--]] 
L["Source Mode"] = "資料來源"
L["Spacing"] = "間距"
L["Spacing X"] = "間距 X"
L["Spacing Y"] = "間距 Y"
L["Spark"] = "火花"
L["Spec Default"] = "專精預設"
L["Spec:"] = "專精:"
L["Specialization data not available."] = "專精資料不可用"
--[[Translation missing --]]
--[[ L["Spell Name"] = "Spell Name"--]] 
L["Spell:"] = "法術:"
L["Spells"] = "法術"
L["Spells flagged as important by Blizzard."] = "被暴雪標記為重要的法術。"
--[[Translation missing --]]
--[[ L["Split (Mine + Others)"] = "Split (Mine + Others)"--]] 
L["Square"] = "方形"
L["Stack Anchor"] = "層數錨點"
L["Stack Count"] = "層數"
L["Stack Font"] = "層數字型"
L["Stack Minimum"] = "最小層數"
L["Stack Offset X"] = "層數 X 偏移"
L["Stack Offset Y"] = "層數 Y 偏移"
L["Stack Outline"] = "層數文字描邊"
L["Stack Scale"] = "層數縮放"
L["Stack Text"] = "層數文字"
L["Stack Text Color"] = "層數文字顏色"
--[[Translation missing --]]
--[[ L["Standalone"] = "Standalone"--]] 
L["Standard Buffs are also visible on frames."] = "標準增益效果也會顯示在框體上。"
L["START"] = "開始"
L["Start"] = "起始"
L["Start (Left/Top)"] = "起始 (左/上)"
L["Start = Left/Top, End = Right/Bottom depending on direction."] = "起始 = 左/上，末尾 = 右/下，取決於方向"
L["Start Delay (sec)"] = "開始延遲（秒）"
L["Start of Group"] = "分組起始"
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[起點：群組上方/左側。
中間：群組中央。
終點：群組下方/右側。]=]
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[起始: 分組上方/左側。
置中: 分組中間。
末尾: 分組下方/右側。]=]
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
L["Status Icon Text Settings"] = "狀態圖示文字設定"
L["Status Text"] = "狀態文字"
L["Status Text (Dead/Offline)"] = "狀態文字 (死亡/離線)"
L["Status Text Alpha"] = "狀態文字透明度"
L["Step %d of %d"] = "第 %d 步，共 %d 步"
L["Step 1: Click here with desired key combo"] = "步驟 1: 用所需按鍵組合點選此處"
L["Step 2: Select Action"] = "步驟 2: 選擇動作"
L["Step 3: Combat Condition (optional)"] = "步驟 3: 戰鬥條件 (可選)"
L["Step Editor"] = "步驟編輯器"
L["Step ID"] = "步驟 ID"
L["Steps"] = "步驟"
L["Style"] = "樣式"
--[[Translation missing --]]
--[[ L["Suffix"] = "Suffix"--]] 
L["Summary"] = "摘要"
L["Summary Step"] = "摘要步驟"
L["Summon"] = "召喚"
L["Summon Icon"] = "召喚圖示"
L["Switched to profile: %s"] = "已切換至設定檔：%s"
--[[Translation missing --]]
--[[ L["Symbiotic Relationship"] = "Symbiotic Relationship"--]] 
L["Sync"] = "同步"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[要同步 %s 設定嗎？

這將複製目前的 %s 設定至 %s，並保持同步。]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[要同步 %s 設定嗎？

這將把目前的 %s 設定複製到 %s，並保持兩者同步。]=]
L["Sync from WoW"] = "從魔獸同步"
L["Sync with %s"] = "與 %s 同步"
L["Sync: %s"] = "同步：%s"
L["Synced with %s"] = "已與 %s 同步"
L["Synced: %s"] = "已同步：%s"
L["Tank"] = "坦克"
L["Tanking (Red)"] = "正在拉怪 (紅色)"
L["Tanking Text"] = "坦克文字"
L["Tanks"] = "坦克"
--[[Translation missing --]]
--[[ L["Target Marker Icon"] = "Target Marker Icon"--]] 
L["Target Name"] = "目標 名稱"
L["Target Name Class Color"] = "目標 名稱 職業 顏色"
L["Target on cast"] = "目標施放"
L["Target Order"] = "目標指令"
L["Target Type:"] = "目標型別:"
L["Target Unit"] = "目標單位"
L["Target unit when click-casting"] = "點擊施法時的目標單位"
L["Targeted List"] = "目標名單"
L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "目標清單功能僅限隊伍模式使用。請切換到隊伍模式進行配置。"
L["Targeted Spell Alpha"] = "目標法術透明度"
L["Targeted Spell Click-Through"] = "目標法術點選穿透"
L["Targeted Spells"] = "目標法術"
L["Targeted Spells (on frames)"] = "目標鎖定法術（框體上）"
L["Targeted Spells can't tell %s apart (identical class/race/sex/role) — their casts won't show on frames."] = "目標法術無法區分 %s（相同的職業/種族/性別/角色）—它們的施法不會顯示在畫面上。"
L["Targeted Spells guesses who an enemy is targeting from their class, role, race, and sex. Members who share all four can't be told apart and won't show an icon."] = [=[目標定向法術會根據敵人的職業、角色、種族和性別來猜測其目標。如果成員同時具備這四項特徵，則無法區分，也不會顯示圖示。
]=]
L["Targeted Spells is back"] = "目標定向法術回歸"
L[ [=[Targeted Spells isn't available on raid frames — too many members share the same class, role, race, and sex to tell them apart.

Personal Targeted Spells still works for casts targeting you.]=] ] = "團隊框架中無法使用目標定向法術－因為太多成員的職業、角色、種族和性別相同，難以區分。個人定向法術仍然適用於以你為目標的施法。"
L["Targeting Fallback:"] = "備選目標:"
L["Targeting: %s"] = "目標：%s"
L["Test"] = "測試"
L["Test Count"] = "檢測計數"
L["Test Mode"] = "測試模式"
L["Test mode disabled."] = "測試模式已停用。"
L["Test mode enabled."] = "測試模式已啟用。"
L["Test mode ended — entering combat."] = "測試模式已結束 — 進入戰鬥。"
L["Test Mode: %s"] = "測試模式：%s"
L["Text"] = "文字"
L["Text Alpha"] = "文字字母"
L["Text Color"] = "文字顏色"
L["Text Colors:"] = "文字顏色:"
L["Text Designer"] = "文字設計器"
L["Text Designer is disabled"] = "文字設計器已停用"
L["Text Designer Preset"] = "文字設計器預設"
L["Text Elements"] = "文字元素"
L["Text Format"] = "文字格式"
L["Text Group"] = "文字組"
L["Text Groups"] = "文字群組"
L["Text Position"] = "文字位置"
L["Text Scale"] = "文字縮放"
L["Texts"] = "文字"
L["Texture"] = "材質"
L["Texture & Colors"] = "材質&顏色"
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = "第一張圖顯示框體上啟用中的覆蓋層邊框。第二張圖僅顯示標準首領減益效果圖示。"
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[框體邊框覆蓋完全由暴雪渲染，存在一些無法修正的視覺問題：

%s橘色邊框%s 會出現在%s無法驅散%s的 Boss 減益上。只有可驅散的減益會顯示標準的彩色邊框。

浮動的%s層數文字%s可能會顯示在框體上，與圖示分開。

此覆蓋並非完美的解決方案，在某些遭遇戰中可能顯示不佳。啟用風險請自行承擔。]=]
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[框體邊框覆蓋層完全由暴雪繪製，存在一些無法修正的視覺問題：

%s橘色邊框%s會出現在%s無法驅散%s的首領減益效果上。只有可驅散的減益效果才會顯示標準顏色邊框。

浮動的%s層數文字%s可能會與圖示分開出現在框體上。

此覆蓋層並非完美的解決方案，在某些遭遇戰中可能顯得不夠精緻。啟用前請自行斟酌風險。]=]
--[[Translation missing --]]
--[[ L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=]--]] 
L["These defaults apply to all text elements that haven't been individually customized."] = "這些預設設定適用於所有未單獨自訂的文字元素。"
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "這些設定在使用「陰影」描邊樣式時生效，使用更大的偏移獲得更明顯的陰影"
L["Thick Outline"] = "粗描邊"
L["Thickness"] = "厚度"
L["This allows normal clicking on unit frames to select targets while traveling."] = "這使得玩家在旅行過程中可以透過點擊單位框架來選擇目標。"
L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "更新後，無法配對這位 Battle.net 好友。請移除此規則並重新新增。"
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[此功能會在私有光環 Boss 減益啟用時，於整個單位框體周圍新增邊框。

重要：此邊框會針對所有 Boss 減益顯示，而不僅限於可驅散的減益。無法驅散的減益會顯示實線邊框。

邊框的外觀由暴雪控制，無法自訂 — 僅能調整大小。

您想現在設定此功能嗎？]=]
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[此功能會在私密光環首領減益效果生效時，於整個單位框體周圍加上邊框。

重要提示：邊框會在所有首領減益效果上出現，不只是可驅散的減益效果。無法驅散的減益效果會顯示實心邊框。

邊框的外觀由暴雪控制，無法自訂——只能調整大小。

要現在設定此功能嗎？]=]
L["This includes druid flight form, but not ground mounts."] = "這包括德魯伊的飛行形態，但不包括地面坐騎。"
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "這是暴雪精選的法術列表。由於暴雪只允許這些法術，因此無法添加其他法術。如果未來允許添加更多法術，我們會將其添加到此列表中。"
L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "這只會改變誰控制 DandersFrames 框架上的名稱 - 您稍後可以在暱稱設定中更改它。"
L["this option"] = "此選項"
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "此疊加層由暴雪提供，自訂選項有限。它與上方的 DandersFrames 疊層是分開的。"
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[此設定檔是為 %s%s%s 建立的。
部分綁定可能不相容於 %s%s%s。]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[此設定檔是為 %s%s%s 建立的。
部分綁定可能與 %s%s%s 不相容。]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "此設定與全域設定檔的值不同。點選重置按鈕以還原。"
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "此設定目前被使用中的自動佈局設定檔覆寫。若要變更，請在自動佈局分頁中編輯設定檔。"
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "此步驟會自動顯示使用者所有回答的總覽，且永遠是最後一步。"
L["This warning will not appear again after confirming."] = "確認後此警告將不再出現"
L["This will clear all of your custom blacklist toggles."] = "這將清除您所有自訂黑名單開關。"
L["Threat %"] = "威脅 ％"
L["Threat & Range"] = "威脅&範圍"
L["Threat Colors"] = "仇恨顏色"
L["Threat on Current Target"] = "目前目標面臨的威脅"
L["Threshold Mode"] = "閾值模式"
L["Time Remaining"] = "剩餘時間"
L["Timing"] = "時序"
L["Tint"] = "色調"
L["Tint Color"] = "著色顏色"
L["Tint Entire Bar"] = "給整個名條染色"
L["Tint Opacity"] = "著色不透明度"
L["To blacklist specific auras, see the Aura Blacklist tab."] = "若要將特定光環加入黑名單，請參閱光環黑名單頁面。"
L[ [=[to customise
this profile's settings]=] ] = [=[以自訂
此設定檔的設定]=]
L[ [=[to customise
this profile's settings]=] ] = "可自訂該佈局下的設定"
L["To fix the ElvUI compatibility issue:"] = "若要修正 ElvUI 相容性問題："
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "重新定位: 解鎖框體 (/df unlock) 並拖動定位器。"
L["Toggle Solo Mode"] = "單人模式開關"
L["Toggle Test Mode"] = "測試模式開關"
L["Too many to show here."] = "這裡無法展示全部。"
L["Tooltips"] = "滑鼠提示"
L["Top"] = "頂部"
L["Top Edge"] = "頂部邊緣"
L["Top Left"] = "左上"
L["Top Right"] = "右上"
L["Top to Bottom"] = "從上到下"
L["Total:"] = "總計："
L["Track Highest Duration"] = "追蹤最長持續時間"
L["Track Lowest Duration"] = "追蹤最短持續時間"
L["Trigger"] = "觸發器"
L["Trigger Mode"] = "觸發模式"
L["TRIGGERED BY"] = "觸發來源"
L["Truncate Mode"] = "截斷模式"
L["Truncation"] = "截斷"
L["Type"] = "類型"
L["Type /dfarena again to disable"] = "再次輸入 /dfarena 即可停用"
L["Type:"] = "類型："
L["UI Scale:"] = "UI縮放"
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "未勾選的類別不會被記錄。在重現錯誤之前，請停用冗餘類別，以確保緩衝區保持專注。"
L["Uninterruptible Color"] = "不間斷色彩"
L["Unit Frame"] = "單位框體"
L["Unit Frame Sorting"] = "單位框體排序"
L["Unit Selection"] = "單位選擇"
L["Units at or above this health percent are faded."] = "生命值達到或超過此百分比的單位將被淡出"
L["Units Per Row"] = "每行單位數"
L["Unknown"] = "未知"
L["Unknown error"] = "未知錯誤"
L["Unlock"] = "解鎖"
L["Unlock Frames"] = "解鎖框體"
L["Unnamed"] = "未命名"
L["Up"] = "上"
L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "用法：/df clearoverride <key|prefix|all>（有關按鍵的覆蓋，請參閱 /df overrides）"
L["Use"] = "使用"
L["USE"] = "使用"
L["Use %s"] = "使用 %s"
L["Use %s nicknames"] = "使用 %s 暱稱"
L["Use /df overrides for full details in chat"] = "輸入 /df overrides 可在聊天視窗查看完整詳情"
L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "使用 /df overrides 查看完整清單 — 活動佈局，或編輯其中一個進行檢查。"
L["Use Class Color"] = "使用職業顏色"
L["Use Current (%s)"] = "使用目前值 (%s)"
L["Use Current Value"] = "使用目前值"
L["Use Custom Colors"] = "使用自訂顏色"
L["Use Custom Pip Color"] = "使用自訂資源點顏色"
L["Use DandersFrames"] = "使用 DandersFrames"
L["Use DF Color Picker"] = "使用 DF 顏色選擇器"
L["Use DF Color Picker for All Addons"] = "為所有插件使用 DF 顏色選擇器"
L["Use FrameSort Addon"] = "使用 FrameSort 插件"
L["Use Group-Based Layout"] = "使用分組佈局"
L["Use recommended defaults"] = "使用建議的預設值"
L["Use Role Color"] = "使用職業顏色"
L["Use Seconds Instead of Percent"] = "使用 秒 而不是 百分比"
L["Use the + button above to add your first element."] = "使用上方的“+”按鈕新增您的第一個元素。"
L["Uses a single border per frame. Highest priority wins."] = "每個框體只使用單一邊框，優先度最高者勝出。"
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "使用施法追蹤來識別被 WoW 標記為秘密值的法術，僅追蹤你自己的施法。"
L["Uses party frame settings/position"] = "使用小隊框體的設定／位置"
L["Using highest duration trigger"] = "使用最長持續時間的觸發條件"
L["Using lowest duration trigger"] = "使用最短持續時間的觸發條件"
L["Using spec default"] = "使用專精預設值"
L["v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."] = "v%s 已載入。輸入 %s/df%s 開啟設定，若視窗跑到畫面外請輸入 %s/df resetgui%s。"
L["Valid range"] = "有效距離"
L["Value:"] = "值："
L["Vehicle"] = "載具"
L["Vehicle Icon"] = "載具圖示"
L["Vertical"] = "垂直"
L["Vertical Spacing"] = "垂直間距"
L["View Imported Macro"] = "檢視匯入的巨集"
L["Visibility"] = "可見性"
L["Volume"] = "音量"
L["Warlock"] = "術士"
L["Warn About Untrackable Duplicates"] = "警告：無法追蹤的重複數據"
L["Warnings + Errors"] = "警告 + 錯誤"
L["Warrior"] = "戰士"
L["Weight"] = "權重"
L["What should '%s' do with this setting?"] = "「%s」應該如何處理此設定？"
L["When \"%s\" selected:"] = "當選擇「%s」時："
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "關閉自動檢測時，手動選擇要監控的團隊增益"
L["When disabled: Click spell to open Binding Editor."] = "禁用後，點選法術選項卡中的任意法術後開啟綁定編輯器。"
L["When enabled, a new profile will be automatically"] = "啟用後，將自動建立新的設定檔"
L["When enabled, all pips use a single custom color instead of the class-specific default."] = "啟用後，所有資源點使用單一自訂顏色而非職業特定預設顏色"
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "啟用後，所有角色圖示在非戰鬥時顯示，以下過濾器僅在戰鬥中生效"
L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "啟用此功能後，點擊框架施放法術也會將此單位設為目標。可以在綁定編輯器中自訂綁定，覆蓋此設定。"
L["When enabled, click-casting bindings will be"] = "啟用後，點選施法綁定將會"
L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "啟用後，在飛行狀態下，點擊施法綁定將暫時停用。"
L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "啟用後，騎乘或德魯伊飛行形態時，點擊施法綁定將暫時停用。"
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "啟用後，Masque 美化光環圖示和邊框，DF 邊框設定將被禁用"
L["When enabled, shows incoming heals even if they would overheal."] = "啟用後，即使會過量治療也會顯示即將到來的治療"
L["When enabled, the group you are in will always be displayed first."] = "啟用後，你所在的分組將始終優先顯示"
L["When enabled: Click spell, press key to bind instantly."] = "啟用後，點選法術選項卡中的任意法術後按下任意鍵可直接綁定。"
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "當你遊玩相匹配的內容時，該內容下的佈局的自訂設定會覆蓋你全域設定。如果沒有匹配的佈局，則會直接使用全域設定。"
L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "選擇播放警報聲音的音效主控模式。主音量即使在音效或音樂靜音的情況下，也能保持警報聲音可聽見。"
L["Which aura data source would you like to use?"] = "你想使用哪種光環資料來源？"
L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "進度條顯示的是：所有來源的治療、僅來自你的治療，還是僅來自其他人的治療。"
L["While editing, each setting shows its override status:"] = "編輯期間，每項設定都會顯示其覆寫狀態："
L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "在團隊副本中，你只能編輯目前使用的版面。若要編輯其他佈局，請離開團隊副本。"
L["Whitelist buffs take priority for the expiring indicator."] = "白名單增益效果在即將到期指示器中享有優先權。"
L["WHITELISTED"] = "白名單"
L["Whole Alpha Pulse"] = "整體透明度脈動"
L["Width"] = "寬度"
L["Width / Length"] = "寬度 / 長度"
L["Will auto-create on switch"] = "切換時將自動建立"
L["Will replace existing Mythic layout"] = "將取代現有的史詩難度佈局"
L["Wipe"] = "滅團"
L["Wizard"] = "精靈"
L["Wizard '%s' saved!"] = "精靈「%s」已儲存！"
L["Wizard Builder"] = "精靈製作工具"
L["Wizard Details"] = "精靈詳情"
L["Wizard Name:"] = "精靈名稱："
L["Works when hovering frames. Action bars work when not hovering."] = "懸停框體時生效，未懸停時動作條正常工作"
L["World bosses, outdoor raids (1-40)"] = "世界首領、野外團隊（1-40人）"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = "您希望保留標準增益圖示並與光環設計器一起使用，還是讓光環設計器完全替換它們？"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = "你是想保留原有的增益圖示並與 Aura Designer 同時使用，還是讓 Aura Designer 完全取代它們？"
L["Would you like to set up your aura filters?"] = "是否要設定光環過濾規則？"
L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "WoW 12.0.5 版本移除了外掛程式對暴雪隊伍框架光環資料的存取權限。暴雪的原始碼已不再可用；DandersFrames 已自動切換到直接 API。"
L["Wrap"] = "披肩"
L["X Color"] = "X 顏色"
L["X Mark"] = "X 標記"
L["X Position"] = "X座標"
L["X Size"] = "X 大小"
L["Y Position"] = "Y座標"
L["Yellow=high, Orange=highest, Red=tanking."] = "黃色=高仇恨，橙色=最高仇恨，紅色=正在拉怪"
L["Yes"] = "是"
L["Yes, set it up"] = "是，開始設定"
L["You are not in a guild."] = "你並未加入公會"
L["Your nickname (broadcast)"] = "Your nickname (直播)"
L["YOUR PROFILES"] = "您的設定檔"
L["Z to A"] = "Z 到 A"
L["Zoom Icon"] = "縮放圖標"

