-- Populate DF_AllLocales["zhTW"] so Core.lua's ADDON_LOADED handler
-- can apply this locale's translations as an overlay if the user's
-- languageOverride selects it. No AceLocale interaction here — the
-- overlay step happens once the SavedVariable is actually populated,
-- which is only guaranteed at ADDON_LOADED time (not file-scope).
DF_AllLocales = DF_AllLocales or {}
DF_AllLocales.zhTW = {}
local L = DF_AllLocales.zhTW
L["    Show Frame Glow"] = "　　顯示框架發光"
L["    Show ZZZ Icon"] = "　　顯示 ZZZ 圖示"
L["— (shared across specs)"] = "—（跨專精共用）"
L["— click to edit"] = "—點擊以編輯"
L[" filter"] = "過濾器"
L[" filters"] = "過濾器"
L[" indicator"] = "指示器"
L[" indicators"] = "指示器"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ 注意: 點選穿透的圖示不會顯示滑鼠提示"
L["' profile."] = "」設定檔。"
L[" then "] = "然後"
L["\"%s\" will be overwritten."] = "「%s」將被覆寫。"
L["%"] = "%"
L["%d - %d players"] = "%d - %d 位玩家"
--[[Translation missing --]]
--[[ L["%d bindings"] = "%d bindings"--]] 
L["%d binds"] = "%d 個綁定"
L["%d blacklisted"] = "已拉黑 %d 個"
--[[Translation missing --]]
--[[ L["%d changed from default"] = "%d changed from default"--]] 
--[[Translation missing --]]
--[[ L["%d custom"] = "%d custom"--]] 
L["%d filters"] = "%d 個過濾器"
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
L["%d of %d IDs"] = "第 %d／%d 個編號"
--[[Translation missing --]]
--[[ L["%d of %d on"] = "%d of %d on"--]] 
--[[Translation missing --]]
--[[ L["%d of %d parts linked"] = "%d of %d parts linked"--]] 
--[[Translation missing --]]
--[[ L["%d of %d spells"] = "%d of %d spells"--]] 
L["%d of %d tracked"] = "已追蹤 %d／%d 個"
L["%d overridden"] = "%d 項已覆寫"
L["%d override"] = "%d 項覆寫"
L["%d overrides"] = "%d 項覆寫"
L["%d players"] = "%d 位玩家"
L["%d received"] = "%d 項已收到"
L["%d rules"] = "%d 項規則"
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
L["%d spells"] = "%d 個法術"
--[[Translation missing --]]
--[[ L["%d spells, from your Triggers"] = "%d spells, from your Triggers"--]] 
--[[Translation missing --]]
--[[ L["%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."] = "%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."--]] 
L["%d%% and above"] = "%d%% 以上"
L["%d-%d players"] = "%d-%d 位玩家"
L["%d-%d%%"] = "%d-%d%%"
L["%d-%ds"] = "%d-%d秒"
L["%ds and above"] = "%d秒以上"
--[[Translation missing --]]
--[[ L["%s - %s half"] = "%s - %s half"--]] 
--[[Translation missing --]]
--[[ L["%s - %s quarter"] = "%s - %s quarter"--]] 
--[[Translation missing --]]
--[[ L["%s - Full ring"] = "%s - Full ring"--]] 
L["%s - Position"] = "%s - 位置"
L["%s (%s only)"] = "%s（僅限 %s）"
L["%s (%s)"] = "%s（%s）"
L["%s (Copy)"] = "%s（複本）"
L["%s (currently %s)"] = "%s (目前 %s)"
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

Editing a filter changes it everywhere it is used.]=] ] = [=[%s是光環清單。你在此頁面建立它們；每個顯示元件接著在自己的頁面上選擇要使用的清單：

%s
%s
%s——位於過濾器群組內

%s的運作方式不同：這些分類是 Blizzard 所定，是固定的，你需在減益效果條頁面中選擇。光環設計師的減益效果群組使用相同的分類。

編輯過濾器會影響其所有使用之處。]=]
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s是光環清單。你在此頁面建立它們；每個顯示元件接著在自己的頁面上選擇要使用的清單：

%s
%s
%s——位於過濾器群組內

%s的運作方式不同：這些分類是 Blizzard 所定，是固定的，你需在減益效果條頁面中選擇。光環設計師的減益效果群組使用相同的分類。

