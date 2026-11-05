





local DF = DandersFrames
local L = DF.L










DF.TestData = {
    units = {





















        {name = "Tankerino", class = "WARRIOR", role = "TANK", specID = 73, health = 1.0, maxHealth = 100000, absorb = 0.20, healAbsorb = 0, healPrediction = 0.15, status = nil, outOfRange = false, isLeader = true, raidTarget = 8, dispelType = nil, centerStatus = nil, isMainTank = true, isAFK = true, isPhased = false, inVehicle = false, isBGCarrier = false, isInCombat = true, reducedMaxPct = 0.20, showDefensive = false, showMissingBuff = false, showReadyCheck = false, showImportantDebuff = false},











        {name = "Healsworth", class = "PRIEST", role = "HEALER", specID = 257, health = 0.70, maxHealth = 85000, absorb = 0.20, healAbsorb = 0, healPrediction = 0.22, status = nil, outOfRange = false, isAssist = true, raidTarget = nil, dispelType = "Magic", centerStatus = "summon", isMainAssist = true, isAFK = false, isPhased = false, inVehicle = false, reducedMaxPct = 0, showMissingBuff = false},
















        {name = "Мишок", class = "MAGE", role = "DAMAGER", specID = 63, health = 0.60, maxHealth = 75000, absorb = 0, healAbsorb = 0.30, healPrediction = 0.15, status = nil, outOfRange = true, raidTarget = 1, dispelType = "Curse", centerStatus = nil, isAFK = false, isPhased = false, inVehicle = false, reducedMaxPct = 0, showDefensive = true, showMissingBuff = false, showReadyCheck = true},
        {name = "Alexandrosthegreat", class = "PALADIN", role = "DAMAGER", specID = 70, health = 0, maxHealth = 90000, absorb = 0, healAbsorb = 0, healPrediction = 0, status = "Dead", outOfRange = false, raidTarget = nil, dispelType = nil, centerStatus = "resurrect", isAFK = false, isPhased = false, inVehicle = false, reducedMaxPct = 0},










        {name = "Xx", class = "ROGUE", role = "DAMAGER", specID = 260, health = 0.30, maxHealth = 70000, absorb = 0.16, healAbsorb = 0.15, healPrediction = 0.25, status = nil, outOfRange = false, raidTarget = nil, dispelType = "Poison", centerStatus = nil, isAFK = false, isPhased = true, inVehicle = true, isBGCarrier = true, reducedMaxPct = 0.45, showPing = true},
    },








































    buffs = {
        {icon = "Interface\\Icons\\Spell_Holy_BlessingOfProtection", name = "Blessing of Protection", duration = 10, stacks = 0, spellID = 1022},


        {icon = "Interface\\Icons\\spell_holy_prayerofmending", name = "Prayer of Mending", duration = 30, stacks = 5, spellID = 41635},
        {icon = "Interface\\Icons\\Spell_Nature_Rejuvenation", name = "Rejuvenation", duration = 12, stacks = 0, spellID = 774},
        {icon = "Interface\\Icons\\Spell_Nature_Riptide", name = "Riptide", duration = 8, stacks = 0, spellID = 61295},








        {icon = "Interface\\Icons\\ability_monk_renewingmists", name = "Renewing Mist", duration = 20, stacks = 0, spellID = 119611},




        {icon = "Interface\\Icons\\Ability_Paladin_BeaconofLight", name = "Beacon of Light", duration = 0, stacks = 0, spellID = 53563},






        {icon = "Interface\\Icons\\Spell_Holy_Renew", name = "Renew", duration = 15, stacks = 0, spellID = 139},
        {icon = "Interface\\Icons\\Spell_Nature_Regenerate", name = "Regrowth", duration = 12, stacks = 0, spellID = 8936},






        {icon = "Interface\\Icons\\Spell_Nature_SkinofEarth", name = "Earth Shield", duration = 600, stacks = 0, spellID = 974},
        {icon = "Interface\\Icons\\Ability_Warrior_RallyingCry", name = "Rallying Cry", duration = 10, stacks = 0, spellID = 97463},
    },
    debuffs = {



















        {icon = "Interface\\Icons\\Ability_Gouge", name = "Rend", duration = 15, stacks = 0, debuffType = "Bleed", spellID = 772},
        {icon = "Interface\\Icons\\Spell_DeathKnight_FrostFever", name = "Frost Fever", duration = 24, stacks = 0, debuffType = "Disease", spellID = 55095},
        {icon = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras", name = "Curse of Tongues", duration = 30, stacks = 0, debuffType = "Curse", spellID = 1714},



        {icon = "Interface\\Icons\\Spell_Nature_NullifyPoison", name = "Deadly Poison", duration = 12, stacks = 5, debuffType = "Poison", spellID = 2818},
        {icon = "Interface\\Icons\\Spell_Holy_RemoveCurse", name = "Forbearance", duration = 30, stacks = 0, debuffType = nil, spellID = 25771},
        {icon = "Interface\\Icons\\Ability_Warrior_SavageBlow", name = "Mortal Wounds", duration = 10, stacks = 0, debuffType = nil, spellID = 115804},
        {icon = "Interface\\Icons\\Spell_Shadow_ShadowWordPain", name = "Shadow Word: Pain", duration = 18, stacks = 0, debuffType = "Magic", spellID = 589},
        {icon = "Interface\\Icons\\Spell_Shaman_Hex", name = "Hex", duration = 8, stacks = 0, debuffType = "Curse", spellID = 51514},
        {icon = "Interface\\Icons\\Ability_CheapShot", name = "Dazed", duration = 4, stacks = 0, debuffType = nil, spellID = 1604},
        {icon = "Interface\\Icons\\Spell_Holy_Resurrection", name = "Resurrection Sickness", duration = 600, stacks = 0, debuffType = nil, spellID = 15007},
    },



    defensives = {
        {icon = "Interface\\Icons\\Spell_Holy_PainSupression", name = "Pain Suppression", duration = 8, stacks = 0, spellID = 33206},
        {icon = "Interface\\Icons\\spell_druid_ironbark", name = "Ironbark", duration = 12, stacks = 0, spellID = 102342},
        {icon = "Interface\\Icons\\Spell_Holy_SealOfSacrifice", name = "Blessing of Sacrifice", duration = 12, stacks = 0, spellID = 6940},
        {icon = "Interface\\Icons\\ability_monk_chicocoon", name = "Life Cocoon", duration = 12, stacks = 0, spellID = 116849},













        {icon = "Interface\\Icons\\Spell_Holy_AuraOfLight", name = "Sentinel", duration = 15, stacks = 12, spellID = 389539},
    },
    animationTimer = nil,
    animationPhase = 0,
}



























local RAID_ALLOC = {
    OOR        = { [6] = true, [14] = true, [19] = true },
    DEAD       = { [9] = true, [17] = true },

    AFK        = { [2] = true },
    READYCHECK = { [8] = true },

    PING       = { [5] = true },




    SUMMON     = { [11] = true, [12] = true, [15] = true },

    LEADER     = { [1] = true },
    ASSIST     = { [3] = true },
    MAINTANK   = { [1] = true },
    MAINASSIST = { [3] = true },
    COMBAT     = { [1] = true },
    BGCARRIER  = { [10] = true },
    PHASED     = { [13] = true },
    VEHICLE    = { [16] = true },

    MISSINGBUF = { [4] = true, [15] = true },
    DEFENSIVE  = { [5] = true, [18] = true },



    IMPORTANTDEBUFF = { [7] = true, [16] = true },


    ABSORB     = { [7] = true, [20] = true },
    HEALABSORB = { [10] = true, [20] = true },
    HEALPRED   = { [7] = true, [20] = true },
    REDUCEDMAX = { [10] = true, [18] = true },
}












local RAID_SUMMON_STATE = { [11] = "pending", [12] = "accepted", [15] = "declined" }



local RAID_MARKERS = { [1] = 8, [3] = 7, [7] = 1, [13] = 4, [20] = 6 }



local function inRaidSet(key, i)
    local set = RAID_ALLOC[key]
    if not set then return false end
    return set[i] == true or (i > 20 and set[i - 20] == true)
end






local bossNames = {
    "Fiery Treant", "Charred Bramble", "Smoldering Sapling", "Ember Root",
    "Blazing Thorn", "Ashen Oak", "Cinder Vine", "Glowing Grove",
}

local testNames = {
    "Tankadin", "Healbot", "Magefire", "Stabbymc", "Huntard",
    "Shammywow", "Dkfrost", "Warlockz", "Monkbrew", "Priestess",
    "Druidtree", "Palaheals", "Rogueshadow", "Warriorfury", "Huntermark",
    "Magearcane", "Warlockaff", "Shamanrest", "Monkmist", "Priestshadow",
    "Dkblood", "Demonhunter", "Evokerdev", "Tankwarrior", "Tankdruid",
    "Holypriest", "Discpriest", "Restoshaman", "Mistweaver", "Holypaladin",
    "Boomkin", "Feral", "Enhance", "Elemental", "Retribution",
    "Windwalker", "Havoc", "Devastation", "Arms", "Assassination"
}
local testClasses = {
    "PALADIN", "PRIEST", "MAGE", "ROGUE", "HUNTER",
    "SHAMAN", "DEATHKNIGHT", "WARLOCK", "MONK", "PRIEST",
    "DRUID", "PALADIN", "ROGUE", "WARRIOR", "HUNTER",
    "MAGE", "WARLOCK", "SHAMAN", "MONK", "PRIEST",
    "DEATHKNIGHT", "DEMONHUNTER", "EVOKER", "WARRIOR", "DRUID",
    "PRIEST", "PRIEST", "SHAMAN", "MONK", "PALADIN",
    "DRUID", "DRUID", "SHAMAN", "SHAMAN", "PALADIN",
    "MONK", "DEMONHUNTER", "EVOKER", "WARRIOR", "ROGUE"
}
local testRoles = {
    "TANK", "HEALER", "DAMAGER", "DAMAGER", "DAMAGER",
    "HEALER", "DAMAGER", "DAMAGER", "TANK", "HEALER",
    "HEALER", "HEALER", "DAMAGER", "DAMAGER", "DAMAGER",
    "DAMAGER", "DAMAGER", "HEALER", "HEALER", "DAMAGER",
    "TANK", "DAMAGER", "DAMAGER", "TANK", "TANK",
    "HEALER", "HEALER", "HEALER", "HEALER", "HEALER",
    "DAMAGER", "DAMAGER", "DAMAGER", "DAMAGER", "DAMAGER",
    "DAMAGER", "DAMAGER", "DAMAGER", "DAMAGER", "DAMAGER"
}

local testSpecs = {
    66,
    257,
    63,
    260,
    254,
    264,
    251,
    265,
    268,
    256,
    105,
    65,
    259,
    71,
    255,
    64,
    266,
    264,
    270,
    258,
    250,
    577,
    1467,
    73,
    104,
    257,
    256,
    264,
    270,
    65,
    102,
    103,
    263,
    262,
    70,
    269,
    577,
    1473,
    72,
    261,
}
local testHealthPercents = {
    0.95, 0.88, 0.72, 0.65, 0.80,
    0.92, 0.58, 0.75, 0.85, 0.70,
    0.90, 0.82, 0.68, 0.55, 0.78,
    0.88, 0.62, 0.95, 0.72, 0.60,
    0.98, 0.75, 0.82, 0.90, 0.85,
    0.78, 0.92, 0.65, 0.88, 0.70,
    0.82, 0.75, 0.68, 0.95, 0.58,
    0.85, 0.72, 0.80, 0.65, 0.90
}
local testPowerPercents = {
    0.85, 0.92, 0.78, 0.65, 0.70,
    0.88, 0.55, 0.82, 0.95, 0.72,
    0.80, 0.68, 0.90, 0.75, 0.85,
    0.62, 0.95, 0.70, 0.88, 0.78,
    0.92, 0.65, 0.85, 0.72, 0.80,
    0.90, 0.75, 0.82, 0.68, 0.95,
    0.78, 0.85, 0.70, 0.88, 0.62,
    0.80, 0.92, 0.75, 0.68, 0.85
}




function DF:GetTestUnitData(index, isRaid, isBoss)
    local db = isRaid and DF:GetRaidDB() or DF:GetDB()




    if isBoss then
        local i = index
        local basePercent = (0.9 - (i - 1) * 0.08)
        if basePercent < 0.25 then basePercent = 0.25 end

        local result = {
            index = index,
            name = bossNames[i] or ("Friendly Boss " .. i),
            class = nil,
            role = nil,
            specID = 0,
            healthPercent = basePercent,
            maxHealth = 500000,
            currentHealth = math.floor(basePercent * 500000),
            powerPercent = 0,
            absorbPercent = 0,
            healAbsorbPercent = 0,
            healPredictionPercent = 0,
            status = nil,
            outOfRange = false,
            isLeader = false,
            raidTarget = nil,
            dispelType = nil,
            centerStatus = nil,
            isMainTank = false,
            isMainAssist = false,
            isAFK = false,
            isPhased = false,
            inVehicle = false,
        }


        if db.testAnimateHealth and DF.TestData.animationPhase then
            local phase = DF.TestData.animationPhase
            local offset = (i * 0.13) % 1
            local wave = math.sin((phase + offset) * math.pi * 2)
            result.healthPercent = math.max(0.1, math.min(1, basePercent + wave * 0.15))
            result.currentHealth = math.floor(result.healthPercent * result.maxHealth)
        end

        return result
    end


    if isRaid then
        local i = index
        local baseHealth = testHealthPercents[i] or 0.75
        local basePower = testPowerPercents[i] or 0.80
        

        local isDead = inRaidSet("DEAD", i)
        




        local dispelType = nil
        if not isDead then
            dispelType = DF.GetTestDebuffDispelType
                and DF:GetTestDebuffDispelType("raid" .. i, (DF:GetRaidDB() or {}).testDebuffCount or 2,
                    testClasses[i])
        end
        
        local result = {
            index = index,
            name = testNames[i] or ("Player" .. i),
            class = testClasses[i] or "WARRIOR",
            role = testRoles[i] or "DAMAGER",
            specID = testSpecs[i] or 0,
            healthPercent = isDead and 0 or baseHealth,
            maxHealth = 100000,
            currentHealth = isDead and 0 or math.floor(baseHealth * 100000),
            powerPercent = isDead and 0 or basePower,
            absorbPercent = (not isDead and inRaidSet("ABSORB", i)) and 0.15 or 0,
            reducedMaxPct = (not isDead and inRaidSet("REDUCEDMAX", i)) and 0.30 or 0,
            healAbsorbPercent = (not isDead and inRaidSet("HEALABSORB", i)) and 0.15 or 0,
            healPredictionPercent = (not isDead and inRaidSet("HEALPRED", i)) and 0.12 or 0,
            status = isDead and "Dead" or nil,
            outOfRange = inRaidSet("OOR", i),
            isLeader = inRaidSet("LEADER", i),
            isAssist = inRaidSet("ASSIST", i),
            raidTarget = RAID_MARKERS[i] or (i > 20 and RAID_MARKERS[i - 20]) or nil,
            dispelType = dispelType,


            centerStatus = isDead and "resurrect" or (inRaidSet("SUMMON", i) and "summon" or nil),



            summonState = RAID_SUMMON_STATE[i] or (i > 20 and RAID_SUMMON_STATE[i - 20]) or nil,
            isMainTank = inRaidSet("MAINTANK", i),
            isMainAssist = inRaidSet("MAINASSIST", i),


            isAFK = inRaidSet("AFK", i) and not isDead,
            isPhased = inRaidSet("PHASED", i),
            inVehicle = inRaidSet("VEHICLE", i),
            isBGCarrier = inRaidSet("BGCARRIER", i),
            isInCombat = inRaidSet("COMBAT", i),






            showMissingBuff = inRaidSet("MISSINGBUF", i),
            showDefensive   = inRaidSet("DEFENSIVE", i),
            showReadyCheck  = inRaidSet("READYCHECK", i),
            showPing        = inRaidSet("PING", i),
            showDebuffs     = nil,




            showImportantDebuff = inRaidSet("IMPORTANTDEBUFF", i),
        }
        

        if db.testAnimateHealth and DF.TestData.animationPhase then
            local phase = DF.TestData.animationPhase
            local offset = (i * 0.15) % 1
            local wave = math.sin((phase + offset) * math.pi * 2)
            
            result.healthPercent = math.max(0.1, math.min(1, baseHealth + wave * 0.15))
            result.currentHealth = math.floor(result.healthPercent * result.maxHealth)
        end
        
        return result
    end
    





    local units = DF.TestData.units
    local data = units[(index % #units) + 1]
    
    local result = {
        index = index,
        name = data.name,
        class = data.class,
        role = data.role,
        specID = data.specID or 0,
        healthPercent = data.health,
        maxHealth = data.maxHealth,
        currentHealth = math.floor(data.health * data.maxHealth),
        powerPercent = 0.8,
        absorbPercent = data.absorb,
        reducedMaxPct = data.reducedMaxPct or 0,
        healAbsorbPercent = data.healAbsorb,
        healPredictionPercent = data.healPrediction or 0,
        status = data.status,
        outOfRange = data.outOfRange,
        isLeader = data.isLeader,
        isAssist = data.isAssist,
        raidTarget = data.raidTarget,



        dispelType = (data.status ~= "Dead") and DF.GetTestDebuffDispelType
            and DF:GetTestDebuffDispelType((index == 0) and "player" or ("party" .. index),
                (DF:GetDB() or {}).testDebuffCount or 2, data.class) or nil,
        centerStatus = data.centerStatus,

        isMainTank = data.isMainTank,
        isMainAssist = data.isMainAssist,
        isAFK = data.isAFK,
        isPhased = data.isPhased,
        inVehicle = data.inVehicle,
        isBGCarrier = data.isBGCarrier,
        isInCombat = data.isInCombat,







        showDefensive = data.showDefensive,
        showMissingBuff = data.showMissingBuff,
        showReadyCheck = data.showReadyCheck,
        showPing = data.showPing,
        showDebuffs = data.showDebuffs,
        showImportantDebuff = data.showImportantDebuff,
    }
    

    if data.status then
        result.healthPercent = 0
        result.currentHealth = 0
        result.absorbPercent = 0
        result.healAbsorbPercent = 0
        result.healPredictionPercent = 0
        return result
    end
    







    if db.testAnimateHealth and DF.TestData.animationPhase then
        local phase = DF.TestData.animationPhase
        local offset = (index * 0.2) % 1
        local wave = math.sin((phase + offset) * math.pi * 2)
        local baseHealth = result.healthPercent or 0.75

        result.healthPercent = math.max(0.1, math.min(1, baseHealth + wave * 0.15))
        result.currentHealth = math.floor(result.healthPercent * result.maxHealth)

    end
    
    return result
end


function DF:StartTestAnimation()
    if DF.TestData.animationTimer then return end
    
    DF.TestData.animationPhase = 0
    DF.TestData.animationTimer = C_Timer.NewTicker(0.05, function()
        DF.TestData.animationPhase = (DF.TestData.animationPhase + 0.02) % 1
        

        if DF.testMode then
            for i = 0, 4 do
                local frame = DF.testPartyFrames[i]
                if frame and frame:IsShown() then
                    DF:UpdateTestFrameHealthOnly(frame, i)
                end
            end
        end
        

        if DF.raidTestMode then
            local db = DF:GetRaidDB()
            local testFrameCount = db.raidTestFrameCount or 10
            for i = 1, testFrameCount do
                local frame = DF.testRaidFrames[i]
                if frame and frame:IsShown() then
                    DF:UpdateTestFrameHealthOnly(frame, i)
                end
            end
        end



        if DF.PinnedFrames and DF.PinnedFrames.IsTestModeActive
            and DF.PinnedFrames:IsTestModeActive() then
            for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
                local pool = DF.PinnedFrames.testFrames[setIndex]
                if pool then
                    for i = 1, #pool do
                        local f = pool[i]
                        if f and f:IsShown() and f.dfTestIndex then
                            DF:UpdateTestFrameHealthOnly(f, f.dfTestIndex)
                        end
                    end
                end
            end
        end
    end)
end


function DF:UpdateTestFrameHealthOnly(frame, index)
    if not frame or not frame.healthBar then return end

    local isRaid = frame.isRaidFrame
    local isBoss = frame.isPinnedBossFrame
    local testData = DF:GetTestUnitData(index, isRaid, isBoss)
    if not testData then return end
    
    local db = DF:GetFrameDB(frame)
    

    if testData.status then
        DF.SetBarValueSmoothed(frame.healthBar, 0, db and db.smoothBars)
        frame.testAnimatedHealth = 0
        if frame.healthText and frame.healthText:IsShown() then
            frame.healthText:SetText("")
        end
        return
    end
    






    local health = testData.healthPercent or testData.health or 0.75


    frame.testAnimatedHealth = health








    DF.SetBarValueSmoothed(frame.healthBar, health, db and db.smoothBars)








    frame.dfHealthPct = health
    frame.dfTestMaxHealth = testData.maxHealth
    frame.dfTestCurrentHealth = math.floor((testData.maxHealth or 100000) * health)
    if DF.ApplyHealthFadeAlpha then DF:ApplyHealthFadeAlpha(frame) end













    if DF.UpdateHealthBarAppearance then DF:UpdateHealthBarAppearance(frame) end




    if frame.missingHealthBar then
        DF.SetMissingHealthBarValue(frame.missingHealthBar, frame.unit, frame)
    end



    DF:ApplyHealthText(frame, db, DF.IsLegacyTextHidden and DF:IsLegacyTextHidden(frame))





    testData.healthPercent = health
    local animatedTestData = testData
    




    if DF.UpdateReducedMaxHealth then DF:UpdateReducedMaxHealth(frame) end







    if db.testShowAbsorbs then
        DF:UpdateHealAbsorb(frame, animatedTestData)
    end
    if db.testShowHealPrediction ~= false then
        DF:UpdateHealPrediction(frame, animatedTestData)
    end
    if db.testShowAbsorbs then
        DF:UpdateAbsorb(frame, animatedTestData)
    end
    

    if frame.dfDispelOverlay and frame.dfDispelOverlay.gradientTracksHealth then
        frame.dfDispelOverlay.gradient:SetMinMaxValues(0, 1)
        frame.dfDispelOverlay.gradient:SetValue(health)
    end



    if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "health") end
end


function DF:StopTestAnimation()
    if DF.TestData.animationTimer then
        DF.TestData.animationTimer:Cancel()
        DF.TestData.animationTimer = nil
    end
end


function DF:UpdateTestFrame(frame, index, applyLayout)
    if not frame or not frame.healthBar then return end

    local isRaid = frame.isRaidFrame
    local isBoss = frame.isPinnedBossFrame
    local testData = DF:GetTestUnitData(index, isRaid, isBoss)
    if not testData then return end






    frame.dfTestIsDead = (testData.status == "Dead") or nil











    frame.dfTestShowDefensive = testData.showDefensive
    frame.dfTestShowMissingBuff = testData.showMissingBuff
    frame.dfTestShowDebuffs = testData.showDebuffs





    frame.dfTestShowImportantDebuff = testData.showImportantDebuff







    frame.dfIsDead = (testData.status == "Dead") or (testData.status == "Offline") or false
    frame.dfIsOffline = (testData.status == "Offline") or false
    frame.dfClassToken = testData.class



    frame.dfHealthPct = testData.healthPercent or 1

    frame.dfTestMaxHealth = testData.maxHealth
    frame.dfTestCurrentHealth = testData.currentHealth

    local db = DF:GetFrameDB(frame)


    local isTestOutOfRange = db.testShowOutOfRange and testData.outOfRange and not testData.status
    frame.dfInRange = not isTestOutOfRange
    

    frame.healthBar:SetMinMaxValues(0, 1)
    local healthValue = testData.healthPercent
    
    DF.SetBarValueSmoothed(frame.healthBar, healthValue, db.smoothBars)



    DF:AnchorHealthBarsToPadding(frame, db)

    if db.testShowReducedMaxHealth ~= false then
        frame.dfTestReducedMaxPct = testData.reducedMaxPct or 0
    else
        frame.dfTestReducedMaxPct = 0
    end
    if DF.UpdateReducedMaxHealth then DF:UpdateReducedMaxHealth(frame) end




    if frame.missingHealthBar then
        DF.SetMissingHealthBarValue(frame.missingHealthBar, frame.unit, frame)
    end

    DF:ApplyHealthText(frame, db, DF.IsLegacyTextHidden and DF:IsLegacyTextHidden(frame))


    DF:UpdateName(frame, testData.name)
    




























    
















    







    if db.testShowAbsorbs then
        DF:UpdateHealAbsorb(frame, testData)
    else
        if frame.dfHealAbsorbBar then frame.dfHealAbsorbBar:Hide() end
        if frame.healAbsorbOvershieldGlow then frame.healAbsorbOvershieldGlow:Hide() end
        if frame.healAbsorbAttachedTexture then frame.healAbsorbAttachedTexture:Hide() end
    end


    if db.testShowHealPrediction ~= false then
        DF:UpdateHealPrediction(frame, testData)
    else



        if frame.dfHealPredictionBar then frame.dfHealPredictionBar:Hide() end
        if frame.dfHealPredictionBar2 then frame.dfHealPredictionBar2:Hide() end
        if frame.dfOverhealSpark then frame.dfOverhealSpark:Hide() end
    end


    if db.testShowAbsorbs then
        DF:UpdateAbsorb(frame, testData)
    else
        if frame.dfAbsorbBar then frame.dfAbsorbBar:Hide() end
        if frame.absorbOvershieldGlow then frame.absorbOvershieldGlow:Hide() end
        if frame.absorbOverflowBar then frame.absorbOverflowBar:Hide() end

        if frame.absorbAttachedTexture then frame.absorbAttachedTexture:Hide() end
    end


    DF:UpdateTestPowerBar(frame, testData)
    

    if db.testShowAuras then
        DF:UpdateTestAuras(frame)
    else



        if frame.buffFactory then
            frame.buffFactory:SetIntentShown(false)
            frame.dfBuffFactoryShown = false
        end
        if frame.debuffFactory then
            frame.debuffFactory:SetIntentShown(false)
            frame.dfDebuffFactoryShown = false
        end
    end
    
    

    if testData.status then
        if db.statusTextEnabled ~= false then
            DF:StyleStatusText(frame)




            frame.statusText:SetText(L[testData.status])
            frame.statusText:Show()
            frame.healthText:Hide()
        end
        DF:ApplyDeadFade(frame, testData.status, true)
    else
        if frame.statusText then
            frame.statusText:Hide()
        end
        if db.showHealthText ~= false then
            frame.healthText:Show()
        end
        frame.dfDeadFadeApplied = false
        





        if DF.UpdateBuffIconsAppearance then DF:UpdateBuffIconsAppearance(frame) end
        if DF.UpdateDebuffIconsAppearance then DF:UpdateDebuffIconsAppearance(frame) end
    end




    if DF.UpdateTextDesigner then
        DF:UpdateTextDesigner(frame, "all")




        if DF.IsLegacyTextHidden and DF:IsLegacyTextHidden(frame) then
            if frame.nameText then frame.nameText:Hide() end
            if frame.healthText then frame.healthText:Hide() end
            if frame.statusText then frame.statusText:Hide() end
        end
    end



    if db.testShowStatusIcons ~= false then
        DF:UpdateTestIcons(frame, testData)
    else

        if frame.roleIcon then frame.roleIcon:Hide() end
        if frame.leaderIcon then frame.leaderIcon:Hide() end
        if frame.raidTargetIcon then frame.raidTargetIcon:Hide() end
    end
    

    DF:UpdateTestStatusIcons(frame, testData)
    





    if DF.UpdateDispelOverlay then
        DF:UpdateDispelOverlay(frame)
    end
    

    if db.testShowMissingBuff then
        DF:UpdateTestMissingBuff(frame)
    else

        if frame.missingBuffStrip and frame.dfMissingStripShown ~= false then
            frame.dfMissingStripShown = false
            frame.missingBuffStrip:Hide()
        end
    end
    



    DF:UpdateTestDefensiveBar(frame, testData)



















    local ADFactory = DF.AuraDesigner and DF.AuraDesigner.Factory
    if ADFactory then
        if db.testShowAuraDesigner and DF:IsAuraDesignerEnabled(frame)
            and not DF:IsTestFrameDead(frame) then
            ADFactory:SyncFrame(frame)
        else
            ADFactory:ClearFrame(frame)
        end
    end

















    if DF.UpdateHealthFade then
        DF:UpdateHealthFade(frame)
    end

    if DF.UpdateAllElementAppearances then
        DF:UpdateAllElementAppearances(frame)
    end



    if DF.UpdateHighlights then
        DF:UpdateHighlights(frame)
    end
end


function DF:UpdateTestIcons(frame, testData)
    if not frame then return end
    if not testData then return end
    
    local db = DF:GetFrameDB(frame)
    















    if frame.roleIcon then
        DF:UpdateRoleIcon(frame, "testmode", testData.role)
    end
    

    if frame.leaderIcon then
        if not db.leaderIconEnabled then
            frame.leaderIcon:Hide()
        elseif testData.isLeader or testData.isAssist then
            frame.leaderIcon.texture:SetTexture(testData.isLeader
                and "Interface\\GroupFrame\\UI-Group-LeaderIcon"
                or "Interface\\GroupFrame\\UI-Group-AssistantIcon")
            frame.leaderIcon.texture:SetTexCoord(0, 1, 0, 1)

            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.leaderIcon, db, "leaderIcon")
            end
            frame.leaderIcon:Show()
        else
            frame.leaderIcon:Hide()
        end
    end
    

    if frame.raidTargetIcon then
        if not db.raidTargetIconEnabled then
            frame.raidTargetIcon:Hide()
        elseif testData.raidTarget then
            frame.raidTargetIcon.texture:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
            SetRaidTargetIconTexture(frame.raidTargetIcon.texture, testData.raidTarget)

            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.raidTargetIcon, db, "raidTargetIcon")
            end
            frame.raidTargetIcon:Show()
        else
            frame.raidTargetIcon:Hide()
        end
    end
    































