local addonName, UF = ...
























local DF = DandersFrames
if not DF then return end

UF.DB_VERSION = 1

UF.GlobalDefaults = {
}








UF.TestDefaults = {


    showPlayer = true, showTarget = true, showTargetTarget = true,
    showFocus = true, showFocusTarget = true, showPet = true,

    classification = "elite",
    reaction = "hostile",

    testAnimateHealth = false,
    fixedHealth = false,
    healthPercent = 75,

    testShowAbsorbs = true,
    testShowHealPrediction = true,
    showCastBars = true,
    showClassPower = true,

    testShowAuras = true,
    testBuffCount = 2,
    testDebuffCount = 2,



    testShowAuraDesigner = true,

    testShowStatusIcons = true,
    showRaidTarget = true,
    showLeader = true,
    showCombat = true,

    testShowLabels = true,

    testShowSelection = false,
    testShowAggro = false,
}


local COMMON = {
    source = "DF",
    frameScale = 1.0,
    missingBuffIconEnabled = false,

    leaderIconEnabled = false,
    readyCheckIconEnabled = false,
    summonIconEnabled = false,
    resurrectionIconEnabled = false,
    phasedIconEnabled = false,
    raidRoleIconEnabled = false,
    roleIconShowTank = false,
    roleIconShowHealer = false,
    roleIconShowDPS = false,
    defensiveIconEnabled = false,
    dispelOverlayEnabled = false,

    visAlways = true,
    visCombat = false, visNoCombat = false, visGroup = false, visSolo = false,
    visInstance = false, visHasTarget = false, visHasEnemyTarget = false,
    visHidePetBattle = true,
    visHideVehicle = false, visHideMounted = false, visHideSkyriding = false,
    visParty = false, visRaid = false, visResting = false, visHideResting = false,
}












local BAR = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist"
local FONT = "DF Roboto SemiBold"
















local function HealthPowerRing(thickness, mirrored)
    if mirrored then
        return { thickness = thickness, gap = 0, sections = {
            { bar = "HEALTH", coverage = "HALF", position = "RIGHT", reverse = true },
            { bar = "POWER", coverage = "HALF", position = "LEFT" },
        } }
    end
    return { thickness = thickness, gap = 0, sections = {
        { bar = "HEALTH", coverage = "HALF", position = "LEFT" },
        { bar = "POWER", coverage = "HALF", position = "RIGHT", reverse = true },
    } }
end
UF.RING_DEFAULTS = {
    HealthPowerRing(16),
    { thickness = 5, gap = 0, sections = { { bar = "CLASSPOWER", coverage = "FULL", position = "TOP" } } },
}
local RING_SIZE_LARGE = 130
local RING_BY_UNIT = {
    player = { ringSize = RING_SIZE_LARGE, rings = UF.RING_DEFAULTS },
    target = { ringSize = RING_SIZE_LARGE, rings = { HealthPowerRing(16, true) } },
    focus  = { ringSize = RING_SIZE_LARGE, rings = { HealthPowerRing(16) } },
}