編輯過濾器會影響其所有使用之處。]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[偵測到 %s。

要使用哪一款點擊施法外掛？]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "檢測到 %s 。你想使用哪個點選施法插件？"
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
L["%s settings reset to defaults."] = "%s 設定已重置為預設值。"
--[[Translation missing --]]
--[[ L["%s shown"] = "%s shown"--]] 
--[[Translation missing --]]
--[[ L["%s style: %s"] = "%s style: %s"--]] 
--[[Translation missing --]]
--[[ L["%s: %s position"] = "%s: %s position"--]] 
--[[Translation missing --]]
--[[ L["%s: %s size & style"] = "%s: %s size & style"--]] 
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%s全域：80%s %s——設定與全域相符，未儲存覆寫%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%s已修改%s %s——設定與全域不同。點擊%s %s重置%s %s以還原。%s"
--[[Translation missing --]]
--[[ L["%s's settings for every linked part are copied to %s now."] = "%s's settings for every linked part are copied to %s now."--]] 
L["(%d found)"] = "（找到 %d 個）"
L["(click header to edit)"] = "（點擊標題以編輯）"
L["(Empty)"] = "（空）"
L["(Global: %s)"] = "（全域：%s）"
L["(missing)"] = "（缺少）"
L["(none)"] = "（無）"
L["(offline)"] = "（離線）"
L["(skipped)"] = "(跳過)"
L["..."] = "..."
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=[」？

這將複製你目前的設定，然後套用所選的匯入分類。]=]
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=[」？

這將複製你目前的設定，然後套用所選的匯入分類。]=]
L["[Char]"] = "[角色]"
L["[Cus]"] = "[自訂]"
L["[Gen]"] = "[通用]"
L["[Linked]"] = "[已連結]"
L["[Override]"] = "[覆寫]"
L["[Party]"] = "[隊伍]"
L["[Raid]"] = "[團隊]"
L["[Unassigned]"] = "[未指定]"
L["+ Add"] = "+ 新增"
L["+ Add aura"] = "+ 新增光環"
L["+ Add Indicator"] = "+ 新增指示器"
L["+ Add Layout"] = "+ 新增布局"
L["+ Add Option"] = "+新增選項"
L["+ Add Step"] = "+ 新增步驟"
L["+ Add Trigger"] = "+新增觸發器"
L["+ Create Group"] = "+ 建立組"
L["+ Drop Item"] = "+丟棄物品"
L["+ Import Filter"] = "+匯入過濾器"
L["+ New"] = "+ 新增"
L["+ New Buff Filter"] = "+新增增益效果過濾器"
L["+ New Wizard"] = "+ 新增精靈"
L["+%d triggers"] = "+%d 個觸發條件"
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
• Pinned Frames]=] ] = [=[• 文字設計師（名稱、生命值、狀態與自訂文字）
• 增益效果疊層與持續時間
• 減益效果疊層與持續時間
• 寵物框架文字
• 鎖定法術持續時間
• 防禦圖示持續時間
• 所有圖示文字（復活、召喚等）
• 群組標籤（團隊）
• 鎖定清單
• 個人鎖定法術
• 光環設計師指示器
• 釘選框架]=]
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
• Pinned Frames]=] ] = [=[• 文字設計師（名稱、生命值、狀態與自訂文字）
• 增益效果疊層與持續時間
• 減益效果疊層與持續時間
• 寵物框架文字
• 鎖定法術持續時間
• 防禦圖示持續時間
• 所有圖示文字（復活、召喚等）
• 群組標籤（團隊）
• 鎖定清單
• 個人鎖定法術
• 光環設計師指示器
• 釘選框架]=]
L["0=Auto, Higher=On top of more elements"] = "0=自動, 數值越高=覆蓋更多元素"
L["1"] = "1"
L["1 = High"] = "1 = 高"
L["1 filter"] = "1 個過濾器"
L["1 received"] = "已收到 1 項"
L["1 rule"] = "1 項規則"
L["1. Open ElvUI config with %s/ec%s"] = "1. 使用 %s/ec%s 開啟 ElvUI 設定"
L["10 = Low"] = "10 = 低"
L["12.1 AuraContainer factory (build, filters, capability gate)"] = "12.1 光環容器工廠（建置、過濾器、能力閘門）"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. 前往 %s單位框體%s（左側選單）"
L["20 (Fixed)"] = "20（固定）"
L["20 players (fixed)"] = "20 位玩家（固定）"
L["25 icons from Google Material Symbols (Apache 2.0)"] = "25 個來自 Google Material Symbols 的圖示（Apache 2.0）"
--[[Translation missing --]]
--[[ L["2D Portrait"] = "2D Portrait"--]] 
L["3. Click %sGeneral%s at the top"] = "3. 點選頂部的 %s一般%s"
--[[Translation missing --]]
--[[ L["3D Model"] = "3D Model"--]] 
--[[Translation missing --]]
--[[ L["3D Portrait"] = "3D Portrait"--]] 
--[[Translation missing --]]
--[[ L["3D Rotation"] = "3D Rotation"--]] 
--[[Translation missing --]]
--[[ L["3D Zoom"] = "3D Zoom"--]] 
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. 向下捲動到 %s停用暴雪框體%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. 在 %s群組單位%s 底下，取消勾選 %s小隊%s 與 %s團隊%s"
L["6. Click the reload button when prompted"] = "6. 出現提示時點選重新載入按鈕"
L["A bar that drains as it expires"] = "隨光環消逝而縮短的長條"
L["A condition group is empty and is being ignored."] = "一個空的條件群組正被忽略。"
--[[Translation missing --]]
--[[ L["a debuff shows if it fits any ticked Show row."] = "a debuff shows if it fits any ticked Show row."--]] 
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[有幾件事要注意：只適用於隊伍，不支援團隊框架。如果兩個成員的職業、職責、種族和性別都相同，系統就無法區分他們，也就不會顯示圖示，但會用名字提醒你。

另外，這功能依賴暴雪目前的未正式支援行為。暴雪可能隨時更改；一旦改了，這個功能就會直接失效，而且沒有修正方法。也就是說，這功能不保證長期可用。]=]
--[[Translation missing --]]
--[[ L["A filter cannot drive this effect."] = "A filter cannot drive this effect."--]] 
--[[Translation missing --]]
--[[ L["A frame links to one other frame, so this replaces their current links."] = "A frame links to one other frame, so this replaces their current links."--]] 
L["A layout with this name already exists in %s"] = "此類別中已有名為 %s 的版面"
L["A newer version is available (%s). Get it on CurseForge."] = "有新版本可用（%s）。請至 CurseForge 下載。"
L["A page in this category has an overridden setting."] = "此分類中的頁面有已覆寫的設定。"
--[[Translation missing --]]
--[[ L["A page in this category has settings the layout changes."] = "A page in this category has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."] = "A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."--]] 
L["a placed indicator to remove it from the frame"] = "已放置的指示器可將其從框架上移除"
L["a placed indicator to reposition it on the frame"] = "已放置的指示器可重新調整其在框架上的位置"
--[[Translation missing --]]
--[[ L["A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."] = "A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."--]] 
L["A profile with this name already exists"] = "已有相同名稱的設定檔存在"
L["A resurrection is being cast on this player."] = "正在對此玩家施放復活。"
--[[Translation missing --]]
--[[ L["A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."] = "A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."--]] 
--[[Translation missing --]]
--[[ L["A ring holds at most %d bars."] = "A ring holds at most %d bars."--]] 
L["A row of icons that arranges itself as auras come and go."] = "會隨光環出現與消失自動排列的一排圖示。"
L["A short guide to filters and the displays that use them."] = "過濾器與使用它們的顯示元件簡介。"
L["A small coloured square"] = "一個帶有顏色的小方塊"
L["A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."] = "圖示角落的一個小標記。相較於變色，它在圖示縮小時仍能保持辨識度，且不會與驅散邊框衝突。"
L["A to Z"] = "A 到 Z"
--[[Translation missing --]]
--[[ L["A UI reload is needed"] = "A UI reload is needed"--]] 
L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = "WoW 的 API 變更使插件無法偵測敵人正在鎖定哪一位隊伍或團隊成員。群組框架上的「Targeted Spells」功能因此無法再運作，已被停用；不過「Personal Targeted Spells」顯示仍可使用，並會在敵人對你施法時提醒你。"
L["Abbreviate"] = "縮寫"
L["Abbreviate (K/M)"] = "縮寫 (千/百萬)"
L["Above Health Bar"] = "生命條上方"
L["Above Owner"] = "擁有者上方"
L["Above Party"] = "隊伍上方"
L["Above Raid"] = "團隊上方"
L["Absorb Amount"] = "吸收量"
L["Absorb Shield"] = "吸收護盾"
L["Absorbs"] = "吸收"
L["Accept from"] = "接受來源"
L["Accepted Text"] = "已接受文字"
L["Actions"] = "動作"
L["active"] = "啟用中"
L["Active"] = "啟用中"
L["Active Bindings"] = "啟用中的綁定"
L["Active Bindings (%d)"] = "啟用中的綁定（%d）"
L["ACTIVE INDICATORS"] = "使用中的指示器"
L["Active:"] = "啟用中："
L["Actually, disable it"] = "其實，停用它"
L["Add"] = "新增"
L["Add #showtooltip"] = "新增 #showtooltip"
L["Add /stopcasting"] = "新增 /stopcasting"
L["ADD A DEBUFF GROUP"] = "新增減益效果群組"
L["ADD A LAYOUT GROUP"] = "新增版面群組"
L["Add a nickname"] = "新增一個暱稱"
L["ADD AN INDICATOR"] = "新增指示器"
L["Add aura"] = "新增光環"
--[[Translation missing --]]
--[[ L["Add Bar"] = "Add Bar"--]] 
L["Add Color Stop"] = "新增顏色停駐點"
L["Add Filter"] = "新增過濾器"
L["Add from"] = "新增來源"
--[[Translation missing --]]
--[[ L["Add from a Filter"] = "Add from a Filter"--]] 
--[[Translation missing --]]
--[[ L["Add from a Spell"] = "Add from a Spell"--]] 
L["Add from Database"] = "從資料庫新增"
L["Add from:"] = "新增來源："
L["Add Group"] = "新增群組"
--[[Translation missing --]]
--[[ L["Add Indicator"] = "Add Indicator"--]] 
L["Add Item"] = "新增項目"
L["Add Layout"] = "新增版面"
L["Add New Binding"] = "新增綁定"
L["Add Nickname"] = "新增暱稱"
L["Add Offline Player"] = "新增離線玩家"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[從名單新增玩家，
或使用快速新增按鈕]=]
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[從名冊新增玩家
或使用快速新增按鈕]=]
--[[Translation missing --]]
--[[ L["Add players here to watch only them."] = "Add players here to watch only them."--]] 
--[[Translation missing --]]
--[[ L["Add Ring"] = "Add Ring"--]] 
L["Add Text Element"] = "新增文字元素"
--[[Translation missing --]]
--[[ L["Add to my frames"] = "Add to my frames"--]] 
L["Add Trigger"] = "新增觸發條件"
L["Added"] = "已新增"
L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."] = "已新增 #%d 作為未知法術編號——若編號有效，將顯示名稱與圖示。"
L["Added %s."] = "已新增 %s。"
--[[Translation missing --]]
--[[ L["Additional Filters"] = "Additional Filters"--]] 
L["Additive (ADD)"] = "相加（ADD）"
L["Addon Language"] = "外掛語言"
L["Addon nicknames conflict"] = "外掛暱稱衝突"
L["Adjust For Frame Border"] = "配合框體邊框調整"
L["ADVANCED"] = "進階"
L["Advanced"] = "進階"
--[[Translation missing --]]
--[[ L["Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."] = "Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."--]] 
L["Affected Elements"] = "受影響的元件"
L["AFK"] = "暫離"
L["AFK Icon"] = "暫離圖示"
L["Aggro"] = "仇恨"
L["AGGRO"] = "仇恨"
L["Aggro Flag"] = "仇恨標記"
L["Aggro Highlight"] = "仇恨高亮"
L["Aggro Settings"] = "仇恨設定"
L["Alert Below (%)"] = "低於警示值（%）"
L["Alert Below (seconds)"] = "低於警示值（秒）"
L["Alert if anyone is missing the buff"] = "當有玩家缺失該增益時警告"
L["Alert only if nobody has the buff"] = "當所有玩家未擁有該增益時警告"
L["Alert Text"] = "警示文字"
L["Alert When Expiring"] = "當即將過期時警告"
L["Alignment"] = "對齊方式"
L["All"] = "全部"
L["All %s movers are turned off under DandersFrames in /mover config."] = "所有 %s 移動器已在 DandersFrames 的 /mover config 中停用。"
L["ALL (AND)"] = "全部 (AND)"
--[[Translation missing --]]
--[[ L["All Addons"] = "All Addons"--]] 
--[[Translation missing --]]
--[[ L["All bindings, custom macros and saved consumables in the profile, and its options"] = "All bindings, custom macros and saved consumables in the profile, and its options"--]] 
L["All buffs"] = "所有增益效果"
L["All Buffs"] = "所有增益效果"
L["All Categories"] = "所有分類"
L["All Classes"] = "所有職業"
--[[Translation missing --]]
--[[ L["All Content"] = "All Content"--]] 
L["All Debuffs"] = "所有減益效果"
L["All Dispellable"] = "所有可驅散"
L["All Frames"] = "所有框架"
L["All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."] = "「所有框架」會在滑鼠位於任一框架上時，提升所有單位框架的顯示，讓整個群組都能清楚閱讀並可點擊。"
--[[Translation missing --]]
--[[ L["All good. Nothing needs your attention."] = "All good. Nothing needs your attention."--]] 
L["All Incoming"] = "所有進入"
L["All macros already imported."] = "所有巨集皆已匯入。"
L["All nicknames"] = "所有暱稱"
--[[Translation missing --]]
--[[ L["All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"] = "All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"--]] 
L["All players in a unified grid. Sorting applies raid-wide."] = "所有玩家在統一的網格中。排序套用於整個團隊。"
--[[Translation missing --]]
--[[ L["All Spells"] = "All Spells"--]] 
L["ALL triggers must be active"] = "所有觸發條件都必須成立"
--[[Translation missing --]]
--[[ L["All unit frame settings and positions, including the Unit Frames Settings page"] = "All unit frame settings and positions, including the Unit Frames Settings page"--]] 
L["Alpha"] = "透明度"
L["Alphabetical"] = "依字母排序"
L["Alphabetical (within class/role)"] = "依字母排序（依職業／職責分組）"
L["Already added."] = "已新增。"
--[[Translation missing --]]
--[[ L["Already added. Remove it from the list below to change it."] = "Already added. Remove it from the list below to change it."--]] 
L["Already in this filter."] = "已在此過濾器中。"
L["Already tracked in Any Buff."] = "已在「任何增益效果」中追蹤。"
L["Already tracked in My Buffs."] = "已在「我的增益效果」中追蹤。"
--[[Translation missing --]]
--[[ L["Also checked with auto-detect on, for the buffs your class can cast."] = "Also checked with auto-detect on, for the buffs your class can cast."--]] 
L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "點擊施法此單位時也將其設為你的目標。此設定會覆寫全域的「點擊施法時設為目標」設定。"
L["Also used by: %s"] = "同時被以下使用：%s"
L["Always"] = "永遠"
L["Always First"] = "永遠優先"
L["Always Green"] = "永遠為綠色"
L["Always Last"] = "永遠最後"
--[[Translation missing --]]
--[[ L["Always separate"] = "Always separate"--]] 
L["Ambience"] = "環境音"
L["An icon, square or bar, wherever you put it"] = "一個圖示、方塊或長條，你可放置於任何位置"
L["an indicator on the frame to expand its settings"] = "框架上的指示器可展開其設定"
L["Anchor"] = "錨點"
L["Anchor Point"] = "錨點位置"
L["Anchor Position"] = "錨點座標"
L["Anchor To"] = "錨定至"
L["Anchor To Frames"] = "錨定至框架"
L["Anchor To Party Frames"] = "錨定至隊伍框架"
L["Anchor To Raid Frames"] = "錨定至團隊框架"
L["AND"] = "且"
L["and"] = "和"
L["Angle  <name>"] = "角度  <name>"
--[[Translation missing --]]
--[[ L["Animate"] = "Animate"--]] 
L["Animate Health"] = "生命值變化動畫"
L["Animate Targeted List"] = "動畫化鎖定清單"
L["Animated Border"] = "動畫邊框"
--[[Translation missing --]]
--[[ L["Animation Blend Mode"] = "Animation Blend Mode"--]] 
L["Animation Color"] = "動畫顏色"
L["Animation Colour"] = "動畫顏色"
L["Animation Frequency"] = "動畫頻率"
L["Animation Inset"] = "動畫內縮"
L["Animation Length"] = "動畫長度"
L["Animation Offset X"] = "動畫偏移 X"
L["Animation Offset Y"] = "動畫偏移 Y"
L["Animation Particles"] = "動畫粒子"
L["Animation Scale"] = "動畫縮放"
L["Animation Thickness"] = "動畫粗細"
L["Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."] = "動畫依邊框各自執行，在較大型團隊中可能影響幀率。請謹慎用於高優先度警示。"
--[[Translation missing --]]
--[[ L["Another effect"] = "Another effect"--]] 
--[[Translation missing --]]
--[[ L["Any"] = "Any"--]] 
L["ANY (OR)"] = "任一 (OR)"
L["Any Buff"] = "任何增益效果"
L["Any buff in the spell database, from any caster — including your own."] = "法術資料庫中任何施法者施放的任何增益效果——包括你自己的。"
L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "任何可被驅散的減益效果，無論你本身是否能夠驅散它。"
--[[Translation missing --]]
--[[ L["any debuff with a dispel type."] = "any debuff with a dispel type."--]] 
L["Any Dispel Type"] = "任何驅散類型"
--[[Translation missing --]]
--[[ L["Any look, driven by one spell"] = "Any look, driven by one spell"--]] 
L["Any Target"] = "任意目標"
L["ANY trigger activates the effect"] = "任一觸發條件成立即啟動效果"
L["Appearance"] = "外觀"
L["Apply"] = "應用"
L["Apply to"] = "套用至"
L["Apply to All"] = "套用至全部"
L["Apply to Frames:"] = "好友"
L["Arcane Intellect (Mage)"] = "奧術智慧（法師）"
L["are independent of Aura Filters."] = "獨立於光環過濾器之外。"
L["are secret-tracked"] = "為秘密追蹤值"
L["Are you sure?"] = "確定嗎？"
L["Arena"] = "競技場"
L["Arena header will show using raid1-5 unit IDs"] = "競技場標頭將使用 raid1-5 單位編號顯示"
L["Arena mode %sDISABLED%s"] = "競技場模式 %s已停用%s"
L["Arena mode %sENABLED%s for testing"] = "競技場模式已 %s啟用%s 以供測試"
L["Arrange Groups In"] = "分組排列方式"
L["Arrange In"] = "排列方式"
L["Arrange Players In"] = "玩家排列方式"
--[[Translation missing --]]
--[[ L["Arrangement"] = "Arrangement"--]] 
L["Assist"] = "輔助"
L["Assist Text"] = "輔助文字"
L["Asterisk  name*"] = "星號  name*"
L["At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."] = "至少必須勾選一個法術編號。取消勾選法術本身即可停止追蹤。"
--[[Translation missing --]]
--[[ L["At most %d rings."] = "At most %d rings."--]] 
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "將把手錨定至容器、第一個可見單位，或最後一個可見單位。"
L["Attach To"] = "錨定至"
--[[Translation missing --]]
--[[ L["Attached"] = "Attached"--]] 
--[[Translation missing --]]
--[[ L["Attached (into health)"] = "Attached (into health)"--]] 
--[[Translation missing --]]
--[[ L["Attached (overflows)"] = "Attached (overflows)"--]] 
--[[Translation missing --]]
--[[ L["Attached (wraps back)"] = "Attached (wraps back)"--]] 
L["Attached + Overflow"] = "附加＋溢出"
L["Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."] = "「附加」會將每個寵物放在其擁有者框架旁，讓你能一併閱讀。「獨立寵物群組」會將所有寵物收集成一個可放置於任何位置的區塊。此頁面其餘設定會依你的選擇而變化。"
L["Attached to Health"] = "附加至生命值條"
L["Attached to Owner"] = "附加至擁有者"
L["Attack Ping"] = "攻擊提示音"
L["Aura Blacklist"] = "光環黑名單"
L["Aura Blacklist reset to defaults."] = "光環黑名單已重置為預設值。"
--[[Translation missing --]]
--[[ L["Aura Colors"] = "Aura Colors"--]] 
L["Aura Data Source"] = "光環資料來源"
L["Aura Designer"] = "光環設計師"
L["Aura Designer (incl. sounds)"] = "光環設計師（含音效）"
L["Aura Designer Alpha"] = "光環設計師透明度"
L["Aura Designer filter groups and effects can use any of these filters."] = "光環設計師的過濾器群組與效果可使用以下任何過濾器。"
L["Aura Designer is active alongside Buffs."] = "光環設計師與增益效果條同時作用中。"
L["Aura Designer is disabled"] = "光環設計師已停用"
L["Aura Designer Preset"] = "光環設計師預設"
--[[Translation missing --]]
--[[ L["Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."] = "Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."--]] 
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[光環設計器支援治療專精及強化喚能師。

您可以使用上方的下拉式選單手動選擇專精，以預先設定指示器。]=]
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "光環編輯器支援治療專精與增輝喚魔師。您可透過上方下拉選單手動選擇專精，以預先設定指示器。"
L["Aura Designer Template"] = "光環設計師範本"
L["Aura Designer Tooltips"] = "光環設計師提示框"
L["Aura Duration Update Rate"] = "光環持續時間更新頻率"
L["Aura Filter Setup"] = "光環過濾器設定"
L["Aura Filters"] = "光環過濾器"
L["Aura Filters only affect the"] = "光環過濾器僅影響"
--[[Translation missing --]]
--[[ L["Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."] = "Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."--]] 
L["Aura row drivers: rebuild vs tuning vs style, retargets"] = "光環列驅動：重建 vs 微調 vs 樣式，重新鎖定目標"
L["Auras"] = "光環"
L["Auras Alpha"] = "光環透明度"
L["Auras displayed in the"] = "顯示於"
--[[Translation missing --]]
--[[ L["Auto"] = "Auto"--]] 
L["Auto (%s)"] = "自動（%s）"
L["Auto (detect class)"] = "自動（檢測職業）"
L["Auto (detect spec)"] = "自動（偵測專精）"
L["Auto (detect)"] = "自動（偵測）"
L["Auto (Spec Default)"] = "自動（專精預設）"
--[[Translation missing --]]
--[[ L["Auto (texture's own)"] = "Auto (texture's own)"--]] 
L["Auto (use client language)"] = "自動（使用用戶端語言）"
L["Auto Layout"] = "自動版面"
--[[Translation missing --]]
--[[ L["Auto Layout \"%s\" is active"] = "Auto Layout \"%s\" is active"--]] 
L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."] = "自動版面「%s」使用中。請於自動版面頁面解鎖以移動其框架。"
L["Auto Layouts"] = "自動版面"
L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "自動版面僅能變更釘選框架是否顯示（啟用）。其他所有釘選框架設定皆跨版面共用。"
--[[Translation missing --]]
--[[ L["Auto Layouts change your raid frames by content. Party frames are not affected."] = "Auto Layouts change your raid frames by content. Party frames are not affected."--]] 
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "自動版面是僅限團隊使用的功能。請切換至團隊模式以依內容類型與人數設定自動版面切換。"
L["Auto Layouts is disabled"] = "自動版面已停用"
L["Auto Layouts module not loaded."] = "自動版面模組未載入。"
L["Auto-add DPS"] = "自動新增傷害輸出"
L["Auto-add Healers"] = "自動新增治療者"
L["Auto-add Tanks"] = "自動新增坦克"
L["Auto-create disabled"] = "自動建立已停用"
L["Auto-Create Profiles"] = "自動建立設定檔"
L["Auto-create profiles disabled. Profiles will not be created for new loadouts."] = "自動建立設定檔已停用。不會為新配置建立設定檔。"
L["Auto-create profiles enabled."] = "自動建立設定檔已啟用。"
L["Auto-create profiles for loadouts"] = "為配置自動建立設定檔"
L["Auto-created profile: %s"] = "自動建立的設定檔：%s"
L["Auto-detect (your class's buff)"] = "自動偵測（你職業的增益效果）"
L["Auto-Fit Border to Frame Size"] = "邊框自動配合框體大小"
--[[Translation missing --]]
--[[ L["Automatic"] = "Automatic"--]] 
L["Automatically add players by role when they join your group."] = "成員加入群組時依職責自動新增。"
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "透過 RAID_PLAYER_DISPELLABLE 過濾器自動偵測玩家可驅散的減益效果。可在 “驅散覆蓋” 頁面設定覆蓋效果。"
L["Auto-Populate"] = "自動填入"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "自動設定檔「%s」已啟用（%s，%d 位玩家）"
L["Auto-profile deactivated (profile deleted)"] = "自動設定檔已停用（設定檔已刪除）"
L["Auto-profile deactivated, using global settings"] = "自動設定檔已停用，使用全域設定"
L["Auto-profile evaluation and runtime overlay"] = "自動設定檔評估與執行期覆蓋層"
L["Auto-Profile Overrides"] = "自動設定檔覆寫"
L["Auto-share on group join"] = "加入隊伍時自動分享"
L["Auto-Switch by Spec"] = "依專精自動切換"
L["Auto-switched to profile: %s"] = "已自動切換至設定檔：%s"
L["Auto-switching disabled"] = "自動切換已停用"
L["Available Profiles"] = "可用的設定檔"
L["A-Z"] = "A-Z"
L["B.net"] = "B.net"
L["Back"] = "返回"
--[[Translation missing --]]
--[[ L["Back to Effects"] = "Back to Effects"--]] 
L["Back to List"] = "返回清單"
L["Background"] = "背景"
L["Background Alpha"] = "背景透明度"
L["Background Color"] = "背景顏色"
L["Background Fill"] = "背景填色"
L["Background Mode"] = "背景模式"
L["Background Only"] = "僅背景"
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[僅背景：一般實心背景
僅缺少生命值：於缺少生命值處顯示上色長條
兩者：兩者皆顯示]=]
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[僅背景: 普通純色背景
僅缺失生命值: 在缺失生命值處顯示彩色條
兩者: 同時顯示]=]
L["Background Texture"] = "背景材質"
L["Bar"] = "長條"
L["Bar Color"] = "長條顏色"
L["Bar Height"] = "長條高度"
L["Bar Style"] = "長條樣式"
L["Bar Texture"] = "長條材質"
L["Bar Width"] = "長條寬度"
L["Bars"] = "長條"
L["Bars & Overlays"] = "長條與覆蓋層"
--[[Translation missing --]]
--[[ L["Bars in this ring"] = "Bars in this ring"--]] 
--[[Translation missing --]]
--[[ L["Bars or Ring, ring size and portrait."] = "Bars or Ring, ring size and portrait."--]] 
--[[Translation missing --]]
--[[ L["Bars Text Template"] = "Bars Text Template"--]] 
L["Based on"] = "依據"
L["Battle Shout (Warrior)"] = "戰鬥怒吼（戰士）"
L["Battlegrounds"] = "戰場"
L["Before You Enable"] = "啟用前須知"
L["Before you turn it on"] = "在啟用之前"
L["Behavior"] = "行為"
--[[Translation missing --]]
--[[ L["Behaviour"] = "Behaviour"--]] 
--[[Translation missing --]]
--[[ L["Behind the Bars"] = "Behind the Bars"--]] 
L["Below Health Bar"] = "生命條下方"
L["Below Owner"] = "擁有者下方"
L["Below Party"] = "隊伍下方"
L["Below Raid"] = "團隊下方"
--[[Translation missing --]]
--[[ L["Bevel"] = "Bevel"--]] 
L["BG Carrier"] = "戰場攜帶物"
L["BG Carrier Icon"] = "戰場攜帶物圖示"
L["Big Defensives"] = "重要防禦技能"
L["Bind Action"] = "綁定動作"
L["Bind Item"] = "綁定物品"
L["Bind Spell"] = "綁定法術"
L["Binding Tooltips"] = "綁定提示框"
L["Binding:"] = "綁定："
L["Bindings only cast their assigned spell"] = "綁定僅施放指定的法術"
L["BINDS"] = "綁定"
--[[Translation missing --]]
--[[ L["Binds"] = "Binds"--]] 
--[[Translation missing --]]
--[[ L["Bleed"] = "Bleed"--]] 
L["Bleed / Enrage"] = "流血／狂暴"
--[[Translation missing --]]
--[[ L["Bleed effects."] = "Bleed effects."--]] 
L["Blend"] = "混合"
L["Blend %"] = "混合 %"
L["Blend Colors Smoothly"] = "平滑混合顏色"
L["Blend Mode"] = "混合模式"
--[[Translation missing --]]
--[[ L["Blessing of Kings"] = "Blessing of Kings"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Might"] = "Blessing of Might"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Salvation (Paladin)"] = "Blessing of Salvation (Paladin)"--]] 
L["Blessing of the Bronze (Evoker)"] = "青銅之賜（喚能師）"
--[[Translation missing --]]
--[[ L["Blessing of Wisdom"] = "Blessing of Wisdom"--]] 
L["Blink"] = "閃爍"
L["Blizzard"] = "Blizzard"
L["Blizzard (Default)"] = "暴雪（預設）"
L["Blizzard Click-Casting"] = "Blizzard 點擊施法"
L["Blizzard click-casting profile reset to default."] = "Blizzard 點擊施法設定檔已重置為預設值。"
--[[Translation missing --]]
--[[ L["Blizzard Flags"] = "Blizzard Flags"--]] 
L["Blizzard Frame Settings"] = "暴雪框體設定"
L["Blizzard Frames"] = "Blizzard 框架"
L["Blizzard Mode"] = "Blizzard 模式"
L["Blizzard Overlay"] = "Blizzard 覆蓋層"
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
frames where you use DandersFrames bindings.]=] ] = [=[Blizzard 內建的點擊施法可能與
DandersFrames 的點擊施法設定衝突。

我們建議清除 Blizzard 綁定，
於你使用 DandersFrames 綁定的框架上。]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[暴雪內建的點選施法可能與
DandersFrames 的點選施法設定衝突。

建議清除暴雪在你使用
DandersFrames 綁定的框體上的綁定。]=]
L["Blizzard's debuff categories"] = "Blizzard 的減益效果分類"
L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = "Blizzard 的原生覆蓋層同時涵蓋一般減益效果與頭目減益效果（私有光環），但自訂選項有限。"
L["Blocked"] = "已封鎖"
L["Blocked by you"] = "被你封鎖"
L["Blocked: contained formatting codes"] = "已封鎖：含有格式代碼"
L["Blocked: contains a filtered word"] = "已封鎖：含有過濾字詞"
L["Blocked: empty"] = "已封鎖：空白"
L["Blocked: too long"] = "已封鎖：過長"
L["Blue"] = "藍色"
L["Border"] = "邊框"
L["Border & Tint"] = "邊框與色調"
L["Border Alpha"] = "邊框透明度"
L["Border Animation"] = "邊框動畫"
L["Border Blend Mode"] = "邊框混合模式"
L["Border Color"] = "邊框顏色"
L["Border Color Source"] = "邊框顏色來源"
L["Border Gradient"] = "邊框漸層"
L["Border Inset"] = "邊框內縮"
L["Border Mode:"] = "邊框模式："
L["Border Offset X"] = "邊框偏移 X"
L["Border Offset Y"] = "邊框偏移 Y"
L["Border Opacity"] = "邊框不透明度"
L["Border Scale"] = "邊框縮放"
L["Border Shadow"] = "邊框陰影"
L["Border Size"] = "邊框大小"
L["Border Style"] = "邊框樣式"
L["Border Texture"] = "邊框材質"
L["Border Thickness"] = "邊框粗細"
--[[Translation missing --]]
--[[ L["BOSS"] = "BOSS"--]] 
--[[Translation missing --]]
--[[ L["Boss"] = "Boss"--]] 
--[[Translation missing --]]
--[[ L["Boss %d"] = "Boss %d"--]] 
--[[Translation missing --]]
--[[ L["Boss Color"] = "Boss Color"--]] 
L["Boss Debuffs"] = "頭目減益效果"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "首領減益 (私有光環) 是暴雪對插件隱藏的特殊減益"
L["Boss Debuffs only trigger"] = "頭目減益效果僅會觸發"
--[[Translation missing --]]
--[[ L["Boss Layout"] = "Boss Layout"--]] 
L["Boss NPCs"] = "頭目 NPC"
L["Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."] = "頭目、職責與優先減益效果已自動排序至該列最前方。這也會使其顯示得更大並加上標記，讓你能一目了然，無需額外設定放置位置。"
L["Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."] = "即使持續時間已超過閾值，頭目、職責與優先減益效果仍會保持顯示。"
L["Both"] = "兩者皆是"
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[%s 與 %s 都設定為在你的框架上顯示暱稱。

應由哪一個決定此處顯示的名稱？]=]
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[%s 與 %s 都設定為在你的框架上顯示暱稱。

應由哪一個決定此處顯示的名稱？]=]
--[[Translation missing --]]
--[[ L["Both Directions"] = "Both Directions"--]] 
--[[Translation missing --]]
--[[ L["Both frames match. Change either one and the other follows."] = "Both frames match. Change either one and the other follows."--]] 
--[[Translation missing --]]
--[[ L["Both frames put it in the same place. Moving it on either frame moves it on both."] = "Both frames put it in the same place. Moving it on either frame moves it on both."--]] 
--[[Translation missing --]]
--[[ L["Both frames share its size and style. Change it on either frame and both change."] = "Both frames share its size and style. Change it on either frame and both change."--]] 
L["Bottom"] = "下"
L["Bottom Center"] = "下中"
L["Bottom Edge"] = "下緣"
L["Bottom Left"] = "左下"
L["Bottom Right"] = "右下"
L["Bottom to Top"] = "由下至上"
L["Bounce"] = "彈跳"
L["Bound: %s"] = "已綁定：%s"
L["Brackets  [name]"] = "括號  [name]"
L["Branch"] = "分支"
L["Branching Rules"] = "分支規則"
--[[Translation missing --]]
--[[ L["Brewmaster Stagger"] = "Brewmaster Stagger"--]] 
L["Buff Bar"] = "增益效果條"
L["BUFF BLACKLIST"] = "增益黑名單"
L["Buff Dropped"] = "增益效果消失"
L["Buff Filters"] = "增益效果過濾器"
L["Buff Icon"] = "增益效果圖示"
L["Buff Icons"] = "增益圖示"
L["Buff Icons Click-Through"] = "增益圖示點選穿透"
L["Buff Tooltips"] = "增益效果提示框"
L["Buffs"] = "增益效果"
L["Buffs are disabled. Aura Designer is managing your auras."] = "增益效果已停用。光環設計師正在管理你的光環。"
L["Buffs flagged by Blizzard to show up on raid frames."] = "被暴雪標記為應顯示在團隊框體上的增益效果。"
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "設定為在戰鬥中顯示於團隊框架的增益效果，例如自身施放的持續治療效果。"
L["Buffs from your own class, and only when you cast them."] = "僅限你自己職業施放的增益效果。"
L["Buffs kept alongside Aura Designer."] = "與光環設計師同時保留的增益效果。"
L["Buffs that belong to none of the filters above."] = "不屬於上方任何過濾器的增益效果。"
L["Buffs that can be right-click cancelled."] = "可被右鍵點選取消的增益"
L["Buffs that cannot be cancelled by the player."] = "無法被玩家取消的增益"
L["Buffs to Check (Manual Mode)"] = "要檢查的增益效果（手動模式）"
L["Buffs turned off — Aura Designer is replacing them."] = "增益效果已停用——由光環設計師取代。"
L["Buffs:"] = "增益效果："
L["Bug Fixes"] = "錯誤修正"
L["Build and edit your buff filters in the Filter Designer."] = "在過濾器設計師中建立與編輯你的增益效果過濾器。"
--[[Translation missing --]]
--[[ L["Building the list of settings..."] = "Building the list of settings..."--]] 
L["Building: "] = "建構中："
L["Built-In Filters"] = "內建過濾器"
L["Built-in filters are curated"] = "內建過濾器經過精心策劃"
L["Built-in filters can't be renamed or deleted."] = "內建過濾器無法重新命名或刪除。"
L["Built-in Wizards"] = "內建精靈"
L["By Health %"] = "按生命值百分比"
--[[Translation missing --]]
--[[ L["By Me"] = "By Me"--]] 
L["By Power Type"] = "依能量類型"
L["Cancel"] = "取消"
L["Cancel Fade on Dispellable Debuff"] = "可驅散減益效果時取消淡出"
L["Cancelable"] = "可取消的增益"
L["Cannot change frame type during combat."] = "戰鬥中無法變更框架類型。"
L["Cannot delete Default profile."] = "無法刪除預設設定檔。"
L["Cannot delete the default profile"] = "無法刪除預設設定檔"
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "框體未鎖定時無法禁用測試模式，請先鎖定框體。"
L["Cannot Edit"] = "無法編輯"
L["Cannot enter test mode during combat."] = "戰鬥中無法進入測試模式。"
L["Cannot rename the default profile"] = "無法重新命名預設設定檔"
L["Cannot switch profiles during combat"] = "戰鬥中無法切換設定檔"
L["Cannot toggle arena mode during combat"] = "戰鬥中無法切換競技場模式"
L["Cannot toggle test mode during combat."] = "戰鬥中無法切換測試模式。"
L["Cannot unlock - container doesn't exist!"] = "無法解鎖——容器不存在！"
L["Cannot unlock - failed to create mover frame!"] = "無法解鎖——建立移動器框架失敗！"
L["Cannot unlock frames during combat."] = "戰鬥中無法解鎖框架。"
L["Cannot use this action in combat."] = "戰鬥中無法使用此動作。"
L["Carrier Text"] = "攜帶物文字"
L["cast a resurrection spell instead."] = "改為施放復活法術。"
--[[Translation missing --]]
--[[ L["Cast Bar"] = "Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Cast Bar Alpha"] = "Cast Bar Alpha"--]] 
--[[Translation missing --]]
--[[ L["Cast By You"] = "Cast By You"--]] 
L["Cast on DOWN"] = "按下時施法"
L["Cast on mouse down"] = "按下滑鼠時施放"
--[[Translation missing --]]
--[[ L["Caster Name"] = "Caster Name"--]] 
L["Casting Text"] = "施法中文字"
L["CATEGORIES"] = "分類"
L["Categories"] = "分類"
L["Categories shown here are hidden from the main debuff bar automatically."] = "此處顯示的分類會自動從主減益效果條隱藏。"
L["Category Filters"] = "分類過濾"
L["CC effects like stuns, roots, and incapacitates."] = "昏迷、禁錮等控場效果。"
L["Center"] = "置中"
L["Center (Horizontal)"] = "置中（水平）"
L["Center (Vertical)"] = "置中（垂直）"
L["Center Left"] = "左中"
L["Center Mode"] = "置中模式"
L["Center of Group"] = "群組置中"
L["Center Right"] = "右中"
L["Change this layout's name, or the player range that activates it."] = "變更此版面的名稱，或啟用它的玩家人數範圍。"
--[[Translation missing --]]
--[[ L["Changed from default"] = "Changed from default"--]] 
--[[Translation missing --]]
--[[ L["Changed from preset"] = "Changed from preset"--]] 
--[[Translation missing --]]
--[[ L["Changed in this section"] = "Changed in this section"--]] 
--[[Translation missing --]]
--[[ L["Changed Settings"] = "Changed Settings"--]] 
L["Changelog"] = "更新紀錄"
--[[Translation missing --]]
--[[ L["Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."] = "Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."--]] 
L["Changes the Blizzard game setting 'nameplateShowOffscreen', which decides whether enemies outside your view still get a nameplate. This feature spots casts by watching the game's enemy nameplates, so with the setting off an enemy casting behind you is missed until you turn to face it — even if you have it targeted. Note that this is a game setting, not a DandersFrames one: it applies to your whole account and changes the game's nameplates everywhere."] = "變更 Blizzard 遊戲設定「nameplateShowOffscreen」，此設定決定視野外的敵人是否仍會顯示命名板。此功能透過觀察遊戲的敵方命名板來偵測施法，因此若此設定關閉，即使你已鎖定目標，背後敵人的施法也會直到你轉身面對時才會被偵測到。請注意這是遊戲本身的設定，而非 DandersFrames 的設定：它會套用至你整個帳號，並在遊戲中所有地方改變命名板。"
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[變更外掛語言需要重新載入介面才能生效。

要立即重新載入嗎？]=]
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[變更外掛語言需要重新載入介面才能生效。

要立即重新載入嗎？]=]
--[[Translation missing --]]
--[[ L[ [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=] ] = [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=]--]] 
L["Channel"] = "引導"
L["Channel:"] = "引導："
L["Character"] = "角色"
L["Character / text"] = "角色／文字"
L["Character Import"] = "角色匯入"
L["Character Imports"] = "角色匯入"
--[[Translation missing --]]
--[[ L["Charged Pip"] = "Charged Pip"--]] 
L["Chase"] = "追逐"
--[[Translation missing --]]
--[[ L["Choose an aura first."] = "Choose an aura first."--]] 
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "決定 DandersFrames 如何讀取增益效果、減益效果、防禦性技能以及用於驅散檢測的光環資料。"
L["Choose Icon"] = "選擇圖示"
--[[Translation missing --]]
--[[ L["Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."] = "Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."--]] 
L["Choose whether to enable the frame border overlay."] = "選擇是否啟用框體邊框覆蓋層。"
--[[Translation missing --]]
--[[ L["Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."] = "Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."--]] 
L["Choose which groups to display."] = "選擇要顯示的群組。"
L["Circle"] = "圓形"
L["Clamp Mode"] = "限制模式"
L["Class"] = "職業"
--[[Translation missing --]]
--[[ L["Class / Reaction"] = "Class / Reaction"--]] 
--[[Translation missing --]]
--[[ L["Class Buffs (WoW Forever)"] = "Class Buffs (WoW Forever)"--]] 
L["Class Color"] = "職業顏色"
L["Class Color Alpha"] = "職業顏色透明度"
L["Class Colors"] = "職業顏色"
--[[Translation missing --]]
--[[ L["Class Cooldowns"] = "Class Cooldowns"--]] 
L["Class Filter"] = "職業過濾器"
--[[Translation missing --]]
--[[ L["Class Icon"] = "Class Icon"--]] 
--[[Translation missing --]]
--[[ L["Class Options"] = "Class Options"--]] 
L["Class Power"] = "職業資源"
L["Class Power Pips"] = "職業資源點"
L["Class Priority"] = "職業優先度"
--[[Translation missing --]]
--[[ L["Classes"] = "Classes"--]] 
--[[Translation missing --]]
--[[ L["Classes and Cooldowns"] = "Classes and Cooldowns"--]] 
L["Classic"] = "經典"
--[[Translation missing --]]
--[[ L["Classification"] = "Classification"--]] 
--[[Translation missing --]]
--[[ L["Classification Border"] = "Classification Border"--]] 
--[[Translation missing --]]
--[[ L["Classification Colors"] = "Classification Colors"--]] 
L["Clear"] = "清除"
L["Clear All"] = "全部清除"
L["Clear All Bindings"] = "清除所有綁定"
L["Clear Assignment"] = "清除指派"
L["Clear Blizzard Bindings"] = "清除 Blizzard 綁定"
L["Clear Log"] = "清除日誌"
L["Clear Log After (Days, 0 = Never)"] = "幾天後清除日誌（0=永不清除）"
L["clear stuck auto-layout overrides"] = "清除卡住的自動版面覆寫"
L["Cleared %d override(s) from layout \"%s\":"] = "已清除版面「%s」的 %d 項覆寫："
L["Clearing is permanent — Blizzard's click-casting bindings cannot be restored afterwards."] = "清除為永久性動作——Blizzard 的點擊施法綁定之後將無法復原。"
L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "清除此版面的光環設計師預設覆寫，使其跟隨你的全域光環設計師預設。"
L["Click"] = "點擊"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "點擊設定檔上的 %s編輯設定%s 以自訂它。這會帶你前往設定分頁，頂端會出現編輯橫幅。編輯時，你變更的任何設定都只會被儲存為該設定檔的覆寫值。"
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "完成後點擊 %s結束編輯%s。你的覆寫將儲存至設定檔。若你將設定改回與全域相符，覆寫將自動移除。"
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "點選色塊開啟顏色選擇器，這些設定在小隊和團隊框體間共享"
L["Click a setting to link it to your wizard"] = "點選設定項以將其連結到你的精靈"
--[[Translation missing --]]
--[[ L["Click and hold to reset to the default"] = "Click and hold to reset to the default"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to the preset"] = "Click and hold to reset to the preset"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to your global value"] = "Click and hold to reset to your global value"--]] 
--[[Translation missing --]]
--[[ L["Click casting is not available."] = "Click casting is not available."--]] 
L["Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"] = "點擊圖示以複製路徑 • 圖示為白色，可用 SetVertexColor() 上色"
L["Click item slot to bind"] = "點擊物品欄位以綁定"
L["Click macro to bind"] = "點擊巨集以綁定"
L["Click or drag a spell onto the frame to place it"] = "點選或拖曳法術到框體上以放置"
L["Click 'Save' to add current color"] = "點擊「儲存」以新增目前顏色"
L["Click spell to bind"] = "點擊法術以綁定"
L["Click to assign a profile that activates"] = "點擊以指派啟用的設定檔"
L["Click to assign a specific profile"] = "點擊以指派特定設定檔"
L["Click to bind..."] = "點擊以綁定..."
L["Click to change assignment"] = "點擊以變更指派"
L["Click to copy texture path"] = "點擊以複製材質路徑"
L["Click to cycle through steps"] = "點選以循環切換步驟"
L["Click to edit"] = "點擊以編輯"
L["Click to edit range"] = "點擊以編輯範圍"
L["Click to open settings"] = "點擊以開啟設定"
L["Click to open the position panel"] = "點擊以開啟位置面板"
L["Click to set branch target"] = "點選以設定分支目標"
--[[Translation missing --]]
--[[ L["Click to show the full banner on the page again."] = "Click to show the full banner on the page again."--]] 
--[[Translation missing --]]
--[[ L["Click to stop watching this player."] = "Click to stop watching this player."--]] 
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[點擊以同步隊伍與團隊的 %s 設定。
其中一個模式的變更將自動套用至另一個。]=]
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = "點選以同步 小隊 & 團隊 %s 設定。在一個模式中所做的更改將會自動應用到另一個模式中。"
L["Click to toggle"] = "點選以切換"
--[[Translation missing --]]
--[[ L["Click to watch this player."] = "Click to watch this player."--]] 
--[[Translation missing --]]
--[[ L["Click-cast bindings for every frame."] = "Click-cast bindings for every frame."--]] 
--[[Translation missing --]]
--[[ L["Click-Cast Profile"] = "Click-Cast Profile"--]] 
L["Click-cast profile: %s"] = "點擊施法設定檔：%s"
L["Click-Cast Profiles"] = "點擊施法設定檔"
--[[Translation missing --]]
--[[ L["Click-cast profiles are managed on the Profiles page."] = "Click-cast profiles are managed on the Profiles page."--]] 
--[[Translation missing --]]
--[[ L["Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."] = "Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."--]] 
L["Click-Casting"] = "點擊施法"
L["Click-Casting Addon Conflict"] = "點擊施法外掛衝突"
L["Click-casting binding apply, hover, PreClick state"] = "點擊施法綁定套用、懸停、PreClick 狀態"
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[點擊施法設定的變更需要重新載入介面才能生效。

要立即重新載入嗎？]=]
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[變更外掛語言需要重新載入介面才能生效。

要立即重新載入嗎？]=]
--[[Translation missing --]]
--[[ L["Click-casting conflicts with %s"] = "Click-casting conflicts with %s"--]] 
--[[Translation missing --]]
--[[ L["Click-casting conflicts with another addon"] = "Click-casting conflicts with another addon"--]] 
L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "在單位框架上點擊施法時，會在按下滑鼠按鍵（down）時觸發，而非放開時（up）。僅適用於框架上的滑鼠點擊——鍵盤綁定不受影響。"
L["Click-casting will be disabled only while flying."] = "點擊施法將僅在飛行時停用。"
L["Click-casting will be disabled while mounted/flying."] = "點擊施法將在騎乘／飛行時停用。"
L["Click-casting will no longer change your target."] = "點擊施法將不再變更你的目標。"
L["Click-casting will now also target the unit you cast on."] = "點擊施法現在也會將你施放的單位設為目標。"
L["Click-casting will stay active while flying."] = "點擊施法在飛行時將保持啟用。"
L["Click-casting will stay active while mounted/flying."] = "點擊施法在騎乘／飛行時將保持啟用。"
L["Click-Through Icons"] = "點選穿透圖示"
L["Clip Border to Frame"] = "將邊框裁切至框體範圍"
L["Clip Health Bar"] = "裁切生命值條"
L["Clock"] = "時鐘"
L["Close"] = "關閉"
--[[Translation missing --]]
--[[ L["Closed"] = "Closed"--]] 
--[[Translation missing --]]
--[[ L["Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."] = "Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."--]] 
L["Cmd + Left Click unavailable on Mac"] = "Cmd + 左鍵在 Mac 上無法使用"
--[[Translation missing --]]
--[[ L["Collapse All"] = "Collapse All"--]] 
L["Color"] = "顏色"
L["Color already saved"] = "顏色已儲存"
L["Color and opacity of the empty/inactive pips."] = "空/未啟用資源點的顏色和透明度"
L["Color Bar by Duration"] = "依持續時間為長條上色"
L["Color by Aura Type"] = "依光環類型變色"
--[[Translation missing --]]
--[[ L["Color by Class"] = "Color by Class"--]] 
L["Color by Dispel Type"] = "依驅散類型變色"
L["Color by Time"] = "依時間變色"
L["Color by Time Remaining"] = "依剩餘時間變色"
L["Color deleted: %s"] = "已刪除顏色：%s"
L["Color Duration by Time"] = "依時間為持續時間文字上色"
L["Color Mode"] = "顏色模式"
L["Color Name Text"] = "名稱文字顏色"
L["Color Picker"] = "顏色選擇器"
L["Color picker hook installed"] = "已安裝顏色選擇器掛鉤"
L["Color picker hook removed"] = "已移除顏色選擇器掛鉤"
L["Color saved: %s"] = "已儲存顏色：%s"
L["Color shown when in combat to indicate the handle is locked."] = "戰鬥中顯示的顏色，用來標示把手已鎖定。"
--[[Translation missing --]]
--[[ L["Color the frame's border by the unit's classification, using the Classification Colors."] = "Color the frame's border by the unit's classification, using the Classification Colors."--]] 
L["Color this stop by each unit's own class."] = "依每個單位自己的職業為此停駐點上色。"
L["Colors"] = "顏色"
L["Colors appear here when you apply them"] = "套用顏色後將顯示於此"
L["Colors page"] = "顏色頁面"
L["Colour picker handover to/from Blizzard's picker"] = "Blizzard 顏色選擇器接手／交還"
L["Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."] = "各驅散類型的顏色，用於驅散覆蓋層與減益效果圖示邊框（當「依驅散類型變色」開啟時）。重置會還原為遊戲的顏色。"
L["Column Growth"] = "列增長"
L["Column Spacing"] = "欄間距"
L["Columns"] = "欄數"
L["Columns Grow From"] = "欄增長方向"
L["Combat"] = "戰鬥"
L["Combat Color"] = "戰鬥顏色"
L["Combat Icon"] = "戰鬥圖示"
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "戰鬥限制：所有群組不會隨戰鬥中新加入的玩家更新。"
--[[Translation missing --]]
--[[ L["Combat Limitation: Players who join during combat appear when combat ends."] = "Combat Limitation: Players who join during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: Players who join your group during combat appear when combat ends."] = "Combat Limitation: Players who join your group during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."] = "Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."--]] 
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "戰鬥限制：你的群組不會隨戰鬥中新加入的玩家更新。"
L["Combat Mode"] = "戰鬥生效模式"
L["Combat Only"] = "僅限戰鬥中"
--[[Translation missing --]]
--[[ L["Coming in a later update."] = "Coming in a later update."--]] 
--[[Translation missing --]]
--[[ L["Coming soon"] = "Coming soon"--]] 
L["Command + Left Click bindings do not work on macOS. "] = "Command + 左鍵綁定在 macOS 上無法使用。"
L["Compact"] = "精簡"
L["Compatible (%d)"] = "相容（%d）"
L["Compatible Bindings"] = "相容的綁定"
L["Compatible Only"] = "僅限相容"
L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "完全啟用或停用隊伍或團隊框架系統。已停用的模式永遠不會建立，在背景中零效能消耗。需要重新載入介面才能套用。"
L["Condition"] = "條件"
L["Confirm"] = "確認"
L["Conflict warning disabled. Both addons will remain enabled."] = "衝突警告已停用。兩款外掛都將維持啟用。"
L["Console"] = "主控台"
L["console page"] = "主控台頁面"
L["Consumables"] = "消耗品"
L["Consumables (Drag items here)"] = "消耗品（將物品拖曳至此處）"
L["Container"] = "容器"
L["Contains"] = "包含"
L["Contains: matches any character whose name contains this text."] = "包含：符合名稱包含此文字的任何角色。"
L["Content"] = "內容"
L["Content type filters configured in Party tab."] = "內容類型過濾器已於隊伍分頁設定。"
L["Content Types"] = "內容類型"
L["Content:"] = "內容："
L["Control"] = "Control"
L["Controls Blizzard's debuff filtering (affects our display too)."] = "控制暴雪的減益過濾 (也影響我們的顯示)"
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "控制在直接光環模式下，多個防禦圖示的排列方式。"
L["Controls how multiple defensive icons are arranged."] = "控制多個防禦圖示的排列方式。"
--[[Translation missing --]]
--[[ L["Cooldown Icons"] = "Cooldown Icons"--]] 
L["Copied %d settings from %s to %s."] = "已從 %s 複製 %d 項設定至 %s。"
L["Copied settings from %s to %s."] = "已從 %s 複製設定至 %s。"
L["Copied: "] = "已複製："
L["Copies these settings from %s to %s."] = "將這些設定從 %s 複製到 %s。"
L["Copy"] = "複製"
L["Copy %s Settings"] = "複製 %s 設定"
--[[Translation missing --]]
--[[ L["Copy %s settings from %s to %s?"] = "Copy %s settings from %s to %s?"--]] 
L["Copy %s settings to %s?"] = "將 %s 設定複製到 %s？"
--[[Translation missing --]]
--[[ L["Copy All"] = "Copy All"--]] 
L["Copy all settings between Party and Raid modes."] = "複製隊伍與團隊模式之間的所有設定。"
L["COPY APPEARANCE FROM"] = "從此處複製外觀"
--[[Translation missing --]]
--[[ L["Copy as Text"] = "Copy as Text"--]] 
--[[Translation missing --]]
--[[ L["Copy from..."] = "Copy from..."--]] 
L["Copy hex to clipboard"] = "複製十六進位色碼至剪貼簿"
L["Copy Layout"] = "複製版面"
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[將隊伍設定複製到團隊？

這將以你目前的隊伍設定覆寫所有團隊設定。]=]
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[將隊伍設定複製到團隊？

這將以你目前的隊伍設定覆寫所有團隊設定。]=]
L["Copy Profile"] = "複製設定檔"
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[將團隊設定複製到隊伍？

這將以你目前的團隊設定覆寫所有隊伍設定。]=]
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[將團隊設定複製到隊伍？

這將以你目前的團隊設定覆寫所有隊伍設定。]=]
L["Copy Settings"] = "複製設定"
L["Copy Settings to %s"] = "複製設定至 %s"
L["Copy the string below to share this wizard:"] = "複製下方設定字串進行分享:"
L["Copy this string to share this filter. It will import as a custom filter."] = "複製此字串以分享此過濾器。匯入後將成為自訂過濾器。"
L["Copy this string to share this filter:"] = "複製此字串以分享此過濾器："
L["Copy this string to share your profile:"] = "複製此字串以分享你的設定檔："
L["Copy To"] = "複製至"
L["Copy to Clipboard"] = "複製至剪貼簿"
L["Copy to Party"] = "複製至隊伍"
L["Copy to Raid"] = "複製至團隊"
--[[Translation missing --]]
--[[ L["Copy to..."] = "Copy to..."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of each icon."] = "Corner and offsets of each icon."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of the PvP and elite/rare icons."] = "Corner and offsets of the PvP and elite/rare icons."--]] 
L["Corner Length"] = "角落長度"
L["Corners Only"] = "僅角落"
L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "涵蓋一般減益效果與頭目減益效果（私有光環）。自訂選項有限。"
L["Create"] = "建立"
L["Create a simple macro without opening the full editor."] = "建立簡易巨集，無需開啟完整編輯器。"
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "建立並管理設定精靈，引導使用者完成插件設定。精靈可透過匯入/匯出字串與他人分享。"
L["Create Custom Macro"] = "建立自訂巨集"
L["Create Empty"] = "建立空白"
L["Create Filter"] = "建立過濾器"
L["Create Layout"] = "建立版面"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "在下方為每個內容類型建立不同人數範圍的版面。版面僅儲存與你的全域設定%s不同%s的部分——其餘皆自動繼承。"
L["Create Macro"] = "建立巨集"
L["Create New Profile"] = "建立新設定檔"
L["Create new profile '"] = "建立新設定檔「"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."] = "建立獨立的框架群組以釘選特定玩家，如坦克、治療者或關鍵團隊成員，或追蹤NPC框架。使用成員分頁新增玩家。"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "建立獨立框體組以固定特定玩家如坦克、治療或關鍵團隊成員，從隊伍花名冊拖動玩家新增"
--[[Translation missing --]]
--[[ L["Create, duplicate, rename or delete a template."] = "Create, duplicate, rename or delete a template."--]] 
L["Created new profile: %s"] = "已建立新設定檔：%s"
L["Created profile: %s"] = "已建立設定檔：%s"
L["created when you switch to a talent loadout that"] = "當你切換至符合的天賦配置時建立"
L["Crisp Font Rendering (SDF)"] = "清晰字型渲染（SDF）"
L["Crowd Control"] = "控場"
L["Current / Max"] = "目前 / 最大"
L["Current Health"] = "目前生命值"
L["Current HP"] = "目前生命值"
L["Current Power"] = "目前能量"
L["Current Profile"] = "目前設定檔"
L["CURRENT STATUS"] = "目前狀態"
--[[Translation missing --]]
--[[ L["Current: %s"] = "Current: %s"--]] 
L["Currently can't track: %s"] = "目前無法追蹤：%s"
L["Currently: Percent. Click for Seconds."] = "目前：百分比。點選切換為秒數。"
L["Currently: Seconds. Click for Percent."] = "目前：秒數。點選切換為百分比。"
L["Curse"] = "詛咒"
--[[Translation missing --]]
--[[ L["Curse debuffs, whoever can dispel them."] = "Curse debuffs, whoever can dispel them."--]] 
L["Cursor"] = "游標"
L["Custom"] = "自訂"
L["Custom Border"] = "自訂邊框"
L["Custom buff and frame effect indicators"] = "自訂增益和框體效果指示器"
L["Custom Buff Filters"] = "自訂增益效果過濾器"
L["Custom Color"] = "自訂顏色"
L["Custom Dead Background"] = "自訂死亡背景"
L["Custom Dispel Colors"] = "自訂驅散顏色"
L["Custom Health Color"] = "自訂生命值顏色"
L["Custom Macro"] = "自訂巨集"
L["Custom Macros"] = "自訂巨集"
L["Custom name, health and status text"] = "自訂名稱、生命值與狀態文字"
L["Custom Power Color"] = "自訂能量顏色"
L["Custom Sound Path"] = "自訂音效路徑"
L["Custom Spell ID"] = "自訂法術編號"
L["Custom Static Text"] = "自訂靜態文字"
L["Custom Text"] = "自訂文字"
L["Customise"] = "自訂"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "自訂 DandersFrames 全域使用的職業顏色。變更會套用於生命值條、名稱文字、邊框及所有其他以職業著色的元件。"
L["Customize duration colors on the %s."] = "在 %s 上自訂持續時間顏色。"
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "依能量類型自訂資源條顏色。隊伍與團隊框架共用。"
L["Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."] = "自訂用於「顏色來源」設為「職責」的邊框所使用的職責顏色。適用於坦克、治療者與傷害輸出者的指派。"
L["Cut"] = "剪下"
L["Cycle Next CC Profile"] = "切換至下一個點擊施法設定檔"
L["Cycle Next Profile"] = "切換至下一個設定檔"
L["Damage"] = "傷害"
L["Damager"] = "傷害輸出者"
L["DandersFrames Auto-Profile Overrides:"] = "DandersFrames 自動設定檔覆寫："
L["DandersFrames Color Picker"] = "DandersFrames 顏色選擇器"
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames 不支援此遊戲版本。

此版本是為 World of Warcraft 12.1 製作。請至 CurseForge 或 Wago 安裝與你用戶端相符的版本。]=]
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames 不支援此遊戲版本。