end




















function DF:UpdateTestStatusIcons(frame, testData)
    if not frame then return end
    if not testData then return end
    
    local db = DF:GetFrameDB(frame)
    





    if frame.readyCheckIcon then
        local wantReady = testData.showReadyCheck
        if wantReady == nil then wantReady = testData.isLeader end
        if not db.readyCheckIconEnabled or db.testShowStatusIcons == false then
            frame.readyCheckIcon:Hide()
        elseif wantReady then
            DF:SetUpgradedStatusIcon(frame.readyCheckIcon.texture, "Interface\\RaidFrame\\ReadyCheck-Ready")

            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.readyCheckIcon, db, "readyCheckIcon")
            end
            frame.readyCheckIcon:Show()
        else
            frame.readyCheckIcon:Hide()
        end
    end


    if frame.pingIcon then
        if not db.pingIconEnabled or db.testShowStatusIcons == false then
            frame.pingIcon:Hide()
        elseif testData.showPing then
            if DF.SetPingIconKit then DF:SetPingIconKit(frame.pingIcon, "Warning") end
            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.pingIcon, db, "pingIcon")
            end
            frame.pingIcon:Show()
        else
            frame.pingIcon:Hide()
        end
    end
    

    if frame.summonIcon then
        if not db.summonIconEnabled or db.testShowStatusIcons == false then
            frame.summonIcon:Hide()
        elseif testData.centerStatus == "summon" then











            local summonTexture, summonText
            if testData.summonState == "accepted" then
                summonTexture = "Interface\\RaidFrame\\Raid-Icon-SummonAccepted"
                summonText    = db.summonIconTextAccepted or "Accepted"
            elseif testData.summonState == "declined" then
                summonTexture = "Interface\\RaidFrame\\Raid-Icon-SummonDeclined"
                summonText    = db.summonIconTextDeclined or "Declined"
            else
                summonTexture = "Interface\\RaidFrame\\Raid-Icon-SummonPending"
                summonText    = db.summonIconTextPending or "Summon"
            end
            DF:SetUpgradedStatusIcon(frame.summonIcon.texture, summonTexture)


            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.summonIcon, db, "summonIcon")
            end


            DF:ShowStatusIconAsText(frame.summonIcon, summonText, db.summonIconShowText)
            frame.summonIcon:Show()

        else
            frame.summonIcon:Hide()
        end
    end


    if frame.bgCarrierIcon then
        if not db.bgCarrierIconEnabled or db.testShowStatusIcons == false then
            frame.bgCarrierIcon:Hide()
        elseif testData.isBGCarrier then




            local carrierArt = DF.PVP_CARRIER_TEXTURES
                and DF.PVP_CARRIER_TEXTURES[(frame.index or 0) % 3]
            DF:SetUpgradedStatusIcon(frame.bgCarrierIcon.texture,
                carrierArt or "Interface\\Icons\\inv_bannerpvp_02")


            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.bgCarrierIcon, db, "bgCarrierIcon")
            end

            DF:ShowStatusIconAsText(frame.bgCarrierIcon, db.bgCarrierIconText or "FC", db.bgCarrierIconShowText)
            frame.bgCarrierIcon:Show()

        else
            frame.bgCarrierIcon:Hide()
        end
    end


    if frame.combatIcon then
        if not db.combatIconEnabled or db.testShowStatusIcons == false then
            frame.combatIcon:Hide()
        elseif testData.isInCombat then
            frame.combatIcon.texture:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
            frame.combatIcon.texture:SetTexCoord(0.5, 1.0, 0, 0.49)





            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.combatIcon, db, "combatIcon")
            end
            frame.combatIcon:Show()

        else
            frame.combatIcon:Hide()
        end
    end


    if frame.resurrectionIcon then
        if not db.resurrectionIconEnabled or db.testShowStatusIcons == false then
            frame.resurrectionIcon:Hide()
        elseif testData.centerStatus == "resurrect" then
            DF:SetUpgradedStatusIcon(frame.resurrectionIcon.texture, "Interface\\RaidFrame\\Raid-Icon-Rez")




            if ((frame.index or 0) % 2) == 1 then
                frame.resurrectionIcon.texture:SetVertexColor(1, 1, 0, 0.75)
            else
                frame.resurrectionIcon.texture:SetVertexColor(0, 1, 0, 1)
            end
            

            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.resurrectionIcon, db, "resurrectionIcon")
            end
            

            DF:ShowStatusIconAsText(frame.resurrectionIcon, db.resurrectionIconTextCasting or "Res...", db.resurrectionIconShowText)
            frame.resurrectionIcon:Show()
            
        else
            frame.resurrectionIcon:Hide()
        end
    end
    

    if frame.phasedIcon then
        if not db.phasedIconEnabled or db.testShowStatusIcons == false then
            frame.phasedIcon:Hide()
        elseif testData.isPhased then



            DF:SetUpgradedStatusIcon(frame.phasedIcon.texture,
                db.phasedIconShowLFGEye and "Interface\\LFGFrame\\LFG-Eye"
                or "Interface\\TargetingFrame\\UI-PhasingIcon")
            

            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.phasedIcon, db, "phasedIcon")
            end
            

            DF:ShowStatusIconAsText(frame.phasedIcon, db.phasedIconText or "Phased", db.phasedIconShowText)
            frame.phasedIcon:Show()
            
        else
            frame.phasedIcon:Hide()
        end
    end
    













    if frame.afkIcon then
        if db.testShowStatusIcons == false then
            frame.afkIcon:Hide()
            if frame.afkIcon.timerText then frame.afkIcon.timerText:Hide() end
        else






            if testData.isAFK then
                DF:SetUpgradedStatusIcon(frame.afkIcon.texture, "Interface\\FriendsFrame\\StatusIcon-Away")
            end
            DF:UpdateAFKIcon(frame, testData.isAFK and true or false)
        end
    end
    

    if frame.vehicleIcon then
        if not db.vehicleIconEnabled or db.testShowStatusIcons == false then
            frame.vehicleIcon:Hide()
        elseif testData.inVehicle then
            DF:SetUpgradedStatusIcon(frame.vehicleIcon.texture, "Interface\\Vehicles\\UI-Vehicles-Raid-Icon")
            

            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.vehicleIcon, db, "vehicleIcon")
            end
            

            DF:ShowStatusIconAsText(frame.vehicleIcon, db.vehicleIconText or "Vehicle", db.vehicleIconShowText)
            frame.vehicleIcon:Show()
            
        else
            frame.vehicleIcon:Hide()
        end
    end
    

    if frame.raidRoleIcon then
        if not db.raidRoleIconEnabled or db.testShowStatusIcons == false then
            frame.raidRoleIcon:Hide()




        elseif testData.isMainTank and db.raidRoleIconShowTank then
            DF:SetUpgradedStatusIcon(frame.raidRoleIcon.texture, "Interface\\GroupFrame\\UI-Group-MainTankIcon")
            

            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.raidRoleIcon, db, "raidRoleIcon")
            end
            

            DF:ShowStatusIconAsText(frame.raidRoleIcon, db.raidRoleIconTextTank or "MT", db.raidRoleIconShowText)
            frame.raidRoleIcon:Show()
            
        elseif testData.isMainAssist and db.raidRoleIconShowAssist then
            DF:SetUpgradedStatusIcon(frame.raidRoleIcon.texture, "Interface\\GroupFrame\\UI-Group-MainAssistIcon")
            

            if DF.ApplyStatusIconSettings then
                DF:ApplyStatusIconSettings(frame.raidRoleIcon, db, "raidRoleIcon")
            end
            

            DF:ShowStatusIconAsText(frame.raidRoleIcon, db.raidRoleIconTextAssist or "MA", db.raidRoleIconShowText)
            frame.raidRoleIcon:Show()
            
        else
            frame.raidRoleIcon:Hide()
        end
    end
    




