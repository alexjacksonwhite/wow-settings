-- Populate DF_AllLocales["koKR"] so Core.lua's ADDON_LOADED handler
-- can apply this locale's translations as an overlay if the user's
-- languageOverride selects it. No AceLocale interaction here — the
-- overlay step happens once the SavedVariable is actually populated,
-- which is only guaranteed at ADDON_LOADED time (not file-scope).
DF_AllLocales = DF_AllLocales or {}
DF_AllLocales.koKR = {}
local L = DF_AllLocales.koKR
L["    Show Frame Glow"] = "프레임 반짝임 표시"
L["    Show ZZZ Icon"] = "ZZZ 아이콘 표시"
L["— (shared across specs)"] = "— (모든 전문화가 공유)"
L["— click to edit"] = "— 클릭으로 수정"
L[" filter"] = "필터"
L[" filters"] = "필터"
L[" indicator"] = "표시기"
L[" indicators"] = "표시기"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ 알림: 클릭 방지된 아이콘에는 툴팁이 표시되지 않습니다."
L["' profile."] = " ' 프로필."
L[" then "] = "그러면"
L["\"%s\" will be overwritten."] = "“%s”|1으로;로; 덮어씌웁니다."
L["%"] = "%"
L["%d - %d players"] = "%d - %d명"
--[[Translation missing --]]
--[[ L["%d bindings"] = "%d bindings"--]] 
L["%d binds"] = "%d개 등록"
L["%d blacklisted"] = "블랙리스트 %d개"
--[[Translation missing --]]
--[[ L["%d changed from default"] = "%d changed from default"--]] 
--[[Translation missing --]]
--[[ L["%d custom"] = "%d custom"--]] 
L["%d filters"] = "필터 %d개"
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
L["%d of %d IDs"] = "%d / %d ID"
--[[Translation missing --]]
--[[ L["%d of %d on"] = "%d of %d on"--]] 
--[[Translation missing --]]
--[[ L["%d of %d parts linked"] = "%d of %d parts linked"--]] 
--[[Translation missing --]]
--[[ L["%d of %d spells"] = "%d of %d spells"--]] 
L["%d of %d tracked"] = "%d / %d 추적됨"
L["%d overridden"] = "%d개 설정 변경됨"
L["%d override"] = "%d개 설정 변경"
L["%d overrides"] = "%d개 설정 변경"
L["%d players"] = "%d명"
L["%d received"] = "%d개 수신됨"
L["%d rules"] = "규칙 %d개"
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
L["%d spells"] = "주문 %d개"
--[[Translation missing --]]
--[[ L["%d spells, from your Triggers"] = "%d spells, from your Triggers"--]] 
--[[Translation missing --]]
--[[ L["%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."] = "%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."--]] 
L["%d%% and above"] = "%d%% 이상"
L["%d-%d players"] = "%d-%d명"
L["%d-%d%%"] = "%d-%d%%"
L["%d-%ds"] = "%d-%d초"
L["%ds and above"] = "%d초 이상"
--[[Translation missing --]]
--[[ L["%s - %s half"] = "%s - %s half"--]] 
--[[Translation missing --]]
--[[ L["%s - %s quarter"] = "%s - %s quarter"--]] 
--[[Translation missing --]]
--[[ L["%s - Full ring"] = "%s - Full ring"--]] 
L["%s - Position"] = "%s - 위치"
L["%s (%s only)"] = "%s (%s 전용)"
L["%s (%s)"] = "%s (%s)"
L["%s (Copy)"] = "%s (복사본)"
L["%s (currently %s)"] = "%s (현재 프로필 %s)"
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

Editing a filter changes it everywhere it is used.]=] ] = [=[%s|1은;는; 오라 목록으로 이 페이지에서 제작합니다. 각 디스플레이는 자기 페이지에서 원하는 오라를 선택합니다:

%s
%s
%s — 필터 그룹 내부

%s|1은;는; 다른 방식으로 작동합니다: 이들 카테고리는 블리자드 기본 설정이라 수정할 수 없으며 디버프 바 페이지에서 선택합니다. 오라 디자이너 디버프 그룹도 같은 카테고리를 사용합니다.

필터를 수정하면 해당 필터가 사용되는 모든 곳에 변경 사항이 적용됩니다.]=]
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s|1은;는; 오라 목록으로 이 페이지에서 제작합니다. 각 디스플레이는 자기 페이지에서 원하는 오라를 선택합니다:

%s
%s
%s — 필터 그룹 내부

%s|1은;는; 다른 방식으로 작동합니다: 이들 카테고리는 블리자드 기본 설정이라 수정할 수 없으며 디버프 바 페이지에서 선택합니다. 오라 디자이너 디버프 그룹도 같은 카테고리를 사용합니다.