此版本是為 World of Warcraft 12.1 製作。請至 CurseForge 或 Wago 安裝與你用戶端相符的版本。]=]
L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = "一般驅散使用 DandersFrames，頭目減益效果（私有光環）使用 Blizzard。建議使用。"
L["DandersFrames Mode"] = "DandersFrames 模式"
--[[Translation missing --]]
--[[ L[ [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=] ] = [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=]--]] 
L["DandersFrames Overlay"] = "DandersFrames 覆蓋層"
L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "DandersFrames 覆蓋層可完整自訂處理所有一般可驅散的減益效果，但不涵蓋頭目減益效果（私有光環）。"
L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "DandersFrames 覆蓋層會顯示一般可驅散的減益效果。Blizzard 覆蓋層僅在出現頭目減益效果（私有光環）時啟用——私有光環對外掛不可見，因此只有 Blizzard 能顯示它們。"
--[[Translation missing --]]
--[[ L["DandersMover is disabled"] = "DandersMover is disabled"--]] 
L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."] = "DandersMover 已停用。請於外掛清單中重新啟用它，或於框架選項中開啟「啟用永久移動器」以取得基本拖曳把手。"
L["Darken Amount"] = "變暗程度"
L["Darken Behind Gradient"] = "於漸層後方變暗"
L["Darken Effect"] = "變暗效果"
L["Dashed Border"] = "虛線邊框"
L["Dead"] = "死亡"
L["Dead / Offline / Ghost"] = "死亡／離線／幽魂"
--[[Translation missing --]]
--[[ L["Dead / Offline / Ghost / AFK"] = "Dead / Offline / Ghost / AFK"--]] 
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "死亡＋戰鬥中：施放團體復活（重生等）"
L["Dead + Out of combat: Cast Mass Res or normal Res"] = "死亡＋戰鬥外：施放大量復活或一般復活"
L["Dead Background Color"] = "死亡背景顏色"
L["Dead/Offline Fading"] = "死亡／離線淡出"
L["Death Knight"] = "死亡騎士"
--[[Translation missing --]]
--[[ L["Death Knight Runes"] = "Death Knight Runes"--]] 
L["Debuff Bar"] = "減益效果條"
L["Debuff Blacklist"] = "減益效果黑名單"
L["DEBUFF BLACKLIST"] = "減益黑名單"
L["Debuff Filters"] = "減益效果過濾器"
L["Debuff Group"] = "減益效果群組"
L["DEBUFF GROUPS"] = "減益效果群組"
L["Debuff Icon"] = "減益效果圖示"
L["Debuff Icons"] = "減益圖示"
L["Debuff Icons Click-Through"] = "減益圖示點選穿透"
L["Debuff rows are set up on the Debuffs tab."] = "減益效果列可在減益效果分頁中設定。"
L["Debuff Tooltips"] = "減益效果提示框"
L["Debuffs"] = "減益效果"
--[[Translation missing --]]
--[[ L["Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."] = "Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."--]] 
L["Debuffs applied by dungeon and raid bosses."] = "由地下城與團隊頭目施加的減益效果。"
L["Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."] = "由敵人與環境施加的減益效果，絕不會是玩家或其寵物施加。使用此項可保留頭目與小怪效果，同時排除玩家施放的雜項效果，例如飽足或忍耐。"
L["Debuffs Blizzard flags as high priority."] = "Blizzard 標記為高優先度的減益效果。"
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."] = "Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."--]] 
L["Debuffs Blizzard flags as important for your role."] = "Blizzard 標記為對你的職責重要的減益效果。"
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags to show on raid frames in combat."] = "Debuffs Blizzard flags to show on raid frames in combat."--]] 
--[[Translation missing --]]
--[[ L["Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."] = "Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."--]] 
L["Debuffs relevant during combat in a raid context."] = "團隊情境下戰鬥中相關的減益效果。"
L["Debuffs relevant in a raid context."] = "團隊情境下相關的減益效果。"
L["Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."] = "可被驅散的減益效果。使用下方下拉選單選擇要計入的驅散類型。"
L["Debuffs that can be dispelled. Which dispels count is set just below."] = "可被驅散的減益效果。可被驅散的類型設定於下方。"
--[[Translation missing --]]
--[[ L["Debuffs you or your pet applied. Show adds them; Hide removes them."] = "Debuffs you or your pet applied. Show adds them; Hide removes them."--]] 
L["Debuffs your current character can dispel."] = "你目前角色可以驅散的減益效果。"
--[[Translation missing --]]
--[[ L["debuffs your current spec can remove."] = "debuffs your current spec can remove."--]] 
L["Debuffs:"] = "減益效果："
L["Debug"] = "除錯"
L["debug commands"] = "除錯指令"
L["Debug Console"] = "除錯控制檯"
L["Debug console module not loaded."] = "除錯主控台模組未載入。"
L["Debug Log Export (Filtered)"] = "除錯日誌匯出（已過濾）"
L["Debug Log Export (part %d of %d)"] = "除錯日誌匯出（第 %d／%d 部分）"
L["Debug logging"] = "除錯日誌記錄"
L["Debug logging %s"] = "除錯日誌記錄 %s"
--[[Translation missing --]]
--[[ L["Debug logging is on"] = "Debug logging is on"--]] 
L["Debug mode %s"] = "除錯模式 %s"
L["Debug Mode (print to chat)"] = "除錯模式 (輸出到聊天)"
L["Decimal Places"] = "小數位數"
--[[Translation missing --]]
--[[ L["Decimals"] = "Decimals"--]] 
L["Declined Text"] = "已拒絕文字"
L["Deduplication"] = "去除重複"
L["Default"] = "預設"
L["Default (Slot Order)"] = "預設（欄位順序）"
L["Default Frame Level"] = "預設框架層級"
L["Default Frame Strata"] = "預設框架層級"
L["Default Icon Size"] = "預設圖示大小"
L["Default Scale"] = "預設縮放"
--[[Translation missing --]]
--[[ L["Default: %s"] = "Default: %s"--]] 
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "來自其他玩家的防禦性增益，例如 痛苦壓制 或 神聖犧牲。"
L["Defensive Filters"] = "防禦過濾器"
L["Defensive Icon"] = "防禦圖示"
L["Defensive Icon Alpha"] = "防禦圖示透明度"
L["Defensive Icon Click-Through"] = "防禦圖示點選穿透"
L["Defensive Icon Tooltips"] = "防禦圖示提示框"
L["Defensives"] = "防禦效果"
L["Defensives:"] = "防禦效果："
L["Del"] = "刪除"
L["Delete"] = "刪除"
L["Delete Binding"] = "刪除綁定"
L["Delete binding for %s?"] = "刪除 %s 的綁定？"
L["Delete Current Profile"] = "刪除目前設定檔"
L["Delete Filter"] = "刪除過濾器"
L["Delete filter \"%s\"? It will also be removed from every profile that uses it."] = "刪除過濾器「%s」？此動作也會將其從所有使用它的設定檔中移除。"
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[刪除已匯入的巨集「%s」？
使用此巨集的綁定都將被移除。

（原始的 WoW 巨集不受影響）]=]
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[刪除匯入的巨集「%s」？
所有使用此巨集的綁定都將被移除。

(原有的魔獸世界巨集不會受到影響)]=]
L["Delete Layout"] = "刪除版面"
L["Delete layout \"%s\"?"] = "刪除版面「%s」？"
L["Delete Macro"] = "刪除巨集"
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[刪除巨集「%s」？
使用此巨集的綁定都將被移除。]=]
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[刪除巨集「%s」？
所有使用此巨集的綁定都將被移除。]=]
L["Delete preset \"%s\"? Anything using it reverts to Default."] = "刪除預設「%s」？所有使用它的項目將回復為預設值。"
L["Delete Profile"] = "刪除設定檔"
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[刪除設定檔「%s」？

此動作無法復原。]=]
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[刪除設定檔 '%s'？

此操作無法復原。]=]
L["Delete Step"] = "刪除步驟"
L["Delete Template"] = "刪除範本"
L["Delete template \"%s\"? Anything using it reverts to Default."] = "刪除範本「%s」？所有使用它的項目將回復為預設值。"
L["Delete Text Element"] = "刪除文字元件"
L["Delete this text element?"] = "刪除此文字元件？"
L["Deleted Filter"] = "已刪除過濾器"
L["Deleted profile: %s"] = "已刪除設定檔：%s"
L["Demon Hunter"] = "惡魔獵人"
--[[Translation missing --]]
--[[ L["Desaturate When Dead"] = "Desaturate When Dead"--]] 
L["Desaturate When Missing"] = "缺少時去飽和"
L["Description"] = "描述"
L["Description (optional)"] = "描述（可選）"
--[[Translation missing --]]
--[[ L["Detach"] = "Detach"--]] 
--[[Translation missing --]]
--[[ L["Detached"] = "Detached"--]] 
--[[Translation missing --]]
--[[ L["Detached or attached, and latency (Player only)."] = "Detached or attached, and latency (Player only)."--]] 
L["Detailed"] = "詳細"
L["dev build"] = "開發版本"
L["Dev tools (alpha/beta builds only)"] = "開發工具（僅限 alpha/beta 版本）"
L["DF Chase"] = "DF 追逐"
L["DF Dash"] = "DF 虛線"
L["DF Flash"] = "DF 閃光"
L["DF Pixel"] = "DF 像素"
L["DF Proc"] = "DF 觸發"
L["DF Pulsate"] = "DF 脈動"
L["DF Smooth"] = "DF 平滑"
L["DF Stops"] = "DF 分段"
--[[Translation missing --]]
--[[ L["Diagonal Pattern"] = "Diagonal Pattern"--]] 
--[[Translation missing --]]
--[[ L["Diagonal Pattern + Gloss"] = "Diagonal Pattern + Gloss"--]] 
L["Dialog"] = "對話框"
L["Different color in pandemic window"] = "延續判定期間使用不同顏色"
--[[Translation missing --]]
--[[ L["Dim on Hover"] = "Dim on Hover"--]] 
--[[Translation missing --]]
--[[ L["Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."] = "Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."--]] 
L["Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."] = "使漸層下方的框架變暗，讓驅散顏色在明亮的職業顏色或繁忙的生命值條上仍清晰可辨。"
L["Direct API"] = "直接 API"
L["Direction"] = "方向"
L["Disable"] = "停用"
L["Disable (set to false)"] = "停用（設為 false）"
L["Disable Blizzard Party Frames"] = "停用 Blizzard 隊伍框架"
L["Disable Blizzard Raid Frames"] = "停用 Blizzard 團隊框架"
L["Disable Buffs"] = "停用增益"
L["Disable in Combat"] = "戰鬥中停用"
L["Disable in PvP"] = "在 PvP 中停用"
L["Disable Only While Flying"] = "僅在飛行時停用"
L["Disable only while flying"] = "僅在飛行時停用"
L["Disable Overlay"] = "停用覆蓋層"
L["Disable Test Mode"] = "停用測試模式"
L["Disable this if you want to use the same profile"] = "若你想在此對象使用相同設定檔，請停用此項"
L["Disable While Mounted"] = "騎乘時停用"
L["Disable while mounted/flying"] = "騎乘／飛行時停用"
L["Disabled"] = "已停用"
L["disabled"] = "已停用"
L["Disabled — WoW API Change"] = "已停用 — WoW API 已變更"
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[啟用或停用 Blizzard 框架需要重新載入介面才能完全生效。

要立即重新載入嗎？]=]
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[啟用或停用 Blizzard 框架需要重新載入介面才能完全生效。

要立即重新載入嗎？]=]
L["Discovered"] = "已發現"
L["Disease"] = "疾病"
--[[Translation missing --]]
--[[ L["Disease debuffs, whoever can dispel them."] = "Disease debuffs, whoever can dispel them."--]] 
--[[Translation missing --]]
--[[ L["Dismiss"] = "Dismiss"--]] 
L["Dispel"] = "驅散"
L["Dispel Border Inset"] = "驅散邊框內縮"
L["Dispel Detection"] = "驅散偵測"
L["Dispel Overlay"] = "驅散覆蓋層"
L["Dispel Overlay Alpha"] = "驅散覆蓋層透明度"
L["Dispel overlay binds and colour resolution"] = "驅散覆蓋層綁定與顏色解析"
L["Dispel Overlays"] = "驅散覆蓋層"
L["Dispel Symbol"] = "驅散符號"
L["Dispel Text"] = "驅散文字"
--[[Translation missing --]]
--[[ L["Dispel Type"] = "Dispel Type"--]] 
L["Dispel Type Colors"] = "驅散類型顏色"
L["Dispel Type Icon"] = "驅散型別圖示"
--[[Translation missing --]]
--[[ L["Dispellable"] = "Dispellable"--]] 
L["Dispellable By Me"] = "僅可由我驅散"
L["Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."] = "「僅可由我驅散」只會標示你目前專精實際可以移除的減益效果。「所有可驅散」會標示所有可驅散的減益效果，包括需交由他人處理的。"
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "僅可由我驅散：僅顯示你可以驅散的減益效果。所有可驅散：任何可被驅散的減益效果。"
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."] = "僅可由我驅散：僅顯示你目前專精可以驅散的減益效果。所有可驅散：任何可被驅散的減益效果。任何驅散類型：任何有驅散類型的減益效果，即使無法被驅散。"
L["Dispellable Debuffs"] = "可驅散減益效果"
--[[Translation missing --]]
--[[ L["Dispels"] = "Dispels"--]] 
L["Display"] = "顯示"
L["Display labels above or beside each raid group."] = "於每個團隊群組上方或旁邊顯示標籤。"
L["Display Mode"] = "顯示模式"
L["DISPLAYS"] = "顯示元件"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "在玩家框體上以彩色資源點顯示職業特有資源 (神聖能量、真氣、連擊點、靈魂碎片、奧術充能、精華)"
--[[Translation missing --]]
--[[ L["Divine Spirit (Priest)"] = "Divine Spirit (Priest)"--]] 
L["DND"] = "勿擾"
L["Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."] = "在史詩級鑰石中無效。戰鬥中結果可能稍有延遲。"
L["doesn't have a profile assigned."] = "未指派設定檔。"
L["Done"] = "完成"
L["Don't show this warning again"] = "不再顯示此警告"
--[[Translation missing --]]
--[[ L["Dots Pattern"] = "Dots Pattern"--]] 
L["Down"] = "下"
L["DPS"] = "傷害輸出"
--[[Translation missing --]]
--[[ L["DPS Blessing"] = "DPS Blessing"--]] 
L["DPS Icon Path"] = "傷害輸出圖示路徑"
L["Drag"] = "拖曳"
L["Drag to move"] = "拖曳以移動"
L["Drag to reorder groups. Top = first."] = "拖曳以重新排序群組。最上方＝最優先。"
L["Drag to reorder. Top = first."] = "拖曳以重新排序。最上方＝最優先。"
--[[Translation missing --]]
--[[ L["Draw a dragon gripping the end of the frame on elite, rare and boss units."] = "Draw a dragon gripping the end of the frame on elite, rare and boss units."--]] 
L["Draw above frame border"] = "繪製於框架邊框之上"
--[[Translation missing --]]
--[[ L["Draw the glow around the portrait too when it sits beside the frame."] = "Draw the glow around the portrait too when it sits beside the frame."--]] 
L["Drop on an anchor point to move %s"] = "放在錨點上以移動 %s"
L["Drop on an anchor point to place %s"] = "放在錨點上以放置 %s"
L["Druid"] = "德魯伊"
L["Dungeons"] = "地下城"
L["Duplicate"] = "複製"
L["Duplicate Current"] = "複製目前設定檔"
L["Duplicated profile '%s' to '%s'."] = "已將設定檔「%s」複製為「%s」。"
L["Duration"] = "持續時間"
L["Duration & stack display"] = "持續時間與疊層顯示"
L["Duration Anchor"] = "持續時間錨點"
L["Duration Bar"] = "持續時間條"
L["Duration Color"] = "持續時間顏色"
L["Duration Font"] = "持續時間字型"
L["Duration Format"] = "持續時間格式"
L["Duration in seconds for the Pull Timer quick action."] = "拉怪計時器快速動作的持續秒數。"
L["Duration Offset X"] = "持續時間 X 偏移"
L["Duration Offset Y"] = "持續時間 Y 偏移"
L["Duration Outline"] = "持續時間描邊"
L["Duration Position"] = "持續時間位置"
L["Duration Scale"] = "持續時間縮放"
L["Duration Text"] = "持續時間文字"
L["Duration Text Color"] = "持續時間文字顏色"
L["Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."] = "每個顯示元件都會在自己的頁面上選擇要用的過濾器——增益效果條、防禦圖示、光環設計師群組。此列列出目前使用它的項目，涵蓋隊伍與團隊。"
--[[Translation missing --]]
--[[ L["Each frame keeps its own size and style."] = "Each frame keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Each frame places it on its own. Moving it on one frame leaves the other alone."] = "Each frame places it on its own. Moving it on one frame leaves the other alone."--]] 
L["Echo to Chat"] = "回應至聊天視窗"
L["Edge Glow (All Sides)"] = "邊緣發光（所有邊）"
L["Edit"] = "編輯"
L["Edit Binding"] = "編輯綁定"
--[[Translation missing --]]
--[[ L["Edit Cooldowns"] = "Edit Cooldowns"--]] 
L["Edit Copy"] = "編輯複本"
--[[Translation missing --]]
--[[ L["Edit in Mover"] = "Edit in Mover"--]] 
L["Edit Layout"] = "編輯版面"
L["Edit Layout Range"] = "編輯版面範圍"
--[[Translation missing --]]
--[[ L["Edit link"] = "Edit link"--]] 
L["Edit Macro"] = "編輯巨集"
L["Edit Settings"] = "編輯設定"
L["Edit Steps"] = "編輯步驟"
L["Edit this filter"] = "編輯此過濾器"
--[[Translation missing --]]
--[[ L["Edit this list"] = "Edit this list"--]] 
L["Editing"] = "編輯中"
L["Editing built-in filter"] = "正在編輯內建過濾器"
L["Editing custom filter"] = "正在編輯自訂過濾器"
L["Editing:"] = "編輯中："
L["Editing: %s"] = "編輯中：%s"
L["Edits apply there too."] = "編輯內容也會同步套用至該處。"
L["Effects"] = "效果"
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
L["Ellipsis"] = "刪節號"
L["Ellipsis (...)"] = "省略號 (...)"
L["Empty import string"] = "匯入字串為空"
--[[Translation missing --]]
--[[ L["Empty Pip"] = "Empty Pip"--]] 
L["Enable"] = "啟用"
L["Enable (set to true)"] = "啟用（設為 true）"
L["Enable AFK Icon"] = "啟用暫離圖示"
L["Enable Alert When Expiring"] = "啟用即將到期警示"
L["Enable Anyway"] = "仍要啟用"
L["Enable Aura Designer"] = "啟用光環設計師"
L["Enable BG Carrier Icon"] = "啟用戰場攜帶物圖示"
L["Enable Binding Tooltips"] = "啟用綁定提示框"
L["Enable Boss Debuffs"] = "啟用首領減益"
L["Enable Buff Tooltips"] = "啟用增益效果提示框"
L["Enable Buff-Dropped Sound"] = "啟用增益效果消失音效"
L["Enable Buffs"] = "啟用增益效果"
--[[Translation missing --]]
--[[ L["Enable Cast Bar"] = "Enable Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Enable Class Power"] = "Enable Class Power"--]] 
L["Enable Class Power Pips"] = "啟用職業資源點"
L["Enable Combat Icon"] = "啟用戰鬥圖示"
L["Enable Custom Sorting"] = "啟用自訂排序"
L["Enable Dead Fade"] = "啟用死亡淡出"
L["Enable Debuff Tooltips"] = "啟用減益效果提示框"
L["Enable Debug Logging"] = "啟用除錯日誌"
L["Enable Defensive Icon"] = "啟用防禦圖示"
L["Enable Defensive Icon Tooltips"] = "啟用防禦圖示提示框"
L["Enable Dispel Overlay"] = "啟用驅散覆蓋層"
L["Enable Duration Bar"] = "啟用持續時間條"
L["Enable Element-Specific Alpha"] = "啟用元件個別透明度"
L["Enable Expiring"] = "啟用即將到期"
L["Enable Expiring Indicators"] = "啟用即將過期指示器"
L["Enable Frame Border Overlay"] = "啟用框體邊框覆蓋層"
--[[Translation missing --]]
--[[ L["Enable Frame Fade"] = "Enable Frame Fade"--]] 
L["Enable Frame Tooltips"] = "啟用框架提示框"
L["Enable Group Labels"] = "啟用群組標籤"
L["Enable Heal Prediction"] = "啟用治療預測"
L["Enable Health Threshold Fade"] = "啟用生命值閾值淡出"
L["Enable Leader Icon"] = "啟用隊長圖示"
L["Enable Missing Buff Icon"] = "啟用缺少增益效果圖示"
L["Enable Missing Trigger"] = "啟用缺少觸發條件"
L["Enable Nicknames"] = "啟用暱稱"
L["Enable Offscreen Nameplates"] = "啟用螢幕外姓名板"
L["Enable Overlay"] = "啟用覆蓋層"
L["Enable Party Frames"] = "啟用隊伍框架"
L["Enable Permanent Mover"] = "啟用永久移動器"
L["Enable Personal Targeted Spells"] = "啟用個人鎖定法術"
L["Enable Pet Frames"] = "啟用寵物框架"
L["Enable Phased Icon"] = "啟用被移相圖示"
L["Enable Ping Icon"] = "啟用指示圖示"
--[[Translation missing --]]
--[[ L["Enable Power Infusion Helper"] = "Enable Power Infusion Helper"--]] 
L["Enable Raid Auto-Switching Layouts"] = "啟用團隊自動切換版面"
L["Enable Raid Frames"] = "啟用團隊框架"
L["Enable Raid Role Icon"] = "啟用團隊職責圖示"
L["Enable Raid Target Icon"] = "啟用團隊標記圖示"
L["Enable Ready Check Icon"] = "啟用準備確認圖示"
L["Enable Resource Bar"] = "啟用資源條"
L["Enable Resurrection Icon"] = "啟用復活圖示"
L["Enable Resurrection Icon Tooltips"] = "啟用復活圖示提示框"
L["Enable Sound Alert"] = "啟用音效警示"
L["Enable Spec Auto-Switch"] = "啟用專精自動切換"
L["Enable Stack-Gained Sound"] = "啟用疊層增加音效"
L["Enable Status Text"] = "啟用狀態文字"
L["Enable Summon Icon"] = "啟用召喚圖示"
L["Enable Target Marker Icon"] = "啟用目標標記圖示"
--[[Translation missing --]]
--[[ L["Enable Targeted List"] = "Enable Targeted List"--]] 
L["Enable Targeted Spells"] = "啟用目標法術"
L["Enable Test Mode"] = "啟用測試模式"
L["Enable Text Designer"] = "啟用文字設計師"
L["Enable the checkbox above to use"] = "啟用上方的核取方塊以使用"
L["Enable those only while reproducing a layout or sorting bug."] = "僅在重現版面或排序錯誤時啟用這些項目。"
L["Enable Vehicle Icon"] = "啟用載具圖示"
L["enabled"] = "已啟用"
L["Enabled"] = "已啟用"
L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "已啟用的過濾器會合併——符合任一已選過濾器的增益效果都會顯示。"
L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "已啟用的過濾器會合併——符合任一已選過濾器的減益效果都會顯示。"
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[啟用：玩家依團隊小隊分組（1-8）。
停用：所有玩家在同一個扁平網格中。]=]
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[啟用: 玩家按團隊分組 (1-8) 組織。
禁用: 所有玩家在一個平鋪網格中。]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[啟用或停用框架模式需要重新載入介面才能生效。

要立即重新載入嗎？]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[啟用或停用框架模式需要重新載入介面才能生效。

要立即重新載入嗎？]=]
L["End"] = "結束"
L["END"] = "結束"
L["End (Right/Bottom)"] = "結束（右／下）"
L["End of Group"] = "群組結尾"
L["Ends with"] = "結尾為"
L["Ends with: matches any character whose name ends with this text."] = "結尾為：符合名稱結尾為此文字的任何角色。"
L["Energy"] = "能量"
L["Enter a layout name"] = "輸入版面名稱"
L["Enter a profile name"] = "輸入設定檔名稱"
L["Enter a spell name above..."] = "在上方輸入法術名稱..."
L["Enter a valid spell ID."] = "請輸入有效的法術編號。"
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "輸入任意法術編號以進行距離檢查。按下 Enter 套用。留空則使用下拉選單選擇。"
L["Enter name for copy of '%s':"] = "輸入「%s」複本的名稱："
L["Enter new name for '%s':"] = "輸入「%s」的新名稱："
L["Enter new profile name:"] = "輸入新的設定檔名稱："
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "輸入 WoW 材質路徑 (副檔名會自動去除)，留空則使用 DF 圖示作為備選"
L["Equipment Slots"] = "裝備欄位"
L["Error: %s"] = "錯誤：%s"
L["Errors Only"] = "僅限錯誤"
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
L["Evoker"] = "喚能師"
L["Exact name"] = "完全符合名稱"
L["Exact: matches only this character. Add a realm as Name-Realm."] = "完全符合：僅符合此角色。可加上伺服器作為「名稱-伺服器」。"
L["Exclamation Mark"] = "驚嘆號"
L["Exclude Self"] = "排除自己"
L["Exit Editing"] = "結束編輯"
--[[Translation missing --]]
--[[ L["Expand All"] = "Expand All"--]] 
L["Expand sections to toggle features. Click label text to jump to its settings page."] = "展開區塊以切換功能。點擊標籤文字以跳至該設定頁面。"
L["Expiration"] = "即將到期"
L["Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."] = "「即將到期」與「延續判定」皆設為色調。兩者涵蓋相同區域，因此只會顯示其中一個。"
L["Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."] = "「即將到期」與「延續判定」都會以此內縮值繪製邊框。將其中一項設為不同內縮值即可同時顯示兩者。"
L["Expire Alert"] = "過期警告"
L["Expiring"] = "過期提醒"
L["Expiring Alpha"] = "即將到期透明度"
L["Expiring Alpha Override"] = "即將到期透明度覆寫"
L["Expiring Animation"] = "即將到期動畫"
L["Expiring Animation Frequency"] = "即將到期動畫頻率"
L["Expiring Border Alpha"] = "即將到期邊框透明度"
L["Expiring Border Color"] = "即將到期邊框顏色"
L["Expiring Border Inset"] = "即將到期邊框內縮"
L["Expiring Border Thickness"] = "即將到期邊框粗細"
L["Expiring Color"] = "過期顏色"
L["Expiring Color Override"] = "過期時進行著色覆蓋"
L["Expiring Effects"] = "即將到期效果"
L["Expiring Fill Color"] = "即將到期填充顏色"
L["Expiring Indicator"] = "即將過期指示器"
L["Expiring indicator tracks the trigger with the least time remaining."] = "即將到期指示器追蹤剩餘時間最少的觸發條件。"
L["Expiring indicator tracks the trigger with the most time remaining."] = "即將到期指示器追蹤剩餘時間最多的觸發條件。"
L["Expiring Threshold (%)"] = "即將到期閾值（%）"
L["Expiring Threshold (seconds)"] = "即將到期閾值（秒）"
L["Export"] = "匯出"
L["Export Failed"] = "匯出失敗"
L["Export failed. Please try again or check for errors."] = "匯出失敗。請重試或檢查是否有錯誤。"
L["Export failed: %s"] = "匯出失敗：%s"
L["Export Filter"] = "匯出過濾器"
L["Export for"] = "匯出範圍"
L["Export Profile"] = "匯出設定檔"
L["Export Settings"] = "匯出設定"
L["Export Wizard"] = "匯出精靈"
--[[Translation missing --]]
--[[ L["Exports your active click-cast profile: %s"] = "Exports your active click-cast profile: %s"--]] 
L["External"] = "外部"
L["External API callback fires (OnFramesSorted, etc.)"] = "外部 API 回呼觸發（OnFramesSorted 等）"
L["External Defensives"] = "外部防禦效果"
L["Externals First"] = "外部優先"
L["Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."] = "外部優先：由他人施放在此玩家身上的防禦效果優先顯示，自己施放的排在最後。最緊急優先：最快到期者優先。"
L["Faction"] = "陣營"
--[[Translation missing --]]
--[[ L["Fade Color"] = "Fade Color"--]] 
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "當單位生命值高於設定閾值時淡出框架或元件（例如100%或80%）。"
L["Fade Out Duration"] = "淡出持續時間"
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
L["Failed to decode import data"] = "無法解碼匯入資料"
L["Failed to install hook (already hooked or API not available)"] = "掛鉤安裝失敗（已被掛鉤或 API 無法使用）"
L["Favourite"] = "最愛"
L["FD"] = "FD"
--[[Translation missing --]]
--[[ L["Fill and Cover Corners"] = "Fill and Cover Corners"--]] 
--[[Translation missing --]]
--[[ L["Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."] = "Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."--]] 
L["Fill Color"] = "填色"
--[[Translation missing --]]
--[[ L["Fill counter-clockwise."] = "Fill counter-clockwise."--]] 
L["Fill Direction"] = "填色方向"
L["Fill Pulsate"] = "填充脈動"
--[[Translation missing --]]
--[[ L["Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."] = "Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."--]] 
L["Filter"] = "過濾器"
L["Filter Designer"] = "過濾器設計師"
L["Filter Group"] = "過濾器群組"
L["Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."] = "過濾器群組與減益效果群組。其圖示來自過濾器而非逐一放置，因此提示框是唯一能查看各項內容的方式。"
--[[Translation missing --]]
--[[ L["Filter imported: %s. Find it in the Filter Designer."] = "Filter imported: %s. Find it in the Filter Designer."--]] 
L["Filter Name"] = "過濾器名稱"
L["Filter registry: custom filter import, scrub and reference rewrites"] = "過濾器登錄：自訂過濾器匯入、清理與參照重寫"
--[[Translation missing --]]
--[[ L["Filter: %s"] = "Filter: %s"--]] 
--[[Translation missing --]]
--[[ L["Filters"] = "Filters"--]] 
L["FILTERS"] = "過濾器"
L["Finish"] = "完成"
--[[Translation missing --]]
--[[ L["Finish editing the auto layout first."] = "Finish editing the auto layout first."--]] 
--[[Translation missing --]]
--[[ L["First frame"] = "First frame"--]] 
--[[Translation missing --]]
--[[ L["First Name"] = "First Name"--]] 
--[[Translation missing --]]
--[[ L["First Name + Last Initial"] = "First Name + Last Initial"--]] 
L["First Party Frame"] = "第一個隊伍框架"
L["First question"] = "第一個問題"
L["First Raid Frame"] = "第一個團隊框架"
L["First Unit"] = "第一個單位"
--[[Translation missing --]]
--[[ L["Fit Inside"] = "Fit Inside"--]] 
--[[Translation missing --]]
--[[ L["Fit to Bar"] = "Fit to Bar"--]] 
--[[Translation missing --]]
--[[ L["FIX"] = "FIX"--]] 
L["Fixed"] = "固定"
L["Fixed at 20 players (Mythic)"] = "固定為20位玩家（史詩）"
--[[Translation missing --]]
--[[ L["Fixed Health"] = "Fixed Health"--]] 
L["Flash"] = "閃光"
L["Flash Speed"] = "閃光速度"
--[[Translation missing --]]
--[[ L["Flat"] = "Flat"--]] 
L["Flat Grid Settings"] = "扁平網格設定"
L["Flat raid layout and sorting"] = "扁平團隊版面與排序"
--[[Translation missing --]]
--[[ L["Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."] = "Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."--]] 
L["Floating Bar"] = "浮動長條"
L["Floating Bar Anchor"] = "浮動長條錨點"
L["Floating Bar Position"] = "浮動長條位置"
L["Focus"] = "專注"
--[[Translation missing --]]
--[[ L["FOCUS"] = "FOCUS"--]] 
L["Focus → Mouseover → Target"] = "專注 → 游標指向 → 目標"
--[[Translation missing --]]
--[[ L["Focus Target"] = "Focus Target"--]] 
--[[Translation missing --]]
--[[ L["Focus Target can only be Blizzard when Focus is."] = "Focus Target can only be Blizzard when Focus is."--]] 
L["Follow"] = "跟隨"
--[[Translation missing --]]
--[[ L["Follow the Frame"] = "Follow the Frame"--]] 
--[[Translation missing --]]
--[[ L["Follow Triggers"] = "Follow Triggers"--]] 
--[[Translation missing --]]
--[[ L["Following the Triggers tab. Changing one of these stops that."] = "Following the Triggers tab. Changing one of these stops that."--]] 
L["Follows one of your filters"] = "遵循你的其中一個過濾器"
L["Font"] = "字型"
L["Font Outline"] = "字型描邊"
L["Font Settings"] = "字型設定"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "以文字顯示的圖示字型設定（召喚、復活、暫離等）"
L["Font Size"] = "字型大小"
L["Font sizes are not changed. Adjust sizes in each element's page."] = "字型大小不會變更。請於各元件頁面調整大小。"
L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "此設定面板所使用的字型。不會影響遊戲內框架文字——請改用血量文字、名稱文字與狀態文字頁面設定那些項目。"
L["Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."] = "此設定面板所使用的字型。不會影響遊戲內框架文字——請改用文字設計師設定那些項目。"
--[[Translation missing --]]
--[[ L["Fonts"] = "Fonts"--]] 
--[[Translation missing --]]
--[[ L["Fonts, colors and integrations"] = "Fonts, colors and integrations"--]] 
L["for all your loadouts."] = "適用於你所有的配置。"
L["For expiry colour, set the %s in Appearance."] = "如需設定到期顏色，請至外觀設定 %s。"
L["For expiry colour, set the %s in Texture & Colors."] = "如需設定到期顏色，請至材質與顏色設定 %s。"
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "用於需要 @cursor、@mouseover 等目標的物品／巨集。會佔用該快捷鍵並停用動作條使用。"
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "適用於命名板與世界單位。%s無法與動作條綁定併用。%s"
--[[Translation missing --]]
--[[ L["For NPCs Use"] = "For NPCs Use"--]] 
L["Format"] = "格式"
L["Frame"] = "框架"
L["Frame Alpha"] = "框體透明度"
L["Frame Alpha (Above Threshold)"] = "框架透明度（超過閾值時）"
L["Frame Alpha (Out of Range)"] = "框架透明度（超出範圍時）"
L["Frame Alpha (Out of Range, In Combat)"] = "框架透明度（超出範圍，戰鬥中）"
L["Frame Alpha (Out of Range, Out of Combat)"] = "框架透明度（超出範圍，戰鬥外）"
--[[Translation missing --]]
--[[ L["Frame Alpha (Spirit of Redemption)"] = "Frame Alpha (Spirit of Redemption)"--]] 
L["Frame Border Overlay"] = "框體邊框覆蓋層"
L["Frame Count"] = "框架數"
L["Frame Display"] = "框架顯示"
L["Frame Fade"] = "框架淡出"
L["Frame Growth"] = "框體增長"
L["Frame Height"] = "框架高度"
L["Frame Layout"] = "框架版面"
L["Frame Level"] = "框架層級"
L["Frame Level Offset"] = "框體層級偏移"
L["Frame Modes"] = "框架模式"
L["Frame opacity when health is above the threshold."] = "生命值高於閾值時的框架不透明度。"
L["Frame opacity while you are out of combat. The preview shows this value while you configure it."] = "戰鬥外時的框架透明度。設定時，預覽會顯示此數值。"
L["Frame Padding"] = "框架邊距"
L["FRAME PREVIEW"] = "框架預覽"
L["Frame Scale"] = "框架縮放"
L["Frame Size"] = "框架大小"
L["Frame size, spacing, growth direction, container resize"] = "框架大小、間距、增長方向、容器調整大小"
--[[Translation missing --]]
--[[ L["Frame Source"] = "Frame Source"--]] 
L["Frame Spacing"] = "框架間距"
L["Frame Strata"] = "框體層級"
L["Frame Style"] = "框架樣式"
L["Frame Tooltips"] = "框架提示框"
L["Frame Type"] = "框架類型"
L["Frame Width"] = "框架寬度"
L["Frame-Level Effect"] = "框架層級效果"
L["FRAME-LEVEL EFFECTS"] = "框體層級效果"
--[[Translation missing --]]
--[[ L["Frames"] = "Frames"--]] 
L["Frames & Layout"] = "框架與版面"
--[[Translation missing --]]
--[[ L["Frames are unlocked"] = "Frames are unlocked"--]] 
L["Frames centered on screen."] = "框架已置中於畫面。"
L["Frames Grow From"] = "框架增長方向"
L["Frames locked."] = "框架已鎖定。"
L["Frames unlocked. Drag to move, right-click to lock."] = "框架已解鎖。拖曳以移動，右鍵點擊以鎖定。"
L["Frames: %s"] = "框架：%s"
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[偵測到 FrameSort 外掛。啟用後可讓 FrameSort 控制框架排序。

%s實驗性功能：%s此功能為新功能，可能無法在所有情況下完美運作。若有問題請回報。]=]
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[偵測到 FrameSort 插件。啟用後可讓 FrameSort 控制框體排序。

%s實驗性功能：%s此功能為新功能，在所有情境下可能未盡完美，如有問題請回報。]=]
L["FrameSort addon integration"] = "FrameSort 外掛整合"
L["FrameSort Integration"] = "FrameSort 整合"
--[[Translation missing --]]
--[[ L["Friendly"] = "Friendly"--]] 
L["Friendly Boss NPCs"] = "友方頭目NPC"
L["Friendly Only"] = "僅友方"
L["Friends"] = "好友"
L["From a Filter"] = "來自過濾器"
--[[Translation missing --]]
--[[ L["From Any Player"] = "From Any Player"--]] 
L["From Center"] = "從中心"
L["Full"] = "完整"
--[[Translation missing --]]
--[[ L["Full changelog"] = "Full changelog"--]] 
L["Full customisation. Does not cover boss debuffs (private auras)."] = "完整自訂。不涵蓋頭目減益效果（私有光環）。"
L["Full Frame"] = "整個框架"
--[[Translation missing --]]
--[[ L["Full Name"] = "Full Name"--]] 
L["Fully Combat Safe: Frames will update normally during combat."] = "完全戰鬥安全：框架在戰鬥中會正常更新。"
L["Fury"] = "怒氣"
L["G1"] = "G1"
L["Gaining Aggro Text"] = "獲得仇恨文字"
L["Game Default"] = "遊戲預設"
L["Gap"] = "間隙"
L["Gap between one column of groups and the column beside it."] = "群組欄與相鄰欄之間的間距。"
L["Gap between one group and the next along the same row."] = "同一列中，一個群組與下一個群組之間的間距。"
L["Gap between one group and the next down the same column."] = "同一欄中，一個群組與下一個群組之間的間距。"
L["Gap between one row of groups and the row below it."] = "群組列與下方列之間的間距。"
L["Gap Between Pips"] = "資源點間距"
L["General"] = "一般"
L["General Import"] = "一般匯入"
L["General Imports"] = "一般匯入"
L["Generate Export String"] = "產生匯出字串"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "取得自己獨立的邊框覆蓋層。多個自訂邊框可同時顯示。"
L["Ghost"] = "幽魂"
L["Give this aura its own border"] = "給予此光環自己的邊框"
L["Global"] = "全域"
--[[Translation missing --]]
--[[ L["GLOBAL"] = "GLOBAL"--]] 
L["Global Defaults"] = "全域預設值"
L["Global Font Settings"] = "全域字型設定"
L["Global Fonts"] = "全域字型"
L["Global Frame Fade"] = "全域框架淡出"
L["Global Keybind:"] = "全域快捷鍵："
L["Global: "] = "全域："
--[[Translation missing --]]
--[[ L["Global: %s"] = "Global: %s"--]] 
--[[Translation missing --]]
--[[ L["Gloss"] = "Gloss"--]] 
L["Glow"] = "發光"
L["Glow (ADD)"] = "發光（ADD）"
L["Glow Alpha"] = "發光透明度"
L["Glow Color"] = "發光顏色"
--[[Translation missing --]]
--[[ L["Glow Important Spells"] = "Glow Important Spells"--]] 
L["Glow Style"] = "發光樣式"
L["Glyph"] = "符文"
L["Go Back"] = "返回"
L["Goes to: %s"] = "前往：%s"
L["Gradient"] = "漸層"
L["Gradient Color Alpha"] = "漸層顏色透明度"
L["Gradient Direction"] = "漸層方向"
L["Gradient End Color"] = "漸層結束顏色"
L["Gradient End Colour"] = "漸層結束顏色"
L["Gradient Intensity"] = "漸變強度"
L["Gradient Opacity"] = "漸層不透明度"
L["Gradient Position"] = "漸層位置"
L["Gradient Size"] = "漸層大小"
L["Gradient Start Color"] = "漸層起始顏色"
L["Gradient Start Colour"] = "漸層起始顏色"
L["Gray"] = "灰色"
L["Green"] = "綠色"
L["Grid"] = "網格"
L["Grid Alignment"] = "網格對齊"
L["Grid Layout"] = "網格佈局"
--[[Translation missing --]]
--[[ L["Grid Pattern"] = "Grid Pattern"--]] 
L["Grid Size"] = "網格大小"
L["Group"] = "群組"
L["Group %d"] = "群組 %d"
L["Group %d Slot %d"] = "群組 %d 欄位 %d"
L["Group %d Slot %d (header)"] = "群組 %d 欄位 %d（標頭）"
L["Group 1"] = "群組 1"
L["Group Alignment"] = "群組對齊"
L["Group composition changes, throttling, sorting decisions"] = "群組組成變化、節流、排序判斷"
L["Group Display Order"] = "群組顯示順序"
L["Group Frames"] = "群組框架"
L["Group Labels"] = "群組標籤"
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[群組標籤在扁平網格版面中無法使用。

請在框架設定中啟用「使用以群組為基礎的版面」
以使用群組標籤。]=]
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[平鋪網格佈局中不可用分組標籤。

在框體設定中啟用「使用分組佈局」
以使用分組標籤。]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[群組標籤僅適用於團隊框架。

請使用設定面板頂端的切換鈕
切換至團隊模式以設定群組標籤。]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[分組標籤僅適用於團隊框體。

使用設定面板頂部的切換按鈕
切換到團隊模式以設定分組標籤。]=]
L["Group Layout Settings"] = "群組版面設定"
L["GROUP NAME"] = "群組名稱"
L["Group Number"] = "群組編號"
L["Group Position"] = "群組位置"
--[[Translation missing --]]
--[[ L["Group Roles"] = "Group Roles"--]] 
L["Group Roster"] = "群組名單"
L["Group Settings"] = "群組設定"
L["Group Spacing"] = "群組間距"
L["Group Visibility"] = "群組可見性"
L["Group X Offset"] = "群組 X 偏移"
L["Group Y Offset"] = "群組 Y 偏移"
L["Groups"] = "群組"
L["Groups Anchor"] = "群組錨點"
L["Groups Before Wrap"] = "換行前的群組數"
L["Groups Grow From"] = "分組增長方向"
L["Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."] = "依分類挑選的減益效果群組——頭目、控場、可驅散等——而非逐一挑選單一法術。"
L["Groups Per Column"] = "每欄群組數"
L["Groups Per Row"] = "每列群組數"
--[[Translation missing --]]
--[[ L["Groups without assigned roles show everyone."] = "Groups without assigned roles show everyone."--]] 
L["Grow"] = "增長"
L["GROWTH"] = "增長方向"
L["Growth"] = "增長方向"
L["Growth Direction"] = "增長方向"
L["GUI reset to default size, scale, and position."] = "GUI 已重置為預設大小、縮放與位置。"
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "引導式設定，協助設定哪些增益與減益效果會顯示在框體上。"
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "引導式設定，協助設定用於標示首領減益效果的框體邊框覆蓋層。"
L["Guild"] = "公會"
--[[Translation missing --]]
--[[ L["Half"] = "Half"--]] 
L["Handle Color"] = "把手顏色"
L["Handle Height"] = "把手高度"
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "把手在你懸停之前為隱形。會平滑淡入淡出。"
L["Handle Position"] = "把手位置"
L["Handle Width"] = "把手寬度"
L["Harmful"] = "有害"
L["Has Aggro Text"] = "獲得仇恨文字"
--[[Translation missing --]]
--[[ L["Have a Hostile Target"] = "Have a Hostile Target"--]] 
--[[Translation missing --]]
--[[ L["Have a Target"] = "Have a Target"--]] 
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[同時啟用多款點擊施法外掛
可能導致衝突與非預期的行為。

%s使用風險請自行承擔！%s]=]
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = "同時啟用多個點選施法插件可能會導致衝突和發生異常行為。%s請自行承擔風險！%s"
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = "遇到增益或減益效果的問題？執行精靈以獲取幫助。"
L["Header show/hide and state-driver changes"] = "標題顯示／隱藏與狀態驅動變更"
L["Heal Absorb"] = "治療吸收"
L["Heal Absorb Amount"] = "治療吸收量"
L["Heal Prediction"] = "治療預測"
L["Heal Prediction Color"] = "治療預測顏色"
L["Healer"] = "治療者"
--[[Translation missing --]]
--[[ L["Healer Blessing"] = "Healer Blessing"--]] 
L["Healer Icon Path"] = "治療者圖示路徑"
L["Healers"] = "治療者"
L["Healing"] = "治療"
L["Health"] = "生命值"
L["Health Bar"] = "生命值條"
L["Health Bar Alpha"] = "生命值條透明度"
L["Health Bar Color"] = "生命值條顏色"
L["Health Bar Texture"] = "生命值條材質"
L["Health bar value writes, including Reduced Max Health"] = "生命值條數值寫入，包括最大生命值降低"
--[[Translation missing --]]
--[[ L["Health colour mode, so Target can colour by reaction."] = "Health colour mode, so Target can colour by reaction."--]] 
L["Health Deficit"] = "缺失生命值"
L["Health Format"] = "生命值格式"
L["Health Gradient"] = "生命值漸層"
L["Health Text"] = "生命值文字"
L["Health Text Alpha"] = "生命值文字透明度"
L["Health Text Anchor"] = "生命值文字錨點"
L["Health Text Color"] = "生命值文字顏色"
L["Health Threshold (%)"] = "生命值閾值（%）"
L["Health Threshold Fading"] = "生命值閾值淡出"
L["Health X Offset"] = "生命值 X 偏移"
L["Health Y Offset"] = "生命值 Y 偏移"
L["Height"] = "高度"
L["Height / Thickness"] = "高度／粗細"
--[[Translation missing --]]
--[[ L["Height, colours, texture, interrupt marker."] = "Height, colours, texture, interrupt marker."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours, background."] = "Height, texture, colours, background."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours."] = "Height, texture, colours."--]] 
--[[Translation missing --]]
--[[ L["Hello, %s"] = "Hello, %s"--]] 
L["Helpful"] = "有益"
L["Here's what we'll set up:"] = "這將會進行設定："
L["Hex"] = "十六進位"
L["Hidden"] = "隱藏"
--[[Translation missing --]]
--[[ L["Hide"] = "Hide"--]] 
L["Hide % Symbol"] = "隱藏 % 符號"
L["Hide Above (seconds)"] = "超過（秒）隱藏"
L["Hide Above Threshold"] = "超過閾值時隱藏"
--[[Translation missing --]]
--[[ L["Hide and Reload"] = "Hide and Reload"--]] 
L["Hide Auras"] = "隱藏光環"
L["Hide Blizzard Party Frames"] = "隱藏暴雪小隊框體"
--[[Translation missing --]]
--[[ L["Hide Blizzard Player Cast Bar"] = "Hide Blizzard Player Cast Bar"--]] 
L["Hide Blizzard Player Frame"] = "隱藏 Blizzard 玩家框架"
L["Hide Blizzard Raid Frames"] = "隱藏暴雪團隊框體"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "若增益效果已顯示於防禦長條或光環編輯器中，則從增益長條隱藏。"
L["Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."] = "隱藏總持續時間長於閾值的增益效果——例如長達一小時的食物與藥水增益效果。啟用時，無持續時間的增益效果（永久光環）也會被隱藏。"
L["Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."] = "隱藏無持續時間的增益效果，例如持續到取消為止的光環。啟用「隱藏長時效增益效果」時也會一併隱藏這些。"
L["Hide Casts Targeting You"] = "隱藏對你施放的法術"
L["Hide Cooldown Swipe"] = "隱藏冷卻時間掃描動畫"
L["Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."] = "隱藏總持續時間長於閾值的減益效果。啟用時，無持續時間的減益效果（永久光環）也會被隱藏。"
--[[Translation missing --]]
--[[ L["Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."] = "Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."--]] 
L["Hide Drag Overlay"] = "隱藏拖曳覆蓋層"
L["Hide duplicate buffs"] = "隱藏重複的增益"
L["Hide Duplicate Buffs"] = "隱藏重複的增益效果"
L["Hide Duplicate Debuffs"] = "隱藏重複的減益效果"
--[[Translation missing --]]
--[[ L["Hide Duplicates Between Groups"] = "Hide Duplicates Between Groups"--]] 
L["Hide Duration Above Threshold"] = "超過閾值時隱藏持續時間"
L["Hide Duration on Permanent Auras"] = "永久光環時隱藏持續時間"
L["Hide from Main Frames"] = "從主框架隱藏"
L["Hide from Main Frames Tooltip"] = "從主框架隱藏提示"
L["Hide Icon (Text Only)"] = "隱藏圖示（僅文字）"
L["Hide in Combat"] = "戰鬥中隱藏"
L["Hide In Combat"] = "戰鬥中隱藏"
L["Hide Intro Flash"] = "隱藏開場閃光"
L["Hide items when 0"] = "數值為 0 時隱藏項目"
L["Hide Legacy Text"] = "隱藏舊版文字"
L["Hide Long Buffs"] = "隱藏長時效增益效果"
L["Hide Long Debuffs"] = "隱藏長時效減益效果"
L["Hide Longer Than (minutes)"] = "長於此分鐘數時隱藏"
--[[Translation missing --]]
--[[ L["Hide Longer Than (seconds)"] = "Hide Longer Than (seconds)"--]] 
L["Hide Mover"] = "隱藏移動器"
--[[Translation missing --]]
--[[ L["Hide notice"] = "Hide notice"--]] 
L["Hide on Tanks"] = "在坦克身上隱藏"
--[[Translation missing --]]
--[[ L["Hide Out of Combat"] = "Hide Out of Combat"--]] 
L["Hide Out-of-Combat Casts"] = "隱藏戰鬥外的施法"
L["Hide Permanent Auras"] = "隱藏永久光環"
L["Hide raid buffs from buff bar"] = "從增益欄隱藏團隊增益"
L["Hide Raid Buffs from Buff Bar"] = "從增益效果條隱藏團隊增益效果"
--[[Translation missing --]]
--[[ L["Hide rows remove debuffs either way."] = "Hide rows remove debuffs either way."--]] 
L["Hide Self from Party Frames"] = "從隊伍框架隱藏自己"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "在框體中隱藏特定的增益效果和減益效果。點選一個法術可加入至黑名單。被列入黑名單的光環將不會出現在增益效果條或光環設計器的指示器中。"
L["Hide Status Icons"] = "隱藏狀態圖示"
L["hide test frames"] = "隱藏測試框架"
L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "隱藏單位框架上內建的名稱／血量／狀態文字，讓畫面只顯示文字設計師元件。用於測試時使用——關閉可還原你現有的文字元件。"
--[[Translation missing --]]
--[[ L["Hide tip"] = "Hide tip"--]] 
L["Hide Tooltip on Mouseover"] = "滑鼠移過時隱藏提示框"
--[[Translation missing --]]
--[[ L["Hide warning"] = "Hide warning"--]] 
--[[Translation missing --]]
--[[ L["Hide When"] = "Hide When"--]] 
L["Hide when 0"] = "為0時隱藏"
--[[Translation missing --]]
--[[ L["Hide When Empty"] = "Hide When Empty"--]] 
--[[Translation missing --]]
--[[ L["Hide When Not Casting"] = "Hide When Not Casting"--]] 
--[[Translation missing --]]
--[[ L["Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."] = "Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."--]] 
L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "隱藏並取消註冊預設 Blizzard 隊伍框架上的所有事件，使其零效能消耗。"
L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "隱藏並取消註冊預設 Blizzard 團隊框架上的所有事件，使其零效能消耗。"
L["Hides Blizzard frames but keeps them active for aura filtering."] = "隱藏暴雪框體但保持其活躍以進行光環過濾"
L["Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."] = "隱藏已在其他地方顯示的增益效果——例如光環設計師指示器，或防禦條上顯示的——以避免重複出現。"
L["Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."] = "隱藏光環設計師群組已顯示的減益效果，以避免重複出現。"
L["Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."] = "隱藏無目標閒置NPC站立時施放的環境法術：來自非戰鬥中敵人、無目標的施法。對你或群組成員施放的法術一律顯示，因此拉怪的第一個施法永遠不會被隱藏。"
--[[Translation missing --]]
--[[ L["Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."] = "Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."--]] 
L["Hides the default Blizzard player portrait and health bar."] = "隱藏預設的 Blizzard 玩家肖像與生命值條。"
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "戰鬥中隱藏把手。停用時，把手會變色以標示已鎖定。"
--[[Translation missing --]]
--[[ L["Hiding %d"] = "Hiding %d"--]] 
L["High"] = "高"
L["High Health (100%)"] = "高生命值（100%）"
L["High Threat (Yellow)"] = "高仇恨（黃色）"
L["Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."] = "數值越高繪製層級越高。DandersFrames 中所有框架層級都使用相同的計量單位，從單位框架起算，因此可直接比較。"
L["Higher priority wins"] = "較高優先度勝出"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "數值越高，條渲染在更多元素之上，框體邊框在層級 10"
L["Highest Threat (Orange)"] = "最高仇恨（橘色）"
L["Highlight"] = "高亮"
--[[Translation missing --]]
--[[ L["Highlight Animation"] = "Highlight Animation"--]] 
L["Highlight Color"] = "高亮顏色"
L["Highlight Dispellable"] = "高亮可驅散"
L["Highlight for User"] = "為使用者高亮顯示"
L["Highlight for user to configure"] = "高亮顯示供使用者設定"
L["Highlight Important Debuffs"] = "標示重要減益效果"
L["Highlight Important Spells"] = "標示重要法術"
L["Highlight Settings"] = "高亮設定"
L["Highlight Settings (comma-separated dbKeys)"] = "高亮設定（以逗號分隔的 dbKey）"
--[[Translation missing --]]
--[[ L["Highlight Shadow"] = "Highlight Shadow"--]] 
L["Highlight Style"] = "高亮樣式"
L["Highlight the bar when the enemy is casting at you."] = "當敵人正對你施法時使長條高亮。"
L["Highlighted Units"] = "高亮單位"
L["Highlights"] = "高亮"
L["Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."] = "當光環可在不損失剩餘時間的情況下重新施放時，此效果會將其標示出來。判定時機由遊戲決定，因法術而異——無法重新整理的光環永遠不會亮起。"
L["Highlights each icon once the aura can be refreshed without losing time."] = "當光環可在不損失時間的情況下重新整理時，使各圖示高亮。"
L["Highlights: %s"] = "高亮: %s"
L["Hold Alt"] = "按住 Alt"
L["Hold Ctrl"] = "按住 Ctrl"
L["Hold Shift"] = "按住 Shift"
L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "聖盾術與神聖武器共用相同的光環特徵，無法分別追蹤。兩個增益效果都會觸發此單一指示器。"
--[[Translation missing --]]
--[[ L["Home"] = "Home"--]] 
L["Horizontal"] = "水平"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "水平錨點從左到右排列資源點，左/右錨點沿框體側面垂直堆疊資源點"
L["Horizontal Spacing"] = "水平間距"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "水平: 玩家垂直堆疊，分組從左到右增長"
--[[Translation missing --]]
--[[ L["Hostile"] = "Hostile"--]] 
L["Hostile Only"] = "僅敵方"
L["Hover Applies To"] = "懸停套用對象"
L["Hover Highlight"] = "懸停高亮"
L["Hover Settings"] = "懸停設定"
L["Hovered Frame Only"] = "僅懸停的框架"
--[[Translation missing --]]
--[[ L["How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."] = "How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."--]] 
--[[Translation missing --]]
--[[ L["How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."] = "How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."--]] 
--[[Translation missing --]]
--[[ L["How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."] = "How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."--]] 
L["How far inside the frame edge the dispel border sits. Negative values push it outward, ringing the frame rather than hugging it."] = "驅散邊框位於框架邊緣內側的距離。負值會使其向外推出，環繞框架而非貼合其上。"
L["How far inside the frame edge the highlight sits. Negative values push it outward, so it rings the frame instead of hugging it — useful when the highlight would otherwise sit under auras or text."] = "高亮位於框架邊緣內側的距離。負值會使其向外推出，環繞框架而非貼合其上——當高亮原本會被光環或文字遮住時很有用。"
L["How far inside the icon edge the highlight sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "高亮效果位於圖示邊緣內側的距離。負值會使其向外推出，環繞圖示而非貼合其上。"
L["How far inside the icon edge the reveal sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "顯示效果位於圖示邊緣內側的距離。負值會使其向外推出，環繞圖示而非貼合其上。"
L["How far the dispel-type ring sits inside the icon edge. Negative values push it outward into a halo around the icon instead."] = "驅散類型光環位於圖示邊緣內側的距離。負值會使其向外推出，成為圖示周圍的光暈。"
L["How far the effect runs along each edge from the corner before stopping. Small values leave four short brackets instead of a full outline."] = "效果沿每側邊緣從角落延伸的距離，超過後即停止。較小的值會呈現四個短括號而非完整外框。"
--[[Translation missing --]]
--[[ L["How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."] = "How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."--]] 
L["How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."] = "效果運行的速度。在「DF 虛線」中，此值決定虛線繞邊移動的速度，0表示靜止不動。其他樣式則是脈動速率，0表示使用效果本身的預設速度。"
L["How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."] = "移動效果的粗細程度。與邊框粗細各自獨立——動畫繪製於自己的圖層，因此可比下方邊框更粗或更細。"
L["How it works"] = "運作方式"
--[[Translation missing --]]
--[[ L["How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."] = "How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."--]] 
--[[Translation missing --]]
--[[ L["How large the mock frame is drawn here. Changes nothing in game."] = "How large the mock frame is drawn here. Changes nothing in game."--]] 
L["How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."] = "每個移動段落的長度。較短的值呈現如飛竄火花，較長的則呈現如掃過的尾跡。"
--[[Translation missing --]]
--[[ L["How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."] = "How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."--]] 
L["How many groups sit in a column before a new column starts. At 8, every group shares one column."] = "一欄中可容納多少個群組後才會開始新的一欄。設為 8 時，所有群組都會共用同一欄。"
L["How many groups sit on a row before a new row starts. At 8, every group shares one row."] = "一列中可容納多少個群組後才會開始新的一列。設為 8 時，所有群組都會共用同一列。"
L["How many separate lights travel around the border. More reads as busier and costs a little more to draw."] = "沿邊框移動的獨立光點數量。數量越多顯示越繁忙，繪製成本也略高。"
L["How much larger an important debuff renders. 1.00 keeps it the same size as the rest of the row."] = "重要減益效果放大的倍率。1.00表示與該列其他項目大小相同。"
L["How often aura countdown text refreshes. Smooth updates ten times a second, Performance once a second. Normal keeps the standard rate."] = "光環倒數文字更新的頻率。「平滑」每秒更新十次，「效能優先」每秒一次。「標準」保持一般頻率。"
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "檢查距離的頻率（秒）。數值越低反應越靈敏，但 CPU 負擔越高。預設值：0.5秒"
--[[Translation missing --]]
--[[ L["HOW SHOULD IT SHOW?"] = "HOW SHOULD IT SHOW?"--]] 
L["How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."] = "邊框顏色與其後方內容的混合方式。「混合」為一般模式。「相加」會使顏色變亮並產生發光效果。「調變」會使顏色變暗。「停用」完全忽略透明度並以平面方式繪製顏色。"
--[[Translation missing --]]
--[[ L["How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."] = "How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."--]] 
L["How the Filter Designer works"] = "過濾器設計師運作方式"
L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."] = "文字在其自身框內的對齊方式，此為錨點決定該框位置之後的設定。僅在文字寬度有餘裕時才可見——錨點才是移動元件位置的設定。"
--[[Translation missing --]]
--[[ L["How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."] = "How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."--]] 
L["How this renders"] = "此項如何呈現"
L["How this works"] = "運作方式"
--[[Translation missing --]]
--[[ L["How visible the frame stays while the priest is in Spirit of Redemption."] = "How visible the frame stays while the priest is in Spirit of Redemption."--]] 
L["How would you like to configure the filters?"] = "你希望如何設定過濾器？"
L["HP"] = "生命值"
L["HP Deficit"] = "生命值缺額"
L["HP Percent"] = "生命值百分比"
L["Hunter"] = "獵人"
L["Hybrid"] = "混合"
L["Hybrid Mode"] = "混合模式"
L["I understand, enable it"] = "我瞭解了，確定啟用"
L["I, II, III..."] = "I、II、III..."
L["Icon"] = "圖示"
L["Icon Effects"] = "圖示效果"
L["Icon Height"] = "圖示高度"
L["Icon Offset X"] = "圖示偏移 X"
L["Icon Offset Y"] = "圖示偏移 Y"
L["Icon Opacity"] = "圖示不透明度"
L["Icon Position"] = "圖示位置"
L["Icon Ratio"] = "圖示比例"
--[[Translation missing --]]
--[[ L["Icon side, spell name and timer sides, offsets."] = "Icon side, spell name and timer sides, offsets."--]] 
L["Icon Size"] = "圖示大小"
--[[Translation missing --]]
--[[ L["Icon size, how many, rows, borders, timers."] = "Icon size, how many, rows, borders, timers."--]] 
L["Icon size, scale & border"] = "圖示大小、縮放與邊框"
L["Icon Spacing"] = "圖示間距"
L["Icon Style"] = "圖示樣式"
L["Icon Text Settings"] = "圖示文字設定"
L["Icon Width"] = "圖示寬度"
L["Icons"] = "圖示"
L["Icons Alpha"] = "圖示透明度"
L["Icons and squares you placed yourself. You already chose these, so tooltips add less here."] = "你自行放置的圖示與方塊。你已經選好了這些，因此提示框在此提供的資訊較少。"
L["Icons Per Row"] = "每列圖示數"
--[[Translation missing --]]
--[[ L["Identical on both frames."] = "Identical on both frames."--]] 
L["Identity & Roster"] = "身分與名單"
L["Identity gate: park/hide verdicts with reasons, latches, recovery"] = "身分判定閘門：附理由的暫存／隱藏判定、鎖定、復原"
L["Ignore"] = "忽略"
L["Ignore Full Health Fade"] = "滿血時忽略淡出"
L["Import"] = "匯入"
L["Import All"] = "全部匯入"
L["Import All (%d)"] = "全部匯入（%d）"
L["Import as Copy"] = "匯入為複本"
L["Import Buffs Tab Defaults"] = "匯入增益效果分頁預設值"
L["Import cancelled"] = "匯入已取消"
L["Import Click Casting Profile"] = "匯入點擊施法設定檔"
L["Import Current Text Settings"] = "匯入目前的文字設定"
L["Import failed"] = "匯入失敗"
L["Import failed. Please try again or check for errors."] = "匯入失敗。請重試或檢查是否有錯誤。"
L["Import failed: %s"] = "匯入失敗：%s"
L["Import Filter"] = "匯入過濾器"
L["Import for"] = "匯入範圍"
L["Import from Buffs Tab"] = "從增益效果分頁匯入"
L["Import Profile"] = "匯入設定檔"
L["Import Selected"] = "匯入所選項目"
L["Import Settings"] = "匯入設定"
L[ [=[Import settings into current profile?

]=] ] = [=[是否要將設定匯入目前的設定檔？
]=]
L[ [=[Import settings into current profile?

]=] ] = [=[是否要將設定匯入目前的設定檔？
]=]
L["Import String"] = "匯入字串"
L["Import Wizard"] = "匯入精靈"
L["Import WoW Macros"] = "匯入 WoW 巨集"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "將你現有的增益效果分頁設定匯入作為所有光環的預設值。相容的設定將自動套用。"
L["Import/Export"] = "匯入／匯出"
--[[Translation missing --]]
--[[ L["Important"] = "Important"--]] 
L["Important Debuffs"] = "重要減益效果"
--[[Translation missing --]]
--[[ L["Important Glow"] = "Important Glow"--]] 
L["Important Spells"] = "重要法術"
L["Important Spells Only"] = "僅重要法術"
L["Imported %d macro(s). "] = "已匯入 %d 個巨集。"
L["Imported Profile"] = "已匯入的設定檔"
L["Imported profile: %s"] = "已匯入設定檔：%s"
L["Imported!"] = "已匯入！"
--[[Translation missing --]]
--[[ L["IMPROVED"] = "IMPROVED"--]] 
L["Improvements"] = "改進項目"
--[[Translation missing --]]
--[[ L["In a Group"] = "In a Group"--]] 
--[[Translation missing --]]
--[[ L["In a Pet Battle"] = "In a Pet Battle"--]] 
--[[Translation missing --]]
--[[ L["In a Vehicle"] = "In a Vehicle"--]] 
--[[Translation missing --]]
--[[ L["In an Instance"] = "In an Instance"--]] 
L["In Any Buff"] = "在「任何增益效果」中"
--[[Translation missing --]]
--[[ L["In Combat"] = "In Combat"--]] 
L["In Combat Frame Fade"] = "戰鬥中框架淡出"
L["In Combat Only"] = "僅限戰鬥中"
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "在直接模式下，每個單位的所有啟用中大型與外部防禦技能都會顯示（不只一個）。可在防禦圖示頁面調整最大數量與佈局。"
--[[Translation missing --]]
--[[ L["In Front of the Bars"] = "In Front of the Bars"--]] 
L["in Hybrid or Blizzard mode."] = "於混合模式或 Blizzard 模式下。"
L["In My Buffs"] = "在「我的增益效果」中"
L["In Range Text"] = "範圍內文字"
L["In Text mode the timer joins the status text and uses its font, colour and position."] = "在文字模式下，計時器會併入狀態文字，並使用其字型、顏色與位置。"
--[[Translation missing --]]
--[[ L["Include Portrait"] = "Include Portrait"--]] 
--[[Translation missing --]]
--[[ L["Include Realm Name"] = "Include Realm Name"--]] 
L["Incoming Heal"] = "即將到來的治療"
L["Incoming Heal From Me Only"] = "僅顯示我的即將到來治療"
L["Incompatible Bindings"] = "不相容的綁定"
--[[Translation missing --]]
--[[ L["Indexing settings..."] = "Indexing settings..."--]] 
L["Indicator Info"] = "指示器資訊"
L["Indicators"] = "指示器"
L["Indicators & Icons"] = "指示器與圖示"
L["INFERRED TRACKING"] = "推測追蹤"
L["Info (All)"] = "資訊（全部）"
L["Inherit"] = "繼承"
L["Inherit (Frame)"] = "繼承（框體）"
L["Inherit (Global)"] = "繼承（全域）"
L["Inherited value: %s"] = "繼承值：%s"
--[[Translation missing --]]
--[[ L["Initials"] = "Initials"--]] 
L["In-Range / OOR Text"] = "範圍內／範圍外文字"
L["Insanity"] = "瘋狂"
L["Inset"] = "內縮"
L["Inside (Bottom)"] = "內部 (底部)"
L["Inside (Top)"] = "內部 (頂部)"
--[[Translation missing --]]
--[[ L["Inside cards: %d per row"] = "Inside cards: %d per row"--]] 
L["Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."] = "在地下城、團隊、競技場與戰場中，框架整個過程都會保持戰鬥中不透明度——即使在戰鬥間也不會淡出。"
--[[Translation missing --]]
--[[ L["Inside Left"] = "Inside Left"--]] 
--[[Translation missing --]]
--[[ L["Inside Right"] = "Inside Right"--]] 
L["Instanced / PvP"] = "副本／PvP"
L["Instanced/PvP"] = "副本／PvP"
L["instead of Command for left click modifiers."] = "取代 Command 作為左鍵修飾鍵。"
L["Integration"] = "整合"
L["Integration (advanced):"] = "整合（進階）："
L["Integrations"] = "整合"
--[[Translation missing --]]
--[[ L["Interface"] = "Interface"--]] 
L["Interrupt Settings"] = "打斷設定"
L["Interrupt Text"] = "打斷文字"
L["Interrupt Text Position"] = "被打斷文字位置"
--[[Translation missing --]]
--[[ L["Interrupted"] = "Interrupted"--]] 
--[[Translation missing --]]
--[[ L["Interrupted / Failed"] = "Interrupted / Failed"--]] 
L["Interrupted Flash Duration"] = "被打斷閃光持續時間"
L["Interrupted Visual"] = "打斷視覺效果"
L["Interrupted: %s"] = "已被打斷：%s"
--[[Translation missing --]]
--[[ L["Interruptible"] = "Interruptible"--]] 
L["Interruptible Color"] = "可被打斷顏色"
L["Interruptible First"] = "可被打斷優先"
L["Invalid format (expected !DFC1! or DF01: header)"] = "格式無效（應為 !DFC1! 或 DF01: 標頭）"
L["Invalid profile data"] = "設定檔資料無效"
L["is already bound to:"] = "已綁定至："
L["is secret-tracked"] = "為秘密追蹤值"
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
L["item"] = "物品"
L["Item already in list"] = "物品已在清單中"
L["items"] = "物品"
L["Items"] = "物品"
L["Join a raid group (2-5 players works best)"] = "加入團隊（2-5人效果最佳）"
L["Join the DandersFrames Discord"] = "加入 DandersFrames Discord"
L["Just Reload"] = "僅重新載入"
L["Justify H"] = "水平對齊"
L["Justify V"] = "垂直對齊"
L["Keep Buffs"] = "保留增益效果"
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border"] = "Keep Health Bar Inside Border"--]] 
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"] = "Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"--]] 
L["Keep important debuffs"] = "保留重要減益效果"
L["Keep when offline/left"] = "離線／離開時保留"
L["Keep when offline/left Tooltip"] = "離線／離開時保留提示"
--[[Translation missing --]]
--[[ L["Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."] = "Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."--]] 
--[[Translation missing --]]
--[[ L["Keeps the link but shares nothing. Each frame keeps its current settings."] = "Keeps the link but shares nothing. Each frame keeps its current settings."--]] 
L["Keeps the resource bar exactly as long as the health bar, following the frame when it resizes. The matched size slider greys out while this is on; Thickness stays yours. Because the bar is pinned by its ends, the Anchor only takes effect along the other axis."] = "使資源條長度與生命值條完全一致，並在框架調整大小時隨之變化。啟用此項時，對應的大小滑桿會變灰；粗細仍由你自行設定。由於長條的兩端已固定，錨點僅會在另一軸向上生效。"
L["Keeps the resource bar the same width as the health bar it sits under, so it stays lined up when you resize the frame. The Width slider below greys out while this is on."] = "使資源條寬度與其下方的生命值條一致，讓你調整框架大小時保持對齊。啟用此項時，下方的寬度滑桿會變灰。"
L["Keeps the wash inside the filled part of the health bar, so it shrinks as the unit takes damage instead of covering the empty section too."] = "使色調保持在生命值條已填滿的部分內，因此會隨單位受傷而縮小，而不會覆蓋到空白部分。"
L["Key Already Bound"] = "按鍵已被使用"
L["Key Used Elsewhere"] = "按鍵已用於其他用途"
--[[Translation missing --]]
--[[ L["Kick Not Ready"] = "Kick Not Ready"--]] 
L["Label (optional)"] = "標籤（選填）"
L["Label Color"] = "標籤顏色"
L["Label Format"] = "標籤格式"
L["Label Name"] = "標籤名稱"
L["Label Position"] = "標籤位置"
L["Label:"] = "標籤："
L["Language"] = "語言"
L["Last Party Frame"] = "最後一個隊伍框架"
L["Last Raid Frame"] = "最後一個團隊框架"
L["Last Unit"] = "最後一個單位"
L["Later"] = "稍後"
--[[Translation missing --]]
--[[ L["Layer"] = "Layer"--]] 
--[[Translation missing --]]
--[[ L["Layer 2: Pattern"] = "Layer 2: Pattern"--]] 
--[[Translation missing --]]
--[[ L["Layer 3: Shading"] = "Layer 3: Shading"--]] 
L["Layout"] = "版面配置"
L["Layout (Direct Mode)"] = "佈局（直接模式）"
L["Layout Direction"] = "版面方向"
L["Layout Group"] = "版面群組"
L["Layout Groups"] = "版面群組"
L["LAYOUT GROUPS"] = "版面群組"
L["Layout Mode"] = "版面模式"
L["Layout Name"] = "版面名稱"
L["Layout:"] = "版面："
--[[Translation missing --]]
--[[ L["Layout: %s"] = "Layout: %s"--]] 
L["Leader Icon"] = "隊長圖示"
--[[Translation missing --]]
--[[ L["Leans the texture's stripes the other way."] = "Leans the texture's stripes the other way."--]] 
L["Left"] = "左"
L["Left Click"] = "左鍵"
L["Left Edge"] = "左緣"
L["Left of Health Bar"] = "生命條左側"
L["Left of Owner"] = "擁有者左側"
L["Left of Party"] = "隊伍左側"
L["Left of Raid"] = "團隊左側"
L["Left to Right"] = "由左至右"
L["Left-click to add/edit binding"] = "左鍵點擊以新增／編輯綁定"
L["Left-click to select"] = "左鍵點擊以選擇"
L["Left-Click:"] = "左鍵："
L["Left-click: Bind"] = "左鍵：綁定"
L["Let Masque Control Aura Borders"] = "讓 Masque 控制光環邊框"
L["Let me configure it myself"] = "讓我自己進行設定"
L["Level"] = "等級"
--[[Translation missing --]]
--[[ L["Level (Difficulty Color)"] = "Level (Difficulty Color)"--]] 
L["Limited Options"] = "選項有限"
L["Line"] = "線條"
L["Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."] = "低於此等級的內容完全不會被記錄，因此提高等級可讓長時間的擷取內容保持可讀性，避免雜訊擠掉你需要的部分。再次調低此等級，僅會影響此後所記錄的內容。"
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
L["Link: %s"] = "連結：%s"
--[[Translation missing --]]
--[[ L["Linked by default"] = "Linked by default"--]] 
L["LINKED FILTERS"] = "連結的過濾器"
--[[Translation missing --]]
--[[ L["Linked Frames"] = "Linked Frames"--]] 
--[[Translation missing --]]
--[[ L["Linked frames, back to just the default Player and Target link"] = "Linked frames, back to just the default Player and Target link"--]] 
L["Linked Settings"] = "已連結的設定"
--[[Translation missing --]]
--[[ L["Linked to %s — %s. Linked settings changed here also change %s."] = "Linked to %s — %s. Linked settings changed here also change %s."--]] 
--[[Translation missing --]]
--[[ L["linked with"] = "linked with"--]] 
L["List"] = "清單"
L["list debug commands (on/off toggles debug logging)"] = "列出除錯指令（on/off 可切換除錯日誌記錄）"
L["Live Log"] = "即時日誌"
L["Live Testing"] = "即時測試"
L["Loading..."] = "載入中..."
L["LOADOUT ASSIGNMENTS"] = "配置指派"
L["Loadout expects: %s"] = "配置預期：%s"
L["Lock"] = "鎖定"
L["Lock Frames"] = "鎖定框架"
L["Lock Position"] = "鎖定位置"
--[[Translation missing --]]
--[[ L["Lock them so they can't be dragged by accident."] = "Lock them so they can't be dragged by accident."--]] 
L["lock/unlock party frames"] = "鎖定／解鎖隊伍框架"
L["lock/unlock raid frames"] = "鎖定／解鎖團隊框架"
L["Locked by Auto Layout"] = "已被自動版面鎖定"
L["Log entries: %d"] = "日誌項目：%d"
L["Log Viewer"] = "日誌檢視器"
L["Logged Categories"] = "已記錄的分類"
--[[Translation missing --]]
--[[ L["Login Message"] = "Login Message"--]] 
L["Look"] = "外觀"
L["Loop Interval (sec)"] = "循環間隔（秒）"
L["Low"] = "低"
L["Low Health (0%)"] = "低生命值（0%）"
L["Lua script errors and pcall failures"] = "Lua 指令碼錯誤與 pcall 失敗"
L["Lunar Power"] = "月亮之力"
L["Mac Limitation"] = "Mac 限制"
L["Macro Options:"] = "巨集選項："
L["Macro text exceeds 255 characters"] = "巨集文字超過255個字元"
L["Macro Text:"] = "巨集文字："
L["Macro: "] = "巨集："
L["Macros"] = "巨集"
L["Maelstrom"] = "瑪爾斯壯之力"
L["Mage"] = "法師"
L["Magic"] = "魔法"
--[[Translation missing --]]
--[[ L["Magic debuffs, whoever can dispel them."] = "Magic debuffs, whoever can dispel them."--]] 
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "主要減傷技能，比如聖盾術、寒冰屏障、樹皮術。"
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "使圖示可點選穿透以配合外部點選施法插件，DF 內建點選施法不需要"
--[[Translation missing --]]
--[[ L["Make Own Template"] = "Make Own Template"--]] 
L["Makes boss, role and priority debuffs stand out in the normal debuff row."] = "使頭目、職責與優先減益效果在一般減益效果列中更加醒目。"
L["Makes this binding work everywhere, consuming the keybind."] = "使此綁定在任何地方都能作用，並佔用該快捷鍵。"
L["Mana"] = "法力"
L["Manage"] = "管理"
L["Manage Filters"] = "管理過濾器"
--[[Translation missing --]]
--[[ L["Manage modules"] = "Manage modules"--]] 
L["Manage Profiles"] = "管理設定檔"
L["Marching Ants"] = "虛線"
L["Mark nicknames"] = "標記暱稱"
L["Mark of the Wild (Druid)"] = "荒野印記（德魯伊）"
L["Marker"] = "標記"
L["Marker Color"] = "標記顏色"
L["Marker Corner"] = "標記角落"
L["Marker Offset X"] = "標記偏移 X"
L["Marker Offset Y"] = "標記偏移 Y"
L["Marker Size"] = "標記大小"
L["Marker style"] = "標記樣式"
L["Marker Symbol Color"] = "標記符號顏色"
--[[Translation missing --]]
--[[ L["Markers"] = "Markers"--]] 
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[未安裝 Masque 插件。

Masque 可讓您使用自訂材質為增益/減益圖示套用外觀。請從 CurseForge 安裝 Masque 以啟用此功能。]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[Masque 插件未安裝。

Masque 允許你用自訂材質美化增益/減益圖示。從 CurseForge 安裝 Masque 以啟用。]=]
L["Masque Integration"] = "Masque 整合"
L["Master"] = "主控"
L["Match"] = "符合"
L["Match ALL groups"] = "符合所有群組"
L["Match ANY group"] = "符合任一群組"
L["Match Frame Height"] = "符合框架高度"
L["Match Frame Width"] = "符合框架寬度"
L["Match Health Bar Height"] = "與生命值條高度一致"
L["Match Health Bar Width"] = "與生命值條寬度一致"
L["Match Health Bar Width/Height"] = "符合生命值條寬度／高度"
L["Match Icon Size"] = "符合圖示大小"
L["Match Owner Height"] = "符合擁有者高度"
L["Match Owner Width"] = "符合擁有者寬度"
L["Matched (not applied)"] = "已符合（未套用）"
L["Material Icons Preview"] = "Material 圖示預覽"
L["Max Bars"] = "最大長條數"
L["Max Buffs"] = "最大增益效果數"
L["Max Debuffs"] = "最大減益效果數"
L["Max Health"] = "最大生命值"
L["Max HP"] = "最大生命值"
L["Max HP Reduction %"] = "最大生命值降低 %"
L["Max Icons"] = "最大圖示數"
L["Max Length (0=off)"] = "最大長度（0=關閉）"
L["Max Log Entries"] = "最大日誌項目數"
L["Max Name Length"] = "最大名稱長度"
L["Max Slots"] = "最大欄位數"
--[[Translation missing --]]
--[[ L["Max Symbols"] = "Max Symbols"--]] 
L["Max Text Width"] = "最大文字寬度"
L["Maximum saved colors reached (%d)"] = "已達已儲存顏色數量上限（%d）"
L["Medium"] = "中等"
L["Medium Health (50%)"] = "中等生命值（50%）"
L["Melee DPS"] = "近戰傷害輸出"
L["Members"] = "成員"
L["MEMBERS"] = "成員"
L["Menu"] = "選單"
L["Middle"] = "中間"
L["Middle Click"] = "中鍵點擊"
L["Min Stacks to Show"] = "顯示的最小層數"
L["Minimal"] = "簡約"
L["Minimap"] = "小地圖"
L["Minimum Log Level"] = "最低日誌等級"
--[[Translation missing --]]
--[[ L["Minutes"] = "Minutes"--]] 
--[[Translation missing --]]
--[[ L["Mirror"] = "Mirror"--]] 
--[[Translation missing --]]
--[[ L["Mirror All"] = "Mirror All"--]] 
--[[Translation missing --]]
--[[ L["Mirrored"] = "Mirrored"--]] 
L["Missing Buff"] = "缺少增益效果"
L["Missing Buff Alpha"] = "缺少增益效果透明度"
L["Missing Buffs"] = "缺少的增益效果"
L["Missing Health"] = "缺少的生命值"
L["Missing Health Alpha"] = "缺少生命值透明度"
L["Missing Health Color"] = "缺少生命值顏色"
--[[Translation missing --]]
--[[ L["Missing Health Gradient"] = "Missing Health Gradient"--]] 
L["Missing Health Only"] = "僅缺少生命值"
L["Missing Health Texture"] = "缺少生命值材質"
--[[Translation missing --]]
--[[ L["Missing textures"] = "Missing textures"--]] 
L["Missing Trigger"] = "缺少觸發條件"
L["Mod"] = "修飾鍵"
L["Mode"] = "模式"
L["Modified"] = "已修改"
L["Modulate"] = "調變"
--[[Translation missing --]]
--[[ L["Modules"] = "Modules"--]] 
--[[Translation missing --]]
--[[ L["Modules page"] = "Modules page"--]] 
L["Monk"] = "武僧"
L["Monochrome"] = "單色"
L["Monochrome Outline"] = "單色外框"
L["Monochrome Thick Outline"] = "單色粗外框"
L["Most Urgent"] = "最緊急優先"
--[[Translation missing --]]
--[[ L["Mounted"] = "Mounted"--]] 
L["Mouse 4"] = "滑鼠鍵4"
L["Mouse 5"] = "滑鼠鍵5"
L["Mouse 6"] = "滑鼠鍵6"
L["Mouse 7"] = "滑鼠鍵7"
L["Mouse 8"] = "滑鼠鍵8"
L["Mouseover"] = "游標指向"
L["Mouseover → Target (Harmful)"] = "游標指向 → 目標（有害）"
L["Mouseover → Target (Helpful)"] = "游標指向 → 目標（有益）"
L["Mouseover → Target → Self (Helpful)"] = "游標指向 → 目標 → 自己（有益）"
L["Mouseover Only (Helpful)"] = "僅游標指向（有益）"
--[[Translation missing --]]
--[[ L["Move this ring one step in."] = "Move this ring one step in."--]] 
--[[Translation missing --]]
--[[ L["Move this ring one step out."] = "Move this ring one step out."--]] 
L["Movement"] = "移動"
L["Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."] = "使效果從邊緣向內或向外移動，與邊框各自獨立。向外推可使發光效果溢出框架邊界。"
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "將發光移至相反側（顯示於缺少生命值側而非最大生命值側）。"
--[[Translation missing --]]
--[[ L["Moves the lower piece (the tail) left or right on its own."] = "Moves the lower piece (the tail) left or right on its own."--]] 
--[[Translation missing --]]
--[[ L["Moving frames needs it. Enable DandersMover in the AddOns list, then reload."] = "Moving frames needs it. Enable DandersMover in the AddOns list, then reload."--]] 
L["Multi Select"] = "多選"
L["Multiple bindings on the same key may not work as expected. Save anyway?"] = "同一按鍵有多個綁定，可能無法如預期運作。仍要儲存嗎？"
L["Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "多個效果為背景著色。目前生效的增益效果會顯示；若同時有多個生效，優先度最高者會繪製在最上層，半透明色調則會相互混合。"
L["Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "多個效果為生命值條著色。目前生效的增益效果會顯示；若同時有多個生效，優先度最高者會繪製在最上層，半透明色調則會相互混合。"
--[[Translation missing --]]
--[[ L["Multiply (MOD)"] = "Multiply (MOD)"--]] 
L["Music"] = "音樂"
L["My added"] = "我新增的"
L["My Auras First"] = "我的光環優先"
L["My Buffs"] = "我的增益效果"
L["My Group First"] = "我的隊伍優先"
L["My Heals"] = "我的治療"
L["My Heals Color"] = "我的治療顏色"
L["My Party Frame"] = "我的隊伍框架"
L["My Raid Frame"] = "我的團隊框架"
L["My Wizards"] = "我的精靈"
L["Mythic"] = "史詩"
L["Mythic has fixed range"] = "史詩擁有固定範圍"
L["Name"] = "名稱"
L["Name Alpha"] = "名字透明度"
L["Name already exists"] = "名稱已存在"
L["Name Anchor"] = "名稱錨點"
L["Name Color"] = "名字顏色"
--[[Translation missing --]]
--[[ L["Name Format"] = "Name Format"--]] 
L["Name Precedence"] = "名稱優先度"
L["Name precedence"] = "名稱優先度"
L["Name Text"] = "名稱文字"
L["Name Text Alpha"] = "名稱文字透明度"
L["Name Text Color"] = "名稱文字顏色"
L["Name the duplicated filter:"] = "輸入複製過濾器的名稱："
L["Name the duplicated preset:"] = "為複製的預設命名："
L["Name the duplicated template:"] = "輸入複製範本的名稱："
L["Name the new filter:"] = "輸入新過濾器的名稱："
L["Name the new preset:"] = "為新預設命名："
L["Name the new template:"] = "輸入新範本的名稱："
L["Name X Offset"] = "名稱 X 偏移"
L["Name Y Offset"] = "名稱 Y 偏移"
L["Name:"] = "名稱："
L["Names on frames decided by"] = "框架上的名稱由誰決定"
L["Need support? Join our Discord"] = "需要支援？加入我們的 Discord"
--[[Translation missing --]]
--[[ L["Needs attention"] = "Needs attention"--]] 
L["Needs re-link"] = "需要重新連結"
L["Needs the current game build — these sound triggers aren't available on this client yet."] = "需要目前的遊戲版本——這些音效觸發條件尚未在此用戶端提供。"
--[[Translation missing --]]
--[[ L["Neutral"] = "Neutral"--]] 
L["Never"] = "永不"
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
L["New"] = "新增"
L["New Binding"] = "新增綁定"
L["New Feature"] = "新功能"
L["New Feature: Frame Border Overlay"] = "新功能：框體邊框覆蓋層"
L["New Features"] = "新功能"
L["New Option"] = "新選項"
L["New Profile"] = "新設定檔"
L["New question"] = "新問題"
L["Newest First"] = "最新優先"
L["Next"] = "下一步"
L["Next Part"] = "下一部分"
L["Nickname"] = "暱稱"
L["Nickname Settings"] = "暱稱設定"
L["Nicknames"] = "暱稱"
L["Nicknames are account-wide — shared across every character and profile, on both Party and Raid."] = "暱稱為帳號共用——於每個角色與設定檔間共用，涵蓋隊伍與團隊。"
L["No"] = "否"
L["No %s effects configured."] = "未設定 %s 效果。"
L["No action selected"] = "未選擇動作"
L["No auto-profile is currently active or being edited."] = "目前沒有啟用中或正在編輯的自動設定檔。"
L["No B.net friends found."] = "找不到 B.net 好友。"
--[[Translation missing --]]
--[[ L["No bars"] = "No bars"--]] 
L["No bindings to clear."] = "沒有可清除的綁定。"
L["No Boss Debuffs"] = "無頭目減益效果"
L["no branch"] = "無分支"
--[[Translation missing --]]
--[[ L["No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."] = "No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."--]] 
L["No built-in wizards available yet. Check back after updates!"] = "目前尚無內建精靈，請於更新後再次查看！"
L["No categories selected"] = "未選擇任何分類"
L["No changelog available."] = "無可用的更新紀錄。"
L["No characters found."] = "找不到角色。"
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "尚無自訂精靈，點選「新增精靈」即可建立！"
L["No data to export"] = "無資料可匯出"
L["No default profile set"] = "未設定預設設定檔"
L["No dispel overlay is displayed."] = "不會顯示驅散覆蓋層。"
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Add one from a spell or a filter above.]=] ] = [=[No effects configured yet.
Add one from a spell or a filter above.]=]--]] 
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[尚未設定任何效果。
點擊「+ 新增指示器」開始設定。]=]
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[尚未設定效果。
請於上方選擇樣式以開始。]=]
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = "尚未設定任何視聽效果。請點選 “+ 新增指示器” 進行設定。"
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = "尚未設定任何效果。請於上方選擇樣式以開始設定。"
L["No filters available"] = "無可用的過濾器"
L["No filters linked yet"] = "尚未連結任何過濾器"
--[[Translation missing --]]
--[[ L["No frames are linked. Use Link Two Frames to link two."] = "No frames are linked. Use Link Two Frames to link two."--]] 
L["No group members found."] = "找不到隊伍成員"
L["No groups yet. Click '+ Add Group' to create one."] = "尚無群組。點擊「+新增群組」以建立一個。"
L["No item equipped"] = "未裝備物品"
L["No items yet"] = "尚無物品"
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[尚未建立版面配置群組。
點擊「+ 建立群組」開始設定。]=]
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[尚未建立任何佈局群組。
點選「+ 建立群組」開始使用。]=]
L["No layout set. Using global settings."] = "未設定版面。使用全域設定。"
L["No loadout detected"] = "未偵測到配置"
L["No macros match the current filter."] = "沒有法術符合目前的過濾器。"
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[尚無巨集。
點擊「+新增」以建立一個，或點擊「匯入」從 WoW 匯入。]=]
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[尚無巨集。
點擊「+ 新建」以建立，或點擊「匯入」以從 WoW 匯入。]=]
L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "找不到符合的文字元素。請嘗試其他過濾器，或點擊「+新增文字元素」。"
L["No members yet"] = "尚無成員"
L["No nickname rules yet. Add one above."] = "尚無暱稱規則。請在上方新增一項。"
L["No nicknames received yet."] = "尚未收到任何暱稱。"
L["No override matching \"%s\" on layout \"%s\"."] = "找不到符合「%s」的覆寫（版面「%s」）。"
--[[Translation missing --]]
--[[ L["No position settings"] = "No position settings"--]] 
L["No profile to export"] = "無設定檔可匯出"
L["No recent colors yet"] = "尚無最近使用的顏色"
L["No results found"] = "找不到結果"
L["No saved colors yet"] = "尚無已儲存的顏色"
L["No saved position to reset to."] = "無已儲存的位置可重置。"
L["No script to run."] = "沒有可執行的指令碼。"
L[ [=[No settings found.
Try different keywords.]=] ] = [=[找不到設定。
請嘗試不同的關鍵字。]=]
L[ [=[No settings found.
Try different keywords.]=] ] = [=[找不到設定。
請嘗試不同的關鍵字。]=]
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "未選擇音效檔案。請從下拉選單選擇音效，或輸入自訂路徑。"
L["No spells available for this class"] = "此職業沒有可用的法術"
L["No text elements yet. Click '+ Add Text Element' to create one."] = "尚無文字元素。點擊「+新增文字元素」以建立一個。"
L["No thanks"] = "不，謝謝"
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[未找到此專精可追蹤的法術。

你可使用上方的下拉選單選擇不同的專精。]=]
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[未找到此專精可追蹤的法術。

你可使用上方的下拉選單選擇不同的專精。]=]
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "尚未選擇精靈，請先前往「我的精靈」分頁選擇或建立精靈。"
L["Noisy category"] = "雜訊分類"
L["None"] = "無"
L["None (no clamping)"] = "無（不限制）"
L["None / Physical"] = "無 / 物理"
L["None active (using global settings)"] = "無啟用中項目（使用全域設定）"
--[[Translation missing --]]
--[[ L["Non-Player"] = "Non-Player"--]] 
L["Non-Player Debuffs"] = "玩家減益效果"
L["Normal"] = "標準"
L["Normal (BLEND)"] = "標準（BLEND）"
L["Normal Dispels"] = "一般驅散"
L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools 也能在 DandersFrames 框架上顯示暱稱。請選擇由哪一個決定此處顯示的名稱。"
L["Not available for Debuffs. Use Layout Groups instead."] = "不適用於減益效果。請改用版面群組。"
--[[Translation missing --]]
--[[ L["Not available on a Power Infusion Helper signal."] = "Not available on a Power Infusion Helper signal."--]] 
L["Not Available on Raid Frames"] = "不適用於團隊框架"
L["Not available while this effect has more than one condition group."] = "此效果擁有超過一個條件群組時不可用。"
L["Not Cancelable"] = "不可取消的增益"
--[[Translation missing --]]
--[[ L["Not everything is listed: a few controls and ordered lists are not tracked here."] = "Not everything is listed: a few controls and ordered lists are not tracked here."--]] 
--[[Translation missing --]]
--[[ L["Not for filters"] = "Not for filters"--]] 
L["Not in a raid group"] = "不在團隊中"
L["not in database"] = "不在資料庫中"
L["Not in use"] = "未使用"
--[[Translation missing --]]
--[[ L["Not Interruptible"] = "Not Interruptible"--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame has its own."] = "Not linked. Each frame has its own."--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame keeps its own setting."] = "Not linked. Each frame keeps its own setting."--]] 
--[[Translation missing --]]
--[[ L["Not needed"] = "Not needed"--]] 
L["Not Now"] = "現在不要"
--[[Translation missing --]]
--[[ L["Not reset: %s"] = "Not reset: %s"--]] 
L["Not Set"] = "未設定"
L["Not used yet — pick it on a page that shows auras"] = "尚未使用——請在顯示光環的頁面上選擇它"
L["Note"] = "備註"
L["Note: Cmd + Left Click unavailable on Mac"] = "注意：Command + 左鍵單擊在Mac上不可用"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "注意: 字型大小不會改變，請在各元素頁面中調整大小"
L["Note: Some imported spells may not work with your current class/spec"] = "注意：部分匯入的法術可能不適用於你目前的職業／專精"
L["Nothing is displayed for dispellable debuffs."] = "可驅散減益效果不會顯示任何內容。"
L["Nothing ticked — this indicator will not show."] = "未勾選任何項目——此指示器將不會顯示。"
L["Notice"] = "提示"
L["Notifications"] = "通知"
L["Notify me when a newer version is available"] = "有新版本時通知我"
L["Off"] = "關閉"
--[[Translation missing --]]
--[[ L["Off (Stretch)"] = "Off (Stretch)"--]] 
L["Off Mode"] = "關閉模式"
--[[Translation missing --]]
--[[ L["Off: the helper watches everyone. Your list is kept for next time."] = "Off: the helper watches everyone. Your list is kept for next time."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper works wherever you are."] = "Off: the helper works wherever you are."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper's effects only appear while your Power Infusion is off cooldown."] = "Off: the helper's effects only appear while your Power Infusion is off cooldown."--]] 
--[[Translation missing --]]
--[[ L["Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."] = "Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."--]] 
L["Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."] = "關閉：此光環共用框架的單一邊框。若有兩個光環都想使用，優先度較高者顯示。"
L["Offensive Cooldowns"] = "攻擊性冷卻技能"
L["Offline"] = "離線"
L["Offset X"] = "偏移 X"
L["Offset Y"] = "偏移 Y"
L["OK"] = "確定"
L["Okay"] = "確定"
L["Oldest First"] = "最舊優先"
--[[Translation missing --]]
--[[ L["On"] = "On"--]] 
--[[Translation missing --]]
--[[ L["On the Health Ring"] = "On the Health Ring"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar"] = "On Top of Health Bar"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."] = "On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."--]] 
L["On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."] = "開啟：此光環會與其他光環一同繪製自己的邊框。請為它們設定不同的內縮值，使其能夠並存而非互相覆蓋。"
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
L["Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."] = "「所有減益效果」會顯示所有減益效果：所有分類合併後仍會缺漏部分減益效果。"
L["Only changed settings will be saved"] = "僅有變更的設定會被儲存"
L["Only Dispellable Debuffs"] = "僅可驅散減益"
--[[Translation missing --]]
--[[ L["Only for position and direction."] = "Only for position and direction."--]] 
L["Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."] = "僅在「你」擔任坦克時標示仇恨。身為治療者或傷害輸出者時，此標示將完全關閉。"
--[[Translation missing --]]
--[[ L["Only in a Raid Group"] = "Only in a Raid Group"--]] 
L["Only My Buffs"] = "僅我的增益效果"
--[[Translation missing --]]
--[[ L["Only on My Frame"] = "Only on My Frame"--]] 
--[[Translation missing --]]
--[[ L["Only plays while the helper is showing."] = "Only plays while the helper is showing."--]] 
L["Only show buffs that you cast. Applies to all buff filters."] = "僅顯示你自己施放的增益效果。適用於所有增益效果過濾器。"
L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "僅顯示戰鬥中敵人的施法。過濾掉附近閒置怪物的施法。"
L["Only show other players' casts of these buffs."] = "僅顯示其他玩家施放的這些增益效果。"
L["Only show this effect for other players' casts of the buff."] = "僅在其他玩家施放此增益效果時顯示此效果。"
--[[Translation missing --]]
--[[ L["Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."] = "Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."--]] 
--[[Translation missing --]]
--[[ L["Only show this while the mouse is over the frame, fading in and out."] = "Only show this while the mouse is over the frame, fading in and out."--]] 
L["Only Show When Tanking"] = "僅在擔任坦克時顯示"
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[戰鬥中僅能編輯目前使用中的版面，
自動版面執行期間皆是如此。]=]
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[自動佈局運行期間，
只能編輯使用中的佈局。]=]
L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "只有施法者身上的光環可以列入黑名單。由於 Blizzard 的限制，目標身上的光環無法列入黑名單。"
--[[Translation missing --]]
--[[ L["Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."] = "Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only the current profile, %s, is reset. Your other profiles are untouched."] = "Only the current profile, %s, is reset. Your other profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only used when the frames wrap into more than one row"] = "Only used when the frames wrap into more than one row"--]] 
--[[Translation missing --]]
--[[ L["Only watch these players"] = "Only watch these players"--]] 
L["OOC"] = "戰鬥外"
L["OOR"] = "範圍外"
L["Opacity"] = "不透明度"
L["Opacity of every unit frame. Multiplies with the out-of-range and health fades."] = "所有單位框架的透明度。會與超出範圍及生命值淡出效果相乘。"
--[[Translation missing --]]
--[[ L["Open"] = "Open"--]] 
L["Open Aura Blacklist"] = "開啟光環黑名單"
L["Open Aura Designer"] = "開啟光環設計師"
L["Open Cast History"] = "開啟施法歷史"
L["Open Edit Mode"] = "開啟編輯模式"
L["Open edit mode to preview the Blizzard dispel overlay."] = "開啟編輯模式以預覽 Blizzard 驅散覆蓋層。"
--[[Translation missing --]]
--[[ L["Open it in the Filter Designer."] = "Open it in the Filter Designer."--]] 
L["Open Menu"] = "開啟選單"
L["Open Personal Targeted Spells"] = "開啟個人目標法術"
L["Open Settings"] = "開啟設定"
L["open settings"] = "開啟設定"
L["Open Settings Tab"] = "開啟設定分頁"
L["open the debug console page"] = "開啟除錯主控台頁面"
L["Open the Profiles tab to manage profiles"] = "前往設定檔分頁以管理設定檔"
L["Open this setting's own page and highlight it."] = "開啟此設定自己的頁面並將其高亮標示。"
L["Open Unit Menu"] = "開啟單位選單"
L["Open World"] = "開放世界"
L["Opens it in the Filter Designer, where you can change which auras it holds."] = "在過濾器設計師中開啟，你可以在此變更其包含的光環。"
L["Opens tab: %s"] = "開啟分頁：%s"
L["Option (Alt)"] = "Option（Alt）"
L["Option A"] = "選項 A"
L["Option B"] = "選項 B"
L["Options"] = "選項"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "選項：    [S] = 連結設定    [->] = 分支    [x] = 刪除"
L["or "] = "或"
L["OR"] = "或"
L["Or enter Icon ID:"] = "或輸入圖示編號："
L["Orange"] = "橘色"
L["Order & Limits"] = "順序與限制"
L["Order Applied"] = "套用順序"
L["Orientation"] = "方向"
L["Other"] = "其他"
L["Other (%d)"] = "其他（%d）"
--[[Translation missing --]]
--[[ L["Other characters using this profile switch to Default at their next login."] = "Other characters using this profile switch to Default at their next login."--]] 
L["Other debuffs Blizzard flags for raid frames."] = "Blizzard 為團隊框架標記的其他減益效果。"
L["Other Frames"] = "其他框架"
L["Others' Heals"] = "其他人的治療"
L["Others' Heals Color"] = "其他人的治療顏色"
L["Others Only"] = "僅其他人"
L["Out of Combat"] = "戰鬥外"
L["Out of combat"] = "戰鬥外"
L["Out of Combat Frame Fade"] = "戰鬥外框架淡出"
L["Out of Combat Only"] = "僅限戰鬥外"
L["Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."] = "戰鬥外時，滑鼠所在的框架會使用戰鬥中不透明度，讓你仍能閱讀並與其互動。"
L["Out of Range"] = "超出範圍"
--[[Translation missing --]]
--[[ L["Out of range and out of combat fading."] = "Out of range and out of combat fading."--]] 
L["Out of Range Text"] = "範圍外文字"
--[[Translation missing --]]
--[[ L["Outer"] = "Outer"--]] 
--[[Translation missing --]]
--[[ L["Outer: the portrait's side, on the edge away from the frame."] = "Outer: the portrait's side, on the edge away from the frame."--]] 
L["Outline"] = "外框"
L["Outlines the whole frame"] = "為整個框架加上外框"
--[[Translation missing --]]
--[[ L["Overflow (%)"] = "Overflow (%)"--]] 
--[[Translation missing --]]
--[[ L["overlap"] = "overlap"--]] 
L["Overlapping rule"] = "規則重疊"
L["Overlaps with \"%s\""] = "與「%s」重疊"
L["Overlaps with \"%s\" (%d-%d)"] = "與「%s」重疊（%d-%d）"
L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "與規則 %s 重疊。名稱重複時，清單中較上方的規則優先。"
L["Overlay (on health bar)"] = "覆蓋層（於生命值條上）"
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
L["Overlay Source"] = "覆蓋層來源"
L["Overridden"] = "已覆寫"
L["Overridden by Auto Layout"] = "已被自動佈局覆寫"
L["Overridden in this layout"] = "已在此佈局中覆寫"
L["Override active"] = "覆寫使用中"
L["Override Border"] = "覆寫邊框"
L["Override Details"] = "覆寫詳情"
L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "覆寫外掛的顯示語言。「自動」會跟隨你的 WoW 用戶端語言。翻譯由社群貢獻，可能尚不完整。"
L["Overriding inherited value"] = "覆寫繼承值"
L["Owner's Class Color"] = "主人的職業顏色"
--[[Translation missing --]]
--[[ L["Padding"] = "Padding"--]] 
--[[Translation missing --]]
--[[ L["Page Tips"] = "Page Tips"--]] 
L["Pain"] = "痛苦"
L["Paladin"] = "聖騎士"
--[[Translation missing --]]
--[[ L["Paladin Blessing"] = "Paladin Blessing"--]] 
L["Pandemic"] = "延續判定"
L["Pandemic Color"] = "延續判定顏色"
L["Parentheses  (name)"] = "括號  (name)"
--[[Translation missing --]]
--[[ L["Parse a string first."] = "Parse a string first."--]] 
L["Parse String"] = "解析字串"
--[[Translation missing --]]
--[[ L["Part"] = "Part"--]] 
L["Party"] = "隊伍"
L["PARTY"] = "隊伍"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[隊伍與團隊的 %s 設定已同步。
點擊以停止同步。]=]
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = "小隊 & 團隊的 %s 設定已進行同步。點選以停止同步。"
--[[Translation missing --]]
--[[ L["Party and raid frames: layout, bars, auras and indicators."] = "Party and raid frames: layout, bars, auras and indicators."--]] 
L["Party Frames"] = "隊伍框架"
L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = "隊伍框架目前已停用。在一般分頁中重新啟用隊伍並重新載入後，此處的變更才會套用。"
L["Party frames are disabled. Enable them in General settings to use party test mode."] = "隊伍框架已停用。請於一般設定中啟用後再使用隊伍測試模式。"
L[ [=[Party Frames
Drag to move]=] ] = [=[隊伍框架
拖曳以移動]=]
L["Party Pinned %d"] = "隊伍已釘選 %d"
L["Party Position"] = "隊伍位置"
L["Party Slot %d"] = "隊伍欄位 %d"
L["Party to Raid"] = "隊伍複製至團隊"
L["Party: %s"] = "小隊：%s"
L["Party-only feature"] = "僅限隊伍功能"
L["Paste a filter string to import:"] = "貼上過濾器字串以匯入："
L["Paste a profile string to import:"] = "貼上設定檔字串以匯入："
--[[Translation missing --]]
--[[ L["Paste a string first."] = "Paste a string first."--]] 
--[[Translation missing --]]
--[[ L["Paste any DandersFrames string: a profile, a click-cast profile or a filter."] = "Paste any DandersFrames string: a profile, a click-cast profile or a filter."--]] 
L["Paste string above, then Parse"] = "在上方貼上字串，然後解析"
L["Paste the wizard export string below:"] = "請於下方貼上精靈匯出字串："
L["Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."] = "路徑為相對於你的 WoW 資料夾，且必須以 Interface\\\\ 開頭。貼上完整路徑也可運作——「Interface」之前的部分會被移除。留空則使用 DF 圖示。"
L["Pattern:"] = "模式："
L["Pending Text"] = "待處理文字"
L["Per-aura overrides"] = "每個光環的個別覆寫"
L["Percent"] = "百分比"
L["Percentage"] = "百分比"
L["Performance"] = "效能優先"
L["Permanent Mover"] = "永久移動器"
L["Per-setting reset is not available for Aura Designer"] = "光環編輯器不支援個別設定重置"
L["Persist (sec)"] = "持續 (秒)"
L["Persist (seconds)"] = "持續（秒）"
L["Personal Targeted"] = "個人鎖定"
L["Personal Targeted Spells"] = "個人鎖定法術"
L["Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"] = "個人鎖定法術：施放偵測、目標變更，以及施放被略過的原因"
--[[Translation missing --]]
--[[ L["PET"] = "PET"--]] 
--[[Translation missing --]]
--[[ L["Pet"] = "Pet"--]] 
L["Pet Buffs"] = "寵物增益效果"
L["Pet frame lifecycle and visibility"] = "寵物框架生命週期與可見性"
L["Pet Frame Settings"] = "寵物框架設定"
L["Pet Frames"] = "寵物框架"
L["Pet frames are grouped together in a separate container."] = "寵物框架會集中於獨立的容器中。"
L["Pet frames are positioned relative to their owner's frame."] = "寵物框架的位置相對於其擁有者的框架。"
L["Pet Spacing"] = "寵物間距"
L["Phased"] = "被移相"
L["Phased Icon"] = "被移相圖示"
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
L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "在下方為此版面選擇文字設計師預設。「繼承（全域）」會跟隨你的全域預設。"
L["Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "在下方為此版面選擇文字設計師範本。「繼承（全域）」會跟隨你的全域範本。"
L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "在下方為此版面選擇光環設計師預設。「繼承（全域）」會跟隨你的全域預設。"
L["Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "在下方為此版面選擇光環設計師範本。「繼承（全域）」會跟隨你的全域範本。"
--[[Translation missing --]]
--[[ L["Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."] = "Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."--]] 
--[[Translation missing --]]
--[[ L["Pick two frames, then Link."] = "Pick two frames, then Link."--]] 
L["Picked setting: %s%s%s from tab %s%s%s"] = "已選取設定：%s%s%s（來自分頁 %s%s%s）"
--[[Translation missing --]]
--[[ L["Pill"] = "Pill"--]] 
--[[Translation missing --]]
--[[ L["Pin"] = "Pin"--]] 
--[[Translation missing --]]
--[[ L["Pin settings in popout"] = "Pin settings in popout"--]] 
L["Ping Icon"] = "指示圖示"
--[[Translation missing --]]
--[[ L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=]--]] 
L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[團隊中的指示圖示需要在背景執行隱藏的 Blizzard 團隊框架。需重新載入介面才能套用此設定。

要立即重新載入嗎？]=]
L["Pinned"] = "已釘選"
L["pinned"] = "已釘選"
L["Pinned %d"] = "已釘選 %d"
L["Pinned Frames"] = "釘選框架"
L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "釘選框架為隊伍／團隊功能。保持開啟可在競技場與戰場中將其隱藏，因為頻繁的單位變化可能影響效能。適用於隊伍與團隊的釘選集合。"
L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "釘選框架以你的隊伍或團隊框架為基礎——請在下方選擇其一。變更任何設定即可為這些框架覆寫該設定；使用覆寫設定旁的重置按鈕可將其還原為繼承值。"
L["Pinned frames init, layout changes, boss handler, test mode"] = "釘選框架初始化、版面變更、頭目處理器、測試模式"
L["Pinned Units"] = "釘選單位"
L["Pip Color"] = "資源點顏色"
--[[Translation missing --]]
--[[ L["Pip Gap"] = "Pip Gap"--]] 
L["Pip Height"] = "資源點高度"
--[[Translation missing --]]
--[[ L["Pips"] = "Pips"--]] 
--[[Translation missing --]]
--[[ L["Pixel-Perfect"] = "Pixel-Perfect"--]] 
L["Pixel-Perfect Scaling"] = "像素完美縮放"
L["Place %s at %s"] = "將 %s 放置於 %s"
L["Placed"] = "已放置"
L["PLACED ON FRAME"] = "已放置於框體上"
L["Placed on the Frame"] = "放置於框架上"
--[[Translation missing --]]
--[[ L["Placement"] = "Placement"--]] 
L["PLACEMENT"] = "放置"
L["Play Once"] = "播放一次"
L["Play when the buff is applied"] = "施放增益效果時播放"
--[[Translation missing --]]
--[[ L["Player"] = "Player"--]] 
--[[Translation missing --]]
--[[ L["PLAYER"] = "PLAYER"--]] 
--[[Translation missing --]]
--[[ L["Player (in raid)"] = "Player (in raid)"--]] 
--[[Translation missing --]]
--[[ L["Player and Target show different icons (resting, combat, leader)."] = "Player and Target show different icons (resting, combat, leader)."--]] 
L["Player Dispellable"] = "玩家可驅散"
L["Player Frames"] = "玩家框架"
L["Player Range"] = "玩家人數範圍"
--[[Translation missing --]]
--[[ L["Player, target, target of target, focus, pet and boss frames."] = "Player, target, target of target, focus, pet and boss frames."--]] 
--[[Translation missing --]]
--[[ L["Players"] = "Players"--]] 
L["Players Grow From"] = "玩家增長方向"
L["Players Per Column"] = "每欄玩家數"
L["Players Per Row"] = "每列玩家數"
L["Players stack horizontally, groups grow top-to-bottom."] = "玩家水平排列，群組由上至下增長。"
L["Players stack vertically, groups grow left-to-right."] = "玩家垂直排列，群組由左至右增長。"
L["Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."] = "你自行新增的玩家（拖曳、職責按鈕，或新增離線玩家）將永遠保持釘選。此設定僅影響依職責自動新增的成員：開啟可在他們離線或離開群組後保留，關閉則會將其從集合中移除。"
L["Plays a sound. Nothing changes on the frame."] = "播放音效，框架上不會有任何變化。"
--[[Translation missing --]]
--[[ L["Plays your chosen sound when a group member's cooldown makes them worth infusing."] = "Plays your chosen sound when a group member's cooldown makes them worth infusing."--]] 
L["Please enter a macro name"] = "請輸入巨集名稱"
L["Please enter a profile name."] = "請輸入設定檔名稱。"
L["Please enter a spell name"] = "請輸入法術名稱"
L["Please enter macro text"] = "請輸入巨集文字"
L["Please select an action!"] = "請選擇一個動作!"
L["Please set a binding key first."] = "請先設定綁定按鍵。"
L["Poison"] = "毒素"
--[[Translation missing --]]
--[[ L["Poison debuffs, whoever can dispel them."] = "Poison debuffs, whoever can dispel them."--]] 
L["Popup and dialog config errors"] = "彈出視窗與對話框設定錯誤"
--[[Translation missing --]]
--[[ L["Portrait"] = "Portrait"--]] 
--[[Translation missing --]]
--[[ L["Portrait Alpha"] = "Portrait Alpha"--]] 
--[[Translation missing --]]
--[[ L["Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."] = "Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."--]] 
L["Position"] = "位置"
L["Position & anchors"] = "位置與錨點"
--[[Translation missing --]]
--[[ L["Position & Direction"] = "Position & Direction"--]] 
L["Position managed by: %s"] = "位置由 %s 管理"
--[[Translation missing --]]
--[[ L["position mirrored"] = "position mirrored"--]] 
--[[Translation missing --]]
--[[ L["position mirrored, size and style shared"] = "position mirrored, size and style shared"--]] 
L["Position Overridden"] = "位置已覆寫"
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
L["Power Bar Alpha"] = "資源條透明度"
L["Power Bar Color"] = "資源條顏色"
L["Power Bar Height"] = "資源條高度"
L["Power Deficit"] = "能量缺額"
L["Power Externals"] = "外部能量"
--[[Translation missing --]]
--[[ L["Power Infusion"] = "Power Infusion"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion Helper"] = "Power Infusion Helper"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion, their cooldown, or one per cooldown they have up."] = "Power Infusion, their cooldown, or one per cooldown they have up."--]] 
L["Power Type"] = "能量類型"
L["Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."] = "「能量類型」讓每種資源擁有自己的遊戲顏色——藍色法力、黃色能量、紅色怒氣。「職業」則以單位的職業為每條長條上色，「自訂」則對所有人使用單一固定顏色。"
L["Power Type String"] = "能量類型字串"
L["Power Word: Fortitude (Priest)"] = "真言術：堅韌（牧師）"
L["Pre-configure players before they join the group"] = "在玩家加入群組前預先設定"
L["Prefix"] = "前綴"
L["Preset:"] = "預設："
--[[Translation missing --]]
--[[ L["Preset: %s"] = "Preset: %s"--]] 
--[[Translation missing --]]
--[[ L["Presets"] = "Presets"--]] 
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[按下任意按鍵、滑鼠按鈕或滾輪
（可搭配修飾鍵）]=]
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[按任意鍵、滑鼠按鈕或滾輪
(可配合修飾鍵)]=]
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "按 Ctrl+A 全選，再按 Ctrl+C 複製"
L["Press Ctrl+C to copy, then Escape to close"] = "按 Ctrl+C 複製，然後按 Escape 關閉"
L["Press Ctrl+C to copy:"] = "按 Ctrl+C 複製："
L["Press key/click/scroll..."] = "按下按鍵／點擊／滾輪..."
L["Preview"] = "預覽"
--[[Translation missing --]]
--[[ L["Preview Frames"] = "Preview Frames"--]] 
L["Preview placeholder (visual mockup)"] = "預覽佔位（視覺示意）"
L["Preview Scale"] = "預覽縮放"
L["Preview Sound"] = "預覽音效"
L["Preview:"] = "預覽："
L["Priest"] = "牧師"
L["Priority"] = "優先度"
L["Priority Debuffs"] = "優先減益效果"
L["Priority:"] = "優先度："
L["Private Aura Dispel Overlay"] = "私有光環驅散覆蓋層"
L["Private Aura Dispels"] = "私有光環驅散"
L["Private Aura Overlay Setup"] = "私密光環覆蓋層設定"
L["Proc"] = "觸發"
L["Proc Start Flash"] = "觸發起始閃光"
--[[Translation missing --]]
--[[ L["Profile"] = "Profile"--]] 
L["Profile \"%s\" has no overrides."] = "設定檔「%s」沒有任何覆寫。"
L["Profile '%s' already exists."] = "設定檔「%s」已存在。"
L["Profile '%s' does not exist."] = "設定檔「%s」不存在。"
L["Profile Actions"] = "設定檔動作"
L["Profile imported successfully!"] = "設定檔匯入成功！"
L["Profile imported: %s"] = "已匯入設定檔：%s"
L["Profile load, save, switch, full refresh"] = "設定檔載入、儲存、切換、完整重新整理"
L["Profile matched to loadout"] = "設定檔已符合配置"
L["Profile Name"] = "設定檔名稱"
L["Profile not found"] = "找不到設定檔"
--[[Translation missing --]]
--[[ L["Profile reset to defaults: %s"] = "Profile reset to defaults: %s"--]] 
L["Profile Settings"] = "設定檔設定"
L["Profile switch to '%s' queued (in combat)"] = "切換至設定檔「%s」已排入佇列（戰鬥中）"
L["Profile:"] = "設定檔："
L["Profile: %s"] = "設定檔：%s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[設定檔：%s%s%s
%s%d 個相容%s   %s%d 個不相容%s   %s%d 個總計%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[設定檔：%s%s%s
%s%d 相容%s   %s%d 不相容%s   %s%d 共%s]=]
L["Profiles"] = "設定檔"
--[[Translation missing --]]
--[[ L["Profiles From Another Game Version"] = "Profiles From Another Game Version"--]] 
L["Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."] = "設定檔同時包含隊伍與團隊設定。無論上方選擇哪個模式分頁，匯出與匯入一律對整個設定檔生效。使用各欄中的「匯出範圍」與「匯入範圍」核取方塊來選擇要包含哪個模式的設定。"
--[[Translation missing --]]
--[[ L["Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."] = "Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."--]] 
L["Pull Timer"] = "拉怪計時器"
L["Pull Timer Duration"] = "拉怪計時器持續秒數"
L["Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."] = "將邊框向內拉（正值）或向外推（負值），以邊緣為基準。粗細決定線條的粗細程度，內縮決定其距邊緣的距離，偏移則使整個邊框橫向滑動。"
L["Pulsate"] = "脈動"
L["Pulsate Backing Frame"] = "背景框架脈動"
L["Pulsate Border"] = "脈衝邊框"
L["Pulse"] = "脈衝"
L["Pulse Animation"] = "脈衝動畫"
L["Pulse Overlay"] = "脈動覆蓋層"
L["Pulses the highlight in and out instead of holding it steady."] = "使高亮效果脈動閃爍，而非保持恆定顯示。"
--[[Translation missing --]]
--[[ L["Purgeable"] = "Purgeable"--]] 
L["Purple"] = "紫色"
L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "在即將被敵人攻擊的隊伍成員身上顯示圖示，讓你能對即將到來的危險做出反應。其運作方式為依職業、職責、種族與性別，將敵人的目標與你的隊伍進行比對。"
--[[Translation missing --]]
--[[ L["PvP Icon"] = "PvP Icon"--]] 
--[[Translation missing --]]
--[[ L["Quarter"] = "Quarter"--]] 
L["Question"] = "問題"
L["Question:"] = "問題："
L["Quick Bind"] = "快速綁定"
L["Quick Bind Mode"] = "快速綁定模式"
L["Quick Macro"] = "快速巨集"
L["Quick Macro Builder"] = "快速巨集建構器"
L["QUICK PRESETS"] = "快速預設"
L["Quick Switch CC Profile"] = "快速切換點擊施法設定檔"
L["Quick Switch Profile"] = "快速切換設定檔"
L["Race"] = "種族"
L["Race / Level / Faction"] = "種族／等級／陣營"
L["Racial"] = "種族天賦"
L["Racials"] = "種族天賦"
L["Rage"] = "憤怒"
L["Raid"] = "團隊"
L["RAID"] = "團隊"
L["Raid Auto Layouts"] = "團隊自動版面"
L["Raid Buffs"] = "團隊增益效果"
L["Raid container position writes (jumping/stuck-position bug)"] = "團隊容器位置寫入（跳動／卡住位置的錯誤）"
L["Raid Cooldowns"] = "團隊冷卻技能"
L["Raid Debuffs"] = "團隊減益效果"
L["Raid Frames"] = "團隊框架"
L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "團隊框架目前已停用。在一般分頁中重新啟用團隊並重新載入後，此處的變更才會套用。"
L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "團隊框架已停用。請於一般設定中啟用後再使用團隊測試模式。"
L["Raid frames centered."] = "團隊框架已置中。"
L["Raid Group %d"] = "團隊群組 %d"
L["Raid Group %d (header)"] = "團隊群組 %d（標頭）"
L["Raid Group Labels"] = "團隊群組標籤"
L["Raid In Combat"] = "團隊戰鬥中"
L["Raid Layout Mode"] = "團隊版面模式"
L["Raid Pinned %d"] = "團隊已釘選 %d"
L["Raid Position"] = "團隊位置"
L["Raid position reset."] = "團隊位置已重置。"
L["Raid Role (MT/MA)"] = "團隊角色 (MT/MA)"
L["Raid Role Icon (MT/MA)"] = "團隊職責圖示（MT/MA）"
L["Raid Slot %d"] = "團隊欄位 %d"
L["Raid Target Icon"] = "團隊標記圖示"
L["Raid to Party"] = "團隊複製至隊伍"
L["Raid/Party"] = "團隊／隊伍"
L["Raid: %s"] = "團隊：%s"
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[團隊：群組版面在各群組內排序。
扁平網格版面則將所有玩家一起排序。]=]
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[團隊: 分組佈局在每組內排序。
平鋪網格佈局對所有玩家一起排序。]=]
L["Raids"] = "團隊"
L["Raids, battlegrounds (1-40)"] = "團隊、戰場（1-40）"
L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "若覆蓋層在矮寬型框架上被框架文字遮擋，請提高層級或框架層級。"
L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "若頭目減益效果圖示在小尺寸圖示下顯示於框架後方，請將其提高至 HIGH。"
--[[Translation missing --]]
--[[ L["Range"] = "Range"--]] 
L["Range Check Interval"] = "距離檢查間隔"
L["Range Check Spell"] = "距離檢查法術"
L["Range fading checks and cache decisions"] = "距離淡出檢查與快取判斷"
L["Ranged DPS"] = "遠程傷害輸出"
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
L["Ready Check"] = "準備確認"
L["Ready Check Icon"] = "準備確認圖示"
--[[Translation missing --]]
--[[ L["Ready to add"] = "Ready to add"--]] 
L["Ready to copy"] = "可供複製"
L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "從你目前內建的名稱、生命值與狀態文字重建元件清單。此動作會取代此模式下所有現有的文字設計師元件。"
L["Received Nicknames"] = "已收到的暱稱"
L["Received nicknames"] = "已收到的暱稱"
L["Received only"] = "僅限已收到"
L["Recent"] = "最近使用"
L["Recolours the frame background"] = "為框架背景重新著色"
L["Recolours the frame itself"] = "為框架本身重新著色"
L["Recolours the health bar"] = "為生命值條重新著色"
L["Recolours the health numbers"] = "為生命值數字重新著色"
L["Recolours the player's name"] = "為玩家名稱重新著色"
L["Recommendation:"] = "建議："
L["Recommended"] = "建議"
L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "建議：啟用「所有減益效果」以檢視所有相關減益效果，對治療者尤其重要。"
L["Recovered %d raid settings from interrupted auto layout editing session."] = "已從中斷的自動版面編輯工作階段恢復 %d 項團隊設定。"
L["Red"] = "紅色"
L["Red X"] = "紅色 X"
--[[Translation missing --]]
--[[ L["Redid: %s"] = "Redid: %s"--]] 
--[[Translation missing --]]
--[[ L["Redo"] = "Redo"--]] 
L["Reduced Max Health"] = "最大生命值降低"
L["Refresh"] = "重新整理"
L["Reload"] = "重新載入"
L["Reload & Disable Blizzard Party"] = "重新載入並停用 Blizzard 隊伍"
L["Reload & Disable Blizzard Raid"] = "重新載入並停用 Blizzard 團隊"
L["Reload & Enable Blizzard Party"] = "重新載入並啟用 Blizzard 隊伍"
L["Reload & Enable Blizzard Raid"] = "重新載入並啟用 Blizzard 團隊"
L["Reload Later"] = "稍後重新載入"
L["Reload Now"] = "立即重新載入"
L["Reload Required"] = "需要重新載入"
L["Reload separators and init confirmation"] = "重新載入分隔線與初始化確認"
--[[Translation missing --]]
--[[ L["Reload to finish turning on Unit Frames."] = "Reload to finish turning on Unit Frames."--]] 
L["Reload UI"] = "重新載入介面"
--[[Translation missing --]]
--[[ L["Remaining"] = "Remaining"--]] 
--[[Translation missing --]]
--[[ L["Remaining / Total"] = "Remaining / Total"--]] 
L["Remove"] = "移除"
L["Remove all bindings from the current profile."] = "移除目前設定檔的所有綁定。"
L["Remove Offline"] = "移除離線玩家"
L["Remove Pinned Set"] = "移除釘選集合"
--[[Translation missing --]]
--[[ L["Remove this bar."] = "Remove this bar."--]] 
L["Remove this condition group."] = "移除此條件群組。"
L["Remove this pinned set? Its members and settings will be lost."] = "移除此釘選集合？其成員與設定將會遺失。"
--[[Translation missing --]]
--[[ L["Remove this ring."] = "Remove this ring."--]] 
L["Remove this stop"] = "移除此停駐點"
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "移除此自動佈局中所有光環編輯器覆寫，使其恢復與你的全域設定檔一致。"
--[[Translation missing --]]
--[[ L["Removes this link. Both frames keep the settings they have now. Nothing is reset."] = "Removes this link. Both frames keep the settings they have now. Nothing is reset."--]] 
L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."] = "將此集合中已釘選的成員從你的主要隊伍／團隊框架中移除，使其僅顯示於釘選集合中。此設定僅在戰鬥外套用，你的框架排序設定將維持不變。"
--[[Translation missing --]]
--[[ L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."--]] 
L["Removes your player frame from the DandersFrames party display."] = "將你的玩家框架從 DandersFrames 隊伍顯示中移除。"
L["Rename"] = "重新命名"
--[[Translation missing --]]
--[[ L["Rename Current Profile"] = "Rename Current Profile"--]] 
L["Rename filter:"] = "重新命名過濾器："
L["Rename preset:"] = "重新命名預設："
L["Rename Profile"] = "重新命名設定檔"
L["Rename template:"] = "重新命名範本："
--[[Translation missing --]]
--[[ L["Renamed profile '%s' to '%s'."] = "Renamed profile '%s' to '%s'."--]] 
L["Renamed profile: %s → %s"] = "已重新命名設定檔：%s → %s"
L["Rendering"] = "渲染"
L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "以帶符號距離場平滑處理渲染文字，使任何大小下邊緣都更銳利。僅適用於「無」與「外框」樣式（不適用於單色、粗體或陰影）。"
L["Replace"] = "取代"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "以 DandersFrames 顏色選擇器取代 Blizzard 的顏色選擇器，適用於此外掛。"
L["Replace Buffs"] = "取代增益效果"
L["Replace character names with custom nicknames on party and raid frames."] = "以自訂暱稱取代隊伍與團隊框架上的角色名稱。"
L["Request"] = "請求"
L["Res + Mass"] = "復活＋大量"
L["Res + Mass + Combat"] = "復活＋大量＋戰鬥"
L["Reset"] = "重置"
L["Reset %d %s settings to defaults."] = "已將 %d 項 %s 設定重置為預設值。"
L["Reset %s settings on %s mode to defaults. Other settings are not affected."] = "將 %s 模式的 %s 設定重置為預設值。不影響其他設定。"
L["Reset %s settings to defaults. This cannot be undone."] = "將 %s 設定重置為預設值。此動作無法復原。"
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=]--]] 
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[是否要將 %s 設定重置為預設值？

%s

此動作無法復原。]=]
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=]--]] 
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[是否要將 %s 設定重置為預設值？

此動作無法復原。]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[是否要將 %s 設定重置為預設值？

此動作僅影響目前 %s 模式下的 %s 設定。此動作無法復原。]=]
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[是否要將 %s 設定重置為預設值？

%s

此動作無法復原。]=]
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[是否要將 %s 設定重置為預設值？

此動作無法復原。]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[是否要將 %s 設定重置為預設值？

此動作僅影響目前 %s 模式下的 %s 設定。此動作無法復原。]=]
--[[Translation missing --]]
--[[ L["Reset %s?"] = "Reset %s?"--]] 
L["Reset All Aura Configs"] = "重置所有光環設定"
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[是否要將所有光環設定重置為預設值？

此動作無法復原。]=]
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[是否要將所有光環設定重置為預設值？

此動作無法復原。]=]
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