end











function DF:IsTestFrameDead(frame)
    return (frame and frame.dfTestIsDead) == true
end


function DF:UpdateTestAuras(frame)
    if not frame then return end






    if DF.AuraContainer and DF.AuraContainer.IsSupported() then
        local db = DF:GetFrameDB(frame)
        if db then



            local showAuras = db.testShowAuras ~= false and not DF:IsTestFrameDead(frame)












            local buffCount = math.min(db.testBuffCount or 2, db.buffMax or 4)
            local debuffCount = math.min(db.testDebuffCount or 2, db.debuffMax or 5)
            if db.showBuffs and showAuras and buffCount > 0 and DF.DriveBuffFactory then
                DF:DriveBuffFactory(frame, db)

                if frame.buffFactory and frame.buffFactory.SetTestMax then
                    frame.buffFactory:SetTestMax(buffCount)
                end
            elseif frame.buffFactory then
                frame.buffFactory:SetIntentShown(false)
                frame.dfBuffFactoryShown = false
            end


            if db.showDebuffs and showAuras and debuffCount > 0
                and frame.dfTestShowDebuffs ~= false and DF.DriveDebuffFactory then
                DF:DriveDebuffFactory(frame, db)
                if frame.debuffFactory and frame.debuffFactory.SetTestMax then
                    frame.debuffFactory:SetTestMax(debuffCount)
                end
            elseif frame.debuffFactory then
                frame.debuffFactory:SetIntentShown(false)
                frame.dfDebuffFactoryShown = false
            end
        end
        return
    end

end













local TEST_POWER_TOKEN = {
    WARRIOR = "RAGE",       PALADIN = "MANA",  HUNTER  = "FOCUS",
    ROGUE   = "ENERGY",     PRIEST  = "MANA",  SHAMAN  = "MANA",
    MAGE    = "MANA",       WARLOCK = "MANA",  EVOKER  = "MANA",
    DEATHKNIGHT = "RUNIC_POWER",
}
local function TestPowerTokenFor(class, role)
    if class == "DRUID" then


        if role == "TANK" then return "RAGE" end
        if role == "DAMAGER" then return "ENERGY" end
        return "MANA"
    elseif class == "MONK" then
        return role == "HEALER" and "MANA" or "ENERGY"
    elseif class == "DEMONHUNTER" then


        return "FURY"
    end
    return TEST_POWER_TOKEN[class or ""] or "MANA"
end


function DF:UpdateTestPowerBar(frame, testData)
    if not frame then return end
    
    local db = DF:GetFrameDB(frame)
    

    if not db.resourceBarEnabled then
        if frame.dfPowerBar then frame.dfPowerBar:Hide() end
        return
    end
    
















    local selfIndex = frame.isRaidFrame and 1 or 0
    local soloScoped = (frame.isPinnedFrame and true) or (testData.index == selfIndex)
    local showBar = DF:ShouldShowResourceBar(nil, db, testData.role, testData.class, soloScoped)

    if not showBar then
        if frame.dfPowerBar then frame.dfPowerBar:Hide() end
        return
    end
    

    if not frame.dfPowerBar then return end




    DF:LayoutResourceBar(frame, db)

    local bar = frame.dfPowerBar


    bar:SetMinMaxValues(0, 1)
    bar:SetValue(testData.powerPercent or 0.8)










    local r, g, b = DF:GetResourceBarColor(nil, db, testData.class,
        TestPowerTokenFor(testData.class, testData.role))
    bar:SetStatusBarColor(r, g, b, 1)


















    bar:Show()
end


function DF:ShowTestFrames(silent)
    if InCombatLockdown() then
        DF:Say(L["Cannot enter test mode during combat."])
        return
    end


    if DF.db and DF.db.partyEnabled == false then
        DF:Say(L["Party frames are disabled. Enable them in General settings to use party test mode."])
        return
    end

    local db = DF:GetDB()
    DF.testMode = true






    DF.testSessionId = (DF.testSessionId or 0) + 1


    if DF.AuraContainer and DF.AuraContainer.SetTestMode then
        DF.AuraContainer.SetTestMode(true)
    end


    if not DF.testFramePoolInitialized then
        DF:CreateTestFramePool()
    end
    


    DF:SetTestModeStateDrivers()
    

    if DF.testRaidContainer then
        DF.testRaidContainer:Hide()
    end
    

    DF:PositionTestPartyContainer()
    DF.testPartyContainer:Show()
    

    local testFrameCount = db.testFrameCount or 5
    

    for i = 0, 4 do
        local frame = DF.testPartyFrames[i]
        if frame then
            if i < testFrameCount then
                frame:Show()
                DF:ApplyTestFrameLayout(frame)
                DF:UpdateTestFrame(frame, i, true)
            else
                frame:Hide()
            end
        end
    end










    C_Timer.After(0, function()
        if DF.testMode and DF.RefreshTestFrames then DF:RefreshTestFrames() end
    end)
    

    DF:LightweightPositionPartyTestFrames(testFrameCount)
    

    if db.testAnimateHealth then
        DF:StartTestAnimation()
    end
    

    if DF.InitializeTestPetFrames then
        DF:InitializeTestPetFrames()
        DF:UpdateAllPetFrames(true)
    end


    if DF.UpdateAllTestDispelGlow then
        C_Timer.After(0.1, function()
            DF:UpdateAllTestDispelGlow()
        end)
    end
    

    if DF.UpdateAllTestTargetedSpell then
        C_Timer.After(0.1, function()
            DF:UpdateAllTestTargetedSpell()
        end)
    end
    
    if not silent then
        DF:Say(L["Test mode enabled."])
    end


    C_Timer.After(0.1, function()
        DF:UpdatePermanentMoverVisibility()
        DF:UpdatePermanentMoverAnchor("party")
    end)


    if DF.PinnedFrames and DF.PinnedFrames.EnterTestMode then
        DF.PinnedFrames:EnterTestMode()
    end
end


function DF:RefreshTestFrames()
    if not DF.testMode and not DF.raidTestMode then return end
    
    local db = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    

    if DF.testMode then
        local testFrameCount = db.testFrameCount or 5
        
        for i = 0, 4 do
            local frame = DF.testPartyFrames[i]
            if frame and frame:IsShown() then
                DF:UpdateTestFrame(frame, i)
            end
        end
    end
    

    if DF.raidTestMode then
        local testFrameCount = raidDb.raidTestFrameCount or 10
        for i = 1, testFrameCount do
            local frame = DF.testRaidFrames[i]
            if frame and frame:IsShown() then
                DF:UpdateTestFrame(frame, i)
            end
        end
    end



    if DF.PinnedFrames and DF.PinnedFrames.RefreshTestMode then
        DF.PinnedFrames:RefreshTestMode(false)
    end





    if DF.UpdateTestLabels then
        C_Timer.After(0, function() if DF.UpdateTestLabels then DF:UpdateTestLabels() end end)
    end
end









function DF:ApplyTestFrameLayout(frame)
    if not frame then return end
    if DF.ApplyFrameLayout then DF:ApplyFrameLayout(frame) end
end