local ELEMENTS = {

    frameStyle = "BARS",
    ringSize = 64,
    rings = { HealthPowerRing(8) },

    ringPortrait3D = "COVER",

    ringTextDesignerPreset = UF.RING_TEXT_PRESET,


    ringShowShieldOnHealth = true,
    ringShowHealAbsorbOnHealth = true,
    ringShowIncomingOnHealth = true,


    castbarEnabled = false,
    castbarHideIdle = true,
    castbarLatency = false,
    castbarEmpower = true,
    castbarKickTick = true,
    castbarPriorityHighlight = false,
    castbarMatchWidth = true,
    castbarWidth = 220,
    castbarHeight = 18,
    castbarDetached = false,
    castbarSide = "BOTTOM",
    castbarGap = 2,
    castbarX = 0,
    castbarY = 0,
    castbarTexture = BAR,
    castbarBgTexture = BAR,
    castbarBgColor = { r = 0, g = 0, b = 0, a = 0.6 },
    castbarReverse = false,
    castbarSpark = true,
    castbarColor = { r = 1, g = 0.7, b = 0 },
    castbarNonInterruptibleColor = { r = 0.6, g = 0.6, b = 0.6 },
    castbarChannelColor = { r = 0.3, g = 0.7, b = 1 },
    castbarFailedColor = { r = 0.9, g = 0.2, b = 0.2 },
    castbarKickNotReadyColor = { r = 0.9, g = 0.4, b = 0.1 },
    castbarClassColor = false,
    castbarPriorityHighlightColor = { r = 1, g = 0.55, b = 0.1 },
    castbarShowIcon = true,
    castbarIconSide = "LEFT",
    castbarIconSize = 0,
    castbarBorderEnabled = true,
    castbarBorderSize = 1,
    castbarBorderColor = { r = 0, g = 0, b = 0, a = 1 },
    castbarShowSpell = true,
    castbarSpellFont = FONT,
    castbarSpellFontSize = 11,
    castbarSpellOutline = "OUTLINE",
    castbarSpellAnchor = "LEFT",
    castbarSpellX = 4,
    castbarSpellY = 0,
    castbarSpellColor = { r = 1, g = 1, b = 1 },
    castbarShowTimer = true,
    castbarTimerFormat = "REMAINING",
    castbarTimerDecimals = 1,
    castbarTimerFont = FONT,
    castbarTimerFontSize = 10,
    castbarTimerOutline = "OUTLINE",
    castbarTimerAnchor = "RIGHT",
    castbarTimerX = -4,
    castbarTimerY = 0,
    castbarTimerColor = { r = 1, g = 1, b = 1 },
    castbarShowTarget = false,
    castbarTargetSep = " > ",


    classPowerEnabled = false,
    classPowerMode = "PIPS",
    classPowerHideEmpty = false,
    classPowerHideOOC = false,
    classPowerRunes = true,
    classPowerStagger = true,
    classPowerMatchWidth = true,
    classPowerWidth = 220,
    classPowerHeight = 6,
    classPowerGap = 2,
    classPowerDetached = false,
    classPowerPosition = "TOP",
    classPowerX = 0,
    classPowerY = 2,
    classPowerTexture = BAR,
    classPowerBg = { r = 0, g = 0, b = 0, a = 0.6 },
    classPowerColorMode = "CLASS",
    classPowerColor = { r = 1, g = 0.82, b = 0 },
    classPowerEmptyColor = { r = 0.15, g = 0.15, b = 0.15, a = 0.6 },
    classPowerChargedColor = { r = 0.4, g = 0.8, b = 1 },
    classPowerBorderEnabled = true,
    classPowerBorderSize = 1,
    classPowerBorderColor = { r = 0, g = 0, b = 0, a = 1 },


    portraitEnabled = false,
    portraitMode = "3D",
    portraitNpcMode = "3D",
    portraitDesatDead = true,
    portraitSide = "LEFT",
    portraitSize = 0,
    portraitX = 0,
    portraitY = 0,
    portraitAlpha = 1,
    portrait3DZoom = 1,
    portrait3DRotation = 0,
    portraitBgColor = { r = 0, g = 0, b = 0, a = 0.8 },
    portraitMirror = false,
    portraitShape = "SQUARE",
    oorPortraitAlpha = 0.2,
    oorCastBarAlpha = 0.5,
    portraitDimHover = false,
    portraitBorderEnabled = true,
    portraitBorderSize = 1,
    portraitBorderColor = { r = 0, g = 0, b = 0, a = 1 },


    restingIconEnabled = false,
    restingIconSize = 16,
    restingIconAnchor = "TOPLEFT",
    restingIconX = 0,
    restingIconY = 0,
    restingIconAnimate = true,

    restingIconGlow = false,

    restingIconGlowPortrait = true,
    pvpIconEnabled = false,
    pvpIconSize = 16,
    pvpIconAnchor = "TOPRIGHT",
    pvpIconX = 0,
    pvpIconY = 0,
    classificationEnabled = false,
    classificationStyle = "ICON",
    classificationSize = 16,
    classificationAnchor = "TOPRIGHT",
    classificationX = 0,
    classificationY = 0,





    classDragonEnabled = false,
    classDragonSize = 100,


    classDragonAnchor = "PORTRAIT",
    classDragonSide = "OUTER",
    classDragonX = 0,
    classDragonY = 0,
    classDragonTailX = 0,
    classDragonShowTail = true,
    classDragonElite = true,
    classDragonRare = true,
    classDragonRareElite = true,
    classDragonBoss = true,
    classDragonEliteColor = { r = 1, g = 0.80, b = 0.32 },
    classDragonRareColor = { r = 0.88, g = 0.90, b = 0.94 },
    classDragonRareEliteColor = { r = 0.45, g = 0.70, b = 1 },
    classDragonBossColor = { r = 0.95, g = 0.43, b = 0.28 },
    classBorderEnabled = false,
    classBorderSize = 2,





    resourceBarDetached = false,
    resourceBarDetachedMatchWidth = true,
    resourceBarDetachedWidth = 120,
    resourceBarDetachedHeight = 8,
    resourceBarDetachedAnchor = "BOTTOM",
    resourceBarDetachedX = 0,
    resourceBarDetachedY = -2,





    buffPurgeableEnabled = false,
    buffPurgeableBorderSize = 2,
    buffPurgeableBorderColor = { r = 1, g = 0.82, b = 0, a = 1 },


    combatIconBorderEnabled = false,
    combatIconBorderSize = 1,
    combatIconBorderColor = { r = 0, g = 0, b = 0, a = 1 },
}
for k, v in pairs(ELEMENTS) do COMMON[k] = v end




