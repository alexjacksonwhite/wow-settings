







local DF = DandersFrames
local format = string.format
function DF._SetupGUIPagesPart5(GUI, CreateCategory, CreateSubTab, BuildPage, L, AddColorsPageLink, CreateCopyButton, pagePinnedFrames, pageBuffs, pageIcons)
    BuildPage(pageIcons, function(self, db, Add, AddSpace, AddSyncPoint)




        Add(CreateCopyButton(self.child, {"roleIcon", "leaderIcon", "raidTargetIcon", "readyCheckIcon", "pingIcon", "summonIcon", "resurrectionIcon", "phasedIcon", "afkIcon", "vehicleIcon", "raidRoleIcon", "bgCarrierIcon", "combatIcon", "statusIconFont", "statusIconFontSize", "statusIconFontOutline"}, L["Icons"], "indicators_icons"), 25, 2)

        local anchorOptions = {
            CENTER = L["Center"],
            TOP = L["Top"],
            BOTTOM = L["Bottom"],
            LEFT = L["Left"],
            RIGHT = L["Right"],
            TOPLEFT = L["Top Left"],
            TOPRIGHT = L["Top Right"],
            BOTTOMLEFT = L["Bottom Left"],
            BOTTOMRIGHT = L["Bottom Right"],
        }

        local roleStyleOptions = {
            BLIZZARD = L["Blizzard"],
            CUSTOM = "DF Icons",
            EXTERNAL = L["External"],
        }
































        local tools = GUI:CreatePopoutPageTools(self)




        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true, collapsed = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end




        local function Join(parts) return table.concat(parts, " \194\183 ") end




        local function StatusIconsCB() DF:UpdateAllFramesStatusIcons(); DF:RefreshTestFrames() end



        local function StatusTextCB() DF:UpdateAllFramesStatusIcons() end




        local function BuildIconTextGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            local function add(widget, height) return group:AddWidget(widget, height) end

            add(GUI:CreateLabel(parent, L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"], 240), 30)
            add(GUI:CreateFontDropdown(parent, L["Font"], db, "statusIconFont", StatusIconsCB), 55)
            add(GUI:CreateSlider(parent, L["Font Size"], 8, 24, 1, db, "statusIconFontSize", StatusIconsCB, StatusIconsCB, true), 55)
            add(GUI:CreateOutlineDropdown(parent, L["Outline"], db, "statusIconFontOutline", StatusIconsCB), 55)
            add(GUI:CreateShadowCheckbox(parent, L["Shadow"], db, "statusIconFontOutline", StatusIconsCB), 30)



            local shadowNote = GUI:CreateGlobalFontsShadowLink(parent, 240)
            add(shadowNote, shadowNote.layoutHeight)
            shadowNote.hideOn = function(d) return not DF:OutlineHasShadow(d.statusIconFontOutline) end
        end


        local function IconTextSummary(d)
            if not d then return "" end
            local parts = {}
            if type(d.statusIconFont) == "string" and d.statusIconFont ~= "" then
                parts[#parts + 1] = d.statusIconFont
            end
            local size = tonumber(d.statusIconFontSize)
            if size then parts[#parts + 1] = format("%dpx", math.floor(size)) end
            return Join(parts)
        end





        Add(tools.SectionControls(self.child), 24, "both")




        Add(GUI:CreateHeader(self.child, L["Text"]), 40, 1)
        local band = OpenSection(L["Icon Text Settings"], "icons_text", 1, IconTextSummary,
            nil, nil, BuildIconTextGroup)
        BuildIconTextGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)














        local function AddTextColor(group, parent, label, key, showKey)
            local w = group:AddWidget(GUI:CreateColorPicker(parent, label, db, key, false, nil,
                StatusIconsCB, true), 30)
            w.hideOn = function(d) return not d[showKey] end
            return w
        end










        local roleSection






        local roleShowKeys = { TANK = "roleIconShowTank", HEALER = "roleIconShowHealer", DAMAGER = "roleIconShowDPS" }
        local function UpdateRolePreview()
            if not (roleSection and roleSection.SetPreviewIcons) then return end
            local icons = {}
            local anyShown = false
            for _, role in ipairs({ "TANK", "HEALER", "DAMAGER" }) do

                local tex, l, r, t, b = DF:GetRoleIconTexture(db, role)
                if tex then
                    local shown = db[roleShowKeys[role]] ~= false
                    anyShown = anyShown or shown
                    icons[#icons + 1] = { texture = tex, coords = l and { l, r, t, b } or nil, desaturate = not shown }
                end
            end
            roleSection:SetPreviewIcons(icons)
        end

        local function RoleSettingsCB() DF:UpdateAllRoleIcons(); UpdateRolePreview() end

        local function BuildRoleSettingsGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group:AddWidget(GUI:CreateDropdown(parent, L["Icon Style"], roleStyleOptions, db, "roleIconStyle", RoleSettingsCB), 55)
            local roleExtTank = group:AddWidget(GUI:CreateEditBox(parent, L["Tank Icon Path"], db, "roleIconExternalTank", RoleSettingsCB, nil, "Interface\\MyIcons\\Tank.tga"), 55)
            roleExtTank.hideOn = function(d) return d.roleIconStyle ~= "EXTERNAL" end
            local roleExtHealer = group:AddWidget(GUI:CreateEditBox(parent, L["Healer Icon Path"], db, "roleIconExternalHealer", RoleSettingsCB, nil, "Interface\\MyIcons\\Healer.tga"), 55)
            roleExtHealer.hideOn = function(d) return d.roleIconStyle ~= "EXTERNAL" end
            local roleExtDPS = group:AddWidget(GUI:CreateEditBox(parent, L["DPS Icon Path"], db, "roleIconExternalDPS", RoleSettingsCB, nil, "Interface\\MyIcons\\DPS.tga"), 55)
            roleExtDPS.hideOn = function(d) return d.roleIconStyle ~= "EXTERNAL" end
            local roleExtNote = group:AddWidget(GUI:CreateLabel(parent, L["Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."], 250), 70)
            roleExtNote.hideOn = function(d) return d.roleIconStyle ~= "EXTERNAL" end


            group:AddWidget(GUI:CreateCheckbox(parent, L["Show Tank"], db, "roleIconShowTank", RoleSettingsCB), 30)
            group:AddWidget(GUI:CreateCheckbox(parent, L["Show Healer"], db, "roleIconShowHealer", RoleSettingsCB), 30)
            group:AddWidget(GUI:CreateCheckbox(parent, L["Show DPS"], db, "roleIconShowDPS", RoleSettingsCB), 30)
        end







        local function RoleSettingsSummary(d)
            if not d then return "" end
            local parts = {}
            local style = roleStyleOptions[d.roleIconStyle]
            if style then parts[#parts + 1] = style end
            local tank, healer, dps = d.roleIconShowTank ~= false, d.roleIconShowHealer ~= false, d.roleIconShowDPS ~= false
            if not (tank and healer and dps) then
                if tank then parts[#parts + 1] = L["Tank"] end
                if healer then parts[#parts + 1] = L["Healer"] end
                if dps then parts[#parts + 1] = L["DPS"] end


                if not (tank or healer or dps) then parts[#parts + 1] = L["None"] end
            end
            return Join(parts)
        end









        if not DF._iconPreviewHooked then
            DF._iconPreviewHooked = true




            if DF.UpdateAllFrames_Now then
                hooksecurefunc(DF, "UpdateAllFrames_Now", function() DF:RefreshIconPreviews() end)
            end
            if DF.UpdateAllFramesStatusIcons then
                hooksecurefunc(DF, "UpdateAllFramesStatusIcons", function() DF:RefreshIconPreviews() end)
            end
        end
        if DF.iconPreviewRefreshers then wipe(DF.iconPreviewRefreshers) end



        local function WireStatusPreview(section, opts)
            local function refresh(force)
                if not section.SetPreviewIcons then return end
                if not force and not section:IsVisible() then return end
                local enabled = (not opts.enableKey) or (db[opts.enableKey] ~= false)
                local entries = {}
                for _, ic in ipairs(opts.icons or {}) do
                    if type(ic) == "table" then




                        entries[#entries + 1] = { texture = ic.texture, coords = ic.coords, inset = ic.inset,
                                              color = ic.colorKey and db[ic.colorKey] or ic.color }
                    else
                        entries[#entries + 1] = { texture = ic }
                    end
                end
                for _, e in ipairs(entries) do e.desaturate = not enabled end
                section:SetPreviewIcons(entries)
            end
            if DF.iconPreviewRefreshers then table.insert(DF.iconPreviewRefreshers, refresh) end
            refresh(true)
        end




























        local function BuildIconSettingsGroup(tools2, spec)
            local group, parent = tools2.group, tools2.parent





            if spec.enableKey and not tools2.hoistToggle then
                group.disableChildrenOn = spec.gate
                local enableCb = group:AddWidget(GUI:CreateCheckbox(parent, spec.enableLabel, db, spec.enableKey, spec.onEnable), 30)
                enableCb.keepEnabled = true
                if spec.enableTooltip then enableCb.tooltip = spec.enableTooltip end
            end
            if spec.note then group:AddWidget(GUI:CreateLabel(parent, spec.note, 240), spec.noteHeight) end
            if spec.before then spec.before(group, parent) end
            if spec.showTextKey then
                group:AddWidget(GUI:CreateCheckbox(parent, L["Show as Text"], db, spec.showTextKey, StatusIconsCB), 30)
                for _, t in ipairs(spec.texts) do
                    group:AddWidget(GUI:CreateEditBox(parent, t.label, db, t.key, StatusTextCB, 120), 55)
                end
                AddTextColor(group, parent, L["Text Color"], spec.key .. "TextColor", spec.showTextKey)
            end
            if spec.after then spec.after(group, parent) end
        end

        local function BuildIconAppearanceGroup(tools2, spec)
            local group, parent = tools2.group, tools2.parent

            group.disableChildrenOn = spec.gate
            group:AddWidget(GUI:CreateSlider(parent, L["Scale"], 0.5, 2.5, 0.1, db, spec.key .. "Scale", nil, spec.cbPosition, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Alpha"], 0.1, 1.0, 0.05, db, spec.key .. "Alpha", nil, spec.cbAlpha, true), 55)
            group:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(parent, L["Frame Level"], 0, 100, 1, db, spec.key .. "FrameLevel", nil, spec.cbFrameLevel, true)), 55)
            if spec.hideInCombatLabel then
                group:AddWidget(GUI:CreateCheckbox(parent, spec.hideInCombatLabel, db, spec.key .. "HideInCombat", spec.onHideInCombat), 30)
            end
        end

        local function BuildIconPositionGroup(tools2, spec)
            local group, parent = tools2.group, tools2.parent

            group.disableChildrenOn = spec.gate
            group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], anchorOptions, db, spec.key .. "Anchor", spec.cbPosition), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -50, 50, 1, db, spec.key .. "X", nil, spec.cbPosition, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -50, 50, 1, db, spec.key .. "Y", nil, spec.cbPosition, true), 55)
        end




        local function IconSettingsSummary(spec)
            return function(d)
                if not d then return "" end
                local parts = {}
                if spec.showTextKey and d[spec.showTextKey] then
                    parts[#parts + 1] = L["Show as Text"]
                    local first = spec.texts and spec.texts[1]
                    local text = first and d[first.key]
                    if type(text) == "string" and text ~= "" then parts[#parts + 1] = text end
                end
                if spec.summaryExtra then spec.summaryExtra(d, parts) end
                return Join(parts)
            end
        end

        local function IconAppearanceSummary(spec)
            return function(d)
                if not d then return "" end
                local parts = {}
                local scale = tonumber(d[spec.key .. "Scale"])
                if scale and scale ~= 1 then parts[#parts + 1] = format("%.1fx", scale) end
                local alpha = tonumber(d[spec.key .. "Alpha"])
                if alpha and alpha < 1 then parts[#parts + 1] = format("%s %.2f", L["Alpha"], alpha) end
                if spec.hideInCombatLabel and d[spec.key .. "HideInCombat"] then
                    parts[#parts + 1] = spec.hideInCombatLabel
                end
                return Join(parts)
            end
        end

        local function IconPositionSummary(spec)
            return function(d)
                if not d then return "" end
                local parts = {}
                local anchor = anchorOptions[d[spec.key .. "Anchor"]]
                if anchor then parts[#parts + 1] = anchor end
                local x = tonumber(d[spec.key .. "X"]) or 0
                local y = tonumber(d[spec.key .. "Y"]) or 0
                if x ~= 0 or y ~= 0 then parts[#parts + 1] = format("%d, %d", x, y) end
                return Join(parts)
            end
        end



        local function IconCardSummary(spec)
            local fns = { spec.summary or IconSettingsSummary(spec),
                          IconAppearanceSummary(spec), IconPositionSummary(spec) }
            return function(d)
                if not d then return "" end
                local parts = {}
                for _, fn in ipairs(fns) do
                    local s = fn(d)
                    if s ~= "" then parts[#parts + 1] = s end
                end
                return Join(parts)
            end
        end





















        local function MountIconCard(spec)
            local settingsBuild = spec.settings or BuildIconSettingsGroup
            local extra = spec.extraGroup
            local function BuildExtraInCard(tools2)
                local group = tools2.group
                local first = #(group.groupChildren or {}) + 1
                group:AddWidget(GUI:CreateHeader(tools2.parent, extra.label, { keepSearchSection = true }),
                    GUI.RowHeight.sectionHeader)
                extra.build({ group = group, parent = tools2.parent,
                              refreshStates = tools2.refreshStates }, spec)
                for i = first, #(group.groupChildren or {}) do
                    local w = group.groupChildren[i].widget
                    local own = w.hideOn
                    w.hideOn = function(d) return extra.hideOn(d) or (own and own(d)) or false end
                end
            end
            local function BuildIconCard(tools2)
                settingsBuild(tools2, spec)
                if extra then BuildExtraInCard(tools2) end
                BuildIconAppearanceGroup(tools2, spec)
                BuildIconPositionGroup(tools2, spec)
            end
            local toggle
            if spec.enableKey then
                toggle = {
                    db = db, key = spec.enableKey, label = spec.enableLabel,
                    tooltip = spec.enableTooltip,
                    onChanged = function()
                        if spec.onEnable then spec.onEnable() end
                        self:RefreshStates()
                        tools.ReflowMounted()
                    end,
                }
            end
            local band = OpenSection(spec.section, "icons_" .. spec.key, spec.col, IconCardSummary(spec),
                nil, nil, BuildIconCard, toggle)
            local section = band.collapsibleSection
            if spec.onSection then spec.onSection(section) end
            if spec.preview then WireStatusPreview(section, spec.preview) end
            BuildIconCard({
                group = band, parent = self.child,
                refreshStates = function() self:RefreshStates() end,
                hoistToggle = spec.enableKey ~= nil,
            })
            CloseSection(band)
            if spec.afterMount then spec.afterMount() end
        end




        local queuedIcons = {}
        local function MountIcon(spec)
            spec.gate = spec.enableKey and function(d) return not (d or db)[spec.enableKey] end or nil
            if spec.id then
                spec.cbPosition   = function() DF:LightweightUpdateIconPosition(spec.id) end
                spec.cbAlpha      = function() DF:LightweightUpdateIconAlpha(spec.id) end
                spec.cbFrameLevel = function() DF:LightweightUpdateFrameLevel(spec.id) end
            else
                spec.cbPosition, spec.cbAlpha, spec.cbFrameLevel = StatusIconsCB, StatusIconsCB, StatusIconsCB
            end

            queuedIcons[#queuedIcons + 1] = spec
        end



        local function OnIconEnabled() DF:UpdateAllFrames() end




        MountIcon({
            key = "roleIcon", id = "role", section = L["Role Icon"], col = 1,
            onSection = function(section) roleSection = section end,
            settings = BuildRoleSettingsGroup,
            summary = RoleSettingsSummary,
            hideInCombatLabel = L["Hide In Combat"],
            onHideInCombat = function() DF:UpdateAllRoleIcons() end,

            afterMount = UpdateRolePreview,
        })




        MountIcon({
            key = "leaderIcon", id = "leader", section = L["Leader Icon"], col = 1,
            enableKey = "leaderIconEnabled", enableLabel = L["Enable Leader Icon"],
            onEnable = OnIconEnabled,
            hideInCombatLabel = L["Hide in Combat"], onHideInCombat = OnIconEnabled,
            preview = { enableKey = "leaderIconEnabled", icons = { "Interface\\GroupFrame\\UI-Group-LeaderIcon" } },
        })




        MountIcon({
            key = "raidTargetIcon", id = "raidTarget", section = L["Target Marker Icon"], col = 1,
            enableKey = "raidTargetIconEnabled", enableLabel = L["Enable Target Marker Icon"],
            onEnable = OnIconEnabled,
            hideInCombatLabel = L["Hide in Combat"], onHideInCombat = OnIconEnabled,


            preview = { enableKey = "raidTargetIconEnabled", icons = {
                { texture = "Interface\\TargetingFrame\\UI-RaidTargetingIcons", coords = { 0.25, 0.5,  0.25, 0.5  }, inset = 1.5 },
                { texture = "Interface\\TargetingFrame\\UI-RaidTargetingIcons", coords = { 0.5,  0.75, 0.25, 0.5  }, inset = 1.5 },
                { texture = "Interface\\TargetingFrame\\UI-RaidTargetingIcons", coords = { 0.75, 1.0,  0.0,  0.25 }, inset = 1.5 },
                { texture = "Interface\\TargetingFrame\\UI-RaidTargetingIcons", coords = { 0.25, 0.5,  0.0,  0.25 }, inset = 1.5 },
            } },
        })




        MountIcon({
            key = "readyCheckIcon", id = "readyCheck", section = L["Ready Check Icon"], col = 1,
            enableKey = "readyCheckIconEnabled", enableLabel = L["Enable Ready Check Icon"],
            onEnable = OnIconEnabled,
            after = function(group, parent)
                group:AddWidget(GUI:CreateSlider(parent, L["Persist (seconds)"], 0, 15, 1, db, "readyCheckIconPersist"), 55)
            end,
            summaryExtra = function(d, parts)
                local persist = tonumber(d.readyCheckIconPersist)
                if persist then parts[#parts + 1] = format("%ds", math.floor(persist)) end
            end,
            hideInCombatLabel = L["Hide in Combat"], onHideInCombat = OnIconEnabled,
            preview = { enableKey = "readyCheckIconEnabled", icons = { "UI-LFG-ReadyMark-Raid" } },
        })





        MountIcon({
            key = "pingIcon", id = "ping", section = L["Ping Icon"], col = 1,
            enableKey = "pingIconEnabled", enableLabel = L["Enable Ping Icon"],
            enableTooltip = L["Shows a group member's ping on the frame of the unit they pinged."],
            onEnable = function()
                if DF.OnPingIconToggled then DF:OnPingIconToggled() end
                DF:UpdateAllFrames()
            end,
            hideInCombatLabel = L["Hide in Combat"], onHideInCombat = OnIconEnabled,



            preview = { enableKey = "pingIconEnabled", icons = {
                { texture = "Ping_Frame_Warning", inset = -5.5 },
                { texture = "Ping_Frame_Attack",  inset = -3.5 },
                { texture = "Ping_Frame_Assist",  inset = -3 },
            } },
        })




        MountIcon({
            key = "summonIcon", id = "summon", section = L["Summon Icon"], col = 1,
            enableKey = "summonIconEnabled", enableLabel = L["Enable Summon Icon"],
            onEnable = OnIconEnabled,
            showTextKey = "summonIconShowText",
            texts = {
                { label = L["Pending Text"],  key = "summonIconTextPending" },
                { label = L["Accepted Text"], key = "summonIconTextAccepted" },
                { label = L["Declined Text"], key = "summonIconTextDeclined" },
            },
            hideInCombatLabel = L["Hide in Combat"], onHideInCombat = OnIconEnabled,
            preview = { enableKey = "summonIconEnabled", icons = { "RaidFrame-Icon-SummonPending" } },
        })







        MountIcon({
            key = "bgCarrierIcon", section = L["BG Carrier Icon"], col = 2,
            enableKey = "bgCarrierIconEnabled", enableLabel = L["Enable BG Carrier Icon"],
            onEnable = OnIconEnabled,
            note = L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."],
            noteHeight = 44,
            showTextKey = "bgCarrierIconShowText",
            texts = { { label = L["Carrier Text"], key = "bgCarrierIconText" } },
            preview = { enableKey = "bgCarrierIconEnabled", icons = { "Interface\\Icons\\inv_bannerpvp_02" } },
        })




        MountIcon({
            key = "combatIcon", section = L["Combat Icon"], col = 2,
            enableKey = "combatIconEnabled", enableLabel = L["Enable Combat Icon"],
            onEnable = OnIconEnabled,
            note = L["Shows crossed swords on a party/raid member who is in combat."],
            noteHeight = 44,


            preview = { enableKey = "combatIconEnabled", icons = { { texture = "Interface\\CharacterFrame\\UI-StateIcon", coords = {0.5, 1.0, 0, 0.49} } } },
        })




        MountIcon({
            key = "resurrectionIcon", id = "resurrection", section = L["Resurrection Icon"], col = 2,
            enableKey = "resurrectionIconEnabled", enableLabel = L["Enable Resurrection Icon"],
            onEnable = OnIconEnabled,
            showTextKey = "resurrectionIconShowText",
            texts = { { label = L["Casting Text"], key = "resurrectionIconTextCasting" } },



            preview = { enableKey = "resurrectionIconEnabled", icons = { "RaidFrame-Icon-Rez" } },
        })




        MountIcon({
            key = "phasedIcon", id = "phased", section = L["Phased Icon"], col = 2,
            enableKey = "phasedIconEnabled", enableLabel = L["Enable Phased Icon"],
            onEnable = OnIconEnabled,
            showTextKey = "phasedIconShowText",
            texts = { { label = L["Status Text"], key = "phasedIconText" } },
            after = function(group, parent)
                group:AddWidget(GUI:CreateCheckbox(parent, L["Show LFG Eye for Cross-Instance"], db, "phasedIconShowLFGEye", OnIconEnabled), 30)
            end,
            summaryExtra = function(d, parts)
                if d.phasedIconShowLFGEye then parts[#parts + 1] = L["Show LFG Eye for Cross-Instance"] end
            end,
            hideInCombatLabel = L["Hide in Combat"], onHideInCombat = OnIconEnabled,
            preview = { enableKey = "phasedIconEnabled", icons = { "RaidFrame-Icon-Phasing" } },
        })






        local afkTimerCB = function() DF:UpdateAllFramesStatusIcons(); DF:RefreshTestFrames() end


        local function AFKTimerHidden(d) return not d.afkIconShowTimer or d.afkIconShowText end
        local function BuildAFKTimerGroup(tools2, spec)
            local group, parent = tools2.group, tools2.parent

            group.disableChildrenOn = spec.gate
            group:AddWidget(GUI:CreateFontDropdown(parent, L["Font"], db, "afkIconTimerFont", afkTimerCB, "statusIconFont"), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Size"], 6, 24, 1, db, "afkIconTimerFontSize", afkTimerCB, afkTimerCB, true), 55)
            group:AddWidget(GUI:CreateOutlineDropdown(parent, L["Outline"], db, "afkIconTimerOutline", afkTimerCB, "statusIconFontOutline"), 55)





            group:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], db, "afkIconTimerOutline", afkTimerCB, "statusIconFontOutline"), 30)




            local afkTimerShadowLink = GUI:CreateGlobalFontsShadowLink(parent, 230)
            local afkTimerShadowNote = group:AddWidget(afkTimerShadowLink, afkTimerShadowLink.layoutHeight)
            afkTimerShadowNote.hideOn = function(d)
                return not DF:OutlineHasShadow(d.afkIconTimerOutline or d.statusIconFontOutline)
            end
            group:AddWidget(GUI:CreateColorPicker(parent, L["Timer Color"], db, "afkIconTimerColor", false, nil, afkTimerCB, true), 30)
            group:AddWidget(GUI:CreateSlider(parent, L["Timer Offset X"], -50, 50, 1, db, "afkIconTimerX", afkTimerCB, afkTimerCB, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Timer Offset Y"], -50, 50, 1, db, "afkIconTimerY", afkTimerCB, afkTimerCB, true), 55)
        end

        MountIcon({
            key = "afkIcon", id = "afk", section = L["AFK Icon"], col = 2,
            enableKey = "afkIconEnabled", enableLabel = L["Enable AFK Icon"],
            onEnable = OnIconEnabled,
            showTextKey = "afkIconShowText",
            texts = { { label = L["Status Text"], key = "afkIconText" } },
            after = function(group, parent)
                group:AddWidget(GUI:CreateCheckbox(parent, L["Show Timer"], db, "afkIconShowTimer", StatusTextCB), 30)


                local afkTimerInheritNote = group:AddWidget(GUI:CreateLabel(parent, L["In Text mode the timer joins the status text and uses its font, colour and position."], 230), 40)
                afkTimerInheritNote.hideOn = function(d) return not d.afkIconShowText or not d.afkIconShowTimer end
            end,


            summaryExtra = function(d, parts)
                if not d.afkIconShowTimer then return end
                local size = not AFKTimerHidden(d) and tonumber(d.afkIconTimerFontSize)
                parts[#parts + 1] = size and format("%s %dpx", L["Timer"], math.floor(size)) or L["Show Timer"]
            end,
            extraGroup = {
                label = L["Timer Text"], build = BuildAFKTimerGroup, hideOn = AFKTimerHidden,
            },
            hideInCombatLabel = L["Hide in Combat"], onHideInCombat = OnIconEnabled,
            preview = { enableKey = "afkIconEnabled", icons = { "characterupdate_clock-icon" } },
        })




        MountIcon({
            key = "vehicleIcon", id = "vehicle", section = L["Vehicle Icon"], col = 2,
            enableKey = "vehicleIconEnabled", enableLabel = L["Enable Vehicle Icon"],
            onEnable = OnIconEnabled,
            showTextKey = "vehicleIconShowText",
            texts = { { label = L["Status Text"], key = "vehicleIconText" } },
            hideInCombatLabel = L["Hide in Combat"], onHideInCombat = OnIconEnabled,
            preview = { enableKey = "vehicleIconEnabled", icons = { "RaidFrame-Icon-Vehicle" } },
        })




        MountIcon({
            key = "raidRoleIcon", id = "raidRole", section = L["Raid Role Icon (MT/MA)"], col = 2,
            enableKey = "raidRoleIconEnabled", enableLabel = L["Enable Raid Role Icon"],
            onEnable = OnIconEnabled,
            before = function(group, parent)
                group:AddWidget(GUI:CreateCheckbox(parent, L["Show Main Tank"], db, "raidRoleIconShowTank", OnIconEnabled), 30)
                group:AddWidget(GUI:CreateCheckbox(parent, L["Show Main Assist"], db, "raidRoleIconShowAssist", OnIconEnabled), 30)
            end,
            showTextKey = "raidRoleIconShowText",
            texts = {
                { label = L["Tank Text"],   key = "raidRoleIconTextTank" },
                { label = L["Assist Text"], key = "raidRoleIconTextAssist" },
            },
            summaryExtra = function(d, parts)



                local tank, assist = d.raidRoleIconShowTank ~= false, d.raidRoleIconShowAssist ~= false
                if not (tank and assist) then
                    if tank then parts[#parts + 1] = L["Show Main Tank"] end
                    if assist then parts[#parts + 1] = L["Show Main Assist"] end
                    if not (tank or assist) then parts[#parts + 1] = L["None"] end
                end
            end,
            hideInCombatLabel = L["Hide in Combat"], onHideInCombat = OnIconEnabled,
            preview = { enableKey = "raidRoleIconEnabled", icons = { "RaidFrame-Icon-MainTank", "RaidFrame-Icon-MainAssist" } },
        })




        local ICON_GROUPS = {
            { label = L["Group Roles"], col = 1, keys = { "roleIcon", "leaderIcon", "raidRoleIcon" } },
            { label = L["Markers"],     col = 1, keys = { "raidTargetIcon", "pingIcon" } },
            { label = L["Status"],      col = 2, keys = { "readyCheckIcon", "summonIcon", "resurrectionIcon",
                                                          "phasedIcon", "afkIcon", "vehicleIcon" } },
            { label = L["Combat"],      col = 2, keys = { "combatIcon", "bgCarrierIcon" } },
        }
        local byKey, mounted = {}, {}
        for _, spec in ipairs(queuedIcons) do byKey[spec.key] = spec end
        for _, grp in ipairs(ICON_GROUPS) do
            Add(GUI:CreateHeader(self.child, grp.label), 40, grp.col)
            for _, key in ipairs(grp.keys) do
                local spec = byKey[key]
                if spec then
                    spec.col = grp.col
                    MountIconCard(spec)
                    mounted[key] = true
                end
            end
        end
        for _, spec in ipairs(queuedIcons) do
            if not mounted[spec.key] then MountIconCard(spec) end
        end
    end)
    

    local pageHighlights = CreateSubTab("indicators", "indicators_highlights", L["Highlights"])
    BuildPage(pageHighlights, function(self, db, Add, AddSpace, AddSyncPoint)

        Add(CreateCopyButton(self.child, {"selectionHighlight", "hoverHighlight", "aggroHighlight", "aggro"}, L["Highlights"], "indicators_highlights"), 25, 2)

        local highlightModes = {
            ["NONE"] = L["Hidden"],
            ["SOLID"] = L["Solid Border"],
            ["ANIMATED"] = L["Animated Border"],
            ["DASHED"] = L["Dashed Border"],
            ["GLOW"] = L["Glow"],
            ["CORNERS"] = L["Corners Only"],
        }

        local aggroModes = {
            ["NONE"] = L["Hidden"],
            ["HEALTH_COLOR"] = L["Health Bar Color"],
            ["SOLID"] = L["Solid Border"],
            ["ANIMATED"] = L["Animated Border"],
            ["DASHED"] = L["Dashed Border"],
            ["GLOW"] = L["Glow"],
            ["CORNERS"] = L["Corners Only"],
        }





        local TIP_HL_INSET = L["How far inside the frame edge the highlight sits. Negative values push it outward, so it rings the frame instead of hugging it — useful when the highlight would otherwise sit under auras or text."]























        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end









        local function HideSelectionOptions(d) return d.selectionHighlightMode == "NONE" end
        local function HideHoverOptions(d) return d.hoverHighlightMode == "NONE" end
        local function HideAggroOptions(d) return d.aggroHighlightMode == "NONE" or d.aggroHighlightMode == "HEALTH_COLOR" end
        local function HideAggroModeNone(d) return d.aggroHighlightMode == "NONE" end
        local function HideCustomColorOptions(d) return d.aggroHighlightMode == "NONE" or not d.aggroUseCustomColors end
        local function HideNonTankingColors(d) return d.aggroHighlightMode == "NONE" or not d.aggroUseCustomColors or d.aggroOnlyTanking end





        local function Join(parts) return table.concat(parts, " \194\183 ") end






        local function HighlightSummary(d, prefix)
            if not d then return "" end
            local parts = {}
            local mode = d[prefix .. "HighlightMode"]
            local word = highlightModes[mode]
            if word then parts[#parts + 1] = word end
            if mode == "NONE" then return Join(parts) end
            local t = tonumber(d[prefix .. "HighlightThickness"])
            if t then parts[#parts + 1] = format("%dpx", math.floor(t)) end
            local inset = tonumber(d[prefix .. "HighlightInset"])
            if inset and inset ~= 0 then parts[#parts + 1] = format("%s %d", L["Inset"], inset) end
            local a = tonumber(d[prefix .. "HighlightAlpha"])
            if a and a < 1 then parts[#parts + 1] = format("%s %.2f", L["Alpha"], a) end
            return Join(parts)
        end
        local function SelectionSettingsSummary(d) return HighlightSummary(d, "selection") end
        local function HoverSettingsSummary(d) return HighlightSummary(d, "hover") end







        local function AggroSettingsSummary(d)
            if not d then return "" end
            local parts = {}
            local mode = d.aggroHighlightMode
            local word = aggroModes[mode]
            if word then parts[#parts + 1] = word end
            if mode == "NONE" then return Join(parts) end
            if mode ~= "HEALTH_COLOR" then
                local t = tonumber(d.aggroHighlightThickness)
                if t then parts[#parts + 1] = format("%dpx", math.floor(t)) end
            end
            if d.aggroOnlyTanking then parts[#parts + 1] = L["Only Show When Tanking"] end
            if d.aggroHideOnTanks then parts[#parts + 1] = L["Hide on Tanks"] end
            return Join(parts)
        end




        local function ThreatColorsSummary(d)
            if not d then return "" end
            if not d.aggroUseCustomColors then return L["Default"] end
            local parts = { L["Use Custom Colors"] }



            if d.aggroOnlyTanking then parts[#parts + 1] = L["Tanking (Red)"] end
            return Join(parts)
        end









        local function BuildSelectionHighlightGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group:AddWidget(GUI:CreateDropdown(parent, L["Mode"], highlightModes, db, "selectionHighlightMode", function()
                tools2.refreshStates()
            end), 55)
            local selThick = group:AddWidget(GUI:CreateSlider(parent, L["Thickness"], 1, 10, 1, db, "selectionHighlightThickness", nil, function() DF:LightweightUpdateHighlight("selection") end, true), 55)
            selThick.hideOn = HideSelectionOptions
            local selInset = group:AddWidget(GUI:CreateSlider(parent, L["Inset"], -10, 10, 1, db, "selectionHighlightInset", nil, function() DF:LightweightUpdateHighlight("selection") end, true), 55)
            selInset.hideOn = HideSelectionOptions
            selInset.tooltip = TIP_HL_INSET
            local selLevel = group:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(parent, L["Frame Level"], 0, 100, 1, db, "selectionHighlightFrameLevel", nil, function() DF:LightweightUpdateHighlight("selection") end, true)), 55)
            selLevel.hideOn = HideSelectionOptions
            local selAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Alpha"], 0.1, 1.0, 0.05, db, "selectionHighlightAlpha", nil, function() DF:LightweightUpdateHighlight("selection") end, true), 55)
            selAlpha.hideOn = HideSelectionOptions
            local selCol = group:AddWidget(GUI:CreateColorPicker(parent, L["Color"], db, "selectionHighlightColor", false, nil, function() DF:LightweightUpdateSelectionHighlightColor() end, true), 35)
            selCol.hideOn = HideSelectionOptions
        end




        Add(tools.SectionControls(self.child), 24, "both")




        Add(GUI:CreateHeader(self.child, L["Targeting"]), 40, 2)
        local band = OpenSection(L["Selection Highlight"], "highlights_selection", 2, SelectionSettingsSummary,
            nil, nil, BuildSelectionHighlightGroup)
        BuildSelectionHighlightGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)




        local function BuildHoverHighlightGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group:AddWidget(GUI:CreateDropdown(parent, L["Mode"], highlightModes, db, "hoverHighlightMode", function()
                tools2.refreshStates()
            end), 55)
            local hoverThick = group:AddWidget(GUI:CreateSlider(parent, L["Thickness"], 1, 10, 1, db, "hoverHighlightThickness", nil, function() DF:LightweightUpdateHighlight("hover") end, true), 55)
            hoverThick.hideOn = HideHoverOptions
            local hoverInset = group:AddWidget(GUI:CreateSlider(parent, L["Inset"], -10, 10, 1, db, "hoverHighlightInset", nil, function() DF:LightweightUpdateHighlight("hover") end, true), 55)
            hoverInset.hideOn = HideHoverOptions
            hoverInset.tooltip = TIP_HL_INSET
            local hoverLevel = group:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(parent, L["Frame Level"], 0, 100, 1, db, "hoverHighlightFrameLevel", nil, function() DF:LightweightUpdateHighlight("hover") end, true)), 55)
            hoverLevel.hideOn = HideHoverOptions
            local hoverAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Alpha"], 0.1, 1.0, 0.05, db, "hoverHighlightAlpha", nil, function() DF:LightweightUpdateHighlight("hover") end, true), 55)
            hoverAlpha.hideOn = HideHoverOptions
            local hoverCol = group:AddWidget(GUI:CreateColorPicker(parent, L["Color"], db, "hoverHighlightColor", false, nil, function() DF:LightweightUpdateHighlight("hover") end, true), 35)
            hoverCol.hideOn = HideHoverOptions
        end


        local band = OpenSection(L["Hover Highlight"], "highlights_hover", 2, HoverSettingsSummary,
            nil, nil, BuildHoverHighlightGroup)
        BuildHoverHighlightGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)





        local function BuildAggroHighlightGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group:AddWidget(GUI:CreateDropdown(parent, L["Mode"], aggroModes, db, "aggroHighlightMode", function()




                tools2.refreshStates()
                if DF.UpdateAllHighlights then DF:UpdateAllHighlights() end
            end), 55)
            local aggroOnlyTanking = group:AddWidget(GUI:CreateCheckbox(parent, L["Only Show When Tanking"], db, "aggroOnlyTanking", function()


                tools2.refreshStates()
                if DF.UpdateAllHighlights then DF:UpdateAllHighlights() end
            end), 28)
            aggroOnlyTanking.hideOn = HideAggroModeNone


            aggroOnlyTanking.tooltip = L["Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."]
            local aggroHideOnTanks = group:AddWidget(GUI:CreateCheckbox(parent, L["Hide on Tanks"], db, "aggroHideOnTanks", function()
                if DF.UpdateAllHighlights then DF:UpdateAllHighlights() end
            end), 28)
            aggroHideOnTanks.hideOn = HideAggroModeNone
            aggroHideOnTanks.tooltip = L["Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."]
            local aggroThick = group:AddWidget(GUI:CreateSlider(parent, L["Thickness"], 1, 10, 1, db, "aggroHighlightThickness", nil, function() DF:LightweightUpdateHighlight("aggro") end, true), 55)
            aggroThick.hideOn = HideAggroOptions
            local aggroInset = group:AddWidget(GUI:CreateSlider(parent, L["Inset"], -10, 10, 1, db, "aggroHighlightInset", nil, function() DF:LightweightUpdateHighlight("aggro") end, true), 55)
            aggroInset.hideOn = HideAggroOptions
            aggroInset.tooltip = TIP_HL_INSET
            local aggroLevel = group:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(parent, L["Frame Level"], 0, 100, 1, db, "aggroHighlightFrameLevel", nil, function() DF:LightweightUpdateHighlight("aggro") end, true)), 55)
            aggroLevel.hideOn = HideAggroOptions
            local aggroAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Alpha"], 0.1, 1.0, 0.05, db, "aggroHighlightAlpha", nil, function() DF:LightweightUpdateHighlight("aggro") end, true), 55)
            aggroAlpha.hideOn = HideAggroOptions
        end


        local function BuildThreatColorsGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            local useCustomColors = group:AddWidget(GUI:CreateCheckbox(parent, L["Use Custom Colors"], db, "aggroUseCustomColors", function()
                tools2.refreshStates()
                if DF.UpdateAllHighlights then DF:UpdateAllHighlights() end
            end), 28)
            useCustomColors.hideOn = HideAggroModeNone
            local colorHighThreat = group:AddWidget(GUI:CreateColorPicker(parent, L["High Threat (Yellow)"], db, "aggroColorHighThreat", false, nil, function()
                DF:LightweightUpdateHighlight("aggro")
            end, true), 30)
            colorHighThreat.hideOn = HideNonTankingColors
            local colorHighestThreat = group:AddWidget(GUI:CreateColorPicker(parent, L["Highest Threat (Orange)"], db, "aggroColorHighestThreat", false, nil, function()
                DF:LightweightUpdateHighlight("aggro")
            end, true), 30)
            colorHighestThreat.hideOn = HideNonTankingColors
            local colorTanking = group:AddWidget(GUI:CreateColorPicker(parent, L["Tanking (Red)"], db, "aggroColorTanking", false, nil, function()
                DF:LightweightUpdateHighlight("aggro")
            end, true), 30)
            colorTanking.hideOn = HideCustomColorOptions
            group:AddWidget(GUI:CreateLabel(parent, L["Yellow=high, Orange=highest, Red=tanking."], 230), 25)
        end





        Add(GUI:CreateHeader(self.child, L["Threat"]), 40, 1)
        local band = OpenSection(L["Aggro Highlight"], "highlights_aggro", 1, AggroSettingsSummary,
            nil, nil, BuildAggroHighlightGroup)
        BuildAggroHighlightGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)





        band = OpenSection(L["Threat Colors"], "highlights_threat", 1, ThreatColorsSummary,
            nil, HideAggroModeNone, BuildThreatColorsGroup)
        BuildThreatColorsGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        AddSpace(GUI.Space.block, "both")
        Add(GUI:CreateSeeAlso(self.child, {
            {pageId = "auras_dispel", label = L["Dispel Overlay"]},
        }), 30, "both")
    end)
    

    local pageDispel = CreateSubTab("auras", "auras_dispel", L["Dispel Overlay"])
    BuildPage(pageDispel, function(self, db, Add, AddSpace, AddSyncPoint)

        Add(CreateCopyButton(self.child, {"dispel"}, L["Dispel Overlay"], "auras_dispel"), 25, 2)









        local function ApplyDispelSettings()
            if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
            if DF.UpdateAllDispelOverlays then DF:UpdateAllDispelOverlays() end
        end

        local function InvalidateCurves()
            if DF.InvalidateDispelColorCurve then DF:InvalidateDispelColorCurve() end
            ApplyDispelSettings()
        end

        local function OnDispelTypeChanged()
            InvalidateCurves()
        end





















        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end



        local function OnDispelCardTick()
            ApplyDispelSettings()
            self:RefreshStates()
            tools.ReflowMounted()
        end











        local dispelIndicatorOptions = { [1]= L["By Me"], [2]= L["All"] }
        local DISPEL_OVERLAY_TYPES = {
            { name = "Magic",   key = "dispelOverlayHideMagic",   desc = "Never light the overlay for Magic debuffs." },
            { name = "Curse",   key = "dispelOverlayHideCurse",   desc = "Never light the overlay for Curse debuffs." },
            { name = "Poison",  key = "dispelOverlayHidePoison",  desc = "Never light the overlay for Poison debuffs." },
            { name = "Disease", key = "dispelOverlayHideDisease", desc = "Never light the overlay for Disease debuffs." },
            { name = "Bleed",   key = "dispelOverlayHideBleed",   desc = "Never light the overlay for Bleed effects, including a Dwarf's own Stoneform bleeds." },
        }
        local iconPositions = {
            ["CENTER"]= L["Center"], ["TOP"]= L["Top"], ["BOTTOM"]= L["Bottom"],
            ["LEFT"]= L["Left"], ["RIGHT"]= L["Right"],
            ["TOPLEFT"]= L["Top Left"], ["TOPRIGHT"]= L["Top Right"],
            ["BOTTOMLEFT"]= L["Bottom Left"], ["BOTTOMRIGHT"]= L["Bottom Right"],
        }
        local gradientStyles = {
            ["FULL"]= L["Full Frame"], ["TOP"]= L["Top Edge"], ["BOTTOM"]= L["Bottom Edge"],
            ["LEFT"]= L["Left Edge"], ["RIGHT"]= L["Right Edge"], ["EDGE"]= L["Edge Glow (All Sides)"],
        }
        local blendModes = { ["ADD"]= L["Glow (ADD)"], ["BLEND"]= L["Solid (BLEND)"] }



        local DisableIfNoGradient = function(d) return d.dispelShowGradient == false end
        local DisableIfNoBorder = function(d) return d.dispelShowBorder == false end
        local DisableIfNoIcon = function(d) return d.dispelShowIcon == false end











        local function DispelOffRow(d) return not (d or db).dispelOverlayEnabled end


        local function GreyWithPage(tools2)
            tools2.group.disableChildrenOn = DispelOffRow
        end





        local function Join(parts) return table.concat(parts, " \194\183 ") end









        local function BuildDispelSettingsGroup(tools2)
            local group, parent = tools2.group, tools2.parent




            local enableCb = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Dispel Overlay"], db, "dispelOverlayEnabled", function()
                ApplyDispelSettings()
                tools2.refreshStates()
            end), 30)

            enableCb.keepEnabled = true
            GreyWithPage(tools2)
            local dispelIndicatorDropdown = group:AddWidget(GUI:CreateDropdown(parent, L["Dispellable"], dispelIndicatorOptions, db, "dispelOverlayDispelType", function()
                OnDispelTypeChanged()
            end), 55)
            dispelIndicatorDropdown.tooltip = "|cffffffff" .. L["By Me"] .. ":|r " .. L["debuffs your current spec can remove."]
                .. "\n|cffffffff" .. L["All"] .. ":|r " .. L["every debuff that can be dispelled, including ones you can't remove."]



            local typeHead = group:AddWidget(GUI:CreateShowHideHeader(parent, L["Dispel Type"], db,
                { showOffWhen = function() return true end }), 24)
            typeHead.fullRow = true
            for _, t in ipairs(DISPEL_OVERLAY_TYPES) do
                local row = group:AddWidget(GUI:CreateShowHideRow(parent, L[t.name], db, nil, t.key, OnDispelTypeChanged), 26)
                row.tooltip = L[t.desc]
                row.fullRow = true
            end



            local overlayColorsLink = GUI:CreateDispelColorsPageLink(parent, 260)
            group:AddWidget(overlayColorsLink, (overlayColorsLink.layoutHeight or 16) + 2)
        end





        local function DispelSettingsSummary(d)
            if not d then return "" end
            local parts = {}
            local which = dispelIndicatorOptions[d.dispelOverlayDispelType]
            if which then parts[#parts + 1] = which end
            local hidden = 0
            for _, t in ipairs(DISPEL_OVERLAY_TYPES) do
                if d[t.key] then hidden = hidden + 1 end
            end
            if hidden > 0 then parts[#parts + 1] = format(L["Hiding %d"], hidden) end
            return Join(parts)
        end




        Add(tools.SectionControls(self.child), 24, "both")


        Add(GUI:CreateHeader(self.child, L["Content"]), 40, 1)
        local band = OpenSection(L["Settings"], "dispel_settings", 1, DispelSettingsSummary)
        BuildDispelSettingsGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })



        local pulse = band:AddWidget(GUI:CreateCheckbox(self.child, L["Pulse Overlay"], db, "dispelAnimate", ApplyDispelSettings), 30)
        pulse.fullRow = true
        CloseSection(band)


        local function BuildDispelIconGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            GreyWithPage(tools2)



            if not tools2.hoistToggle then
                group:AddWidget(GUI:CreateCheckbox(parent, L["Show Dispel Symbol"], db, "dispelShowIcon", function()
                    ApplyDispelSettings()
                    tools2.refreshStates()
                end), 30)
            end
            local iconSize = group:AddWidget(GUI:CreateSlider(parent, L["Symbol Size"], 10, 40, 1, db, "dispelIconSize", function()
                ApplyDispelSettings()
            end, function() DF:LightweightUpdateDispelOverlay() end, true), 55)
            iconSize.disableOn = DisableIfNoIcon

            local iconMax = group:AddWidget(GUI:CreateSlider(parent, L["Max Symbols"], 1, 5, 1, db, "dispelIconMax", function()
                ApplyDispelSettings()
            end), 55)
            iconMax.disableOn = DisableIfNoIcon
            iconMax.tooltip = L["How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."]
            local iconAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Symbol Opacity"], 0.1, 1.0, 0.1, db, "dispelIconAlpha", function()
                InvalidateCurves()
            end, function() DF:LightweightUpdateDispelOverlay() end, true), 55)
            iconAlpha.disableOn = DisableIfNoIcon
            local iconPos = group:AddWidget(GUI:CreateDropdown(parent, L["Symbol Position"], iconPositions, db, "dispelIconPosition", function()
                ApplyDispelSettings()
            end), 55)
            iconPos.disableOn = DisableIfNoIcon
            local iconOffsetX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -50, 50, 1, db, "dispelIconOffsetX", function()
                ApplyDispelSettings()
            end, function() DF:LightweightUpdateDispelOverlay() end, true), 55)
            iconOffsetX.disableOn = DisableIfNoIcon
            local iconOffsetY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -50, 50, 1, db, "dispelIconOffsetY", function()
                ApplyDispelSettings()
            end, function() DF:LightweightUpdateDispelOverlay() end, true), 55)
            iconOffsetY.disableOn = DisableIfNoIcon
        end





        local function DispelIconSummary(d)
            if not d then return "" end
            local parts = {}
            local size = tonumber(d.dispelIconSize)
            if size then parts[#parts + 1] = format("%dpx", math.floor(size)) end

            local max = tonumber(d.dispelIconMax) or 1
            if max > 1 then parts[#parts + 1] = format("x%d", max) end
            local pos = iconPositions[d.dispelIconPosition]
            if pos then parts[#parts + 1] = pos end
            local x, y = tonumber(d.dispelIconOffsetX) or 0, tonumber(d.dispelIconOffsetY) or 0
            if x ~= 0 or y ~= 0 then parts[#parts + 1] = format("%d, %d", x, y) end
            local a = tonumber(d.dispelIconAlpha)
            if a and a < 1 then parts[#parts + 1] = format("%s %.2f", L["Alpha"], a) end
            return Join(parts)
        end





        Add(GUI:CreateHeader(self.child, L["Appearance"]), 40, 2)
        local band = OpenSection(L["Dispel Symbol"], "dispel_symbol", 2, DispelIconSummary, DispelOffRow, nil,
            BuildDispelIconGroup, {
                db = db, key = "dispelShowIcon", label = L["Show Dispel Symbol"],
                isOn = function(d) return d.dispelShowIcon ~= false end,
                disableOn = DispelOffRow,
                onChanged = OnDispelCardTick,
            })
        BuildDispelIconGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)


        local function BuildDispelBorderGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            GreyWithPage(tools2)

            if not tools2.hoistToggle then
                group:AddWidget(GUI:CreateCheckbox(parent, L["Show Border"], db, "dispelShowBorder", function()
                    ApplyDispelSettings()
                    tools2.refreshStates()
                end), 30)
            end
            local borderSize = group:AddWidget(GUI:CreateSlider(parent, L["Border Thickness"], 1, 6, 1, db, "dispelBorderSize", function()
                ApplyDispelSettings()
            end, function() DF:LightweightUpdateDispelOverlay() end, true), 55)
            borderSize.disableOn = DisableIfNoBorder
            local borderInset = group:AddWidget(GUI:CreateSlider(parent, L["Border Inset"], -4, 4, 1, db, "dispelBorderInset", function()
                ApplyDispelSettings()
            end, function() DF:LightweightUpdateDispelOverlay() end, true), 55)
            borderInset.disableOn = DisableIfNoBorder
            borderInset.tooltip = L["How far inside the frame edge the dispel border sits. Negative values push it outward, ringing the frame rather than hugging it."]
            local borderAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Border Opacity"], 0.1, 1.0, 0.1, db, "dispelBorderAlpha", function()
                InvalidateCurves()
            end, function() DF:LightweightUpdateDispelOverlay() end, true), 55)
            borderAlpha.disableOn = DisableIfNoBorder
        end





        local function DispelBorderSummary(d)
            if not d then return "" end
            local parts = {}
            local size = tonumber(d.dispelBorderSize)
            if size then parts[#parts + 1] = format("%dpx", math.floor(size)) end
            local inset = tonumber(d.dispelBorderInset)
            if inset and inset ~= 0 then parts[#parts + 1] = format("%s %d", L["Inset"], inset) end
            local a = tonumber(d.dispelBorderAlpha)
            if a and a < 1 then parts[#parts + 1] = format("%s %.2f", L["Alpha"], a) end
            return Join(parts)
        end



        local band = OpenSection(L["Border"], "dispel_border", 2, DispelBorderSummary, DispelOffRow, nil,
            BuildDispelBorderGroup, {
                db = db, key = "dispelShowBorder", label = L["Show Border"],
                isOn = function(d) return d.dispelShowBorder ~= false end,
                disableOn = DispelOffRow,
                onChanged = OnDispelCardTick,
            })
        BuildDispelBorderGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)





        local function BuildDispelGradientGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            GreyWithPage(tools2)

            if not tools2.hoistToggle then
                group:AddWidget(GUI:CreateCheckbox(parent, L["Show Gradient"], db, "dispelShowGradient", function()
                    ApplyDispelSettings()
                    tools2.refreshStates()
                end), 30)
            end
            local gradStyle = group:AddWidget(GUI:CreateDropdown(parent, L["Gradient Position"], gradientStyles, db, "dispelGradientStyle", function()
                tools2.refreshStates()
                ApplyDispelSettings()
            end), 55)
            gradStyle.disableOn = DisableIfNoGradient
            gradStyle.tooltip = L["Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."]
            local onHealthCheck = group:AddWidget(GUI:CreateCheckbox(parent, L["Show On Current Health Only"], db, "dispelGradientOnCurrentHealth", function()
                ApplyDispelSettings()
            end), 30)
            onHealthCheck.hideOn = function(d) return d.dispelGradientStyle ~= "FULL" end
            onHealthCheck.disableOn = DisableIfNoGradient
            onHealthCheck.tooltip = L["Keeps the wash inside the filled part of the health bar, so it shrinks as the unit takes damage instead of covering the empty section too."]
            local gradSize = group:AddWidget(GUI:CreateSlider(parent, L["Gradient Size"], 0.1, 1.0, 0.1, db, "dispelGradientSize", function()
                ApplyDispelSettings()
            end, function() DF:LightweightUpdateDispelOverlay() end, true), 55)
            gradSize.disableOn = DisableIfNoGradient
            local gradAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Gradient Opacity"], 0.1, 1.0, 0.1, db, "dispelGradientAlpha", function()
                InvalidateCurves()
            end, function() DF:InvalidateDispelColorCurve(); DF:LightweightUpdateDispelOverlay() end, true), 55)






            local dispelLevel = group:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(parent, L["Frame Level"], 0, 100, 1, db, "dispelOverlayFrameLevel", function()
                ApplyDispelSettings()
            end, function() DF:LightweightUpdateDispelOverlay() end, true)), 55)
            dispelLevel.tooltip = L["Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."]
            gradAlpha.disableOn = DisableIfNoGradient
            local blendDropdown = group:AddWidget(GUI:CreateDropdown(parent, L["Blend Mode"], blendModes, db, "dispelGradientBlendMode", function()
                ApplyDispelSettings()
            end), 55)
            blendDropdown.disableOn = DisableIfNoGradient


            local darkenCheck = group:AddWidget(GUI:CreateCheckbox(parent, L["Darken Behind Gradient"], db, "dispelGradientDarkenEnabled", function()
                tools2.refreshStates()
                ApplyDispelSettings()
            end), 30)
            darkenCheck.disableOn = DisableIfNoGradient
            darkenCheck.tooltip = L["Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."]
            local darkenAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Darken Amount"], 0.1, 1.0, 0.05, db, "dispelGradientDarkenAlpha", function()
                ApplyDispelSettings()
            end, function() DF:LightweightUpdateDispelOverlay() end, true), 55)


            darkenAlpha.disableOn = function(d)
                return d.dispelShowGradient == false or not d.dispelGradientDarkenEnabled
            end
        end





        local function DispelGradientSummary(d)
            if not d then return "" end
            local parts = {}
            local style = gradientStyles[d.dispelGradientStyle]
            if style then parts[#parts + 1] = style end
            local a = tonumber(d.dispelGradientAlpha)
            if a and a < 1 then parts[#parts + 1] = format("%s %.2f", L["Alpha"], a) end
            if d.dispelGradientBlendMode == "ADD" then parts[#parts + 1] = L["Glow (ADD)"] end
            if d.dispelGradientDarkenEnabled then parts[#parts + 1] = L["Darken Behind Gradient"] end
            return Join(parts)
        end





        local band = OpenSection(L["Gradient"], "dispel_gradient", 2, DispelGradientSummary, DispelOffRow, nil,
            BuildDispelGradientGroup, {
                db = db, key = "dispelShowGradient", label = L["Show Gradient"],
                isOn = function(d) return d.dispelShowGradient ~= false end,
                disableOn = DispelOffRow,
                onChanged = OnDispelCardTick,
            })
        BuildDispelGradientGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)


        AddSpace(GUI.Space.block, "both")
        Add(GUI:CreateSeeAlso(self.child, {
            {pageId = "auras_debuffs", label = L["Debuff Bar"]},
            {pageId = "indicators_highlights", label = L["Highlights"]},
        }), 30, "both")
    end)
    



    CreateCategory("profiles", L["Profiles"])
    



    local pageAutoProfiles = CreateSubTab("profiles", "profiles_auto", L["Auto Layouts"])
    BuildPage(pageAutoProfiles, function(self, db, Add, AddSpace)
        if DF.AutoProfilesUI and DF.AutoProfilesUI.BuildPage then
            DF.AutoProfilesUI:BuildPage(GUI, self, db, Add, AddSpace)
        else
            Add(GUI:CreateHeader(self.child, L["Auto Layouts"]), 40, "both")
            Add(GUI:CreateLabel(self.child, L["Auto Layouts module not loaded."], 400), 30, "both")
        end
    end)
    

    local pageManage = CreateSubTab("profiles", "profiles_manage", L["Manage"])
    BuildPage(pageManage, function(self, db, Add, AddSpace, AddSyncPoint)
        local currentProfile = DF:GetCurrentProfile()
        local profiles = DF:GetProfiles()
        

        local currentSection = nil
        local function AddToSection(widget, col, colNum)
            widget.layoutCol = colNum or col
            table.insert(self.children, widget)
        end
        



        

        local currentGroup = GUI:CreateSettingsGroup(self.child, 280)
        currentGroup:AddWidget(GUI:CreateHeader(self.child, L["Current Profile"]), 40)
        currentGroup:AddWidget(GUI:CreateLabel(self.child, "|cff00ff00" .. currentProfile .. "|r", 240), 25)
        AddToSection(currentGroup, nil, 1)
        

        local listGroup = GUI:CreateSettingsGroup(self.child, 280)
        listGroup:AddWidget(GUI:CreateHeader(self.child, L["Available Profiles"]), 40)
        


        local maxListHeight = 180
        local contentHeight = #profiles * 28 + 10
        local listHeight = math.min(contentHeight, maxListHeight)
        local listContainer = CreateFrame("Frame", nil, self.child, "BackdropTemplate")
        local listWidth = GUI:GroupInnerWidth(listGroup)
        listContainer:SetSize(listWidth, listHeight)
        GUI:CreateElementBackdrop(listContainer, { bgColor = {0, 0, 0, 0.3}, borderColor = {0.3, 0.3, 0.3, 1} })
        listGroup:AddWidget(listContainer, listHeight + 5)
        

        local profileScroll = CreateFrame("ScrollFrame", nil, listContainer, "ScrollFrameTemplate")
        profileScroll:SetPoint("TOPLEFT", 2, -2)
        profileScroll:SetPoint("BOTTOMRIGHT", -22, 2)
        
        GUI.StyleScrollBar(profileScroll)






        local rightInset = 22
        if contentHeight <= maxListHeight and profileScroll.ScrollBar then
            profileScroll.ScrollBar:Hide()
            profileScroll:SetPoint("BOTTOMRIGHT", -4, 2)
            rightInset = 4
        end


        local profileScrollChild = CreateFrame("Frame", nil, profileScroll)
        profileScrollChild:SetSize(listWidth - 2 - rightInset, contentHeight)
        profileScroll:SetScrollChild(profileScrollChild)
        

        local py = -3
        for i, p in ipairs(profiles) do








            local btn = CreateFrame("Button", nil, profileScrollChild, "BackdropTemplate")
            btn:SetPoint("TOPLEFT", 2, py)
            btn:SetPoint("TOPRIGHT", -2, py)
            DF.GUI:StyleButton(btn, {
                height = 24,
                text = p, font = "DFFontHighlightSmall",
            })
            btn:SetActive(p == currentProfile)
            btn:SetScript("OnClick", function() 
                DF:SetProfile(p) 

                if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
            end)
            py = py - 28
        end
        
        AddToSection(listGroup, nil, 1)
        

        local createGroup = GUI:CreateSettingsGroup(self.child, 280)
        createGroup:AddWidget(GUI:CreateHeader(self.child, L["Create New Profile"]), 40)
        
        local input = GUI:CreateInput(self.child, L["Profile Name"], 240)
        createGroup:AddWidget(input, 50)
        

        local btnRow = CreateFrame("Frame", nil, self.child)
        btnRow:SetSize(240, 28)
        
        local createBtn = GUI:CreateButton(self.child, L["Create Empty"], 115, 24, function()
            local text = input.EditBox:GetText()
            if not text or text == "" then
                DF:Err("Please enter a profile name.")
                return
            end
            DF:SetProfile(text) 
            input.EditBox:SetText("")

            if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
        end)
        createBtn:SetParent(btnRow)
        createBtn:SetPoint("LEFT", 0, 0)
        
        local dupeBtn = GUI:CreateButton(self.child, L["Duplicate Current"], 115, 24, function()
            local text = input.EditBox:GetText()
            if not text or text == "" then
                DF:Err("Please enter a name for the duplicated profile.")
                return
            end
            if DF:DuplicateProfile(text) then
                input.EditBox:SetText("")

                if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
            end
        end)
        dupeBtn:SetParent(btnRow)
        dupeBtn:SetPoint("LEFT", createBtn, "RIGHT", 10, 0)
        
        createGroup:AddWidget(btnRow, 32)
        AddToSection(createGroup, nil, 1)
        



        

        local actionsGroup = GUI:CreateSettingsGroup(self.child, 280)
        actionsGroup:AddWidget(GUI:CreateHeader(self.child, L["Profile Actions"]), 40)
        
        actionsGroup:AddWidget(GUI:CreateIconButton(self.child, "delete", L["Delete Current Profile"], 240, 26, function()
            local p = DF:GetCurrentProfile()
            if p == "Default" then
                DF:Err("Cannot delete Default profile.")
                return
            end
            DF:ShowPopupAlert({
                title   = L["Delete Profile"],
                message = format(L["Delete profile '%s'?\n\nThis cannot be undone."], p),
                buttons = {
                    {
                        label = L["Delete"],
                        onClick = function()
                            DF:SetProfile("Default")
                            DF:DeleteProfile(p)
                            if GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                        end,
                    },
                    { label = L["Cancel"] },
                },
            })
        end, nil, "left"), 32)

        actionsGroup:AddWidget(GUI:CreateIconButton(self.child, "refresh", L["Reset Profile to Defaults"], 240, 26, function()
            DF:ShowPopupAlert({
                title   = L["Reset Profile to Defaults"],
                message = L["Reset current profile to defaults?\nEverything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts."],
                buttons = {
                    {
                        label = L["Reset"],
                        onClick = function()
                            DF:ResetFullProfile()

                            if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                        end,
                    },
                    { label = L["Cancel"] },
                },
            })
        end, nil, "left"), 32)
        
        AddToSection(actionsGroup, nil, 2)
        

        local copyGroup = GUI:CreateSettingsGroup(self.child, 280)
        copyGroup:AddWidget(GUI:CreateHeader(self.child, L["Copy Settings"]), 40)
        copyGroup:AddWidget(GUI:CreateLabel(self.child, L["Copy all settings between Party and Raid modes."], 240), 25)
        

        local function ConfirmCopyProfile(src, dest, message)
            DF:ShowPopupAlert({
                title   = L["Copy Settings"],
                message = message,
                buttons = {
                    {
                        label = L["Copy"],
                        onClick = function()
                            DF:CopyProfile(src, dest)

                            if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                        end,
                    },
                    { label = L["Cancel"] },
                },
            })
        end

        copyGroup:AddWidget(GUI:CreateIconButton(self.child, "chevron_right", L["Party to Raid"], 240, 26, function()
            ConfirmCopyProfile("party", "raid",
                L["Copy Party settings to Raid?\n\nThis will overwrite all Raid settings with your current Party settings."])
        end, nil, "left"), 32)

        copyGroup:AddWidget(GUI:CreateIconButton(self.child, "chevron_right", L["Raid to Party"], 240, 26, function()
            ConfirmCopyProfile("raid", "party",
                L["Copy Raid settings to Party?\n\nThis will overwrite all Party settings with your current Raid settings."])
        end, nil, "left"), 32)
        
        AddToSection(copyGroup, nil, 2)
        

        local specGroup = GUI:CreateSettingsGroup(self.child, 280)
        specGroup:AddWidget(GUI:CreateHeader(self.child, L["Auto-Switch by Spec"]), 40)
        

        if not DandersFramesCharDB then 
            DandersFramesCharDB = { enableSpecSwitch = false, specProfiles = {} } 
        end
        
        local specEnableCb = specGroup:AddWidget(GUI:CreateCheckbox(self.child, L["Enable Spec Auto-Switch"], DandersFramesCharDB, "enableSpecSwitch"), 30)
        specEnableCb.keepEnabled = true


        specGroup.disableChildrenOn = function() return not (DandersFramesCharDB and DandersFramesCharDB.enableSpecSwitch) end

        local numSpecs = GetNumSpecializations and GetNumSpecializations() or 0
        if numSpecs > 0 then

            local pList = { [""]= L["None"] }
            for _, p in ipairs(profiles) do 
                pList[p] = p 
            end
            
            if not DandersFramesCharDB.specProfiles then 
                DandersFramesCharDB.specProfiles = {} 
            end
            
            for i = 1, numSpecs do
                local _, name = C_SpecializationInfo.GetSpecializationInfo(i)
                if name then
                    local specIdx = i




                    specGroup:AddWidget(GUI:CreateDropdown(self.child, name, pList, nil, nil, nil,
                        function() return DandersFramesCharDB.specProfiles[specIdx] or "" end,
                        function(v) DandersFramesCharDB.specProfiles[specIdx] = (v ~= "" and v) or nil end), 55)
                end
            end
        else
            specGroup:AddWidget(GUI:CreateLabel(self.child, L["Specialization data not available."], 240), 25)
        end
        
        AddToSection(specGroup, nil, 2)
        

        AddSpace(GUI.Space.block, "both")
        Add(GUI:CreateSeeAlso(self.child, {
            {pageId = "profiles_importexport", label = L["Import/Export"]},
        }), 30, "both")
    end)
    

    local pageImportExport = CreateSubTab("profiles", "profiles_importexport", L["Import/Export"])
    BuildPage(pageImportExport, function(self, db, Add, AddSpace, AddSyncPoint)

        self.exportCheckboxes = {}
        self.importCheckboxes = {}
        self.exportFrameTypes = {party = true, raid = true}
        self.importFrameTypes = {party = true, raid = true}
        


        local categoryOrder = {}
        for cat in pairs(DF.ExportCategoryInfo) do table.insert(categoryOrder, cat) end
        table.sort(categoryOrder, function(a, b)
            return (DF.ExportCategoryInfo[a].order or 99) < (DF.ExportCategoryInfo[b].order or 99)
        end)




        local scopeBanner = GUI:CreateInfoBanner(self.child, {
            tone = "info", dismissKey = "importexport_scope",
            text = L["Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."],
        })
        Add(scopeBanner, scopeBanner.layoutHeight or 44, "both")


        local function AddToSection(widget, col, colNum)
            widget.layoutCol = colNum or col
            table.insert(self.children, widget)
        end
        

        local function CreateSmallCheckbox(parent, label, initialChecked)
            local container = CreateFrame("Frame", nil, parent)
            container:SetSize(100, 18)
            
            local cb = CreateFrame("CheckButton", nil, container, "BackdropTemplate")
            cb:SetPoint("LEFT", 0, 0)
            GUI:StyleCheckButton(cb, { size = 14, checkSize = 8, themeRoot = parent })
            
            local txt = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            txt:SetPoint("LEFT", cb, "RIGHT", 4, 0)
            txt:SetText(label)
            txt:SetTextColor(0.85, 0.85, 0.85)
            cb.label = txt
            
            cb:SetChecked(initialChecked or false)
            
            container.checkbox = cb
            container.SetChecked = function(self, val) cb:SetChecked(val) end
            container.GetChecked = function(self) return cb:GetChecked() end
            container.Enable = function(self) cb:Enable(); container:SetAlpha(1) end
            container.Disable = function(self) cb:Disable(); container:SetAlpha(0.35) end
            
            return container
        end
        

        local function CreateSmallButton(parent, text, width)
            local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
            GUI:StyleButton(btn, { width = width, height = 20, text = text })
            btn.text = btn.Text
            return btn
        end
        



        



        local exportSettingsGroup = GUI:CreateSettingsGroup(self.child, 280)
        exportSettingsGroup:AddWidget(GUI:CreateHeader(self.child, L["What to Export"]), 40)
        

        local nameInput = GUI:CreateInput(self.child, L["Profile Name"], 240)
        local currentProfileName = (DF.db and DF.db.keys and DF.db.keys.profile) or "My Profile"
        nameInput.EditBox:SetText(currentProfileName)
        self.exportNameEdit = nameInput.EditBox
        exportSettingsGroup:AddWidget(nameInput, 50)
        

        local presetRow = CreateFrame("Frame", nil, self.child)
        presetRow:SetSize(240, 24)
        


        local presets = {
            {name = "All", x = 0, frameTypes = true, cats = categoryOrder},
            {name = "Look", x = 60, cats = {"bars", "auras", "dispel", "missingBuffs", "defensives", "targetedSpells", "targetedList", "text", "textDesigner", "icons", "other"}},
            {name = "Layout", x = 120, cats = {"position", "layout"}},
            {name = "None", x = 180, frameTypes = false, cats = {}},
        }
        
        for _, p in ipairs(presets) do
            local btn = CreateSmallButton(presetRow, L[p.name], 56)
            btn:SetPoint("LEFT", p.x, 0)
            btn:SetScript("OnClick", function()
                local sel = {}
                for _, c in ipairs(p.cats) do sel[c] = true end
                for cat, cb in pairs(self.exportCheckboxes) do cb:SetChecked(sel[cat] or false) end


                if p.frameTypes ~= nil and self.exportFrameTypeBoxes then
                    for ft, box in pairs(self.exportFrameTypeBoxes) do
                        box:SetChecked(p.frameTypes)
                        self.exportFrameTypes[ft] = p.frameTypes
                    end
                    if self.UpdateExportCategoryState then self.UpdateExportCategoryState() end
                end
            end)
        end
        exportSettingsGroup:AddWidget(presetRow, 28)
        


        exportSettingsGroup:AddWidget(GUI:CreateLabel(self.child, L["Export for"], 240), 22)
        local ftRow = CreateFrame("Frame", nil, self.child)
        ftRow:SetSize(240, 20)
        
        local partyExp = CreateSmallCheckbox(ftRow, L["Party"], true)
        partyExp:SetPoint("LEFT", 0, 0)
        partyExp.checkbox:SetScript("OnClick", function(s)
            self.exportFrameTypes.party = s:GetChecked()
            if self.UpdateExportCategoryState then self.UpdateExportCategoryState() end
        end)
        
        local raidExp = CreateSmallCheckbox(ftRow, L["Raid"], true)
        raidExp:SetPoint("LEFT", 80, 0)
        raidExp.checkbox:SetScript("OnClick", function(s)
            self.exportFrameTypes.raid = s:GetChecked()
            if self.UpdateExportCategoryState then self.UpdateExportCategoryState() end
        end)
        self.exportFrameTypeBoxes = {party = partyExp, raid = raidExp}
        exportSettingsGroup:AddWidget(ftRow, 24)
        

        exportSettingsGroup:AddWidget(GUI:CreateLabel(self.child, L["Settings to include"], 240), 22)
        for _, cat in ipairs(categoryOrder) do
            local info = DF.ExportCategoryInfo[cat]
            local catRow = CreateFrame("Frame", nil, self.child)
            catRow:SetSize(240, 18)
            
            local cb = CreateSmallCheckbox(catRow, L[info.name], true)
            cb:SetPoint("LEFT", 0, 0)
            self.exportCheckboxes[cat] = cb
            exportSettingsGroup:AddWidget(catRow, 20)
        end
        


        self.UpdateExportCategoryState = function()
            local enabled = self.exportFrameTypes.party or self.exportFrameTypes.raid
            for _, cb in pairs(self.exportCheckboxes) do
                if enabled then cb:Enable() else cb:Disable() end
            end
        end

        AddToSection(exportSettingsGroup, nil, 1)
        

        local exportActionsGroup = GUI:CreateSettingsGroup(self.child, 280)
        exportActionsGroup:AddWidget(GUI:CreateHeader(self.child, L["Export"]), 40)
        

        exportActionsGroup:AddWidget(GUI:CreateIconButton(self.child, "upload", L["Generate Export String"], 240, 26, function()
            local selectedCats = {}
            local allSelected = true
            for _, cat in ipairs(categoryOrder) do
                if self.exportCheckboxes[cat]:GetChecked() then
                    table.insert(selectedCats, cat)
                else
                    allSelected = false
                end
            end
            if allSelected then selectedCats = nil end
            
            local profileName = self.exportNameEdit:GetText()
            if profileName == "" then profileName = nil end
            
            local str = DF:ExportProfile(selectedCats, self.exportFrameTypes, profileName)
            if str and self.exportEditBox then
                self.exportEditBox:SetText(str)
                self.exportEditBox:HighlightText()
                self.exportEditBox:SetFocus()
                DF:Say("Export generated.")
            elseif not str then
                DF:Err("Export failed - no string returned")
            end
        end), 32)
        

        local exportScrollContainer = GUI:CreateTextArea(self.child, { width = 240, height = 100 })
        self.exportEditBox = exportScrollContainer.EditBox

        exportActionsGroup:AddWidget(exportScrollContainer, 105)
        

        exportActionsGroup:AddWidget(GUI:CreateButton(self.child, L["Select All Text"], 240, 24, function()
            if self.exportEditBox then 
                self.exportEditBox:HighlightText()
                self.exportEditBox:SetFocus()
            end
        end), 28)
        
        AddToSection(exportActionsGroup, nil, 1)
        



        

        local importStringGroup = GUI:CreateSettingsGroup(self.child, 280)
        importStringGroup:AddWidget(GUI:CreateHeader(self.child, L["Import String"]), 40)
        

        local importScrollContainer = GUI:CreateTextArea(self.child, { width = 240, height = 80 })
        self.importEditBox = importScrollContainer.EditBox

        importStringGroup:AddWidget(importScrollContainer, 85)
        

        importStringGroup:AddWidget(GUI:CreateButton(self.child, L["Parse String"], 240, 26, function()
            if not self.importEditBox then return end
            local str = self.importEditBox:GetText()
            if not str or str == "" then
                DF:Err("Paste a string first.")
                return
            end
            
            local importData, errMsg = DF:ValidateImportString(str)
            if not importData then
                DF:Err(errMsg)
                if self.importInfoLabel then self.importInfoLabel:SetText("|cffff6666Error: " .. errMsg .. "|r") end
                return
            end
            
            self.parsedImportData = importData
            local info = DF:GetImportInfo(importData)
            
            if self.importInfoLabel then
                self.importInfoLabel:SetText(string.format("|cff00ff00" .. L["OK"] .. "|r v%s %s%s",
                    (tostring(info.version):gsub("^[vV]", "")),
                    info.hasParty and L["[Party]"] or "",
                    info.hasRaid and L["[Raid]"] or ""))
            end
            
            if self.importNameEdit and info.profileName then
                self.importNameEdit:SetText(info.profileName)
            end
            
            if self.createNewProfileCheck then
                self.createNewProfileCheck:Enable()
                self.createNewProfileCheck:SetChecked(true)
            end
            
            local availableCats = {}
            for _, cat in ipairs(info.detectedCategories) do availableCats[cat] = true end
            
            for cat, cb in pairs(self.importCheckboxes) do
                if availableCats[cat] then cb:Enable(); cb:SetChecked(true)
                else cb:Disable(); cb:SetChecked(false) end
            end
            
            if self.importPartyCheck then
                if info.hasParty then self.importPartyCheck:Enable() else self.importPartyCheck:Disable() end
                self.importPartyCheck:SetChecked(info.hasParty)
            end
            if self.importRaidCheck then
                if info.hasRaid then self.importRaidCheck:Enable() else self.importRaidCheck:Disable() end
                self.importRaidCheck:SetChecked(info.hasRaid)
            end
            
            DF:Say("Parsed. Select options and Import.")
        end), 30)
        

        local infoLabel = self.child:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        infoLabel:SetWidth(240)
        infoLabel:SetJustifyH("LEFT")
        infoLabel:SetText("|cff888888" .. L["Paste string above, then Parse"] .. "|r")
        self.importInfoLabel = infoLabel
        
        local infoContainer = CreateFrame("Frame", nil, self.child)
        infoContainer:SetSize(240, 18)
        infoLabel:SetParent(infoContainer)
        infoLabel:SetPoint("LEFT", 0, 0)
        importStringGroup:AddWidget(infoContainer, 22)
        
        AddToSection(importStringGroup, nil, 2)
        


        local importSettingsGroup = GUI:CreateSettingsGroup(self.child, 280)
        importSettingsGroup:AddWidget(GUI:CreateHeader(self.child, L["What to Import"]), 40)
        

        local impNameInput = GUI:CreateInput(self.child, L["Profile Name"], 240)
        impNameInput.EditBox:SetText(L["Imported Profile"])
        self.importNameEdit = impNameInput.EditBox
        importSettingsGroup:AddWidget(impNameInput, 50)
        

        local createNewRow = CreateFrame("Frame", nil, self.child)
        createNewRow:SetSize(240, 20)
        
        local createNewCheck = CreateSmallCheckbox(createNewRow, L["Create New Profile"], true)
        createNewCheck:SetPoint("LEFT", 0, 0)
        createNewCheck:Disable()
        self.createNewProfileCheck = createNewCheck
        importSettingsGroup:AddWidget(createNewRow, 24)
        

        importSettingsGroup:AddWidget(GUI:CreateLabel(self.child, L["Import for"], 240), 22)
        local ftRowImp = CreateFrame("Frame", nil, self.child)
        ftRowImp:SetSize(240, 20)
        
        local partyImp = CreateSmallCheckbox(ftRowImp, L["Party"], false)
        partyImp:SetPoint("LEFT", 0, 0)
        partyImp:Disable()
        partyImp.checkbox:SetScript("OnClick", function(s) self.importFrameTypes.party = s:GetChecked() end)
        self.importPartyCheck = partyImp
        
        local raidImp = CreateSmallCheckbox(ftRowImp, L["Raid"], false)
        raidImp:SetPoint("LEFT", 80, 0)
        raidImp:Disable()
        raidImp.checkbox:SetScript("OnClick", function(s) self.importFrameTypes.raid = s:GetChecked() end)
        self.importRaidCheck = raidImp
        importSettingsGroup:AddWidget(ftRowImp, 24)
        

        importSettingsGroup:AddWidget(GUI:CreateLabel(self.child, L["Settings to include"], 240), 22)
        for _, cat in ipairs(categoryOrder) do
            local info = DF.ExportCategoryInfo[cat]
            local catRow = CreateFrame("Frame", nil, self.child)
            catRow:SetSize(240, 18)
            
            local cb = CreateSmallCheckbox(catRow, L[info.name], false)
            cb:SetPoint("LEFT", 0, 0)
            cb:Disable()
            self.importCheckboxes[cat] = cb
            importSettingsGroup:AddWidget(catRow, 20)
        end
        
        AddToSection(importSettingsGroup, nil, 2)
        

        local importActionsGroup = GUI:CreateSettingsGroup(self.child, 280)
        importActionsGroup:AddWidget(GUI:CreateHeader(self.child, L["Import"]), 40)
        

        importActionsGroup:AddWidget(GUI:CreateIconButton(self.child, "download", L["Import Selected"], 240, 26, function()
            if not self.parsedImportData then
                DF:Err("Parse a string first.")
                return
            end
            
            local selectedCats = {}
            for _, cat in ipairs(categoryOrder) do
                if self.importCheckboxes[cat]:GetChecked() then
                    table.insert(selectedCats, cat)
                end
            end
            
            if #selectedCats == 0 then
                DF:Err("Select at least one category.")
                return
            end
            
            local selectedFrameTypes = {
                party = self.importPartyCheck:GetChecked(),
                raid = self.importRaidCheck:GetChecked(),
            }
            
            if not selectedFrameTypes.party and not selectedFrameTypes.raid then
                DF:Err("Select Party or Raid.")
                return
            end
            
            local createNew = self.createNewProfileCheck and self.createNewProfileCheck:GetChecked()
            local profileName = self.importNameEdit and self.importNameEdit:GetText()
            if profileName == "" then profileName = nil end
            
            local confirmText
            if createNew then
                confirmText = L["Create new profile '"] .. (profileName or L["Imported Profile"]) .. L["'?\n\nThis will copy your current settings, then apply the selected import categories on top."]
            else
                local currentProfile = DF:GetCurrentProfile() or "Default"
                confirmText = L["Import settings into current profile?\n\n"] .. "|c" .. GUI:ToneHex("danger") .. L["WARNING: This will permanently overwrite settings in your '"] .. currentProfile .. L["' profile."] .. "|r\n\n" .. L["Tip: Check 'Create New Profile' to import without affecting your current settings."]
            end
            



            local importData = self.parsedImportData
            DF:ShowPopupAlert({
                title   = L["Import Profile"],
                message = confirmText,
                buttons = {
                    {
                        label = L["Import"],
                        onClick = function()
                            if not importData then return end




                            local ok, applied = pcall(DF.ApplyImportedProfile, DF, importData,
                                selectedCats, selectedFrameTypes, profileName, createNew)
                            if not ok then
                                DF:Err(L["Import failed. Please try again or check for errors."])
                            end




                            if ok and applied == true and GUI.RefreshCurrentPageAfterFullRefresh then
                                GUI.RefreshCurrentPageAfterFullRefresh()
                            elseif GUI.RefreshCurrentPage then
                                GUI:RefreshCurrentPage()
                            end
                        end,
                    },
                    { label = L["Cancel"] },
                },
            })
        end), 32)
        

        importActionsGroup:AddWidget(GUI:CreateIconButton(self.child, "close", L["Clear"], 240, 24, function()
            if self.importEditBox then self.importEditBox:SetText("") end
            if self.importInfoLabel then self.importInfoLabel:SetText("|cff888888" .. L["Paste string above, then Parse"] .. "|r") end
            if self.importNameEdit then self.importNameEdit:SetText(L["Imported Profile"]) end
            if self.createNewProfileCheck then self.createNewProfileCheck:Disable(); self.createNewProfileCheck:SetChecked(true) end
            for _, cb in pairs(self.importCheckboxes) do cb:SetChecked(false); cb:Disable() end
            if self.importPartyCheck then self.importPartyCheck:Disable(); self.importPartyCheck:SetChecked(false) end
            if self.importRaidCheck then self.importRaidCheck:Disable(); self.importRaidCheck:SetChecked(false) end
            self.parsedImportData = nil
        end), 28)
        
        AddToSection(importActionsGroup, nil, 2)
        

        AddSpace(GUI.Space.block, "both")
        Add(GUI:CreateSeeAlso(self.child, {
            {pageId = "profiles_manage", label = L["Manage Profiles"]},
            {pageId = DF.ChangedSettings.PAGE_ID, label = L["Changed Settings"]},
        }), 30, "both")
    end)










    local function BuildChangedSettings(self, Add, AddSpace, scope)
        local CS = DF.ChangedSettings





        local report, reason = CS:BuildReport(GUI, scope)
        local isGlobal = (scope == "global")
        local modeLabel = isGlobal and L["Global"]
            or (GUI.SelectedMode == "raid") and L["Raid"] or L["Party"]





        local cd = GUI.Colors.textDim
        local dimHex = format("%02x%02x%02x",
            math.floor(cd.r * 255), math.floor(cd.g * 255), math.floor(cd.b * 255))















        local arrow = GUI:InlineIcon("chevron_right", 10, cd)








        local function AddFootnote()
            AddSpace(GUI.Space.block, "both")
            Add(GUI:CreateLabel(self.child,
                L["Not everything is listed: a few controls and ordered lists are not tracked here."]),
                nil, "both")
        end


        local headerGroup = GUI:CreateSettingsGroup(self.child, 280)
        headerGroup:AddWidget(GUI:CreateHeader(self.child, L["Changed Settings"]), 40)

        if not report then



            headerGroup:AddWidget(GUI:CreateLabel(self.child,
                (reason == "combat") and L["This list can't be built during combat."]
                or L["Building the list of settings..."]), nil)



            Add(headerGroup, nil, "both")
            return
        end

        headerGroup:AddWidget(GUI:CreateLabel(self.child, isGlobal
            and L["Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."]
            or format(L["Showing %s settings in the current profile. Click a row to jump to the setting."],
                modeLabel)), nil)

        if report.count == 0 then
            headerGroup:AddWidget(GUI:CreateLabel(self.child, L["Everything is at its defaults."]), nil)
            Add(headerGroup, nil, "both")
            AddFootnote()
            return
        end

        headerGroup:AddWidget(GUI:CreateLabel(self.child,
            format(L["%d settings differ from defaults"], report.count)), nil)

        headerGroup:AddWidget(GUI:CreateIconButton(self.child, "content_copy", L["Copy as Text"], 240, 26, function()




            local fresh = CS:BuildReport(GUI, scope)
            DF:ShowPopupInput({
                title       = L["Changed Settings"],
                message     = L["Press Ctrl+A to select all, then Ctrl+C to copy"],
                text        = CS.BuildText(fresh, { modeLabel = modeLabel, version = DF.VERSION }),
                multiline   = true,
                readOnly    = true,
                cancelLabel = L["Close"],
            })
        end), 32)

        Add(headerGroup, nil, "both")


        for _, group in ipairs(report.groups) do
            local box = GUI:CreateSettingsGroup(self.child, 280)
            box:AddWidget(GUI:CreateHeader(self.child, group.label), 40)

            for _, row in ipairs(group.rows) do





                local rowBtn = CreateFrame("Button", nil, self.child, "BackdropTemplate")
                rowBtn:SetSize(260, 22)
                GUI:StyleButton(rowBtn, { height = 22, align = "left" })

                local value = rowBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                value:SetPoint("RIGHT", rowBtn, "RIGHT", -8, 0)

















                value:SetPoint("LEFT", rowBtn, "CENTER", 0, 0)
                value:SetJustifyH("RIGHT")
                value:SetWordWrap(false)
                value:SetText(format("%s %s|cff%s%s|r",
                    CS.FormatValue(row.current), arrow, dimHex, CS.FormatValue(row.default)))



                value:SetTextColor(GUI.Colors.text.r, GUI.Colors.text.g, GUI.Colors.text.b)

                local name = rowBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                name:SetPoint("LEFT", rowBtn, "LEFT", 8, 0)
                name:SetPoint("RIGHT", value, "LEFT", -10, 0)
                name:SetJustifyH("LEFT")
                name:SetWordWrap(false)
                name:SetText(row.label)
                local ct = GUI.Colors.text
                name:SetTextColor(ct.r, ct.g, ct.b)




                local where = group.label
                if row.section and row.section ~= "" then
                    where = where .. "  >  " .. row.section
                end
                rowBtn:HookScript("OnEnter", function(s)
                    GUI:ShowTooltip(s, { title = L["Show me"], lines = { where } })
                end)
                rowBtn:HookScript("OnLeave", function() GUI:HideTooltip() end)








                local tab, section, key = group.tab, row.section, row.key
                rowBtn:SetScript("OnClick", function()
                    DF.Search:NavigateToTab(tab, section, key)
                    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
                end)

                box:AddWidget(rowBtn, 24)
            end

            Add(box, nil, "both")
        end

        AddFootnote()
    end







    local pageChangedSettings = CreateSubTab("profiles", DF.ChangedSettings.PAGE_ID, L["Changed Settings"])
    if pageChangedSettings then pageChangedSettings.skipSearchIndex = true end
    BuildPage(pageChangedSettings, function(self, db, Add, AddSpace, AddSyncPoint)
        BuildChangedSettings(self, Add, AddSpace)
    end)

    local pageChangedGlobal = CreateSubTab("profiles", DF.ChangedSettings.GLOBAL_PAGE_ID, L["Changed Settings"])
    if pageChangedGlobal then pageChangedGlobal.skipSearchIndex = true end
    BuildPage(pageChangedGlobal, function(self, db, Add, AddSpace, AddSyncPoint)
        BuildChangedSettings(self, Add, AddSpace, "global")
    end)












    CreateCategory("debug", L["Debug"])




    local pageDebugConsole = CreateSubTab("debug", "debug_console", L["Console"])
    BuildPage(pageDebugConsole, function(self, db, Add, AddSpace, AddSyncPoint)


        local debugProxy = setmetatable({}, {
            __index = function(_, k)
                return DandersFramesDB_v2 and DandersFramesDB_v2.debug and DandersFramesDB_v2.debug[k]
            end,
            __newindex = function(_, k, v)
                if DandersFramesDB_v2 and DandersFramesDB_v2.debug then
                    DandersFramesDB_v2.debug[k] = v
                end
            end,
        })



        local currentSection = nil

        local function AddToSection(widget, height, col)
            Add(widget, height, col)
            if currentSection then
                currentSection:RegisterChild(widget)
            end
            return widget
        end




        local settingsSection = Add(GUI:CreateCollapsibleSection(self.child, L["Settings"], true), 36, "both")
        currentSection = settingsSection

        AddToSection(GUI:CreateCheckbox(self.child, L["Enable Debug Logging"], nil, nil, function()
            if DF.DebugConsole then DF.DebugConsole:RefreshDisplay() end
        end, function()
            return DandersFramesDB_v2 and DandersFramesDB_v2.debug and DandersFramesDB_v2.debug.enabled or false
        end, function(val)
            if DF.DebugConsole then
                DF.DebugConsole:SetEnabled(val)
            elseif DandersFramesDB_v2 and DandersFramesDB_v2.debug then
                DandersFramesDB_v2.debug.enabled = val
            end
        end), 28, "both")

        AddToSection(GUI:CreateCheckbox(self.child, L["Echo to Chat"], nil, nil, nil, function()
            return DandersFramesDB_v2 and DandersFramesDB_v2.debug and DandersFramesDB_v2.debug.chatEcho or false
        end, function(val)
            if DandersFramesDB_v2 and DandersFramesDB_v2.debug then
                DandersFramesDB_v2.debug.chatEcho = val
            end
        end), 28, "both")

        local logLevelOptions = {
            ["INFO"]  = L["Info (All)"],
            ["WARN"]  = L["Warnings + Errors"],
            ["ERROR"] = L["Errors Only"],
        }
        local logLevelDrop = GUI:CreateDropdown(self.child, L["Minimum Log Level"], logLevelOptions, debugProxy, "logLevel", function()
            if DF.DebugConsole then DF.DebugConsole:RefreshDisplay() end
        end)



        logLevelDrop.tooltip = L["Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."]
        AddToSection(logLevelDrop, 55, 1)

        AddToSection(GUI:CreateSlider(self.child, L["Max Log Entries"], 100, 10000, 100, debugProxy, "maxLines", function()
            if DF.DebugConsole then
                DF.DebugConsole:PruneLog()
                DF.DebugConsole:RefreshDisplay()
            end
        end), 55, 2)








        AddToSection(GUI:CreateSlider(self.child, L["Clear Log After (Days, 0 = Never)"],
            0, 30, 1, debugProxy, "logMaxAgeDays"), 55, 1)

        AddSyncPoint()




        local categoriesSection = Add(GUI:CreateCollapsibleSection(self.child, L["Logged Categories"], true), 36, "both")
        currentSection = categoriesSection

        AddToSection(GUI:CreateNote(self.child,
            L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."],
            { width = 540 }), 36, "both")

        local function CollectAllCategories()
            local set = {}
            if DF.DebugConsole then
                for _, g in ipairs(DF.DebugConsole:GetCategoryGroups()) do
                    for _, cat in ipairs(g.categories) do
                        set[cat.key] = true
                    end
                end
                for cat in pairs(DF.DebugConsole:GetKnownCategories()) do
                    set[cat] = true
                end
            end
            return set
        end


        self.filterRows = {}
        local function RefreshAllRows()
            for _, row in pairs(self.filterRows) do
                if row.RefreshState then row:RefreshState() end
            end
            if DF.DebugConsole then DF.DebugConsole:RefreshDisplay() end
        end

        local function SetAllFilters(value)
            if not (DandersFramesDB_v2 and DandersFramesDB_v2.debug) then return end
            local filters = DandersFramesDB_v2.debug.filters
            for cat in pairs(CollectAllCategories()) do
                filters[cat] = value
            end
            RefreshAllRows()
        end

        local filterBtnRow = GUI:CreateButtonRow(self.child, {
            { label = L["All"],  width = 60, onClick = function() SetAllFilters(true) end },
            { label = L["None"], width = 60, onClick = function() SetAllFilters(false) end },



            { label = L["Default"], width = 80,
              onClick = function()
                  if DF.DebugConsole and DF.DebugConsole:ApplyDefaultFilters() then
                      RefreshAllRows()
                  end
              end,
              tooltip = {
                  title = L["Default"],
                  lines = {
                      L["Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."],
                      L["Enable those only while reproducing a layout or sorting bug."],
                  },
              } },
        }, { height = 22 })

        AddToSection(filterBtnRow, 28, "both")




        local GROUP_HEADING_COLOR = { r = 0.93, g = 0.65, b = 0.37 }

        if DF.DebugConsole then
            local groups = DF.DebugConsole:GetCategoryGroups()
            for _, group in ipairs(groups) do
                local groupLabel = L[group.name] or group.name
                AddToSection(GUI:CreateLabel(self.child, groupLabel, 540, GROUP_HEADING_COLOR), 22, "both")
                for _, cat in ipairs(group.categories) do









                    local row = GUI:CreateDebugCategoryRow(self.child, cat.key,
                        L[cat.desc] or cat.desc, 540, cat.noisy)
                    self.filterRows[cat.key] = row
                    AddToSection(row, 28, "both")
                end
            end


            local registered = DF.DebugConsole:GetRegisteredCategorySet()
            local known = DF.DebugConsole:GetKnownCategories()
            local extras = {}
            for cat in pairs(known) do
                if not registered[cat] then
                    tinsert(extras, cat)
                end
            end
            if #extras > 0 then
                table.sort(extras)
                AddToSection(GUI:CreateLabel(self.child, L["Discovered"], 540, GROUP_HEADING_COLOR), 22, "both")
                for _, cat in ipairs(extras) do
                    local row = GUI:CreateDebugCategoryRow(self.child, cat, nil, 540)
                    self.filterRows[cat] = row
                    AddToSection(row, 28, "both")
                end
            end
        end

        AddSyncPoint()




        local logSection = Add(GUI:CreateCollapsibleSection(self.child, L["Live Log"], true), 36, "both")
        currentSection = logSection


        local entryCountLabel = GUI:CreateLabel(self.child, "", 540)
        local function UpdateEntryCount()
            local count = DF.DebugConsole and DF.DebugConsole:GetLogEntryCount() or 0

            entryCountLabel:SetText(format(L["Log entries: %d"], count))
        end
        UpdateEntryCount()
        AddToSection(entryCountLabel, 20, "both")















        local function ShowExportChunk(chunks, i)
            local isLast = i >= #chunks
            DF:ShowPopupInput({
                title       = (#chunks > 1)
                    and format(L["Debug Log Export (part %d of %d)"], i, #chunks)
                    or L["Debug Log Export (Filtered)"],
                message     = L["Press Ctrl+A to select all, then Ctrl+C to copy"],
                text        = chunks[i],
                multiline   = true,
                readOnly    = isLast,
                acceptLabel = (not isLast) and L["Next Part"] or nil,
                onAccept    = (not isLast) and function()



                    C_Timer.After(0, function() ShowExportChunk(chunks, i + 1) end)
                end or nil,
                cancelLabel = L["Close"],
            })
        end
        local function CopyLogToClipboard()
            if not DF.DebugConsole then return end
            ShowExportChunk(DF.DebugConsole:GetExportChunks(), 1)
        end

        local actionRow = GUI:CreateButtonRow(self.child, {
            { label = L["Refresh"], width = 100, onClick = function()
                if DF.DebugConsole then
                    DF.DebugConsole:RefreshDisplay()
                    UpdateEntryCount()
                end
            end },
            { label = L["Clear Log"], width = 100, onClick = function()
                if DF.DebugConsole then
                    DF.DebugConsole:ClearLog()
                    UpdateEntryCount()
                end
            end },
            { label = L["Copy to Clipboard"], width = 140, onClick = CopyLogToClipboard },
        })

        AddToSection(actionRow, 32, "both")


        local logScrollContainer = GUI:CreateTextArea(self.child, {
            width = 540, height = 480,

            onTextChanged = function(_, userInput)
                if userInput and DF.DebugConsole then
                    DF.DebugConsole:RefreshDisplay()
                end
            end,
        })
        local logEditBox = logScrollContainer.EditBox

        AddToSection(logScrollContainer, 485, "both")


        if DF.DebugConsole then
            DF.DebugConsole:SetLiveEditBox(logEditBox)
            DF.DebugConsole:RefreshDisplay()
            UpdateEntryCount()
        end


        self:SetScript("OnHide", function()
            if DF.DebugConsole then
                DF.DebugConsole:SetLiveEditBox(nil)
            end
        end)

        AddSyncPoint()




        local scriptSection = Add(GUI:CreateCollapsibleSection(self.child, L["Script Runner"], true), 36, "both")
        currentSection = scriptSection

        local scriptScrollContainer = GUI:CreateTextArea(self.child, {
            width = 540, height = 120,
            text = (DandersFramesDB_v2 and DandersFramesDB_v2.debug
                    and DandersFramesDB_v2.debug.lastScript) or nil,
            onTextChanged = function(text, userInput)
                if userInput and DandersFramesDB_v2 and DandersFramesDB_v2.debug then
                    DandersFramesDB_v2.debug.lastScript = text
                end
            end,
        })
        local scriptEditBox = scriptScrollContainer.EditBox

        AddToSection(scriptScrollContainer, 125, "both")

        local scriptStatusLabel = GUI:CreateLabel(self.child, "", 540)
        AddToSection(scriptStatusLabel, 20, "both")





        local function SetScriptStatus(text, tone)
            if tone then
                scriptStatusLabel:SetText("|c" .. GUI:ToneHex(tone) .. text .. "|r")
            else
                scriptStatusLabel:SetText(text)
            end
        end

        AddToSection(GUI:CreateButton(self.child, L["Run Script"], 540, 26, function()
            local code = scriptEditBox:GetText()
            if not code or code == "" then
                SetScriptStatus(L["No script to run."])
                return
            end
            local fn, err = loadstring(code)
            if not fn then
                SetScriptStatus(format(L["Error: %s"], tostring(err)), "danger")
                DF:DebugError("SCRIPT", "Compile error: %s", tostring(err))
                return
            end
            local ok, result = pcall(fn)
            if ok then
                if result ~= nil then
                    SetScriptStatus(format(L["Result: %s"], tostring(result)), "info")
                else
                    SetScriptStatus(L["Script executed successfully."], "success")
                end
            else
                SetScriptStatus(format(L["Runtime: %s"], tostring(result)), "danger")
                DF:DebugError("SCRIPT", "Runtime error: %s", tostring(result))
            end
        end), 32, "both")

        currentSection = nil
    end)

end