필터를 수정하면 해당 필터가 사용되는 모든 곳에 변경 사항이 적용됩니다.]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s|1이;가; 감지되었습니다.
어떤 클릭 시전 애드온을 사용할까요?]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s|1이;가; 감지되었습니다.
어떤 클릭 시전 애드온을 사용할까요?]=]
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
L["%s or %s"] = "%s 또는 %s"
--[[Translation missing --]]
--[[ L["%s reset to defaults in profile %s."] = "%s reset to defaults in profile %s."--]] 
L["%s settings reset to defaults."] = "%s 설정이 기본값으로 초기화됩니다."
--[[Translation missing --]]
--[[ L["%s shown"] = "%s shown"--]] 
--[[Translation missing --]]
--[[ L["%s style: %s"] = "%s style: %s"--]] 
--[[Translation missing --]]
--[[ L["%s: %s position"] = "%s: %s position"--]] 
--[[Translation missing --]]
--[[ L["%s: %s size & style"] = "%s: %s size & style"--]] 
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%s전역 설정: 80%s %s— 설정을 전역 설정에 일치시키며, 변경한 설정값은 저장 안함%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%s설정 조정%s %s— 전역 설정과 다르게 설정합니다. 초기화를%s %s클릭하면%s %s원래대로 돌아갑니다.%s"
--[[Translation missing --]]
--[[ L["%s's settings for every linked part are copied to %s now."] = "%s's settings for every linked part are copied to %s now."--]] 
L["(%d found)"] = "(%d개 발견됨)"
L["(click header to edit)"] = "(헤더 클릭으로 수정)"
L["(Empty)"] = "(비어 있음)"
L["(Global: %s)"] = "(전역: %s)"
L["(missing)"] = "(누락됨)"
L["(none)"] = "(없음)"
L["(offline)"] = "(오프라인)"
L["(skipped)"] = "(생략)"
L["..."] = "..."
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=[?

현재 설정을 복사한 다음 상단의 선택한 가져오기 카테고리에 적용합니다.]=]
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=[?

현재 설정을 복사한 다음 상단의 선택한 가져오기 카테고리에 적용합니다.]=]
L["[Char]"] = "[캐릭]"
L["[Cus]"] = "[사용자]"
L["[Gen]"] = "[일반]"
L["[Linked]"] = "[연결됨]"
L["[Override]"] = "[설정 변경]"
L["[Party]"] = "[파티]"
L["[Raid]"] = "[공격대]"
L["[Unassigned]"] = "[미할당]"
L["+ Add"] = "+ 추가"
L["+ Add aura"] = "+ 오라 추가"
L["+ Add Indicator"] = "+ 표시기 추가"
L["+ Add Layout"] = "+ 레이아웃 추가"
L["+ Add Option"] = "+ 옵션 추가"
L["+ Add Step"] = "+ 단계 추가"
L["+ Add Trigger"] = "+ 트리거 추가"
L["+ Create Group"] = "+ 그룹 만들기"
L["+ Drop Item"] = "+ 아이템 놓기"
L["+ Import Filter"] = "+ 필터 가져오기"
L["+ New"] = "+ 새로 추가"
L["+ New Buff Filter"] = "+ 새 버프 필터"
L["+ New Wizard"] = "+ 새 설정 마법사"
L["+%d triggers"] = "+%d개 트리거"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = [=[• 특정 버프나 디버프 표시에 문제가 있나요?
• 이 마법사는 올바른 오라 설정을 선택하는 데 도움을 줍니다.]=]
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = [=[• 특정 버프나 디버프 표시에 문제가 있나요?
• 이 마법사는 올바른 오라 설정을 선택하는 데 도움을 줍니다.]=]
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• 이름 텍스트
• 생명력 텍스트
• 상태 텍스트 (죽음/오프라인)
• 버프 중첩 및 지속시간
• 디버프 중첩 및 지속시간
• 소환수 프레임 텍스트
• 대상을 향한 주문 지속시간
• 생존기 아이콘 지속시간
• 상태 아이콘 텍스트 (부활, 소환 등)
• 파티 라벨 (공격대)]=]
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
• Pinned Frames]=] ] = [=[• 이름 텍스트
• 생명력 텍스트
• 상태 텍스트 (죽음/오프라인)
• 버프 중첩 및 지속시간
• 디버프 중첩 및 지속시간
• 소환수 프레임 텍스트
• 대상을 향한 주문 지속시간
• 생존기 아이콘 지속시간
• 상태 아이콘 텍스트 (부활, 소환 등)
• 파티 라벨 (공격대)
• 주문 대상 목록
• 나를 향한 시전 알림
• 오라 디자이너 표시기
• 고정된 프레임]=]
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• 이름 텍스트
• 생명력 텍스트
• 상태 텍스트 (죽음/오프라인)
• 버프 중첩 및 지속시간
• 디버프 중첩 및 지속시간
• 소환수 프레임 텍스트
• 대상을 향한 주문 지속시간
• 생존기 아이콘 지속시간
• 상태 아이콘 텍스트 (부활, 소환 등)
• 파티 라벨 (공격대)]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• 권장 기본값은 대부분의 플레이어에게 잘 작동합니다
• 수동으로 모든 필터 옵션을 미세 조정할 수 있습니다]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• 권장 기본값은 대부분의 플레이어에게 잘 작동합니다
• 수동으로 모든 필터 옵션을 미세 조정할 수 있습니다]=]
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
• Pinned Frames]=] ] = [=[• 텍스트 디자이너 (이름, 생명력, 상태 및 사용자 지정 텍스트)
• 버프 중첩 및 지속시간
• 디버프 중첩 및 지속시간
• 소환수 프레임 텍스트
• 대상을 향한 주문 지속시간
• 생존기 아이콘 지속시간
• 모든 아이콘 텍스트 (부활, 소환 등)
• 파티 라벨 (공격대)
• 주문 대상 목록
• 나를 향한 시전 알림
• 오라 디자이너 표시기
• 고정된 프레임]=]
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
• Pinned Frames]=] ] = [=[• 텍스트 디자이너 (이름, 생명력, 상태 및 사용자 지정 텍스트)
• 버프 중첩 및 지속시간
• 디버프 중첩 및 지속시간
• 소환수 프레임 텍스트
• 대상을 향한 주문 지속시간
• 생존기 아이콘 지속시간
• 모든 아이콘 텍스트 (부활, 소환 등)
• 파티 라벨 (공격대)
• 주문 대상 목록
• 나를 향한 시전 알림
• 오라 디자이너 표시기
• 고정된 프레임]=]
L["0=Auto, Higher=On top of more elements"] = "0=자동, 높은 값=높을수록 더 많은 요소의 위에 표시"
L["1"] = "1"
L["1 = High"] = "1 = 높음"
L["1 filter"] = "필터 1개"
L["1 received"] = "1개 수신됨"
L["1 rule"] = "규칙 1개"
L["1. Open ElvUI config with %s/ec%s"] = "1. %s/ec%s로 ElvUI 설정을 엽니다"
L["10 = Low"] = "10 = 낮음"
L["12.1 AuraContainer factory (build, filters, capability gate)"] = "12.1 AuraContainer 팩토리 (제작, 필터, 기능 검증)"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. %s유닛프레임%s으로 이동합니다 (왼쪽 사이드바)"
L["20 (Fixed)"] = "20인 (고정)"
L["20 players (fixed)"] = "20인 (고정)"
L["25 icons from Google Material Symbols (Apache 2.0)"] = "Google Material Symbols 아이콘 25개 (Apache 2.0)"
--[[Translation missing --]]
--[[ L["2D Portrait"] = "2D Portrait"--]] 
L["3. Click %sGeneral%s at the top"] = "3. 상단의 %s일반%s을 클릭합니다"
--[[Translation missing --]]
--[[ L["3D Model"] = "3D Model"--]] 
--[[Translation missing --]]
--[[ L["3D Portrait"] = "3D Portrait"--]] 
--[[Translation missing --]]
--[[ L["3D Rotation"] = "3D Rotation"--]] 
--[[Translation missing --]]
--[[ L["3D Zoom"] = "3D Zoom"--]] 
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. %s비활성화된 블리자드 프레임%s 옵션까지 스크롤을 내립니다"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. %s그룹별 프레임%s에서 %s파티%s와 %s공격대%s 체크를 끕니다"
L["6. Click the reload button when prompted"] = "6. 팝업 창이 나오면 리로드 버튼을 클릭합니다"
L["A bar that drains as it expires"] = "만료 시점까지 줄어드는 바"
L["A condition group is empty and is being ignored."] = "조건 그룹이 비어 있으므로 무시됩니다."
--[[Translation missing --]]
--[[ L["a debuff shows if it fits any ticked Show row."] = "a debuff shows if it fits any ticked Show row."--]] 
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[알아둘 사항:

- 파티 전용 — 공격대 프레임은 지원하지 않습니다.

- 직업, 역할, 종족, 성별이 같은 두 멤버는 분리가 불가능하므로 아이콘이 표시되지 않습니다. (이름으로 경고가 됩니다)

- 이는 공식적으로 지원되지 않는 블리자드 내부 작동 방식에 의존합니다. 블리자드는 언제든 이를 변경할 수 있으며 변경시엔 해당 기능은 작동을 멈추며 수정할 방법은 없습니다. 기능이 유지된다는 보장이 없다는 것입니다.]=]
--[[Translation missing --]]
--[[ L["A filter cannot drive this effect."] = "A filter cannot drive this effect."--]] 
--[[Translation missing --]]
--[[ L["A frame links to one other frame, so this replaces their current links."] = "A frame links to one other frame, so this replaces their current links."--]] 
L["A layout with this name already exists in %s"] = "%s에 이미 있는 레이아웃 이름입니다"
L["A newer version is available (%s). Get it on CurseForge."] = "새 버전이 있습니다. (%s) CurseForge에서 받으세요."
L["A page in this category has an overridden setting."] = "이 카테고리 내 페이지에 변경한 설정이 있습니다."
--[[Translation missing --]]
--[[ L["A page in this category has settings the layout changes."] = "A page in this category has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."] = "A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."--]] 
L["a placed indicator to remove it from the frame"] = "으로 배치된 표시기를 프레임에서 제거합니다"
L["a placed indicator to reposition it on the frame"] = "로 프레임에 배치된 표시기의 위치를 조정합니다"
--[[Translation missing --]]
--[[ L["A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."] = "A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."--]] 
L["A profile with this name already exists"] = "이미 같은 이름의 프로필이 있습니다"
L["A resurrection is being cast on this player."] = "부활 주문이 이 플레이어에게 시전되고 있습니다."
--[[Translation missing --]]
--[[ L["A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."] = "A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."--]] 
--[[Translation missing --]]
--[[ L["A ring holds at most %d bars."] = "A ring holds at most %d bars."--]] 
L["A row of icons that arranges itself as auras come and go."] = "오라가 걸리거나 사라질 때 자체 정렬되는 아이콘 가로 줄입니다."
L["A short guide to filters and the displays that use them."] = "필터와 필터를 사용하는 디스플레이에 대한 간략한 가이드입니다."
L["A small coloured square"] = "색이 입혀진 작은 사각형"
L["A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."] = "아이콘 모서리의 작은 표식입니다. 색상을 변경하는 것보다 축소했을 때 사라지지 않고 더 잘 남아있으며 해제 테두리하고도 같이 표시됩니다."
L["A to Z"] = "이름순"
--[[Translation missing --]]
--[[ L["A UI reload is needed"] = "A UI reload is needed"--]] 
L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = [=[WoW API 변경으로 인해 적이 대상으로 잡고 있는 파티나 공대원을 애드온이 감지할 수 없습니다. 그룹 프레임 상의 주문 대상 알림은 더 이상 작동하지 않아 비활성화되었습니다.

나를 향한 시전 디스플레이는 계속 작동하며, 나를 대상으로 하는 주문을 경고합니다.]=]
L["Abbreviate"] = "축약"
L["Abbreviate (K/M)"] = "숫자 축약 (K/M)"
L["Above Health Bar"] = "생명력 바 위"
L["Above Owner"] = "소환수 주인 위"
L["Above Party"] = "파티 위"
L["Above Raid"] = "공격대 위"
L["Absorb Amount"] = "흡수량"
L["Absorb Shield"] = "보호막"
L["Absorbs"] = "흡수 효과"
L["Accept from"] = "수락:"
L["Accepted Text"] = "수락 텍스트"
L["Actions"] = "작업"
L["active"] = "활성화"
L["Active"] = "활성화"
L["Active Bindings"] = "사용 중인 단축키"
L["Active Bindings (%d)"] = "사용 중인 단축키 (%d)"
L["ACTIVE INDICATORS"] = "사용 중인 표시기"
L["Active:"] = "활성화:"
L["Actually, disable it"] = "비활성화 하겠습니다."
L["Add"] = "추가"
L["Add #showtooltip"] = "#showtooltip 추가"
L["Add /stopcasting"] = "/stopcasting 추가"
L["ADD A DEBUFF GROUP"] = "디버프 그룹 추가"
L["ADD A LAYOUT GROUP"] = "레이아웃 그룹 추가"
L["Add a nickname"] = "닉네임 추가"
L["ADD AN INDICATOR"] = "표시기 추가"
L["Add aura"] = "오라 추가"
--[[Translation missing --]]
--[[ L["Add Bar"] = "Add Bar"--]] 
L["Add Color Stop"] = "색상 중지 지점 추가"
L["Add Filter"] = "필터 추가"
L["Add from"] = "추가:"
--[[Translation missing --]]
--[[ L["Add from a Filter"] = "Add from a Filter"--]] 
--[[Translation missing --]]
--[[ L["Add from a Spell"] = "Add from a Spell"--]] 
L["Add from Database"] = "데이터베이스에서 추가"
L["Add from:"] = "추가:"
L["Add Group"] = "그룹 추가"
--[[Translation missing --]]
--[[ L["Add Indicator"] = "Add Indicator"--]] 
L["Add Item"] = "아이템 추가"
L["Add Layout"] = "레이아웃 추가"
L["Add New Binding"] = "단축키 추가"
L["Add Nickname"] = "닉네임 추가"
L["Add Offline Player"] = "오프라인 플레이어 추가"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[명단에서 공대원을 추가하거나
빠른 추가 버튼을 사용하세요]=]
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[명단에서 공대원을 추가하거나
빠른 추가 버튼을 사용하세요]=]
--[[Translation missing --]]
--[[ L["Add players here to watch only them."] = "Add players here to watch only them."--]] 
--[[Translation missing --]]
--[[ L["Add Ring"] = "Add Ring"--]] 
L["Add Text Element"] = "텍스트 요소 추가"
--[[Translation missing --]]
--[[ L["Add to my frames"] = "Add to my frames"--]] 
L["Add Trigger"] = "트리거 추가"
L["Added"] = "추가됨"
L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."] = "알 수 없는 주문 ID로 #%d 추가됨 — ID가 유효한 경우 이름과 아이콘이 표시됩니다."
L["Added %s."] = "%s|1이;가; 추가됨."
--[[Translation missing --]]
--[[ L["Additional Filters"] = "Additional Filters"--]] 
L["Additive (ADD)"] = "가산 (ADD)"
L["Addon Language"] = "애드온 언어"
L["Addon nicknames conflict"] = "애드온 닉네임 충돌"
L["Adjust For Frame Border"] = "프레임 테두리에 맞게 조정"
L["ADVANCED"] = "고급"
L["Advanced"] = "고급"
--[[Translation missing --]]
--[[ L["Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."] = "Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."--]] 
L["Affected Elements"] = "적용되는 요소"
L["AFK"] = "자리 비움"
L["AFK Icon"] = "자리 비움 아이콘"
L["Aggro"] = "어그로"
L["AGGRO"] = "어그로"
L["Aggro Flag"] = "어그로 표시"
L["Aggro Highlight"] = "어그로 강조"
L["Aggro Settings"] = "어그로 설정"
L["Alert Below (%)"] = "이하일 때 경고 (%)"
L["Alert Below (seconds)"] = "이하일 때 경고 (초)"
L["Alert if anyone is missing the buff"] = "버프가 없는 사람이 있으면 경고"
L["Alert only if nobody has the buff"] = "전원 버프가 없을 때만 경고"
L["Alert Text"] = "경고 텍스트"
L["Alert When Expiring"] = "끝나갈 때 경고"
L["Alignment"] = "정렬"
L["All"] = "모두"
L["All %s movers are turned off under DandersFrames in /mover config."] = "/mover 설정의 DandersFrames 항목에서 모든 %s 무버가 비활성화되어 있습니다."
L["ALL (AND)"] = "모두 (AND)"
--[[Translation missing --]]
--[[ L["All Addons"] = "All Addons"--]] 
--[[Translation missing --]]
--[[ L["All bindings, custom macros and saved consumables in the profile, and its options"] = "All bindings, custom macros and saved consumables in the profile, and its options"--]] 
L["All buffs"] = "모든 버프"
L["All Buffs"] = "모든 버프"
L["All Categories"] = "모든 카테고리"
L["All Classes"] = "모든 직업"
--[[Translation missing --]]
--[[ L["All Content"] = "All Content"--]] 
L["All Debuffs"] = "모든 디버프"
L["All Dispellable"] = "모든 해제 가능 디버프"
L["All Frames"] = "전체 프레임"
L["All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."] = "전체 프레임은 마우스를 아무 프레임에나 올려도 전체 유닛 프레임을 들어올려 모든 파티가 표시되고 클릭할 수 있습니다."
--[[Translation missing --]]
--[[ L["All good. Nothing needs your attention."] = "All good. Nothing needs your attention."--]] 
L["All Incoming"] = "모든 받는 치유"
L["All macros already imported."] = "모든 매크로를 이미 가져왔습니다."
L["All nicknames"] = "모든 닉네임"
--[[Translation missing --]]
--[[ L["All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"] = "All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"--]] 
L["All players in a unified grid. Sorting applies raid-wide."] = "통합된 격자 프레임에 모든 플레이어를 넣습니다. 공격대 전체에 정렬이 적용됩니다."
--[[Translation missing --]]
--[[ L["All Spells"] = "All Spells"--]] 
L["ALL triggers must be active"] = "모든 트리거가 활성화되야 합니다"
--[[Translation missing --]]
--[[ L["All unit frame settings and positions, including the Unit Frames Settings page"] = "All unit frame settings and positions, including the Unit Frames Settings page"--]] 
L["Alpha"] = "불투명도"
L["Alphabetical"] = "이름순"
L["Alphabetical (within class/role)"] = "이름순 (직업/역할 기준)"
L["Already added."] = "이미 추가되었습니다."
--[[Translation missing --]]
--[[ L["Already added. Remove it from the list below to change it."] = "Already added. Remove it from the list below to change it."--]] 
L["Already in this filter."] = "이 필터에 이미 있습니다."
L["Already tracked in Any Buff."] = "모든 버프에서 이미 추적 중입니다."
L["Already tracked in My Buffs."] = "내 버프에서 이미 추적 중입니다."
--[[Translation missing --]]
--[[ L["Also checked with auto-detect on, for the buffs your class can cast."] = "Also checked with auto-detect on, for the buffs your class can cast."--]] 
L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "클릭 시전 시 이 유닛을 대상으로 지정합니다. 전역 '클릭 시전 시 대상이 되는 유닛' 설정보다 우선합니다."
L["Also used by: %s"] = "사용되는 다른 곳: %s"
L["Always"] = "항상"
L["Always First"] = "항상 맨 앞에"
L["Always Green"] = "항상 녹색으로"
L["Always Last"] = "항상 맨 뒤에"
--[[Translation missing --]]
--[[ L["Always separate"] = "Always separate"--]] 
L["Ambience"] = "환경 소리"
L["An icon, square or bar, wherever you put it"] = "어디든 놓을 수 있는 아이콘, 사각형, 바"
L["an indicator on the frame to expand its settings"] = "으로 프레임의 표시기 설정을 엽니다"
L["Anchor"] = "고정 지점"
L["Anchor Point"] = "고정 지점"
L["Anchor Position"] = "고정 위치"
L["Anchor To"] = "고정 대상"
L["Anchor To Frames"] = "프레임에 고정"
L["Anchor To Party Frames"] = "파티 프레임에 고정"
L["Anchor To Raid Frames"] = "공격대 프레임에 고정"
L["AND"] = "AND"
L["and"] = "및"
L["Angle  <name>"] = "각도 <이름>"
--[[Translation missing --]]
--[[ L["Animate"] = "Animate"--]] 
L["Animate Health"] = "생명력 바 움직이기"
L["Animate Targeted List"] = "주문 대상 목록 움직이기"
L["Animated Border"] = "움직이는 테두리"
--[[Translation missing --]]
--[[ L["Animation Blend Mode"] = "Animation Blend Mode"--]] 
L["Animation Color"] = "애니메이션 색상"
L["Animation Colour"] = "애니메이션 색상"
L["Animation Frequency"] = "애니메이션 빈도"
L["Animation Inset"] = "애니메이션 여백 삽입"
L["Animation Length"] = "애니메이션 길이"
L["Animation Offset X"] = "애니메이션 X 위치 조정"
L["Animation Offset Y"] = "애니메이션 Y 위치 조정"
L["Animation Particles"] = "애니메이션 입자"
L["Animation Scale"] = "애니메이션 크기 비율"
L["Animation Thickness"] = "애니메이션 두께"
L["Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."] = "애니메이션은 테두리마다 작동해서 공격대 인원이 많을수록 프레임이 떨어집니다. 중요한 알림에만 제한적으로 사용하세요."
--[[Translation missing --]]
--[[ L["Another effect"] = "Another effect"--]] 
--[[Translation missing --]]
--[[ L["Any"] = "Any"--]] 
L["ANY (OR)"] = "아무거나 (OR)"
L["Any Buff"] = "모든 버프"
L["Any buff in the spell database, from any caster — including your own."] = "주문 데이터베이스에 있는 모든 버프이며, 자신을 포함한 모든 시전자가 해당됩니다."
L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "내가 해제할 수 있는지와 상관없이 해제가 되는 모든 디버프입니다."
--[[Translation missing --]]
--[[ L["any debuff with a dispel type."] = "any debuff with a dispel type."--]] 
L["Any Dispel Type"] = "모든 해제 유형"
--[[Translation missing --]]
--[[ L["Any look, driven by one spell"] = "Any look, driven by one spell"--]] 
L["Any Target"] = "모든 대상"
L["ANY trigger activates the effect"] = "어느 트리거든 이 효과를 활성화합니다"
L["Appearance"] = "외형"
L["Apply"] = "적용"
L["Apply to"] = "적용:"
L["Apply to All"] = "모두 적용"
L["Apply to Frames:"] = "프레임에 적용:"
L["Arcane Intellect (Mage)"] = "신비한 지능 (마법사)"
L["are independent of Aura Filters."] = "는 오라 필터의 적용을 받지 않습니다."
L["are secret-tracked"] = "|1이;가; 비밀 값 추적 대상입니다"
L["Are you sure?"] = "확실한가요?"
L["Arena"] = "투기장"
L["Arena header will show using raid1-5 unit IDs"] = "투기장 헤더는 raid1-5 유닛 ID를 사용해 표시됩니다"
L["Arena mode %sDISABLED%s"] = "투기장 모드 %s비활성화%s"
L["Arena mode %sENABLED%s for testing"] = "투기장 모드 %s활성화%s (테스트용)"
L["Arrange Groups In"] = "그룹 배열 방향:"
L["Arrange In"] = "배열 방향"
L["Arrange Players In"] = "플레이어 배열 방향"
--[[Translation missing --]]
--[[ L["Arrangement"] = "Arrangement"--]] 
L["Assist"] = "부공격대장"
L["Assist Text"] = "부공격대장 텍스트"
L["Asterisk  name*"] = "별표 이름*"
L["At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."] = "최소 하나 이상의 주문 ID가 체크되어 있어야 합니다. 주문 체크를 해제하면 추적을 중지합니다."
--[[Translation missing --]]
--[[ L["At most %d rings."] = "At most %d rings."--]] 
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "핸들을 컨테이너, 첫번째 유닛이나 마지막 유닛에 붙입니다."
L["Attach To"] = "붙일 위치"
--[[Translation missing --]]
--[[ L["Attached"] = "Attached"--]] 
--[[Translation missing --]]
--[[ L["Attached (into health)"] = "Attached (into health)"--]] 
--[[Translation missing --]]
--[[ L["Attached (overflows)"] = "Attached (overflows)"--]] 
--[[Translation missing --]]
--[[ L["Attached (wraps back)"] = "Attached (wraps back)"--]] 
L["Attached + Overflow"] = "붙임 + 넘침"
L["Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."] = "붙임은 각 소환수를 주인 프레임 옆에 붙여서 같이 볼 수 있게 됩니다. 소환수 파티로 분리는 모든 소환수를 하나의 블록으로 모아 원하는 곳에 배치할 수 있게 합니다. 이 페이지의 나머지 부분은 선택한 사항에 맞게 변경됩니다."
L["Attached to Health"] = "생명력 바에 붙임"
L["Attached to Owner"] = "소환수 주인 유닛에 붙임"
L["Attack Ping"] = "공격 핑"
L["Aura Blacklist"] = "오라 블랙리스트"
L["Aura Blacklist reset to defaults."] = "오라 블랙리스트가 기본값으로 초기화되었습니다."
--[[Translation missing --]]
--[[ L["Aura Colors"] = "Aura Colors"--]] 
L["Aura Data Source"] = "오라 데이터 출처"
L["Aura Designer"] = "오라 디자이너"
L["Aura Designer (incl. sounds)"] = "오라 디자이너 (소리 포함)"
L["Aura Designer Alpha"] = "오라 디자이너 불투명도"
L["Aura Designer filter groups and effects can use any of these filters."] = "오라 디자이너 필터 그룹과 효과는 이들 필터 중 어느 것이든 사용할 수 있습니다."
L["Aura Designer is active alongside Buffs."] = "오라 디자이너가 버프와 같이 활성화되어 있습니다."
L["Aura Designer is disabled"] = "오라 디자이너가 비활성화 되었습니다."
L["Aura Designer Preset"] = "오라 디자이너 사전 설정"
--[[Translation missing --]]
--[[ L["Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."] = "Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."--]] 
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[오라 디자이너에선 힐러 전문화와 증강 기원사를 지원합니다.
위의 드롭다운 메뉴에서 전문화를 직접 선택해 표시기를 미리 설정해 둘 수 있습니다.]=]
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[오라 디자이너에선 힐러 전문화와 증강 기원사를 지원합니다.
위의 드롭다운 메뉴에서 전문화를 직접 선택해 표시기를 미리 설정해 둘 수 있습니다.]=]
L["Aura Designer Template"] = "오라 디자이너 템플릿"
L["Aura Designer Tooltips"] = "오라 디자이너 툴팁"
L["Aura Duration Update Rate"] = "오라 지속시간 업데이트 빈도"
L["Aura Filter Setup"] = "오라 필터 설정"
L["Aura Filters"] = "오라 필터"
L["Aura Filters only affect the"] = "오라 필터가 적용되는 곳:"
--[[Translation missing --]]
--[[ L["Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."] = "Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."--]] 
L["Aura row drivers: rebuild vs tuning vs style, retargets"] = "오라 가로 줄 드라이버: 재구성 vs 튜닝 vs 스타일, 재대상"
L["Auras"] = "오라"
L["Auras Alpha"] = "오라 불투명도"
L["Auras displayed in the"] = "오라가 표시되는 곳:"
--[[Translation missing --]]
--[[ L["Auto"] = "Auto"--]] 
L["Auto (%s)"] = "자동 (%s)"
L["Auto (detect class)"] = "자동 (직업 감지)"
L["Auto (detect spec)"] = "자동 (전문화 감지)"
L["Auto (detect)"] = "자동 (감지)"
L["Auto (Spec Default)"] = "자동 (전문화 기본값)"
--[[Translation missing --]]
--[[ L["Auto (texture's own)"] = "Auto (texture's own)"--]] 
L["Auto (use client language)"] = "자동 (클라이언트 언어 사용)"
L["Auto Layout"] = "자동 레이아웃"
--[[Translation missing --]]
--[[ L["Auto Layout \"%s\" is active"] = "Auto Layout \"%s\" is active"--]] 
L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."] = "자동 레이아웃 \"%s\"|1이;가; 활성화되었습니다. 프레임을 이동하려면 자동 레이아웃 페이지에서 잠금을 해제하세요."
L["Auto Layouts"] = "자동 레이아웃"
L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "자동 레이아웃은 고정된 프레임의 표시 여부(활성화)만 변경할 수 있습니다. 그 외의 모든 고정 프레임 설정은 레이아웃 간에 공유됩니다."
--[[Translation missing --]]
--[[ L["Auto Layouts change your raid frames by content. Party frames are not affected."] = "Auto Layouts change your raid frames by content. Party frames are not affected."--]] 
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "자동 레이아웃은 공격대 전용 기능입니다. 공격대 모드로 전환하면 콘텐츠 유형과 그룹 크기별로 자동 레이아웃 전환을 설정할 수 있습니다."
L["Auto Layouts is disabled"] = "자동 레이아웃이 비활성화됨"
L["Auto Layouts module not loaded."] = "자동 레이아웃 모듈이 로드되지 않았습니다."
L["Auto-add DPS"] = "딜러 자동 추가"
L["Auto-add Healers"] = "힐러 자동 추가"
L["Auto-add Tanks"] = "탱커 자동 추가"
L["Auto-create disabled"] = "자동 생성 비활성화됨"
L["Auto-Create Profiles"] = "프로필 자동 생성"
L["Auto-create profiles disabled. Profiles will not be created for new loadouts."] = "프로필 자동 생성 비활성화됨. 특성 구성을 새로 만들 때 프로필이 생성되지 않습니다."
L["Auto-create profiles enabled."] = "프로필 자동 생성 활성화됨."
L["Auto-create profiles for loadouts"] = "특성 구성마다 별도의 프로필 자동 생성"
L["Auto-created profile: %s"] = "자동 생성된 프로필: %s"
L["Auto-detect (your class's buff)"] = "자동 감지 (내 직업의 버프)"
L["Auto-Fit Border to Frame Size"] = "테두리를 프레임 크기에 자동으로 맞춤"
--[[Translation missing --]]
--[[ L["Automatic"] = "Automatic"--]] 
L["Automatically add players by role when they join your group."] = "그룹에 참가할 때 역할별로 플레이어를 자동으로 추가합니다."
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "RAID_PLAYER_DISPELLABLE 필터를 통해 플레이어가 해제 가능한 디버프를 자동으로 감지합니다. 해제 오버레이 페이지에서 오버레이를 설정하세요."
L["Auto-Populate"] = "자동 추가"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "자동 프로필 \"%s\" 활성화됨 (%s, %d인)"
L["Auto-profile deactivated (profile deleted)"] = "자동 프로필 비활성화됨 (프로필 삭제됨)"
L["Auto-profile deactivated, using global settings"] = "자동 프로필 비활성화됨. 전역 설정 사용 중"
L["Auto-profile evaluation and runtime overlay"] = "자동 프로필 감정 및 런타임 오버레이"
L["Auto-Profile Overrides"] = "자동 프로필 설정 변경 내역"
L["Auto-share on group join"] = "그룹 참가 시 자동 공유"
L["Auto-Switch by Spec"] = "전문화별 자동 전환"
L["Auto-switched to profile: %s"] = "프로필 자동 전환됨: %s"
L["Auto-switching disabled"] = "자동 전환 비활성화됨"
L["Available Profiles"] = "사용 가능한 프로필"
L["A-Z"] = "이름순"
L["B.net"] = "배틀넷"
L["Back"] = "뒤로"
--[[Translation missing --]]
--[[ L["Back to Effects"] = "Back to Effects"--]] 
L["Back to List"] = "목록으로 돌아가기"
L["Background"] = "배경"
L["Background Alpha"] = "배경 불투명도"
L["Background Color"] = "배경색"
L["Background Fill"] = "배경 채우기"
L["Background Mode"] = "배경 모드"
L["Background Only"] = "배경에만"
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[배경에만: 일반 단색 배경
잃은 생명력에만: 잃은 생명력 부분에 색깔 있는 바 표시
모두: 모두 표시]=]
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[배경에만: 일반 단색 배경
잃은 생명력에만: 잃은 생명력 부분에 색깔 있는 바 표시
모두: 모두 표시]=]
L["Background Texture"] = "배경 텍스처"
L["Bar"] = "바"
L["Bar Color"] = "바 색상"
L["Bar Height"] = "바 높이"
L["Bar Style"] = "바 스타일"
L["Bar Texture"] = "바 텍스처"
L["Bar Width"] = "바 너비"
L["Bars"] = "바"
L["Bars & Overlays"] = "바 및 오버레이"
--[[Translation missing --]]
--[[ L["Bars in this ring"] = "Bars in this ring"--]] 
--[[Translation missing --]]
--[[ L["Bars or Ring, ring size and portrait."] = "Bars or Ring, ring size and portrait."--]] 
--[[Translation missing --]]
--[[ L["Bars Text Template"] = "Bars Text Template"--]] 
L["Based on"] = "기반"
L["Battle Shout (Warrior)"] = "전투의 함성 (전사)"
L["Battlegrounds"] = "전장"
L["Before You Enable"] = "활성화하기 전"
L["Before you turn it on"] = "이 기능을 켜기 전에"
L["Behavior"] = "동작"
--[[Translation missing --]]
--[[ L["Behaviour"] = "Behaviour"--]] 
--[[Translation missing --]]
--[[ L["Behind the Bars"] = "Behind the Bars"--]] 
L["Below Health Bar"] = "생명력 바 아래쪽"
L["Below Owner"] = "소환수 주인 아래쪽"
L["Below Party"] = "파티 아래쪽"
L["Below Raid"] = "공격대 아래쪽"
--[[Translation missing --]]
--[[ L["Bevel"] = "Bevel"--]] 
L["BG Carrier"] = "전장 깃수"
L["BG Carrier Icon"] = "전장 깃수 아이콘"
L["Big Defensives"] = "큰 생존기"
L["Bind Action"] = "동작 등록"
L["Bind Item"] = "아이템 등록"
L["Bind Spell"] = "주문 등록"
L["Binding Tooltips"] = "단축키 툴팁"
L["Binding:"] = "마우스 동작:"
L["Bindings only cast their assigned spell"] = "등록한 주문만 시전"
L["BINDS"] = "단축키"
--[[Translation missing --]]
--[[ L["Binds"] = "Binds"--]] 
--[[Translation missing --]]
--[[ L["Bleed"] = "Bleed"--]] 
L["Bleed / Enrage"] = "출혈 / 격노"
--[[Translation missing --]]
--[[ L["Bleed effects."] = "Bleed effects."--]] 
L["Blend"] = "혼합"
L["Blend %"] = "혼합률"
L["Blend Colors Smoothly"] = "색상을 부드럽게 혼합"
L["Blend Mode"] = "혼합 모드"
--[[Translation missing --]]
--[[ L["Blessing of Kings"] = "Blessing of Kings"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Might"] = "Blessing of Might"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Salvation (Paladin)"] = "Blessing of Salvation (Paladin)"--]] 
L["Blessing of the Bronze (Evoker)"] = "청동용군단의 축복 (기원사)"
--[[Translation missing --]]
--[[ L["Blessing of Wisdom"] = "Blessing of Wisdom"--]] 
L["Blink"] = "깜빡임"
L["Blizzard"] = "블리자드"
L["Blizzard (Default)"] = "블리자드 (기본값)"
L["Blizzard Click-Casting"] = "블리자드 기본 클릭 시전"
L["Blizzard click-casting profile reset to default."] = "블리자드 클릭 시전 프로필이 기본값으로 초기화되었습니다."
--[[Translation missing --]]
--[[ L["Blizzard Flags"] = "Blizzard Flags"--]] 
L["Blizzard Frame Settings"] = "블리자드 기본 프레임 설정"
L["Blizzard Frames"] = "블리자드 기본 프레임"
L["Blizzard Mode"] = "블리자드 모드"
L["Blizzard Overlay"] = "블리자드 기본 오버레이"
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
• Can be fine-tuned for best results]=] ] = [=[블리자드:
• 블리자드 기본 프레임의 버프/디버프를 복제
• 블리자드 기본 공격대 설정을 제대로 해놔야 함
• 대규모 그룹에서 성능 부하가 좀 더 있음

API 직접 사용:
• 프레임에 표시되는 것을 직접 제어 가능
• 일부 필터에 특정 버프/디버프가 빠질 수 있음
• 원하지 않는 것이 표시될 수 있음
• 최상의 결과를 위해 세밀한 조정이 가능]=]
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[블리자드:
• 블리자드 기본 프레임의 버프/디버프를 복제
• 블리자드 기본 공격대 설정을 제대로 해놔야 함
• 대규모 그룹에서 성능 부하가 좀 더 있음

API 직접 사용:
• 프레임에 표시되는 것을 직접 제어 가능
• 일부 필터에 특정 버프/디버프가 빠질 수 있음
• 원하지 않는 것이 표시될 수 있음
• 최상의 결과를 위해 세밀한 조정이 가능]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[블리자드 기본 클릭 시전이 DandersFrames의 클릭 시전 설정과 충돌할 수 있습니다.

DandersFrames 단축키를 사용하는 프레임에선 블리자드 클릭 시전 설정 해제를 권장합니다.]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[블리자드 기본 클릭 시전이 DandersFrames의 클릭 시전 설정과 충돌할 수 있습니다.

DandersFrames 단축키를 사용하는 프레임에선 블리자드 클릭 시전 설정 해제를 권장합니다.]=]
L["Blizzard's debuff categories"] = "블리자드 기본 디버프 카테고리"
L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = "블리자드 기본 오버레이는 일반 디버프와 보스 디버프(프라이빗 오라) 모두 입혀지며 커스터마이징 옵션은 제한적입니다."
L["Blocked"] = "차단됨"
L["Blocked by you"] = "나한테 차단됨"
L["Blocked: contained formatting codes"] = "차단됨: 형식 코드 포함"
L["Blocked: contains a filtered word"] = "차단됨: 필터링된 단어 포함"
L["Blocked: empty"] = "차단됨: 비어있음"
L["Blocked: too long"] = "차단됨: 너무 깁니다"
L["Blue"] = "파란색"
L["Border"] = "테두리"
L["Border & Tint"] = "테두리 및 색 덧칠"
L["Border Alpha"] = "테두리 불투명도"
L["Border Animation"] = "테두리 애니메이션"
L["Border Blend Mode"] = "테두리 혼합 모드"
L["Border Color"] = "테두리 색상"
L["Border Color Source"] = "테두리 색상 출처"
L["Border Gradient"] = "테두리 그라데이션"
L["Border Inset"] = "테두리 여백 삽입"
L["Border Mode:"] = "테두리 모드:"
L["Border Offset X"] = "테두리 X 위치 조정"
L["Border Offset Y"] = "테두리 Y 위치 조정"
L["Border Opacity"] = "테두리 불투명도"
L["Border Scale"] = "테두리 크기 비율"
L["Border Shadow"] = "테두리 그림자"
L["Border Size"] = "테두리 크기"
L["Border Style"] = "테두리 스타일"
L["Border Texture"] = "테두리 텍스처"
L["Border Thickness"] = "테두리 두께"
--[[Translation missing --]]
--[[ L["BOSS"] = "BOSS"--]] 
--[[Translation missing --]]
--[[ L["Boss"] = "Boss"--]] 
--[[Translation missing --]]
--[[ L["Boss %d"] = "Boss %d"--]] 
--[[Translation missing --]]
--[[ L["Boss Color"] = "Boss Color"--]] 
L["Boss Debuffs"] = "보스 디버프"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "보스 디버프(프라이빗 오라)는 블리자드가 애드온으로부터 숨기는 특수한 디버프입니다."
L["Boss Debuffs only trigger"] = "보스 디버프는 하이브리드나 블리자드 모드에선"
--[[Translation missing --]]
--[[ L["Boss Layout"] = "Boss Layout"--]] 
L["Boss NPCs"] = "보스 NPC"
L["Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."] = "보스, 역할 전용, 최우선 디버프는 기본적으로 열의 앞쪽에 정렬됩니다. 이들의 크기를 키우고 표식을 추가하면 따로 배치할 필요 없이 단번에 알아볼 수 있게 됩니다."
L["Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."] = "보스, 역할 전용 및 최우선 디버프는 지속시간이 기준값 이상일 때도 계속 표시됩니다."
L["Both"] = "둘 다"
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[s|1과;와; %s 모두 프레임에 닉네임을 표시하도록 설정되어 있습니다.

어느 것을 기준으로 이름을 표시할까요?]=]
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[s|1과;와; %s 모두 프레임에 닉네임을 표시하도록 설정되어 있습니다.

어느 것을 기준으로 이름을 표시할까요?]=]
--[[Translation missing --]]
--[[ L["Both Directions"] = "Both Directions"--]] 
--[[Translation missing --]]
--[[ L["Both frames match. Change either one and the other follows."] = "Both frames match. Change either one and the other follows."--]] 
--[[Translation missing --]]
--[[ L["Both frames put it in the same place. Moving it on either frame moves it on both."] = "Both frames put it in the same place. Moving it on either frame moves it on both."--]] 
--[[Translation missing --]]
--[[ L["Both frames share its size and style. Change it on either frame and both change."] = "Both frames share its size and style. Change it on either frame and both change."--]] 
L["Bottom"] = "아래쪽"
L["Bottom Center"] = "중앙 아래"
L["Bottom Edge"] = "아랫면"
L["Bottom Left"] = "왼쪽 아래"
L["Bottom Right"] = "오른쪽 아래"
L["Bottom to Top"] = "아래에서 위로"
L["Bounce"] = "바운스"
L["Bound: %s"] = "마우스 동작: %s"
L["Brackets  [name]"] = "대괄호 [이름]"
L["Branch"] = "분기"
L["Branching Rules"] = "분기 생성 규칙"
--[[Translation missing --]]
--[[ L["Brewmaster Stagger"] = "Brewmaster Stagger"--]] 
L["Buff Bar"] = "버프 바"
L["BUFF BLACKLIST"] = "버프 블랙리스트"
L["Buff Dropped"] = "버프 사라짐"
L["Buff Filters"] = "버프 필터"
L["Buff Icon"] = "버프 아이콘"
L["Buff Icons"] = "버프 아이콘"
L["Buff Icons Click-Through"] = "버프 아이콘 클릭 방지"
L["Buff Tooltips"] = "버프 툴팁"
L["Buffs"] = "버프"
L["Buffs are disabled. Aura Designer is managing your auras."] = "버프가 비활성화되었습니다. 오라 디자이너에서 오라를 관리중입니다."
L["Buffs flagged by Blizzard to show up on raid frames."] = "블리자드에서 공격대 프레임에 표시되도록 지정한 버프입니다."
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "전투 중 공격대 프레임에 표시하도록 지정된 버프로 내가 시전한 도트힐 같은 것들입니다."
L["Buffs from your own class, and only when you cast them."] = "내 직업 버프이며, 자신이 시전했을 때만 해당됩니다."
L["Buffs kept alongside Aura Designer."] = "오라 디자이너와 함께 유지되는 버프입니다."
L["Buffs that belong to none of the filters above."] = "위의 어떤 필터에도 속하지 않는 버프입니다."
L["Buffs that can be right-click cancelled."] = "우클릭으로 지울 수 있는 버프입니다."
L["Buffs that cannot be cancelled by the player."] = "플레이어가 지울 수 없는 버프입니다."
L["Buffs to Check (Manual Mode)"] = "감시할 버프 (수동 모드)"
L["Buffs turned off — Aura Designer is replacing them."] = "버프 꺼짐 — 오라 디자이너가 대체 중입니다."
L["Buffs:"] = "버프:"
L["Bug Fixes"] = "버그 수정"
L["Build and edit your buff filters in the Filter Designer."] = "필터 디자이너에서 버프 필터를 만들고 편집하세요."
--[[Translation missing --]]
--[[ L["Building the list of settings..."] = "Building the list of settings..."--]] 
L["Building: "] = "생성 중:"
L["Built-In Filters"] = "내장 필터"
L["Built-in filters are curated"] = "내장 필터는 선별되어 있습니다"
L["Built-in filters can't be renamed or deleted."] = "내장 필터는 이름을 바꾸거나 삭제할 수 없습니다."
L["Built-in Wizards"] = "내장 설정 마법사"
L["By Health %"] = "생명력 %"
--[[Translation missing --]]
--[[ L["By Me"] = "By Me"--]] 
L["By Power Type"] = "자원 유형별"
L["Cancel"] = "취소"
L["Cancel Fade on Dispellable Debuff"] = "해제 가능 디버프에 흐려짐 효과 취소"
L["Cancelable"] = "취소 가능"
L["Cannot change frame type during combat."] = "전투 중에는 프레임 유형을 변경할 수 없습니다."
L["Cannot delete Default profile."] = "기본 프로필은 삭제할 수 없습니다."
L["Cannot delete the default profile"] = "기본 프로필은 삭제할 수 없습니다"
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "프레임이 잠금 해제 상태일 땐 테스트 모드를 비활성화 할 수 없습니다. 먼저 프레임을 잠그세요."
L["Cannot Edit"] = "수정 불가"
L["Cannot enter test mode during combat."] = "전투 중에는 테스트 모드로 진입할 수 없습니다."
L["Cannot rename the default profile"] = "기본 프로필의 이름은 변경할 수 없습니다"
L["Cannot switch profiles during combat"] = "전투 중에는 프로필을 전환할 수 없습니다"
L["Cannot toggle arena mode during combat"] = "전투 중에는 투기장 모드를 켜고 끌 수 없습니다."
L["Cannot toggle test mode during combat."] = "전투 중에는 테스트 모드를 켜고 끌 수 없습니다."
L["Cannot unlock - container doesn't exist!"] = "잠금 해제 불가 - 컨테이너가 존재하지 않습니다!"
L["Cannot unlock - failed to create mover frame!"] = "잠금 해제 불가 - 무버 프레임 생성에 실패했습니다!"
L["Cannot unlock frames during combat."] = "전투 중에는 프레임을 잠금 해제할 수 없습니다."
L["Cannot use this action in combat."] = "전투 중에는 이 동작을 사용할 수 없습니다."
L["Carrier Text"] = "깃수 텍스트"
L["cast a resurrection spell instead."] = "대신 부활 주문을 시전합니다."
--[[Translation missing --]]
--[[ L["Cast Bar"] = "Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Cast Bar Alpha"] = "Cast Bar Alpha"--]] 
--[[Translation missing --]]
--[[ L["Cast By You"] = "Cast By You"--]] 
L["Cast on DOWN"] = "DOWN에 시전"
L["Cast on mouse down"] = "마우스 버튼 누를 때 시전"
--[[Translation missing --]]
--[[ L["Caster Name"] = "Caster Name"--]] 
L["Casting Text"] = "시전 중 텍스트"
L["CATEGORIES"] = "카테고리"
L["Categories"] = "카테고리"
L["Categories shown here are hidden from the main debuff bar automatically."] = "여기에 표시된 카테고리는 메인 디버프 바에서 자동으로 숨겨집니다."
L["Category Filters"] = "카테고리 필터"
L["CC effects like stuns, roots, and incapacitates."] = "스턴, 이동 불가, 행동 불가 같은 메즈 효과입니다."
L["Center"] = "가운데"
L["Center (Horizontal)"] = "가운데 (가로)"
L["Center (Vertical)"] = "가운데 (세로)"
L["Center Left"] = "중앙 왼쪽"
L["Center Mode"] = "중앙 모드"
L["Center of Group"] = "그룹 중앙"
L["Center Right"] = "중앙 오른쪽"
L["Change this layout's name, or the player range that activates it."] = "이 레이아웃의 이름이나 활성화되는 인원 수 범위를 변경합니다."
--[[Translation missing --]]
--[[ L["Changed from default"] = "Changed from default"--]] 
--[[Translation missing --]]
--[[ L["Changed from preset"] = "Changed from preset"--]] 
--[[Translation missing --]]
--[[ L["Changed in this section"] = "Changed in this section"--]] 
--[[Translation missing --]]
--[[ L["Changed Settings"] = "Changed Settings"--]] 
L["Changelog"] = "변경 내역"
--[[Translation missing --]]
--[[ L["Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."] = "Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."--]] 
L["Changes the Blizzard game setting 'nameplateShowOffscreen', which decides whether enemies outside your view still get a nameplate. This feature spots casts by watching the game's enemy nameplates, so with the setting off an enemy casting behind you is missed until you turn to face it — even if you have it targeted. Note that this is a game setting, not a DandersFrames one: it applies to your whole account and changes the game's nameplates everywhere."] = "시야 밖의 적에도 이름표를 표시할지 여부를 결정하는 블리자드 게임 설정값 'nameplateShowOffscreen'을 변경합니다. 이 기능은 게임 내 적 이름표를 보고 시전을 감지하므로, 설정을 끄면 대상을 잡고 있어도 내 뒤에서 시전하는 적은 돌아보기 전까진 시전을 감지할 수 없습니다. 이 설정은 DandersFrames이 아닌 게임 기본 설정입니다: 계정 전체에 적용되며 게임 내 모든 이름표가 변경됩니다."
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[애드온 언어 변경을 적용하려면 UI 재시작이 필요합니다.

재시작할까요?]=]
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[애드온 언어 변경을 적용하려면 UI 재시작이 필요합니다.

재시작할까요?]=]
--[[Translation missing --]]
--[[ L[ [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=] ] = [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=]--]] 
L["Channel"] = "채널"
L["Channel:"] = "채널:"
L["Character"] = "캐릭터"
L["Character / text"] = "캐릭터 / 텍스트"
L["Character Import"] = "캐릭터 가져오기"
L["Character Imports"] = "캐릭터 가져오기"
--[[Translation missing --]]
--[[ L["Charged Pip"] = "Charged Pip"--]] 
L["Chase"] = "추적"
--[[Translation missing --]]
--[[ L["Choose an aura first."] = "Choose an aura first."--]] 
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "DandersFrames가 버프, 디버프, 생존기 및 해제 감지용 오라 데이터를 읽을 방법을 선택하세요."
L["Choose Icon"] = "아이콘 선택"
--[[Translation missing --]]
--[[ L["Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."] = "Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."--]] 
L["Choose whether to enable the frame border overlay."] = "프레임 테두리 오버레이 활성화 상태를 선택하세요."
--[[Translation missing --]]
--[[ L["Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."] = "Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."--]] 
L["Choose which groups to display."] = "표시할 파티를 선택하세요."
L["Circle"] = "원형"
L["Clamp Mode"] = "최대치 고정 모드"
L["Class"] = "직업"
--[[Translation missing --]]
--[[ L["Class / Reaction"] = "Class / Reaction"--]] 
--[[Translation missing --]]
--[[ L["Class Buffs (WoW Forever)"] = "Class Buffs (WoW Forever)"--]] 
L["Class Color"] = "직업 색상"
L["Class Color Alpha"] = "직업 색상 불투명도"
L["Class Colors"] = "직업 색상"
--[[Translation missing --]]
--[[ L["Class Cooldowns"] = "Class Cooldowns"--]] 
L["Class Filter"] = "직업 필터"
--[[Translation missing --]]
--[[ L["Class Icon"] = "Class Icon"--]] 
--[[Translation missing --]]
--[[ L["Class Options"] = "Class Options"--]] 
L["Class Power"] = "직업 자원"
L["Class Power Pips"] = "직업 자원 버블"
L["Class Priority"] = "직업 우선순위"
--[[Translation missing --]]
--[[ L["Classes"] = "Classes"--]] 
--[[Translation missing --]]
--[[ L["Classes and Cooldowns"] = "Classes and Cooldowns"--]] 
L["Classic"] = "클래식"
--[[Translation missing --]]
--[[ L["Classification"] = "Classification"--]] 
--[[Translation missing --]]
--[[ L["Classification Border"] = "Classification Border"--]] 
--[[Translation missing --]]
--[[ L["Classification Colors"] = "Classification Colors"--]] 
L["Clear"] = "초기화"
L["Clear All"] = "모두 삭제"
L["Clear All Bindings"] = "모든 단축키 초기화"
L["Clear Assignment"] = "할당 해제"
L["Clear Blizzard Bindings"] = "블리자드 클릭 시전 설정 해제"
L["Clear Log"] = "기록 지우기"
L["Clear Log After (Days, 0 = Never)"] = "로그 초기화 주기 (일, 0 = 안함)"
L["clear stuck auto-layout overrides"] = "고정된 자동 레이아웃 설정 변경 내역 삭제"
L["Cleared %d override(s) from layout \"%s\":"] = "레이아웃 \"%s\"에서 설정 변경된 항목 %d개 삭제:"
L["Clearing is permanent — Blizzard's click-casting bindings cannot be restored afterwards."] = "삭제하면 돌이킬 수 없습니다 — 블리자드 기본 클릭 시전 단축키는 나중에 복구할 수 없습니다."
L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "이 레이아웃의 오라 디자이너 사전 설정을 삭제하고 전역 사전 설정을 따릅니다."
L["Click"] = "클릭"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "프로필을 커스터마이징 하려면 프로필의 %s설정 편집%s을 클릭하세요. 설정 탭으로 이동하면 상단에 편집 배너가 표시됩니다. 편집 과정에서 변경한 설정은 해당 프로필에만 선택적으로 저장됩니다."
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "완료되면 %s편집 종료%s를 클릭하세요. 변경한 설정이 해당 프로필에 저장됩니다. 전역 설정과 일치하도록 설정을 되돌릴 경우엔 변경했던 설정들이 자동으로 제거됩니다."
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "표준 색상을 클릭하면 색상 선택기가 열립니다. 이 설정은 파티와 공격대 프레임 모두 공유됩니다."
L["Click a setting to link it to your wizard"] = "설정 마법사에 연결할 설정 클릭"
--[[Translation missing --]]
--[[ L["Click and hold to reset to the default"] = "Click and hold to reset to the default"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to the preset"] = "Click and hold to reset to the preset"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to your global value"] = "Click and hold to reset to your global value"--]] 
--[[Translation missing --]]
--[[ L["Click casting is not available."] = "Click casting is not available."--]] 
L["Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"] = "아이콘 클릭으로 경로 복사 • 아이콘은 흰색이며 SetVertexColor()로 색을 덧칠할 수 있습니다"
L["Click item slot to bind"] = "아이템 클릭으로 등록"
L["Click macro to bind"] = "매크로 클릭으로 등록"
L["Click or drag a spell onto the frame to place it"] = "주문을 프레임에 클릭이나 드래그로 배치"
L["Click 'Save' to add current color"] = "현재 색상을 추가하려면 '저장'을 클릭하세요"
L["Click spell to bind"] = "주문 클릭으로 등록"
L["Click to assign a profile that activates"] = "클릭으로 활성화할 프로필을 지정"
L["Click to assign a specific profile"] = "클릭으로 특정 프로필을 할당"
L["Click to bind..."] = "등록하려면 클릭..."
L["Click to change assignment"] = "클릭으로 할당 내역 변경"
L["Click to copy texture path"] = "클릭으로 텍스처 경로 복사"
L["Click to cycle through steps"] = "클릭으로 순서 넘김"
L["Click to edit"] = "클릭으로 편집"
L["Click to edit range"] = "클릭으로 인원 규모 수정"
L["Click to open settings"] = "설정을 열려면 클릭"
L["Click to open the position panel"] = "클릭으로 위치 패널 열기"
L["Click to set branch target"] = "클릭으로 분기 대상 설정"
--[[Translation missing --]]
--[[ L["Click to show the full banner on the page again."] = "Click to show the full banner on the page again."--]] 
--[[Translation missing --]]
--[[ L["Click to stop watching this player."] = "Click to stop watching this player."--]] 
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[클릭하면 파티와 공격대 %s 설정을 동기화합니다.
한쪽에서 변경한 사항은 자동으로 다른 쪽에도 적용됩니다.]=]
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[클릭하면 파티와 공격대 %s 설정을 동기화합니다.
한쪽에서 변경한 사항은 자동으로 다른 쪽에도 적용됩니다.]=]
L["Click to toggle"] = "클릭으로 켜기/끄기"
--[[Translation missing --]]
--[[ L["Click to watch this player."] = "Click to watch this player."--]] 
--[[Translation missing --]]
--[[ L["Click-cast bindings for every frame."] = "Click-cast bindings for every frame."--]] 
--[[Translation missing --]]
--[[ L["Click-Cast Profile"] = "Click-Cast Profile"--]] 
L["Click-cast profile: %s"] = "클릭 시전 프로필: %s"
L["Click-Cast Profiles"] = "클릭 시전 프로필"
--[[Translation missing --]]
--[[ L["Click-cast profiles are managed on the Profiles page."] = "Click-cast profiles are managed on the Profiles page."--]] 
--[[Translation missing --]]
--[[ L["Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."] = "Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."--]] 
L["Click-Casting"] = "클릭 시전"
L["Click-Casting Addon Conflict"] = "클릭 시전 애드온 충돌"
L["Click-casting binding apply, hover, PreClick state"] = "클릭 시전 단축키 적용, 마우스오버, PreClick 상태"
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[클릭 시전 변경 사항을 적용하려면 UI를 재시작해야 합니다.

지금 재시작할까요?]=]
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[클릭 시전 변경 사항을 적용하려면 UI를 재시작해야 합니다.

지금 재시작할까요?]=]
--[[Translation missing --]]
--[[ L["Click-casting conflicts with %s"] = "Click-casting conflicts with %s"--]] 
--[[Translation missing --]]
--[[ L["Click-casting conflicts with another addon"] = "Click-casting conflicts with another addon"--]] 
L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "유닛 프레임 클릭 시전은 마우스 버튼을 놓을 때(up)가 아니라 누를 때(down) 실행됩니다. 프레임에 클릭할 때만 적용 — 키보드 단축키는 영향을 받지 않습니다."
L["Click-casting will be disabled only while flying."] = "클릭 시전은 비행 중에만 비활성화됩니다."
L["Click-casting will be disabled while mounted/flying."] = "클릭 시전이 탈것 탑승/비행 중에 비활성화됩니다."
L["Click-casting will no longer change your target."] = "클릭 시전이 더 이상 대상을 변경하지 않습니다."
L["Click-casting will now also target the unit you cast on."] = "이제 클릭 시전이 시전 대상을 같이 선택하게 됩니다."
L["Click-casting will stay active while flying."] = "클릭 시전이 비행 중에도 활성화 상태로 유지됩니다."
L["Click-casting will stay active while mounted/flying."] = "클릭 시전이 탈것 탑승/비행 중에도 활성화 상태로 유지됩니다."
L["Click-Through Icons"] = "아이콘 클릭 방지"
L["Clip Border to Frame"] = "테두리를 프레임에 고정"
L["Clip Health Bar"] = "생명력 바 잘림"
L["Clock"] = "시계"
L["Close"] = "닫기"
--[[Translation missing --]]
--[[ L["Closed"] = "Closed"--]] 
--[[Translation missing --]]
--[[ L["Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."] = "Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."--]] 
L["Cmd + Left Click unavailable on Mac"] = "Mac에서는 Cmd + 왼쪽 클릭을 사용할 수 없습니다"
--[[Translation missing --]]
--[[ L["Collapse All"] = "Collapse All"--]] 
L["Color"] = "색상"
L["Color already saved"] = "색상이 이미 저장됨"
L["Color and opacity of the empty/inactive pips."] = "빈/비활성화 버블 칸의 색상과 불투명도입니다."
L["Color Bar by Duration"] = "지속시간에 따른 바 색상"
L["Color by Aura Type"] = "오라 유형별 색상"
--[[Translation missing --]]
--[[ L["Color by Class"] = "Color by Class"--]] 
L["Color by Dispel Type"] = "해제 유형별 색상"
L["Color by Time"] = "시간에 따른 색상"
L["Color by Time Remaining"] = "남은 시간에 따른 색상"
L["Color deleted: %s"] = "삭제된 색상: %s"
L["Color Duration by Time"] = "시간에 따른 지속시간 색상"
L["Color Mode"] = "색상 모드"
L["Color Name Text"] = "이름 텍스트 색상"
L["Color Picker"] = "색상 선택기"
L["Color picker hook installed"] = "색상 선택기 후크 설치됨"
L["Color picker hook removed"] = "색상 선택기 후크 제거됨"
L["Color saved: %s"] = "저장된 색상: %s"
L["Color shown when in combat to indicate the handle is locked."] = "전투 중일 때 핸들이 잠겨있음을 나타내는 색상입니다."
--[[Translation missing --]]
--[[ L["Color the frame's border by the unit's classification, using the Classification Colors."] = "Color the frame's border by the unit's classification, using the Classification Colors."--]] 
L["Color this stop by each unit's own class."] = "이 중지 지점 색을 각 유닛의 직업 색상으로 설정합니다."
L["Colors"] = "색상"
L["Colors appear here when you apply them"] = "적용하면 여기에 색상이 표시됩니다"
L["Colors page"] = "색상 페이지"
L["Colour picker handover to/from Blizzard's picker"] = "블리자드 기본 색상 선택기로/에서 이전"
L["Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."] = "각 해제 유형의 색상으로 해제 오버레이와 디버프 아이콘 테두리(해제 유형별 색상 적용 시)에 사용됩니다. 초기화하면 게임 기본 설정색으로 돌아갑니다."
L["Column Growth"] = "세로 줄 증가"
L["Column Spacing"] = "세로 줄 간격"
L["Columns"] = "세로 줄"
L["Columns Grow From"] = "세로 줄 증가 방향"
L["Combat"] = "전투"
L["Combat Color"] = "전투 색상"
L["Combat Icon"] = "전투 아이콘"
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "전투 중 제한: 전투 도중 플레이어가 새로 들어와도 공격대 파티들이 업데이트되지 않습니다."
--[[Translation missing --]]
--[[ L["Combat Limitation: Players who join during combat appear when combat ends."] = "Combat Limitation: Players who join during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: Players who join your group during combat appear when combat ends."] = "Combat Limitation: Players who join your group during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."] = "Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."--]] 
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "전투 중 제한: 전투 도중 플레이어가 새로 들어와도 파티는 업데이트되지 않습니다."
L["Combat Mode"] = "전투 모드"
L["Combat Only"] = "전투시에만"
--[[Translation missing --]]
--[[ L["Coming in a later update."] = "Coming in a later update."--]] 
--[[Translation missing --]]
--[[ L["Coming soon"] = "Coming soon"--]] 
L["Command + Left Click bindings do not work on macOS. "] = "macOS에서는 Command + 왼쪽 클릭 단축키가 작동하지 않습니다."
L["Compact"] = "소형"
L["Compatible (%d)"] = "호환됨 (%d)"
L["Compatible Bindings"] = "호환되는 단축키"
L["Compatible Only"] = "호환 가능한 것만"
L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "파티나 공격대 프레임 시스템을 완전히 활성화하거나 비활성화합니다. 비활성화된 모드는 생성되지 않아 백그라운드에서 전혀 성능을 소모하지 않습니다. 적용하려면 UI 재시작이 필요합니다."
L["Condition"] = "조건"
L["Confirm"] = "확인"
L["Conflict warning disabled. Both addons will remain enabled."] = "충돌 경고가 비활성화되었습니다. 두 애드온 모두 활성화된 상태로 유지됩니다."
L["Console"] = "콘솔"
L["console page"] = "콘솔 페이지"
L["Consumables"] = "소모품"
L["Consumables (Drag items here)"] = "소모품 (여기로 아이템 드래그)"
L["Container"] = "컨테이너"
L["Contains"] = "포함"
L["Contains: matches any character whose name contains this text."] = "포함: 이름에 이 텍스트가 포함된 모든 캐릭터와 일치합니다."
L["Content"] = "내용"
L["Content type filters configured in Party tab."] = "파티 탭에서 설정된 콘텐츠 유형 필터입니다."
L["Content Types"] = "콘텐츠 유형"
L["Content:"] = "콘텐츠:"
L["Control"] = "조정"
L["Controls Blizzard's debuff filtering (affects our display too)."] = "블리자드 기본 디버프 필터를 제어합니다. (우리 화면에도 적용됨)"
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "직접 오라 모드 사용 시 복수의 생존기 아이콘이 배열되는 방식을 제어합니다."
L["Controls how multiple defensive icons are arranged."] = "여러 개의 생존기 아이콘이 정렬되는 방식을 제어합니다."
--[[Translation missing --]]
--[[ L["Cooldown Icons"] = "Cooldown Icons"--]] 
L["Copied %d settings from %s to %s."] = "%s에서 %s|1으로;로; %d개 설정이 복사됐습니다."
L["Copied settings from %s to %s."] = "%s에서 %s|1으로;로; 설정이 복사됐습니다."
L["Copied: "] = "복사됨: "
L["Copies these settings from %s to %s."] = "이 메뉴의 설정을 %s에서 %s|1으로;로; 복사합니다."
L["Copy"] = "복사"
L["Copy %s Settings"] = "%s 설정 복사"
--[[Translation missing --]]
--[[ L["Copy %s settings from %s to %s?"] = "Copy %s settings from %s to %s?"--]] 
L["Copy %s settings to %s?"] = "%s 설정을 %s|1으로;로; 복사할까요?"
--[[Translation missing --]]
--[[ L["Copy All"] = "Copy All"--]] 
L["Copy all settings between Party and Raid modes."] = "파티와 공격대 모드 간 모든 설정을 복사합니다."
L["COPY APPEARANCE FROM"] = "외형 복사"
--[[Translation missing --]]
--[[ L["Copy as Text"] = "Copy as Text"--]] 
--[[Translation missing --]]
--[[ L["Copy from..."] = "Copy from..."--]] 
L["Copy hex to clipboard"] = "클립보드에 16진수 복사"
L["Copy Layout"] = "레이아웃 복사"
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[파티 설정을 공격대로 복사할까요?

모든 공격대 설정을 현재 파티 설정으로 덮어씁니다.]=]
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[파티 설정을 공격대로 복사할까요?

모든 공격대 설정을 현재 파티 설정으로 덮어씁니다.]=]
L["Copy Profile"] = "프로필 복사"
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[공격대 설정을 파티로 복사할까요?

모든 파티 설정을 현재 공격대 설정으로 덮어씁니다.]=]
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[공격대 설정을 파티로 복사할까요?

모든 파티 설정을 현재 공격대 설정으로 덮어씁니다.]=]
L["Copy Settings"] = "설정 복사"
L["Copy Settings to %s"] = "%s|1으로;로; 설정 복사"
L["Copy the string below to share this wizard:"] = "이 설정 마법사를 공유하려면 아래 문자열을 복사하세요:"
L["Copy this string to share this filter. It will import as a custom filter."] = "필터를 공유하려면 이 문자열을 복사하세요. 사용자 지정 필터로 가져오게 됩니다."
L["Copy this string to share this filter:"] = "필터를 공유하려면 이 문자열을 복사하세요:"
L["Copy this string to share your profile:"] = "프로필을 공유하려면 이 문자열을 복사하세요:"
L["Copy To"] = "복사:"
L["Copy to Clipboard"] = "클립보드로 복사"
L["Copy to Party"] = "파티로 복사"
L["Copy to Raid"] = "공격대로 복사"
--[[Translation missing --]]
--[[ L["Copy to..."] = "Copy to..."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of each icon."] = "Corner and offsets of each icon."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of the PvP and elite/rare icons."] = "Corner and offsets of the PvP and elite/rare icons."--]] 
L["Corner Length"] = "모서리 길이"
L["Corners Only"] = "모서리만 표시"
L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "일반 디버프와 보스 디버프(프라이빗 오라) 모두 입혀집니다. 커스터마이징이 제한됩니다."
L["Create"] = "생성"
L["Create a simple macro without opening the full editor."] = "전체 편집기를 열지 않고 간단한 매크로를 생성합니다."
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "제작 및 관리 설정 마법사가 사용자에게 애드온 설정을 안내합니다. 마법사는 가져오기/내보내기 문자열을 통해 다른 사람과 공유할 수 있습니다."
L["Create Custom Macro"] = "사용자 정의 매크로 만들기"
L["Create Empty"] = "빈 프로필 생성"
L["Create Filter"] = "필터 생성"
L["Create Layout"] = "레이아웃 만들기"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "아래에서 각 콘텐츠 유형마다 다른 인원 범위에 맞춘 레이아웃을 제작하세요. 레이아웃은 전역 설정과 %s다른%s 설정값만 저장하고 — 그 외 설정값은 자동으로 상속받습니다."
L["Create Macro"] = "매크로 만들기"
L["Create New Profile"] = "새 프로필 만들기"
L["Create new profile '"] = "새 프로필 생성 '"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."] = "탱커, 힐러, 핵심 공대원 같은 특정 플레이어를 고정하거나 NPC 프레임을 추적하기 위해 별도의 프레임 그룹을 만듭니다. 구성원 탭으로 플레이어를 추가하세요."
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "탱커, 힐러 또는 핵심 공대원과 같은 특정 공대원을 따로 표시하는 별도의 프레임 그룹을 생성합니다. 그룹 명단에서 공대원을 드래그하면 추가됩니다."
--[[Translation missing --]]
--[[ L["Create, duplicate, rename or delete a template."] = "Create, duplicate, rename or delete a template."--]] 
L["Created new profile: %s"] = "생성된 새 프로필: %s"
L["Created profile: %s"] = "생성된 프로필: %s"
L["created when you switch to a talent loadout that"] = "다음 특성 구성으로 전환할 때 생성됨:"
L["Crisp Font Rendering (SDF)"] = "선명한 글꼴 렌더링 (SDF)"
L["Crowd Control"] = "군중 제어"
L["Current / Max"] = "현재 / 최대"
L["Current Health"] = "현재 생명력"
L["Current HP"] = "현재 생명력"
L["Current Power"] = "현재 자원"
L["Current Profile"] = "현재 프로필"
L["CURRENT STATUS"] = "현재 상태"
--[[Translation missing --]]
--[[ L["Current: %s"] = "Current: %s"--]] 
L["Currently can't track: %s"] = "현재 추적 불가: %s"
L["Currently: Percent. Click for Seconds."] = "현재 설정: 백분율. 클릭하면 초로 변경합니다."
L["Currently: Seconds. Click for Percent."] = "현재 설정: 초. 클릭하면 백분율로 변경합니다."
L["Curse"] = "저주"
--[[Translation missing --]]
--[[ L["Curse debuffs, whoever can dispel them."] = "Curse debuffs, whoever can dispel them."--]] 
L["Cursor"] = "커서"
L["Custom"] = "사용자 정의"
L["Custom Border"] = "사용자 정의 테두리"
L["Custom buff and frame effect indicators"] = "버프와 프레임 효과 표시기 맞춤 설정"
L["Custom Buff Filters"] = "사용자 지정 버프 필터"
L["Custom Color"] = "사용자 정의 색상"
L["Custom Dead Background"] = "사용자 정의 죽음 배경"
L["Custom Dispel Colors"] = "사용자 정의 해제 색상"
L["Custom Health Color"] = "사용자 정의 생명력 색상"
L["Custom Macro"] = "사용자 정의 매크로"
L["Custom Macros"] = "사용자 정의 매크로"
L["Custom name, health and status text"] = "사용자 지정 이름, 생명력 및 상태 텍스트"
L["Custom Power Color"] = "사용자 지정 자원 색상"
L["Custom Sound Path"] = "사용자 정의 효과음 경로"
L["Custom Spell ID"] = "사용자 정의 주문 ID"
L["Custom Static Text"] = "사용자 지정 고정 텍스트"
L["Custom Text"] = "사용자 지정 텍스트"
L["Customise"] = "사용자 정의"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "DandersFrames 전반에 걸쳐 사용되는 직업 색상을 직접 설정합니다. 변경 사항은 생명력 바, 이름 텍스트, 테두리 및 모든 직업 색상 요소에 적용됩니다."
L["Customize duration colors on the %s."] = "%s에서 지속시간 색상을 직접 설정합니다."
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "자원 유형에 따른 자원 바의 색상을 직접 설정합니다. 파티와 공격대 프레임 간 공유됩니다."
L["Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."] = "색상 출처가 역할로 설정된 모든 테두리에서 사용되는 역할 색상을 직접 설정합니다. 탱커, 힐러, 딜러로 구분해서 적용됩니다."
L["Cut"] = "자르기"
L["Cycle Next CC Profile"] = "다음 메즈 프로필로 순환"
L["Cycle Next Profile"] = "다음 프로필로 순환"
L["Damage"] = "딜러"
L["Damager"] = "딜러"
L["DandersFrames Auto-Profile Overrides:"] = "DandersFrames 자동 프로필 설정 변경 내역 :"
L["DandersFrames Color Picker"] = "DandersFrames 색상 선택기"
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames는 이 게임 버전을 지원하지 않습니다.

이 빌드는 월드 오브 워크래프트 12.1 버전용으로 제작되었습니다. CurseForge나 Wago에서 클라이언트에 맞는 버전을 설치하세요.]=]
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames는 이 게임 버전을 지원하지 않습니다.