local function Detached(unit, edge, x, y)
    return { point = "CENTER", x = x, y = y,
             anchor = { target = "DandersFrames_UnitFrames:" .. unit, edge = edge,
                        align = "center", offsetX = 0, offsetY = 0 } }
end




local function BesideOuter(owner, x, y, reach)
    return { point = "CENTER", x = x, y = y,
             anchor = { target = "DandersFrames_UnitFrames:" .. owner .. ".outer", edge = "right",
                        align = "start", offsetX = 0, offsetY = 0,
                        fallback = { target = "DandersFrames_UnitFrames:" .. owner, edge = "right",
                                     align = "start", offsetX = reach, offsetY = 0 } } }
end





local ENEMY_AURAS = {
    showDebuffs = true,
    directDebuffShowAll = false,
    debuffFilterMine = true,
    debuffFilterBoss = false,
    debuffFilterRole = false,
    debuffFilterPriority = false,
    debuffFilterCrowdControl = false,
    debuffFilterDispellable = false,
    directBuffShowAll = true,
    directBuffOnlyMine = false,
    buffPurgeableEnabled = true,
}


















local AURA_SIZE, AURA_GAP = 22, 1



local OUTSIDE_FRAME_AURAS = {
    buffSize = AURA_SIZE, buffPaddingX = AURA_GAP, buffPaddingY = AURA_GAP,
    buffMax = 8, buffWrap = 8,
    debuffSize = AURA_SIZE, debuffPaddingX = AURA_GAP, debuffPaddingY = AURA_GAP,
    debuffMax = 5, debuffWrap = 5,


    buffOffsetX = 0, debuffOffsetX = 0,

    buffOffsetY = AURA_GAP, debuffOffsetY = -AURA_GAP,
}
local OUTSIDE_FRAME = { player = true, target = true, focus = true }





local BOSS_DEBUFF_SIZE = 40