%sThis cannot be undone.%s]=] ] = [=[是否要將所有綁定重置為預設值？

這將設定為：
• 左鍵 = 選取單位
• 右鍵 = 開啟選單

%s此動作無法復原。%s]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = "確認將所有綁定重置為預設？這將會變為：左鍵單擊 = 目標單位 • 右鍵單擊 = 開啟選單。%s此操作不可撤銷。%s"
L["Reset All to Default"] = "全部重置為預設值"
L["Reset Aura Designer to Global"] = "將光環編輯器重置為全域設定"
L["Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."] = "綁定已重置為預設值（目標＋選單）。已移除 %d 項自訂綁定。"
L["Reset Border to Inherited"] = "將邊框重置為繼承值"
L["Reset Colors to Default"] = "將顏色重置為預設值"
--[[Translation missing --]]
--[[ L[ [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=] ] = [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=]--]] 
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[是否要將目前設定檔重置為預設值？
這將同時重置隊伍與團隊設定。]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[要將目前設定檔重置為預設值嗎？
這將同時重置小隊與團隊設定。]=]
L["Reset Page"] = "重置頁面"
L["reset party + raid profiles to defaults"] = "將隊伍＋團隊設定檔重置為預設值"
L["Reset Position"] = "重置位置"
L["Reset Position to Global"] = "將位置重置為全域"
L["Reset Profile to Defaults"] = "將設定檔重置為預設值"
L["reset settings window size/position"] = "重置設定視窗大小／位置"
L["Reset this setting to its global value."] = "將此設定重置為全域值。"
L["Reset to Default"] = "重置為預設值"
L["Reset to Defaults"] = "重置為預設值"
L["Reset to Global"] = "重置為全域值"
L["Reset to Global Order"] = "重置為全域順序"
L["Reset to inherited value"] = "重置為繼承值"
L["Reset: %s"] = "重置：%s"
--[[Translation missing --]]
--[[ L["Resolve"] = "Resolve"--]] 
L["Resource Bar"] = "資源條"
L["Resource Bar Settings"] = "資源條設定"
L["Resource Colors"] = "資源顏色"
L["Rested Indicator"] = "飽食指示"
--[[Translation missing --]]
--[[ L["Resting Icon"] = "Resting Icon"--]] 
L["Restore this filter's spell list to its defaults. Other filters are not affected."] = "將此過濾器的法術清單還原為預設值。不影響其他過濾器。"
--[[Translation missing --]]
--[[ L["Result"] = "Result"--]] 
L["Result: %s"] = "結果：%s"
L["Resurrection"] = "復活"
L["Resurrection Icon"] = "復活圖示"
L["Resurrection Icon Tooltips"] = "復活圖示提示框"
L["Resurrection Incoming"] = "復活進行中"
L["Resurrection Pending"] = "復活待接受"
L["Reverse Fill"] = "反轉填色"
L["Reverse Fill Direction"] = "反轉填色方向"
L["Reverse Order"] = "反轉順序"
L["Reverse Overlay Fill"] = "反轉覆蓋層填色方向"
L["Reverse Position"] = "反轉位置"
L["Reverse the sort direction."] = "反轉排序方向。"
L["Right"] = "右"
L["Right Click"] = "右鍵"
L["Right Edge"] = "右緣"
L["Right Edge is not available in the Blizzard API."] = "右緣在 Blizzard API 中不可用。"
L["Right of Health Bar"] = "生命條右側"
L["Right of Owner"] = "擁有者右側"
L["Right of Party"] = "隊伍右側"
L["Right of Raid"] = "團隊右側"
L["Right to Left"] = "由右至左"
L["Right-click"] = "右鍵點擊"
L["Right-click to delete"] = "右鍵點擊以刪除"
L["Right-click to save"] = "右鍵點擊以儲存"
L["Right-Click:"] = "右鍵："
L["Right-click: Edit/View"] = "右鍵：編輯／檢視"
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
L["Ripple"] = "漣漪"
L["Rogue"] = "盜賊"
L["Role"] = "職責"
L["Role Colors"] = "職責顏色"
L["Role Debuffs"] = "職責減益效果"
L["Role Icon"] = "職責圖示"
L["Role icon show/hide decisions and combat transitions"] = "職責圖示顯示／隱藏判斷與戰鬥狀態轉換"
L["Role Priority"] = "職責優先度"
--[[Translation missing --]]
--[[ L["Roles"] = "Roles"--]] 
--[[Translation missing --]]
--[[ L["Rounded Box"] = "Rounded Box"--]] 
--[[Translation missing --]]
--[[ L["Rounded Corners"] = "Rounded Corners"--]] 
L["Row Spacing"] = "列間距"
L["Rows"] = "列數"
L["Rows Grow From"] = "列增長方向"
L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "規則 #%d（%s）在清單中位置較高且已符合這些名稱，因此此規則永遠不會套用。請將其移至 #%d 之上以使用。"
L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "規則會由上至下檢查——第一個符合名稱者優先。拖曳列的把手可變更優先順序。"
L["Run"] = "執行"
L["Run %s again to turn this off."] = "再次執行 %s 以關閉此項。"
L["Run Overlay Setup Wizard"] = "執行覆蓋層設定精靈"
L["Run Script"] = "執行指令碼"
L["Run Setup Wizard"] = "執行精靈"
L["Runic Power"] = "符文能量"
L["Runtime"] = "執行時間"
L["Runtime: %s"] = "執行時間：%s"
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
L["Save"] = "儲存"
L["Save & Close"] = "儲存並關閉"
L["Save Anyway"] = "仍要儲存"
L["Save Changes"] = "儲存變更"
L["Saved"] = "已儲存"
L["Saved Nicknames"] = "已儲存的暱稱"
L["Saved nicknames"] = "已儲存的暱稱"
L["Scale"] = "縮放"
--[[Translation missing --]]
--[[ L["Scale the settings window."] = "Scale the settings window."--]] 
L["Screen (Free)"] = "畫面（自由）"
L["Script executed successfully."] = "指令碼執行成功。"
L["Script Runner"] = "指令碼執行器"
L["Scroll Down"] = "向下捲動"
L["Scroll Up"] = "向上捲動"
--[[Translation missing --]]
--[[ L["Search every setting..."] = "Search every setting..."--]] 
L["Search fonts..."] = "搜尋字型..."
L["Search Results"] = "搜尋結果"
L["Search sounds..."] = "搜尋音效..."
L["Search spells..."] = "搜尋法術..."
L["Search textures..."] = "搜尋材質..."
L["Search unavailable during combat"] = "戰鬥中無法搜尋"
L["Search..."] = "搜尋..."
--[[Translation missing --]]
--[[ L["Second frame"] = "Second frame"--]] 
L["Seconds"] = "秒"
L["Secure header creation, attributes and re-anchoring"] = "安全標頭建立、屬性與重新錨定"
L["Secure position handler trigger and snippet runs"] = "安全位置處理器觸發與程式片段執行"
L["Secure sort handler, snippets and frame registration"] = "安全排序處理器、程式片段與框架註冊"
L["See Also:"] = "另請參閱："
L["Segment Reveal"] = "分段顯現"
--[[Translation missing --]]
--[[ L["Select"] = "Select"--]] 
L["Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."] = "選擇一項減益效果以將其從此列隱藏。這些是遊戲允許我們隱藏的唯一減益效果。"
L["Select a destination"] = "選擇目的地"
--[[Translation missing --]]
--[[ L["Select a filter"] = "Select a filter"--]] 
L["Select a spell"] = "選擇一個法術"
L["Select a step to edit"] = "選擇要編輯的步驟"
L["Select All Text"] = "全選文字"
L["Select any tab"] = "選擇任一分頁"
L["Select Class"] = "選擇職業"
L["Select indicator..."] = "選擇指示器..."
L["Select or create a wizard"] = "選擇或建立精靈"
L["Select trigger for %s"] = "為 %s 選擇觸發條件"
L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."] = "選擇用於距離檢查的法術。「自動」會使用你專精的預設治療／友方法術。"
L["Select..."] = "選擇..."
L["Selected filters are combined — a buff matching any of them is shown."] = "已選擇的過濾器會被合併——符合其中任一項的增益效果都會顯示。"
L["Selected: %d"] = "已選擇：%d"
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[選擇一個選項將停用其他外掛
並重新載入你的介面。]=]
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[選擇一個選項將禁用其他插件
並重新載入你的介面。]=]
L["Selection"] = "選取"
L["Selection Highlight"] = "選取高亮"
L["Selection Settings"] = "選取設定"
--[[Translation missing --]]
--[[ L["Selection, hover, aggro and threat highlights."] = "Selection, hover, aggro and threat highlights."--]] 
L["Self"] = "自己"
L["Self Position"] = "自己的位置"
L["Self-Target Color"] = "自我目標顏色"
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
L["Separate Combat Fade"] = "獨立戰鬥淡出"
L["Separate In-Combat Fade"] = "戰鬥中獨立淡出"
L["Separate Melee & Ranged DPS"] = "分開近戰與遠程傷害輸出"
L["Separate Pet Group"] = "獨立寵物群組"
L["Separator"] = "分隔線"
--[[Translation missing --]]
--[[ L["Set 3D Portrait to 3D Model to change this."] = "Set 3D Portrait to 3D Model to change this."--]] 
L["Set a font and outline style, then click Apply to update ALL text elements."] = "設定字型與外框樣式，然後點擊套用以更新所有文字元件。"
--[[Translation missing --]]
--[[ L["Set by the active auto layout"] = "Set by the active auto layout"--]] 
--[[Translation missing --]]
--[[ L["Set by this auto layout"] = "Set by this auto layout"--]] 
L["Set Focus"] = "設定專注"
--[[Translation missing --]]
--[[ L["Set for this pinned set"] = "Set for this pinned set"--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Bars to change this."] = "Set Frame Style to Bars to change this."--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Ring to change this."] = "Set Frame Style to Ring to change this."--]] 
L["Set per indicator. Can't blend colors — always steps."] = "依各指示器個別設定，無法混合顏色——一律為階梯式變化。"
L["Set the per-dispel-type colours on the %s."] = "在 %s 上設定各驅散類型的顏色。"
--[[Translation missing --]]
--[[ L["Set up its Triggers, then add effects the same way as any other pool."] = "Set up its Triggers, then add effects the same way as any other pool."--]] 
L["Set up separately for each specialization."] = "分別為每個專精設定。"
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
L["Settings Font"] = "設定字型"
L["Settings Font Outline"] = "設定字型外框"
L["Settings on this page apply globally — changes persist across both the Party and Raid sections."] = "此頁面的設定為全域套用——變更會同時保留於隊伍與團隊兩個部分。"
L["Settings Panel Appearance"] = "設定面板外觀"
L["Settings search: breadcrumb resolution and navigation failures"] = "設定搜尋：路徑解析與導覽失敗"
--[[Translation missing --]]
--[[ L["Settings that start out different on each frame."] = "Settings that start out different on each frame."--]] 
L["Settings to Apply"] = "要套用的設定"
L["Settings to include"] = "要包含的設定"
L["Settings window internals — slider drag paths, relayout"] = "設定視窗內部——滑桿拖曳路徑、重新排版"
L["Setup"] = "設置"
--[[Translation missing --]]
--[[ L["Setup wizard strings are no longer supported."] = "Setup wizard strings are no longer supported."--]] 
L["Setup Wizards"] = "設定精靈"
L["Shadow"] = "陰影"
L["Shadow Color"] = "陰影顏色"
L["Shadow Colour"] = "陰影顏色"
L["Shadow offset and colour are controlled in General > Global Fonts."] = "陰影偏移與顏色可在「一般 > 全域字型」中控制。"
L["Shadow offset and colour are set in %s."] = "陰影偏移與顏色設定於 %s。"
L["Shadow Offset X"] = "陰影偏移 X"
L["Shadow Offset Y"] = "陰影偏移 Y"
L["Shadow Settings"] = "陰影設定"
L["Shadow settings are controlled in General > Global Fonts."] = "陰影設定在 常規 > 全域字型 中控制"
L["Shadow Size"] = "陰影大小"
L["Shadow X Offset"] = "陰影 X 偏移"
L["Shadow Y Offset"] = "陰影 Y 偏移"
L["Shaman"] = "薩滿"
L["Shape"] = "形狀"
--[[Translation missing --]]
--[[ L["Shapes"] = "Shapes"--]] 
L["Share now"] = "立即分享"
L["Share via"] = "分享方式"
L["Shared"] = "共用"
L["Shared across all your specializations."] = "你所有專精共用。"
L["Shared Border"] = "共用邊框"
L["Shared by all duration text."] = "由所有持續時間文字共用。"
--[[Translation missing --]]
--[[ L["Shared UI kit"] = "Shared UI kit"--]] 
--[[Translation missing --]]
--[[ L["Shared, but flipped left to right, so the frames face each other."] = "Shared, but flipped left to right, so the frames face each other."--]] 
L["Sharing & Sync"] = "分享與同步"
L["Shields & Heals"] = "護盾與治療"
L["Shift+Left Click"] = "Shift+左鍵"
L["Shift+Right Click"] = "Shift+右鍵"
L["Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."] = "縮短長條使其位於框體邊框內側，而非貫穿整個長度。關閉此項則長條長度會與生命值條完全一致，框體邊框將覆蓋其兩端。"
L["Shortest Remaining"] = "最短剩餘時間"
L["Show"] = "顯示"
--[[Translation missing --]]
--[[ L["SHOW"] = "SHOW"--]] 
L["Show a pulsing yellow glow around the frame."] = "於框架周圍顯示脈動的黃色發光。"
--[[Translation missing --]]
--[[ L["Show a soft gold glow around the outside of the frame."] = "Show a soft gold glow around the outside of the frame."--]] 
L["Show All Roles Out of Combat"] = "非戰鬥時顯示所有角色"
--[[Translation missing --]]
--[[ L["Show All Textures"] = "Show All Textures"--]] 
L["Show Arrow Prefix"] = "顯示箭頭前綴"
L["Show Arrow Suffix"] = "顯示箭頭後綴"
L["Show as Text"] = "顯示為文字"
L["Show Auras"] = "顯示光環"
L["Show Background"] = "顯示背景"
L["Show Border"] = "顯示邊框"
L["Show Buffs"] = "顯示增益效果"
--[[Translation missing --]]
--[[ L["Show Caster Name"] = "Show Caster Name"--]] 
L["Show Cooldown Swipe"] = "顯示冷卻時間掃描動畫"
L["Show Corner Marker"] = "顯示角落標記"
L["show DandersFrames users in your group"] = "在你的群組中顯示 DandersFrames 使用者"
L["Show Debuffs"] = "顯示減益效果"
L["Show Dispel Icon"] = "顯示驅散圖示"
L["Show Dispel Symbol"] = "顯示驅散符號"
L["Show Dispel Text"] = "顯示驅散文字"
L["Show DPS"] = "顯示傷害輸出"
L["Show Duration"] = "顯示持續時間"
L["Show Duration Numbers"] = "顯示持續時間數字"
L["Show Duration Text"] = "顯示持續時間文字"
--[[Translation missing --]]
--[[ L["Show Empower Stages"] = "Show Empower Stages"--]] 
L["Show every buff with no filtering."] = "顯示所有增益效果，不進行過濾。"
L["Show every debuff with no filtering."] = "顯示所有減益效果，不進行過濾。"
--[[Translation missing --]]
--[[ L["Show every debuff. Tick Hide on a category to take it away."] = "Show every debuff. Tick Hide on a category to take it away."--]] 
L["Show Expiring Border"] = "顯示即將過期邊框"
L["Show Expiring Tint"] = "顯示即將過期著色"
L["Show for Roles"] = "按角色顯示"
L["Show Frame Border"] = "顯示框體邊框"
L["Show Gradient"] = "顯示漸層"
L["Show Group Label"] = "顯示群組標籤"
L["Show Healer"] = "顯示治療者"
L["Show Heals From"] = "治療來源顯示"
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "顯示玩家與隊伍／團隊成員寵物的生命值條，錨定於其擁有者的框架。擁有者死亡時寵物框架會隱藏。"
L["Show Health Percentage"] = "顯示生命值百分比"
--[[Translation missing --]]
--[[ L["Show Hover State"] = "Show Hover State"--]] 
L["Show Icon"] = "顯示圖示"
L["Show In Combat"] = "戰鬥中顯示"
L["Show in content types:"] = "於以下內容類型顯示："
L["Show in Solo Mode"] = "單人模式下顯示"
L["Show In-Combat Fade When Hovering"] = "懸停時顯示戰鬥中淡出"
L["Show Interrupted Visual"] = "顯示被打斷視覺效果"
--[[Translation missing --]]
--[[ L["Show Kick-Ready Mark"] = "Show Kick-Ready Mark"--]] 
L["Show Label"] = "顯示標籤"
--[[Translation missing --]]
--[[ L["Show Latency"] = "Show Latency"--]] 
L["Show LFG Eye for Cross-Instance"] = "跨副本時顯示尋求隊伍之眼"
L["Show Main Assist"] = "顯示主要協助"
L["Show Main Tank"] = "顯示主坦克"
L["Show me"] = "顯示我"
L["Show Minimap Button"] = "顯示小地圖按鈕"
L["Show Offscreen Nameplates"] = "顯示視野外命名板"
L["Show older releases"] = "顯示較舊版本"
L["Show On Current Health Only"] = "僅在目前生命值顯示"
--[[Translation missing --]]
--[[ L["Show on Hover"] = "Show on Hover"--]] 
L["Show on Hover Only"] = "僅在懸停時顯示"
L["Show only friendly boss units that can be healed"] = "僅顯示可被治療的友方頭目單位"
L["Show Out of Combat"] = "戰鬥外顯示"
L["Show Overheal"] = "顯示過度治療"
L["Show Overlay For"] = "顯示覆蓋層的條件"
L["Show Overshield Glow"] = "顯示過盾發光"
L["Show Party/Raid Side Menu"] = "顯示隊伍／團隊側邊選單"
L["Show Pets"] = "顯示寵物"
--[[Translation missing --]]
--[[ L["Show Placeholder Frames in Test Mode"] = "Show Placeholder Frames in Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Show Portrait"] = "Show Portrait"--]] 
L["Show Power Bar"] = "顯示能量條"
L["Show rested indicators when in a rested area (inn, city)."] = "在飽食區域（旅店、城市）內顯示飽食指示。"
L["Show Shadow"] = "顯示陰影"
--[[Translation missing --]]
--[[ L["Show Spark"] = "Show Spark"--]] 
L["Show Spell Name"] = "顯示法術名稱"
--[[Translation missing --]]
--[[ L["Show Spell Target"] = "Show Spell Target"--]] 
L["Show Stacks"] = "顯示疊層"
--[[Translation missing --]]
--[[ L["Show Tail"] = "Show Tail"--]] 
L["Show Tank"] = "顯示坦克"
L["Show Target Name"] = "顯示目標名稱"
L["Show Text"] = "顯示文字"
L["Show the animated ZZZ icon on the player frame."] = "在玩家框架上顯示動畫化的 ZZZ 圖示。"
L["Show the DF color picker when any addon opens a color picker."] = "任何外掛開啟顏色選擇器時顯示 DF 顏色選擇器。"
--[[Translation missing --]]
--[[ L["Show the dragon and the border on this classification."] = "Show the dragon and the border on this classification."--]] 
L["Show the login message"] = "顯示登入訊息"
--[[Translation missing --]]
--[[ L["Show the triggering cooldown's icon"] = "Show the triggering cooldown's icon"--]] 
L["Show Timer"] = "顯示計時器"
L["Show Untargeted Casts"] = "顯示無目標施法"
--[[Translation missing --]]
--[[ L["Show When"] = "Show When"--]] 
L["Show When Missing"] = "消失時顯示"
--[[Translation missing --]]
--[[ L["Show when Power Infusion is on Cooldown"] = "Show when Power Infusion is on Cooldown"--]] 
L["Show X Mark"] = "顯示 X 標記"
L["Show:"] = "顯示："
L["Showing %d of %d effects. Untick any you don't want this indicator to show."] = "顯示 %d／%d 個效果。取消勾選任何你不想讓此指示器顯示的項目。"
--[[Translation missing --]]
--[[ L["Showing %s settings in the current profile. Click a row to jump to the setting."] = "Showing %s settings in the current profile. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."] = "Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Shown"] = "Shown"--]] 
L["Shows a bar on each icon that drains with the aura's remaining time."] = "在每個圖示上顯示隨光環剩餘時間縮短的長條。"
L["Shows a bar when an enemy is casting a spell targeting a party/raid member."] = "當敵人正對隊伍／團隊成員施放法術時顯示長條。"
L["Shows a border ring around the entire frame when a boss debuff is active."] = "當首領減益效果生效時，在整個框體周圍顯示邊框環。"
L["Shows a colored border/glow when a dispellable debuff is present."] = "當存在可驅散減益時顯示彩色邊框/發光"
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "當吸收量超過限制時於最大生命值處顯示發光。"
--[[Translation missing --]]
--[[ L["Shows a glow at the end of the health bar when the absorb is bigger than the missing health."] = "Shows a glow at the end of the health bar when the absorb is bigger than the missing health."--]] 
L["Shows a group member's ping on the frame of the unit they pinged."] = "在被指示的單位框架上顯示該群組成員的指示。"
L["Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."] = "在每個減益效果上顯示簡短的驅散類型字母代碼——魔法為Ma、毒素為Po等。使用遊戲本身語言中的用詞。"
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "當敵人對小隊/團隊成員施法時顯示圖示"
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "當隊伍成員有啟用中的防禦性冷卻技能時（如痛苦壓制、鐵樹皮膚等）顯示圖示。"
L["Shows crossed swords on a party/raid member who is in combat."] = "在正處於戰鬥中的隊伍／團隊成員上顯示交叉劍圖示。"
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "顯示會降低受到治療量的效果（如壞死疊層）。"
L["Shows icon when party members are missing raid buffs."] = "當隊伍成員缺少團隊增益效果時顯示圖示。"
L["Shows incoming targeted spells on YOU in the center of your screen."] = "在畫面中央顯示鎖定於「你」身上的法術。"
L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "顯示於攜帶戰場目標物（旗幟、寶珠）的友方隊伍／團隊成員上。僅在戰場中啟用。"
L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "Blizzard 框架停用時顯示表情輪與隊伍管理選單。"
L["Shows the ping wheel & party management menu."] = "顯示標記輪盤和隊伍管理選單"
--[[Translation missing --]]
--[[ L["Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."] = "Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."--]] 
--[[Translation missing --]]
--[[ L["Side"] = "Side"--]] 
--[[Translation missing --]]
--[[ L["Side Menu"] = "Side Menu"--]] 
L["Sides Axis"] = "側邊軸"
L["Sides Only"] = "僅側邊"
--[[Translation missing --]]
--[[ L["Single Bar"] = "Single Bar"--]] 
L["Single Select"] = "單選"
L["Size"] = "大小"
L["Size & Orientation"] = "大小與方向"
--[[Translation missing --]]
--[[ L["Size & Position"] = "Size & Position"--]] 
L["Size & Spacing"] = "大小與間距"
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
L["Size Step"] = "大小倍率"
--[[Translation missing --]]
--[[ L["Size, colours and what it shows."] = "Size, colours and what it shows."--]] 
--[[Translation missing --]]
--[[ L["Size, style (3D, 2D, class), zoom, border."] = "Size, style (3D, 2D, class), zoom, border."--]] 
--[[Translation missing --]]
--[[ L["Sized as %s"] = "Sized as %s"--]] 
--[[Translation missing --]]
--[[ L["Sizes and positions are not copied from group frames."] = "Sizes and positions are not copied from group frames."--]] 
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."] = "使每個寵物框架大小與其擁有者一致，讓兩者在你調整單位框架大小時保持對齊。啟用此項時，下方的高度滑桿會變灰。"
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."] = "使每個寵物框架大小與其擁有者一致，讓兩者在你調整單位框架大小時保持對齊。啟用此項時，下方的寬度滑桿會變灰。"
L["Skip for now"] = "暫時略過"
L["Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."] = "略過對群組中坦克的高亮顯示——他們本應擁有仇恨，因此標示他們只是雜訊。其他人仍會顯示。"
L["Skyfury (Shaman)"] = "天籟之音（薩滿）"
--[[Translation missing --]]
--[[ L["Skyriding"] = "Skyriding"--]] 
--[[Translation missing --]]
--[[ L["Slide In"] = "Slide In"--]] 
L["Smart Res:"] = "智慧復活："
L["Smart Resurrection"] = "智慧復活"
L["Smooth"] = "平滑"
L["Smooth Bar Animation"] = "平滑長條動畫"
L["Snap to Grid"] = "吸附至網格"
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "將大小與邊框對齊至精確像素，以呈現清晰的渲染效果。"
--[[Translation missing --]]
--[[ L["Soft Edge"] = "Soft Edge"--]] 
--[[Translation missing --]]
--[[ L["Softens the end of the fill."] = "Softens the end of the fill."--]] 
L["Solid"] = "實心"
L["Solid (BLEND)"] = "實心（BLEND）"
L["Solid Border"] = "實心邊框"
L["Solid Square"] = "實心方塊"
--[[Translation missing --]]
--[[ L["Solo"] = "Solo"--]] 
L["Solo Mode"] = "單人模式"
L["Solo mode %s"] = "單人模式 %s"
L["Solo Mode: Show your player frame when not in a group."] = "單人模式：不在群組中時顯示你的玩家框架。"
--[[Translation missing --]]
--[[ L["Some bars in this ring overlap and draw over each other."] = "Some bars in this ring overlap and draw over each other."--]] 
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[部分綁定使用的法術
不適用於你目前的職業或專精。]=]
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[部分綁定使用了你目前職業
或專精不可用的法術。]=]
--[[Translation missing --]]
--[[ L["Some changes only take effect after a reload."] = "Some changes only take effect after a reload."--]] 
--[[Translation missing --]]
--[[ L[ [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=] ] = [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=]--]] 
--[[Translation missing --]]
--[[ L["Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."] = "Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."--]] 
L["Sort by Class (within role)"] = "依職業排序（依職責分組）"
L["Sort Order"] = "排序順序"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[依職責、職業與名稱排序隊伍成員。

排序順序：自己的位置 > 職責 > 職業 > 名稱]=]
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[按角色、職業和名字排序隊員。

排序順序: 自身位置 > 角色 > 職業 > 名字]=]
L["Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."] = "將你自己的光環排在其他玩家之前。在「預設」（已優先顯示你的）與「套用順序」（保持固定順序）模式下無法使用。"
L["Sorted with Group"] = "與群組一同排序"
L["Sorting"] = "排序"
L["Sound"] = "音效"
L["Sound Alert"] = "音效警示"
L["Sound Alerts"] = "音效警示"
L["Sound alerts only work when you are in a group."] = "音效警示僅在你身處隊伍中時有效。"
L["Sound alerts play when anyone gains this buff, including your own casts."] = "任何人獲得此增益效果時播放音效警示，包括你自己施放時。"
L["Sound Channel"] = "音效頻道"
L["Sound Effects"] = "音效"
L["Sound file could not be played: %s"] = "無法播放音效檔案：%s"
L["Source"] = "來源"
L["Source Mode"] = "資料來源"
--[[Translation missing --]]
--[[ L["Space inside this ring, between it and the ring or portrait within."] = "Space inside this ring, between it and the ring or portrait within."--]] 
L["Spacing"] = "間距"
L["Spacing X"] = "水平間距"
L["Spacing Y"] = "垂直間距"
L["Spark"] = "火花"
--[[Translation missing --]]
--[[ L["Spec & Character"] = "Spec & Character"--]] 
L["Spec Default"] = "專精預設"
--[[Translation missing --]]
--[[ L["Spec Icon"] = "Spec Icon"--]] 
L["Spec:"] = "專精："
L["Specialization"] = "專精"
L["Specialization data not available."] = "無法取得專精資料。"
L["Spell database may be outdated."] = "法術資料庫可能已過期。"
L["Spell database: %s (build %d)"] = "法術資料庫：%s（版本 %d）"
L["Spell Group"] = "法術群組"
L["Spell Icon"] = "法術圖示"
L["Spell ID"] = "法術編號"
L["Spell IDs: %s"] = "法術編號：%s"
L["Spell Name"] = "法術名稱"
L["Spell Name Position"] = "法術名稱位置"
L["Spell:"] = "法術："
L["Spells"] = "法術"
L["Spells flagged as important by Blizzard."] = "被暴雪標記為重要的法術。"
L["Spells you choose yourself"] = "你自行選擇的法術"
--[[Translation missing --]]
--[[ L["Spirit of Redemption Fading"] = "Spirit of Redemption Fading"--]] 
L["Split (Mine + Others)"] = "分開（我的＋其他人）"
L["Square"] = "方形"
L["Square Color"] = "方塊顏色"
L["Stack Anchor"] = "疊層錨點"
L["Stack Count"] = "疊層數"
L["Stack Font"] = "疊層字型"
L["Stack Gained"] = "疊層增加"
L["Stack Minimum"] = "最小層數"
L["Stack Offset X"] = "層數 X 偏移"
L["Stack Offset Y"] = "層數 Y 偏移"
L["Stack Outline"] = "疊層外框"
L["Stack Scale"] = "疊層縮放"
L["Stack Text"] = "疊層文字"
L["Stack Text Color"] = "疊層文字顏色"
L["Standalone"] = "獨立顯示"
L["Standard"] = "標準"
L["Standard buff visibility is managed on the Buff Bar page."] = "標準增益效果的顯示於增益效果條頁面管理。"
L["Standard Buffs"] = "標準增益效果"
L["Standard Buffs are also visible on frames."] = "標準增益效果也會顯示在框體上。"
L["Star"] = "星形"
L["START"] = "開始"
L["Start"] = "開始"
L["Start (Left/Top)"] = "開始（左／上）"
L["Start = Left/Top, End = Right/Bottom depending on direction."] = "起始 = 左/上，末尾 = 右/下，取決於方向"
L["Start Delay (sec)"] = "開始延遲（秒）"
L["Start of Group"] = "群組開頭"
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[開始：群組上方／左側。
置中：群組中間。
結尾：群組下方／右側。]=]
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[起始: 分組上方/左側。
置中: 分組中間。
末尾: 分組下方/右側。]=]
L["Starts at"] = "起始於"
L["Starts with"] = "開頭為"
L["Starts with: matches any character whose name begins with this text."] = "開頭為：符合名稱開頭為此文字的任何角色。"
L["State Overrides"] = "狀態覆蓋"
L["Static"] = "靜態"
L["Static (No Reorder)"] = "靜態（不重新排序）"
L["Status"] = "狀態"
L["Status Icon Text Settings"] = "狀態圖示文字設定"
L["Status Icons"] = "狀態圖示"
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
L["steps"] = "階梯"
--[[Translation missing --]]
--[[ L["Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."] = "Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."--]] 
L["Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."] = "使此處追蹤的團隊增益效果不再佔用一般增益效果列中的欄位，因此缺少增益效果圖示會是唯一顯示位置。"
L["Style"] = "樣式"
L["Suffix"] = "後綴"
L["Summary"] = "摘要"
L["Summary Step"] = "摘要步驟"
L["Summon"] = "召喚"
L["Summon Icon"] = "召喚圖示"
L["Support / diagnostics"] = "支援／診斷"
L["Support DandersFrames Development"] = "支援 DandersFrames 開發"
L["Support DandersFrames on Patreon"] = "於 Patreon 支援 DandersFrames"
L["Support with Patreon"] = "以 Patreon 支援"
L["Support with PayPal"] = "以 PayPal 支援"
--[[Translation missing --]]
--[[ L["Switch this on under Triggers first — the helper is not watching it."] = "Switch this on under Triggers first — the helper is not watching it."--]] 
L["Switched to profile: %s"] = "已切換至設定檔：%s"
L["Switched to profile: %s (%s)"] = "已切換至設定檔：%s（%s）"
L["Switches to a second color while the buff is inside its refresh window — the moment when recasting wastes none of the remaining time. The game sets this window per spell, so there is no threshold to choose. Buffs you cannot refresh never have one."] = "當增益效果處於其刷新窗口內時，會切換為第二種顏色——此時重新施放不會浪費任何剩餘時間。此窗口由遊戲依法術設定，因此無需選擇閾值。無法刷新的增益效果則不會有此窗口。"
L["Symbiotic Relationship"] = "共生關係"
L["Symbol Opacity"] = "符號不透明度"
L["Symbol Position"] = "符號位置"
L["Symbol Size"] = "符號大小"
L["Sync"] = "同步"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[是否要同步 %s 設定？

這將把目前的 %s 設定複製到 %s，並使其保持同步。]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[要同步 %s 設定嗎？

這將把目前的 %s 設定複製到 %s，並保持兩者同步。]=]
L["Sync from WoW"] = "從 WoW 同步"
L["Sync with %s"] = "與 %s 同步"
L["Sync with Raid"] = "與團隊同步"
L["Sync: %s"] = "同步：%s"
L["Synced with %s"] = "已與 %s 同步"
L["Synced: %s"] = "已同步：%s"
--[[Translation missing --]]
--[[ L["Tail Offset X"] = "Tail Offset X"--]] 
--[[Translation missing --]]
--[[ L["Take Class Power off the rings to change this."] = "Take Class Power off the rings to change this."--]] 
L["Tank"] = "坦克"
--[[Translation missing --]]
--[[ L["Tank Blessing"] = "Tank Blessing"--]] 
L["Tank Cooldowns"] = "坦克冷卻技能"
L["Tank Icon Path"] = "坦克圖示路徑"
L["Tank Text"] = "坦克文字"
L["Tanking (Red)"] = "坦克中（紅色）"
L["Tanking Text"] = "擔任坦克文字"
L["Tanks"] = "坦克"
--[[Translation missing --]]
--[[ L["Tapped"] = "Tapped"--]] 
--[[Translation missing --]]
--[[ L["TARGET"] = "TARGET"--]] 
L["Target"] = "目標"
L["Target Marker Icon"] = "目標標記圖示"
L["Target Name"] = "目標 名稱"
L["Target Name Class Color"] = "目標名稱職業顏色"
L["Target Name Position"] = "目標名稱位置"
--[[Translation missing --]]
--[[ L["Target of Target"] = "Target of Target"--]] 
--[[Translation missing --]]
--[[ L["Target of Target can only be Blizzard when Target is."] = "Target of Target can only be Blizzard when Target is."--]] 
L["Target on cast"] = "施放時設為目標"
--[[Translation missing --]]
--[[ L["Target only exists when you have a target, so its rules usually differ."] = "Target only exists when you have a target, so its rules usually differ."--]] 
L["Target Order"] = "目標指令"
L["Target Type:"] = "目標類型："
L["Target Unit"] = "目標單位"
L["Target unit when click-casting"] = "點擊施法時設為目標"
L["Targeted List"] = "鎖定清單"
L["Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"] = "鎖定清單施法偵測＋施放被中止、停止、打斷者查詢的原因"
L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "鎖定清單為僅限隊伍功能。請切換至隊伍模式以進行設定。"
L["Targeted Spell Alpha"] = "目標法術透明度"
L["Targeted Spell Click-Through"] = "目標法術點選穿透"
L["Targeted Spells"] = "鎖定法術"
L["Targeted Spells (on frames)"] = "目標鎖定法術（框體上）"
L["Targeted Spells can't tell %s apart (identical class/race/sex/role) — their casts won't show on frames."] = "目標法術無法區分 %s（相同的職業/種族/性別/角色）—它們的施法不會顯示在畫面上。"
L["Targeted Spells guesses who an enemy is targeting from their class, role, race, and sex. Members who share all four can't be told apart and won't show an icon."] = [=[目標定向法術會根據敵人的職業、角色、種族和性別來猜測其目標。如果成員同時具備這四項特徵，則無法區分，也不會顯示圖示。
]=]
L["Targeted Spells is back"] = "目標定向法術回歸"
L[ [=[Targeted Spells isn't available on raid frames — too many members share the same class, role, race, and sex to tell them apart.

Personal Targeted Spells still works for casts targeting you.]=] ] = "團隊框架中無法使用目標定向法術－因為太多成員的職業、角色、種族和性別相同，難以區分。個人定向法術仍然適用於以你為目標的施法。"
--[[Translation missing --]]
--[[ L["Targeting"] = "Targeting"--]] 
L["Targeting Fallback:"] = "目標備援："
L["Targeting: %s"] = "目標設定：%s"
L["Template Name"] = "範本名稱"
L["Template:"] = "範本："
L["Templates"] = "範本"
L["Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."] = "範本可用於隊伍、團隊、自動版面與釘選框架。"
L["Test"] = "測試"
L["Test Count"] = "測試數量"
L["Test frames stay visible while frames are unlocked - they will hide when you lock."] = "測試框架在框架解鎖時保持可見——鎖定後將會隱藏。"
L["Test Mode"] = "測試模式"
L["Test mode disabled."] = "測試模式已停用。"
L["Test mode enabled."] = "測試模式已啟用。"
L["Test mode ended — entering combat."] = "測試模式已結束——進入戰鬥。"
--[[Translation missing --]]
--[[ L["Test mode is on"] = "Test mode is on"--]] 
L["Test Mode: %s"] = "測試模式：%s"
L["Text"] = "文字"
L["Text Alpha"] = "文字透明度"
L["Text Color"] = "文字顏色"
L["Text Colors:"] = "文字顏色:"
L["Text Designer"] = "文字設計師"
L["Text Designer is disabled"] = "文字設計師已停用"
L["Text Designer Preset"] = "文字設計器預設"
L["Text Designer render and mirror state"] = "文字設計師渲染與鏡像狀態"
L["Text Designer Template"] = "文字設計師範本"
L["Text Elements"] = "文字元素"
L["Text Font"] = "文字字型"
L["Text Format"] = "文字格式"
L["Text Group"] = "文字群組"
L["Text Groups"] = "文字群組"
L["Text Position"] = "文字位置"
L["Text Scale"] = "文字縮放"
L["Texts"] = "文字"
L["Texture"] = "材質"
L["Texture & Colors"] = "材質與顏色"
L["Texture and atlas resolution, including missing-file fallback"] = "材質與圖集解析，包括缺少檔案時的備援處理"
--[[Translation missing --]]
--[[ L["Texture Layers"] = "Texture Layers"--]] 
--[[Translation missing --]]
--[[ L["Texture, colour, overshield glow."] = "Texture, colour, overshield glow."--]] 
--[[Translation missing --]]
--[[ L["Texture, colour."] = "Texture, colour."--]] 
L["That binding already exists."] = "此綁定已存在。"
--[[Translation missing --]]
--[[ L["That doesn't look like a DandersFrames string."] = "That doesn't look like a DandersFrames string."--]] 
L["That doesn't look like a filter string."] = "這看起來不像是過濾器字串。"
--[[Translation missing --]]
--[[ L["That filter can't be exported."] = "That filter can't be exported."--]] 
L["That filter string is corrupt or incomplete."] = "此過濾器字串已損毀或不完整。"
L["That filter string is too large."] = "此過濾器字串過大。"
L["That's a click casting string. Import it from the Click Casting page instead."] = "這是點擊施法字串，請改由點擊施法頁面匯入。"
L["That's a profile string. Import it from the Profiles page instead."] = "這是設定檔字串，請改由設定檔頁面匯入。"
L["That's a setup wizard string, not a filter."] = "這是設定精靈字串，並非過濾器。"
L["The Aura Designer bar."] = "光環設計師條。"
--[[Translation missing --]]
--[[ L["The Aura Designer template."] = "The Aura Designer template."--]] 
--[[Translation missing --]]
--[[ L["The bar runs the whole side while it matches the health bar"] = "The bar runs the whole side while it matches the health bar"--]] 
L["The binding will be saved, but it will not trigger in-game."] = "此綁定將會被儲存，但不會在遊戲中觸發。"
L["The Buff Bar picks its own filters, on its own page."] = "增益效果條會在自己的頁面上選擇自己的過濾器。"
L["The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."] = "增益效果條顯示光環。光環設計師使框架對其產生反應——為生命值條變色、於框架加上光環、閃爍角落圖示、播放音效。可依法術或依過濾器設定。"
--[[Translation missing --]]
--[[ L["The buff they actually used — one of them, if several are up at once."] = "The buff they actually used — one of them, if several are up at once."--]] 
--[[Translation missing --]]
--[[ L["The corner it starts from, growth direction, offsets."] = "The corner it starts from, growth direction, offsets."--]] 
--[[Translation missing --]]
--[[ L["The Default profile can't be renamed."] = "The Default profile can't be renamed."--]] 
L["The Defensive Icon picks its own filters, on its own page."] = "防禦圖示會在自己的頁面上選擇自己的過濾器。"
L["The expiry border and tint always step between colors."] = "到期邊框與色調一律以階梯方式在顏色間變化。"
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
L["The frame position is overridden in this layout."] = "此版面中的框架位置已被覆寫。"
--[[Translation missing --]]
--[[ L["The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."] = "The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."--]] 
--[[Translation missing --]]
--[[ L["The innermost ring is at the top."] = "The innermost ring is at the top."--]] 
--[[Translation missing --]]
--[[ L["The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."] = "The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."--]] 
--[[Translation missing --]]
--[[ L["The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."] = "The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."--]] 
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[新設定檔會變更啟用的框架模式。需要重新載入介面才能套用此變更。

要立即重新載入嗎？]=]
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[新設定檔會變更啟用中的框架模式。需重新載入介面才能套用此設定。

要立即重新載入嗎？]=]
L["The one-line greeting printed to chat when you log in. Takes effect at your next login."] = "登入時顯示於聊天視窗的單行問候語。將於你下次登入時生效。"
--[[Translation missing --]]
--[[ L["The Party and Raid Aura Designer and Text Designer setups"] = "The Party and Raid Aura Designer and Text Designer setups"--]] 
--[[Translation missing --]]
--[[ L["The preview frames are still showing."] = "The preview frames are still showing."--]] 
--[[Translation missing --]]
--[[ L["The profiler hook is on"] = "The profiler hook is on"--]] 
--[[Translation missing --]]
--[[ L["The rings, and which side each bar sits on."] = "The rings, and which side each bar sits on."--]] 
L["The same frame changes, driven by a whole filter"] = "相同的框架變化，由整個過濾器驅動"
--[[Translation missing --]]
--[[ L["The same picture on everyone worth infusing."] = "The same picture on everyone worth infusing."--]] 
--[[Translation missing --]]
--[[ L["The setting is shared. Editing it on either frame changes both."] = "The setting is shared. Editing it on either frame changes both."--]] 
L["The shape each line of frames takes. Rows run left to right, Columns run top to bottom."] = "每列框架排列的形狀。「列」由左至右排列，「欄」由上至下排列。"
--[[Translation missing --]]
--[[ L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=]--]] 
L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = "每個團隊群組排列的形狀。「欄」會將五名玩家向下堆疊，群組則橫向排列；「列」會將玩家橫向排列，群組則向下堆疊。下方的「換行前的群組數」設定計算的是「群組」數量，而非玩家人數。"
L["The spell's own artwork"] = "法術本身的圖像"
L["The Targeted List is a party-only feature, so it does nothing in raid mode."] = "鎖定清單為僅限隊伍功能，因此在團隊模式下不會有作用。"
--[[Translation missing --]]
--[[ L["The Text Designer template, fonts and colours."] = "The Text Designer template, fonts and colours."--]] 
--[[Translation missing --]]
--[[ L["The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"] = "The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"--]] 
--[[Translation missing --]]
--[[ L["Their cooldown"] = "Their cooldown"--]] 
L["Theme Color:"] = "主題顏色："
L["These categories are Blizzard's and cannot be edited."] = "這些分類為 Blizzard 所定，無法編輯。"
L["These defaults apply to all text elements that haven't been individually customized."] = "這些預設值適用於所有尚未個別自訂的文字元素。"
L["These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."] = "這些效果會先有一次性的爆發，接著才進入循環。開啟此項可跳過爆發，直接進入循環。"
--[[Translation missing --]]
--[[ L["These frames are anchored to another frame, so dragging opens DandersMover instead."] = "These frames are anchored to another frame, so dragging opens DandersMover instead."--]] 
--[[Translation missing --]]
--[[ L["These go back to their defaults:"] = "These go back to their defaults:"--]] 
L["These indicators trigger no matter who casts the buff."] = "無論由誰施放此增益效果，這些指示器都會觸發。"
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "這些設定在使用「陰影」外框樣式時生效。使用較大的偏移量可產生更明顯的陰影。"
--[[Translation missing --]]
--[[ L["These usually differ between the two frames. You can still link them."] = "These usually differ between the two frames. You can still link them."--]] 
--[[Translation missing --]]
--[[ L["They show alongside DandersFrames. Hiding them takes a UI reload."] = "They show alongside DandersFrames. Hiding them takes a UI reload."--]] 
L["Thick"] = "粗"
L["Thick Outline"] = "粗外框"
L["Thickness"] = "粗細"
--[[Translation missing --]]
--[[ L["Thickness, colour, glow."] = "Thickness, colour, glow."--]] 
L["Thin"] = "細"
L["This allows normal clicking on unit frames to select targets while traveling."] = "允許在移動時透過一般點擊單位框架來選擇目標。"
--[[Translation missing --]]
--[[ L["This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."] = "This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."--]] 
L["This aura's border always shows. Priority still applies to its other effects."] = "此光環的邊框恆常顯示。優先度仍適用於其他效果。"
L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "更新後此 Battle.net 好友無法匹配。請移除此規則後重新新增。"
L["This built-in filter has been changed from its defaults."] = "此內建過濾器已與其預設值不同。"
--[[Translation missing --]]
--[[ L["This cannot be undone."] = "This cannot be undone."--]] 
L["This category can fill the log very quickly, burying the entries you are looking for."] = "此分類可能快速塞滿日誌，掩蓋你正在尋找的項目。"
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
L["This filter is empty."] = "此過濾器為空。"
L["This filter was exported by a newer version of DandersFrames."] = "此過濾器由較新版本的 DandersFrames 匯出。"
L["This game build does not support refresh-window highlights."] = "此遊戲版本不支援重新整理視窗高亮。"
--[[Translation missing --]]
--[[ L["This icon only. It can show less than the Triggers tab watches, never more."] = "This icon only. It can show less than the Triggers tab watches, never more."--]] 
L["This includes druid flight form, but not ground mounts."] = "包含德魯伊飛行型態，但不包含一般坐騎。"
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "這是暴雪精選的法術列表。由於暴雪只允許這些法術，因此無法添加其他法術。如果未來允許添加更多法術，我們會將其添加到此列表中。"
L["This is a World of Warcraft client limitation, not an addon bug."] = "這是 World of Warcraft 用戶端本身的限制，並非外掛的錯誤。"
--[[Translation missing --]]
--[[ L["This layout changes the order. Use the reset button to go back to your global order."] = "This layout changes the order. Use the reset button to go back to your global order."--]] 
--[[Translation missing --]]
--[[ L["This layout moves the frames."] = "This layout moves the frames."--]] 
--[[Translation missing --]]
--[[ L["This layout: %s"] = "This layout: %s"--]] 
--[[Translation missing --]]
--[[ L["This list can't be built during combat."] = "This list can't be built during combat."--]] 
L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "這僅會變更誰能決定 DandersFrames 框架上的名稱——你之後仍可在暱稱設定中變更。"
L["this option"] = "此選項"
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "此疊加層由暴雪提供，自訂選項有限。它與上方的 DandersFrames 疊層是分開的。"
L["This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."] = "此頁面用於設計%s——你想看到的增益效果清單。你可以修改我們內建的清單，或建立自己的清單。接著在%s、%s或%s中選擇你想要的項目。%s為 Blizzard 所定——無法編輯，你需在%s頁面中選擇。"
L["This page has an overridden setting."] = "此頁面有已覆寫的設定。"
--[[Translation missing --]]
--[[ L["This page has settings the layout changes."] = "This page has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["This part has nothing to place, so only its size and style can be linked."] = "This part has nothing to place, so only its size and style can be linked."--]] 
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[此設定檔是為 %s%s%s 建立的。
部分綁定可能不相容於 %s%s%s。]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[此設定檔是為 %s%s%s 建立的。
部分綁定可能與 %s%s%s 不相容。]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "此設定與全域設定檔的值不同。點擊重置按鈕以還原。"
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "此設定正被啟用中的自動版面設定檔覆寫。若要變更，請於自動版面分頁編輯該設定檔。"
L["This spell has %d spell IDs. Click to choose which ones to track."] = "此法術有 %d 個法術編號。點擊以選擇要追蹤的編號。"
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "此步驟會自動顯示使用者所有回答的總覽，且永遠是最後一步。"
L["This warning will not appear again after confirming."] = "確認後將不再顯示此警告。"
L["This will capture %s everywhere — even away from the frames — and replace its current action:"] = "這將在任何地方捕捉 %s——即使不在框架上——並取代其目前的動作："
L["This will clear all of your custom blacklist toggles."] = "這將清除您所有自訂黑名單開關。"
--[[Translation missing --]]
--[[ L["Thorns (Druid)"] = "Thorns (Druid)"--]] 
--[[Translation missing --]]
--[[ L["Thorns on Tanks Only"] = "Thorns on Tanks Only"--]] 
--[[Translation missing --]]
--[[ L["Threat"] = "Threat"--]] 
L["Threat %"] = "威脅 ％"
L["Threat & Range"] = "仇恨與距離"
L["Threat Colors"] = "仇恨顏色"
L["Threat on Current Target"] = "目前目標的仇恨"
L["Threshold Mode"] = "閾值模式"
--[[Translation missing --]]
--[[ L["Threshold Unit"] = "Threshold Unit"--]] 
L["Tier Set Auras"] = "套裝光環"
--[[Translation missing --]]
--[[ L["Tile"] = "Tile"--]] 
--[[Translation missing --]]
--[[ L["Tile Size"] = "Tile Size"--]] 
L["Time Remaining"] = "剩餘時間"
L["Timer"] = "計時器"
--[[Translation missing --]]
--[[ L["Timer Color"] = "Timer Color"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset X"] = "Timer Offset X"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset Y"] = "Timer Offset Y"--]] 
L["Timer Text"] = "計時器文字"
L["Timing"] = "時間"
L["Tint"] = "色調"
L["Tint Color"] = "色調顏色"
L["Tint Entire Bar"] = "為整條長條上色"
L["Tint Opacity"] = "色調不透明度"
L["Tip"] = "提示"
L["Tip: Check 'Create New Profile' to import without affecting your current settings."] = "提示：勾選「建立新設定檔」以在不影響目前設定的情況下匯入。"
L["Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."] = "提示：此解析度下最清晰的結果，請將你的 UI 縮放設為 %.4f——輸入 /console UIScale %.4f 即可套用（可能低於遊戲內滑桿的最小值）。"
L["To blacklist specific auras, see the Aura Blacklist tab."] = "若要將特定光環加入黑名單，請參閱光環黑名單頁面。"
--[[Translation missing --]]
--[[ L["To change this, edit the layout in Auto Layouts."] = "To change this, edit the layout in Auto Layouts."--]] 
L[ [=[to customise
this profile's settings]=] ] = [=[以自訂
此設定檔的設定]=]
L[ [=[to customise
this profile's settings]=] ] = "可自訂該佈局下的設定"
L["To fix the ElvUI compatibility issue:"] = "若要修正 ElvUI 相容性問題："
--[[Translation missing --]]
--[[ L["To keep a copy, export it first: %s > %s."] = "To keep a copy, export it first: %s > %s."--]] 
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "若要重新調整位置：解鎖框架（/df unlock）並拖曳移動器。"
L["Toggle Solo Mode"] = "切換單人模式"
L["Toggle Test Mode"] = "切換測試模式"
L["toggle the test mode panel"] = "切換測試模式面板"
--[[Translation missing --]]
--[[ L["toggle the unit frames test mode panel"] = "toggle the unit frames test mode panel"--]] 
L["Too many combinations (%d). Simplify the conditions."] = "組合過多（%d）。請簡化條件。"
L["Too many to show here."] = "過多項目，無法在此顯示。"
L["Tooltips"] = "提示框"
L["Top"] = "上"
L["Top Center"] = "上中"
L["Top Edge"] = "上緣"
L["Top Left"] = "左上"
L["Top Right"] = "右上"
L["Top to Bottom"] = "由上至下"
--[[Translation missing --]]
--[[ L["TOT"] = "TOT"--]] 
--[[Translation missing --]]
--[[ L["ToT"] = "ToT"--]] 
L["Total:"] = "總計："
L["Tracing is in the debug console - enable the COLORPICKER category."] = "除錯追蹤位於除錯主控台——請啟用 COLORPICKER 分類。"
L["Track Highest Duration"] = "追蹤最長持續時間"
L["Track Lowest Duration"] = "追蹤最短持續時間"
L["Tracked IDs"] = "已追蹤編號"
L["Tracking %d auras."] = "正在追蹤 %d 個光環。"
L["Tracking every buff."] = "正在追蹤所有增益效果。"
L["Trigger"] = "觸發器"
L["Trigger Mode"] = "觸發模式"
L["TRIGGERED BY"] = "觸發來源"
--[[Translation missing --]]
--[[ L["Triggers"] = "Triggers"--]] 
L["Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."] = "在每一側修剪符合的大小。用於清除光環設計師的邊框指示器，因為框架本身的邊框內縮不會考量此項。負值會使長條向外推出，超出生命值條的邊緣。"
--[[Translation missing --]]
--[[ L["Trinkets"] = "Trinkets"--]] 
L["Trinkets & Items"] = "飾品與物品"
L["Truncate Mode"] = "截斷模式"
L["Truncation"] = "截斷"
--[[Translation missing --]]
--[[ L["Tube"] = "Tube"--]] 
L["Turn it on only while reproducing the bug it relates to."] = "僅在重現相關錯誤時開啟此項。"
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
L["Turn on Others Only for an effect to ignore your own casts."] = "開啟「僅其他人」可使效果忽略你自己的施放。"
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
L["Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."] = "開啟除了雜訊分類以外的所有分類，雜訊分類會在版面與排序期間每個框架記錄大量內容。"
--[[Translation missing --]]
--[[ L["Two click-casting addons on the same frames fight over every click."] = "Two click-casting addons on the same frames fight over every click."--]] 
L["Type"] = "類型"
L["Type /dfarena again to disable"] = "再次輸入 /dfarena 即可停用"
L["Type:"] = "類型："
L["UI Scale:"] = "UI 縮放："
L["Unbind"] = "取消綁定"
L["Uncategorised Buffs"] = "未分類的增益效果"
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "未勾選的分類完全不會被記錄。重現錯誤前請停用雜訊分類，以保持緩衝區聚焦。"
L["under %d%%"] = "低於 %d%%"
--[[Translation missing --]]
--[[ L["Under %dm"] = "Under %dm"--]] 
--[[Translation missing --]]
--[[ L["Under %ds"] = "Under %ds"--]] 
L["under %ds"] = "低於 %d秒"
--[[Translation missing --]]
--[[ L["Undid: %s"] = "Undid: %s"--]] 
--[[Translation missing --]]
--[[ L["Undo"] = "Undo"--]] 
L["Uninterruptible Color"] = "不可被打斷顏色"
--[[Translation missing --]]
--[[ L["Unit Colors"] = "Unit Colors"--]] 
L["Unit Frame"] = "單位框架"
L["Unit Frame Sorting"] = "單位框架排序"
--[[Translation missing --]]
--[[ L["Unit Frames"] = "Unit Frames"--]] 
--[[Translation missing --]]
--[[ L["Unit Frames handles the Blizzard player frame."] = "Unit Frames handles the Blizzard player frame."--]] 
--[[Translation missing --]]
--[[ L["Unit Frames is not loaded."] = "Unit Frames is not loaded."--]] 
--[[Translation missing --]]
--[[ L["Unit Icons"] = "Unit Icons"--]] 
L["Unit Selection"] = "單位選取"
--[[Translation missing --]]
--[[ L["Unit State"] = "Unit State"--]] 
L["Units"] = "單位"
L["Units + %"] = "單位 + %"
L["Units at or above this health percent are faded."] = "生命值等於或高於此百分比的單位會被淡出。"
L["Units Per Column"] = "每欄單位數"
L["Units Per Row"] = "每列單位數"
L["Unknown"] = "未知"
L["Unknown error"] = "未知錯誤"
L["unknown error"] = "未知錯誤"
L["unknown ID"] = "未知編號"
L["Unknown Item"] = "未知物品"
L["Unknown Spell"] = "未知法術"
--[[Translation missing --]]
--[[ L["Unlink"] = "Unlink"--]] 
--[[Translation missing --]]
--[[ L[ [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=] ] = [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=]--]] 
L["Unlock"] = "解鎖"
L["Unlock Frames"] = "解鎖框架"
L["Unlock this layout's frames to drag them. Changes save to this layout."] = "解鎖此版面的框架以拖曳移動。變更將儲存至此版面。"
L["Unlock to Move"] = "解鎖以移動"
L["Unnamed"] = "未命名"
L["Unsupported Game Version"] = "不支援的遊戲版本"
--[[Translation missing --]]
--[[ L["Untick a class to stop watching its cooldowns."] = "Untick a class to stop watching its cooldowns."--]] 
--[[Translation missing --]]
--[[ L["Untick Always to choose conditions. Any ticked condition shows the frame."] = "Untick Always to choose conditions. Any ticked condition shows the frame."--]] 
L["Up"] = "上"
--[[Translation missing --]]
--[[ L["Update available"] = "Update available"--]] 
L["Updated %d macro(s)."] = "已更新 %d 個巨集。"
--[[Translation missing --]]
--[[ L["Updates"] = "Updates"--]] 
L["Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."] = "即時更新，包括戰鬥中與史詩+。每個被追蹤且缺少的增益效果都會顯示自己的圖示。"
L["Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"] = "用法：/df clearoverride <key|prefix|all>（可用 /df debug overrides 查看鍵值）"
L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "用法：/df clearoverride <key|prefix|all>（有關按鍵的覆蓋，請參閱 /df overrides）"
L["Use "] = "使用"
L["Use"] = "使用"
L["USE"] = "使用"
L["Use %s"] = "使用 %s"
L["Use %s nicknames"] = "使用 %s 暱稱"
L["Use /df debug overrides for the full list — active layout, or Edit one to inspect it."] = "使用 /df debug overrides 查看完整清單——目前的版面，或編輯其中一個以檢視。"
L["Use /df overrides for full details in chat"] = "輸入 /df overrides 可在聊天視窗查看完整詳情"
L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "使用 /df overrides 查看完整清單 — 活動佈局，或編輯其中一個進行檢查。"
L["Use Class Color"] = "使用職業顏色"
L["Use Current (%s)"] = "使用目前值 (%s)"
L["Use Current Value"] = "使用目前值"
L["Use Custom Colors"] = "使用自訂顏色"
L["Use Custom Pip Color"] = "使用自訂資源點顏色"
L["Use DandersFrames"] = "使用 DandersFrames"
L["Use DF Color Picker"] = "使用 DF 顏色選擇器"
L["Use DF Color Picker for All Addons"] = "對所有外掛使用 DF 顏色選擇器"
L["Use Existing"] = "使用現有"
L["Use FrameSort Addon"] = "使用 FrameSort 外掛"
L["Use Group-Based Layout"] = "使用以群組為基礎的版面"
L["Use In-Combat Fade In Instances"] = "副本中套用戰鬥中淡出"
L["Use recommended defaults"] = "使用建議的預設值"
L["Use Role Color"] = "使用職業顏色"
L["Use Seconds Instead of Percent"] = "使用 秒 而不是 百分比"
L["Use the + button above to add your first element."] = "使用上方的“+”按鈕新增您的第一個元素。"
--[[Translation missing --]]
--[[ L["Use the reset button to go back to your global value."] = "Use the reset button to go back to your global value."--]] 
L["Used by: %s"] = "使用者：%s"
L["Uses a single border per frame. Highest priority wins."] = "每個框體只使用單一邊框，優先度最高者勝出。"
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "使用施法追蹤來識別被 WoW 標記為秘密值的法術，僅追蹤你自己的施法。"
L["Uses party frame settings/position"] = "使用隊伍框架設定／位置"
L["Using highest duration trigger"] = "使用最長持續時間的觸發條件"
L["Using lowest duration trigger"] = "使用最短持續時間的觸發條件"
L["Using spec default"] = "使用專精預設值"
L["Utility"] = "公用程式"
L["v%s loaded. %s/df%s for settings, %s/df help%s for commands."] = "v%s 已載入。設定請輸入 %s/df%s，指令請輸入 %s/df help%s。"
L["v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."] = "v%s 已載入。輸入 %s/df%s 開啟設定，若視窗跑到畫面外請輸入 %s/df resetgui%s。"
L["Valid range"] = "有效範圍"
L["Value:"] = "值："
L["Vehicle"] = "載具"
L["Vehicle Icon"] = "載具圖示"
L["Vertical"] = "垂直"
L["Vertical Spacing"] = "垂直間距"
L["View Imported Macro"] = "檢視匯入的巨集"
L["Visibility"] = "可見性"
L["Volume"] = "音量"
L["Waiting for this player to accept the resurrection."] = "正在等待此玩家接受復活。"
L["Warlock"] = "術士"
L["Warn About Untrackable Duplicates"] = "警告：無法追蹤的重複數據"
L["Warning"] = "警告"
L["Warning Ping"] = "警告提示音"
L["Warning Sign"] = "警告標誌"
L["WARNING: This will permanently overwrite settings in your '"] = "警告：此動作將永久覆寫你的「"
L["Warnings + Errors"] = "警告＋錯誤"
L["Warrior"] = "戰士"
L["Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."] = "監控你自己職業提供的團隊增益效果，並在你切換角色時跟隨你。關閉此項可於下方手動選擇要監控的增益效果。"
L["Weight"] = "字重"
--[[Translation missing --]]
--[[ L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=]--]] 
L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = "當你的群組換行至多於一列時會發生的情況。需將群組錨點設為置中位置。「預設」：所有群組會保持一起置中，因此隨著團隊人數增加會橫向偏移。「固定」：最初的群組維持原位，多出的群組則顯示於其中一側。"
L["What should '%s' do with this setting?"] = "「%s」應該如何處理此設定？"
--[[Translation missing --]]
--[[ L["What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."] = "What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."--]] 
L["What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."] = "提示框的附加對象。「遊戲預設」交由 Blizzard 自行決定位置；「游標」跟隨滑鼠；「單位框架」則將其固定於你所懸停的框架。"
L["What to Export"] = "要匯出的項目"
L["What to Import"] = "要匯入的項目"
--[[Translation missing --]]
--[[ L["What's new in %s"] = "What's new in %s"--]] 
L["When \"%s\" selected:"] = "當選擇「%s」時："
--[[Translation missing --]]
--[[ L["When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."] = "When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."--]] 
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "自動偵測關閉時，請手動選擇要監控的團隊增益效果。"
L["When disabled: Click spell to open Binding Editor."] = "停用時：點擊法術以開啟綁定編輯器。"
L["When enabled, a new profile will be automatically"] = "啟用時，將自動建立新設定檔"
--[[Translation missing --]]
--[[ L["When enabled, a spark at the end of the health bar shows when incoming heals would overheal."] = "When enabled, a spark at the end of the health bar shows when incoming heals would overheal."--]] 
L["When enabled, all pips use a single custom color instead of the class-specific default."] = "啟用後，所有資源點使用單一自訂顏色而非職業特定預設顏色"
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "啟用後，所有角色圖示在非戰鬥時顯示，以下過濾器僅在戰鬥中生效"
L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "啟用時，在框架上點擊施法法術也會將該單位設為你的目標。個別綁定可在綁定編輯器中覆寫此設定。"
L["When enabled, click-casting bindings will be"] = "啟用後，點選施法綁定將會"
L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "啟用時，飛行狀態下點擊施法綁定將暫時停用。"
L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "啟用時，騎乘或處於德魯伊飛行型態時點擊施法綁定將暫時停用。"
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "啟用後，Masque 美化光環圖示和邊框，DF 邊框設定將被禁用"
L["When enabled, shows incoming heals even if they would overheal."] = "啟用時，即使會造成過度治療，仍會顯示即將到來的治療。"
L["When enabled, the group you are in will always be displayed first."] = "啟用時，你所在的群組將永遠優先顯示。"
L["When enabled: Click spell, press key to bind instantly."] = "啟用時：點擊法術，按下按鍵即可立即綁定。"
--[[Translation missing --]]
--[[ L["When it shows."] = "When it shows."--]] 
--[[Translation missing --]]
--[[ L["When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."] = "When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."--]] 
L["when switching to this spec"] = "切換至此專精時"
--[[Translation missing --]]
--[[ L["When the frame shows (combat, group, target)."] = "When the frame shows (combat, group, target)."--]] 
L["When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."] = "此提示框在你處於戰鬥中時顯示的時機，與戰鬥外設定各自獨立。設為「永不」則戰鬥中不會有任何按鍵能顯示它。若已在懸停時按下或放開「按住」按鍵，提示框會立即隨之更新。"
L["When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."] = "此提示框在你處於戰鬥外時顯示的時機。「永遠」會在懸停時顯示；「按住」選項需要按住該按鍵；「永不」則會將其隱藏。"
L["When using any spell binding on a dead target,"] = "對死亡目標使用任何法術綁定時，"
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "當你進入符合的內容時，版面的覆寫會套用在你的全域設定之上。若無符合的版面，將直接使用全域設定。"
--[[Translation missing --]]
--[[ L["Where incoming heals sit on the bar."] = "Where incoming heals sit on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where it sits, offsets."] = "Where it sits, offsets."--]] 
--[[Translation missing --]]
--[[ L["Where its text and markers sit, left and right offsets."] = "Where its text and markers sit, left and right offsets."--]] 
--[[Translation missing --]]
--[[ L["Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."] = "Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."--]] 
L["Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."] = "邊框顏色的來源。「靜態」使用下方的顏色；「職業」與「職責」則由單位讀取，讓邊框無需閱讀名稱即可告訴你正在看的是誰。"
L["Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."] = "著色蓋層位於框架上的位置。「完整」覆蓋整條長條；邊緣選項則保留中間區域清晰可見，讓你仍能閱讀生命值與文字。"
L["Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."] = "驅散顯示相對於其他框架元件的層級位置。提高可使其繪製於吸收與治療預測之上，降低則使其位於其下方。「僅在目前生命值顯示」會忽略此設定，並永遠保持在其下方。"
--[[Translation missing --]]
--[[ L["Where the shield sits on the bar."] = "Where the shield sits on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where the tooltip opens."] = "Where the tooltip opens."--]] 
--[[Translation missing --]]
--[[ L["Where things sit on the frame: which side, which corner, offsets, and which way icons grow."] = "Where things sit on the frame: which side, which corner, offsets, and which way icons grow."--]] 
L["Where this applies"] = "此設定的適用範圍"
--[[Translation missing --]]
--[[ L["WHERE?"] = "WHERE?"--]] 
--[[Translation missing --]]
--[[ L["whether click-casting is on, and the settings every click-casting profile shares"] = "whether click-casting is on, and the settings every click-casting profile shares"--]] 
--[[Translation missing --]]
--[[ L["whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"] = "whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"--]] 
--[[Translation missing --]]
--[[ L["whether Unit Frames is on, and text templates under other names"] = "whether Unit Frames is on, and text templates under other names"--]] 
L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "選擇播放警報聲音的音效主控模式。主音量即使在音效或音樂靜音的情況下，也能保持警報聲音可聽見。"
L["Which aura data source would you like to use?"] = "你想使用哪種光環資料來源？"
--[[Translation missing --]]
--[[ L["WHICH AURA?"] = "WHICH AURA?"--]] 
--[[Translation missing --]]
--[[ L["Which buffs show (Player shows yours, Target shows all)."] = "Which buffs show (Player shows yours, Target shows all)."--]] 
L["Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."] = "群組從框架區域的哪個角落開始，以及其填滿的方向。此區域的大小固定為容納全部八個群組，因此未使用的空間會落在相反側。"
--[[Translation missing --]]
--[[ L["Which debuffs show (Target shows enemy debuffs)."] = "Which debuffs show (Target shows enemy debuffs)."--]] 
--[[Translation missing --]]
--[[ L["Which debuffs the Dispellable row means."] = "Which debuffs the Dispellable row means."--]] 
--[[Translation missing --]]
--[[ L["Which edge it sits on, offsets."] = "Which edge it sits on, offsets."--]] 
L["Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."] = "群組的玩家從哪一端開始填入。若群組玩家人數少於五人，空缺會留在相反的一端。"
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."] = "顯示元件使用的過濾器依模式區分，因此隊伍與團隊各自保留獨立選擇。自訂過濾器的法術內容為帳號共用。"
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."] = "顯示元件使用的過濾器依模式區分，因此隊伍與團隊各自保留獨立選擇。過濾器「包含」的內容並非依模式區分：編輯其法術會同時變更兩者。"
--[[Translation missing --]]
--[[ L["Which icon?"] = "Which icon?"--]] 
L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "長條顯示哪些即將到來的治療：所有來源、僅你自己，或僅來自他人。"
--[[Translation missing --]]
--[[ L["WHICH KIND OF GROUP?"] = "WHICH KIND OF GROUP?"--]] 
L["Which part of the element the text is pinned to. Offset X and Y then nudge it from there."] = "文字固定於元件的哪個部位。偏移 X 與 Y 會由該處微調位置。"
--[[Translation missing --]]
--[[ L["Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."] = "Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."--]] 
L["Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."] = "提示框上方的物件以哪個點懸掛。在「遊戲預設」下會變灰，因為由 Blizzard 決定位置。"
--[[Translation missing --]]
--[[ L["Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."] = "Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."--]] 
--[[Translation missing --]]
--[[ L["Which side of the frame it is on, offsets."] = "Which side of the frame it is on, offsets."--]] 
L["Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."] = "整個寵物區塊位於你的隊伍或團隊框架的哪一側。使用下方的偏移量從該處微調。"
L["While editing, each setting shows its override status:"] = "編輯時，每項設定都會顯示其覆寫狀態："
L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "你身處團隊中時只能編輯目前使用中的版面。離開團隊以編輯其他版面。"
L["White"] = "白色"
L["Whitelist buffs take priority for the expiring indicator."] = "白名單增益效果在即將到期指示器中享有優先權。"
L["WHITELISTED"] = "白名單"
--[[Translation missing --]]
--[[ L["Who Cast It"] = "Who Cast It"--]] 
--[[Translation missing --]]
--[[ L["Who is worth casting Power Infusion on, and how that shows on the frame."] = "Who is worth casting Power Infusion on, and how that shows on the frame."--]] 
L["Whole Alpha Pulse"] = "整體透明度脈動"
L["Width"] = "寬度"
L["Width / Length"] = "寬度／長度"
--[[Translation missing --]]
--[[ L["Width, height, scale and frame fading."] = "Width, height, scale and frame fading."--]] 
--[[Translation missing --]]
--[[ L["Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."] = "Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."--]] 
L["Will auto-create on switch"] = "切換時將自動建立"
L["Will replace existing Mythic layout"] = "將取代現有的史詩版面"
L["Wipe"] = "滅團"
L["Wizard"] = "精靈"
L["Wizard '%s' saved!"] = "精靈「%s」已儲存！"
L["Wizard Builder"] = "精靈製作工具"
L["Wizard Details"] = "精靈詳情"
L["Wizard Name:"] = "精靈名稱："
L["Works when hovering frames. Action bars work when not hovering."] = "懸停於框架上時有效。未懸停時動作條有效。"
L["World bosses, outdoor raids (1-40)"] = "世界頭目、戶外團隊副本（1-40）"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = [=[你想在光環設計師旁保留標準增益效果圖示，
還是讓它完全取代？]=]
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = "你是想保留原有的增益圖示並與 Aura Designer 同時使用，還是讓 Aura Designer 完全取代它們？"
L["Would you like to set up your aura filters?"] = "是否要設定光環過濾規則？"
L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "WoW 12.0.5 版本移除了外掛程式對暴雪隊伍框架光環資料的存取權限。暴雪的原始碼已不再可用；DandersFrames 已自動切換到直接 API。"
L["Wrap"] = "換行"
L["Wrap Spacing"] = "換行間距"
L["X Color"] = "X 顏色"
L["X Mark"] = "X 標記"
L["X Position"] = "X 位置"
L["X Size"] = "X 大小"
L["Y Position"] = "Y 位置"
L["Yellow"] = "黃色"
L["Yellow=high, Orange=highest, Red=tanking."] = "黃色=高，橘色=最高，紅色=坦克中。"
L["Yes"] = "是"
L["Yes, set it up"] = "是，開始設定"
L["You already have a filter with that name. Name the imported filter:"] = "你已有相同名稱的過濾器。請為匯入的過濾器命名："
L["You already have a filter with these spells: \"%s\". Import a separate copy anyway?"] = "你已有包含這些法術的過濾器：「%s」。仍要匯入另一個複本嗎？"
L["You are not in a guild."] = "你不在公會中。"
L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."] = "你可以啟用或停用已顯示的法術，但無法新增新法術。請建立自訂過濾器以新增自己的法術。"
L["You can re-enable this warning by typing: /df debug cc resetconflict"] = "你可輸入 /df debug cc resetconflict 以重新啟用此警告"
L["Your bindings were copied to this new profile. You can customize it in the Profiles tab."] = "你的綁定已複製到此新設定檔。你可在設定檔分頁中自訂它。"
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."] = "Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."--]] 
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."] = "Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."--]] 
--[[Translation missing --]]
--[[ L["Your modules"] = "Your modules"--]] 
L["Your nickname (broadcast)"] = "你的暱稱（廣播）"
L["YOUR PROFILES"] = "你的設定檔"
L["Your UI Scale is already pixel-perfect for this resolution."] = "你的 UI 縮放在此解析度下已是像素完美。"
--[[Translation missing --]]
--[[ L["You're using %s. Running both may show two sets of frames, so turn one off."] = "You're using %s. Running both may show two sets of frames, so turn one off."--]] 
L["Z to A"] = "Z 到 A"
L["Zoom Icon"] = "縮放圖示"