이 빌드는 월드 오브 워크래프트 12.1 버전용으로 제작되었습니다. CurseForge나 Wago에서 클라이언트에 맞는 버전을 설치하세요.]=]
L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = "일반 해제는 DandersFrames, 보스 디버프(프라이빗 오라)는 블리자드가 담당합니다. 권장 설정입니다."
L["DandersFrames Mode"] = "DandersFrames 모드"
--[[Translation missing --]]
--[[ L[ [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=] ] = [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=]--]] 
L["DandersFrames Overlay"] = "DandersFrames 오버레이"
L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "DandersFrames 오버레이는 모든 일반 해제 가능 디버프에 완전한 커스터마이징을 제공합니다. 보스 디버프(프라이빗 오라)엔 입혀지지 않습니다."
L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "DandersFrames 오버레이는 일반 해제 가능 디버프에 표시됩니다. 블리자드 오버레이는 보스 디버프(프라이빗 오라)가 있을 때만 활성화됩니다 — 프라이빗 오라는 애드온에 보이지 않아 블리자드 기능으로만 표시할 수 있습니다."
--[[Translation missing --]]
--[[ L["DandersMover is disabled"] = "DandersMover is disabled"--]] 
L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."] = "DandersMover가 비활성화되었습니다. 애드온 목록에서 다시 활성화하거나 프레임 옵션에서 영구 무버 활성화를 켜서 기본 드래그 핸들을 사용하세요."
L["Darken Amount"] = "어두움 농도"
L["Darken Behind Gradient"] = "그라데이션 뒷부분을 어둡게"
L["Darken Effect"] = "어두움 효과"
L["Dashed Border"] = "점선 테두리"
L["Dead"] = "죽음"
L["Dead / Offline / Ghost"] = "죽음 / 오프라인 / 유령"
--[[Translation missing --]]
--[[ L["Dead / Offline / Ghost / AFK"] = "Dead / Offline / Ghost / AFK"--]] 
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "죽음 + 전투 중: 전투 부활 시전 (환생 등)"
L["Dead + Out of combat: Cast Mass Res or normal Res"] = "죽음 + 비전투: 대규모 부활이나 일반 부활"
L["Dead Background Color"] = "죽음 배경색"
L["Dead/Offline Fading"] = "죽음/오프라인 흐려짐 효과"
L["Death Knight"] = "죽음의 기사"
--[[Translation missing --]]
--[[ L["Death Knight Runes"] = "Death Knight Runes"--]] 
L["Debuff Bar"] = "디버프 바"
L["Debuff Blacklist"] = "디버프 블랙리스트"
L["DEBUFF BLACKLIST"] = "디버프 블랙리스트"
L["Debuff Filters"] = "디버프 필터"
L["Debuff Group"] = "디버프 그룹"
L["DEBUFF GROUPS"] = "디버프 그룹"
L["Debuff Icon"] = "디버프 아이콘"
L["Debuff Icons"] = "디버프 아이콘"
L["Debuff Icons Click-Through"] = "디버프 아이콘 클릭 방지"
L["Debuff rows are set up on the Debuffs tab."] = "디버프 가로 줄은 디버프 탭에서 설정합니다."
L["Debuff Tooltips"] = "디버프 툴팁"
L["Debuffs"] = "디버프"
--[[Translation missing --]]
--[[ L["Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."] = "Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."--]] 
L["Debuffs applied by dungeon and raid bosses."] = "던전과 공격대 보스가 거는 디버프입니다."
L["Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."] = "적과 환경 요인에 의해 걸린 디버프로, 절대 플레이어나 소환수에 의해 걸리지 않았습니다. 만족함이나 참을성 같은 잡스런 플레이어 시전 디버프는 제외하고 보스와 일반몹 디버프만 유지할 때 사용하세요."
L["Debuffs Blizzard flags as high priority."] = "블리자드에서 높은 우선순위로 표시한 디버프입니다."
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."] = "Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."--]] 
L["Debuffs Blizzard flags as important for your role."] = "블리자드에서 당신의 역할에 중요한 것으로 표시한 디버프입니다."
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags to show on raid frames in combat."] = "Debuffs Blizzard flags to show on raid frames in combat."--]] 
--[[Translation missing --]]
--[[ L["Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."] = "Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."--]] 
L["Debuffs relevant during combat in a raid context."] = "공격대 콘텐츠에서 전투 중에 걸리는 디버프입니다."
L["Debuffs relevant in a raid context."] = "공격대 콘텐츠에서 걸리는 디버프입니다."
L["Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."] = "해제할 수 있는 디버프입니다. 아래 드롭다운을 사용해서 해제에 포함할 범위를 선택하세요."
L["Debuffs that can be dispelled. Which dispels count is set just below."] = "해제할 수 있는 디버프입니다. 어떤 해제 범위인지는 바로 아래에 설정되어 있습니다."
--[[Translation missing --]]
--[[ L["Debuffs you or your pet applied. Show adds them; Hide removes them."] = "Debuffs you or your pet applied. Show adds them; Hide removes them."--]] 
L["Debuffs your current character can dispel."] = "현재 캐릭터가 해제할 수 있는 디버프입니다."
--[[Translation missing --]]
--[[ L["debuffs your current spec can remove."] = "debuffs your current spec can remove."--]] 
L["Debuffs:"] = "디버프:"
L["Debug"] = "디버그"
L["debug commands"] = "디버그 명령어"
L["Debug Console"] = "디버그 콘솔"
L["Debug console module not loaded."] = "디버그 콘솔 모듈이 로드되지 않았습니다."
L["Debug Log Export (Filtered)"] = "디버그 로그 내보내기 (필터링됨)"
L["Debug Log Export (part %d of %d)"] = "디버그 로그 내보내기 (%d/%d단계)"
L["Debug logging"] = "디버그 기록중"
L["Debug logging %s"] = "디버그 기록중 %s"
--[[Translation missing --]]
--[[ L["Debug logging is on"] = "Debug logging is on"--]] 
L["Debug mode %s"] = "디버그 모드 %s"
L["Debug Mode (print to chat)"] = "디버그 모드 (채팅창에 출력)"
L["Decimal Places"] = "소수점 자리수"
--[[Translation missing --]]
--[[ L["Decimals"] = "Decimals"--]] 
L["Declined Text"] = "거절 텍스트"
L["Deduplication"] = "중복 제거"
L["Default"] = "기본"
L["Default (Slot Order)"] = "기본값 (슬롯 번호순)"
L["Default Frame Level"] = "기본 프레임 레벨"
L["Default Frame Strata"] = "기본 프레임 층"
L["Default Icon Size"] = "기본 아이콘 크기"
L["Default Scale"] = "기본 크기 비율"
--[[Translation missing --]]
--[[ L["Default: %s"] = "Default: %s"--]] 
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "고통 억제나 희생의 축복 같은 다른 플레이어가 걸어주는 생존기 버프입니다."
L["Defensive Filters"] = "생존기 필터"
L["Defensive Icon"] = "생존기 아이콘"
L["Defensive Icon Alpha"] = "생존기 아이콘 불투명도"
L["Defensive Icon Click-Through"] = "생존기 아이콘 클릭 방지"
L["Defensive Icon Tooltips"] = "생존기 아이콘 툴팁"
L["Defensives"] = "생존기"
L["Defensives:"] = "생존기:"
L["Del"] = "삭제"
L["Delete"] = "삭제"
L["Delete Binding"] = "단축키 삭제"
L["Delete binding for %s?"] = "%s 단축키를 삭제할까요?"
L["Delete Current Profile"] = "현재 프로필 삭제"
L["Delete Filter"] = "필터 삭제"
L["Delete filter \"%s\"? It will also be removed from every profile that uses it."] = "\"%s\" 필터를 삭제할까요? 이 필터를 사용하는 모든 프로필에서도 제거됩니다."
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[가져온 매크로 '%s'|1을;를; 삭제할까요?
이 매크로를 사용하는 단축키는 전부 삭제됩니다.

(원본 WoW 매크로는 삭제되지 않음)]=]
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[가져온 매크로 '%s'|1을;를; 삭제할까요?
이 매크로를 사용하는 단축키는 전부 삭제됩니다.

(원본 WoW 매크로는 삭제되지 않음)]=]
L["Delete Layout"] = "레이아웃 삭제"
L["Delete layout \"%s\"?"] = "\"%s\" 레이아웃을 삭제할까요?"
L["Delete Macro"] = "매크로 삭제"
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=['%s' 매크로를 삭제할까요?
이 매크로를 사용하는 모든 단축키도 같이 삭제됩니다.]=]
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=['%s' 매크로를 삭제할까요?
이 매크로를 사용하는 모든 단축키도 같이 삭제됩니다.]=]
L["Delete preset \"%s\"? Anything using it reverts to Default."] = "사전 설정 \"%s\"|1을;를; 삭제할까요? 이 사전 설정을 사용하는 모든 항목이 기본값으로 돌아갑니다."
L["Delete Profile"] = "프로필 삭제"
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=['%s' 프로필을 삭제할까요?

이 작업은 되돌릴 수 없습니다.]=]
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=['%s' 프로필을 삭제할까요?

이 작업은 되돌릴 수 없습니다.]=]
L["Delete Step"] = "단계 삭제"
L["Delete Template"] = "템플릿 삭제"
L["Delete template \"%s\"? Anything using it reverts to Default."] = "\"%s\" 템플릿을 삭제할까요? 이 템플릿을 사용하는 모든 설정이 기본값으로 되돌아갑니다."
L["Delete Text Element"] = "텍스트 요소 삭제"
L["Delete this text element?"] = "이 텍스트 요소를 삭제할까요?"
L["Deleted Filter"] = "삭제된 필터"
L["Deleted profile: %s"] = "프로필 삭제됨: %s"
L["Demon Hunter"] = "악마 사냥꾼"
--[[Translation missing --]]
--[[ L["Desaturate When Dead"] = "Desaturate When Dead"--]] 
L["Desaturate When Missing"] = "없을 경우 흑백 처리"
L["Description"] = "설명"
L["Description (optional)"] = "설명 (선택 사항)"
--[[Translation missing --]]
--[[ L["Detach"] = "Detach"--]] 
--[[Translation missing --]]
--[[ L["Detached"] = "Detached"--]] 
--[[Translation missing --]]
--[[ L["Detached or attached, and latency (Player only)."] = "Detached or attached, and latency (Player only)."--]] 
L["Detailed"] = "대형"
L["dev build"] = "개발 빌드"
L["Dev tools (alpha/beta builds only)"] = "개발자 도구 (알파/베타 빌드 전용)"
L["DF Chase"] = "DF 뒤쫓기"
L["DF Dash"] = "DF 점선"
L["DF Flash"] = "DF 깜빡임"
L["DF Pixel"] = "DF 픽셀"
L["DF Proc"] = "DF 스킬 발동"
L["DF Pulsate"] = "DF 맥박"
L["DF Smooth"] = "DF 부드러움"
L["DF Stops"] = "DF 파열음"
--[[Translation missing --]]
--[[ L["Diagonal Pattern"] = "Diagonal Pattern"--]] 
--[[Translation missing --]]
--[[ L["Diagonal Pattern + Gloss"] = "Diagonal Pattern + Gloss"--]] 
L["Dialog"] = "대화"
L["Different color in pandemic window"] = "팬데믹 구간에 다른 색상 사용"
--[[Translation missing --]]
--[[ L["Dim on Hover"] = "Dim on Hover"--]] 
--[[Translation missing --]]
--[[ L["Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."] = "Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."--]] 
L["Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."] = "워시 효과 아래의 프레임을 어둡게 만들어서 밝은 직업 색상이나 복잡한 생명력 바 위에서도 해제 색상을 명확하게 볼 수 있도록 합니다."
L["Direct API"] = "다이렉트 API"
L["Direction"] = "방향"
L["Disable"] = "비활성화"
L["Disable (set to false)"] = "비활성화 (false로 설정)"
L["Disable Blizzard Party Frames"] = "블리자드 기본 파티 프레임 비활성화"
L["Disable Blizzard Raid Frames"] = "블리자드 기본 공격대 프레임 비활성화"
L["Disable Buffs"] = "버프 비활성화"
L["Disable in Combat"] = "전투 중 비활성화"
L["Disable in PvP"] = "PvP에서 비활성화"
L["Disable Only While Flying"] = "비행 중에만 비활성화"
L["Disable only while flying"] = "비행 중에만 비활성화"
L["Disable Overlay"] = "오버레이 비활성화"
L["Disable Test Mode"] = "테스트 모드 비활성화"
L["Disable this if you want to use the same profile"] = "동일한 프로필을 사용하려면 이것을 비활성화하세요"
L["Disable While Mounted"] = "탈것 탑승시 비활성화"
L["Disable while mounted/flying"] = "지상/비행 탈것을 탔을 때 비활성화"
L["Disabled"] = "비활성화"
L["disabled"] = "비활성화됨"
L["Disabled — WoW API Change"] = "비활성화 — WoW API 변경"
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[블리자드 프레임을 비활성화하거나 활성화하려면 UI를 재시작해야 완전히 적용됩니다.

재시작할까요?]=]
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[블리자드 프레임을 비활성화하거나 활성화하려면 UI를 재시작해야 완전히 적용됩니다.

재시작할까요?]=]
L["Discovered"] = "발견됨"
L["Disease"] = "질병"
--[[Translation missing --]]
--[[ L["Disease debuffs, whoever can dispel them."] = "Disease debuffs, whoever can dispel them."--]] 
--[[Translation missing --]]
--[[ L["Dismiss"] = "Dismiss"--]] 
L["Dispel"] = "해제"
L["Dispel Border Inset"] = "해제 테두리 여백 삽입"
L["Dispel Detection"] = "해제 감지"
L["Dispel Overlay"] = "해제 오버레이"
L["Dispel Overlay Alpha"] = "해제 오버레이 불투명도"
L["Dispel overlay binds and colour resolution"] = "해제 오버레이 결속 및 색상 해상도"
L["Dispel Overlays"] = "해제 오버레이"
L["Dispel Symbol"] = "해제 기호"
L["Dispel Text"] = "해제 텍스트"
--[[Translation missing --]]
--[[ L["Dispel Type"] = "Dispel Type"--]] 
L["Dispel Type Colors"] = "해제 유형 색상"
L["Dispel Type Icon"] = "해제 유형 아이콘"
--[[Translation missing --]]
--[[ L["Dispellable"] = "Dispellable"--]] 
L["Dispellable By Me"] = "내가 해제 가능"
L["Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."] = "내가 해제 가능은 현재 전문화가 실제로 지울 수 있는 디버프만 강조합니다. 전체 해제 디버프는 다른 사람이 처리해야 할 디버프를 포함하여 지울 수 있는 모든 디버프를 강조합니다."
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "내가 해제 가능: 내가 해제할 수 있는 디버프만. 전체 해제 디버프: 해제가 가능한 모든 디버프."
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."] = "내가 해제 가능: 내가 해제할 수 있는 디버프만. 전체 해제 디버프: 해제가 가능한 모든 디버프. 모든 해제 유형: 누구도 해제할 수는 없지만 해제 유형이 있는 모든 디버프."
L["Dispellable Debuffs"] = "해제 가능한 디버프"
--[[Translation missing --]]
--[[ L["Dispels"] = "Dispels"--]] 
L["Display"] = "디스플레이"
L["Display labels above or beside each raid group."] = "각 파티의 위나 옆부분에 라벨을 표시합니다."
L["Display Mode"] = "표시 모드"
L["DISPLAYS"] = "디스플레이"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "특정 직업의 자원(신성한 힘, 기, 연계 점수, 영혼 조각, 비전 충전물, 정수)을 색깔 있는 작은 버블로 내 프레임에 표시합니다."
--[[Translation missing --]]
--[[ L["Divine Spirit (Priest)"] = "Divine Spirit (Priest)"--]] 
L["DND"] = "방해 금지"
L["Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."] = "신화+ 쐐기돌에서는 작동하지 않습니다. 전투 중에는 결과가 약간 지연될 수 있습니다."
L["doesn't have a profile assigned."] = "할당된 프로필이 없습니다."
L["Done"] = "완료"
L["Don't show this warning again"] = "이 경고를 다시 표시하지 않음"
--[[Translation missing --]]
--[[ L["Dots Pattern"] = "Dots Pattern"--]] 
L["Down"] = "아래"
L["DPS"] = "딜러"
--[[Translation missing --]]
--[[ L["DPS Blessing"] = "DPS Blessing"--]] 
L["DPS Icon Path"] = "딜러 아이콘 경로"
L["Drag"] = "드래그"
L["Drag to move"] = "드래그로 이동"
L["Drag to reorder groups. Top = first."] = "드래그로 파티 순서를 변경합니다. 맨 위 = 맨 앞입니다."
L["Drag to reorder. Top = first."] = "드래그로 순서를 변경합니다. 맨 위 = 맨 앞입니다."
--[[Translation missing --]]
--[[ L["Draw a dragon gripping the end of the frame on elite, rare and boss units."] = "Draw a dragon gripping the end of the frame on elite, rare and boss units."--]] 
L["Draw above frame border"] = "프레임 테두리 위에 그리기"
--[[Translation missing --]]
--[[ L["Draw the glow around the portrait too when it sits beside the frame."] = "Draw the glow around the portrait too when it sits beside the frame."--]] 
L["Drop on an anchor point to move %s"] = "%s|1을;를; 이동시키려면 고정 지점에 떨구세요"
L["Drop on an anchor point to place %s"] = "%s|1을;를; 배치하려면 고정 지점에 떨구세요"
L["Druid"] = "드루이드"
L["Dungeons"] = "던전"
L["Duplicate"] = "복제"
L["Duplicate Current"] = "현재 프로필 복제"
L["Duplicated profile '%s' to '%s'."] = "프로필 '%s'|1을;를; '%s'|1으로;로; 복제했습니다."
L["Duration"] = "지속시간"
L["Duration & stack display"] = "지속시간과 중첩 표시"
L["Duration Anchor"] = "지속시간 고정 지점"
L["Duration Bar"] = "지속시간 바"
L["Duration Color"] = "지속시간 색상"
L["Duration Font"] = "지속시간 글꼴"
L["Duration Format"] = "지속시간 형식"
L["Duration in seconds for the Pull Timer quick action."] = "빠른 작업의 풀링 타이머 지속시간입니다.(초)"
L["Duration Offset X"] = "지속시간 위치 조정 X"
L["Duration Offset Y"] = "지속시간 위치 조정 Y"
L["Duration Outline"] = "지속시간 외곽선"
L["Duration Position"] = "지속시간 위치"
L["Duration Scale"] = "지속시간 크기 비율"
L["Duration Text"] = "지속시간 텍스트"
L["Duration Text Color"] = "지속시간 텍스트 색상"
L["Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."] = "각 디스플레이는 해당 페이지(버프 바, 생존기 아이콘이나 오라 디자이너 그룹)에서 전용 필터를 골라 사용합니다. 이 줄은 파티와 공격대 모두에서 현재 이를 사용하는 디스플레이를 나열합니다."
--[[Translation missing --]]
--[[ L["Each frame keeps its own size and style."] = "Each frame keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Each frame places it on its own. Moving it on one frame leaves the other alone."] = "Each frame places it on its own. Moving it on one frame leaves the other alone."--]] 
L["Echo to Chat"] = "채팅창에도 출력"
L["Edge Glow (All Sides)"] = "모든 방향에 적용"
L["Edit"] = "수정"
L["Edit Binding"] = "단축키 수정"
--[[Translation missing --]]
--[[ L["Edit Cooldowns"] = "Edit Cooldowns"--]] 
L["Edit Copy"] = "사본으로 수정"
--[[Translation missing --]]
--[[ L["Edit in Mover"] = "Edit in Mover"--]] 
L["Edit Layout"] = "레이아웃 수정"
L["Edit Layout Range"] = "레이아웃 인원 규모 수정"
--[[Translation missing --]]
--[[ L["Edit link"] = "Edit link"--]] 
L["Edit Macro"] = "매크로 수정"
L["Edit Settings"] = "설정 편집"
L["Edit Steps"] = "단계 수정"
L["Edit this filter"] = "이 필터 편집"
--[[Translation missing --]]
--[[ L["Edit this list"] = "Edit this list"--]] 
L["Editing"] = "편집"
L["Editing built-in filter"] = "내장 필터 편집 중"
L["Editing custom filter"] = "사용자 정의 필터 편집 중"
L["Editing:"] = "편집:"
L["Editing: %s"] = "편집: %s"
L["Edits apply there too."] = "편집 내역이 그쪽에도 적용됩니다."
L["Effects"] = "효과 목록"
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
L["Ellipsis"] = "말줄임표"
L["Ellipsis (...)"] = "말줄임표 (...)"
L["Empty import string"] = "빈 가져오기 문자열"
--[[Translation missing --]]
--[[ L["Empty Pip"] = "Empty Pip"--]] 
L["Enable"] = "활성화"
L["Enable (set to true)"] = "활성화 (true로 설정)"
L["Enable AFK Icon"] = "자리 비움 아이콘 활성화"
L["Enable Alert When Expiring"] = "만료 임박 시 알림 활성화"
L["Enable Anyway"] = "무조건 활성화"
L["Enable Aura Designer"] = "오라 디자이너 활성화"
L["Enable BG Carrier Icon"] = "전장 깃수 아이콘 활성화"
L["Enable Binding Tooltips"] = "단축키 툴팁 활성화"
L["Enable Boss Debuffs"] = "보스 디버프 활성화"
L["Enable Buff Tooltips"] = "버프 툴팁 활성화"
L["Enable Buff-Dropped Sound"] = "버프 사라짐 소리 활성화"
L["Enable Buffs"] = "버프 활성화"
--[[Translation missing --]]
--[[ L["Enable Cast Bar"] = "Enable Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Enable Class Power"] = "Enable Class Power"--]] 
L["Enable Class Power Pips"] = "직업 자원 버블 활성화"
L["Enable Combat Icon"] = "전투 아이콘 활성화"
L["Enable Custom Sorting"] = "사용자 정의 정렬 활성화"
L["Enable Dead Fade"] = "죽은 유닛 흐려짐 효과 활성화"
L["Enable Debuff Tooltips"] = "디버프 툴팁 활성화"
L["Enable Debug Logging"] = "디버그 기록 활성화"
L["Enable Defensive Icon"] = "생존기 아이콘 활성화"
L["Enable Defensive Icon Tooltips"] = "생존기 아이콘 툴팁 활성화"
L["Enable Dispel Overlay"] = "해제 오버레이 활성화"
L["Enable Duration Bar"] = "지속시간 바 활성화"
L["Enable Element-Specific Alpha"] = "요소마다 개별 불투명도 활성화"
L["Enable Expiring"] = "만료 임박 활성화"
L["Enable Expiring Indicators"] = "만료 임박 표시기 활성화"
L["Enable Frame Border Overlay"] = "프레임 테두리 오버레이 활성화"
--[[Translation missing --]]
--[[ L["Enable Frame Fade"] = "Enable Frame Fade"--]] 
L["Enable Frame Tooltips"] = "프레임 툴팁 활성화"
L["Enable Group Labels"] = "파티 라벨 활성화"
L["Enable Heal Prediction"] = "치유 예측 활성화"
L["Enable Health Threshold Fade"] = "생명력 기준 흐려짐 효과 활성화"
L["Enable Leader Icon"] = "공대/파티장 아이콘 활성화"
L["Enable Missing Buff Icon"] = "버프 누락 아이콘 활성화"
L["Enable Missing Trigger"] = "버프 누락 트리거 활성화"
L["Enable Nicknames"] = "닉네임 활성화"
L["Enable Offscreen Nameplates"] = "화면 밖 이름표 활성화"
L["Enable Overlay"] = "오버레이 활성화"
L["Enable Party Frames"] = "파티 프레임 활성화"
L["Enable Permanent Mover"] = "영구 무버 활성화"
L["Enable Personal Targeted Spells"] = "나를 향한 시전 알림 활성화"
L["Enable Pet Frames"] = "소환수 프레임 활성화"
L["Enable Phased Icon"] = "다른 위상 아이콘 활성화"
L["Enable Ping Icon"] = "핑 아이콘 활성화"
--[[Translation missing --]]
--[[ L["Enable Power Infusion Helper"] = "Enable Power Infusion Helper"--]] 
L["Enable Raid Auto-Switching Layouts"] = "공격대 자동 레이아웃 전환 활성화"
L["Enable Raid Frames"] = "공격대 프레임 활성화"
L["Enable Raid Role Icon"] = "공격대 역할 아이콘 활성화"
L["Enable Raid Target Icon"] = "공격대 징표 아이콘 활성화"
L["Enable Ready Check Icon"] = "전투 준비 아이콘 활성화"
L["Enable Resource Bar"] = "자원 바 활성화"
L["Enable Resurrection Icon"] = "부활 아이콘 활성화"
L["Enable Resurrection Icon Tooltips"] = "부활 아이콘 툴팁 활성화"
L["Enable Sound Alert"] = "소리 알림 활성화"
L["Enable Spec Auto-Switch"] = "전문화 자동 전환 활성화"
L["Enable Stack-Gained Sound"] = "중첩 쌓임 소리 활성화"
L["Enable Status Text"] = "상태 텍스트 활성화"
L["Enable Summon Icon"] = "소환 아이콘 활성화"
L["Enable Target Marker Icon"] = "대상 징표 아이콘 활성화"
--[[Translation missing --]]
--[[ L["Enable Targeted List"] = "Enable Targeted List"--]] 
L["Enable Targeted Spells"] = "단일 대상 주문 활성화"
L["Enable Test Mode"] = "테스트 모드 활성화"
L["Enable Text Designer"] = "텍스트 디자이너 활성화"
L["Enable the checkbox above to use"] = "사용하려면 위의 체크박스를 켜세요"
L["Enable those only while reproducing a layout or sorting bug."] = "레이아웃이나 정렬 버그를 재현할 때만 이것들을 활성화하세요."
L["Enable Vehicle Icon"] = "차량 아이콘 활성화"
L["enabled"] = "활성화됨"
L["Enabled"] = "활성화"
L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "활성화된 필터들은 결합됩니다 — 선택된 필터와 일치하는 버프가 표시됩니다."
L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "활성화된 필터들은 결합됩니다 — 선택된 필터와 일치하는 디버프가 표시됩니다."
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[활성화: 공대원을 공격대 파티(1-8) 단위로 구성합니다.
비활성화: 모든 공대원을 하나의 일체형 그리드에 넣습니다.]=]
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[활성화: 공대원을 공격대 파티(1-8) 단위로 구성합니다.
비활성화: 모든 공대원을 하나의 일체형 그리드에 넣습니다.]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[프레임 모드의 활성화 또는 비활성화엔 UI 재시작이 필요합니다.

재시작할까요?]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[프레임 모드의 활성화 또는 비활성화엔 UI 재시작이 필요합니다.

재시작할까요?]=]
L["End"] = "뒤쪽"
L["END"] = "뒤쪽"
L["End (Right/Bottom)"] = "뒤쪽 (우측/아래)"
L["End of Group"] = "마지막 파티"
L["Ends with"] = "마지막 글자"
L["Ends with: matches any character whose name ends with this text."] = "마지막 글자: 이름이 이 텍스트로 끝나는 모든 캐릭터와 일치합니다."
L["Energy"] = "기력"
L["Enter a layout name"] = "레이아웃 이름을 입력하세요"
L["Enter a profile name"] = "프로필 이름을 입력하세요"
L["Enter a spell name above..."] = "위쪽에 주문 이름을 입력하세요..."
L["Enter a valid spell ID."] = "올바른 주문 ID를 입력하세요."
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "거리 확인에 사용할 주문 ID를 입력하세요. Enter를 누르면 적용됩니다. 드롭다운 선택을 사용하려면 입력칸을 비워두세요."
L["Enter name for copy of '%s':"] = "'%s' 복사본의 이름 입력:"
L["Enter new name for '%s':"] = "'%s'의 새 이름 입력:"
L["Enter new profile name:"] = "새 프로필 이름 입력:"
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "WoW 텍스처의 경로를 입력하세요. (파일 확장자는 자동으로 제거됨) 입력칸을 비워두면 DF 아이콘을 임시로 사용합니다."
L["Equipment Slots"] = "장비 슬롯"
L["Error: %s"] = "오류: %s"
L["Errors Only"] = "오류만"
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
L["Evoker"] = "기원사"
L["Exact name"] = "이름 완전 일치"
L["Exact: matches only this character. Add a realm as Name-Realm."] = "완전 일치: 이 캐릭터하고만 일치합니다. 서버는 이름-서버 형식으로 추가하세요."
L["Exclamation Mark"] = "느낌표"
L["Exclude Self"] = "나를 제외"
L["Exit Editing"] = "편집 종료"
--[[Translation missing --]]
--[[ L["Expand All"] = "Expand All"--]] 
L["Expand sections to toggle features. Click label text to jump to its settings page."] = "각 항목을 열어서 기능들을 켜고 끄세요. 라벨 텍스트를 클릭하면 해당 설정 페이지로 이동합니다."
L["Expiration"] = "만료 임박"
L["Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."] = "만료 임박과 팬데믹이 모두 덧칠로 설정되어 있습니다. 같은 영역을 커버하기 때문에 둘 중 하나만 표시됩니다."
L["Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."] = "만료 임박과 팬데믹이 모두 이 여백에 테두리를 그립니다. 모두 표시하려면 둘 중 하나는 다른 여백을 지정하세요."
L["Expire Alert"] = "만료 알림"
L["Expiring"] = "만료 임박"
L["Expiring Alpha"] = "만료 임박 불투명도"
L["Expiring Alpha Override"] = "만료 임박시 불투명도 변경"
L["Expiring Animation"] = "만료 임박 애니메이션"
L["Expiring Animation Frequency"] = "만료 임박 애니메이션 빈도"
L["Expiring Border Alpha"] = "만료 임박 테두리 불투명도"
L["Expiring Border Color"] = "만료 임박 테두리 색상"
L["Expiring Border Inset"] = "만료 임박 테두리 여백 삽입"
L["Expiring Border Thickness"] = "만료 임박 테두리 두께"
L["Expiring Color"] = "만료 임박 색상"
L["Expiring Color Override"] = "만료 임박시 색상 변경"
L["Expiring Effects"] = "만료 임박 효과"
L["Expiring Fill Color"] = "만료 임박 채우기 색상"
L["Expiring Indicator"] = "만료 임박 표시기"
L["Expiring indicator tracks the trigger with the least time remaining."] = "만료 임박 표시기가 남은 시간이 가장 적은 트리거를 추적합니다."
L["Expiring indicator tracks the trigger with the most time remaining."] = "만료 임박 표시기가 남은 시간이 가장 많은 트리거를 추적합니다."
L["Expiring Threshold (%)"] = "만료 임박 기준값 (%)"
L["Expiring Threshold (seconds)"] = "만료 임박 기준값 (초)"
L["Export"] = "내보내기"
L["Export Failed"] = "내보내기 실패"
L["Export failed. Please try again or check for errors."] = "내보내기를 실패했습니다. 다시 시도하거나 오류를 확인하세요."
L["Export failed: %s"] = "내보내기 실패: %s"
L["Export Filter"] = "필터 내보내기"
L["Export for"] = "내보내기:"
L["Export Profile"] = "프로필 내보내기"
L["Export Settings"] = "내보내기 설정"
L["Export Wizard"] = "내보내기 마법사"
--[[Translation missing --]]
--[[ L["Exports your active click-cast profile: %s"] = "Exports your active click-cast profile: %s"--]] 
L["External"] = "외부 애드온"
L["External API callback fires (OnFramesSorted, etc.)"] = "외부 API 콜백 발생 (OnFramesSorted 등)"
L["External Defensives"] = "외부 생존기"
L["Externals First"] = "외부 생존기 우선"
L["Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."] = "외부 생존기 우선: 다른 사람이 이 플레이어에게 시전한 생존기가 먼저 표시되고 자신의 것이 마지막에 표시됩니다. 긴급한 순서: 가장 먼저 만료되는 것부터 표시됩니다."
L["Faction"] = "진영"
--[[Translation missing --]]
--[[ L["Fade Color"] = "Fade Color"--]] 
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "유닛의 생명력이 설정된 기준값(예: 100% 또는 80%) 이상일 때 프레임이나 요소를 흐림 처리합니다."
L["Fade Out Duration"] = "페이드 아웃 지속시간"
--[[Translation missing --]]
--[[ L["Fade Spirit of Redemption"] = "Fade Spirit of Redemption"--]] 
--[[Translation missing --]]
--[[ L["Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."] = "Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."--]] 
--[[Translation missing --]]
--[[ L["Fade the Zs in and out. Off shows them still."] = "Fade the Zs in and out. Off shows them still."--]] 
--[[Translation missing --]]
--[[ L["Fade When Out of Range"] = "Fade When Out of Range"--]] 
L["Fading"] = "흐려짐 효과"
--[[Translation missing --]]
--[[ L["Failed"] = "Failed"--]] 
L["Failed to decode import data"] = "가져오기 데이터 디코딩 실패"
L["Failed to install hook (already hooked or API not available)"] = "후크 설치 실패 (이미 후크되었거나 API를 사용할 수 없음)"
L["Favourite"] = "즐겨찾기"
L["FD"] = "죽척"
--[[Translation missing --]]
--[[ L["Fill and Cover Corners"] = "Fill and Cover Corners"--]] 
--[[Translation missing --]]
--[[ L["Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."] = "Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."--]] 
L["Fill Color"] = "채워진 부위 색상"
--[[Translation missing --]]
--[[ L["Fill counter-clockwise."] = "Fill counter-clockwise."--]] 
L["Fill Direction"] = "채워지는 방향"
L["Fill Pulsate"] = "채워진 부위 맥박"
--[[Translation missing --]]
--[[ L["Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."] = "Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."--]] 
L["Filter"] = "필터"
L["Filter Designer"] = "필터 디자이너"
L["Filter Group"] = "필터 그룹"
L["Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."] = "필터 그룹 및 디버프 그룹입니다. 이곳의 아이콘은 하나씩 배치되는 것이 아니라 필터에서 가져오므로 툴팁을 통해서만 어떤건지 확인할 수 있습니다."
--[[Translation missing --]]
--[[ L["Filter imported: %s. Find it in the Filter Designer."] = "Filter imported: %s. Find it in the Filter Designer."--]] 
L["Filter Name"] = "필터 이름"
L["Filter registry: custom filter import, scrub and reference rewrites"] = "필터 레지스트리: 사용자 정의 필터 가져오기, 정리 및 참조 재작성"
--[[Translation missing --]]
--[[ L["Filter: %s"] = "Filter: %s"--]] 
--[[Translation missing --]]
--[[ L["Filters"] = "Filters"--]] 
L["FILTERS"] = "필터"
L["Finish"] = "완료"
--[[Translation missing --]]
--[[ L["Finish editing the auto layout first."] = "Finish editing the auto layout first."--]] 
--[[Translation missing --]]
--[[ L["First frame"] = "First frame"--]] 
--[[Translation missing --]]
--[[ L["First Name"] = "First Name"--]] 
--[[Translation missing --]]
--[[ L["First Name + Last Initial"] = "First Name + Last Initial"--]] 
L["First Party Frame"] = "첫 번째 파티 프레임"
L["First question"] = "첫 번째 질문"
L["First Raid Frame"] = "첫 번째 공격대 프레임"
L["First Unit"] = "첫 번째 유닛"
--[[Translation missing --]]
--[[ L["Fit Inside"] = "Fit Inside"--]] 
--[[Translation missing --]]
--[[ L["Fit to Bar"] = "Fit to Bar"--]] 
--[[Translation missing --]]
--[[ L["FIX"] = "FIX"--]] 
L["Fixed"] = "고정"
L["Fixed at 20 players (Mythic)"] = "20인으로 고정 (신화)"
--[[Translation missing --]]
--[[ L["Fixed Health"] = "Fixed Health"--]] 
L["Flash"] = "깜빡임"
L["Flash Speed"] = "깜빡임 속도"
--[[Translation missing --]]
--[[ L["Flat"] = "Flat"--]] 
L["Flat Grid Settings"] = "일체형 그리드 설정"
L["Flat raid layout and sorting"] = "일체형 공격대 레이아웃 및 정렬"
--[[Translation missing --]]
--[[ L["Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."] = "Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."--]] 
L["Floating Bar"] = "독립형 바"
L["Floating Bar Anchor"] = "독립형 바 고정 지점"
L["Floating Bar Position"] = "독립형 바 위치"
L["Focus"] = "집중"
--[[Translation missing --]]
--[[ L["FOCUS"] = "FOCUS"--]] 
L["Focus → Mouseover → Target"] = "주시 대상 → 마우스오버 → 대상"
--[[Translation missing --]]
--[[ L["Focus Target"] = "Focus Target"--]] 
--[[Translation missing --]]
--[[ L["Focus Target can only be Blizzard when Focus is."] = "Focus Target can only be Blizzard when Focus is."--]] 
L["Follow"] = "따르기"
--[[Translation missing --]]
--[[ L["Follow the Frame"] = "Follow the Frame"--]] 
--[[Translation missing --]]
--[[ L["Follow Triggers"] = "Follow Triggers"--]] 
--[[Translation missing --]]
--[[ L["Following the Triggers tab. Changing one of these stops that."] = "Following the Triggers tab. Changing one of these stops that."--]] 
L["Follows one of your filters"] = "필터 중 하나를 따릅니다"
L["Font"] = "글꼴"
L["Font Outline"] = "글꼴 외곽선"
L["Font Settings"] = "글꼴 설정"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "아이콘 대신 텍스트(소환, 부활, 자리 비움 등)로 표시할 때의 글꼴 설정입니다"
L["Font Size"] = "글꼴 크기"
L["Font sizes are not changed. Adjust sizes in each element's page."] = "글꼴 크기는 변경되지 않습니다. 각 요소의 페이지에서 크기를 조정하세요."
L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "이 설정 패널에 사용되는 글꼴입니다. 게임 내 프레임의 텍스트에는 영향을 주지 않습니다 — 프레임은 생명력 텍스트, 이름 텍스트, 상태 텍스트 페이지를 사용하세요."
L["Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."] = "이 설정 패널에 사용되는 글꼴입니다. 게임 내 프레임 텍스트에는 영향을 주지 않습니다 — 그 부분은 텍스트 디자이너를 사용하세요."
--[[Translation missing --]]
--[[ L["Fonts"] = "Fonts"--]] 
--[[Translation missing --]]
--[[ L["Fonts, colors and integrations"] = "Fonts, colors and integrations"--]] 
L["for all your loadouts."] = "모든 특성 구성에 사용됩니다."
L["For expiry colour, set the %s in Appearance."] = "만료 색상을 지정하려면 외형에서 %s|1을;를; 설정하세요."
L["For expiry colour, set the %s in Texture & Colors."] = "만료 색상을 지정하려면 텍스처 및 색상에서 %s|1을;를; 설정하세요."
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "@cursor, @mouseover 등이 필요한 아이템/매크로 용입니다. 단축키를 독점하므로 액션 바에서 같은 단축키를 사용할 수 없습니다."
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "이름표 및 월드 유닛용입니다. %s액션 바 단축키로는 작동하지 않습니다.%s"
--[[Translation missing --]]
--[[ L["For NPCs Use"] = "For NPCs Use"--]] 
L["Format"] = "형식"
L["Frame"] = "프레임"
L["Frame Alpha"] = "프레임 불투명도"
L["Frame Alpha (Above Threshold)"] = "프레임 불투명도 (기준값 이상)"
L["Frame Alpha (Out of Range)"] = "프레임 불투명도 (사거리 밖)"
L["Frame Alpha (Out of Range, In Combat)"] = "프레임 불투명도 (사거리 밖, 전투 중)"
L["Frame Alpha (Out of Range, Out of Combat)"] = "프레임 불투명도 (사거리 밖, 비전투)"
--[[Translation missing --]]
--[[ L["Frame Alpha (Spirit of Redemption)"] = "Frame Alpha (Spirit of Redemption)"--]] 
L["Frame Border Overlay"] = "프레임 테두리 오버레이"
L["Frame Count"] = "프레임 수"
L["Frame Display"] = "프레임 표시"
L["Frame Fade"] = "프레임 흐려짐 효과"
L["Frame Growth"] = "프레임 증가"
L["Frame Height"] = "프레임 높이"
L["Frame Layout"] = "프레임 레이아웃"
L["Frame Level"] = "프레임 레벨"
L["Frame Level Offset"] = "프레임 레벨 조정"
L["Frame Modes"] = "프레임 모드"
L["Frame opacity when health is above the threshold."] = "생명력이 기준값 이상일 때의 프레임 불투명도입니다."
L["Frame opacity while you are out of combat. The preview shows this value while you configure it."] = "비전투 상태일 때의 프레임 투명도입니다. 설정하는 동안 미리보기엔 이 값으로 표시됩니다."
L["Frame Padding"] = "프레임 안쪽 여백"
L["FRAME PREVIEW"] = "프레임 미리보기"
L["Frame Scale"] = "프레임 크기 비율"
L["Frame Size"] = "프레임 크기"
L["Frame size, spacing, growth direction, container resize"] = "프레임 크기, 간격, 확장 방향, 컨테이너 크기 재조정"
--[[Translation missing --]]
--[[ L["Frame Source"] = "Frame Source"--]] 
L["Frame Spacing"] = "프레임 간격"
L["Frame Strata"] = "프레임 층"
L["Frame Style"] = "프레임 스타일"
L["Frame Tooltips"] = "프레임 툴팁"
L["Frame Type"] = "프레임 유형"
L["Frame Width"] = "프레임 너비"
L["Frame-Level Effect"] = "프레임 범위 효과"
L["FRAME-LEVEL EFFECTS"] = "프레임 단위 효과"
--[[Translation missing --]]
--[[ L["Frames"] = "Frames"--]] 
L["Frames & Layout"] = "프레임 및 레이아웃"
--[[Translation missing --]]
--[[ L["Frames are unlocked"] = "Frames are unlocked"--]] 
L["Frames centered on screen."] = "프레임이 화면 중앙에 배치됐습니다."
L["Frames Grow From"] = "프레임 증가 방향"
L["Frames locked."] = "프레임 위치 고정됨."
L["Frames unlocked. Drag to move, right-click to lock."] = "프레임 고정 해제됨. 드래그로 이동, 우클릭으로 고정."
L["Frames: %s"] = "프레임: %s"
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[FrameSort 애드온이 감지되었습니다. 활성화하면 FrameSort가 프레임 순서를 제어합니다.

%s시험용:%s 신기능으로 모든 환경에서 완벽하게 작동하지 않을 수 있습니다. 문제가 발생하면 신고해주세요.]=]
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[FrameSort 애드온이 감지되었습니다. 활성화하면 FrameSort가 프레임 순서를 제어합니다.

%s시험용:%s 신기능으로 모든 환경에서 완벽하게 작동하지 않을 수 있습니다. 문제가 발생하면 신고해주세요.]=]
L["FrameSort addon integration"] = "FrameSort 애드온 통합"
L["FrameSort Integration"] = "FrameSort 통합"
--[[Translation missing --]]
--[[ L["Friendly"] = "Friendly"--]] 
L["Friendly Boss NPCs"] = "우호적 보스 NPC"
L["Friendly Only"] = "우호적 유닛만"
L["Friends"] = "친구"
L["From a Filter"] = "필터에서 가져오기"
--[[Translation missing --]]
--[[ L["From Any Player"] = "From Any Player"--]] 
L["From Center"] = "중앙에서부터"
L["Full"] = "전체"
--[[Translation missing --]]
--[[ L["Full changelog"] = "Full changelog"--]] 
L["Full customisation. Does not cover boss debuffs (private auras)."] = "완전한 커스터마이징. 보스 디버프(프라이빗 오라)엔 입혀지지 않습니다."
L["Full Frame"] = "전체 프레임"
--[[Translation missing --]]
--[[ L["Full Name"] = "Full Name"--]] 
L["Fully Combat Safe: Frames will update normally during combat."] = "완벽하게 안전한 전투: 전투 중에도 프레임이 정상적으로 업데이트됩니다."
L["Fury"] = "분노"
L["G1"] = "G1"
L["Gaining Aggro Text"] = "어그로 획득 텍스트"
L["Game Default"] = "게임 기본 설정"
L["Gap"] = "간격"
L["Gap between one column of groups and the column beside it."] = "파티의 세로 줄 간격입니다."
L["Gap between one group and the next along the same row."] = "같은 가로 줄에서 한 파티와 다음 파티의 간격입니다."
L["Gap between one group and the next down the same column."] = "같은 세로 줄에서 한 파티와 다음 파티 간격입니다."
L["Gap between one row of groups and the row below it."] = "파티 가로 줄과 밑에 파티 가로 줄 간격입니다."
L["Gap Between Pips"] = "버블 간격"
L["General"] = "일반"
L["General Import"] = "일반 가져오기"
L["General Imports"] = "일반 가져오기"
L["Generate Export String"] = "내보내기 문자열 생성"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "자체적으로 독립된 테두리 오버레이를 가집니다. 여러 사용자 정의 테두리가 동시에 표시될 수 있습니다."
L["Ghost"] = "유령"
L["Give this aura its own border"] = "이 오라에 자체 테두리를 넣습니다"
L["Global"] = "전역 설정"
--[[Translation missing --]]
--[[ L["GLOBAL"] = "GLOBAL"--]] 
L["Global Defaults"] = "전역 기본값"
L["Global Font Settings"] = "전역 글꼴 설정"
L["Global Fonts"] = "전역 글꼴"
L["Global Frame Fade"] = "전역 프레임 흐려짐 효과"
L["Global Keybind:"] = "전역 단축키:"
L["Global: "] = "전역: "
--[[Translation missing --]]
--[[ L["Global: %s"] = "Global: %s"--]] 
--[[Translation missing --]]
--[[ L["Gloss"] = "Gloss"--]] 
L["Glow"] = "반짝임"
L["Glow (ADD)"] = "반짝임 (ADD)"
L["Glow Alpha"] = "반짝임 불투명도"
L["Glow Color"] = "반짝임 색상"
--[[Translation missing --]]
--[[ L["Glow Important Spells"] = "Glow Important Spells"--]] 
L["Glow Style"] = "반짝임 스타일"
L["Glyph"] = "표식"
L["Go Back"] = "뒤로 가기"
L["Goes to: %s"] = "이동: %s"
L["Gradient"] = "그라데이션"
L["Gradient Color Alpha"] = "그라데이션 색상 불투명도"
L["Gradient Direction"] = "그라데이션 방향"
L["Gradient End Color"] = "그라데이션 끝 색상"
L["Gradient End Colour"] = "그라데이션 종료 색상"
L["Gradient Intensity"] = "그라데이션 강도"
L["Gradient Opacity"] = "그라데이션 불투명도"
L["Gradient Position"] = "그라데이션 위치"
L["Gradient Size"] = "그라데이션 크기"
L["Gradient Start Color"] = "그라데이션 시작 색상"
L["Gradient Start Colour"] = "그라데이션 시작 색상"
L["Gray"] = "회색"
L["Green"] = "녹색"
L["Grid"] = "격자"
L["Grid Alignment"] = "그리드 정렬"
L["Grid Layout"] = "그리드 레이아웃"
--[[Translation missing --]]
--[[ L["Grid Pattern"] = "Grid Pattern"--]] 
L["Grid Size"] = "그리드 크기"
L["Group"] = "파티"
L["Group %d"] = "%d파티"
L["Group %d Slot %d"] = "%d파티 %d번 슬롯"
L["Group %d Slot %d (header)"] = "%d파티 %d번 슬롯 (헤더)"
L["Group 1"] = "Group 1"
L["Group Alignment"] = "파티 정렬"
L["Group composition changes, throttling, sorting decisions"] = "그룹 구성 변경, 조절, 정렬 결정"
L["Group Display Order"] = "파티 표시 순서"
L["Group Frames"] = "공격대 파티 프레임"
L["Group Labels"] = "파티 라벨"
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[파티 라벨은 일체형 그리드 레이아웃에서 사용할 수 없습니다.

파티 라벨을 사용하려면 프레임 설정에서
'파티 기반 레이아웃 사용'을 활성화하세요.]=]
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[파티 라벨은 일체형 그리드 레이아웃에서 사용할 수 없습니다.

파티 라벨을 사용하려면 프레임 설정에서
'파티 기반 레이아웃 사용'을 활성화하세요.]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[파티 라벨은 공격대 프레임에서만 사용할 수 있습니다.

설정 패널 상단의 버튼을 눌러서 공격대 모드로 전환하면
파티 라벨을 설정할 수 있습니다.]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[파티 라벨은 공격대 프레임에서만 사용할 수 있습니다.

설정 패널 상단의 버튼을 사용하여 공격대 모드로 전환하면
파티 라벨을 설정할 수 있습니다.]=]
L["Group Layout Settings"] = "파티 기반 레이아웃 설정"
L["GROUP NAME"] = "그룹 이름"
L["Group Number"] = "파티 번호"
L["Group Position"] = "그룹 위치"
--[[Translation missing --]]
--[[ L["Group Roles"] = "Group Roles"--]] 
L["Group Roster"] = "그룹 명단"
L["Group Settings"] = "그룹 설정"
L["Group Spacing"] = "파티 간격"
L["Group Visibility"] = "파티 표시"
L["Group X Offset"] = "그룹 X 위치 조정"
L["Group Y Offset"] = "그룹 Y 위치 조정"
L["Groups"] = "파티"
L["Groups Anchor"] = "파티 고정 지점"
L["Groups Before Wrap"] = "줄바꿈 전 파티 수"
L["Groups Grow From"] = "파티 증가 방향"
L["Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."] = "주문을 하나씩 선택하는 대신 카테고리(보스, 군중 제어, 해제 가능 등)별로 여러개가 선택되어 있는 디버프 그룹입니다."
L["Groups Per Column"] = "세로 한줄 당 파티 수"
L["Groups Per Row"] = "가로 한줄 당 파티 수"
--[[Translation missing --]]
--[[ L["Groups without assigned roles show everyone."] = "Groups without assigned roles show everyone."--]] 
L["Grow"] = "확장"
L["GROWTH"] = "증가 방향"
L["Growth"] = "증가 방향"
L["Growth Direction"] = "증가 방향"
L["GUI reset to default size, scale, and position."] = "GUI가 기본 크기, 크기 비율, 위치로 초기화되었습니다."
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "프레임에 표시되는 버프와 디버프의 설정 가이드입니다."
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "보스 디버프를 강조하는 프레임 테두리 오버레이 설정 가이드입니다."
L["Guild"] = "길드"
--[[Translation missing --]]
--[[ L["Half"] = "Half"--]] 
L["Handle Color"] = "핸들 색상"
L["Handle Height"] = "핸들 높이"
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "마우스를 올리기 전엔 핸들이 보이지 않습니다. 서서히 나타나고 사라집니다."
L["Handle Position"] = "핸들 위치"
L["Handle Width"] = "핸들 너비"
L["Harmful"] = "해로움"
L["Has Aggro Text"] = "어그로 획득 텍스트"
--[[Translation missing --]]
--[[ L["Have a Hostile Target"] = "Have a Hostile Target"--]] 
--[[Translation missing --]]
--[[ L["Have a Target"] = "Have a Target"--]] 
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[여러 클릭 시전 애드온이 활성화되면 충돌 및
예상치 못한 동작이 발생할 수 있습니다.

%s주의해서 사용하세요!%s]=]
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[여러 클릭 시전 애드온이 활성화되면 충돌 및
예상치 못한 동작이 발생할 수 있습니다.

%s주의해서 사용하세요!%s]=]
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = "버프나 디버프에 문제가 있나요? 설정 마법사를 실행해서 도움을 받으세요."
L["Header show/hide and state-driver changes"] = "헤더 표시/숨김 및 스테이트 드라이버 변경"
L["Heal Absorb"] = "치유 흡수"
L["Heal Absorb Amount"] = "치유 흡수량"
L["Heal Prediction"] = "치유 예측"
L["Heal Prediction Color"] = "치유 예측 색상"
L["Healer"] = "힐러"
--[[Translation missing --]]
--[[ L["Healer Blessing"] = "Healer Blessing"--]] 
L["Healer Icon Path"] = "힐러 아이콘 경로"
L["Healers"] = "힐러"
L["Healing"] = "치유"
L["Health"] = "생명력"
L["Health Bar"] = "생명력 바"
L["Health Bar Alpha"] = "생명력 바 불투명도"
L["Health Bar Color"] = "생명력 바 색상"
L["Health Bar Texture"] = "생명력 바 텍스처"
L["Health bar value writes, including Reduced Max Health"] = "생명력 바 수치를 줄어든 전체 생명력을 포함해 작성합니다"
--[[Translation missing --]]
--[[ L["Health colour mode, so Target can colour by reaction."] = "Health colour mode, so Target can colour by reaction."--]] 
L["Health Deficit"] = "생명력 손실"
L["Health Format"] = "생명력 형식"
L["Health Gradient"] = "생명력 그라데이션"
L["Health Text"] = "생명력 텍스트"
L["Health Text Alpha"] = "생명력 텍스트 불투명도"
L["Health Text Anchor"] = "생명력 텍스트 고정 지점"
L["Health Text Color"] = "생명력 텍스트 색상"
L["Health Threshold (%)"] = "생명력 기준값 (%)"
L["Health Threshold Fading"] = "생명력 기준 흐려짐 효과"
L["Health X Offset"] = "생명력 X 위치 조정"
L["Health Y Offset"] = "생명력 Y 위치 조정"
L["Height"] = "높이"
L["Height / Thickness"] = "높이 / 두께"
--[[Translation missing --]]
--[[ L["Height, colours, texture, interrupt marker."] = "Height, colours, texture, interrupt marker."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours, background."] = "Height, texture, colours, background."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours."] = "Height, texture, colours."--]] 
--[[Translation missing --]]
--[[ L["Hello, %s"] = "Hello, %s"--]] 
L["Helpful"] = "이로움"
L["Here's what we'll set up:"] = "설정할 사항들입니다:"
L["Hex"] = "16진수"
L["Hidden"] = "표시 안함"
--[[Translation missing --]]
--[[ L["Hide"] = "Hide"--]] 
L["Hide % Symbol"] = "% 기호 숨기기"
L["Hide Above (seconds)"] = "높으면 숨김 (초)"
L["Hide Above Threshold"] = "기준값보다 높으면 숨기기"
--[[Translation missing --]]
--[[ L["Hide and Reload"] = "Hide and Reload"--]] 
L["Hide Auras"] = "오라 숨기기"
L["Hide Blizzard Party Frames"] = "블리자드 파티 프레임 숨기기"
--[[Translation missing --]]
--[[ L["Hide Blizzard Player Cast Bar"] = "Hide Blizzard Player Cast Bar"--]] 
L["Hide Blizzard Player Frame"] = "블리자드 기본 내 프레임 숨기기"
L["Hide Blizzard Raid Frames"] = "블리자드 공격대 프레임 숨기기"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "생존기 바 또는 오라 디자이너에 이미 표시된 버프를 버프 바에서 숨깁니다."
L["Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."] = "전체 지속시간이 기준값보다 긴 버프를 숨깁니다 - 1시간 짜리 음식이나 영약 버프 같은 것들입니다. 지속시간이 없는 버프도 (영구 오라) 함께 숨겨집니다."
L["Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."] = "지속시간이 없는 버프를 숨깁니다. 취소하기 전까진 남아있는 오라들입니다. 긴 지속시간 버프도 같이 숨겨집니다."
L["Hide Casts Targeting You"] = "나를 대상으로 하는 시전 숨기기"
L["Hide Cooldown Swipe"] = "쿨타임 애니메이션 숨기기"
L["Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."] = "전체 지속시간이 기준값보다 긴 디버프를 숨깁니다. 지속시간이 없는 디버프도 (영구 오라) 함께 숨겨집니다."
--[[Translation missing --]]
--[[ L["Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."] = "Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."--]] 
L["Hide Drag Overlay"] = "드래그용 오버레이 숨기기"
L["Hide duplicate buffs"] = "중복 버프 숨기기"
L["Hide Duplicate Buffs"] = "중복된 버프 숨기기"
L["Hide Duplicate Debuffs"] = "중복된 디버프 숨기기"
--[[Translation missing --]]
--[[ L["Hide Duplicates Between Groups"] = "Hide Duplicates Between Groups"--]] 
L["Hide Duration Above Threshold"] = "기준값 이상일 때 지속시간 숨기기"
L["Hide Duration on Permanent Auras"] = "영구 오라는 지속시간 숨김"
L["Hide from Main Frames"] = "메인 프레임에서 숨기기"
L["Hide from Main Frames Tooltip"] = "이 세트의 고정된 구성원들을 메인 파티/공격대 프레임에서 제거하여 고정된 세트에만 나타나게 합니다. 전투 중이 아닐 때 적용됩니다. 프레임 정렬 설정은 보존됩니다."
L["Hide Icon (Text Only)"] = "아이콘 숨기기 (텍스트만 표시)"
L["Hide in Combat"] = "전투 중 숨기기"
L["Hide In Combat"] = "전투 중 숨기기"
L["Hide Intro Flash"] = "도입부 깜빡임 숨기기"
L["Hide items when 0"] = "0일 때 항목 숨기기"
L["Hide Legacy Text"] = "옛날 텍스트 숨기기"
L["Hide Long Buffs"] = "긴 버프 숨기기"
L["Hide Long Debuffs"] = "긴 디버프 숨기기"
L["Hide Longer Than (minutes)"] = "이상이면 숨기기 (분)"
--[[Translation missing --]]
--[[ L["Hide Longer Than (seconds)"] = "Hide Longer Than (seconds)"--]] 
L["Hide Mover"] = "무버 숨기기"
--[[Translation missing --]]
--[[ L["Hide notice"] = "Hide notice"--]] 
L["Hide on Tanks"] = "탱커일 때 숨기기"
--[[Translation missing --]]
--[[ L["Hide Out of Combat"] = "Hide Out of Combat"--]] 
L["Hide Out-of-Combat Casts"] = "비전투 시 시전 숨기기"
L["Hide Permanent Auras"] = "영구 오라 숨기기"
L["Hide raid buffs from buff bar"] = "버프 바에서 공격대 버프 숨기기"
L["Hide Raid Buffs from Buff Bar"] = "버프 바에서 공격대 버프 숨기기"
--[[Translation missing --]]
--[[ L["Hide rows remove debuffs either way."] = "Hide rows remove debuffs either way."--]] 
L["Hide Self from Party Frames"] = "파티 프레임에서 내 프레임 숨기기"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "프레임에서 특정 버프와 디버프를 숨깁니다. 주문을 클릭하면 블랙리스트에 넣고 뺄 수 있습니다. 블랙리스트에 들어간 오라는 버프 바나 오라 디자이너 표시기에 나타나지 않습니다."
L["Hide Status Icons"] = "상태 아이콘 숨기기"
L["hide test frames"] = "테스트 프레임 숨기기"
L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "유닛 프레임 자체 이름 / 생명력 / 상태 텍스트를 숨겨서 텍스트 디자이너 요소만 표시합니다. 테스트 중에만 사용됩니다 — 텍스트 위젯을 복구하려면 이 옵션을 끄세요."
--[[Translation missing --]]
--[[ L["Hide tip"] = "Hide tip"--]] 
L["Hide Tooltip on Mouseover"] = "마우스를 올렸을 때 툴팁 숨기기"
--[[Translation missing --]]
--[[ L["Hide warning"] = "Hide warning"--]] 
--[[Translation missing --]]
--[[ L["Hide When"] = "Hide When"--]] 
L["Hide when 0"] = "0일 때 숨기기"
--[[Translation missing --]]
--[[ L["Hide When Empty"] = "Hide When Empty"--]] 
--[[Translation missing --]]
--[[ L["Hide When Not Casting"] = "Hide When Not Casting"--]] 
--[[Translation missing --]]
--[[ L["Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."] = "Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."--]] 
L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "기본 블리자드 파티 프레임에 등록된 모든 이벤트를 숨기고 해제해서 성능을 소모하지 않게 합니다."
L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "기본 블리자드 공격대 프레임에 등록된 모든 이벤트를 숨기고 해제해서 성능을 소모하지 않게 합니다."
L["Hides Blizzard frames but keeps them active for aura filtering."] = "오라 필터링을 위해 블리자드 프레임을 활성화 상태로 유지하고 프레임만 숨깁니다."
L["Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."] = "다른데서 표시되고 있는 버프는 숨깁니다 — 오라 디자이너 표시기나 생존기 바 — 따라서 2번씩 표시되지 않습니다."
L["Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."] = "오라 디자이너 그룹에서 표시중인 디버프는 숨겨서 두번씩 표시되지 않습니다."
L["Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."] = "비활동 상태인 주변 NPC가 시전하는 주문을 숨깁니다: 비전투 상태의 적들이 대상 없는 시전을 하고 있습니다. 자신 또는 그룹 구성원을 향한 주문은 항상 표시하기 때문에 풀링 후 첫 시전은 절대 숨겨지지 않습니다."
--[[Translation missing --]]
--[[ L["Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."] = "Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."--]] 
L["Hides the default Blizzard player portrait and health bar."] = "기본 블리자드 내 초상화와 생명력 바를 숨깁니다."
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "전투 중 핸들을 숨깁니다. 비활성화하면 핸들 색상이 변경되어 전투 중에 잠금 여부를 표시합니다."
--[[Translation missing --]]
--[[ L["Hiding %d"] = "Hiding %d"--]] 
L["High"] = "높음"
L["High Health (100%)"] = "높은 생명력 (100%)"
L["High Threat (Yellow)"] = "높은 위협 수준 (노란색)"
L["Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."] = "높은 숫자가 낮은 숫자 위에 그려집니다. DandersFrames의 모든 프레임 레벨은 유닛 프레임을 기준으로 계산되는 동일한 기준을 사용하므로 서로 직접 비교할 수 있습니다."
L["Higher priority wins"] = "높은 우선순위가 우선함"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "값이 높을수록 바가 더 많은 요소 위에 그려집니다. 프레임 테두리는 10레벨에 있습니다."
L["Highest Threat (Orange)"] = "가장 높은 위협 (주황색)"
L["Highlight"] = "강조"
--[[Translation missing --]]
--[[ L["Highlight Animation"] = "Highlight Animation"--]] 
L["Highlight Color"] = "강조 색상"
L["Highlight Dispellable"] = "해제 가능 디버프 강조"
L["Highlight for User"] = "사용자에게 강조 표시"
L["Highlight for user to configure"] = "사용자가 직접 설정하도록 강조 표시"
L["Highlight Important Debuffs"] = "중요 디버프 강조"
L["Highlight Important Spells"] = "중요 주문 강조"
L["Highlight Settings"] = "강조 효과 설정"
L["Highlight Settings (comma-separated dbKeys)"] = "강조 효과 설정 (쉼표로 구분된 dbKey)"
--[[Translation missing --]]
--[[ L["Highlight Shadow"] = "Highlight Shadow"--]] 
L["Highlight Style"] = "강조 효과 스타일"
L["Highlight the bar when the enemy is casting at you."] = "적이 나에게 시전할 때 바에 강조 효과를 줍니다."
L["Highlighted Units"] = "강조된 유닛"
L["Highlights"] = "강조 효과"
L["Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."] = "남은 시간의 손실 없이 재활성할 수 있는 오라를 강조합니다. 게임이 주문마다 따로 그 시점을 결정합니다 — 재활성할 수 없는 오라는 강조되지 않습니다."
L["Highlights each icon once the aura can be refreshed without losing time."] = "남은 시간의 손실 없이 오라를 재활성할 수 있게 되면 오라 아이콘을 강조합니다."
L["Highlights: %s"] = "강조됨: %s"
L["Hold Alt"] = "Alt 누르기"
L["Hold Ctrl"] = "Ctrl 누르기"
L["Hold Shift"] = "Shift 누르기"
L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "신성한 보루와 신성한 무기는 같은 오라 시그니처를 공유해서 개별 추적을 할 수 없습니다. 두 버프 모두 이 단일 표시기를 발동합니다."
--[[Translation missing --]]
--[[ L["Home"] = "Home"--]] 
L["Horizontal"] = "가로"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "가로 고정은 버블을 왼쪽에서 오른쪽으로 나열합니다. 왼쪽/오른쪽 고정은 프레임 측면을 따라 버블을 세로로 쌓습니다."
L["Horizontal Spacing"] = "가로 간격"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "가로: 공대원이 세로로 쌓이고 파티는 왼쪽에서 오른쪽 방향으로 증가합니다."
--[[Translation missing --]]
--[[ L["Hostile"] = "Hostile"--]] 
L["Hostile Only"] = "적대적 유닛만"
L["Hover Applies To"] = "마우스오버 적용 대상"
L["Hover Highlight"] = "마우스오버 강조"
L["Hover Settings"] = "마우스오버 설정"
L["Hovered Frame Only"] = "마우스오버한 프레임만"
--[[Translation missing --]]
--[[ L["How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."] = "How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."--]] 
--[[Translation missing --]]
--[[ L["How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."] = "How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."--]] 
--[[Translation missing --]]
--[[ L["How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."] = "How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."--]] 
L["How far inside the frame edge the dispel border sits. Negative values push it outward, ringing the frame rather than hugging it."] = "해제 테두리가 프레임 가장자리 안쪽으로 얼마나 들어갈지 설정합니다. 음수 값은 테두리를 바깥쪽으로 밀어내어 프레임 내부를 두르는 대신 프레임 외곽을 고리 형태로 감쌉니다."
L["How far inside the frame edge the highlight sits. Negative values push it outward, so it rings the frame instead of hugging it — useful when the highlight would otherwise sit under auras or text."] = "강조 효과가 프레임 가장자리 안쪽으로 얼마나 들어갈지 설정합니다. 음수 값은 바깥쪽으로 밀어내어 프레임 내부를 두르는 대신 외곽을 감싸게 합니다 — 강조 효과가 오라나 텍스트에 가려질 때 유용합니다."
L["How far inside the icon edge the highlight sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "강조 효과가 아이콘 가장자리 안쪽으로 얼마나 들어갈지 설정합니다. 음수 값은 바깥쪽으로 밀어내어 아이콘 위에 얹지 않고 아이콘 외곽을 감쌉니다."
L["How far inside the icon edge the reveal sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "노출 효과가 아이콘 가장자리 안쪽으로 얼마나 들어갈지 설정합니다. 음수 값은 바깥쪽으로 밀어내서 아이콘 위에 얹는 대신 아이콘 외곽을 감쌉니다."
L["How far the dispel-type ring sits inside the icon edge. Negative values push it outward into a halo around the icon instead."] = "해제 유형 고리가 아이콘 가장자리 안쪽으로 얼마나 들어갈지 설정합니다. 음수 값은 바깥쪽으로 밀어내서 아이콘 주변에 후광을 형성합니다."
L["How far the effect runs along each edge from the corner before stopping. Small values leave four short brackets instead of a full outline."] = "모서리에서 시작된 효과가 각 가장자리를 따라 얼마나 뻗어나갈지 설정합니다. 작은 값은 전체 외곽선 대신 4개의 짧은 대괄호 형태가 됩니다."
--[[Translation missing --]]
--[[ L["How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."] = "How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."--]] 
L["How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."] = "효과가 움직이는 속도를 설정합니다. DF 점선에서는 점선이 가장자리를 따라 얼마나 빨리 움직이는지를 설정하며 0으로 설정하면 멈춥니다. 다른 효과에선 깜빡이는 주기이며 0은 효과의 기본 속도를 사용합니다."
L["How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."] = "이동 효과의 두께를 설정합니다. 테두리 두께와는 별개로 작동합니다 — 애니메이션은 자체 레이어에 그려지므로 테두리 밑부분보다 더 두껍거나 얇아질 수 있습니다."
L["How it works"] = "작동 방식"
--[[Translation missing --]]
--[[ L["How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."] = "How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."--]] 
--[[Translation missing --]]
--[[ L["How large the mock frame is drawn here. Changes nothing in game."] = "How large the mock frame is drawn here. Changes nothing in game."--]] 
L["How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."] = "이동하는 각 조각의 길이를 설정합니다. 짧은 값은 빠르게 튀는 불꽃처럼 보이고 긴 값은 꼬리가 바닥을 쓸어내리는 것처럼 보입니다."
--[[Translation missing --]]
--[[ L["How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."] = "How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."--]] 
L["How many groups sit in a column before a new column starts. At 8, every group shares one column."] = "새로 줄 하나를 만들기 전에 세로 줄에 배치할 파티 수입니다. 8로 설정하면 모든 파티가 하나의 세로 줄을 공유합니다."
L["How many groups sit on a row before a new row starts. At 8, every group shares one row."] = "새로 줄 하나를 만들기 전에 가로 줄에 배치할 파티 수입니다. 8로 설정하면 모든 파티가 하나의 가로 줄을 공유합니다."
L["How many separate lights travel around the border. More reads as busier and costs a little more to draw."] = "테두리를 따라 이동하는 빛의 개수를 설정합니다. 개수가 많을수록 더 자주 읽고 그릴때 컴퓨터 자원을 좀 더 소모합니다."
L["How much larger an important debuff renders. 1.00 keeps it the same size as the rest of the row."] = "중요 디버프를 얼마나 크게 표시할지 설정합니다. 1.00은 줄의 다른 아이콘들과 같은 크기를 유지합니다."
L["How often aura countdown text refreshes. Smooth updates ten times a second, Performance once a second. Normal keeps the standard rate."] = "오라 카운트 텍스트의 갱신 주기입니다. 부드럽게는 초당 10회, 성능 모드는 초당 1회, 보통은 기본 갱신 빈도를 유지합니다."
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "거리 확인 빈도입니다. (초단위) 낮은 값 = 빠르게 반응하지만 더 많은 CPU 자원 사용. 기본값: 0.5초"
--[[Translation missing --]]
--[[ L["HOW SHOULD IT SHOW?"] = "HOW SHOULD IT SHOW?"--]] 
L["How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."] = "테두리 색상이 뒤에 있는 것들과 혼합되는 방식을 설정합니다. 혼합은 일반적인 방식입니다. 더하기는 밝게 만들어 색이 들어간 광원 효과를 냅니다. 변조는 어둡게 만듭니다. 비활성화는 불투명도를 완전히 무시하고 단색으로 그립니다."
--[[Translation missing --]]
--[[ L["How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."] = "How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."--]] 
L["How the Filter Designer works"] = "필터 디자이너 작동 방식"
L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."] = "고정 위치를 통해 박스 위치가 결정된 후, 텍스트가 해당 박스 내부에서 배치되는 방식입니다. 여유 공간이 확보될 만큼 넓은 텍스트에에서만 눈에 띕니다 — 고정 위치는 요소 주변에 박스를 이동시키는 역할입니다."
--[[Translation missing --]]
--[[ L["How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."] = "How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."--]] 
L["How this renders"] = "렌더링 방식"
L["How this works"] = "작동 방식"
--[[Translation missing --]]
--[[ L["How visible the frame stays while the priest is in Spirit of Redemption."] = "How visible the frame stays while the priest is in Spirit of Redemption."--]] 
L["How would you like to configure the filters?"] = "필터를 어떻게 설정할까요?"
L["HP"] = "생명력 텍스트"
L["HP Deficit"] = "생명력 손실"
L["HP Percent"] = "생명력 백분율"
L["Hunter"] = "사냥꾼"
L["Hybrid"] = "하이브리드"
L["Hybrid Mode"] = "하이브리드 모드"
L["I understand, enable it"] = "이해했어요. 활성화 합니다."
L["I, II, III..."] = "I, II, III..."
L["Icon"] = "아이콘"
L["Icon Effects"] = "아이콘 효과"
L["Icon Height"] = "아이콘 높이"
L["Icon Offset X"] = "아이콘 위치 조정 X"
L["Icon Offset Y"] = "아이콘 위치 조정 Y"
L["Icon Opacity"] = "아이콘 불투명도"
L["Icon Position"] = "아이콘 위치"
L["Icon Ratio"] = "아이콘 비율"
--[[Translation missing --]]
--[[ L["Icon side, spell name and timer sides, offsets."] = "Icon side, spell name and timer sides, offsets."--]] 
L["Icon Size"] = "아이콘 크기"
--[[Translation missing --]]
--[[ L["Icon size, how many, rows, borders, timers."] = "Icon size, how many, rows, borders, timers."--]] 
L["Icon size, scale & border"] = "아이콘 크기, 크기 비율 및 테두리"
L["Icon Spacing"] = "아이콘 간격"
L["Icon Style"] = "아이콘 스타일"
L["Icon Text Settings"] = "아이콘 텍스트 설정"
L["Icon Width"] = "아이콘 너비"
L["Icons"] = "아이콘"
L["Icons Alpha"] = "아이콘 불투명도"
L["Icons and squares you placed yourself. You already chose these, so tooltips add less here."] = "직접 배치한 아이콘과 사각형입니다. 이미 선택한 사항이기 때문에 여기선 약간의 툴팁 내용만 추가됩니다."
L["Icons Per Row"] = "가로 한줄 당 아이콘 수"
--[[Translation missing --]]
--[[ L["Identical on both frames."] = "Identical on both frames."--]] 
L["Identity & Roster"] = "구성원 정보 및 명단"
L["Identity gate: park/hide verdicts with reasons, latches, recovery"] = "식별 게이트: 사유, 래치, 복구에 따른 대기/숨김 상태 결정"
L["Ignore"] = "무시"
L["Ignore Full Health Fade"] = "만피 흐려짐 효과 무시"
L["Import"] = "가져오기"
L["Import All"] = "모두 가져오기"
L["Import All (%d)"] = "모두 가져오기 (%d)"
L["Import as Copy"] = "사본으로 가져오기"
L["Import Buffs Tab Defaults"] = "버프 탭 기본값 가져오기"
L["Import cancelled"] = "가져오기 취소됨"
L["Import Click Casting Profile"] = "클릭 시전 프로필 가져오기"
L["Import Current Text Settings"] = "현재 텍스트 설정 가져오기"
L["Import failed"] = "가져오기 실패"
L["Import failed. Please try again or check for errors."] = "가져오기에 실패했습니다. 다시 시도하거나 오류를 확인해 주세요."
L["Import failed: %s"] = "가져오기 실패: %s"
L["Import Filter"] = "필터 가져오기"
L["Import for"] = "가져올 대상:"
L["Import from Buffs Tab"] = "버프 탭에서 가져오기"
L["Import Profile"] = "프로필 가져오기"
L["Import Selected"] = "선택한 항목 가져오기"
L["Import Settings"] = "설정 가져오기"
L[ [=[Import settings into current profile?

]=] ] = [=[현재 프로필로 설정을 가져올까요?

]=]
L[ [=[Import settings into current profile?

]=] ] = [=[현재 프로필로 설정을 가져올까요?

]=]
L["Import String"] = "가져오기 문자열"
L["Import Wizard"] = "설정 마법사 가져오기"
L["Import WoW Macros"] = "WoW 매크로 가져오기"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "버프 탭 설정을 모든 오라의 기본값으로 가져옵니다. 호환 가능한 설정이 자동으로 적용됩니다."
L["Import/Export"] = "가져오기/내보내기"
--[[Translation missing --]]
--[[ L["Important"] = "Important"--]] 
L["Important Debuffs"] = "중요 디버프"
--[[Translation missing --]]
--[[ L["Important Glow"] = "Important Glow"--]] 
L["Important Spells"] = "중요 주문"
L["Important Spells Only"] = "중요 주문만"
L["Imported %d macro(s). "] = "매크로를 %d개 가져왔습니다. "
L["Imported Profile"] = "가져온 프로필"
L["Imported profile: %s"] = "가져온 프로필: %s"
L["Imported!"] = "가져오기 완료!"
--[[Translation missing --]]
--[[ L["IMPROVED"] = "IMPROVED"--]] 
L["Improvements"] = "개선 사항"
--[[Translation missing --]]
--[[ L["In a Group"] = "In a Group"--]] 
--[[Translation missing --]]
--[[ L["In a Pet Battle"] = "In a Pet Battle"--]] 
--[[Translation missing --]]
--[[ L["In a Vehicle"] = "In a Vehicle"--]] 
--[[Translation missing --]]
--[[ L["In an Instance"] = "In an Instance"--]] 
L["In Any Buff"] = "모든 버프에 포함"
--[[Translation missing --]]
--[[ L["In Combat"] = "In Combat"--]] 
L["In Combat Frame Fade"] = "전투 중 프레임 흐려짐 효과"
L["In Combat Only"] = "전투 중에만"
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "직접 모드에서는 활성화된 모든 큰 생존기와 외부 생존기가 유닛별로 표시됩니다. (하나만 나오는게 아님) 생존기 아이콘 페이지에서 최대 개수와 레이아웃을 조정하세요."
--[[Translation missing --]]
--[[ L["In Front of the Bars"] = "In Front of the Bars"--]] 
L["in Hybrid or Blizzard mode."] = "만 작동시킵니다."
L["In My Buffs"] = "내 버프에 포함"
L["In Range Text"] = "사거리 내 텍스트"
L["In Text mode the timer joins the status text and uses its font, colour and position."] = "텍스트 모드에서는 타이머가 상태 텍스트에 포함되어 동일한 글꼴, 색상, 위치를 사용합니다."
--[[Translation missing --]]
--[[ L["Include Portrait"] = "Include Portrait"--]] 
--[[Translation missing --]]
--[[ L["Include Realm Name"] = "Include Realm Name"--]] 
L["Incoming Heal"] = "받는 치유"
L["Incoming Heal From Me Only"] = "내 치유만"
L["Incompatible Bindings"] = "호환되지 않는 단축키"
--[[Translation missing --]]
--[[ L["Indexing settings..."] = "Indexing settings..."--]] 
L["Indicator Info"] = "표시기 정보"
L["Indicators"] = "표시기"
L["Indicators & Icons"] = "표시기 및 아이콘"
L["INFERRED TRACKING"] = "추론된 추적"
L["Info (All)"] = "정보 (전체)"
L["Inherit"] = "상속"
L["Inherit (Frame)"] = "상속 (프레임)"
L["Inherit (Global)"] = "상속 (전역)"
L["Inherited value: %s"] = "상속된 값: %s"
--[[Translation missing --]]
--[[ L["Initials"] = "Initials"--]] 
L["In-Range / OOR Text"] = "사거리 내 / 사거리 벗어남 텍스트"
L["Insanity"] = "광기"
L["Inset"] = "여백 삽입"
L["Inside (Bottom)"] = "내부 (아래)"
L["Inside (Top)"] = "내부 (위)"
--[[Translation missing --]]
--[[ L["Inside cards: %d per row"] = "Inside cards: %d per row"--]] 
L["Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."] = "던전, 공격대, 투기장, 전장에서는 전투 중 흐려짐 효과 설정을 항상 유지합니다 — 전투가 끝나도 흐려지지 않습니다."
--[[Translation missing --]]
--[[ L["Inside Left"] = "Inside Left"--]] 
--[[Translation missing --]]
--[[ L["Inside Right"] = "Inside Right"--]] 
L["Instanced / PvP"] = "인스턴스 / PvP"
L["Instanced/PvP"] = "인스턴스/PvP"
L["instead of Command for left click modifiers."] = "(왼쪽 클릭 조합 키에 Command 대신 사용)"
L["Integration"] = "통합"
L["Integration (advanced):"] = "통합 (고급):"
L["Integrations"] = "기능 통합"
--[[Translation missing --]]
--[[ L["Interface"] = "Interface"--]] 
L["Interrupt Settings"] = "차단 설정"
L["Interrupt Text"] = "차단 텍스트"
L["Interrupt Text Position"] = "차단 텍스트 위치"
--[[Translation missing --]]
--[[ L["Interrupted"] = "Interrupted"--]] 
--[[Translation missing --]]
--[[ L["Interrupted / Failed"] = "Interrupted / Failed"--]] 
L["Interrupted Flash Duration"] = "차단됐을 때 섬광 지속시간"
L["Interrupted Visual"] = "차단됐을 때 시각 효과"
L["Interrupted: %s"] = "차단: %s"
--[[Translation missing --]]
--[[ L["Interruptible"] = "Interruptible"--]] 
L["Interruptible Color"] = "차단 가능 색상"
L["Interruptible First"] = "차단 가능 주문 우선"
L["Invalid format (expected !DFC1! or DF01: header)"] = "올바르지 않은 형식입니다 (!DFC1! 또는 DF01: 헤더 필요)"
L["Invalid profile data"] = "유효하지 않은 프로필 데이터입니다"
L["is already bound to:"] = "이미 단축키로 지정됨:"
L["is secret-tracked"] = "|1이;가; 비밀 값 추적 대상입니다"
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
L["item"] = "항목"
L["Item already in list"] = "이미 목록에 있는 아이템입니다"
L["items"] = "항목"
L["Items"] = "아이템"
L["Join a raid group (2-5 players works best)"] = "공격대 그룹에 참가하세요 (2-5명이 최적)"
L["Join the DandersFrames Discord"] = "DandersFrames Discord 참여하기"
L["Just Reload"] = "재시작"
L["Justify H"] = "가로 정렬"
L["Justify V"] = "세로 정렬"
L["Keep Buffs"] = "버프 유지"
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border"] = "Keep Health Bar Inside Border"--]] 
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"] = "Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"--]] 
L["Keep important debuffs"] = "중요 디버프 유지"
L["Keep when offline/left"] = "오프라인/퇴장 시 유지"
L["Keep when offline/left Tooltip"] = "당신이 직접 추가(드래그, 역할 버튼이나 오프라인 플레이어 추가)한 플레이어는 항상 고정됩니다. 이 옵션은 역할 기준으로 자동 추가된 구성원에게만 자동으로 적용됩니다: 켜놓으면 오프라인이 되거나 그룹을 떠나도 세트에 남아있고 끄면 제거됩니다."
--[[Translation missing --]]
--[[ L["Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."] = "Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."--]] 
--[[Translation missing --]]
--[[ L["Keeps the link but shares nothing. Each frame keeps its current settings."] = "Keeps the link but shares nothing. Each frame keeps its current settings."--]] 
L["Keeps the resource bar exactly as long as the health bar, following the frame when it resizes. The matched size slider greys out while this is on; Thickness stays yours. Because the bar is pinned by its ends, the Anchor only takes effect along the other axis."] = "자원 바의 길이를 생명력 바와 동일하게 유지하며 프레임 크기가 변경될 때 함께 조절됩니다. 이 옵션이 켜져 있으면 크기 조정 슬라이더가 비활성화되며 두께는 설정값이 유지됩니다. 바의 양 끝이 고정되기 때문에 고정 지점은 다른 축 방향으로만 적용됩니다."
L["Keeps the resource bar the same width as the health bar it sits under, so it stays lined up when you resize the frame. The Width slider below greys out while this is on."] = "자원 바의 너비를 바로 위에 있는 생명력 바와 동일하게 유지해서 프레임 크기를 변경해도 구성이 유지됩니다. 이 옵션을 켜면 아래의 너비 슬라이더가 비활성화됩니다."
L["Keeps the wash inside the filled part of the health bar, so it shrinks as the unit takes damage instead of covering the empty section too."] = "워시 효과를 생명력 바의 채워진 영역 내부로만 유지해서 유닛이 피해를 받으면 깎인 빈 영역까지 덮지 않고 생명력에 맞춰 함께 줄어듭니다."
L["Key Already Bound"] = "이미 지정된 키"
L["Key Used Elsewhere"] = "다른 곳에서 사용 중인 키"
--[[Translation missing --]]
--[[ L["Kick Not Ready"] = "Kick Not Ready"--]] 
L["Label (optional)"] = "라벨 (선택 사항)"
L["Label Color"] = "라벨 색상"
L["Label Format"] = "라벨 형식"
L["Label Name"] = "라벨 이름"
L["Label Position"] = "라벨 위치"
L["Label:"] = "라벨:"
L["Language"] = "언어"
L["Last Party Frame"] = "마지막 파티 프레임"
L["Last Raid Frame"] = "마지막 공격대 프레임"
L["Last Unit"] = "마지막 유닛"
L["Later"] = "나중에"
--[[Translation missing --]]
--[[ L["Layer"] = "Layer"--]] 
--[[Translation missing --]]
--[[ L["Layer 2: Pattern"] = "Layer 2: Pattern"--]] 
--[[Translation missing --]]
--[[ L["Layer 3: Shading"] = "Layer 3: Shading"--]] 
L["Layout"] = "레이아웃"
L["Layout (Direct Mode)"] = "레이아웃 (직접 모드)"
L["Layout Direction"] = "레이아웃 방향"
L["Layout Group"] = "레이아웃 그룹"
L["Layout Groups"] = "레이아웃 그룹"
L["LAYOUT GROUPS"] = "레이아웃 그룹"
L["Layout Mode"] = "레이아웃 모드"
L["Layout Name"] = "레이아웃 이름"
L["Layout:"] = "레이아웃:"
--[[Translation missing --]]
--[[ L["Layout: %s"] = "Layout: %s"--]] 
L["Leader Icon"] = "공대/파티장 아이콘"
--[[Translation missing --]]
--[[ L["Leans the texture's stripes the other way."] = "Leans the texture's stripes the other way."--]] 
L["Left"] = "왼쪽"
L["Left Click"] = "왼쪽 버튼 클릭"
L["Left Edge"] = "왼쪽면"
L["Left of Health Bar"] = "생명력 바 왼쪽"
L["Left of Owner"] = "소환수 주인 왼쪽"
L["Left of Party"] = "파티 왼쪽"
L["Left of Raid"] = "공격대 왼쪽"
L["Left to Right"] = "왼쪽에서 오른쪽으로"
L["Left-click to add/edit binding"] = "왼쪽 클릭으로 단축키 추가/편집"
L["Left-click to select"] = "왼쪽 클릭으로 선택"
L["Left-Click:"] = "왼쪽 클릭"
L["Left-click: Bind"] = "왼쪽 클릭: 등록"
L["Let Masque Control Aura Borders"] = "Masque가 오라의 테두리를 제어하도록 허용"
L["Let me configure it myself"] = "내가 직접 설정"
L["Level"] = "레벨"
--[[Translation missing --]]
--[[ L["Level (Difficulty Color)"] = "Level (Difficulty Color)"--]] 
L["Limited Options"] = "제한적 옵션"
L["Line"] = "선"
L["Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."] = "이 등급 미만의 줄은 전혀 기록되지 않으므로, 등급을 높이면 긴 기록을 쉽게 읽을 수 있고 필요한 정보가 밀려나는 것을 방지할 수 있습니다. 다시 낮추면 그 시점부터의 기록에만 영향을 줍니다."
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
L["Link: %s"] = "연결: %s"
--[[Translation missing --]]
--[[ L["Linked by default"] = "Linked by default"--]] 
L["LINKED FILTERS"] = "연결된 필터"
--[[Translation missing --]]
--[[ L["Linked Frames"] = "Linked Frames"--]] 
--[[Translation missing --]]
--[[ L["Linked frames, back to just the default Player and Target link"] = "Linked frames, back to just the default Player and Target link"--]] 
L["Linked Settings"] = "연결된 설정"
--[[Translation missing --]]
--[[ L["Linked to %s — %s. Linked settings changed here also change %s."] = "Linked to %s — %s. Linked settings changed here also change %s."--]] 
--[[Translation missing --]]
--[[ L["linked with"] = "linked with"--]] 
L["List"] = "목록"
L["list debug commands (on/off toggles debug logging)"] = "디버그 명령어 목록 표시 (on/off로 디버그 로그 기록 전환)"
L["Live Log"] = "실시간 로그"
L["Live Testing"] = "실시간 테스트"
L["Loading..."] = "불러오는 중..."
L["LOADOUT ASSIGNMENTS"] = "특성 구성별 프로필 지정"
L["Loadout expects: %s"] = "이전 특성 구성: %s"
L["Lock"] = "잠금"
L["Lock Frames"] = "프레임 잠금"
L["Lock Position"] = "위치 고정"
--[[Translation missing --]]
--[[ L["Lock them so they can't be dragged by accident."] = "Lock them so they can't be dragged by accident."--]] 
L["lock/unlock party frames"] = "파티 프레임 잠금/해제"
L["lock/unlock raid frames"] = "공격대 프레임 잠금/해제"
L["Locked by Auto Layout"] = "자동 레이아웃에 의해 잠김"
L["Log entries: %d"] = "로그 항목: %d"
L["Log Viewer"] = "로그 뷰어"
L["Logged Categories"] = "기록된 카테고리"
--[[Translation missing --]]
--[[ L["Login Message"] = "Login Message"--]] 
L["Look"] = "외형"
L["Loop Interval (sec)"] = "루프 간격 (초)"
L["Low"] = "낮음"
L["Low Health (0%)"] = "낮은 생명력 (0%)"
L["Lua script errors and pcall failures"] = "Lua 스크립트 오류 및 pcall 실패"
L["Lunar Power"] = "천공의 힘"
L["Mac Limitation"] = "Mac 제한 사항"
L["Macro Options:"] = "매크로 옵션:"
L["Macro text exceeds 255 characters"] = "매크로 텍스트가 255자를 초과합니다"
L["Macro Text:"] = "매크로 텍스트:"
L["Macro: "] = "매크로:"
L["Macros"] = "매크로"
L["Maelstrom"] = "소용돌이"
L["Mage"] = "마법사"
L["Magic"] = "마법"
--[[Translation missing --]]
--[[ L["Magic debuffs, whoever can dispel them."] = "Magic debuffs, whoever can dispel them."--]] 
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "천상의 보호막, 얼음 방패, 나무 껍질과 같은 강력한 생존기입니다."
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "외부 클릭 시전 애드온을 위해 아이콘을 방지로 설정합니다. DF 기본 클릭 시전을 사용할 때는 설정할 필요가 없습니다."
--[[Translation missing --]]
--[[ L["Make Own Template"] = "Make Own Template"--]] 
L["Makes boss, role and priority debuffs stand out in the normal debuff row."] = "보스, 역할 전용, 최우선 디버프를 일반 디버프 줄에서 가장 먼저 나오게 만듭니다."
L["Makes this binding work everywhere, consuming the keybind."] = "이 단축키가 어디서나 작동하게 되지만 단축키를 독점합니다."
L["Mana"] = "마나"
L["Manage"] = "관리"
L["Manage Filters"] = "필터 관리"
--[[Translation missing --]]
--[[ L["Manage modules"] = "Manage modules"--]] 
L["Manage Profiles"] = "프로필 관리"
L["Marching Ants"] = "움직이는 점선"
L["Mark nicknames"] = "닉네임 표시"
L["Mark of the Wild (Druid)"] = "야생의 징표 (드루이드)"
L["Marker"] = "표식"
L["Marker Color"] = "표식 색상"
L["Marker Corner"] = "표식 모서리 위치"
L["Marker Offset X"] = "표식 위치 조정 X"
L["Marker Offset Y"] = "표식 위치 조정 Y"
L["Marker Size"] = "표식 크기"
L["Marker style"] = "표식 스타일"
L["Marker Symbol Color"] = "표식 기호 색상"
--[[Translation missing --]]
--[[ L["Markers"] = "Markers"--]] 
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[Masque 애드온이 설치되어 있지 않습니다.

Masque를 사용하면 버프/디버프 아이콘에 사용자 정의 텍스처를 적용할 수 있습니다. CurseForge에서 Masque를 설치하면 활성화됩니다.]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[Masque 애드온이 설치되어 있지 않습니다.

Masque를 사용하면 버프/디버프 아이콘에 사용자 정의 텍스처를 적용할 수 있습니다. CurseForge에서 Masque를 설치하면 활성화됩니다.]=]
L["Masque Integration"] = "Masque 통합"
L["Master"] = "주 음량"
L["Match"] = "일치"
L["Match ALL groups"] = "모든 그룹과 일치"
L["Match ANY group"] = "어떤 그룹과도 일치"
L["Match Frame Height"] = "프레임 높이에 맞춤"
L["Match Frame Width"] = "프레임 너비에 맞춤"
L["Match Health Bar Height"] = "생명력 바 높이에 맞춤"
L["Match Health Bar Width"] = "생명력 바 너비에 맞춤"
L["Match Health Bar Width/Height"] = "생명력 바 너비/높이에 맞춤"
L["Match Icon Size"] = "아이콘 크기에 맞춤"
L["Match Owner Height"] = "주인 프레임 높이에 맞춤"
L["Match Owner Width"] = "주인 프레임 너비에 맞춤"
L["Matched (not applied)"] = "일치함 (적용되지 않음)"
L["Material Icons Preview"] = "머티리얼 아이콘 미리보기"
L["Max Bars"] = "최대 바"
L["Max Buffs"] = "최대 버프 수"
L["Max Debuffs"] = "최대 디버프 수"
L["Max Health"] = "최대 생명력"
L["Max HP"] = "최대 생명력"
L["Max HP Reduction %"] = "전체 생명력 감소 %"
L["Max Icons"] = "최대 아이콘 수"
L["Max Length (0=off)"] = "최대 길이 (0=꺼짐)"
L["Max Log Entries"] = "최대 로그 항목 수"
L["Max Name Length"] = "최대 이름 길이"
L["Max Slots"] = "최대 슬롯 수"
--[[Translation missing --]]
--[[ L["Max Symbols"] = "Max Symbols"--]] 
L["Max Text Width"] = "최대 텍스트 너비"
L["Maximum saved colors reached (%d)"] = "최대 저장 색상 수에 도달했습니다 (%d)"
L["Medium"] = "중간"
L["Medium Health (50%)"] = "중간 생명력 (50%)"
L["Melee DPS"] = "근접 딜러"
L["Members"] = "구성원"
L["MEMBERS"] = "구성원"
L["Menu"] = "메뉴"
L["Middle"] = "가운데"
L["Middle Click"] = "가운데 클릭"
L["Min Stacks to Show"] = "표시할 최소 중첩 수"
L["Minimal"] = "최소형"
L["Minimap"] = "미니맵"
L["Minimum Log Level"] = "최소 로그 단계"
--[[Translation missing --]]
--[[ L["Minutes"] = "Minutes"--]] 
--[[Translation missing --]]
--[[ L["Mirror"] = "Mirror"--]] 
--[[Translation missing --]]
--[[ L["Mirror All"] = "Mirror All"--]] 
--[[Translation missing --]]
--[[ L["Mirrored"] = "Mirrored"--]] 
L["Missing Buff"] = "누락된 버프"
L["Missing Buff Alpha"] = "버프 누락 불투명도"
L["Missing Buffs"] = "버프 누락"
L["Missing Health"] = "잃은 생명력"
L["Missing Health Alpha"] = "잃은 생명력 불투명도"
L["Missing Health Color"] = "잃은 생명력 색상"
--[[Translation missing --]]
--[[ L["Missing Health Gradient"] = "Missing Health Gradient"--]] 
L["Missing Health Only"] = "잃은 생명력에만"
L["Missing Health Texture"] = "잃은 생명력 텍스처"
--[[Translation missing --]]
--[[ L["Missing textures"] = "Missing textures"--]] 
L["Missing Trigger"] = "누락 트리거"
L["Mod"] = "모드"
L["Mode"] = "모드"
L["Modified"] = "수정됨"
L["Modulate"] = "변조"
--[[Translation missing --]]
--[[ L["Modules"] = "Modules"--]] 
--[[Translation missing --]]
--[[ L["Modules page"] = "Modules page"--]] 
L["Monk"] = "수도사"
L["Monochrome"] = "모노크롬"
L["Monochrome Outline"] = "모노크롬 외곽선"
L["Monochrome Thick Outline"] = "모노크롬 두꺼운 외곽선"
L["Most Urgent"] = "긴급한 순"
--[[Translation missing --]]
--[[ L["Mounted"] = "Mounted"--]] 
L["Mouse 4"] = "마우스 버튼 4"
L["Mouse 5"] = "마우스 버튼 5"
L["Mouse 6"] = "마우스 버튼 6"
L["Mouse 7"] = "마우스 버튼 7"
L["Mouse 8"] = "마우스 버튼 8"
L["Mouseover"] = "마우스오버"
L["Mouseover → Target (Harmful)"] = "마우스오버 → 대상 (해로움)"
L["Mouseover → Target (Helpful)"] = "마우스오버 → 대상 (이로움)"
L["Mouseover → Target → Self (Helpful)"] = "마우스오버 → 대상 → 자신 (이로움)"
L["Mouseover Only (Helpful)"] = "마우스오버만 (이로움)"
--[[Translation missing --]]
--[[ L["Move this ring one step in."] = "Move this ring one step in."--]] 
--[[Translation missing --]]
--[[ L["Move this ring one step out."] = "Move this ring one step out."--]] 
L["Movement"] = "이동기"
L["Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."] = "테두리와는 별개로 효과를 가장자리 안쪽이나 바깥쪽으로 이동시킵니다. 바깥쪽으로 밀어내면 반짝임 효과가 프레임 밖으로 번지게 됩니다."
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "반짝임을 반대편으로 이동합니다. (최대 HP 쪽 말고 HP 없는 쪽으로)"
--[[Translation missing --]]
--[[ L["Moves the lower piece (the tail) left or right on its own."] = "Moves the lower piece (the tail) left or right on its own."--]] 
--[[Translation missing --]]
--[[ L["Moving frames needs it. Enable DandersMover in the AddOns list, then reload."] = "Moving frames needs it. Enable DandersMover in the AddOns list, then reload."--]] 
L["Multi Select"] = "다중 선택"
L["Multiple bindings on the same key may not work as expected. Save anyway?"] = "동일한 키에 여러 단축키를 지정하면 정상적으로 작동하지 않을 수 있습니다. 그래도 저장할까요?"
L["Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "여러 효과가 배경색을 변경합니다. 어느쪽이든 활성화된 버프가 표시됩니다. 여러 버프가 동시에 활성화된 경우 가장 우선순위가 높은게 맨 위에 그려지고 반투명 색상이 함께 혼합됩니다."
L["Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "여러 효과가 생명력 바 색상을 변경합니다. 어느쪽이든 활성화된 버프가 표시됩니다. 여러 버프가 동시에 활성화된 경우 가장 우선순위가 높은게 맨 위에 그려지고 반투명 색상이 함께 혼합됩니다."
--[[Translation missing --]]
--[[ L["Multiply (MOD)"] = "Multiply (MOD)"--]] 
L["Music"] = "배경음악"
L["My added"] = "내가 추가함"
L["My Auras First"] = "내 오라부터"
L["My Buffs"] = "내 버프"
L["My Group First"] = "내 파티 먼저"
L["My Heals"] = "나의 치유"
L["My Heals Color"] = "나의 치유 색상"
L["My Party Frame"] = "내 파티 프레임"
L["My Raid Frame"] = "내 공격대 프레임"
L["My Wizards"] = "내 설정 마법사"
L["Mythic"] = "신화"
L["Mythic has fixed range"] = "신화 난이도는 인원이 고정됩니다"
L["Name"] = "이름"
L["Name Alpha"] = "이름 불투명도"
L["Name already exists"] = "이미 있는 이름입니다"
L["Name Anchor"] = "이름 고정 지점"
L["Name Color"] = "이름 색상"
--[[Translation missing --]]
--[[ L["Name Format"] = "Name Format"--]] 
L["Name Precedence"] = "이름 우선순위"
L["Name precedence"] = "이름 우선순위"
L["Name Text"] = "이름 텍스트"
L["Name Text Alpha"] = "이름 텍스트 불투명도"
L["Name Text Color"] = "이름 텍스트 색상"
L["Name the duplicated filter:"] = "복제한 필터 이름:"
L["Name the duplicated preset:"] = "복제한 사전 설정 이름:"
L["Name the duplicated template:"] = "복제한 템플릿 이름:"
L["Name the new filter:"] = "새 필터 이름:"
L["Name the new preset:"] = "새 사전 설정 이름:"
L["Name the new template:"] = "새 템플릿 이름:"
L["Name X Offset"] = "이름 X 위치 조정"
L["Name Y Offset"] = "이름 Y 위치 조정"
L["Name:"] = "이름:"
L["Names on frames decided by"] = "프레임 이름 결정 애드온"
L["Need support? Join our Discord"] = "도움이 필요하신가요? 저희 Discord로 들어오세요"
--[[Translation missing --]]
--[[ L["Needs attention"] = "Needs attention"--]] 
L["Needs re-link"] = "재연결 필요"
L["Needs the current game build — these sound triggers aren't available on this client yet."] = "최신 게임 빌드가 필요합니다 — 이 효과음 트리거들은 이 클라이언트에서는 아직 지원되지 않습니다."
--[[Translation missing --]]
--[[ L["Neutral"] = "Neutral"--]] 
L["Never"] = "안함"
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
L["New"] = "신규"
L["New Binding"] = "새 단축키"
L["New Feature"] = "새로운 기능"
L["New Feature: Frame Border Overlay"] = "신기능: 프레임 테두리 오버레이"
L["New Features"] = "새로운 기능"
L["New Option"] = "새 옵션"
L["New Profile"] = "새 프로필"
L["New question"] = "새 질문"
L["Newest First"] = "최신순"
L["Next"] = "다음"
L["Next Part"] = "다음 파트"
L["Nickname"] = "닉네임"
L["Nickname Settings"] = "닉네임 설정"
L["Nicknames"] = "닉네임"
L["Nicknames are account-wide — shared across every character and profile, on both Party and Raid."] = "닉네임은 계정 공유입니다 — 파티와 공격대 프레임 둘 다 모든 캐릭터와 프로필에 공유됩니다."
L["No"] = "아니오"
L["No %s effects configured."] = "%s에 설정된 효과가 없습니다."
L["No action selected"] = "선택된 동작이 없습니다"
L["No auto-profile is currently active or being edited."] = "현재 활성화되어 있거나 편집 중인 자동 프로필이 없습니다."
L["No B.net friends found."] = "배틀넷 친구가 없습니다."
--[[Translation missing --]]
--[[ L["No bars"] = "No bars"--]] 
L["No bindings to clear."] = "삭제할 단축키가 없습니다."
L["No Boss Debuffs"] = "보스 디버프 없음"
L["no branch"] = "분기 없음"
--[[Translation missing --]]
--[[ L["No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."] = "No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."--]] 
L["No built-in wizards available yet. Check back after updates!"] = "아직 내장 설정 마법사를 사용할 수 없습니다. 업데이트 후 다시 확인하세요!"
L["No categories selected"] = "선택한 카테고리 없음"
L["No changelog available."] = "변경사항이 없습니다."
L["No characters found."] = "캐릭터가 없습니다."
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "아직 사용자 설정 마법사가 없습니다. ‘새 마법사’를 클릭하여 생성하세요!"
L["No data to export"] = "내보낼 데이터가 없습니다"
L["No default profile set"] = "기본 프로필 세트 없음"
L["No dispel overlay is displayed."] = "해제 오버레이가 표시되지 않습니다."
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Add one from a spell or a filter above.]=] ] = [=[No effects configured yet.
Add one from a spell or a filter above.]=]--]] 
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[설정된 효과가 없습니다.
'+ 표시기 추가'를 클릭해서 시작하세요.]=]
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[설정된 효과가 없습니다.
위에서 스타일을 선택해서 시작하세요.]=]
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[설정된 효과가 없습니다.
'+ 표시기 추가'를 클릭해서 시작하세요.]=]
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[설정된 효과가 없습니다.
위에서 스타일을 선택해서 시작하세요.]=]
L["No filters available"] = "사용 가능한 필터가 없습니다"
L["No filters linked yet"] = "연결된 필터가 없습니다"
--[[Translation missing --]]
--[[ L["No frames are linked. Use Link Two Frames to link two."] = "No frames are linked. Use Link Two Frames to link two."--]] 
L["No group members found."] = "그룹 구성원이 없습니다."
L["No groups yet. Click '+ Add Group' to create one."] = "그룹이 없습니다. 만들려면 '+ 그룹 추가'를 클릭하세요."
L["No item equipped"] = "착용한 아이템 없음"
L["No items yet"] = "항목이 없습니다"
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[생성된 레이아웃 그룹이 없습니다.
'+ 그룹 생성'을 클릭해서 시작하세요.]=]
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[생성된 레이아웃 그룹이 없습니다.
'+ 그룹 생성'을 클릭해서 시작하세요.]=]
L["No layout set. Using global settings."] = "설정된 레이아웃이 없습니다. 전역 설정을 사용합니다."
L["No loadout detected"] = "감지된 특성 구성 없음"
L["No macros match the current filter."] = "현재 필터와 일치하는 매크로가 없습니다."
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[매크로가 없습니다.
'+ 제작'을 클릭해서 만들거나 '가져오기'로 WoW에서 가져오세요.]=]
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[매크로가 없습니다.
'+ 제작'을 클릭해서 만들거나 '가져오기'로 WoW에서 가져오세요.]=]
L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "일치하는 텍스트 요소가 없습니다. 다른 필터를 적용하거나 '+ 텍스트 요소 추가'를 클릭하세요."
L["No members yet"] = "아직 그룹에 사람이 없습니다"
L["No nickname rules yet. Add one above."] = "닉네임 규칙이 없습니다. 위에서 하나 추가하세요."
L["No nicknames received yet."] = "수신된 닉네임이 없습니다."
L["No override matching \"%s\" on layout \"%s\"."] = "레이아웃 \"%s\"에서 \"%s\"|1과;와; 일치하는 설정 변경 사항이 없습니다."
--[[Translation missing --]]
--[[ L["No position settings"] = "No position settings"--]] 
L["No profile to export"] = "내보낼 프로필이 없습니다"
L["No recent colors yet"] = "최근 사용한 색상이 없습니다"
L["No results found"] = "검색 결과가 없습니다"
L["No saved colors yet"] = "저장된 색상이 없습니다"
L["No saved position to reset to."] = "초기화할 저장된 위치 정보가 없습니다."
L["No script to run."] = "실행할 스크립트가 없습니다."
L[ [=[No settings found.
Try different keywords.]=] ] = [=[설정을 찾을 수 없습니다.
다른 키워드로 검색해 보세요.]=]
L[ [=[No settings found.
Try different keywords.]=] ] = [=[설정을 찾을 수 없습니다.
다른 키워드로 검색해 보세요.]=]
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "선택한 효과음 파일이 없습니다. 드롭다운에서 효과음을 선택하거나 직접 경로를 입력하세요."
L["No spells available for this class"] = "이 직업에 사용 가능한 주문이 없음"
L["No text elements yet. Click '+ Add Text Element' to create one."] = "텍스트 요소가 없습니다. 만들려면 '+ 텍스트 요소 추가'를 클릭하세요."
L["No thanks"] = "아니요, 괜찮아요"
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[이 전문화에서 추적 가능한 주문을 찾을 수 없습니다.

위의 드롭다운에서 다른 전문화를 선택할 수 있습니다.]=]
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[이 전문화에서 추적 가능한 주문을 찾을 수 없습니다.

위의 드롭다운에서 다른 전문화를 선택할 수 있습니다.]=]
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "선택한 설정 마법사가 없습니다. 먼저 ‘내 마법사’ 탭으로 가서 마법사를 선택하거나 새로 만드세요."
L["Noisy category"] = "번잡한 카테고리"
L["None"] = "없음"
L["None (no clamping)"] = "없음 (고정 없음)"
L["None / Physical"] = "없음 / 물리"
L["None active (using global settings)"] = "활성 설정 없음 (전역 설정 사용)"
--[[Translation missing --]]
--[[ L["Non-Player"] = "Non-Player"--]] 
L["Non-Player Debuffs"] = "플레이어 이외 디버프"
L["Normal"] = "일반"
L["Normal (BLEND)"] = "일반 (BLEND)"
L["Normal Dispels"] = "일반 해제"
L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools도 DandersFrames 프레임에 닉네임을 표시할 수 있습니다. 어느 애드온이 이름을 표시할지 선택하세요."
L["Not available for Debuffs. Use Layout Groups instead."] = "디버프에는 사용할 수 없습니다. 대신 레이아웃 그룹을 사용하세요."
--[[Translation missing --]]
--[[ L["Not available on a Power Infusion Helper signal."] = "Not available on a Power Infusion Helper signal."--]] 
L["Not Available on Raid Frames"] = "공격대 프레임에서 사용 불가"
L["Not available while this effect has more than one condition group."] = "이 효과에 두개 이상의 조건 그룹이 있을 때는 사용할 수 없습니다."
L["Not Cancelable"] = "취소 불가"
--[[Translation missing --]]
--[[ L["Not everything is listed: a few controls and ordered lists are not tracked here."] = "Not everything is listed: a few controls and ordered lists are not tracked here."--]] 
--[[Translation missing --]]
--[[ L["Not for filters"] = "Not for filters"--]] 
L["Not in a raid group"] = "공격대 그룹에 없을 때"
L["not in database"] = "데이터베이스에 없음"
L["Not in use"] = "사용되지 않음"
--[[Translation missing --]]
--[[ L["Not Interruptible"] = "Not Interruptible"--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame has its own."] = "Not linked. Each frame has its own."--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame keeps its own setting."] = "Not linked. Each frame keeps its own setting."--]] 
--[[Translation missing --]]
--[[ L["Not needed"] = "Not needed"--]] 
L["Not Now"] = "지금은 안함"
--[[Translation missing --]]
--[[ L["Not reset: %s"] = "Not reset: %s"--]] 
L["Not Set"] = "설정 안됨"
L["Not used yet — pick it on a page that shows auras"] = "아직 사용되지 않음 — 오라 표시 페이지에서 선택하세요"
L["Note"] = "알림"
L["Note: Cmd + Left Click unavailable on Mac"] = "알림: Mac에선 Cmd + 왼쪽 클릭을 사용할 수 없습니다"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "알림: 글꼴 크기는 변경되지 않습니다. 각 요소의 페이지에서 크기를 조정하세요."
L["Note: Some imported spells may not work with your current class/spec"] = "알림: 가져온 일부 주문은 현재 직업/전문화에서 작동하지 않을 수 있습니다"
L["Nothing is displayed for dispellable debuffs."] = "해제 가능한 디버프가 아무것도 표시되지 않습니다."
L["Nothing ticked — this indicator will not show."] = "체크한 항목 없음 — 이 표시기는 표시되지 않습니다."
L["Notice"] = "알림"
L["Notifications"] = "알림"
L["Notify me when a newer version is available"] = "새 버전이 있을 때 알림"
L["Off"] = "꺼짐"
--[[Translation missing --]]
--[[ L["Off (Stretch)"] = "Off (Stretch)"--]] 
L["Off Mode"] = "끄기 모드"
--[[Translation missing --]]
--[[ L["Off: the helper watches everyone. Your list is kept for next time."] = "Off: the helper watches everyone. Your list is kept for next time."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper works wherever you are."] = "Off: the helper works wherever you are."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper's effects only appear while your Power Infusion is off cooldown."] = "Off: the helper's effects only appear while your Power Infusion is off cooldown."--]] 
--[[Translation missing --]]
--[[ L["Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."] = "Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."--]] 
L["Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."] = "꺼짐: 이 오라는 프레임의 단일 테두리를 공유합니다. 두 오라 모두 테두리 표시가 필요한 경우 우선순위가 더 높은 오라에 표시됩니다."
L["Offensive Cooldowns"] = "공격 쿨기"
L["Offline"] = "오프라인"
L["Offset X"] = "위치 조정 X"
L["Offset Y"] = "위치 조정 Y"
L["OK"] = "예"
L["Okay"] = "확인"
L["Oldest First"] = "오래된순"
--[[Translation missing --]]
--[[ L["On"] = "On"--]] 
--[[Translation missing --]]
--[[ L["On the Health Ring"] = "On the Health Ring"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar"] = "On Top of Health Bar"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."] = "On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."--]] 
L["On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."] = "켜짐: 모든 오라들이 각자 자신의 테두리를 그립니다. 서로 겹쳐서 가려지지 않도록 여백 삽입 값을 다르게 설정하세요."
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
L["Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."] = "모든 디버프 항목만 모든 디버프를 표시합니다: 세부 카테고리를 모두 조합해도 일부 디버프는 누락됩니다."
L["Only changed settings will be saved"] = "변경된 설정만 저장됩니다"
L["Only Dispellable Debuffs"] = "해제 가능 디버프만"
--[[Translation missing --]]
--[[ L["Only for position and direction."] = "Only for position and direction."--]] 
L["Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."] = "내가 탱커일 때만 위협 수준을 강조합니다. 힐러나 딜러일 때는 강조 효과가 완전히 꺼집니다."
--[[Translation missing --]]
--[[ L["Only in a Raid Group"] = "Only in a Raid Group"--]] 
L["Only My Buffs"] = "내가 시전한 버프만"
--[[Translation missing --]]
--[[ L["Only on My Frame"] = "Only on My Frame"--]] 
--[[Translation missing --]]
--[[ L["Only plays while the helper is showing."] = "Only plays while the helper is showing."--]] 
L["Only show buffs that you cast. Applies to all buff filters."] = "내가 시전한 버프만 표시합니다. 모든 버프 필터에 적용됩니다."
L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "전투 중인 적의 시전만 표시합니다. 근처의 비전투 몹들 시전은 필터링합니다."
L["Only show other players' casts of these buffs."] = "이들 중에서 다른 플레이어가 시전한 버프만 표시합니다."
L["Only show this effect for other players' casts of the buff."] = "다른 플레이어가 시전한 버프에만 이 효과를 표시합니다."
--[[Translation missing --]]
--[[ L["Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."] = "Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."--]] 
--[[Translation missing --]]
--[[ L["Only show this while the mouse is over the frame, fading in and out."] = "Only show this while the mouse is over the frame, fading in and out."--]] 
L["Only Show When Tanking"] = "탱커 전문화일때만 표시"
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[자동 레이아웃이 작동중엔 활성화된 레이아웃만
편집이 가능합니다.]=]
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[자동 레이아웃이 작동중엔 활성화된 레이아웃만
편집이 가능합니다.]=]
L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "시전자의 오라만 블랙리스트에 추가할 수 있습니다. 대상에게 걸린 오라는 블리자드의 제한으로 블랙리스트에 넣을 수 없습니다."
--[[Translation missing --]]
--[[ L["Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."] = "Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only the current profile, %s, is reset. Your other profiles are untouched."] = "Only the current profile, %s, is reset. Your other profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only used when the frames wrap into more than one row"] = "Only used when the frames wrap into more than one row"--]] 
--[[Translation missing --]]
--[[ L["Only watch these players"] = "Only watch these players"--]] 
L["OOC"] = "비전투"
L["OOR"] = "사거리 밖"
L["Opacity"] = "불투명도"
L["Opacity of every unit frame. Multiplies with the out-of-range and health fades."] = "전체 유닛 프레임의 투명도입니다. 사거리 벗어남 및 생명력 흐려짐 효과와 중첩됩니다."
--[[Translation missing --]]
--[[ L["Open"] = "Open"--]] 
L["Open Aura Blacklist"] = "오라 블랙리스트 열기"
L["Open Aura Designer"] = "오라 디자이너 열기"
L["Open Cast History"] = "시전 기록 열기"
L["Open Edit Mode"] = "편집 모드 열기"
L["Open edit mode to preview the Blizzard dispel overlay."] = "편집 모드를 열어서 블리자드 기본 해제 오버레이를 미리 확인하세요."
--[[Translation missing --]]
--[[ L["Open it in the Filter Designer."] = "Open it in the Filter Designer."--]] 
L["Open Menu"] = "메뉴 열기"
L["Open Personal Targeted Spells"] = "나를 향한 시전 알림 열기"
L["Open Settings"] = "설정 열기"
L["open settings"] = "설정 열기"
L["Open Settings Tab"] = "설정 탭 열기"
L["open the debug console page"] = "디버그 콘솔 페이지 열기"
L["Open the Profiles tab to manage profiles"] = "프로필 탭을 열어서 프로필 관리를 합니다"
L["Open this setting's own page and highlight it."] = "이 설정의 페이지를 열고 강조 표시합니다."
L["Open Unit Menu"] = "유닛 메뉴 열기"
L["Open World"] = "야외"
L["Opens it in the Filter Designer, where you can change which auras it holds."] = "필터 디자이너에서 이 항목을 열어서 포함할 오라 내역을 변경합니다."
L["Opens tab: %s"] = "탭 열기: %s"
L["Option (Alt)"] = "옵션 (대체용)"
L["Option A"] = "옵션 A"
L["Option B"] = "옵션 B"
L["Options"] = "옵션"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "옵션: [S] = 설정 연결 [->] = 분기 [x] = 삭제"
L["or "] = "또는"
L["OR"] = "또는"
L["Or enter Icon ID:"] = "또는 아이콘 ID 입력:"
L["Orange"] = "주황색"
L["Order & Limits"] = "순서 및 제한"
L["Order Applied"] = "걸린 순서"
L["Orientation"] = "방향"
L["Other"] = "기타"
L["Other (%d)"] = "기타 (%d)"
--[[Translation missing --]]
--[[ L["Other characters using this profile switch to Default at their next login."] = "Other characters using this profile switch to Default at their next login."--]] 
L["Other debuffs Blizzard flags for raid frames."] = "블리자드에서 공격대 프레임에 표시되는 것으로 지정한 기타 디버프입니다."
L["Other Frames"] = "다른 프레임"
L["Others' Heals"] = "다른 사람의 치유"
L["Others' Heals Color"] = "다른 사람의 치유 색상"
L["Others Only"] = "다른 사람만"
L["Out of Combat"] = "비전투"
L["Out of combat"] = "비전투"
L["Out of Combat Frame Fade"] = "비전투 프레임 흐려짐 효과"
L["Out of Combat Only"] = "비전투 시에만"
L["Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."] = "비전투 시에도 마우스를 올린 프레임은 전투 중 투명도가 적용되서 표시가 되고 상호작용도 가능합니다."
L["Out of Range"] = "사거리 벗어남"
--[[Translation missing --]]
--[[ L["Out of range and out of combat fading."] = "Out of range and out of combat fading."--]] 
L["Out of Range Text"] = "사거리 벗어남 텍스트"
--[[Translation missing --]]
--[[ L["Outer"] = "Outer"--]] 
--[[Translation missing --]]
--[[ L["Outer: the portrait's side, on the edge away from the frame."] = "Outer: the portrait's side, on the edge away from the frame."--]] 
L["Outline"] = "외곽선"
L["Outlines the whole frame"] = "프레임 전체에 외곽선 표시"
--[[Translation missing --]]
--[[ L["Overflow (%)"] = "Overflow (%)"--]] 
--[[Translation missing --]]
--[[ L["overlap"] = "overlap"--]] 
L["Overlapping rule"] = "규칙 겹침"
L["Overlaps with \"%s\""] = "\"%s\"|1과;와; 인원 범위 겹침"
L["Overlaps with \"%s\" (%d-%d)"] = "\"%s\"|1과;와; 인원 범위 겹침 (%d-%d)"
L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "%s 규칙과 겹칩니다. 같은 이름이 있을땐 목록에서 위에 있는 규칙이 우선됩니다."
L["Overlay (on health bar)"] = "오버레이 (생명력 바)"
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
L["Overlay Source"] = "오버레이 출처"
L["Overridden"] = "설정 변경됨"
L["Overridden by Auto Layout"] = "자동 레이아웃 설정이 적용됨"
L["Overridden in this layout"] = "이 레이아웃에서 설정 변경됨"
L["Override active"] = "설정 변경 활성화"
L["Override Border"] = "테두리 설정 변경"
L["Override Details"] = "설정 변경 내역"
L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "애드온 표시 언어만 따로 설정합니다. WoW 클라이언트의 언어를 자동으로 따릅니다. 번역 상태는 커뮤니티의 기여로 이루어지므로 완벽하지 않을 수 있습니다."
L["Overriding inherited value"] = "상속된 값 변경하기"
L["Owner's Class Color"] = "소환수 주인 직업 색상"
--[[Translation missing --]]
--[[ L["Padding"] = "Padding"--]] 
--[[Translation missing --]]
--[[ L["Page Tips"] = "Page Tips"--]] 
L["Pain"] = "고통"
L["Paladin"] = "성기사"
--[[Translation missing --]]
--[[ L["Paladin Blessing"] = "Paladin Blessing"--]] 
L["Pandemic"] = "팬데믹"
L["Pandemic Color"] = "팬데믹 구간 색상"
L["Parentheses  (name)"] = "괄호 (이름)"
--[[Translation missing --]]
--[[ L["Parse a string first."] = "Parse a string first."--]] 
L["Parse String"] = "문자열 분석"
--[[Translation missing --]]
--[[ L["Part"] = "Part"--]] 
L["Party"] = "파티"
L["PARTY"] = "파티"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[파티와 공격대의 %s 설정을 동기화합니다.
클릭하면 동기화를 중단합니다.]=]
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[파티와 공격대의 %s 설정을 동기화합니다.
클릭하면 동기화를 중단합니다.]=]
--[[Translation missing --]]
--[[ L["Party and raid frames: layout, bars, auras and indicators."] = "Party and raid frames: layout, bars, auras and indicators."--]] 
L["Party Frames"] = "파티 프레임"
L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = "현재 파티 프레임이 비활성화된 상태입니다. 여기서 변경한 설정은 일반 탭에서 파티를 다시 활성화하고 UI를 재시작한 후 적용됩니다."
L["Party frames are disabled. Enable them in General settings to use party test mode."] = "파티 프레임이 비활성화되었습니다. 파티 테스트 모드를 사용하려면 일반 설정에서 활성화하세요."
L[ [=[Party Frames
Drag to move]=] ] = [=[파티 프레임
드래그로 이동]=]
L["Party Pinned %d"] = "파티 고정 %d"
L["Party Position"] = "파티 위치"
L["Party Slot %d"] = "파티 슬롯 %d"
L["Party to Raid"] = "파티에서 공격대로"
L["Party: %s"] = "파티: %s"
L["Party-only feature"] = "파티 전용 기능"
L["Paste a filter string to import:"] = "가져올 필터 문자열을 붙여넣기 하세요:"
L["Paste a profile string to import:"] = "가져올 프로필 문자열을 붙여넣기 하세요:"
--[[Translation missing --]]
--[[ L["Paste a string first."] = "Paste a string first."--]] 
--[[Translation missing --]]
--[[ L["Paste any DandersFrames string: a profile, a click-cast profile or a filter."] = "Paste any DandersFrames string: a profile, a click-cast profile or a filter."--]] 
L["Paste string above, then Parse"] = "위에 문자열을 붙여넣고 분석을 하세요"
L["Paste the wizard export string below:"] = "아래에 설정 마법사 문자열을 붙여넣기:"
L["Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."] = "경로는 WoW 폴더 기준 상대 경로이며 반드시 Interface\\로 시작해야 합니다. 전체 경로를 붙여넣어도 작동합니다 — 'Interface' 앞의 경로는 전부 삭제되기 때문입니다. DF 아이콘을 사용하려면 비워두세요."
L["Pattern:"] = "방식:"
L["Pending Text"] = "수락 대기 텍스트"
L["Per-aura overrides"] = "오라에 적용된 별도의 설정"
L["Percent"] = "백분율"
L["Percentage"] = "백분율"
L["Performance"] = "성능"
L["Permanent Mover"] = "영구 무버"
L["Per-setting reset is not available for Aura Designer"] = "오라 디자이너에선 설정별로 초기화를 할 수 없습니다."
L["Persist (sec)"] = "유지 시간 (초)"
L["Persist (seconds)"] = "유지 시간 (초)"
L["Personal Targeted"] = "나를 향한 시전"
L["Personal Targeted Spells"] = "나를 향한 시전 알림"
L["Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"] = "나를 향한 시전 알림: 시전 감지, 대상 변경 및 시전이 취소된 이유 알림"
--[[Translation missing --]]
--[[ L["PET"] = "PET"--]] 
--[[Translation missing --]]
--[[ L["Pet"] = "Pet"--]] 
L["Pet Buffs"] = "소환수 버프"
L["Pet frame lifecycle and visibility"] = "소환수 프레임 생성 주기 및 표시 상태"
L["Pet Frame Settings"] = "소환수 프레임 설정"
L["Pet Frames"] = "소환수 프레임"
L["Pet frames are grouped together in a separate container."] = "소환수 프레임은 별도의 컨테이너에서 그룹으로 형성됩니다."
L["Pet frames are positioned relative to their owner's frame."] = "소환수 프레임은 주인 프레임을 기준으로 배치됩니다."
L["Pet Spacing"] = "소환수 프레임 간격 "
L["Phased"] = "다른 위상"
L["Phased Icon"] = "다른 위상 아이콘"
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
L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "이 레이아웃에 사용할 텍스트 디자이너 사전 설정을 아래에서 선택하세요. '상속 (전역)'은 전역 설정을 따릅니다."
L["Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "이 레이아웃에 사용할 텍스트 디자이너 템플릿을 아래에서 선택하세요. '상속 (전역)'은 전역 설정을 따릅니다."
L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "이 레이아웃에 사용할 오라 디자이너 사전 설정을 아래에서 선택하세요. '상속 (전역)'은 전역 설정을 따릅니다."
L["Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "이 레이아웃에 사용할 오라 디자이너 템플릿을 아래에서 선택하세요. '상속 (전역)'은 전역 설정을 따릅니다."
--[[Translation missing --]]
--[[ L["Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."] = "Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."--]] 
--[[Translation missing --]]
--[[ L["Pick two frames, then Link."] = "Pick two frames, then Link."--]] 
L["Picked setting: %s%s%s from tab %s%s%s"] = "선택한 설정: %s%s%s탭에서 %s%s%s"
--[[Translation missing --]]
--[[ L["Pill"] = "Pill"--]] 
--[[Translation missing --]]
--[[ L["Pin"] = "Pin"--]] 
--[[Translation missing --]]
--[[ L["Pin settings in popout"] = "Pin settings in popout"--]] 
L["Ping Icon"] = "핑 아이콘"
--[[Translation missing --]]
--[[ L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=]--]] 
L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[공격대에서 핑 아이콘 기능을 사용하려면 백그라운드에서 숨겨진 블리자드 공격대 프레임이 작동해야 합니다. 적용하려면 UI를 재시작해야 합니다.

재시작할까요?]=]
L["Pinned"] = "고정됨"
L["pinned"] = "고정됨"
L["Pinned %d"] = "%d개 고정됨"
L["Pinned Frames"] = "고정된 프레임"
L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "고정된 프레임은 파티/공격대 전용 기능입니다. 이 기능은 켜졌어도 투기장과 전장에선 숨겨집니다. 유닛이 끊임없이 업데이트되며 성능에 영향을 줄 수 있기 때문입니다. 파티와 공격대 고정 세트에 모두 적용됩니다."
L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "고정된 프레임은 파티나 공격대 프레임을 기반으로 합니다 — 아래에서 선택하세요. 변경한 설정은 고정된 프레임에서만 적용되며 옆의 초기화 버튼을 사용하면 변경된 설정을 상속받은 값으로 되돌릴 수 있습니다."
L["Pinned frames init, layout changes, boss handler, test mode"] = "고정된 프레임 초기화, 레이아웃 변경, 보스 핸들러, 테스트 모드"
L["Pinned Units"] = "고정된 유닛"
L["Pip Color"] = "버블 색상"
--[[Translation missing --]]
--[[ L["Pip Gap"] = "Pip Gap"--]] 
L["Pip Height"] = "버블 높이"
--[[Translation missing --]]
--[[ L["Pips"] = "Pips"--]] 
--[[Translation missing --]]
--[[ L["Pixel-Perfect"] = "Pixel-Perfect"--]] 
L["Pixel-Perfect Scaling"] = "픽셀 퍼펙트 크기 조정"
L["Place %s at %s"] = "%s|1을;를; %s에 배치"
L["Placed"] = "배치됨"
L["PLACED ON FRAME"] = "프레임에 배치됨"
L["Placed on the Frame"] = "프레임 상에 배치"
--[[Translation missing --]]
--[[ L["Placement"] = "Placement"--]] 
L["PLACEMENT"] = "배치"
L["Play Once"] = "한 번 재생"
L["Play when the buff is applied"] = "버프가 걸렸을 때 재생"
--[[Translation missing --]]
--[[ L["Player"] = "Player"--]] 
--[[Translation missing --]]
--[[ L["PLAYER"] = "PLAYER"--]] 
--[[Translation missing --]]
--[[ L["Player (in raid)"] = "Player (in raid)"--]] 
--[[Translation missing --]]
--[[ L["Player and Target show different icons (resting, combat, leader)."] = "Player and Target show different icons (resting, combat, leader)."--]] 
L["Player Dispellable"] = "플레이어가 해제 가능"
L["Player Frames"] = "플레이어 프레임"
L["Player Range"] = "인원 범위"
--[[Translation missing --]]
--[[ L["Player, target, target of target, focus, pet and boss frames."] = "Player, target, target of target, focus, pet and boss frames."--]] 
--[[Translation missing --]]
--[[ L["Players"] = "Players"--]] 
L["Players Grow From"] = "공대원 프레임 증가 방향"
L["Players Per Column"] = "세로 한줄 당 공대원 수"
L["Players Per Row"] = "가로 한줄 당 공대원 수"
L["Players stack horizontally, groups grow top-to-bottom."] = "플레이어는 가로로 쌓이고 파티는 위에서 아래로 늘어납니다."
L["Players stack vertically, groups grow left-to-right."] = "플레이어는 세로로 쌓이고 파티는 왼쪽에서 오른쪽으로 늘어납니다."
L["Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."] = "직접 추가한 플레이어(드래그, 역할 버튼 또는 오프라인 플레이어 추가로)는 항상 고정 상태입니다. 이 설정은 역할별로 자동 추가된 구성원에만 적용됩니다: 켜두면 오프라인이 되거나 그룹을 떠나도 유지되며 꺼두면 세트에서 제외됩니다."
L["Plays a sound. Nothing changes on the frame."] = "효과음을 재생합니다. 프레임에는 아무런 변화가 없습니다."
--[[Translation missing --]]
--[[ L["Plays your chosen sound when a group member's cooldown makes them worth infusing."] = "Plays your chosen sound when a group member's cooldown makes them worth infusing."--]] 
L["Please enter a macro name"] = "매크로 이름을 입력하세요"
L["Please enter a profile name."] = "프로필 이름을 입력하세요."
L["Please enter a spell name"] = "주문 이름을 입력하세요"
L["Please enter macro text"] = "매크로 텍스트를 입력하세요"
L["Please select an action!"] = "동작을 선택하세요!"
L["Please set a binding key first."] = "먼저 단축키를 설정하세요."
L["Poison"] = "독"
--[[Translation missing --]]
--[[ L["Poison debuffs, whoever can dispel them."] = "Poison debuffs, whoever can dispel them."--]] 
L["Popup and dialog config errors"] = "팝업 및 대화 상자 설정 오류"
--[[Translation missing --]]
--[[ L["Portrait"] = "Portrait"--]] 
--[[Translation missing --]]
--[[ L["Portrait Alpha"] = "Portrait Alpha"--]] 
--[[Translation missing --]]
--[[ L["Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."] = "Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."--]] 
L["Position"] = "위치"
L["Position & anchors"] = "위치와 고정 지점"
--[[Translation missing --]]
--[[ L["Position & Direction"] = "Position & Direction"--]] 
L["Position managed by: %s"] = "위치 관리자: %s"
--[[Translation missing --]]
--[[ L["position mirrored"] = "position mirrored"--]] 
--[[Translation missing --]]
--[[ L["position mirrored, size and style shared"] = "position mirrored, size and style shared"--]] 
L["Position Overridden"] = "위치 설정 변경됨"
L["Position reset."] = "위치가 초기화됨."
--[[Translation missing --]]
--[[ L["position shared"] = "position shared"--]] 
--[[Translation missing --]]
--[[ L["position, size and style shared"] = "position, size and style shared"--]] 
--[[Translation missing --]]
--[[ L["Positions mirror. %s keeps its own size and style."] = "Positions mirror. %s keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Potions"] = "Potions"--]] 
L["Power"] = "자원"
L["Power %"] = "자원 %"
L["Power Bar Alpha"] = "자원 바 불투명도"
L["Power Bar Color"] = "자원 바 색상"
L["Power Bar Height"] = "자원 바 높이"
L["Power Deficit"] = "자원 손실"
L["Power Externals"] = "외부 강화 버프"
--[[Translation missing --]]
--[[ L["Power Infusion"] = "Power Infusion"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion Helper"] = "Power Infusion Helper"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion, their cooldown, or one per cooldown they have up."] = "Power Infusion, their cooldown, or one per cooldown they have up."--]] 
L["Power Type"] = "자원 유형"
L["Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."] = "자원 유형은 각 자원에 게임에서 설정한 색상을 부여합니다 — 파란색은 마나, 노란색은 기력, 빨간색은 분노입니다. 직업은 유닛의 직업에 맞게 모든 바에 색을 입히며 사용자 지정은 모든 직업에 단일 고정 색상을 사용합니다."
L["Power Type String"] = "자원 유형 문자열"
L["Power Word: Fortitude (Priest)"] = "신의 권능: 인내 (사제)"
L["Pre-configure players before they join the group"] = "그룹에 없는 플레이어를 미리 설정합니다"
L["Prefix"] = "접두사"
L["Preset:"] = "사전 설정:"
--[[Translation missing --]]
--[[ L["Preset: %s"] = "Preset: %s"--]] 
--[[Translation missing --]]
--[[ L["Presets"] = "Presets"--]] 
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[키, 마우스 버튼 또는 스크롤 휠 입력
(조합 키 사용 가능)]=]
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[키, 마우스 버튼 또는 스크롤 휠 입력
(조합 키 사용 가능)]=]
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "Ctrl+A로 전체 선택 후 Ctrl+C로 복사"
L["Press Ctrl+C to copy, then Escape to close"] = "Ctrl+C로 복사 후 Esc로 닫기"
L["Press Ctrl+C to copy:"] = "Ctrl+C를 눌러 복사하세요:"
L["Press key/click/scroll..."] = "키/클릭/스크롤 입력..."
L["Preview"] = "미리보기"
--[[Translation missing --]]
--[[ L["Preview Frames"] = "Preview Frames"--]] 
L["Preview placeholder (visual mockup)"] = "미리보기 견본 (시각적 목업)"
L["Preview Scale"] = "미리보기 크기"
L["Preview Sound"] = "효과음 미리듣기"
L["Preview:"] = "미리보기:"
L["Priest"] = "사제"
L["Priority"] = "우선순위 높음"
L["Priority Debuffs"] = "최우선 디버프"
L["Priority:"] = "우선순위:"
L["Private Aura Dispel Overlay"] = "프라이빗 오라 해제 오버레이"
L["Private Aura Dispels"] = "프라이빗 오라 해제"
L["Private Aura Overlay Setup"] = "프라이빗 오라 오버레이 설정"
L["Proc"] = "스킬 발동"
L["Proc Start Flash"] = "발동 시작 반짝임"
--[[Translation missing --]]
--[[ L["Profile"] = "Profile"--]] 
L["Profile \"%s\" has no overrides."] = "프로필 \"%s\"에 변경된 설정이 없습니다."
L["Profile '%s' already exists."] = "프로필 '%s'|1은;는; 이미 있습니다."
L["Profile '%s' does not exist."] = "프로필 '%s'|1은;는; 존재하지 않습니다."
L["Profile Actions"] = "프로필 작업"
L["Profile imported successfully!"] = "프로필을 가져오는데 성공했습니다!"
L["Profile imported: %s"] = "프로필 가져옴: %s"
L["Profile load, save, switch, full refresh"] = "프로필 불러오기, 저장, 전환, 전체 새로고침"
L["Profile matched to loadout"] = "프로필이 특성 구성과 연결됩니다"
L["Profile Name"] = "프로필 이름"
L["Profile not found"] = "프로필이 없음"
--[[Translation missing --]]
--[[ L["Profile reset to defaults: %s"] = "Profile reset to defaults: %s"--]] 
L["Profile Settings"] = "프로필 설정"
L["Profile switch to '%s' queued (in combat)"] = "프로필을 '%s'|1으로;로; 전환하기 위해 대기 (전투 중)"
L["Profile:"] = "프로필:"
L["Profile: %s"] = "프로필: %s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[프로필: %s%s%s
%s호환 %d개%s %s비호환 %d개%s %s합계 %d%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[프로필: %s%s%s
%s호환 %d개%s %s비호환 %d개%s %s합계 %d%s]=]
L["Profiles"] = "프로필"
--[[Translation missing --]]
--[[ L["Profiles From Another Game Version"] = "Profiles From Another Game Version"--]] 
L["Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."] = "프로필에는 파티와 공격대 설정이 모두 포함됩니다. 상단에서 어떤 모드 탭이 선택되어 있든 내보내기와 가져오기는 항상 프로필 전체에 적용됩니다. 각 열의 '내보내기 대상'과 '가져오기 대상' 체크박스를 사용해서 포함시킬 모드의 설정을 선택하세요."
--[[Translation missing --]]
--[[ L["Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."] = "Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."--]] 
L["Pull Timer"] = "풀링 타이머"
L["Pull Timer Duration"] = "풀링 타이머 지속시간"
L["Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."] = "테두리를 가장자리에서 안쪽으로 밀어 넣거나(양수) 바깥쪽으로 밀어냅니다.(음수) 두께는 선의 굵기, 여백 삽입은 안쪽으로 들어간 거리, 위치 조정은 테두리 전체를 옆으로 이동시킵니다."
L["Pulsate"] = "활발함"
L["Pulsate Backing Frame"] = "배경 프레임에 활발함 효과"
L["Pulsate Border"] = "테두리에 맥박효과"
L["Pulse"] = "깜빡임 효과"
L["Pulse Animation"] = "깜빡임 애니메이션"
L["Pulse Overlay"] = "오버레이 깜빡임"
L["Pulses the highlight in and out instead of holding it steady."] = "강조 효과를 일정하게 유지하지 않고 깜빡이게 만듭니다."
--[[Translation missing --]]
--[[ L["Purgeable"] = "Purgeable"--]] 
L["Purple"] = "보라색"
L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "적이 공격하려는 파티원에게 아이콘을 표시해서 다가올 위험에 반응하게 만듭니다. 적의 대상을 직업, 역할, 종족, 성별로 파티원과 대조하는 방식으로 작동합니다."
--[[Translation missing --]]
--[[ L["PvP Icon"] = "PvP Icon"--]] 
--[[Translation missing --]]
--[[ L["Quarter"] = "Quarter"--]] 
L["Question"] = "질문"
L["Question:"] = "질문:"
L["Quick Bind"] = "빠른 등록"
L["Quick Bind Mode"] = "빠른 등록 모드"
L["Quick Macro"] = "빠른 매크로"
L["Quick Macro Builder"] = "빠른 매크로 제작기"
L["QUICK PRESETS"] = "빠른 사전 설정"
L["Quick Switch CC Profile"] = "빠른 클릭 시전 프로필 변경"
L["Quick Switch Profile"] = "빠른 프로필 변경"
L["Race"] = "종족"
L["Race / Level / Faction"] = "종족 / 레벨 / 진영"
L["Racial"] = "종족 특성"
L["Racials"] = "종족 특성"
L["Rage"] = "분노"
L["Raid"] = "공격대"
L["RAID"] = "공격대"
L["Raid Auto Layouts"] = "공격대 자동 레이아웃"
L["Raid Buffs"] = "공격대 버프"
L["Raid container position writes (jumping/stuck-position bug)"] = "공격대 컨테이너 위치 기록 (위치 튐/고정 버그)"
L["Raid Cooldowns"] = "공격대 쿨기"
L["Raid Debuffs"] = "공격대 디버프"
L["Raid Frames"] = "공격대 프레임"
L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "현재 공격대 프레임이 비활성화된 상태입니다. 여기서 변경한 설정은 일반 탭에서 파티를 다시 활성화하고 UI를 재시작한 후 적용됩니다."
L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "공격대 프레임이 비활성화되었습니다. 공격대 테스트 모드를 사용하려면 일반 설정에서 활성화하세요."
L["Raid frames centered."] = "공격대 프레임 중앙 배치됨."
L["Raid Group %d"] = "공격대 %d파티"
L["Raid Group %d (header)"] = "공격대 %d파티 (헤더)"
L["Raid Group Labels"] = "공격대 파티 라벨"
L["Raid In Combat"] = "공격대 전투"
L["Raid Layout Mode"] = "공격대 레이아웃 모드"
L["Raid Pinned %d"] = "공격대 고정 %d"
L["Raid Position"] = "공격대 위치"
L["Raid position reset."] = "공격대 위치 초기화됨."
L["Raid Role (MT/MA)"] = "공격대 역할 (멘탱/점사)"
L["Raid Role Icon (MT/MA)"] = "공격대 역할 아이콘 (멘탱/점사)"
L["Raid Slot %d"] = "공격대 슬롯 %d"
L["Raid Target Icon"] = "공격대 징표 아이콘"
L["Raid to Party"] = "공격대에서 파티로"
L["Raid/Party"] = "공격대/파티"
L["Raid: %s"] = "공격대: %s"
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[공격대: 파티 기반 레이아웃은 각 파티 단위로 정렬합니다.
일체형 그리드 레이아웃은 모든 공대원을 함께 정렬합니다.]=]
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[공격대: 파티 기반 레이아웃은 각 파티 단위로 정렬합니다.
일체형 그리드 레이아웃은 모든 공대원을 함께 정렬합니다.]=]
L["Raids"] = "공격대"
L["Raids, battlegrounds (1-40)"] = "공격대, 전장 (1-40)"
L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "납작한 형태의 프레임에서 오버레이가 텍스트에 가려지면 프레임 층이나 레벨을 올리세요."
L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "작은 크기의 아이콘에서 보스 디버프 아이콘이 프레임 뒤에 나타난다면 높음으로 올리세요."
--[[Translation missing --]]
--[[ L["Range"] = "Range"--]] 
L["Range Check Interval"] = "거리 확인 주기"
L["Range Check Spell"] = "거리 확인용 주문"
L["Range fading checks and cache decisions"] = "거리 투명도 검사 및 캐시 판정"
L["Ranged DPS"] = "원거리 딜러"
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
L["Ready Check"] = "전투 준비"
L["Ready Check Icon"] = "전투 준비 아이콘"
--[[Translation missing --]]
--[[ L["Ready to add"] = "Ready to add"--]] 
L["Ready to copy"] = "복사 준비됨"
L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "현재 기본 이름, 생명력, 상태 텍스트에서 요소 목록을 재구축합니다. 이 모드에선 기존 텍스트 디자이너 요소가 모두 교체됩니다."
L["Received Nicknames"] = "수신된 닉네임"
L["Received nicknames"] = "수신된 닉네임"
L["Received only"] = "수신된 것만"
L["Recent"] = "최근 사용"
L["Recolours the frame background"] = "프레임 배경색 변경"
L["Recolours the frame itself"] = "프레임 자체 색상 변경"
L["Recolours the health bar"] = "생명력 바 색상 변경"
L["Recolours the health numbers"] = "생명력 수치 색상 변경"
L["Recolours the player's name"] = "플레이어 이름 색상 변경"
L["Recommendation:"] = "권장사항:"
L["Recommended"] = "권장"
L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "권장: 모든 관련 디버프를 보려면 '모든 디버프'를 활성화하세요. 힐러에게 특히 필요합니다."
L["Recovered %d raid settings from interrupted auto layout editing session."] = "중단된 자동 레이아웃 편집 세션에서 %d개의 공격대 설정을 복구했습니다."
L["Red"] = "빨간색"
L["Red X"] = "빨간색 X 표시"
--[[Translation missing --]]
--[[ L["Redid: %s"] = "Redid: %s"--]] 
--[[Translation missing --]]
--[[ L["Redo"] = "Redo"--]] 
L["Reduced Max Health"] = "줄어든 전체 생명력"
L["Refresh"] = "새로고침"
L["Reload"] = "재시작"
L["Reload & Disable Blizzard Party"] = "재시작 및 블리자드 파티 프레임 비활성화"
L["Reload & Disable Blizzard Raid"] = "재시작 및 블리자드 공격대 프레임 비활성화"
L["Reload & Enable Blizzard Party"] = "재시작 및 블리자드 파티 프레임 활성화"
L["Reload & Enable Blizzard Raid"] = "재시작 및 블리자드 공격대 프레임 활성화"
L["Reload Later"] = "나중에 재시작"
L["Reload Now"] = "재시작"
L["Reload Required"] = "재시작 필요"
L["Reload separators and init confirmation"] = "구분자 재시작 및 초기화 확인"
--[[Translation missing --]]
--[[ L["Reload to finish turning on Unit Frames."] = "Reload to finish turning on Unit Frames."--]] 
L["Reload UI"] = "UI 재시작"
--[[Translation missing --]]
--[[ L["Remaining"] = "Remaining"--]] 
--[[Translation missing --]]
--[[ L["Remaining / Total"] = "Remaining / Total"--]] 
L["Remove"] = "제거"
L["Remove all bindings from the current profile."] = "현재 사용하는 프로필에 등록한 모든 단축키를 삭제합니다."
L["Remove Offline"] = "오프라인 삭제"
L["Remove Pinned Set"] = "고정 세트 제거"
--[[Translation missing --]]
--[[ L["Remove this bar."] = "Remove this bar."--]] 
L["Remove this condition group."] = "이 조건 그룹을 제거합니다."
L["Remove this pinned set? Its members and settings will be lost."] = "이 고정 세트를 제거할까요? 세트 내 구성원과 설정 내역이 사라집니다."
--[[Translation missing --]]
--[[ L["Remove this ring."] = "Remove this ring."--]] 
L["Remove this stop"] = "이 정지 지점 제거"
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "이 자동 레이아웃에서 모든 오라 디자이너 설정 변경 사항을 제거하고 전역 프로필과 일치하도록 복원합니다."
--[[Translation missing --]]
--[[ L["Removes this link. Both frames keep the settings they have now. Nothing is reset."] = "Removes this link. Both frames keep the settings they have now. Nothing is reset."--]] 
L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."] = "이 세트의 고정된 구성원을 주 파티/공격대 프레임에서 제거해서 고정 세트에서만 표시되도록 합니다. 비전투 시에 적용됩니다. 프레임 정렬 설정은 유지됩니다."
--[[Translation missing --]]
--[[ L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."--]] 
L["Removes your player frame from the DandersFrames party display."] = "DandersFrames 파티 프레임에서 내 프레임을 제거합니다."
L["Rename"] = "이름 변경"
--[[Translation missing --]]
--[[ L["Rename Current Profile"] = "Rename Current Profile"--]] 
L["Rename filter:"] = "필터 이름 변경:"
L["Rename preset:"] = "사전 설정 이름 변경:"
L["Rename Profile"] = "프로필 이름 변경"
L["Rename template:"] = "템플릿 이름 변경:"
--[[Translation missing --]]
--[[ L["Renamed profile '%s' to '%s'."] = "Renamed profile '%s' to '%s'."--]] 
L["Renamed profile: %s → %s"] = "프로필 이름 변경됨: %s → %s"
L["Rendering"] = "렌더링"
L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "어떤 크기에서도 선명한 모서리 표현을 위해 부호 거리 필드 방식으로 매끄럽게 텍스트를 렌더링합니다. 없음과 외곽선 스타일에만 적용됩니다. (모노크롬, 두꺼운 외곽선, 그림자는 제외)"
L["Replace"] = "대체"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "이 애드온의 블리자드 기본 색상 선택기를 DandersFrames 색상 선택기로 대체합니다."
L["Replace Buffs"] = "버프 교체"
L["Replace character names with custom nicknames on party and raid frames."] = "파티 및 공격대 프레임에서 캐릭터 이름을 사용자 지정 닉네임으로 대체합니다."
L["Request"] = "요청"
L["Res + Mass"] = "부활 + 대부"
L["Res + Mass + Combat"] = "부활 + 대부 + 전부"
L["Reset"] = "초기화"
L["Reset %d %s settings to defaults."] = "%d개 %s 설정을 기본값으로 초기화합니다."
L["Reset %s settings on %s mode to defaults. Other settings are not affected."] = "%2$s 모드의 %1$s 설정을 기본값으로 초기화합니다. 다른 설정은 영향을 받지 않습니다."
L["Reset %s settings to defaults. This cannot be undone."] = "%s 설정을 기본값으로 초기화합니다. 이 작업은 되돌릴 수 없습니다."
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=]--]] 
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[%s 설정을 기본값으로 초기화할까요?

%s

이 작업은 되돌릴 수 없습니다.]=]
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=]--]] 
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[%s 설정을 기본값으로 초기화할까요?

이 작업은 되돌릴 수 없습니다.]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[%1$s 설정을 기본값으로 초기화할까요?

현재 %3$s 모드의 %2$s 설정에만 영향을 줍니다. 이 작업은 되돌릴 수 없습니다.]=]
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[%s 설정을 기본값으로 초기화할까요?

%s

이 작업은 되돌릴 수 없습니다.]=]
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[%s 설정을 기본값으로 초기화할까요?

이 작업은 되돌릴 수 없습니다.]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[%1$s 설정을 기본값으로 초기화할까요?

현재 %3$s 모드의 %2$s 설정에만 영향을 줍니다. 이 작업은 되돌릴 수 없습니다.]=]
--[[Translation missing --]]
--[[ L["Reset %s?"] = "Reset %s?"--]] 
L["Reset All Aura Configs"] = "모든 오라 설정 초기화"
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[모든 오라 설정을 기본값으로 초기화할까요?

이 작업은 되돌릴 수 없습니다.]=]
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[모든 오라 설정을 기본값으로 초기화할까요?

이 작업은 되돌릴 수 없습니다.]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[이 자동 레이아웃의 모든 오라 디자이너 설정을 전역 프로필에 맞게 초기화 할까요?

이 작업은 되돌릴 수 없습니다.]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[이 자동 레이아웃의 모든 오라 디자이너 설정을 전역 프로필에 맞게 초기화 할까요?

이 작업은 되돌릴 수 없습니다.]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[모든 단축키를 기본값으로 초기화 할까요?

기본값 설정:
• 왼쪽 클릭 = 유닛 대상 지정
• 오른쪽 클릭 = 메뉴 열기

%s이 작업은 되돌릴 수 없습니다.%s]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[모든 단축키를 기본값으로 초기화 할까요?

기본값 설정:
• 왼쪽 클릭 = 유닛 대상 지정
• 오른쪽 클릭 = 메뉴 열기

%s이 작업은 되돌릴 수 없습니다.%s]=]
L["Reset All to Default"] = "모두 기본값으로 초기화"
L["Reset Aura Designer to Global"] = "오라 디자이너를 전역 설정으로 초기화"
L["Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."] = "단축키를 기본값(대상 선택 + 메뉴)으로 초기화했습니다. 사용자 지정 단축키 %d개가 제거되었습니다."
L["Reset Border to Inherited"] = "테두리를 상속된 값으로 초기화"
L["Reset Colors to Default"] = "색상을 기본값으로 초기화"
--[[Translation missing --]]
--[[ L[ [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=] ] = [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=]--]] 
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[현재 프로필을 기본값으로 초기화 할까요?
파티와 공격대 설정이 모두 초기화됩니다.]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[현재 프로필을 기본값으로 초기화 할까요?
파티와 공격대 설정이 모두 초기화됩니다.]=]
L["Reset Page"] = "페이지 초기화"
L["reset party + raid profiles to defaults"] = "파티 + 공격대 프로필을 기본값으로 초기화"
L["Reset Position"] = "위치 초기화"
L["Reset Position to Global"] = "위치를 전역 설정으로 초기화"
L["Reset Profile to Defaults"] = "프로필을 기본값으로 초기화"
L["reset settings window size/position"] = "설정 창 크기/위치 초기화"
L["Reset this setting to its global value."] = "이 설정을 전역 설정값으로 초기화합니다."
L["Reset to Default"] = "기본값으로 초기화"
L["Reset to Defaults"] = "기본값으로 초기화"
L["Reset to Global"] = "전역 설정으로 초기화"
L["Reset to Global Order"] = "전역 파티 순서로 초기화"
L["Reset to inherited value"] = "상속된 값으로 초기화"
L["Reset: %s"] = "초기화: %s"
--[[Translation missing --]]
--[[ L["Resolve"] = "Resolve"--]] 
L["Resource Bar"] = "자원 바"
L["Resource Bar Settings"] = "자원 바 설정"
L["Resource Colors"] = "자원 색상"
L["Rested Indicator"] = "휴식 중 표시기"
--[[Translation missing --]]
--[[ L["Resting Icon"] = "Resting Icon"--]] 
L["Restore this filter's spell list to its defaults. Other filters are not affected."] = "이 필터의 주문 목록을 기본값으로 복구합니다. 다른 필터는 영향을 받지 않습니다."
--[[Translation missing --]]
--[[ L["Result"] = "Result"--]] 
L["Result: %s"] = "결과: %s"
L["Resurrection"] = "부활"
L["Resurrection Icon"] = "부활 아이콘"
L["Resurrection Icon Tooltips"] = "부활 아이콘 툴팁"
L["Resurrection Incoming"] = "부활 받는 중"
L["Resurrection Pending"] = "부활 수락 대기"
L["Reverse Fill"] = "반대로 채우기"
L["Reverse Fill Direction"] = "반대로 채우기 방향"
L["Reverse Order"] = "역순"
L["Reverse Overlay Fill"] = "반대로 오버레이 채우기"
L["Reverse Position"] = "위치 반전"
L["Reverse the sort direction."] = "정렬 방향을 반대로 바꿉니다."
L["Right"] = "오른쪽"
L["Right Click"] = "오른쪽 클릭"
L["Right Edge"] = "오른쪽면"
L["Right Edge is not available in the Blizzard API."] = "오른쪽 모서리는 블리자드 API로는 사용할 수 없습니다."
L["Right of Health Bar"] = "생명력 바 오른쪽"
L["Right of Owner"] = "소환수 주인 오른쪽"
L["Right of Party"] = "파티 오른쪽"
L["Right of Raid"] = "공격대 오른쪽"
L["Right to Left"] = "오른쪽에서 왼쪽으로"
L["Right-click"] = "우클릭"
L["Right-click to delete"] = "우클릭으로 삭제"
L["Right-click to save"] = "우클릭으로 저장"
L["Right-Click:"] = "우클릭"
L["Right-click: Edit/View"] = "우클릭: 편집/보기"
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
L["Ripple"] = "잔물결"
L["Rogue"] = "도적"
L["Role"] = "역할"
L["Role Colors"] = "역할 색상"
L["Role Debuffs"] = "역할 전용 디버프"
L["Role Icon"] = "역할 아이콘"
L["Role icon show/hide decisions and combat transitions"] = "역할 아이콘 표시/숨김 판정 및 전투 상태 전환"
L["Role Priority"] = "역할 우선순위"
--[[Translation missing --]]
--[[ L["Roles"] = "Roles"--]] 
--[[Translation missing --]]
--[[ L["Rounded Box"] = "Rounded Box"--]] 
--[[Translation missing --]]
--[[ L["Rounded Corners"] = "Rounded Corners"--]] 
L["Row Spacing"] = "가로 줄 간격"
L["Rows"] = "가로 줄"
L["Rows Grow From"] = "가로 줄 증가 방향"
L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "규칙 #%d (%s)|1이;가; 목록에서 더 위에 있고 이미 이름들이 일치하므로 이 규칙은 절대 적용되지 않습니다. 이 규칙을 사용하려면 #%d보다 위로 올리세요."
L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "규칙은 위에서 아래로 검사합니다 — 이름과 처음 일치하는 규칙이 적용됩니다. 행을 드래그해서 우선순위를 변경하세요."
L["Run"] = "실행"
L["Run %s again to turn this off."] = "%s|1을;를; 다시 실행하면 이 기능을 끕니다."
L["Run Overlay Setup Wizard"] = "오버레이 설정 마법사 실행"
L["Run Script"] = "스크립트 실행"
L["Run Setup Wizard"] = "설정 마법사 실행"
L["Runic Power"] = "룬 마력"
L["Runtime"] = "런타임"
L["Runtime: %s"] = "런타임: %s"
L["s"] = "초"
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
L["Save"] = "저장"
L["Save & Close"] = "저장 및 닫기"
L["Save Anyway"] = "그래도 저장"
L["Save Changes"] = "변경 사항 저장"
L["Saved"] = "저장됨"
L["Saved Nicknames"] = "저장된 닉네임"
L["Saved nicknames"] = "저장된 닉네임"
L["Scale"] = "크기 비율"
--[[Translation missing --]]
--[[ L["Scale the settings window."] = "Scale the settings window."--]] 
L["Screen (Free)"] = "화면 (자유)"
L["Script executed successfully."] = "스크립트가 성공적으로 실행되었습니다."
L["Script Runner"] = "스크립트 실행기"
L["Scroll Down"] = "스크롤 아래로"
L["Scroll Up"] = "스크롤 위로"
--[[Translation missing --]]
--[[ L["Search every setting..."] = "Search every setting..."--]] 
L["Search fonts..."] = "글꼴 검색..."
L["Search Results"] = "검색 결과"
L["Search sounds..."] = "효과음 검색..."
L["Search spells..."] = "주문 검색..."
L["Search textures..."] = "텍스처 검색..."
L["Search unavailable during combat"] = "전투 중에는 검색할 수 없습니다"
L["Search..."] = "검색..."
--[[Translation missing --]]
--[[ L["Second frame"] = "Second frame"--]] 
L["Seconds"] = "초"
L["Secure header creation, attributes and re-anchoring"] = "보안 헤더 생성, 속성 및 위치 재설정"
L["Secure position handler trigger and snippet runs"] = "보안 위치 핸들러 트리거 및 스니펫 실행"
L["Secure sort handler, snippets and frame registration"] = "보안 정렬 핸들러, 스니펫 및 프레임 등록 작업"
L["See Also:"] = "관련 항목:"
L["Segment Reveal"] = "순차 등장"
--[[Translation missing --]]
--[[ L["Select"] = "Select"--]] 
L["Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."] = "이 바에서 숨길 디버프를 선택하세요. 게임에서 숨김을 허용하는 디버프만 해당됩니다."
L["Select a destination"] = "목적지 선택"
--[[Translation missing --]]
--[[ L["Select a filter"] = "Select a filter"--]] 
L["Select a spell"] = "주문 선택"
L["Select a step to edit"] = "편집할 단계 선택"
L["Select All Text"] = "모든 텍스트 선택"
L["Select any tab"] = "아무 탭이나 선택"
L["Select Class"] = "직업 선택"
L["Select indicator..."] = "표시기 선택..."
L["Select or create a wizard"] = "마법사 선택 또는 생성"
L["Select trigger for %s"] = "%s에 대한 트리거 선택"
L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."] = "거리 확인에 사용할 주문을 선택합니다. 자동으로 설정하면 해당 전문화의 기본 치유/아군 주문을 사용합니다."
L["Select..."] = "선택..."
L["Selected filters are combined — a buff matching any of them is shown."] = "선택한 필터들이 조합됩니다 — 이들 중에서 일치하는 버프가 표시됩니다."
L["Selected: %d"] = "선택함: %d"
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[이 옵션을 선택하면 다른 애드온이 비활성화되고
UI가 다시 시작됩니다.]=]
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[이 옵션을 선택하면 다른 애드온이 비활성화되고
UI가 다시 시작됩니다.]=]
L["Selection"] = "선택"
L["Selection Highlight"] = "선택 강조"
L["Selection Settings"] = "선택 설정"
--[[Translation missing --]]
--[[ L["Selection, hover, aggro and threat highlights."] = "Selection, hover, aggro and threat highlights."--]] 
L["Self"] = "자신"
L["Self Position"] = "내 위치"
L["Self-Target Color"] = "내 대상 색상"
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
L["Separate Combat Fade"] = "전투 흐려짐 효과 따로 설정"
L["Separate In-Combat Fade"] = "전투 중 흐려짐 효과 따로 설정"
L["Separate Melee & Ranged DPS"] = "근접과 원거리 딜러를 분리"
L["Separate Pet Group"] = "소환수 파티로 분리"
L["Separator"] = "구분자"
--[[Translation missing --]]
--[[ L["Set 3D Portrait to 3D Model to change this."] = "Set 3D Portrait to 3D Model to change this."--]] 
L["Set a font and outline style, then click Apply to update ALL text elements."] = "글꼴과 외곽선 스타일을 설정한 후 적용을 클릭하면 모든 텍스트 요소가 업데이트됩니다."
--[[Translation missing --]]
--[[ L["Set by the active auto layout"] = "Set by the active auto layout"--]] 
--[[Translation missing --]]
--[[ L["Set by this auto layout"] = "Set by this auto layout"--]] 
L["Set Focus"] = "주시 대상 설정"
--[[Translation missing --]]
--[[ L["Set for this pinned set"] = "Set for this pinned set"--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Bars to change this."] = "Set Frame Style to Bars to change this."--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Ring to change this."] = "Set Frame Style to Ring to change this."--]] 
L["Set per indicator. Can't blend colors — always steps."] = "표시기별로 설정합니다. 색상 혼합이 불가능 — 항상 단계별로 색이 입혀집니다."
L["Set the per-dispel-type colours on the %s."] = "%s에서 해제 유형별 색상을 설정합니다."
--[[Translation missing --]]
--[[ L["Set up its Triggers, then add effects the same way as any other pool."] = "Set up its Triggers, then add effects the same way as any other pool."--]] 
L["Set up separately for each specialization."] = "전문화마다 따로 배치합니다."
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[설정: %s
현재 값: %s

설정할 값을 입력하세요. 사용자를 위해 입력칸에 강조 표시가 됩니다.]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[설정: %s
현재 값: %s

'%s'|1을;를; 선택했을 때 어떤 일이 발생해야 하나요?]=]
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[설정: %s
현재 값: %s

설정할 값을 입력하세요. 사용자를 위해 입력칸에 강조 표시가 됩니다.]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[설정: %s
현재 값: %s

'%s'|1을;를; 선택했을 때 어떤 일이 발생해야 하나요?]=]
L["Settings"] = "설정"
L["Settings Font"] = "설정용 글꼴"
L["Settings Font Outline"] = "설정용 글꼴 외곽선"
L["Settings on this page apply globally — changes persist across both the Party and Raid sections."] = "이 페이지의 설정은 모든 영역에 적용됩니다 — 변경 사항이 파티와 공격대 구획 둘 다 유지됩니다."
L["Settings Panel Appearance"] = "설정 패널 외형"
L["Settings search: breadcrumb resolution and navigation failures"] = "설정 검색: 탐색 경로 분석 및 네비게이션 실패"
--[[Translation missing --]]
--[[ L["Settings that start out different on each frame."] = "Settings that start out different on each frame."--]] 
L["Settings to Apply"] = "적용할 설정"
L["Settings to include"] = "포함할 설정"
L["Settings window internals — slider drag paths, relayout"] = "설정 창 내부 요소 — 슬라이더 드래그 경로, 레이아웃 재배치"
L["Setup"] = "설정"
--[[Translation missing --]]
--[[ L["Setup wizard strings are no longer supported."] = "Setup wizard strings are no longer supported."--]] 
L["Setup Wizards"] = "설정 마법사"
L["Shadow"] = "그림자"
L["Shadow Color"] = "그림자 색상"
L["Shadow Colour"] = "그림자 색상"
L["Shadow offset and colour are controlled in General > Global Fonts."] = "그림자 위치 조정과 색상은 일반 > 전역 글꼴에서 조정됩니다."
L["Shadow offset and colour are set in %s."] = "그림자 위치 조정과 색상은 %s에서 설정합니다."
L["Shadow Offset X"] = "그림자 위치 조정 X"
L["Shadow Offset Y"] = "그림자 위치 조정 Y"
L["Shadow Settings"] = "그림자 설정"
L["Shadow settings are controlled in General > Global Fonts."] = "그림자 설정은 일반 > 전역 글꼴에서 합니다."
L["Shadow Size"] = "그림자 크기"
L["Shadow X Offset"] = "그림자 X 위치 조정"
L["Shadow Y Offset"] = "그림자 Y 위치 조정"
L["Shaman"] = "주술사"
L["Shape"] = "모양"
--[[Translation missing --]]
--[[ L["Shapes"] = "Shapes"--]] 
L["Share now"] = "공유하기"
L["Share via"] = "공유 방법"
L["Shared"] = "공유"
L["Shared across all your specializations."] = "모든 전문화에서 공유됩니다."
L["Shared Border"] = "공유 테두리"
L["Shared by all duration text."] = "모든 지속시간 텍스트가 공유합니다."
--[[Translation missing --]]
--[[ L["Shared UI kit"] = "Shared UI kit"--]] 
--[[Translation missing --]]
--[[ L["Shared, but flipped left to right, so the frames face each other."] = "Shared, but flipped left to right, so the frames face each other."--]] 
L["Sharing & Sync"] = "공유 및 동기화"
L["Shields & Heals"] = "보호막 및 치유량"
L["Shift+Left Click"] = "Shift+왼쪽 클릭"
L["Shift+Right Click"] = "Shift+오른쪽 클릭"
L["Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."] = "바를 줄여서 전체 길이에 맞추지 않고 프레임 테두리 안쪽에 넣습니다. 해제하면 바가 생명력 바와 동일한 길이를 유지하며 테두리가 바 끝부분과 겹치게 됩니다."
L["Shortest Remaining"] = "남은 시간 짧은 순"
L["Show"] = "표시"
--[[Translation missing --]]
--[[ L["SHOW"] = "SHOW"--]] 
L["Show a pulsing yellow glow around the frame."] = "프레임 주변에 깜빡이는 노란 반짝임 효과를 표시합니다."
--[[Translation missing --]]
--[[ L["Show a soft gold glow around the outside of the frame."] = "Show a soft gold glow around the outside of the frame."--]] 
L["Show All Roles Out of Combat"] = "비전투시 모든 역할 표시"
--[[Translation missing --]]
--[[ L["Show All Textures"] = "Show All Textures"--]] 
L["Show Arrow Prefix"] = "앞쪽 화살표 표시"
L["Show Arrow Suffix"] = "뒤쪽 화살표 표시"
L["Show as Text"] = "텍스트로 표시"
L["Show Auras"] = "오라 표시"
L["Show Background"] = "배경 표시"
L["Show Border"] = "테두리 표시"
L["Show Buffs"] = "버프 표시"
--[[Translation missing --]]
--[[ L["Show Caster Name"] = "Show Caster Name"--]] 
L["Show Cooldown Swipe"] = "쿨타임 애니메이션 표시"
L["Show Corner Marker"] = "모서리 표식 표시"
L["show DandersFrames users in your group"] = "그룹 내 DandersFrames 사용자 표시"
L["Show Debuffs"] = "디버프 표시"
L["Show Dispel Icon"] = "해제 아이콘 표시"
L["Show Dispel Symbol"] = "해제 기호 표시"
L["Show Dispel Text"] = "해제 텍스트 표시"
L["Show DPS"] = "딜러 표시"
L["Show Duration"] = "지속시간 표시"
L["Show Duration Numbers"] = "지속시간 텍스트 표시"
L["Show Duration Text"] = "지속시간 텍스트 표시"
--[[Translation missing --]]
--[[ L["Show Empower Stages"] = "Show Empower Stages"--]] 
L["Show every buff with no filtering."] = "필터 없이 모든 버프를 표시합니다."
L["Show every debuff with no filtering."] = "필터 없이 모든 디버프를 표시합니다."
--[[Translation missing --]]
--[[ L["Show every debuff. Tick Hide on a category to take it away."] = "Show every debuff. Tick Hide on a category to take it away."--]] 
L["Show Expiring Border"] = "만료 임박 테두리 표시"
L["Show Expiring Tint"] = "만료 임박 색상 덧칠"
L["Show for Roles"] = "표시할 역할"
L["Show Frame Border"] = "프레임 테두리 표시"
L["Show Gradient"] = "그라데이션 표시"
L["Show Group Label"] = "파티 라벨 표시"
L["Show Healer"] = "힐러 표시"
L["Show Heals From"] = "표시할 치유 출처"
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "자신 및 파티/공격대원 소환수의 생명력 바를 표시하며, 소환수는 주인 프레임에 고정됩니다. 소환수 프레임은 주인이 죽으면 사라집니다."
L["Show Health Percentage"] = "생명력 백분율 표시"
--[[Translation missing --]]
--[[ L["Show Hover State"] = "Show Hover State"--]] 
L["Show Icon"] = "아이콘 표시"
L["Show In Combat"] = "전투 중에 표시"
L["Show in content types:"] = "다음 콘텐츠 유형에서 표시:"
L["Show in Solo Mode"] = "솔로 모드에서 표시"
L["Show In-Combat Fade When Hovering"] = "마우스오버 시 전투 중 흐려짐 효과 적용"
L["Show Interrupted Visual"] = "차단됐을 때 시각 효과 표시"
--[[Translation missing --]]
--[[ L["Show Kick-Ready Mark"] = "Show Kick-Ready Mark"--]] 
L["Show Label"] = "라벨 표시"
--[[Translation missing --]]
--[[ L["Show Latency"] = "Show Latency"--]] 
L["Show LFG Eye for Cross-Instance"] = "다른 위상의 유닛에 눈알 아이콘 표시"
L["Show Main Assist"] = "점사 담당 표시"
L["Show Main Tank"] = "메인 탱커 표시"
L["Show me"] = "나에게 표시"
L["Show Minimap Button"] = "미니맵 버튼 표시"
L["Show Offscreen Nameplates"] = "화면 바깥 이름표 표시"
L["Show older releases"] = "이전 버전 보기"
L["Show On Current Health Only"] = "현재 생명력에만 표시"
--[[Translation missing --]]
--[[ L["Show on Hover"] = "Show on Hover"--]] 
L["Show on Hover Only"] = "마우스오버 할때만 표시"
L["Show only friendly boss units that can be healed"] = "치유 가능한 우호적 보스 유닛만 표시"
L["Show Out of Combat"] = "비전투 시에 표시"
L["Show Overheal"] = "초과 치유 표시"
L["Show Overlay For"] = "오버레이 표시:"
L["Show Overshield Glow"] = "큰 보호막에 반짝임 표시"
L["Show Party/Raid Side Menu"] = "파티/공격대 사이드 메뉴 표시"
L["Show Pets"] = "소환수 표시"
--[[Translation missing --]]
--[[ L["Show Placeholder Frames in Test Mode"] = "Show Placeholder Frames in Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Show Portrait"] = "Show Portrait"--]] 
L["Show Power Bar"] = "자원 바 표시"
L["Show rested indicators when in a rested area (inn, city)."] = "휴식 지역(여관, 도시)에 있을 때 휴식 중 표시기를 표시합니다."
L["Show Shadow"] = "그림자 표시"
--[[Translation missing --]]
--[[ L["Show Spark"] = "Show Spark"--]] 
L["Show Spell Name"] = "주문 이름 표시"
--[[Translation missing --]]
--[[ L["Show Spell Target"] = "Show Spell Target"--]] 
L["Show Stacks"] = "중첩 표시"
--[[Translation missing --]]
--[[ L["Show Tail"] = "Show Tail"--]] 
L["Show Tank"] = "탱커 표시"
L["Show Target Name"] = "대상 이름 표시"
L["Show Text"] = "텍스트 표시"
L["Show the animated ZZZ icon on the player frame."] = "공대원 프레임에 ZZZ 아이콘 애니메이션을 표시합니다."
L["Show the DF color picker when any addon opens a color picker."] = "어떤 애드온이든 색상 선택기를 열 때 DF 색상 선택기가 표시됩니다."
--[[Translation missing --]]
--[[ L["Show the dragon and the border on this classification."] = "Show the dragon and the border on this classification."--]] 
L["Show the login message"] = "로그인 메시지 표시"
--[[Translation missing --]]
--[[ L["Show the triggering cooldown's icon"] = "Show the triggering cooldown's icon"--]] 
L["Show Timer"] = "타이머 표시"
L["Show Untargeted Casts"] = "대상 없는 시전 표시"
--[[Translation missing --]]
--[[ L["Show When"] = "Show When"--]] 
L["Show When Missing"] = "없을 때 표시"
--[[Translation missing --]]
--[[ L["Show when Power Infusion is on Cooldown"] = "Show when Power Infusion is on Cooldown"--]] 
L["Show X Mark"] = "X 표시"
L["Show:"] = "표시:"
L["Showing %d of %d effects. Untick any you don't want this indicator to show."] = "효과 %d/%d개 표시 중. 이 표시기에서 표시하지 않을 항목은 체크 해제하세요."
--[[Translation missing --]]
--[[ L["Showing %s settings in the current profile. Click a row to jump to the setting."] = "Showing %s settings in the current profile. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."] = "Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Shown"] = "Shown"--]] 
L["Shows a bar on each icon that drains with the aura's remaining time."] = "각 아이콘에 오라의 남은 시간에 따라 줄어드는 바를 표시합니다."
L["Shows a bar when an enemy is casting a spell targeting a party/raid member."] = "적이 파티/공대원을 대상으로 주문을 시전할 때 바를 표시합니다."
L["Shows a border ring around the entire frame when a boss debuff is active."] = "보스 디버프에 걸리면 프레임을 둘러싼 테두리 링을 표시합니다."
L["Shows a colored border/glow when a dispellable debuff is present."] = "해제 가능한 디버프가 있을 때 색상 테두리/반짝임을 표시합니다."
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "흡수량이 제한 범위를 초과하면 생명력 바 끝부분에 반짝임을 표시합니다."
--[[Translation missing --]]
--[[ L["Shows a glow at the end of the health bar when the absorb is bigger than the missing health."] = "Shows a glow at the end of the health bar when the absorb is bigger than the missing health."--]] 
L["Shows a group member's ping on the frame of the unit they pinged."] = "그룹 구성원이 핑을 찍은 유닛의 프레임에 핑 아이콘을 표시합니다."
L["Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."] = "각 디버프에 해제 유형별로 약자를 표시합니다 — 마법은 Ma, 독은 Po 같은 식입니다. 사용 중인 언어의 게임 내 명칭을 따릅니다."
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "적이 파티/공격대원 중 대상을 잡고 주문을 시전할 때 아이콘을 표시합니다."
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "파티원이 생존기(고통 억제, 나무 껍질 등)를 켰을 때 아이콘을 표시합니다."
L["Shows crossed swords on a party/raid member who is in combat."] = "전투 중인 파티/공대원에게 겹쳐진 칼 아이콘을 표시합니다."
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "치유 감소 효과(괴저 중첩 같은)를 표시합니다."
L["Shows icon when party members are missing raid buffs."] = "파티원이 공격대 버프가 없으면 아이콘을 표시합니다."
L["Shows incoming targeted spells on YOU in the center of your screen."] = "화면 중앙에 당신을 대상으로 잡고 시전하는 주문을 표시합니다."
L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "전장 목표물(깃발, 구슬)을 운반하는 우호적 파티/공대원에게 표시됩니다. 전장에서만 활성화됩니다."
L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "블리자드 프레임 비활성화 시 핑 휠 및 파티 관리 메뉴를 표시합니다."
L["Shows the ping wheel & party management menu."] = "핑 휠 및 파티 관리 메뉴를 표시합니다."
--[[Translation missing --]]
--[[ L["Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."] = "Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."--]] 
--[[Translation missing --]]
--[[ L["Side"] = "Side"--]] 
--[[Translation missing --]]
--[[ L["Side Menu"] = "Side Menu"--]] 
L["Sides Axis"] = "양면 축"
L["Sides Only"] = "양면만"
--[[Translation missing --]]
--[[ L["Single Bar"] = "Single Bar"--]] 
L["Single Select"] = "단일 선택"
L["Size"] = "크기"
L["Size & Orientation"] = "크기 및 방향"
--[[Translation missing --]]
--[[ L["Size & Position"] = "Size & Position"--]] 
L["Size & Spacing"] = "크기 및 간격"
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
L["Size Step"] = "크기 비율 조정"
--[[Translation missing --]]
--[[ L["Size, colours and what it shows."] = "Size, colours and what it shows."--]] 
--[[Translation missing --]]
--[[ L["Size, style (3D, 2D, class), zoom, border."] = "Size, style (3D, 2D, class), zoom, border."--]] 
--[[Translation missing --]]
--[[ L["Sized as %s"] = "Sized as %s"--]] 
--[[Translation missing --]]
--[[ L["Sizes and positions are not copied from group frames."] = "Sizes and positions are not copied from group frames."--]] 
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."] = "소환수 프레임을 주인 프레임에 맞춥니다. 유닛 프레임 크기를 변경해도 두 프레임이 일렬로 유지됩니다. 이 옵션을 켜면 아래의 높이 슬라이더가 비활성화됩니다."
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."] = "소환수 프레임을 주인 프레임에 맞춰서 유닛 프레임 크기를 변경해도 두 프레임이 일렬로 유지됩니다. 이 옵션을 켜면 아래의 너비 슬라이더가 비활성화됩니다."
L["Skip for now"] = "지금 건너뛰기"
L["Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."] = "그룹 내 탱커의 강조 효과를 무시합니다 — 어그로를 갖고 있어야 하기 때문에 프레임을 강조하는게 정신없습니다. 탱커 외 역할에선 기존대로 표시합니다."
L["Skyfury (Shaman)"] = "하늘의 격노 (주술사)"
--[[Translation missing --]]
--[[ L["Skyriding"] = "Skyriding"--]] 
--[[Translation missing --]]
--[[ L["Slide In"] = "Slide In"--]] 
L["Smart Res:"] = "스마트 부활:"
L["Smart Resurrection"] = "스마트 부활"
L["Smooth"] = "부드럽게"
L["Smooth Bar Animation"] = "부드러운 바 애니메이션"
L["Snap to Grid"] = "그리드에 맞춤"
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "선명한 렌더링을 위해 크기와 테두리를 정확한 픽셀에 맞춥니다."
--[[Translation missing --]]
--[[ L["Soft Edge"] = "Soft Edge"--]] 
--[[Translation missing --]]
--[[ L["Softens the end of the fill."] = "Softens the end of the fill."--]] 
L["Solid"] = "단색"
L["Solid (BLEND)"] = "단색 (BLEND)"
L["Solid Border"] = "실선 테두리"
L["Solid Square"] = "단색 사각형"
--[[Translation missing --]]
--[[ L["Solo"] = "Solo"--]] 
L["Solo Mode"] = "솔로 모드"
L["Solo mode %s"] = "솔로 모드 %s"
L["Solo Mode: Show your player frame when not in a group."] = "솔로 모드: 그룹에 없을 때 내 프레임을 표시합니다."
--[[Translation missing --]]
--[[ L["Some bars in this ring overlap and draw over each other."] = "Some bars in this ring overlap and draw over each other."--]] 
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[일부 단축키가 내 직업이나 전문화에
없는 주문을 사용하고 있습니다.]=]
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[일부 단축키가 내 직업이나 전문화에
없는 주문을 사용하고 있습니다.]=]
--[[Translation missing --]]
--[[ L["Some changes only take effect after a reload."] = "Some changes only take effect after a reload."--]] 
--[[Translation missing --]]
--[[ L[ [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=] ] = [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=]--]] 
--[[Translation missing --]]
--[[ L["Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."] = "Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."--]] 
L["Sort by Class (within role)"] = "직업별 정렬 (역할 단위)"
L["Sort Order"] = "정렬 순서"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[파티원을 역할, 직업, 이름으로 정렬합니다.

정렬 순서: 자신의 위치 > 역할 > 직업 > 이름]=]
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[파티원을 역할, 직업, 이름으로 정렬합니다.

정렬 순서: 자신의 위치 > 역할 > 직업 > 이름]=]
L["Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."] = "다른 사람의 오라보다 내 오라를 먼저 정렬합니다. 기본값(이미 내 오라가 먼저 표시중) 및 걸린 순서(고정된 순서 유지) 에서는 사용할 수 없습니다."
L["Sorted with Group"] = "그룹 기준 정렬"
L["Sorting"] = "정렬"
L["Sound"] = "효과음"
L["Sound Alert"] = "소리 알림"
L["Sound Alerts"] = "소리 알림"
L["Sound alerts only work when you are in a group."] = "소리 알림은 그룹에 있을 때만 작동합니다."
L["Sound alerts play when anyone gains this buff, including your own casts."] = "내가 시전한 것을 포함 누군가 이 버프에 걸리면 알림 소리가 재생됩니다."
L["Sound Channel"] = "소리 채널"
L["Sound Effects"] = "효과음"
L["Sound file could not be played: %s"] = "효과음 파일을 재생할 수 없습니다: %s"
L["Source"] = "출처"
L["Source Mode"] = "출처 방식"
--[[Translation missing --]]
--[[ L["Space inside this ring, between it and the ring or portrait within."] = "Space inside this ring, between it and the ring or portrait within."--]] 
L["Spacing"] = "간격"
L["Spacing X"] = "X 간격"
L["Spacing Y"] = "Y 간격"
L["Spark"] = "불꽃 효과"
--[[Translation missing --]]
--[[ L["Spec & Character"] = "Spec & Character"--]] 
L["Spec Default"] = "전문화 기본값"
--[[Translation missing --]]
--[[ L["Spec Icon"] = "Spec Icon"--]] 
L["Spec:"] = "전문화:"
L["Specialization"] = "전문화"
L["Specialization data not available."] = "전문화 데이터를 사용할 수 없습니다."
L["Spell database may be outdated."] = "주문 데이터베이스가 구버전일 수 있습니다."
L["Spell database: %s (build %d)"] = "주문 데이터베이스: %s (빌드 %d)"
L["Spell Group"] = "주문 그룹"
L["Spell Icon"] = "주문 아이콘"
L["Spell ID"] = "주문 ID"
L["Spell IDs: %s"] = "Spell ID: %s"
L["Spell Name"] = "주문 이름"
L["Spell Name Position"] = "주문 이름 위치"
L["Spell:"] = "주문:"
L["Spells"] = "주문"
L["Spells flagged as important by Blizzard."] = "블리자드에서 중요한 것으로 지정한 주문입니다."
L["Spells you choose yourself"] = "직접 선택한 주문"
--[[Translation missing --]]
--[[ L["Spirit of Redemption Fading"] = "Spirit of Redemption Fading"--]] 
L["Split (Mine + Others)"] = "분할 (내것 + 다른 사람 것)"
L["Square"] = "사각형"
L["Square Color"] = "사각형 색상"
L["Stack Anchor"] = "중첩 고정 지점"
L["Stack Count"] = "중첩 표시"
L["Stack Font"] = "중첩 글꼴"
L["Stack Gained"] = "중첩 쌓임"
L["Stack Minimum"] = "최소 중첩 수"
L["Stack Offset X"] = "중첩 위치 조정 X"
L["Stack Offset Y"] = "중첩 위치 조정 Y"
L["Stack Outline"] = "중첩 외곽선"
L["Stack Scale"] = "중첩 크기 비율"
L["Stack Text"] = "중첩 텍스트"
L["Stack Text Color"] = "중첩 텍스트 색상"
L["Standalone"] = "독립형"
L["Standard"] = "기본"
L["Standard buff visibility is managed on the Buff Bar page."] = "기본 버프의 표시 설정은 버프 바 페이지에서 관리됩니다."
L["Standard Buffs"] = "기본 버프"
L["Standard Buffs are also visible on frames."] = "표준 버프도 프레임에 표시됩니다."
L["Star"] = "별"
L["START"] = "시작"
L["Start"] = "앞쪽"
L["Start (Left/Top)"] = "앞쪽 (왼쪽/위쪽)"
L["Start = Left/Top, End = Right/Bottom depending on direction."] = "방향에 따라 앞쪽 = 왼쪽/위쪽, 뒤쪽 = 오른쪽/아래쪽입니다."
L["Start Delay (sec)"] = "시작 지연 (초)"
L["Start of Group"] = "그룹 시작"
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[앞쪽: 그룹의 위쪽/왼쪽입니다.
중앙: 그룹 가운데입니다.
뒤쪽: 그룹의 아래쪽/오른쪽입니다.]=]
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[앞쪽: 그룹의 위쪽/왼쪽입니다.
중앙: 그룹 가운데입니다.
뒤쪽: 그룹의 아래쪽/오른쪽입니다.]=]
L["Starts at"] = "시작 지점"
L["Starts with"] = "첫 글자"
L["Starts with: matches any character whose name begins with this text."] = "첫 글자: 이름이 이 텍스트로 시작하는 모든 캐릭터와 일치합니다."
L["State Overrides"] = "상태 설정 변경"
L["Static"] = "고정"
L["Static (No Reorder)"] = "고정 (재정렬 없음)"
L["Status"] = "상태"
L["Status Icon Text Settings"] = "상태 아이콘 텍스트 설정"
L["Status Icons"] = "상태 아이콘"
L["Status Text"] = "상태 텍스트"
L["Status Text (Dead/Offline)"] = "상태 텍스트 (죽음/오프라인)"
L["Status Text Alpha"] = "상태 텍스트 불투명도"
L["Step %d of %d"] = "%d / %d단계"
L["Step 1: Click here with desired key combo"] = "1단계: 여기를 클릭 (조합 키 사용 가능)"
L["Step 2: Select Action"] = "2단계: 동작 선택"
L["Step 3: Combat Condition (optional)"] = "3단계: 전투 조건 (선택 사항)"
L["Step Editor"] = "단계 편집기"
L["Step ID"] = "단계 ID"
L["Steps"] = "단계"
L["steps"] = "단계"
--[[Translation missing --]]
--[[ L["Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."] = "Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."--]] 
L["Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."] = "여기서 추적중인 공격대 버프가 일반 버프 줄의 슬롯을 차지하지 않게 막고 누락된 버프 아이콘에서만 표시되게 합니다."
L["Style"] = "스타일"
L["Suffix"] = "접미사"
L["Summary"] = "요약"
L["Summary Step"] = "요약 단계"
L["Summon"] = "소환"
L["Summon Icon"] = "소환 아이콘"
L["Support / diagnostics"] = "지원 / 진단"
L["Support DandersFrames Development"] = "DandersFrames 개발 후원하기"
L["Support DandersFrames on Patreon"] = "Patreon에서 DandersFrames 후원하기"
L["Support with Patreon"] = "Patreon으로 후원하기"
L["Support with PayPal"] = "PayPal로 후원하기"
--[[Translation missing --]]
--[[ L["Switch this on under Triggers first — the helper is not watching it."] = "Switch this on under Triggers first — the helper is not watching it."--]] 
L["Switched to profile: %s"] = "프로필 변경: %s"
L["Switched to profile: %s (%s)"] = "프로필 전환됨: %s (%s)"
L["Switches to a second color while the buff is inside its refresh window — the moment when recasting wastes none of the remaining time. The game sets this window per spell, so there is no threshold to choose. Buffs you cannot refresh never have one."] = "버프가 재활성 구간 — 다시 시전해도 남은 시간을 보전해 주는 타이밍 — 에 들어서면 두 번째 색상으로 변경됩니다. 게임에서 주문별로 이 구간을 설정하므로 선택할 기준값도 없습니다. 재활성이 불가능한 버프는 이 옵션이 없습니다."
L["Symbiotic Relationship"] = "공생관계"
L["Symbol Opacity"] = "기호 불투명도"
L["Symbol Position"] = "기호 위치"
L["Symbol Size"] = "기호 크기"
L["Sync"] = "동기화"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[%s 설정을 동기화 할까요?

현재 %s 설정을 %s|1으로;로; 복사 후 동기화 상태를 유지합니다.]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[%s 설정을 동기화 할까요?

현재 %s 설정을 %s|1으로;로; 복사 후 동기화 상태를 유지합니다.]=]
L["Sync from WoW"] = "WoW에서 동기화"
L["Sync with %s"] = "%s|1과;와; 동기화"
L["Sync with Raid"] = "공격대와 동기화"
L["Sync: %s"] = "동기화: %s"
L["Synced with %s"] = "%s|1과;와; 동기화됨"
L["Synced: %s"] = "동기화됨: %s"
--[[Translation missing --]]
--[[ L["Tail Offset X"] = "Tail Offset X"--]] 
--[[Translation missing --]]
--[[ L["Take Class Power off the rings to change this."] = "Take Class Power off the rings to change this."--]] 
L["Tank"] = "탱커"
--[[Translation missing --]]
--[[ L["Tank Blessing"] = "Tank Blessing"--]] 
L["Tank Cooldowns"] = "탱커 쿨기"
L["Tank Icon Path"] = "탱커 아이콘 경로"
L["Tank Text"] = "탱커 텍스트"
L["Tanking (Red)"] = "탱킹 중 (빨간색)"
L["Tanking Text"] = "탱킹 텍스트"
L["Tanks"] = "탱커"
--[[Translation missing --]]
--[[ L["Tapped"] = "Tapped"--]] 
--[[Translation missing --]]
--[[ L["TARGET"] = "TARGET"--]] 
L["Target"] = "대상"
L["Target Marker Icon"] = "대상 징표 아이콘"
L["Target Name"] = "대상 이름"
L["Target Name Class Color"] = "대상 이름에 직업 색상"
L["Target Name Position"] = "대상 이름 위치"
--[[Translation missing --]]
--[[ L["Target of Target"] = "Target of Target"--]] 
--[[Translation missing --]]
--[[ L["Target of Target can only be Blizzard when Target is."] = "Target of Target can only be Blizzard when Target is."--]] 
L["Target on cast"] = "시전 시 대상 지정"
--[[Translation missing --]]
--[[ L["Target only exists when you have a target, so its rules usually differ."] = "Target only exists when you have a target, so its rules usually differ."--]] 
L["Target Order"] = "대상 순서"
L["Target Type:"] = "대상 유형:"
L["Target Unit"] = "대상 유닛"
L["Target unit when click-casting"] = "클릭 시전 시 유닛 대상 지정"
L["Targeted List"] = "주문 대상 목록"
L["Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"] = "주문 대상 목록 시전 감지 + 시전 취소 및 중단 사유, 차단 현황"
L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "주문 대상 목록은 파티 전용 기능입니다. 파티 모드로 전환해서 설정하세요."
L["Targeted Spell Alpha"] = "대상을 향한 주문 불투명도"
L["Targeted Spell Click-Through"] = "대상을 향한 주문 아이콘 클릭 방지"
L["Targeted Spells"] = "대상을 향한 주문"
L["Targeted Spells (on frames)"] = "대상을 향한 주문 (프레임 상)"
L["Targeted Spells can't tell %s apart (identical class/race/sex/role) — their casts won't show on frames."] = "대상을 향한 주문은 %s|1을;를; 구분할 수 없습니다 (동일한 직업/종족/성별/역할) — 해당 몹의 시전은 프레임에 표시되지 않습니다."
L["Targeted Spells guesses who an enemy is targeting from their class, role, race, and sex. Members who share all four can't be told apart and won't show an icon."] = "대상을 향한 주문은 직업, 역할, 종족, 성별로 적의 대상을 추측합니다. 네 가지가 모두 같은 파티원은 구분할 수 없어 아이콘이 표시되지 않습니다."
L["Targeted Spells is back"] = "대상을 향한 주문 기능이 돌아왔습니다"
L[ [=[Targeted Spells isn't available on raid frames — too many members share the same class, role, race, and sex to tell them apart.

Personal Targeted Spells still works for casts targeting you.]=] ] = [=[대상을 향한 주문은 공격대 프레임에선 사용할 수 없습니다 — 직업, 역할, 종족, 성별이 같은 공대원이 너무 많아 구분이 불가능합니다.

나를 향한 시전 알림은 나를 대상으로 한 시전에 여전히 작동합니다.]=]
--[[Translation missing --]]
--[[ L["Targeting"] = "Targeting"--]] 
L["Targeting Fallback:"] = "대상 지정 대체:"
L["Targeting: %s"] = "대상 지정: %s"
L["Template Name"] = "템플릿 이름"
L["Template:"] = "템플릿"
L["Templates"] = "템플릿"
L["Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."] = "템플릿은 파티, 공격대, 자동 레이아웃 및 고정된 프레임에서 사용할 수 있습니다."
L["Test"] = "테스트"
L["Test Count"] = "테스트 표시 수"
L["Test frames stay visible while frames are unlocked - they will hide when you lock."] = "테스트 프레임은 프레임 잠금이 해제된 상태일 땐 계속 표시됩니다 - 잠그면 숨겨집니다."
L["Test Mode"] = "테스트 모드"
L["Test mode disabled."] = "테스트 모드가 비활성화됨."
L["Test mode enabled."] = "테스트 모드가 활성화됨."
L["Test mode ended — entering combat."] = "테스트 모드 종료됨 - 전투에 돌입합니다."
--[[Translation missing --]]
--[[ L["Test mode is on"] = "Test mode is on"--]] 
L["Test Mode: %s"] = "테스트 모드: %s"
L["Text"] = "텍스트"
L["Text Alpha"] = "텍스트 불투명도"
L["Text Color"] = "텍스트 색상"
L["Text Colors:"] = "텍스트 색상:"
L["Text Designer"] = "텍스트 디자이너"
L["Text Designer is disabled"] = "텍스트 디자이너가 비활성화 됐습니다"
L["Text Designer Preset"] = "텍스트 디자이너 사전 설정"
L["Text Designer render and mirror state"] = "텍스트 디자이너 렌더링 및 미러링 상태"
L["Text Designer Template"] = "텍스트 디자이너 템플릿"
L["Text Elements"] = "텍스트 요소"
L["Text Font"] = "텍스트 글꼴"
L["Text Format"] = "텍스트 형식"
L["Text Group"] = "텍스트 그룹"
L["Text Groups"] = "텍스트 그룹"
L["Text Position"] = "텍스트 위치"
L["Text Scale"] = "텍스트 크기 비율"
L["Texts"] = "텍스트"
L["Texture"] = "텍스처"
L["Texture & Colors"] = "텍스처 및 색상"
L["Texture and atlas resolution, including missing-file fallback"] = "텍스처 및 아틀라스 해상도, 누락된 파일 대체 텍스처도 포함"
--[[Translation missing --]]
--[[ L["Texture Layers"] = "Texture Layers"--]] 
--[[Translation missing --]]
--[[ L["Texture, colour, overshield glow."] = "Texture, colour, overshield glow."--]] 
--[[Translation missing --]]
--[[ L["Texture, colour."] = "Texture, colour."--]] 
L["That binding already exists."] = "그 단축키 설정은 이미 있습니다."
--[[Translation missing --]]
--[[ L["That doesn't look like a DandersFrames string."] = "That doesn't look like a DandersFrames string."--]] 
L["That doesn't look like a filter string."] = "필터 문자열 형식이 아닌 것 같습니다."
--[[Translation missing --]]
--[[ L["That filter can't be exported."] = "That filter can't be exported."--]] 
L["That filter string is corrupt or incomplete."] = "그 필터 문자열은 손상되었거나 불완전합니다."
L["That filter string is too large."] = "그 필터 문자열은 너무 큽니다."
L["That's a click casting string. Import it from the Click Casting page instead."] = "클릭 시전 문자열입니다. 클릭 시전 페이지를 통해 가져오기 하세요."
L["That's a profile string. Import it from the Profiles page instead."] = "프로필 문자열입니다. 프로필 페이지를 통해 가져오기 하세요."
L["That's a setup wizard string, not a filter."] = "필터가 아닌 설정 마법사 문자열입니다."
L["The Aura Designer bar."] = "오라 디자이너 바입니다."
--[[Translation missing --]]
--[[ L["The Aura Designer template."] = "The Aura Designer template."--]] 
--[[Translation missing --]]
--[[ L["The bar runs the whole side while it matches the health bar"] = "The bar runs the whole side while it matches the health bar"--]] 
L["The binding will be saved, but it will not trigger in-game."] = "단축키는 저장되지만 게임 내에서는 작동하지 않습니다."
L["The Buff Bar picks its own filters, on its own page."] = "버프 바는 해당 페이지에서 전용 필터를 골라 사용합니다."
L["The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."] = "버프 바는 오라를 표시합니다. 오라 디자이너는 오라에 대응해서 프레임을 바꿉니다 — 생명력 바 색상 변경, 프레임에 테두리 씌우기, 모서리 아이콘 깜빡임, 소리를 재생합니다. 주문별 또는 필터별로 작동합니다."
--[[Translation missing --]]
--[[ L["The buff they actually used — one of them, if several are up at once."] = "The buff they actually used — one of them, if several are up at once."--]] 
--[[Translation missing --]]
--[[ L["The corner it starts from, growth direction, offsets."] = "The corner it starts from, growth direction, offsets."--]] 
--[[Translation missing --]]
--[[ L["The Default profile can't be renamed."] = "The Default profile can't be renamed."--]] 
L["The Defensive Icon picks its own filters, on its own page."] = "생존기 아이콘은 해당 페이지에서 전용 필터를 골라 사용합니다."
L["The expiry border and tint always step between colors."] = "만료 임박 테두리와 색 덧칠은 항상 단계별로 색상이 변경됩니다."
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = "첫 번째 이미지는 프레임에 활성화된 오버레이 테두리를 보여줍니다. 두 번째에는 표준 보스 디버프 아이콘만 표시하고 있습니다."
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[프레임 테두리 오버레이는 블리자드가 전적으로 렌더링하고 있어서 수정이 불가능하다는 시각적 특징이 있습니다:

%s주황색 테두리%s는 %s해제 불가능한%s 보스 디버프에 표시됩니다. 해제 가능한 디버프만 표준 색상 테두리가 표시됩니다.

프레임에 아이콘과 다른 위치에 %s중첩 텍스트%s가 나올 수 있습니다.

오버레이는 완벽한 솔루션이 아니며 몇몇 보스전에선 지저분해 보일 수 있습니다. 주의해서 사용하세요.]=]
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[프레임 테두리 오버레이는 블리자드가 전적으로 렌더링하고 있어서 수정이 불가능하다는 시각적 특징이 있습니다:

%s주황색 테두리%s는 %s해제 불가능한%s 보스 디버프에 표시됩니다. 해제 가능한 디버프만 표준 색상 테두리가 표시됩니다.

프레임에 아이콘과 다른 위치에 %s중첩 텍스트%s가 나올 수 있습니다.

오버레이는 완벽한 솔루션이 아니며 몇몇 보스전에선 지저분해 보일 수 있습니다. 주의해서 사용하세요.]=]
L["The frame position is overridden in this layout."] = "이 레이아웃에서는 프레임 위치 설정을 따로 사용합니다."
--[[Translation missing --]]
--[[ L["The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."] = "The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."--]] 
--[[Translation missing --]]
--[[ L["The innermost ring is at the top."] = "The innermost ring is at the top."--]] 
--[[Translation missing --]]
--[[ L["The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."] = "The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."--]] 
--[[Translation missing --]]
--[[ L["The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."] = "The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."--]] 
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[새 프로필이 활성화된 프레임 모드를 변경합니다. 적용하려면 UI를 재시작해야 합니다.

재시작할까요?]=]
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[새 프로필이 활성화된 프레임 모드를 변경합니다. 적용하려면 UI를 재시작해야 합니다.

재시작할까요?]=]
L["The one-line greeting printed to chat when you log in. Takes effect at your next login."] = "로그인할 때 대화창에 출력되는 한 줄 짜리 인사말입니다. 다음 로그인부터 적용됩니다."
--[[Translation missing --]]
--[[ L["The Party and Raid Aura Designer and Text Designer setups"] = "The Party and Raid Aura Designer and Text Designer setups"--]] 
--[[Translation missing --]]
--[[ L["The preview frames are still showing."] = "The preview frames are still showing."--]] 
--[[Translation missing --]]
--[[ L["The profiler hook is on"] = "The profiler hook is on"--]] 
--[[Translation missing --]]
--[[ L["The rings, and which side each bar sits on."] = "The rings, and which side each bar sits on."--]] 
L["The same frame changes, driven by a whole filter"] = "동일한 프레임 변경 효과이지만 필터 전체 단위로 작동합니다"
--[[Translation missing --]]
--[[ L["The same picture on everyone worth infusing."] = "The same picture on everyone worth infusing."--]] 
--[[Translation missing --]]
--[[ L["The setting is shared. Editing it on either frame changes both."] = "The setting is shared. Editing it on either frame changes both."--]] 
L["The shape each line of frames takes. Rows run left to right, Columns run top to bottom."] = "프레임의 각 줄 형태입니다. 가로 줄은 왼쪽에서 오른쪽으로, 세로 줄은 위에서 아래로 배열됩니다."
--[[Translation missing --]]
--[[ L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=]--]] 
L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = [=[각 공격대 파티의 형태입니다. 세로 줄은 5명의 플레이어를 아래로 쌓고 파티를 옆으로 배치하며, 가로 줄은 플레이어를 옆으로 나열하고 파티를 아래로 쌓습니다.

아래의 '줄바꿈 전 파티 수' 설정은 플레이어가 아닌 파티 개수가 기준입니다.]=]
L["The spell's own artwork"] = "주문의 아트웍"
L["The Targeted List is a party-only feature, so it does nothing in raid mode."] = "주문 대상 목록은 파티 전용 기능이므로 공격대 모드에서는 작동하지 않습니다."
--[[Translation missing --]]
--[[ L["The Text Designer template, fonts and colours."] = "The Text Designer template, fonts and colours."--]] 
--[[Translation missing --]]
--[[ L["The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"] = "The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"--]] 
--[[Translation missing --]]
--[[ L["Their cooldown"] = "Their cooldown"--]] 
L["Theme Color:"] = "테마 색상:"
L["These categories are Blizzard's and cannot be edited."] = "이 카테고리는 블리자드 기본 설정이며 편집할 수 없습니다."
L["These defaults apply to all text elements that haven't been individually customized."] = "이 기본값들은 개별적으로 설정되지 않은 모든 텍스트 요소에 적용됩니다."
L["These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."] = "이 효과들은 루프에 진입하기 전에 한 번 폭발 효과를 주고 시작합니다. 이 옵션을 켜면 폭발 효과를 건너뛰고 바로 루프로 들어갑니다."
--[[Translation missing --]]
--[[ L["These frames are anchored to another frame, so dragging opens DandersMover instead."] = "These frames are anchored to another frame, so dragging opens DandersMover instead."--]] 
--[[Translation missing --]]
--[[ L["These go back to their defaults:"] = "These go back to their defaults:"--]] 
L["These indicators trigger no matter who casts the buff."] = "이 표시기들은 시전자 상관없이 버프가 시전되면 작동합니다."
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "이 설정은 '그림자' 테두리 스타일 사용 시 적용됩니다. 보다 극적인 그림자 효과를 원한다면 위치 조정값을 더 크게 설정하세요."
--[[Translation missing --]]
--[[ L["These usually differ between the two frames. You can still link them."] = "These usually differ between the two frames. You can still link them."--]] 
--[[Translation missing --]]
--[[ L["They show alongside DandersFrames. Hiding them takes a UI reload."] = "They show alongside DandersFrames. Hiding them takes a UI reload."--]] 
L["Thick"] = "두꺼움"
L["Thick Outline"] = "두꺼운 외곽선"
L["Thickness"] = "두께"
--[[Translation missing --]]
--[[ L["Thickness, colour, glow."] = "Thickness, colour, glow."--]] 
L["Thin"] = "얇음"
L["This allows normal clicking on unit frames to select targets while traveling."] = "탈것을 탔을 때에도 유닛 프레임을 클릭해서 대상을 선택할 수 있습니다."
--[[Translation missing --]]
--[[ L["This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."] = "This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."--]] 
L["This aura's border always shows. Priority still applies to its other effects."] = "이 오라의 테두리는 항상 표시됩니다. 우선순위는 다른 효과와 동일하게 적용됩니다."
L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "업데이트 후엔 이 Battle.net 친구를 규칙에 맞출 수 없습니다. 이 규칙을 삭제하고 다시 추가하세요."
L["This built-in filter has been changed from its defaults."] = "이 내장 필터는 기본값에서 변경되었습니다."
--[[Translation missing --]]
--[[ L["This cannot be undone."] = "This cannot be undone."--]] 
L["This category can fill the log very quickly, burying the entries you are looking for."] = "이 카테고리는 로그가 매우 빠르게 쌓여 찾으려는 사항을 덮어버릴 수 있습니다."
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