local PER_UNIT = {
    player = {
        frameWidth = 220, frameHeight = 46,
        healthColorMode = "CLASS",
        resourceBarEnabled = true, resourceBarHeight = 6,



        resourceBarManaStripEnabled = true,
        showBuffs = false, showDebuffs = true,


        debuffAnchor = "BOTTOMRIGHT", debuffGrowth = "LEFT_DOWN",
        buffAnchor = "TOPRIGHT", buffGrowth = "LEFT_UP",
        oorEnabled = false,
        leaderIconEnabled = true, readyCheckIconEnabled = true, summonIconEnabled = true,
        resurrectionIconEnabled = true, phasedIconEnabled = true,
        roleIconShowTank = true, roleIconShowHealer = true, roleIconShowDPS = true,
        defensiveIconEnabled = true,
        dispelOverlayEnabled = true,
        textDesignerPreset = UF.TEXT_PRESET,
        position = { point = "CENTER", x = -280, y = -200 },




        castbarEnabled = true,
        castbarLatency = true,
        castbarDetached = true,
        castbarPosition = { point = "CENTER", x = 0, y = -250 },
        classPowerEnabled = true,
        classPowerPositionRecord = Detached("player", "top", -280, -175),
        portraitEnabled = true,
        restingIconEnabled = true,

        restingIconAnchor = "TOPRIGHT", restingIconX = 9, restingIconY = 5,
        pvpIconEnabled = true,
        combatIconEnabled = true,
    },
    target = {
        frameWidth = 220, frameHeight = 46,
        healthColorMode = "CLASS_REACTION",
        resourceBarEnabled = true, resourceBarHeight = 6,
        showBuffs = true,



        directDebuffShowAll = true,
        oorEnabled = true,
        rangeFadeEnabled = true,

        selectionHighlightMode = "NONE",
        textDesignerPreset = UF.TEXT_PRESET,
        position = { point = "CENTER", x = 280, y = -200 },
        castbarEnabled = true,
        castbarPosition = Detached("target", "bottom", 280, -234),
        portraitEnabled = true,
        pvpIconEnabled = true,
        classificationEnabled = true,
        classDragonEnabled = true,


        classDragonSize = 80,
    },
    targettarget = {
        frameWidth = 110, frameHeight = 24,
        healPredictionEnabled = false,
        healthColorMode = "CLASS_REACTION",
        resourceBarEnabled = false,
        showBuffs = false, showDebuffs = false,
        oorEnabled = true,
        rangeFadeEnabled = true,
        textDesignerPreset = UF.TEXT_PRESET_SMALL,






        position = BesideOuter("target", 496, -189, 2 + 46 + 1),
    },
    focus = {
        frameWidth = 180, frameHeight = 36,
        healthColorMode = "CLASS_REACTION",
        resourceBarEnabled = true, resourceBarHeight = 4,
        showBuffs = false,


        buffAnchor = "TOPLEFT", buffGrowth = "RIGHT_UP", buffWrap = 7,
        debuffAnchor = "BOTTOMLEFT", debuffGrowth = "RIGHT_DOWN",
        oorEnabled = true,
        rangeFadeEnabled = true,
        textDesignerPreset = UF.TEXT_PRESET,
        position = { point = "CENTER", x = -280, y = -300 },
        castbarEnabled = true,
        castbarHeight = 16,
        castbarPosition = Detached("focus", "bottom", -280, -328),
        portraitEnabled = true,
        classificationEnabled = true,
        classDragonEnabled = true,


        classDragonSize = 65,
    },




    focustarget = {
        frameWidth = 110, frameHeight = 24,
        healPredictionEnabled = false,
        healthColorMode = "CLASS_REACTION",
        resourceBarEnabled = false,
        showBuffs = false, showDebuffs = false,
        oorEnabled = true,
        rangeFadeEnabled = true,
        textDesignerPreset = UF.TEXT_PRESET_SMALL,
        position = BesideOuter("focus", -131, -294, 0),
    },
    pet = {
        frameWidth = 140, frameHeight = 30,
        healthColorMode = "CLASS",
        resourceBarEnabled = false,



        showBuffs = false, showDebuffs = true,
        debuffSize = AURA_SIZE, debuffPaddingX = AURA_GAP, debuffPaddingY = AURA_GAP,
        debuffMax = 4, debuffWrap = 4,
        debuffAnchor = "BOTTOMLEFT", debuffGrowth = "RIGHT_DOWN",
        debuffOffsetX = 0, debuffOffsetY = -AURA_GAP,
        oorEnabled = false,
        rangeFadeEnabled = true,
        textDesignerPreset = UF.TEXT_PRESET_SMALL,
        castbarHeight = 12,
        castbarPosition = Detached("pet", "bottom", -365, -265),



        position = { point = "CENTER", x = -365, y = -242 },


        happinessIconEnabled = true,
        happinessIconSize = 16,
        happinessIconAnchor = "OUTSIDE_RIGHT",
        happinessIconX = 2,
        happinessIconY = 0,
        happinessIconTooltip = true,

        happinessIconTrend = "LOSING",

        happinessIconHideHappy = false,



        happinessColorBorder = false,
        happinessColorName = false,
        happinessColorOnlyUnhappy = true,
    },
    boss = {
        frameWidth = 180, frameHeight = 40,
        healPredictionEnabled = false,
        healthColorMode = "CLASS_REACTION",
        resourceBarEnabled = true, resourceBarHeight = 4,
        showBuffs = false,


        debuffSize = BOSS_DEBUFF_SIZE, debuffPaddingX = AURA_GAP, debuffPaddingY = AURA_GAP,
        debuffMax = 4, debuffWrap = 4,
        debuffAnchor = "TOPLEFT", debuffGrowth = "LEFT_DOWN",
        debuffOffsetX = -AURA_GAP, debuffOffsetY = 0,
        buffSize = AURA_SIZE, buffPaddingX = AURA_GAP, buffPaddingY = AURA_GAP,
        buffMax = 4, buffWrap = 4,
        buffAnchor = "TOPRIGHT", buffGrowth = "RIGHT_DOWN",
        buffOffsetX = AURA_GAP, buffOffsetY = 0,


        oorEnabled = true,
        rangeFadeEnabled = true,
        textDesignerPreset = UF.TEXT_PRESET,
        position = { point = "CENTER", x = 480, y = 120 },
        castbarEnabled = true,
        castbarHeight = 14,
        classificationEnabled = true,











        classDragonSize = 80,




        bossGrowth = "DOWN",
        bossSpacing = 40,
        bossUnitsPerRow = 5,
        bossRowSpacing = 4,
        bossPreviewCount = true,
        bossPreviewNum = 5,
    },
}