function DF:RefreshTestFramesWithLayout()
    if not DF.testMode and not DF.raidTestMode then return end
    
    local db = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    

    if DF.testMode then
        local testFrameCount = db.testFrameCount or 5
        
        for i = 0, 4 do
            local frame = DF.testPartyFrames[i]
            if frame then

                DF:ApplyTestFrameLayout(frame)
                
                if frame:IsShown() then
                    DF:UpdateTestFrame(frame, i, true)
                end
            end
        end
        

        DF:LightweightPositionPartyTestFrames(testFrameCount)
    end
    

    if DF.raidTestMode then
        local testFrameCount = raidDb.raidTestFrameCount or 10
        
        for i = 1, 40 do
            local frame = DF.testRaidFrames[i]
            if frame then

                DF:ApplyTestFrameLayout(frame)
                
                if frame:IsShown() then
                    DF:UpdateTestFrame(frame, i, true)
                end
            end
        end
        

        DF:LightweightPositionRaidTestFrames(testFrameCount)


        if raidDb.raidUseGroups and raidDb.groupLabelEnabled and DF.UpdateRaidGroupLabels then
            DF:UpdateRaidGroupLabels()
        end
    end



    if DF.PinnedFrames and DF.PinnedFrames.RefreshTestMode then
        DF.PinnedFrames:RefreshTestMode(true)
    end


    if DF.testMode or DF.raidTestMode then
        DF:UpdateAllTestHighlights()
    end


    if DF.testMode then
        DF:UpdatePermanentMoverAnchor("party")
    end
    if DF.raidTestMode then
        DF:UpdatePermanentMoverAnchor("raid")
    end
end

























function DF:TeardownTestModeEngines()
    local stillTesting = (DF.testMode or DF.raidTestMode or DF._testModeHandover) and true or false
    if DF.AuraContainer and DF.AuraContainer.SetTestMode then
        DF.AuraContainer.SetTestMode(stillTesting)
    end



    if not stillTesting and DF.PinnedFrames and DF.PinnedFrames.testModeActive
        and DF.PinnedFrames.ExitTestMode then
        DF.PinnedFrames:ExitTestMode()
    end
end























function DF:TeardownTestFrameVisuals()
    local ADEngine = DF.AuraDesigner and DF.AuraDesigner.Engine
    local function cleanFrame(frame)
        if not frame then return end
        if ADEngine then ADEngine:ClearFrame(frame) end
        if frame.absorbAttachedTexture then frame.absorbAttachedTexture:Hide() end
        if frame.healAbsorbAttachedTexture then frame.healAbsorbAttachedTexture:Hide() end
        if frame.absorbOverflowBar then frame.absorbOverflowBar:Hide() end
    end

    if DF.testPartyFrames then
        for i = 0, 4 do cleanFrame(DF.testPartyFrames[i]) end
    end
    if DF.testRaidFrames then
        for i = 1, 40 do cleanFrame(DF.testRaidFrames[i]) end
    end




    if DF.PinnedFrames and DF.PinnedFrames.testFrames then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local pool = DF.PinnedFrames.testFrames[setIndex]
            if pool then
                for _, f in pairs(pool) do cleanFrame(f) end
            end
        end
    end

    if DF.HideAllTestPetFrames then DF:HideAllTestPetFrames() end
    if DF.HideAllTestRaidPetFrames then DF:HideAllTestRaidPetFrames() end
    if DF.HideTestPersonalTargetedSpells then DF:HideTestPersonalTargetedSpells() end
    if DF.HideTestTargetedList then DF:HideTestTargetedList() end
end

function DF:HideTestFrames(silent)
    DF.testMode = false


    DF:TeardownTestModeEngines()


    local raidDb = DF:GetRaidDB()
    if not (DF.raidTestMode and raidDb.testAnimateHealth) then
        DF:StopTestAnimation()
    end
    


    if DF.ClearTestLabels then DF:ClearTestLabels() end


    for i = 0, 4 do
        local frame = DF.testPartyFrames[i]
        if frame then frame:Hide() end
    end


    if DF.testPartyContainer then
        DF.testPartyContainer:Hide()
    end



    DF:TeardownTestFrameVisuals()




    DF:ClearTestModeStateDrivers()
    if not InCombatLockdown() then
        if DF.UpdateHeaderVisibility then
            DF:UpdateHeaderVisibility()
        end
    end
    

    if DF.UpdateAllDispelOverlays then
        C_Timer.After(0.2, function()
            DF:UpdateAllDispelOverlays()
        end)
    end
    

    if DF.UpdateAllMissingBuffIcons then
        C_Timer.After(0.1, function() DF:UpdateAllMissingBuffIcons() end)
    end
    

    if DF.UpdateAllPetFrames then
        C_Timer.After(0.1, function()
            DF:UpdateAllPetFrames(true)
        end)
    end
    
    if not silent then
        DF:Say(L["Test mode disabled."])
    end


    C_Timer.After(0.1, function()
        DF:UpdatePermanentMoverVisibility()
        DF:UpdatePermanentMoverAnchor("party")
    end)


    if DF.PinnedFrames and DF.PinnedFrames.ExitTestMode
        and not DF.raidTestMode then
        DF.PinnedFrames:ExitTestMode()
    end
end


function DF:ToggleTestMode()

    if InCombatLockdown() then
        DF:Say(L["Cannot toggle test mode during combat."])
        return
    end





    local scope = (DF.GUI and DF.GUI.SelectedMode == "raid") and "raid" or "party"




    DF:SetTestModeOwner(scope, "user", not DF:IsTestModeOwnedBy(scope, "user"))
end


function DF:ShowRaidTestFrames(silent)
    if InCombatLockdown() then
        DF:Say(L["Cannot enter test mode during combat."])
        return
    end


    if DF.db and DF.db.raidEnabled == false then
        DF:Say(L["Raid frames are disabled. Enable them in General settings to use raid test mode."])
        return
    end

    local db = DF:GetRaidDB()
    DF.raidTestMode = true






    DF.testSessionId = (DF.testSessionId or 0) + 1


    if DF.AuraContainer and DF.AuraContainer.SetTestMode then
        DF.AuraContainer.SetTestMode(true)
    end


    if not DF.testFramePoolInitialized then
        DF:CreateTestFramePool()
    end
    


    DF:SetTestModeStateDrivers()
    

    if DF.testPartyContainer then
        DF.testPartyContainer:Hide()
    end
    

    if DF.petFrames and DF.petFrames.player then
        DF.petFrames.player:Hide()
    end
    for i = 1, 4 do
        if DF.partyPetFrames and DF.partyPetFrames[i] then
            DF.partyPetFrames[i]:Hide()
        end
    end
    if DF.HideAllTestPetFrames then
        DF:HideAllTestPetFrames()
    end
    

    DF:PositionTestRaidContainer()
    DF.testRaidContainer:Show()
    

    DF:UpdateRaidTestFrames()



    C_Timer.After(0, function()
        if DF.raidTestMode then DF:UpdateRaidTestFrames() end
    end)
    

    if DF.UpdateRaidGroupLabels then
        C_Timer.After(0.05, function()
            DF:UpdateRaidGroupLabels()
        end)
    end
    

    if db.testAnimateHealth then
        DF:StartTestAnimation()
    end
    

    if DF.InitializeTestRaidPetFrames then
        DF:InitializeTestRaidPetFrames()
        DF:UpdateAllRaidPetFrames(true)
    end


    if DF.UpdateAllTestDispelGlow then
        C_Timer.After(0.1, function()
            DF:UpdateAllTestDispelGlow()
        end)
    end


    if DF.UpdateAllTestTargetedSpell then
        C_Timer.After(0.1, function()
            DF:UpdateAllTestTargetedSpell()
        end)
    end


    if DF.GUI and DF.GUI.UpdateThemeColors then
        DF.GUI.UpdateThemeColors()
    end


    C_Timer.After(0.1, function()
        DF:UpdatePermanentMoverVisibility()
        DF:UpdatePermanentMoverAnchor("raid")
    end)


    if DF.PinnedFrames and DF.PinnedFrames.EnterTestMode then
        DF.PinnedFrames:EnterTestMode()
    end


    if not silent then
        DF:Say(L["Test mode enabled."])
    end
end


function DF:HideRaidTestFrames(silent)
    DF.raidTestMode = false


    DF:TeardownTestModeEngines()


    local partyDb = DF:GetDB()
    if not (DF.testMode and partyDb.testAnimateHealth) then
        DF:StopTestAnimation()
    end
    


    if DF.ClearTestLabels then DF:ClearTestLabels() end


    for i = 1, 40 do
        local frame = DF.testRaidFrames[i]
        if frame then frame:Hide() end
    end


    if DF.testRaidContainer then
        DF.testRaidContainer:Hide()
    end



    DF:TeardownTestFrameVisuals()


    if DF.raidGroupLabels then
        for g = 1, 8 do
            if DF.raidGroupLabels[g] then
                DF.raidGroupLabels[g]:Hide()
                if DF.raidGroupLabels[g].shadow then
                    DF.raidGroupLabels[g].shadow:Hide()
                end
            end
        end
    end
    


    DF:ClearTestModeStateDrivers()
    if not InCombatLockdown() then
        if DF.UpdateHeaderVisibility then
            DF:UpdateHeaderVisibility()
        end
    end
    

    if DF.UpdateAllDispelOverlays then
        C_Timer.After(0.2, function()
            DF:UpdateAllDispelOverlays()
        end)
    end
    

    if DF.UpdateAllRaidPetFrames then
        C_Timer.After(0.1, function()
            DF:UpdateAllRaidPetFrames(true)
        end)
    end
    

    if DF.GUI and DF.GUI.UpdateThemeColors then
        DF.GUI.UpdateThemeColors()
    end


    C_Timer.After(0.1, function()
        DF:UpdatePermanentMoverVisibility()
        DF:UpdatePermanentMoverAnchor("party")
    end)


    if DF.PinnedFrames and DF.PinnedFrames.ExitTestMode
        and not DF.testMode then
        DF.PinnedFrames:ExitTestMode()
    end


    if not silent then
        DF:Say(L["Test mode disabled."])
    end
end


function DF:UpdateRaidTestFrames()
    local db = DF:GetRaidDB()
    local testFrameCount = db.raidTestFrameCount or 10
    

    for i = 1, 40 do
        local frame = DF.testRaidFrames[i]
        if frame then
            if i <= testFrameCount then

                local groupNum = math.ceil(i / 5)
                local showGroup = db.raidGroupVisible and db.raidGroupVisible[groupNum]
                if showGroup == nil then showGroup = true end
                if showGroup then
                    frame:Show()
                else
                    frame:Hide()
                end
            else
                frame:Hide()
            end
        end
    end
    

    DF:LightweightPositionRaidTestFrames(testFrameCount)
    

    for i = 1, testFrameCount do
        local frame = DF.testRaidFrames[i]
        if frame then

            DF:ApplyTestFrameLayout(frame)
            DF:UpdateTestFrame(frame, i, true)
        end
    end
    










    if DF.PinnedFrames and DF.PinnedFrames.RefreshTestMode then
        DF.PinnedFrames:RefreshTestMode(true)
    end


    if db.raidUseGroups and db.groupLabelEnabled and DF.UpdateRaidGroupLabels then
        DF:UpdateRaidGroupLabels()
    end


    if db.testAnimateHealth then
        DF:StartTestAnimation()
    else

        local partyDb = DF:GetDB()
        if not (DF.testMode and partyDb.testAnimateHealth) then
            DF:StopTestAnimation()
        end
    end



    if DF.UpdateTestLabels then
        C_Timer.After(0, function() if DF.UpdateTestLabels then DF:UpdateTestLabels() end end)
    end
end




function DF:LightweightUpdateTestFrameCount()
    local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
    

    if isRaidMode then
        if not DF.raidTestMode then return end
    else
        if not DF.testMode then return end
    end
    
    if isRaidMode then
        local db = DF:GetRaidDB()
        local testFrameCount = db.raidTestFrameCount or 10
        

        for i = 1, 40 do
            local frame = DF.testRaidFrames[i]
            if frame then
                if i <= testFrameCount then

                    local groupNum = math.ceil(i / 5)
                    local showGroup = db.raidGroupVisible and db.raidGroupVisible[groupNum]
                    if showGroup == nil then showGroup = true end
                    if showGroup then
                        frame:Show()

                        DF:UpdateTestFrame(frame, i, false)
                    else
                        frame:Hide()
                    end
                else
                    frame:Hide()
                end
            end
        end
        

        DF:LightweightPositionRaidTestFrames(testFrameCount)
    else

        local db = DF:GetDB()
        local testFrameCount = db.testFrameCount or 5
        

        for i = 0, 4 do
            local frame = DF.testPartyFrames[i]
            if frame then
                if i < testFrameCount then
                    frame:Show()
                    DF:UpdateTestFrame(frame, i, false)
                else
                    frame:Hide()
                end
            end
        end
        

        DF:LightweightPositionPartyTestFrames(testFrameCount)
    end
end