Would you like to set up this feature now?]=] ] = [=[프라이빗 오라 보스 디버프에 걸리면 프레임을 둘러싸는 테두리를 추가하는 기능입니다.

중요 사항: 테두리는 해제 가능한 것을 포함 모든 보스 디버프에 표시됩니다. 해제 불가능한 디버프엔 실선 테두리가 표시됩니다.

테두리 외형은 블리자드가 제어하며 임의로 바꿀 수 없습니다 — 크기만 조정 가능합니다.

이 기능을 설정할까요?]=]
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[프라이빗 오라 보스 디버프에 걸리면 프레임을 둘러싸는 테두리를 추가하는 기능입니다.

중요 사항: 테두리는 해제 가능한 것을 포함 모든 보스 디버프에 표시됩니다. 해제 불가능한 디버프엔 실선 테두리가 표시됩니다.

테두리 외형은 블리자드가 제어하며 임의로 바꿀 수 없습니다 — 크기만 조정 가능합니다.

이 기능을 설정할까요?]=]
L["This filter is empty."] = "이 필터는 비어 있습니다."
L["This filter was exported by a newer version of DandersFrames."] = "이 필터는 더 최신 버전의 DandersFrames에서 내보내진 것입니다."
L["This game build does not support refresh-window highlights."] = "이 게임 빌드는 재활성 구간 강조 기능을 지원하지 않습니다."
--[[Translation missing --]]
--[[ L["This icon only. It can show less than the Triggers tab watches, never more."] = "This icon only. It can show less than the Triggers tab watches, never more."--]] 
L["This includes druid flight form, but not ground mounts."] = "드루이드 비행 형상은 포함되지만 지상 탈것은 제외됩니다."
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "블리자드가 선별한 목록입니다. 블리자드가 허용한 주문만 있어야 해서 추가 주문에 넣을 수 없습니다. 향후 더 많은 주문이 허용되면 이 목록에 추가될 것입니다."
L["This is a World of Warcraft client limitation, not an addon bug."] = "이것은 월드 오브 워크래프트 클라이언트의 제한 사항이며 애드온 버그가 아닙니다."
--[[Translation missing --]]
--[[ L["This layout changes the order. Use the reset button to go back to your global order."] = "This layout changes the order. Use the reset button to go back to your global order."--]] 
--[[Translation missing --]]
--[[ L["This layout moves the frames."] = "This layout moves the frames."--]] 
--[[Translation missing --]]
--[[ L["This layout: %s"] = "This layout: %s"--]] 
--[[Translation missing --]]
--[[ L["This list can't be built during combat."] = "This list can't be built during combat."--]] 
L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "DandersFrames 프레임의 이름 표시 방식만 변경합니다 - 나중에 닉네임 설정에서 변경할 수 있습니다."
L["this option"] = "이 옵션"
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "이 오버레이는 블리자드가 렌더링하며 커스터마이징이 제한적입니다. 위의 DandersFrames 오버레이와는 별개입니다."
L["This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."] = "이 페이지에서는 %s|1을;를; — 표시하고 싶은 버프의 목록 — 설계합니다. 내장된 필터를 변경하거나 나만의 필터를 제작해 보세요. 그 다음에 %s, %s 또는 %s에서 원하는 것을 선택하면 됩니다. %s|1은;는; 블리자드 기본 설정입니다 — 편집할 수 없으며, %s 페이지에서 고를 수 있습니다."
L["This page has an overridden setting."] = "이 페이지에는 변경된 설정이 포함되어 있습니다."
--[[Translation missing --]]
--[[ L["This page has settings the layout changes."] = "This page has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["This part has nothing to place, so only its size and style can be linked."] = "This part has nothing to place, so only its size and style can be linked."--]] 
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[이 프로필은 %s%s%s에 맞게 제작되었습니다.
일부 단축키가 %s%s%s|1과;와; 호환되지 않을 수 있습니다.]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[이 프로필은 %s%s%s에 맞게 제작되었습니다.
일부 단축키가 %s%s%s|1과;와; 호환되지 않을 수 있습니다.]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "이 설정은 전역 프로필 값과 다릅니다. 초기화 버튼을 클릭하여 되돌리세요."
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "이 설정은 활성 자동 레이아웃 프로필대로 설정 중입니다. 변경하려면 자동 레이아웃 탭에서 프로필을 편집하세요."
L["This spell has %d spell IDs. Click to choose which ones to track."] = "이 주문에는 %d개의 주문 ID가 있습니다. 클릭으로 추적할 주문을 선택하세요."
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "이 단계에선 자동으로 사용자의 모든 답변 내역이 표시됩니다. 이게 마지막 단계입니다."
L["This warning will not appear again after confirming."] = "확인을 누르면 이 경고는 다시는 표시되지 않습니다."
L["This will capture %s everywhere — even away from the frames — and replace its current action:"] = "프레임 바깥을 포함한 모든 곳의 %s|1을;를; 감지해서 현재 동작을 다음으로 대체합니다:"
L["This will clear all of your custom blacklist toggles."] = "모든 사용자 정의 블랙리스트 설정이 삭제됩니다."
--[[Translation missing --]]
--[[ L["Thorns (Druid)"] = "Thorns (Druid)"--]] 
--[[Translation missing --]]
--[[ L["Thorns on Tanks Only"] = "Thorns on Tanks Only"--]] 
--[[Translation missing --]]
--[[ L["Threat"] = "Threat"--]] 
L["Threat %"] = "위협 수준 %"
L["Threat & Range"] = "위협 수준 및 사거리"
L["Threat Colors"] = "위협 수준 색상"
L["Threat on Current Target"] = "현재 대상의 위협 수준"
L["Threshold Mode"] = "기준값 모드"
--[[Translation missing --]]
--[[ L["Threshold Unit"] = "Threshold Unit"--]] 
L["Tier Set Auras"] = "티어 세트 오라"
--[[Translation missing --]]
--[[ L["Tile"] = "Tile"--]] 
--[[Translation missing --]]
--[[ L["Tile Size"] = "Tile Size"--]] 
L["Time Remaining"] = "남은 시간순"
L["Timer"] = "타이머"
--[[Translation missing --]]
--[[ L["Timer Color"] = "Timer Color"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset X"] = "Timer Offset X"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset Y"] = "Timer Offset Y"--]] 
L["Timer Text"] = "타이머 텍스트"
L["Timing"] = "특정 시기"
L["Tint"] = "색 덧칠"
L["Tint Color"] = "덧칠색"
L["Tint Entire Bar"] = "바 전체에 색 덧칠"
L["Tint Opacity"] = "덧칠색 불투명도"
L["Tip"] = "팁"
L["Tip: Check 'Create New Profile' to import without affecting your current settings."] = "팁: 현재 설정에 영향을 주지 않고 가져오기를 하려면 '새 프로필 생성'을 확인해 보세요."
L["Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."] = "팁: 이 해상도에서 가장 선명하게 보려면 UI 크기 비율을 %.4f|1으로;로; 설정하세요 — /console UIScale %.4f 명령어를 입력하면 적용됩니다. (게임 내 슬라이더의 최솟값보다 낮을 수 있습니다)"
L["To blacklist specific auras, see the Aura Blacklist tab."] = "특정 오라를 블랙리스트에 추가하려면 오라 블랙리스트 탭을 확인하세요."
--[[Translation missing --]]
--[[ L["To change this, edit the layout in Auto Layouts."] = "To change this, edit the layout in Auto Layouts."--]] 
L[ [=[to customise
this profile's settings]=] ] = [=[이 프로필 설정을
맞춤 설정합니다]=]
L[ [=[to customise
this profile's settings]=] ] = [=[이 프로필 설정을
맞춤 설정합니다]=]
L["To fix the ElvUI compatibility issue:"] = "ElvUI와 호환성 문제 해결법:"
--[[Translation missing --]]
--[[ L["To keep a copy, export it first: %s > %s."] = "To keep a copy, export it first: %s > %s."--]] 
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "위치 변경: 프레임 잠금 해제 (/df unlock) 후 무버를 드래그하세요."
L["Toggle Solo Mode"] = "솔로 모드 켜기/끄기"
L["Toggle Test Mode"] = "테스트 모드 켜기/끄기"
L["toggle the test mode panel"] = "테스트 모드 패널 켜기/끄기"
--[[Translation missing --]]
--[[ L["toggle the unit frames test mode panel"] = "toggle the unit frames test mode panel"--]] 
L["Too many combinations (%d). Simplify the conditions."] = "조합이 너무 많습니다. (%d개) 조건을 줄이세요."
L["Too many to show here."] = "표시하기에 너무 많습니다."
L["Tooltips"] = "툴팁"
L["Top"] = "위쪽"
L["Top Center"] = "중앙 위쪽"
L["Top Edge"] = "윗면"
L["Top Left"] = "왼쪽 위"
L["Top Right"] = "오른쪽 위"
L["Top to Bottom"] = "위에서 아래로"
--[[Translation missing --]]
--[[ L["TOT"] = "TOT"--]] 
--[[Translation missing --]]
--[[ L["ToT"] = "ToT"--]] 
L["Total:"] = "합계:"
L["Tracing is in the debug console - enable the COLORPICKER category."] = "트레이싱 기능은 디버그 콘솔에 있습니다 - COLORPICKER 카테고리를 활성화하세요."
L["Track Highest Duration"] = "최장 지속시간 추적"
L["Track Lowest Duration"] = "최단 지속시간 추적"
L["Tracked IDs"] = "추적 중인 ID"
L["Tracking %d auras."] = "오라 %d개를 추적 중입니다."
L["Tracking every buff."] = "모든 버프를 추적 중입니다."
L["Trigger"] = "트리거"
L["Trigger Mode"] = "트리거 모드"
L["TRIGGERED BY"] = "발동 조건"
--[[Translation missing --]]
--[[ L["Triggers"] = "Triggers"--]] 
L["Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."] = "모든 면을 같은 크기만큼 깎아냅니다. 오라 디자이너 테두리 표시기를 프레임의 테두리 여백이 인식하지 못해 가려지는 현상을 방지하기 위해 사용합니다. 음수 값을 입력하면 바가 생명력 바 가장자리 밖으로 밀려납니다."
--[[Translation missing --]]
--[[ L["Trinkets"] = "Trinkets"--]] 
L["Trinkets & Items"] = "장신구 및 아이템"
L["Truncate Mode"] = "생략 모드"
L["Truncation"] = "생략"
--[[Translation missing --]]
--[[ L["Tube"] = "Tube"--]] 
L["Turn it on only while reproducing the bug it relates to."] = "관련된 버그 재현 작업 중에만 이 기능을 켜세요."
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
L["Turn on Others Only for an effect to ignore your own casts."] = "자신의 시전을 무시하고 효과를 적용하려면 다른 사람만 옵션을 활성화하세요."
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
L["Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."] = "레이아웃 및 정렬 중에 프레임당 많은 로그를 남기는 번잡한 카테고리를 제외한 모든 카테고리를 켭니다."
--[[Translation missing --]]
--[[ L["Two click-casting addons on the same frames fight over every click."] = "Two click-casting addons on the same frames fight over every click."--]] 
L["Type"] = "유형"
L["Type /dfarena again to disable"] = "비활성화는 /dfarena를 다시 입력"
L["Type:"] = "유형:"
L["UI Scale:"] = "UI 크기 비율:"
L["Unbind"] = "단축키 해제"
L["Uncategorised Buffs"] = "미분류 버프"
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "체크가 안된 카테고리는 로그에 기록되지 않습니다. 버그를 재현하기에 앞서 불필요한 카테고리를 비활성화하면 집중적으로 확인하는 데 도움이 됩니다."
L["under %d%%"] = "%d%% 미만"
--[[Translation missing --]]
--[[ L["Under %dm"] = "Under %dm"--]] 
--[[Translation missing --]]
--[[ L["Under %ds"] = "Under %ds"--]] 
L["under %ds"] = "%d초 미만"
--[[Translation missing --]]
--[[ L["Undid: %s"] = "Undid: %s"--]] 
--[[Translation missing --]]
--[[ L["Undo"] = "Undo"--]] 
L["Uninterruptible Color"] = "차단 불가 색상"
--[[Translation missing --]]
--[[ L["Unit Colors"] = "Unit Colors"--]] 
L["Unit Frame"] = "유닛 프레임"
L["Unit Frame Sorting"] = "유닛 프레임 정렬"
--[[Translation missing --]]
--[[ L["Unit Frames"] = "Unit Frames"--]] 
--[[Translation missing --]]
--[[ L["Unit Frames handles the Blizzard player frame."] = "Unit Frames handles the Blizzard player frame."--]] 
--[[Translation missing --]]
--[[ L["Unit Frames is not loaded."] = "Unit Frames is not loaded."--]] 
--[[Translation missing --]]
--[[ L["Unit Icons"] = "Unit Icons"--]] 
L["Unit Selection"] = "유닛 선택"
--[[Translation missing --]]
--[[ L["Unit State"] = "Unit State"--]] 
L["Units"] = "유닛"
L["Units + %"] = "유닛 + %"
L["Units at or above this health percent are faded."] = "다음의 생명력 백분율 이상의 유닛은 흐려집니다."
L["Units Per Column"] = "세로 한줄 당 유닛 수"
L["Units Per Row"] = "가로 한줄 당 유닛 수"
L["Unknown"] = "알 수 없음"
L["Unknown error"] = "알 수 없는 오류"
L["unknown error"] = "알 수 없는 오류"
L["unknown ID"] = "알 수 없는 ID"
L["Unknown Item"] = "알 수 없는 아이템"
L["Unknown Spell"] = "알 수 없는 주문"
--[[Translation missing --]]
--[[ L["Unlink"] = "Unlink"--]] 
--[[Translation missing --]]
--[[ L[ [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=] ] = [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=]--]] 
L["Unlock"] = "잠금 해제"
L["Unlock Frames"] = "프레임 잠금 해제"
L["Unlock this layout's frames to drag them. Changes save to this layout."] = "이 레이아웃의 프레임 잠금을 해제해서 드래그로 이동합니다. 변경 사항은 이 레이아웃에 저장됩니다."
L["Unlock to Move"] = "잠금 해제하면 이동"
L["Unnamed"] = "이름 없음"
L["Unsupported Game Version"] = "지원되지 않는 게임 버전"
--[[Translation missing --]]
--[[ L["Untick a class to stop watching its cooldowns."] = "Untick a class to stop watching its cooldowns."--]] 
--[[Translation missing --]]
--[[ L["Untick Always to choose conditions. Any ticked condition shows the frame."] = "Untick Always to choose conditions. Any ticked condition shows the frame."--]] 
L["Up"] = "위"
--[[Translation missing --]]
--[[ L["Update available"] = "Update available"--]] 
L["Updated %d macro(s)."] = "매크로가 %d개 업데이트되었습니다."
--[[Translation missing --]]
--[[ L["Updates"] = "Updates"--]] 
L["Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."] = "전투 중 및 신화+를 포함해서 즉시 업데이트됩니다. 추적 중인 버프 중 누락된 것의 아이콘을 표시됩니다."
L["Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"] = "사용법: /df clearoverride <key|prefix|all> (key 목록은 /df debug overrides 참고)"
L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "사용법: /df clearoverride <key|prefix|all> (key는 /df overrides 참고)"
L["Use "] = "사용"
L["Use"] = "사용"
L["USE"] = "사용"
L["Use %s"] = "%s 사용"
L["Use %s nicknames"] = "%s 닉네임 사용"
L["Use /df debug overrides for the full list — active layout, or Edit one to inspect it."] = "전체 목록은 /df debug overrides 사용 — 활성 레이아웃 또는 편집 기능으로 내역을 확인합니다."
L["Use /df overrides for full details in chat"] = "채팅창에 /df overrides를 입력하면 전체 설정 내역이 표시됩니다"
L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "전체 목록은 /df overrides 사용 — 활성 레이아웃 또는 편집 기능으로 내역을 확인합니다."
L["Use Class Color"] = "직업 색상 사용"
L["Use Current (%s)"] = "현재 값 사용 (%s)"
L["Use Current Value"] = "현재 값 사용"
L["Use Custom Colors"] = "사용자 정의 색상 사용"
L["Use Custom Pip Color"] = "사용자 정의 버블 색 사용"
L["Use DandersFrames"] = "DandersFrames 사용"
L["Use DF Color Picker"] = "DF 색상 선택기 사용"
L["Use DF Color Picker for All Addons"] = "모든 애드온에 DF 색상 선택기 사용"
L["Use Existing"] = "기존 항목 사용"
L["Use FrameSort Addon"] = "FrameSort 애드온 사용"
L["Use Group-Based Layout"] = "파티 기반 레이아웃 사용"
L["Use In-Combat Fade In Instances"] = "인스턴스에서 전투 중 흐려짐 효과 사용"
L["Use recommended defaults"] = "권장 기본값 사용"
L["Use Role Color"] = "역할 색상 사용"
L["Use Seconds Instead of Percent"] = "백분율 대신 초 사용"
L["Use the + button above to add your first element."] = "위의 + 버튼을 사용해서 첫 번째 요소를 추가하세요."
--[[Translation missing --]]
--[[ L["Use the reset button to go back to your global value."] = "Use the reset button to go back to your global value."--]] 
L["Used by: %s"] = "사용: %s"
L["Uses a single border per frame. Highest priority wins."] = "프레임 마다 단일 테두리를 사용합니다. 가장 높은 우선순위 1개만 표시됩니다."
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "시전 추적을 사용하여 WoW가 비밀 값으로 지정한 주문을 식별합니다. 자신의 시전만 추적합니다."
L["Uses party frame settings/position"] = "파티 프레임 설정/위치 사용"
L["Using highest duration trigger"] = "최장 지속시간 트리거 사용"
L["Using lowest duration trigger"] = "최단 지속시간 트리거 사용"
L["Using spec default"] = "전문화 기본값 사용 중"
L["Utility"] = "유틸리티"
L["v%s loaded. %s/df%s for settings, %s/df help%s for commands."] = "v%s 로드됨. 설정은 %s/df%s, 명령어는 %s/df help%s를 입력하세요."
L["v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."] = "v%s 로드됨. 설정은 %s/df%s, 창이 화면 밖에 있으면 %s/df resetgui%s를 입력하세요."
L["Valid range"] = "유효 범위"
L["Value:"] = "값:"
L["Vehicle"] = "차량"
L["Vehicle Icon"] = "차량 아이콘"
L["Vertical"] = "세로"
L["Vertical Spacing"] = "세로 간격"
L["View Imported Macro"] = "가져온 매크로 보기"
L["Visibility"] = "표시 설정"
L["Volume"] = "음량"
L["Waiting for this player to accept the resurrection."] = "이 플레이어의 부활 수락을 기다리고 있습니다."
L["Warlock"] = "흑마법사"
L["Warn About Untrackable Duplicates"] = "같은 정보로 인한 추적 불가 경고"
L["Warning"] = "경고"
L["Warning Ping"] = "경고 핑"
L["Warning Sign"] = "경고 표시"
L["WARNING: This will permanently overwrite settings in your '"] = "경고: 다음에 있는 설정이 영구적으로 덮어씌워집니다: '"
L["Warnings + Errors"] = "경고 + 오류"
L["Warrior"] = "전사"
L["Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."] = "자신의 직업이 제공하는 공격대 버프를 자동으로 찾아서 캐릭터를 변경하면 알맞게 전환됩니다. 이 옵션을 끄면 추적할 버프를 아래에서 직접 선택합니다."
L["Weight"] = "가중치"
--[[Translation missing --]]
--[[ L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=]--]] 
L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = [=[파티가 2개 이상의 가로 줄로 줄바꿈될 때의 동작을 설정합니다. 그룹 고정 지점을 중앙 위치로 설정해야 작동합니다.

기본값: 모든 파티가 함께 중앙에 정렬되므로 공격대가 채워짐에 따라 파티가 옆으로 이동합니다.

고정: 첫 번째 파티가 고정되고 나머지 파티가 그 옆에 표시됩니다.]=]
L["What should '%s' do with this setting?"] = "'%s'|1을;를; 선택하면 이 설정을 어떻게 할까요?"
--[[Translation missing --]]
--[[ L["What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."] = "What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."--]] 
L["What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."] = "툴팁이 고정될 위치를 결정합니다. 게임 기본값은 블리자드 기본 위치를 따릅니다. 커서는 마우스 위치를 따르고, 유닛 프레임은 마우스오버 중인 프레임에 고정됩니다."
L["What to Export"] = "내보낼 항목"
L["What to Import"] = "가져올 항목"
--[[Translation missing --]]
--[[ L["What's new in %s"] = "What's new in %s"--]] 
L["When \"%s\" selected:"] = "\"%s\" 선택 시:"
--[[Translation missing --]]
--[[ L["When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."] = "When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."--]] 
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "자동 감지를 껐을 경우 감시할 공격대 버프를 직접 선택하세요."
L["When disabled: Click spell to open Binding Editor."] = "비활성화 시: 주문을 클릭하면 단축키 편집기가 열립니다."
L["When enabled, a new profile will be automatically"] = "활성화하면 새 프로필이 자동으로 생성됩니다"
--[[Translation missing --]]
--[[ L["When enabled, a spark at the end of the health bar shows when incoming heals would overheal."] = "When enabled, a spark at the end of the health bar shows when incoming heals would overheal."--]] 
L["When enabled, all pips use a single custom color instead of the class-specific default."] = "활성화하면 모든 버블이 직업 기본값 대신 단일 사용자 정의 색상을 사용합니다."
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "활성화하면 비전투시 모든 역할 아이콘이 표시됩니다. 아래 필터는 전투 중에만 적용됩니다."
L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "활성화 시 프레임에서 클릭 시전하면 해당 유닛이 대상으로 지정됩니다. 단축키 편집기에서 개별 단축키마다 각자 설정할 수 있습니다."
L["When enabled, click-casting bindings will be"] = "활성화하면 클릭 시전을 사용합니다"
L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "활성화 시 비행 탈것 탑승중에는 클릭 시전 단축키가 일시적으로 비활성화됩니다."
L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "활성화 시 탈것 탑승 중이거나 드루이드 비행 형상일 때는 클릭 시전 단축키가 일시적으로 비활성화됩니다."
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "활성화하면 Masque가 오라 아이콘과 테두리에 스킨을 입힙니다. DF 테두리 설정은 비활성화됩니다."
L["When enabled, shows incoming heals even if they would overheal."] = "활성화하면 초과 치유일 때도 받는 치유로 표시합니다."
L["When enabled, the group you are in will always be displayed first."] = "활성화하면 내가 있는 파티가 항상 맨 앞에 표시됩니다."
L["When enabled: Click spell, press key to bind instantly."] = "활성화 시: 주문을 클릭하고 키를 누르면 즉시 등록됩니다."
--[[Translation missing --]]
--[[ L["When it shows."] = "When it shows."--]] 
--[[Translation missing --]]
--[[ L["When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."] = "When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."--]] 
L["when switching to this spec"] = "이 전문화로 변경시"
--[[Translation missing --]]
--[[ L["When the frame shows (combat, group, target)."] = "When the frame shows (combat, group, target)."--]] 
L["When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."] = "비전투 설정과 무관하게 전투 중 툴팁이 표시되는 때를 설정합니다. 안함으로 설정하면 전투 중에 어떤 키로도 툴팁이 표시되지 않습니다. 마우스를 올리고 키를 누르거나 떼면 즉시 툴팁이 나옵니다.."
L["When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."] = "비전투 시 툴팁이 표시되는 때를 설정합니다. 항상은 마우스오버 시 표시, 키 누를때 옵션은 해당 키를 누르고 있어야 합니다. 안함은 표시하지 않습니다."
L["When using any spell binding on a dead target,"] = "죽은 대상에게 주문 단축키 사용시,"
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "일치하는 콘텐츠에 들어가면 레이아웃의 설정이 전역 설정보다 우선 적용됩니다. 일치하는 레이아웃이 없으면 전역 설정을 그대로 사용합니다."
--[[Translation missing --]]
--[[ L["Where incoming heals sit on the bar."] = "Where incoming heals sit on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where it sits, offsets."] = "Where it sits, offsets."--]] 
--[[Translation missing --]]
--[[ L["Where its text and markers sit, left and right offsets."] = "Where its text and markers sit, left and right offsets."--]] 
--[[Translation missing --]]
--[[ L["Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."] = "Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."--]] 
L["Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."] = "테두리 색상의 출처를 결정합니다. 고정은 아래의 색상을 사용합니다. 직업 및 역할은 유닛의 정보를 읽어와서 이름을 보지 않고도 테두리 만으로 대상이 누군지 알려줍니다."
L["Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."] = "프레임 위에 색상이 칠해지는 범위를 설정합니다. 전체는 바 전체를 덮습니다. 가장자리 옵션은 중앙을 비워 두어 아래의 생명력과 텍스트를 읽을 수 있게 합니다."
L["Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."] = "해제 디스플레이를 다른 프레임 요소의 어디에 붙일지를 설정합니다. 값을 높이면 보호막 및 예상 치유량 위에 표시되고, 낮추면 그 아래에 표시됩니다. 현재 생명력에만 표시는 이 설정을 무시하고 항상 그 아래 위치를 유지합니다."
--[[Translation missing --]]
--[[ L["Where the shield sits on the bar."] = "Where the shield sits on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where the tooltip opens."] = "Where the tooltip opens."--]] 
--[[Translation missing --]]
--[[ L["Where things sit on the frame: which side, which corner, offsets, and which way icons grow."] = "Where things sit on the frame: which side, which corner, offsets, and which way icons grow."--]] 
L["Where this applies"] = "걸린 위치"
--[[Translation missing --]]
--[[ L["WHERE?"] = "WHERE?"--]] 
--[[Translation missing --]]
--[[ L["whether click-casting is on, and the settings every click-casting profile shares"] = "whether click-casting is on, and the settings every click-casting profile shares"--]] 
--[[Translation missing --]]
--[[ L["whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"] = "whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"--]] 
--[[Translation missing --]]
--[[ L["whether Unit Frames is on, and text templates under other names"] = "whether Unit Frames is on, and text templates under other names"--]] 
L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "알림 소리가 재생될 오디오 채널입니다. 주 음량을 설정하면 효과음이나 배경음악이 음소거되어도 알림 소리가 나옵니다."
L["Which aura data source would you like to use?"] = "어떤 오라 데이터 출처를 사용할까요?"
--[[Translation missing --]]
--[[ L["WHICH AURA?"] = "WHICH AURA?"--]] 
--[[Translation missing --]]
--[[ L["Which buffs show (Player shows yours, Target shows all)."] = "Which buffs show (Player shows yours, Target shows all)."--]] 
L["Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."] = "프레임 영역의 어느 모서리부터 파티가 시작하고 어느 방향으로 채워질지 설정합니다. 프레임 영역은 항상 8개 파티 크기에 맞게 계산되므로 사용되지 않은 공간은 반대편에 배치됩니다."
--[[Translation missing --]]
--[[ L["Which debuffs show (Target shows enemy debuffs)."] = "Which debuffs show (Target shows enemy debuffs)."--]] 
--[[Translation missing --]]
--[[ L["Which debuffs the Dispellable row means."] = "Which debuffs the Dispellable row means."--]] 
--[[Translation missing --]]
--[[ L["Which edge it sits on, offsets."] = "Which edge it sits on, offsets."--]] 
L["Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."] = "파티의 어느 쪽 끝부터 플레이어를 채울지 설정합니다. 5명 미만인 파티는 빈 공간이 반대편 끝에 남게 됩니다."
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."] = "디스플레이가 어떤 필터를 사용할 지는 모드마다 개별 선택이므로 파티와 공격대 모드는 서로 다른 선택을 유지합니다. 사용자 정의 필터의 주문은 계정 내 모든 프로필에서 공유됩니다."
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."] = "디스플레이가 어떤 필터를 사용할 지는 모드마다 개별 선택이므로 파티와 공격대 모드는 서로 다른 선택을 유지합니다. 필터에 '들어있는 조건들'은 모드별로 구분되지 않습니다: 주문을 편집하면 양쪽 모두 변경됩니다."
--[[Translation missing --]]
--[[ L["Which icon?"] = "Which icon?"--]] 
L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "바에 표시할 받는 치유: 모든 출처, 내 치유만, 또는 다른 사람의 치유만."
--[[Translation missing --]]
--[[ L["WHICH KIND OF GROUP?"] = "WHICH KIND OF GROUP?"--]] 
L["Which part of the element the text is pinned to. Offset X and Y then nudge it from there."] = "텍스트가 고정될 요소의 위치를 지정합니다. X와 Y 위치 조정을 하면 그 위치부터 조금씩 조정됩니다."
--[[Translation missing --]]
--[[ L["Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."] = "Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."--]] 
L["Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."] = "툴팁이 위의 요소들의 어느 지점에 고정될지 설정합니다. 게임 기본값 설정 시에는 비활성화되는데, 블리자드가 직접 배치하기 때문입니다."
--[[Translation missing --]]
--[[ L["Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."] = "Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."--]] 
--[[Translation missing --]]
--[[ L["Which side of the frame it is on, offsets."] = "Which side of the frame it is on, offsets."--]] 
L["Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."] = "파티나 공격대 프레임 전체에서 소환수 블록이 위치할 방향입니다. 아래의 위치 조정을 사용해서 조금씩 조정합니다."
L["While editing, each setting shows its override status:"] = "편집하는 동안 각 설정들은 변경 상태를 보여줍니다:"
L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "공격대 그룹에 있는 동안에는 활성 레이아웃만 편집할 수 있습니다. 다른 레이아웃을 편집하려면 공격대 그룹에서 나가세요."
L["White"] = "하얀색"
L["Whitelist buffs take priority for the expiring indicator."] = "화이트리스트 버프는 만료 임박 표시기에서 우선순위를 갖습니다."
L["WHITELISTED"] = "화이트리스트 등록됨"
--[[Translation missing --]]
--[[ L["Who Cast It"] = "Who Cast It"--]] 
--[[Translation missing --]]
--[[ L["Who is worth casting Power Infusion on, and how that shows on the frame."] = "Who is worth casting Power Infusion on, and how that shows on the frame."--]] 
L["Whole Alpha Pulse"] = "전체 투명도 깜빡임"
L["Width"] = "너비"
L["Width / Length"] = "너비 / 길이"
--[[Translation missing --]]
--[[ L["Width, height, scale and frame fading."] = "Width, height, scale and frame fading."--]] 
--[[Translation missing --]]
--[[ L["Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."] = "Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."--]] 
L["Will auto-create on switch"] = "구성 변경 시 자동 생성함"
L["Will replace existing Mythic layout"] = "기존 신화 레이아웃을 교체합니다"
L["Wipe"] = "훑기"
L["Wizard"] = "설정 마법사"
L["Wizard '%s' saved!"] = "설정 마법사 '%s'|1이;가; 저장됨!"
L["Wizard Builder"] = "설정 마법사 제작기"
L["Wizard Details"] = "설정 마법사 세부사항"
L["Wizard Name:"] = "설정 마법사 이름:"
L["Works when hovering frames. Action bars work when not hovering."] = "프레임에 마우스오버 시 작동합니다. 마우스오버를 안했을 땐 액션 바가 작동합니다."
L["World bosses, outdoor raids (1-40)"] = "필드 보스, 야외 공격대 (1-40)"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = [=[표준 버프 아이콘을 오라 디자이너와 함께
유지할까요 아니면 완전히 대체할까요?]=]
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = [=[표준 버프 아이콘을 오라 디자이너와 함께
유지할까요 아니면 완전히 대체할까요?]=]
L["Would you like to set up your aura filters?"] = "오라 필터를 설정할까요?"
L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "WoW 12.0.5에서 블리자드 파티 프레임 오라 데이터에 대한 애드온 접근 기능이 삭제되었습니다. 블리자드 제공 데이터를 더 이상 사용할 수 없어 DandersFrames이 다이렉트 API 모드로 자동 전환합니다."
L["Wrap"] = "줄 바꿈"
L["Wrap Spacing"] = "줄바꿈 간격"
L["X Color"] = "X 색상"
L["X Mark"] = "X 표시"
L["X Position"] = "X 위치"
L["X Size"] = "X 크기"
L["Y Position"] = "Y 위치"
L["Yellow"] = "노란색"
L["Yellow=high, Orange=highest, Red=tanking."] = "노란색=높음, 주황색=매우 높음, 빨간색=탱킹 중."
L["Yes"] = "예"
L["Yes, set it up"] = "예, 설정할게요"
L["You already have a filter with that name. Name the imported filter:"] = "같은 이름의 필터가 이미 있습니다. 가져온 필터의 이름을 새로 입력하세요:"
L["You already have a filter with these spells: \"%s\". Import a separate copy anyway?"] = "이들 주문이 포함된 필터가 이미 있습니다: \"%s\" 그래도 별도의 사본으로 가져올까요?"
L["You are not in a guild."] = "길드에 없습니다."
L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."] = "표시되는 주문을 활성화하거나 비활성화할 수는 있지만 새 주문을 추가할 수는 없습니다. 사용자 정의 필터를 만들어서 나만의 주문을 추가하세요."
L["You can re-enable this warning by typing: /df debug cc resetconflict"] = "다음 명령어를 입력하여 이 경고를 다시 활성화할 수 있습니다: /df debug cc resetconflict"
L["Your bindings were copied to this new profile. You can customize it in the Profiles tab."] = "단축키 설정이 이 새 프로필로 복사되었습니다. 프로필 탭에서 직접 설정할 수 있습니다."
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."] = "Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."--]] 
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."] = "Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."--]] 
--[[Translation missing --]]
--[[ L["Your modules"] = "Your modules"--]] 
L["Your nickname (broadcast)"] = "내 닉네임 (전송)"
L["YOUR PROFILES"] = "내 프로필"
L["Your UI Scale is already pixel-perfect for this resolution."] = "현재 해상도에 대한 UI 크기 비율이 이미 픽셀 단위로 정확하게 맞춰져 있습니다."
--[[Translation missing --]]
--[[ L["You're using %s. Running both may show two sets of frames, so turn one off."] = "You're using %s. Running both may show two sets of frames, so turn one off."--]] 
L["Z to A"] = "이름 역순"
L["Zoom Icon"] = "아이콘 확대"