local ENEMY = { target = true, focus = true, boss = true }




local HOSTILE_SHOWN = { target = true, targettarget = true, focus = true, focustarget = true, boss = true }

UF.UnitDefaults = {}
for _, unit in ipairs(UF.UNITS) do
    local t = {}
    for k, v in pairs(COMMON) do t[k] = v end
    if ENEMY[unit] then
        for k, v in pairs(ENEMY_AURAS) do t[k] = v end
    end
    if HOSTILE_SHOWN[unit] then t.aggroHighlightMode = "NONE" end
    if OUTSIDE_FRAME[unit] then
        for k, v in pairs(OUTSIDE_FRAME_AURAS) do t[k] = v end
    end
    for k, v in pairs(PER_UNIT[unit] or {}) do t[k] = v end
    for k, v in pairs(RING_BY_UNIT[unit] or {}) do t[k] = v end
    UF.UnitDefaults[unit] = t
end






if UF.Links and UF.Links.MirrorDefaults then
    UF.Links.MirrorDefaults(UF.UnitDefaults.player, UF.UnitDefaults.target, PER_UNIT.target,
        UF.Links.DEFAULT.elements)
end


UF.ProfileDefaults = { version = UF.DB_VERSION, global = {}, units = {} }
for _, unit in ipairs(UF.UNITS) do UF.ProfileDefaults.units[unit] = {} end




function UF.MigrateProfileTable(tbl)
    if type(tbl.global) ~= "table" then tbl.global = {} end
    if type(tbl.units) ~= "table" then tbl.units = {} end
    for _, unit in ipairs(UF.UNITS) do
        if type(tbl.units[unit]) ~= "table" then tbl.units[unit] = {} end
    end
    if type(tbl.version) ~= "number" or tbl.version < UF.DB_VERSION then
        tbl.version = UF.DB_VERSION
    end



    if not tbl.global.portraitSizeRelative then
        for _, unit in ipairs(UF.UNITS) do
            local u = tbl.units[unit]
            local old = tonumber(u.portraitSize)
            if old and old > 0 then
                local base = UF.UnitDefaults and UF.UnitDefaults[unit] or {}
                local fh = tonumber(u.frameHeight) or tonumber(base.frameHeight)
                    or tonumber(DF.PartyDefaults and DF.PartyDefaults.frameHeight) or 40
                local border = 0
                local on = u.portraitBorderEnabled
                if on == nil then on = base.portraitBorderEnabled end
                if on ~= false then
                    border = tonumber(u.portraitBorderSize) or tonumber(base.portraitBorderSize) or 1
                    if border < 1 then border = 1 end
                end
                u.portraitSize = old + 2 * border - fh
            end
        end
        tbl.global.portraitSizeRelative = true
    end

    for _, unit in ipairs(UF.UNITS) do
        local u = tbl.units[unit]
        for _, pair in ipairs({ { "castbarImportantGlow", "castbarPriorityHighlight" },
                                { "castbarImportantGlowColor", "castbarPriorityHighlightColor" } }) do
            if u[pair[1]] ~= nil then
                if u[pair[2]] == nil then u[pair[2]] = u[pair[1]] end
                u[pair[1]] = nil
            end
        end
    end


    if not tbl.global.ringTextPresetSplit then
        for _, unit in ipairs(UF.UNITS) do
            local u = tbl.units[unit]
            if u.frameStyle == "RING" and u.ringTextDesignerPreset == nil and u.textDesignerPreset ~= nil then
                u.ringTextDesignerPreset = u.textDesignerPreset
                u.textDesignerPreset = nil
            end
        end
        tbl.global.ringTextPresetSplit = true
    end


    if UF.Links and UF.Links.Ensure then UF.Links:Ensure(tbl) end
end

if DF.RegisterProfileRootTable then
    DF:RegisterProfileRootTable("unitframes", {
        defaults = UF.ProfileDefaults,
        migrate = UF.MigrateProfileTable,
        exportable = true,
        exportCategory = "unitframes",
    })
end