function DF:LightweightPositionRaidTestFrames(testFrameCount)
    local db = DF:GetRaidDB()
    if not DF.testRaidContainer then return end
    

    if not db.raidUseGroups then
        return DF:LightweightPositionRaidTestFramesFlat(testFrameCount)
    end
    

    local SecureSort = DF.SecureSort
    if not SecureSort then
        DF:Say("Secure sort unavailable", "falling back to flat layout", "WARN")
        return DF:LightweightPositionRaidTestFramesFlat(testFrameCount)
    end
    

    SecureSort:UpdateRaidGroupLayoutParams()
    local lp = SecureSort.raidGroupLayoutParams








    lp.testMode = true








    if DF.debugLeakTest then
        DF:Say(string.format(
            "LEAK-TEST: LightweightPositionRaidTestFrames entered  lp.testMode=%s",
            tostring(lp.testMode)
        ))
    end


    local frameList = {}
    for i = 1, testFrameCount do
        local frame = DF.testRaidFrames[i]
        if frame and frame:IsShown() then
            local testData = DF:GetTestUnitData(i, true)
            local groupNum = math.ceil(i / 5)
            table.insert(frameList, {
                frame = frame,
                index = i,
                isPlayer = (i == 1),
                testData = testData,
                groupNum = groupNum
            })

            DF:SetPixelPerfectSize(frame, lp.frameWidth, lp.frameHeight, db)
        end
    end
    

    if db.sortEnabled and DF.Sort and DF.Sort.SortFrameList then
        frameList = DF.Sort:SortFrameList(frameList, db, true)
    end
    

    local groupPlayerCounts = {}
    local activeGroups = {}
    local activeGroupList = {}
    local groupCurrentPos = {}
    
    for _, entry in ipairs(frameList) do
        local groupNum = entry.groupNum
        groupPlayerCounts[groupNum] = (groupPlayerCounts[groupNum] or 0) + 1
        
        if not activeGroups[groupNum] then
            activeGroups[groupNum] = true
            table.insert(activeGroupList, groupNum)
        end
    end
    





    DF:SortActiveGroupListByDisplayOrder(activeGroupList, db)
    

    local totalWidth, totalHeight = SecureSort:CalculateRaidGroupContainerSize(#activeGroupList, lp)
    DF.testRaidContainer:SetSize(totalWidth, totalHeight)
    DF:SyncRaidMoverToContainer()









    DF.testGroupFirstFrame = DF.testGroupFirstFrame or {}
    DF.testGroupLastFrame = DF.testGroupLastFrame or {}
    wipe(DF.testGroupFirstFrame)
    wipe(DF.testGroupLastFrame)


    for _, entry in ipairs(frameList) do
        local frame = entry.frame
        local groupNum = entry.groupNum
        local playersInGroup = groupPlayerCounts[groupNum]


        local posInGroup = groupCurrentPos[groupNum] or 0
        groupCurrentPos[groupNum] = posInGroup + 1


        if posInGroup == 0 then
            DF.testGroupFirstFrame[groupNum] = frame
        end
        DF.testGroupLastFrame[groupNum] = frame


        SecureSort:PositionRaidFrameToGroupSlot(
            frame,
            groupNum,
            posInGroup,
            playersInGroup,
            activeGroupList,
            lp,
            DF.testRaidContainer
        )
    end

    DF:UpdateTestGroupExtents()
end






function DF:UpdateTestGroupExtents()
    if not DF.testRaidContainer then return end
    DF.testGroupExtent = DF.testGroupExtent or {}
    for g = 1, 8 do
        local first = DF.testGroupFirstFrame and DF.testGroupFirstFrame[g]
        local last = DF.testGroupLastFrame and DF.testGroupLastFrame[g]
        local extent = DF.testGroupExtent[g]
        if first and last then
            if not extent then
                extent = CreateFrame("Frame", nil, DF.testRaidContainer)
                DF.testGroupExtent[g] = extent
            end
            extent:ClearAllPoints()
            extent:SetPoint("TOPLEFT", first, "TOPLEFT", 0, 0)
            extent:SetPoint("BOTTOMRIGHT", last, "BOTTOMRIGHT", 0, 0)
            extent:Show()
        elseif extent then
            extent:Hide()
        end
    end
end


function DF:LightweightPositionRaidTestFramesFlat(testFrameCount)
    local db = DF:GetRaidDB()
    if not DF.testRaidContainer then return end
    

    local SecureSort = DF.SecureSort
    if SecureSort then

        SecureSort:UpdateRaidLayoutParams()
        



        local lp = SecureSort.raidLayoutParams
        if not lp then return end
        local playersPerRow = lp.playersPerRow or 5
        local maxNumRows, maxNumCols
        if lp.horizontal then
            maxNumCols = playersPerRow
            maxNumRows = math.ceil(40 / playersPerRow)
        else
            maxNumRows = playersPerRow
            maxNumCols = math.ceil(40 / playersPerRow)
        end
        local maxWidth = maxNumCols * lp.frameWidth + (maxNumCols - 1) * lp.hSpacing
        local maxHeight = maxNumRows * lp.frameHeight + (maxNumRows - 1) * lp.vSpacing
        

        DF.testRaidContainer:SetSize(maxWidth, maxHeight)
        DF:SyncRaidMoverToContainer()


        local frameList = {}
        for i = 1, testFrameCount do
            local frame = DF.testRaidFrames[i]
            if frame and frame:IsShown() then
                local testData = DF:GetTestUnitData(i, true)
                table.insert(frameList, {
                    frame = frame,
                    index = i,
                    isPlayer = (i == 1),
                    testData = testData
                })

                DF:SetPixelPerfectSize(frame, lp.frameWidth, lp.frameHeight, db)
            end
        end
        

        if db.sortEnabled and DF.Sort and DF.Sort.SortFrameList then
            frameList = DF.Sort:SortFrameList(frameList, db, true)
        end
        

        for slotIndex, entry in ipairs(frameList) do
            local slot = slotIndex - 1
            SecureSort:PositionRaidFrameToSlot(entry.frame, slot, testFrameCount, lp, DF.testRaidContainer)
        end
        return
    end
    


end


function DF:LightweightPositionPartyTestFrames(testFrameCount)
    local db = DF:GetDB()
    if not DF.testPartyContainer then return end
    

    local SecureSort = DF.SecureSort
    if SecureSort then

        SecureSort:UpdateLayoutParams("party")
        local lp = SecureSort.layoutParams
        

        local containerWidth, containerHeight
        if lp.horizontal then
            containerWidth = 5 * lp.frameWidth + 4 * lp.spacing
            containerHeight = lp.frameHeight
        else
            containerWidth = lp.frameWidth
            containerHeight = 5 * lp.frameHeight + 4 * lp.spacing
        end
        

        DF.testPartyContainer:SetSize(containerWidth, containerHeight)
        

        local frameList = {}
        

        for i = 0, 4 do
            local frame = DF.testPartyFrames[i]
            if frame and i < testFrameCount then
                local testData = DF:GetTestUnitData(i, false)
                table.insert(frameList, {
                    frame = frame,
                    index = i,
                    isPlayer = (i == 0),
                    testData = testData
                })
                DF:SetPixelPerfectSize(frame, lp.frameWidth, lp.frameHeight, db)
            end
        end
        

        if db.sortEnabled and DF.Sort and DF.Sort.SortFrameList then
            frameList = DF.Sort:SortFrameList(frameList, db, true)
        end
        

        for slotIndex, entry in ipairs(frameList) do
            local slot = slotIndex - 1
            SecureSort:PositionFrameToSlot(entry.frame, slot, #frameList, lp, DF.testPartyContainer)
        end
        return
    end

end



function DF:ThrottledUpdateRaidTestFrames()
    if DF.sliderDragging then
        if DF.sliderLightweightFunc then

            DF.sliderLightweightFunc()
        end

        return
    end
    

    if DF.raidTestMode then
        DF:UpdateRaidTestFrames()
    end
end



















local TEST_TOGGLE_KEYS = {

    "testShowPets", "testAnimateHealth",

    "testShowAbsorbs", "testShowHealPrediction", "testShowOutOfRange",
    "testShowReducedMaxHealth", "testShowTextDesigner",

    "testShowAuras", "testShowDispelGlow", "testShowMissingBuff", "testShowAuraDesigner",




    "testDefensiveCount",
    "testShowTargetedList", "testAnimateTargetedList",
    "testShowPersonalTargeted", "testShowStatusIcons",

    "testShowSelection", "testShowAggro",
}






local TEST_PARTY_ONLY_KEYS = {
    testShowTargetedList    = true,
    testAnimateTargetedList = true,
}

local TEST_PRESETS = {





    AURAS = {
        testShowPets             = true,
        testShowTextDesigner     = true,
        testShowAuras            = true,
        testShowDispelGlow       = true,
        testShowMissingBuff      = true,
        testShowAuraDesigner     = true,


        testDefensiveCount       = true,
        testShowTargetedList     = true,
        testAnimateTargetedList  = true,
        testShowPersonalTargeted = true,
    },



    COMBAT = {
        testShowPets             = true,
        testAnimateHealth        = true,
        testShowOutOfRange       = true,
        testShowTextDesigner     = true,
        testShowTargetedList     = true,
        testAnimateTargetedList  = true,
        testShowPersonalTargeted = true,
        testShowAggro            = true,
    },



    HEALER = {
        testShowPets             = true,
        testShowAbsorbs          = true,
        testShowHealPrediction   = true,
        testShowOutOfRange       = true,
        testShowReducedMaxHealth = true,
        testShowTextDesigner     = true,




        testDefensiveCount       = true,
        testShowTargetedList     = true,
        testAnimateTargetedList  = true,
        testShowPersonalTargeted = true,
    },
}











TEST_PRESETS.DEFAULT = {
    testShowPets             = true,
    testShowOutOfRange       = true,
    testShowTextDesigner     = true,
    testShowTargetedList     = true,
    testAnimateTargetedList  = true,
    testShowPersonalTargeted = true,





    testDefensiveCount       = true,
}



TEST_PRESETS.FULL = {}
for _, k in ipairs(TEST_TOGGLE_KEYS) do TEST_PRESETS.FULL[k] = true end





local TEST_PRESET_ORDER = { "DEFAULT", "AURAS", "COMBAT", "HEALER", "FULL" }









local TEST_TOGGLE_DEFAULT_ON = {
    testShowPets             = true,
    testShowHealPrediction   = true,
    testShowReducedMaxHealth = true,
    testShowTextDesigner     = true,
    testShowPersonalTargeted = true,
    testShowStatusIcons      = true,
}






local TEST_COUNT_KEYS = {
    testDefensiveCount = true,
}

local function TestToggleOn(db, key)
    local v = db[key]
    if TEST_COUNT_KEYS[key] then


        return (tonumber(v) or 0) > 0
    end
    if v == nil then return TEST_TOGGLE_DEFAULT_ON[key] == true end
    return v == true
end












function DF:GetActiveTestPreset()
    local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
    local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
    if not db then return nil end

    for _, name in ipairs(TEST_PRESET_ORDER) do
        local set = TEST_PRESETS[name]
        if set then
            local match = true
            for _, key in ipairs(TEST_TOGGLE_KEYS) do
                if not (isRaidMode and TEST_PARTY_ONLY_KEYS[key]) then
                    if TestToggleOn(db, key) ~= (set[key] == true) then
                        match = false
                        break
                    end
                end
            end
            if match then return name end
        end
    end
    return nil
end




local function RefreshAllTestSurfaces()
    if not (DF.testMode or DF.raidTestMode) then return end
    if DF.UpdateAllTestDispelGlow    then DF:UpdateAllTestDispelGlow() end
    if DF.UpdateAllTestMissingBuff   then DF:UpdateAllTestMissingBuff() end
    if DF.UpdateAllTestAuraDesigner  then DF:UpdateAllTestAuraDesigner() end
    if DF.UpdateAllTestDefensiveBar  then DF:UpdateAllTestDefensiveBar() end
    if DF.UpdateAllTestTargetedList  then DF:UpdateAllTestTargetedList() end
    if DF.UpdateAllTestTargetedSpell then DF:UpdateAllTestTargetedSpell() end
    if DF.UpdateAllTestHighlights    then DF:UpdateAllTestHighlights() end
    if DF.UpdateTextDesigner then
        for i = 0, 4 do
            local f = DF.testPartyFrames and DF.testPartyFrames[i]
            if f then DF:UpdateTextDesigner(f, "all") end
        end
        for i = 1, 40 do
            local f = DF.testRaidFrames and DF.testRaidFrames[i]
            if f then DF:UpdateTextDesigner(f, "all") end
        end
    end
end


function DF:ApplyTestPreset(preset)
    local set = TEST_PRESETS[preset]
    if not set then return end

    local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
    local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
    if not db then return end

    for _, key in ipairs(TEST_TOGGLE_KEYS) do
        if not (isRaidMode and TEST_PARTY_ONLY_KEYS[key]) then
            if TEST_COUNT_KEYS[key] then




                db[key] = (set[key] == true) and 1 or 0
            else
                db[key] = set[key] == true
            end
        end
    end

    db.testPreset = preset


    if isRaidMode and DF.raidTestMode then
        DF:UpdateRaidTestFrames()
        if DF.UpdateAllRaidPetFrames then DF:UpdateAllRaidPetFrames(true) end
        RefreshAllTestSurfaces()
    elseif not isRaidMode and DF.testMode then
        DF:StopTestAnimation()
        if db.testAnimateHealth then
            DF:StartTestAnimation()
        end



        DF:UpdateAllFrames_Now()
        if DF.UpdateAllPetFrames then DF:UpdateAllPetFrames(true) end
        RefreshAllTestSurfaces()
    end
end




















local function RepaintTestSurface(frame, which)
    if not frame then return end
    if which == "auras" then
        if DF.UpdateBuffIconsAppearance then DF:UpdateBuffIconsAppearance(frame) end
        if DF.UpdateDebuffIconsAppearance then DF:UpdateDebuffIconsAppearance(frame) end
    elseif which == "missingBuff" then
        if DF.UpdateMissingBuffAppearance then DF:UpdateMissingBuffAppearance(frame) end
    elseif which == "defensive" then
        if DF.UpdateDefensiveIconAppearance then DF:UpdateDefensiveIconAppearance(frame) end
    elseif which == "dispel" then
        if DF.UpdateDispelOverlayAppearance then DF:UpdateDispelOverlayAppearance(frame) end
    elseif which == "auraDesigner" then


        if DF.UpdateAuraDesignerAppearance then DF:UpdateAuraDesignerAppearance(frame) end
        if DF.UpdateHealthBarAppearance then DF:UpdateHealthBarAppearance(frame) end
    end
end

function DF:UpdateAllTestDispelGlow()

    if not DF.UpdateDispelOverlay then return end
    

    if DF.testMode then
        for i = 0, 4 do
            local frame = DF.testPartyFrames[i]
            if frame then
                DF:UpdateDispelOverlay(frame)
                RepaintTestSurface(frame, "dispel")
            end
        end
    end
    

    if DF.raidTestMode then
        for i = 1, 40 do
            local frame = DF.testRaidFrames[i]
            if frame then
                DF:UpdateDispelOverlay(frame)
                RepaintTestSurface(frame, "dispel")
            end
        end
    end
end


function DF:UpdateAllTestHighlights()

    if not DF.UpdateHighlights then return end
    

    if DF.testMode then
        for i = 0, 4 do
            local frame = DF.testPartyFrames[i]
            if frame and frame:IsShown() then
                DF:UpdateHighlights(frame)
            end
        end
    end
    

    if DF.raidTestMode then
        for i = 1, 40 do
            local frame = DF.testRaidFrames[i]
            if frame and frame:IsShown() then
                DF:UpdateHighlights(frame)
            end
        end
    end
end


function DF:UpdateTestMissingBuff(frame)
    if not frame then return end



    if DF.IS_FOREVER then
        if frame.missingBuffStrip and frame.dfMissingStripShown ~= false then
            frame.dfMissingStripShown = false
            frame.missingBuffStrip:Hide()
        end
        return
    end

    local db = DF:GetFrameDB(frame)







    if DF.FactoryOwnsMissingBuff and DF:FactoryOwnsMissingBuff(db) then




        if DF:IsTestFrameDead(frame) or frame.dfTestShowMissingBuff == false then
            if frame.missingBuffStrip and frame.dfMissingStripShown ~= false then
                frame.dfMissingStripShown = false
                frame.missingBuffStrip:Hide()
            end
            return
        end
        DF:DriveMissingBuffFactory(frame, db)
        return
    end

end






function DF:UpdateAllTestAuras()
    if DF.testMode and DF.testPartyFrames then
        for i = 0, 4 do
            local frame = DF.testPartyFrames[i]
            if frame then
                DF:UpdateTestAuras(frame)
                RepaintTestSurface(frame, "auras")
            end
        end
    end
    if DF.raidTestMode and DF.testRaidFrames then
        for i = 1, 40 do
            local frame = DF.testRaidFrames[i]
            if frame then
                DF:UpdateTestAuras(frame)
                RepaintTestSurface(frame, "auras")
            end
        end
    end
end

function DF:UpdateAllTestMissingBuff()
    local function UpdateFrame(frame)
        if not frame then return end
        local db = DF:GetFrameDB(frame)

        if db.testShowMissingBuff then
            DF:UpdateTestMissingBuff(frame)
            RepaintTestSurface(frame, "missingBuff")
        else

            if frame.missingBuffStrip and frame.dfMissingStripShown ~= false then
                frame.dfMissingStripShown = false
                frame.missingBuffStrip:Hide()
            end
        end
    end
    

    if DF.testMode then
        for i = 0, 4 do
            local frame = DF.testPartyFrames[i]
            if frame then
                UpdateFrame(frame)
            end
        end
    end
    

    if DF.raidTestMode then
        for i = 1, 40 do
            local frame = DF.testRaidFrames[i]
            if frame then
                UpdateFrame(frame)
            end
        end
    end
end


function DF:UpdateTestDefensiveBar(frame, testData)
    if not frame then return end

    local db = DF:GetFrameDB(frame)




    if DF.FactoryOwnsDefensiveRow and DF:FactoryOwnsDefensiveRow(db) then
        local role = testData and testData.role






        local wantDef = testData and testData.showDefensive
        if wantDef == nil then wantDef = frame.dfTestShowDefensive end
        if wantDef == nil then wantDef = (role == "TANK" or role == "HEALER") end
        local show = db.defensiveIconEnabled
            and (db.testDefensiveCount or 0) > 0
            and wantDef
            and not DF:IsTestFrameDead(frame)
        if show then
            DF:DriveDefensiveFactory(frame, db)
            local h = frame.defensiveFactory
            if h then







                if h.SetTestMax then
                    h:SetTestMax(math.min(db.testDefensiveCount or 0, db.defensiveBarMax or 4))
                end
                if frame.dfDefFactoryShown ~= true then
                    frame.dfDefFactoryShown = true
                    h:SetIntentShown(true)
                end
            end
        elseif frame.defensiveFactory then


            if frame.dfDefFactoryShown ~= false then
                frame.dfDefFactoryShown = false
                frame.defensiveFactory:SetIntentShown(false)
            end
        end
        return
    end

end

function DF:UpdateAllTestDefensiveBar()
    local function UpdateFrame(frame, testData)
        if not frame then return end
        local db = DF:GetFrameDB(frame)



        DF:UpdateTestDefensiveBar(frame, testData)
        RepaintTestSurface(frame, "defensive")
    end
    

    if DF.testMode then
        for i = 0, 4 do
            local frame = DF.testPartyFrames[i]
            if frame then
                local testData = DF:GetTestUnitData(i, false)
                UpdateFrame(frame, testData)
            end
        end
    end
    

    if DF.raidTestMode then
        local raidDb = DF:GetRaidDB()
        local testFrameCount = raidDb.raidTestFrameCount or 10
        for i = 1, testFrameCount do
            local frame = DF.testRaidFrames[i]
            if frame then
                local testData = DF:GetTestUnitData(i, true)
                UpdateFrame(frame, testData)
            end
        end
    end
end






function DF:UpdateAllTestTargetedList()
    local db = DF:GetDB()















    if DF.testMode and not DF.raidTestMode
        and db and db.testShowTargetedList and db.targetedListEnabled and DF.ShowTestTargetedList then
        DF:ShowTestTargetedList()
    elseif DF.HideTestTargetedList then
        DF:HideTestTargetedList()
    end
end




function DF:UpdateAllTestTargetedSpell()
    if DF.testMode then

        local db = DF:GetDB()
        if db.personalTargetedSpellEnabled and db.testShowPersonalTargeted ~= false and DF.ShowTestPersonalTargetedSpells then
            DF:ShowTestPersonalTargetedSpells()
        elseif DF.HideTestPersonalTargetedSpells then
            DF:HideTestPersonalTargetedSpells()
        end


        if DF.UpdateAllTestTargetedList then
            DF:UpdateAllTestTargetedList()
        end
    end

    if DF.raidTestMode then
        local raidDb = DF:GetRaidDB()




        local db = raidDb
        if db.personalTargetedSpellEnabled and db.testShowPersonalTargeted ~= false and DF.ShowTestPersonalTargetedSpells then
            DF:ShowTestPersonalTargetedSpells()
        elseif DF.HideTestPersonalTargetedSpells then
            DF:HideTestPersonalTargetedSpells()
        end
    end
end








function DF:UpdateAllTestAuraDesigner()
    local Factory = DF.AuraDesigner and DF.AuraDesigner.Factory
    if not Factory then return end





    local function UpdateFrame(frame)
        if not frame or not frame:IsShown() then return end
        local db = DF:GetFrameDB(frame)
        if db and db.testShowAuraDesigner and DF:IsAuraDesignerEnabled(frame)
            and not DF:IsTestFrameDead(frame) then
            Factory:SyncFrame(frame)
        else
            Factory:ClearFrame(frame)
        end
        RepaintTestSurface(frame, "auraDesigner")
    end

    if DF.testMode then
        for i = 0, 4 do
            local frame = DF.testPartyFrames and DF.testPartyFrames[i]
            if frame then UpdateFrame(frame) end
        end
    end

    if DF.raidTestMode then
        local raidDb = DF:GetRaidDB()
        local testFrameCount = raidDb and raidDb.raidTestFrameCount or 10
        for i = 1, testFrameCount do
            local frame = DF.testRaidFrames and DF.testRaidFrames[i]
            if frame then UpdateFrame(frame) end
        end
    end





    if DF.PinnedFrames and DF.PinnedFrames.IsTestModeActive
        and DF.PinnedFrames:IsTestModeActive() then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local pool = DF.PinnedFrames.testFrames and DF.PinnedFrames.testFrames[setIndex]
            if pool then
                for _, f in ipairs(pool) do UpdateFrame(f) end
            end
        end
    end
end





function DF:CreateTestPanel()
    if DF.TestPanel then return DF.TestPanel end







    local GUIColors  = DF.GUI.Colors
    local C_PARTY    = GUIColors.accent
    local C_RAID     = GUIColors.raid
    local C_BG       = GUIColors.background
    local C_PANEL    = GUIColors.panel
    local C_ELEMENT  = GUIColors.element
    local C_BORDER   = GUIColors.border
    local C_HOVER    = GUIColors.hover
    local C_TEXT     = GUIColors.text
    local C_TEXT_DIM = GUIColors.textDim

    local PANEL_WIDTH   = 320
    local CONTENT_WIDTH = PANEL_WIDTH - 24
    local HEADER_TOP    = 108

    local function GetThemeColor()
        local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
        return isRaidMode and C_RAID or C_PARTY
    end

    local function IsTestActive()
        local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
        return isRaidMode and DF.raidTestMode or DF.testMode
    end




    local panel = CreateFrame("Frame", "DandersFramesTestPanel", UIParent, "BackdropTemplate")
    panel:SetSize(PANEL_WIDTH, 420)
    panel:SetPoint("CENTER", UIParent, "CENTER", 300, 0)
    panel:SetFrameStrata("FULLSCREEN_DIALOG")
    panel:SetFrameLevel(100)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    DF.GUI:CreatePanelBackdrop(panel, { bgAlpha = C_BG.a, borderColor = { r = 0, g = 0, b = 0, a = 1 } })
    panel:Hide()

    local function ApplyScale(self)
        self:SetScale(DF:GetWindowState().scale or 1.0)
    end

    panel:SetScript("OnHide", function()



        DF:SetTestModeOwner("party", "user", false)
        DF:SetTestModeOwner("raid", "user", false)
        if DF.GUI and DF.GUI.UpdateTestButtonState then
            DF.GUI.UpdateTestButtonState()
        end
    end)

    tinsert(UISpecialFrames, "DandersFramesTestPanel")





    local title = panel:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText(L["Test Mode"])
    panel.title = title


    local badge = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    badge:SetSize(40, 18)
    badge:SetPoint("LEFT", title, "RIGHT", 8, 0)

    DF.GUI:CreateElementBackdrop(badge)
    badge.text = badge:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    badge.text:SetPoint("CENTER", 0, 0)
    badge.text:SetText(L["Party"])
    panel.badge = badge


    local closeBtn = DF.GUI:CreateCloseButton(panel, {
        size = 22,
        onClick = function() panel:Hide() end,
    })
    closeBtn:SetPoint("TOPRIGHT", -8, -6)


    local headerSep = panel:CreateTexture(nil, "ARTWORK")
    headerSep:SetPoint("TOPLEFT", 0, -32)
    headerSep:SetPoint("TOPRIGHT", 0, -32)
    headerSep:SetHeight(1)
    headerSep:SetColorTexture(1, 1, 1, 0.06)




    local toggleBtn = CreateFrame("Button", nil, panel, "BackdropTemplate")
    toggleBtn:SetPoint("TOPLEFT", 12, -38)



    DF.GUI:StyleButton(toggleBtn, {
        width = CONTENT_WIDTH,
        height = 30,
        font = "DFFontHighlight",
        text = L["Enable Test Mode"],
    })
    toggleBtn:SetScript("OnClick", function()
        DF:ToggleTestMode()






        local scope = (DF.GUI and DF.GUI.SelectedMode == "raid") and "raid" or "party"
        if not DF:IsTestModeOwnedBy(scope, "user") then
            panel:Hide()
        else
            panel:UpdateState()
        end
    end)
    panel.toggleBtn = toggleBtn


    local desc = panel:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    desc:SetPoint("TOPLEFT", 12, -74)
    desc:SetPoint("TOPRIGHT", -12, -74)
    desc:SetJustifyH("LEFT")
    desc:SetSpacing(2)
    desc:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.8)
    desc:SetText(L["Expand sections to toggle features. Click label text to jump to its settings page."])











    local function CreateThemedCheckbox(parent, text, dbKey, callback, pageId, setValue)
        local container = CreateFrame("Frame", nil, parent)
        container:SetSize(CONTENT_WIDTH / 2 - 4, 22)



        local box = CreateFrame("Button", nil, container, "BackdropTemplate")
        box:SetPoint("LEFT", 0, 0)
        local mark = DF.GUI:StyleCheckButton(box, { manualCheck = true })
        container.box = box
        container.mark = mark


        container.checked = false
        container.dbKey = dbKey

        container.SetChecked = function(self, val)
            self.checked = val and true or false


            local c = GetThemeColor()
            if self.box.ApplyThemeColor then self.box.ApplyThemeColor(c) end
            self.mark:SetShown(self.checked)
        end

        container.GetChecked = function(self)
            return self.checked
        end






        container.dfDisabled = false
        container.SetEnabled = function(self, enabled)
            self.dfDisabled = not enabled
            self.box:EnableMouse(enabled)




            self:EnableMouse(true)





            if self.labelBtn then self.labelBtn:EnableMouse(enabled) end
            if self.labelText then
                if enabled then
                    self.labelText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
                else
                    self.labelText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
                end
            end
            if self.arrow then
                self.arrow:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b,
                    enabled and 0.9 or 0.35)
            end
        end


        if pageId then
            local labelBtn = CreateFrame("Button", nil, container)
            labelBtn:SetPoint("LEFT", box, "RIGHT", 6, 0)
            labelBtn:SetHeight(18)
            local labelText = labelBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            labelText:SetPoint("LEFT", 0, 0)
            labelText:SetText(text)
            labelText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)












            local arrow = labelBtn:CreateTexture(nil, "OVERLAY")
            arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
            arrow:SetSize(8, 8)
            arrow:SetPoint("LEFT", labelText, "RIGHT", 2, 0)
            arrow:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.9)
            labelBtn:SetWidth(labelText:GetStringWidth() + 14)



            labelBtn:SetScript("OnEnter", function(self)
                if container.dfDisabled then return end
                labelText:SetTextColor(1, 0.82, 0)
                arrow:SetVertexColor(1, 0.82, 0, 1)












                DF.GUI:ShowTooltip(self, {
                    title = text,
                    lines = { L["Click to open settings"] },
                })
            end)
            labelBtn:SetScript("OnLeave", function(self)
                DF.GUI:HideTooltip()
                if container.dfDisabled then
                    labelText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
                    arrow:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.35)
                    return
                end
                labelText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
                arrow:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.9)
            end)
            labelBtn:SetScript("OnClick", function()
                if container.dfDisabled then return end
                if DF.GUI and DF.GUI.SelectTab then
                    if DF.GUIFrame and not DF.GUIFrame:IsShown() then DF.GUIFrame:Show() end
                    DF.GUI.SelectTab(pageId)
                end
            end)
            container.labelBtn = labelBtn
            container.arrow = arrow
            container.labelText = labelText
        else
            local labelText = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            labelText:SetPoint("LEFT", box, "RIGHT", 6, 0)
            labelText:SetText(text)
            labelText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            container.labelText = labelText
        end


        box:SetScript("OnClick", function()
            if container.dfDisabled then return end
            container:SetChecked(not container.checked)
            local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
            local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
            if setValue then
                setValue(db, container.checked)
            else
                db[dbKey] = container.checked
            end
            if callback then callback(container.checked, isRaidMode) end
            if isRaidMode and DF.raidTestMode then
                DF:UpdateRaidTestFrames()








                C_Timer.After(0, function()
                    if DF.raidTestMode and DF.UpdateRaidTestFrames then
                        DF:UpdateRaidTestFrames()
                    end
                end)
            elseif not isRaidMode and DF.testMode then



                DF:UpdateAllFrames_Now()
                if DF.RefreshTestFrames then DF:RefreshTestFrames() end

                C_Timer.After(0, function()
                    if DF.testMode and DF.RefreshTestFrames then
                        DF:RefreshTestFrames()
                    end
                end)
            end

            if container.section and container.section.UpdateBadge then
                container.section:UpdateBadge()
            end





            if panel.RefreshPresetHighlight then panel:RefreshPresetHighlight() end
        end)


        container:EnableMouse(true)
        container:SetScript("OnMouseDown", function()
            box:GetScript("OnClick")(box)
        end)






        container.SetDisabledTooltip = function(self, title, lines)
            self.dfDisabledTip = title and { title = title, lines = lines } or nil
        end
        container:SetScript("OnEnter", function(self)
            if not self.dfDisabled then return end
            local tip = self.dfDisabledTip
            if not tip then return end



            DF.GUI:ShowTooltip(self, { title = tip.title, lines = tip.lines })
        end)
        container:SetScript("OnLeave", function()
            DF.GUI:HideTooltip()
        end)





        return container
    end





    local function CreateThemedSlider(parent, width, minVal, maxVal, step)
        local container = CreateFrame("Frame", nil, parent)
        container:SetSize(width, 8)


        local track = CreateFrame("Frame", nil, container, "BackdropTemplate")
        track:SetAllPoints()
        DF.GUI:CreateElementBackdrop(track, {
            bgColor     = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1 },
            borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5 },
        })


        local fill = track:CreateTexture(nil, "ARTWORK")
        fill:SetPoint("LEFT", 1, 0)
        fill:SetHeight(6)
        local c = GetThemeColor()
        fill:SetColorTexture(c.r, c.g, c.b, 0.8)
        fill:SetWidth(1)


        local slider = CreateFrame("Slider", nil, container)
        slider:SetAllPoints()
        slider:SetOrientation("HORIZONTAL")
        slider:SetMinMaxValues(minVal, maxVal)
        slider:SetValueStep(step)
        slider:SetObeyStepOnDrag(true)
        slider:SetHitRectInsets(-4, -4, -8, -8)


        local thumb = slider:CreateTexture(nil, "OVERLAY")
        thumb:SetSize(10, 14)
        thumb:SetColorTexture(c.r, c.g, c.b, 1)
        slider:SetThumbTexture(thumb)

        local trackWidth = width - 2

        local function UpdateFill()
            local val = slider:GetValue()
            local pct = (val - minVal) / (maxVal - minVal)
            fill:SetWidth(math.max(1, pct * trackWidth))
        end

        slider:HookScript("OnValueChanged", function()
            UpdateFill()
        end)


        container.slider = slider
        container.fill = fill
        container.thumb = thumb
        container.UpdateFill = UpdateFill

        container.dfDisabled = false
        container.UpdateTheme = function()

            if container.dfDisabled then
                thumb:SetColorTexture(0.4, 0.4, 0.4, 1)
                fill:SetColorTexture(0.4, 0.4, 0.4, 0.5)
                return
            end
            local nc = GetThemeColor()
            thumb:SetColorTexture(nc.r, nc.g, nc.b, 1)
            fill:SetColorTexture(nc.r, nc.g, nc.b, 0.8)
        end



        container.SetEnabled = function(self, enabled)
            self.dfDisabled = not enabled
            slider:EnableMouse(enabled)
            self.UpdateTheme()
        end


        container.SetValue = function(self, v) slider:SetValue(v) end
        container.GetValue = function(self) return slider:GetValue() end
        container.SetMinMaxValues = function(self, lo, hi)
            slider:SetMinMaxValues(lo, hi)
            minVal = lo
            maxVal = hi
            trackWidth = width - 2
        end
        container.SetScript = function(self, event, fn) slider:SetScript(event, fn) end
        container.HookScript = function(self, event, fn) slider:HookScript(event, fn) end

        return container
    end




    local allSections = {}

    local function CreateSection(parentFrame, sectionTitle, sectionKey)
        local section = CreateFrame("Frame", nil, parentFrame)
        section:SetSize(CONTENT_WIDTH, 30)
        section.sectionKey = sectionKey
        section.expanded = false
        section.checkboxes = {}
        section.extraWidgets = {}


        local header = CreateFrame("Button", nil, section, "BackdropTemplate")
        header:SetSize(CONTENT_WIDTH, 26)
        header:SetPoint("TOPLEFT", 0, 0)
        DF.GUI:CreateElementBackdrop(header, {
            bgColor     = { C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.8 },
            borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.3 },
        })
        section.header = header


        local chevron = header:CreateTexture(nil, "OVERLAY")
        chevron:SetSize(12, 12)
        chevron:SetPoint("LEFT", 8, 0)
        chevron:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
        chevron:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        section.chevron = chevron


        local titleText = header:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        titleText:SetPoint("LEFT", 26, 0)
        titleText:SetText(string.upper(sectionTitle))
        titleText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        section.titleText = titleText


        local badgeText = header:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        badgeText:SetPoint("RIGHT", -8, 0)
        badgeText:SetText("")
        section.badgeText = badgeText


        local content = CreateFrame("Frame", nil, section)
        content:SetPoint("TOPLEFT", 0, -28)
        content:SetWidth(CONTENT_WIDTH)
        content:Hide()
        section.content = content


        local gridRow = 0
        local gridCol = 0
        local COL_WIDTH = (CONTENT_WIDTH - 8) / 2

        section.AddCheckbox = function(self, text, dbKey, callback, pageId, setValue)
            local cb = CreateThemedCheckbox(content, text, dbKey, callback, pageId, setValue)
            cb.section = self
            local xOff = gridCol * COL_WIDTH + 4
            local yOff = -(gridRow * 24 + 4)
            cb:SetPoint("TOPLEFT", content, "TOPLEFT", xOff, yOff)
            table.insert(self.checkboxes, cb)

            gridCol = gridCol + 1
            if gridCol >= 2 then
                gridCol = 0
                gridRow = gridRow + 1
            end
            return cb
        end


        local function GetGridBottom()
            local rows = math.ceil(#section.checkboxes / 2)
            return -(rows * 24 + 4)
        end

        section.AddWidget = function(self, widget, height)
            widget:SetParent(content)
            local yOff = GetGridBottom()

            for _, entry in ipairs(self.extraWidgets) do
                yOff = yOff - entry.height
            end
            widget:SetPoint("TOPLEFT", content, "TOPLEFT", 4, yOff - 2)
            widget:SetWidth(CONTENT_WIDTH - 8)
            table.insert(self.extraWidgets, {widget = widget, height = height})
        end

        section.GetContentHeight = function(self)
            local rows = math.ceil(#self.checkboxes / 2)
            local h = rows * 24 + 8
            for _, entry in ipairs(self.extraWidgets) do
                h = h + entry.height
            end
            return h
        end

        section.GetTotalHeight = function(self)
            if self.expanded then
                return 26 + self:GetContentHeight() + 4
            end
            return 26 + 4
        end

        section.UpdateBadge = function(self)
            local count = 0
            for _, cb in ipairs(self.checkboxes) do



                if cb.checked and not cb.dfDisabled then count = count + 1 end
            end
            if count > 0 then
                local c = GetThemeColor()
                self.badgeText:SetText(tostring(count))
                self.badgeText:SetTextColor(c.r, c.g, c.b, 0.8)
            else
                self.badgeText:SetText("")
            end
        end

        section.SetExpanded = function(self, expanded)
            self.expanded = expanded
            if self.expanded then
                self.chevron:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
                self.content:Show()
            else
                self.chevron:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
                self.content:Hide()
            end
        end

        section.Toggle = function(self)
            self:SetExpanded(not self.expanded)

            if self.sectionKey and DF.db then
                if not DF.db.testPanelSections then DF.db.testPanelSections = {} end
                DF.db.testPanelSections[self.sectionKey] = self.expanded
            end
            panel:RecalculateLayout()
        end


        header:SetScript("OnEnter", function(self)
            self:SetBackdropColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, 0.8)
        end)
        header:SetScript("OnLeave", function(self)
            self:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.8)
        end)
        header:SetScript("OnClick", function()
            section:Toggle()
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        end)


        content:SetHeight(1)

        table.insert(allSections, section)
        return section
    end






    local secGeneral = CreateSection(panel, L["General"], "general")

    panel.showPetsCheck = secGeneral:AddCheckbox(L["Show Pets"], "testShowPets", function(enabled, isRaidMode)
        if isRaidMode then
            if DF.raidTestMode then
                if enabled then
                    if DF.InitializeTestRaidPetFrames then DF:InitializeTestRaidPetFrames() end
                    if DF.UpdateAllRaidPetFrames then DF:UpdateAllRaidPetFrames(true) end
                else
                    if DF.HideAllTestRaidPetFrames then DF:HideAllTestRaidPetFrames() end
                end
            end
        else
            if DF.testMode then
                if enabled then
                    if DF.InitializeTestPetFrames then DF:InitializeTestPetFrames() end
                    if DF.UpdateAllPetFrames then DF:UpdateAllPetFrames(true) end
                else
                    if DF.HideAllTestPetFrames then DF:HideAllTestPetFrames() end
                end
            end
        end
    end, "display_pets")

    panel.animHealthCheck = secGeneral:AddCheckbox(L["Animate Health"], "testAnimateHealth", function(enabled, isRaidMode)
        if isRaidMode then
            if DF.raidTestMode then
                if enabled then DF:StartTestAnimation()
                else
                    local partyDb = DF:GetDB()
                    if not (DF.testMode and partyDb.testAnimateHealth) then DF:StopTestAnimation() end
                end
            end
        else
            if DF.testMode then
                if enabled then DF:StartTestAnimation()
                else
                    local raidDb = DF:GetRaidDB()
                    if not (DF.raidTestMode and raidDb.testAnimateHealth) then DF:StopTestAnimation() end
                end
            end
        end
    end)







    panel.showLabelsCheck = secGeneral:AddCheckbox(L["Indicator Info"], "testShowLabels", function()
        if DF.UpdateTestLabels then DF:UpdateTestLabels() end
    end)


    local fcRow = CreateFrame("Frame", nil, secGeneral.content)
    fcRow:SetHeight(28)
    local fcLabel = fcRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    fcLabel:SetPoint("LEFT", 0, 0)
    fcLabel:SetText(L["Frame Count"])
    fcLabel:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    local fcValue = fcRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    fcValue:SetPoint("LEFT", fcLabel, "RIGHT", 6, 0)
    panel.frameCountValue = fcValue

    local frameCountSlider = CreateThemedSlider(fcRow, 140, 1, 5, 1)
    frameCountSlider:SetPoint("LEFT", fcValue, "RIGHT", 8, 0)

    local frameCountDragging = false
    frameCountSlider:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" then
            frameCountDragging = true
            DF:OnSliderDragStart(function()
                if DF.LightweightUpdateTestFrameCount then DF:LightweightUpdateTestFrameCount() end
            end)
        end
    end)
    frameCountSlider:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" and frameCountDragging then
            frameCountDragging = false
            DF:OnSliderDragStop()
        end
    end)
    frameCountSlider:HookScript("OnValueChanged", function(self, value)
        local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
        local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
        local dbKey = isRaidMode and "raidTestFrameCount" or "testFrameCount"
        db[dbKey] = math.floor(value)
        fcValue:SetText(tostring(db[dbKey]))
        if isRaidMode and DF.raidTestMode then
            DF:ThrottledUpdateRaidTestFrames()
            if not DF.sliderDragging and DF.UpdateAllRaidPetFrames then DF:UpdateAllRaidPetFrames(true) end
        elseif not isRaidMode and DF.testMode then
            DF:ThrottledUpdateAll()
            if not DF.sliderDragging and DF.UpdateAllPetFrames then DF:UpdateAllPetFrames(true) end
        end

        C_Timer.After(0.1, function()
            DF:UpdatePermanentMoverAnchor(isRaidMode and "raid" or "party")
        end)
    end)
    panel.frameCountSlider = frameCountSlider
    secGeneral:AddWidget(fcRow, 28)


    local secBars = CreateSection(panel, L["Bars & Overlays"], "bars")
    panel.showAbsorbsCheck = secBars:AddCheckbox(L["Absorbs"], "testShowAbsorbs", nil, "bars_absorb")
    panel.showHealPredictCheck = secBars:AddCheckbox(L["Heal Prediction"], "testShowHealPrediction", nil, "bars_healpred")
    panel.showOutOfRangeCheck = secBars:AddCheckbox(L["Out of Range"], "testShowOutOfRange", nil, "display_fading")
    panel.showReducedMaxCheck = secBars:AddCheckbox(L["Reduced Max Health"], "testShowReducedMaxHealth", nil, "bars_health")

    if DF.UpdateTextDesigner then


        local pdb, rdb = DF:GetDB(), DF:GetRaidDB()
        if pdb and pdb.testShowTextDesigner == nil then pdb.testShowTextDesigner = true end
        if rdb and rdb.testShowTextDesigner == nil then rdb.testShowTextDesigner = true end
        panel.showTextDesignerCheck = secBars:AddCheckbox(L["Text Designer"], "testShowTextDesigner", function()
            if DF.UpdateTextDesigner then
                for i = 0, 4 do
                    local f = DF.testPartyFrames and DF.testPartyFrames[i]
                    if f then DF:UpdateTextDesigner(f, "all") end
                end
                for i = 1, 40 do
                    local f = DF.testRaidFrames and DF.testRaidFrames[i]
                    if f then DF:UpdateTextDesigner(f, "all") end
                end
            end
        end, "text_designer")
    end


    local secAuras = CreateSection(panel, L["Auras"], "auras")
    panel.showAurasCheck = secAuras:AddCheckbox(L["Show Auras"], "testShowAuras", function(enabled, isRaidMode)



        if not isRaidMode and DF.testMode then
            if enabled then
                DF:RefreshTestFramesWithLayout()
            elseif DF.testPartyFrames then
                for i = 0, 4 do
                    local f = DF.testPartyFrames[i]
                    if f and f:IsShown() then DF:UpdateTestAuras(f) end
                end
            end
        elseif isRaidMode and DF.raidTestMode and DF.testRaidFrames then
            for i = 1, 40 do
                local f = DF.testRaidFrames[i]
                if f and f:IsShown() then DF:UpdateTestAuras(f) end
            end
        end


        if panel.RefreshDependentEnabled then panel.RefreshDependentEnabled() end
    end, "auras_buffs")
    panel.showDispelGlowCheck = secAuras:AddCheckbox(L["Dispel Overlay"], "testShowDispelGlow", function()
        if DF.testMode or DF.raidTestMode then DF:UpdateAllTestDispelGlow() end
    end, "auras_dispel")
    panel.showMissingBuffCheck = secAuras:AddCheckbox(L["Missing Buff"], "testShowMissingBuff", function()
        if DF.testMode or DF.raidTestMode then DF:UpdateAllTestMissingBuff() end
    end, "auras_missingbuffs")
    panel.showADCheck = secAuras:AddCheckbox(L["Aura Designer"], "testShowAuraDesigner", function(enabled)
        if DF.testMode or DF.raidTestMode then DF:UpdateAllTestAuraDesigner() end
    end, "auras_auradesigner")


    local auraSliderRow = CreateFrame("Frame", nil, secAuras.content)
    auraSliderRow:SetHeight(18)

    local buffLabel = auraSliderRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    buffLabel:SetPoint("LEFT", 0, 0)
    buffLabel:SetText(L["Buffs:"])
    buffLabel:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

    local buffSlider = CreateThemedSlider(auraSliderRow, 55, 0, 5, 1)
    buffSlider:SetPoint("LEFT", buffLabel, "RIGHT", 5, 0)
    local buffValue = auraSliderRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    buffValue:SetPoint("LEFT", buffSlider, "RIGHT", 4, 0)
    buffValue:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    panel.buffValueText = buffValue

    local debuffLabel = auraSliderRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    debuffLabel:SetPoint("LEFT", buffValue, "RIGHT", 12, 0)
    debuffLabel:SetText(L["Debuffs:"])
    debuffLabel:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

    local debuffSlider = CreateThemedSlider(auraSliderRow, 55, 0, 5, 1)
    debuffSlider:SetPoint("LEFT", debuffLabel, "RIGHT", 5, 0)
    local debuffValue = auraSliderRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    debuffValue:SetPoint("LEFT", debuffSlider, "RIGHT", 4, 0)
    debuffValue:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    panel.debuffValueText = debuffValue


    local buffSliderDragging = false
    buffSlider:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" then
            buffSliderDragging = true
            DF:OnSliderDragStart(function() if DF.RefreshTestFrames then DF:RefreshTestFrames() end end)
        end
    end)
    buffSlider:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" and buffSliderDragging then
            buffSliderDragging = false
            DF:OnSliderDragStop()
        end
    end)
    buffSlider:HookScript("OnValueChanged", function(self, value)
        value = math.floor(value + 0.5)





        local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
        local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
        db.testBuffCount = value
        buffValue:SetText(value)
        if DF.raidTestMode then DF:ThrottledUpdateRaidTestFrames()
        elseif DF.testMode then DF:ThrottledUpdateAll() end
    end)
    panel.buffSlider = buffSlider


    local debuffSliderDragging = false
    debuffSlider:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" then
            debuffSliderDragging = true
            DF:OnSliderDragStart(function() if DF.RefreshTestFrames then DF:RefreshTestFrames() end end)
        end
    end)
    debuffSlider:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" and debuffSliderDragging then
            debuffSliderDragging = false
            DF:OnSliderDragStop()
        end
    end)
    debuffSlider:HookScript("OnValueChanged", function(self, value)
        value = math.floor(value + 0.5)

        local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
        local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
        db.testDebuffCount = value
        debuffValue:SetText(value)
        if DF.raidTestMode then DF:ThrottledUpdateRaidTestFrames()
        elseif DF.testMode then DF:ThrottledUpdateAll() end
    end)
    panel.debuffSlider = debuffSlider


    panel.buffSliderLabel = buffLabel
    panel.debuffSliderLabel = debuffLabel





    panel.RefreshDependentEnabled = function()
        local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
        local adb = isRaidMode and DF:GetRaidDB() or DF:GetDB()
        local aurasOn = adb and adb.testShowAuras and true or false
        if panel.buffSlider and panel.buffSlider.SetEnabled then
            panel.buffSlider:SetEnabled(aurasOn)
        end
        if panel.debuffSlider and panel.debuffSlider.SetEnabled then
            panel.debuffSlider:SetEnabled(aurasOn)
        end
        local lr, lg, lb = C_TEXT.r, C_TEXT.g, C_TEXT.b
        if not aurasOn then lr, lg, lb = C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b end
        if panel.buffSliderLabel then panel.buffSliderLabel:SetTextColor(lr, lg, lb) end
        if panel.debuffSliderLabel then panel.debuffSliderLabel:SetTextColor(lr, lg, lb) end
        if panel.buffValueText then panel.buffValueText:SetTextColor(lr, lg, lb) end
        if panel.debuffValueText then panel.debuffValueText:SetTextColor(lr, lg, lb) end





















        local groupTargetingAvailable = not isRaidMode
        if panel.showTargetedListCheck  then panel.showTargetedListCheck:SetEnabled(groupTargetingAvailable) end
        if panel.animTargetedListCheck  then panel.animTargetedListCheck:SetEnabled(groupTargetingAvailable) end
    end

    secAuras:AddWidget(auraSliderRow, 22)


    local secIndicators = CreateSection(panel, L["Indicators & Icons"], "indicators")























    local defSliderRow = CreateFrame("Frame", nil, secIndicators.content)
    defSliderRow:SetHeight(18)

    local defLabel = defSliderRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    defLabel:SetPoint("LEFT", 0, 0)
    defLabel:SetText(L["Defensives:"])
    defLabel:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

    local defSlider = CreateThemedSlider(defSliderRow, 55, 0, 5, 1)
    defSlider:SetPoint("LEFT", defLabel, "RIGHT", 5, 0)
    local defValue = defSliderRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    defValue:SetPoint("LEFT", defSlider, "RIGHT", 4, 0)
    defValue:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    panel.defValueText = defValue

    local defSliderDragging = false
    defSlider:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" then
            defSliderDragging = true
            DF:OnSliderDragStart(function() if DF.RefreshTestFrames then DF:RefreshTestFrames() end end)
        end
    end)
    defSlider:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" and defSliderDragging then
            defSliderDragging = false
            DF:OnSliderDragStop()
        end
    end)
    defSlider:HookScript("OnValueChanged", function(self, value)
        value = math.floor(value + 0.5)

        local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
        local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
        db.testDefensiveCount = value
        defValue:SetText(value)



        if panel.showDefensivesCheck then
            panel.showDefensivesCheck:SetChecked(value > 0)
        end
        if DF.raidTestMode then DF:ThrottledUpdateRaidTestFrames()
        elseif DF.testMode then DF:ThrottledUpdateAll() end
    end)
    panel.defSlider = defSlider
    panel.defSliderLabel = defLabel
    panel.showTargetedListCheck = secIndicators:AddCheckbox(L["Targeted List"], "testShowTargetedList", function()
        if DF.testMode or DF.raidTestMode then DF:UpdateAllTestTargetedList() end
    end, "indicators_targetedlist")
    panel.animTargetedListCheck = secIndicators:AddCheckbox(L["Animate Targeted List"], "testAnimateTargetedList", function()
        if DF.testMode or DF.raidTestMode then DF:UpdateAllTestTargetedList() end
    end)
    panel.showPersonalTargetedCheck = secIndicators:AddCheckbox(L["Personal Targeted"], "testShowPersonalTargeted", function()
        if DF.testMode or DF.raidTestMode then DF:UpdateAllTestTargetedSpell() end
    end, "indicators_personal_targeted")




    do
        local tipLines = { L["The Targeted List is a party-only feature, so it does nothing in raid mode."] }
        if panel.showTargetedListCheck  then panel.showTargetedListCheck:SetDisabledTooltip(L["Party-only feature"], tipLines) end
        if panel.animTargetedListCheck  then panel.animTargetedListCheck:SetDisabledTooltip(L["Party-only feature"], tipLines) end
    end



    panel.showStatusIconsCheck = secIndicators:AddCheckbox(L["Icons"], "testShowStatusIcons", function()
        if DF.testMode or DF.raidTestMode then DF:RefreshTestFrames() end
    end, "indicators_icons")
























    local lastDefCount = {}
    panel.showDefensivesCheck = secIndicators:AddCheckbox(L["Defensives"], "testDefensiveCount",
        function(checked)




            local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
            local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
            local n = db.testDefensiveCount or 0
            if panel.defSlider then panel.defSlider:SetValue(n) end
            if panel.defValueText then panel.defValueText:SetText(n) end
            if DF.raidTestMode then DF:ThrottledUpdateRaidTestFrames()
            elseif DF.testMode then DF:ThrottledUpdateAll() end
        end,
        "auras_defensiveicon",
        function(db, checked)
            local modeKey = (DF.GUI and DF.GUI.SelectedMode == "raid") and "raid" or "party"
            if checked then
                local restore = lastDefCount[modeKey]
                if not restore or restore <= 0 then restore = 1 end
                db.testDefensiveCount = restore
            else


                local cur = db.testDefensiveCount or 0
                if cur > 0 then lastDefCount[modeKey] = cur end
                db.testDefensiveCount = 0
            end
        end)




    secIndicators:AddWidget(defSliderRow, 22)


    local secHighlights = CreateSection(panel, L["Highlights"], "highlights")
    panel.showSelectionCheck = secHighlights:AddCheckbox(L["Selection"], "testShowSelection", function()
        if DF.UpdateAllTestHighlights then DF:UpdateAllTestHighlights() end
    end, "indicators_highlights")
    panel.showAggroCheck = secHighlights:AddCheckbox(L["Aggro"], "testShowAggro", function()
        if DF.UpdateAllTestHighlights then DF:UpdateAllTestHighlights() end
    end, "indicators_highlights")




    local presetsFooter = CreateFrame("Frame", nil, panel)
    presetsFooter:SetPoint("BOTTOMLEFT", 0, 0)
    presetsFooter:SetPoint("BOTTOMRIGHT", 0, 0)
    presetsFooter:SetHeight(58)

    local presetSep = presetsFooter:CreateTexture(nil, "ARTWORK")
    presetSep:SetPoint("TOPLEFT", 0, 0)
    presetSep:SetPoint("TOPRIGHT", 0, 0)
    presetSep:SetHeight(1)
    presetSep:SetColorTexture(1, 1, 1, 0.06)

    local presetLabel = presetsFooter:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    presetLabel:SetPoint("TOPLEFT", 12, -8)
    presetLabel:SetText(L["QUICK PRESETS"])
    presetLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.7)
    panel.presetLabel = presetLabel



    local presets = {"DEFAULT", "AURAS", "COMBAT", "HEALER", "FULL"}
    local presetNames = {DEFAULT = L["Default"], AURAS = L["Auras"], COMBAT = L["Combat"],
        HEALER = L["Healer"], FULL = L["Full"]}
    local btnSpacing = 4
    local btnCount = #presets
    local btnWidth = math.floor((CONTENT_WIDTH - (btnSpacing * (btnCount - 1))) / btnCount)
    panel.presetBtns = {}

    for i, preset in ipairs(presets) do
        local btn = CreateFrame("Button", nil, presetsFooter, "BackdropTemplate")
        btn:SetPoint("TOPLEFT", 12 + (i - 1) * (btnWidth + btnSpacing), -26)




        DF.GUI:StyleButton(btn, { width = btnWidth, height = 24, text = presetNames[preset] })
        btn.preset = preset
        btn:SetScript("OnClick", function(self)
            DF:ApplyTestPreset(self.preset)
            panel:UpdateState()
        end)
        panel.presetBtns[i] = btn
    end




    function panel:RecalculateLayout()
        local y = -HEADER_TOP
        for _, sec in ipairs(allSections) do
            sec:ClearAllPoints()
            sec:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, y)
            sec.content:SetHeight(sec:GetContentHeight())
            sec:SetHeight(sec:GetTotalHeight())
            y = y - sec:GetTotalHeight()
        end

        local totalHeight = HEADER_TOP + math.abs(y - (-HEADER_TOP)) + 62
        self:SetHeight(math.max(totalHeight, 200))
    end




    local function UpdateStateInternal(self, callbackEnabled)
        local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
        local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
        local themeColor = GetThemeColor()




        local scope = isRaidMode and "raid" or "party"
        local testActive = DF.IsTestModeOwnedBy and DF:IsTestModeOwnedBy(scope, "user")
            or (not DF.IsTestModeOwnedBy and IsTestActive())


        self.title:SetText(L["Test Mode"])
        self.title:SetTextColor(themeColor.r, themeColor.g, themeColor.b)


        local badgeLabel = isRaidMode and L["Raid"] or L["Party"]
        self.badge.text:SetText(badgeLabel)
        self.badge:SetSize(self.badge.text:GetStringWidth() + 14, 18)
        self.badge:SetBackdropColor(themeColor.r * 0.15, themeColor.g * 0.15, themeColor.b * 0.15, 1)
        self.badge:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 0.3)
        self.badge.text:SetTextColor(themeColor.r, themeColor.g, themeColor.b)







        if self.toggleBtn.ApplyThemeColor then self.toggleBtn.ApplyThemeColor(themeColor) end
        self.toggleBtn:SetActive(testActive)
        if testActive then
            self.toggleBtn.Text:SetText(L["Disable Test Mode"])
            self.toggleBtn.Text:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
        else
            self.toggleBtn.Text:SetText(L["Enable Test Mode"])
            self.toggleBtn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        end


        local maxFrames = isRaidMode and 40 or 5
        local fcKey = isRaidMode and "raidTestFrameCount" or "testFrameCount"
        local currentCount = db[fcKey] or (isRaidMode and 10 or 5)
        self.frameCountSlider:SetMinMaxValues(1, maxFrames)
        self.frameCountSlider:SetValue(currentCount)
        if self.frameCountSlider.UpdateTheme then self.frameCountSlider:UpdateTheme() end
        self.frameCountValue:SetText(tostring(currentCount))
        self.frameCountValue:SetTextColor(themeColor.r, themeColor.g, themeColor.b)


        self.animHealthCheck:SetChecked(db.testAnimateHealth)
        self.showPetsCheck:SetChecked(db.testShowPets ~= false)
        self.showAbsorbsCheck:SetChecked(db.testShowAbsorbs)
        self.showHealPredictCheck:SetChecked(db.testShowHealPrediction ~= false)
        self.showOutOfRangeCheck:SetChecked(db.testShowOutOfRange)
        self.showReducedMaxCheck:SetChecked(db.testShowReducedMaxHealth ~= false)
        if self.showTextDesignerCheck then
            self.showTextDesignerCheck:SetChecked(db.testShowTextDesigner ~= false)
        end




        if self.showLabelsCheck then
            self.showLabelsCheck:SetChecked(db.testShowLabels)
        end
        self.showAurasCheck:SetChecked(db.testShowAuras)
        self.showDispelGlowCheck:SetChecked(db.testShowDispelGlow)
        self.showMissingBuffCheck:SetChecked(db.testShowMissingBuff)
        self.showADCheck:SetChecked(db.testShowAuraDesigner)




        self.showTargetedListCheck:SetChecked(not isRaidMode and db.testShowTargetedList)
        self.animTargetedListCheck:SetChecked(not isRaidMode and db.testAnimateTargetedList)
        self.showPersonalTargetedCheck:SetChecked(db.testShowPersonalTargeted ~= false)
        self.showStatusIconsCheck:SetChecked(db.testShowStatusIcons ~= false)
        self.showSelectionCheck:SetChecked(db.testShowSelection)
        self.showAggroCheck:SetChecked(db.testShowAggro)


        local buffCount = db.testBuffCount or 3
        self.buffSlider:SetValue(buffCount)
        self.buffValueText:SetText(buffCount)
        if self.buffSlider.UpdateTheme then self.buffSlider:UpdateTheme() end
        local debuffCount = db.testDebuffCount or 3
        self.debuffSlider:SetValue(debuffCount)
        self.debuffValueText:SetText(debuffCount)
        if self.debuffSlider.UpdateTheme then self.debuffSlider:UpdateTheme() end



        if self.defSlider then
            local defCount = db.testDefensiveCount or 0
            self.defSlider:SetValue(defCount)
            self.defValueText:SetText(defCount)
            if self.defSlider.UpdateTheme then self.defSlider:UpdateTheme() end
        end



        if self.showDefensivesCheck then
            self.showDefensivesCheck:SetChecked((db.testDefensiveCount or 0) > 0)
        end




        if self.RefreshDependentEnabled then self.RefreshDependentEnabled() end


        local savedSections = DF.db and DF.db.testPanelSections
        for _, sec in ipairs(allSections) do
            if savedSections and sec.sectionKey and savedSections[sec.sectionKey] ~= nil then
                sec:SetExpanded(savedSections[sec.sectionKey])
            end
            sec:UpdateBadge()
        end

        self:RefreshPresetHighlight()


        self:RecalculateLayout()

        if callbackEnabled and DF.GUI and DF.GUI.UpdateTestButtonState then
            DF.GUI.UpdateTestButtonState()
        end
    end










    function panel:RefreshPresetHighlight()
        if not self.presetBtns then return end
        local themeColor = GetThemeColor()
        local activePreset = DF.GetActiveTestPreset and DF:GetActiveTestPreset() or nil
        for _, btn in ipairs(self.presetBtns) do
            local isActive = btn.preset == activePreset
            btn:SetActive(isActive)
            if isActive then
                btn.Text:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
            else
                btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            end
        end
    end

    function panel:UpdateState()
        UpdateStateInternal(self, true)
    end

    function panel:UpdateStateNoCallback()
        UpdateStateInternal(self, false)
    end




    panel:SetScript("OnShow", function(self)
        ApplyScale(self)
        self:UpdateState()
    end)

    DF.TestPanel = panel
    return panel
end

function DF:ToggleTestPanel()
    local panel = DF:CreateTestPanel()
    if panel:IsShown() then
        panel:Hide()
    else
        panel:UpdateState()
        panel:Show()




        local scope = (DF.GUI and DF.GUI.SelectedMode == "raid") and "raid" or "party"
        DF:SetTestModeOwner(scope, "user", true)
        panel:UpdateState()
    end
end
