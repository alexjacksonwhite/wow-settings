





local DF = DandersFrames
local L = DF.L










DF.TestData = {
    units = {





















        {name = "Tankerino", class = "WARRIOR", role = "TANK", specID = 73, health = 1.0, maxHealth = 100000, absorb = 0.20, healAbsorb = 0, healPrediction = 0.15, status = nil, outOfRange = false, isLeader = true, raidTarget = 8, dispelType = nil, centerStatus = nil, isMainTank = true, power = 1.0, isAFK = true, isPhased = false, inVehicle = false, isBGCarrier = false, isInCombat = true, reducedMaxPct = 0.20, showDefensive = false, showMissingBuff = false, showReadyCheck = false, showImportantDebuff = false},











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

            level = -1,
            classification = "worldboss",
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


            targetName = (not isDead) and ((testRoles[i] == "HEALER") and testNames[1] or bossNames[1]) or nil,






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


        powerPercent = data.power or 0.8,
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


        targetName = (not data.status) and ((data.role == "HEALER") and units[1].name or bossNames[1]) or nil,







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


    local testData = DF:GetTestDataForFrame(frame, index, isRaid, isBoss)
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


    local testData = DF:GetTestDataForFrame(frame, index, isRaid, isBoss)
    if not testData then return end






    frame.dfTestIsDead = (testData.status == "Dead") or nil











    frame.dfTestShowDefensive = testData.showDefensive
    frame.dfTestShowMissingBuff = testData.showMissingBuff
    frame.dfTestShowDebuffs = testData.showDebuffs





    frame.dfTestShowImportantDebuff = testData.showImportantDebuff







    frame.dfIsDead = (testData.status == "Dead") or (testData.status == "Offline") or false
    frame.dfIsOffline = (testData.status == "Offline") or false
    frame.dfClassToken = testData.class


    frame.dfTestReaction = testData.reaction
    frame.dfTestTapped = testData.isTapped or nil



    frame.dfHealthPct = testData.healthPercent or 1

    frame.dfTestMaxHealth = testData.maxHealth
    frame.dfTestCurrentHealth = testData.currentHealth

    local db = DF:GetFrameDB(frame)


    local isTestOutOfRange = db.testShowOutOfRange and testData.outOfRange and not testData.status
    frame.dfInRange = not isTestOutOfRange
    

    frame.healthBar:SetMinMaxValues(0, 1)
    local healthValue = testData.healthPercent
    
    DF.SetBarValueSmoothed(frame.healthBar, healthValue, db.smoothBars)



    DF:NoteResourceBarWanted(frame, DF:TestResourceBarWanted(frame, db, testData))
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
            DF:SetUpgradedStatusIcon(frame.leaderIcon.texture, testData.isLeader
                and "Interface\\GroupFrame\\UI-Group-LeaderIcon"
                or "Interface\\GroupFrame\\UI-Group-AssistantIcon")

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
            DF:SetCombatStatusIcon(frame.combatIcon.texture)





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



function DF:TestResourceBarWanted(frame, db, testData)
    if not (db.resourceBarEnabled and testData) then return false end
















    local selfIndex = frame.isRaidFrame and 1 or 0
    local soloScoped = (frame.isPinnedFrame and true) or (testData.index == selfIndex)
    return DF:ShouldShowResourceBar(nil, db, testData.role, testData.class, soloScoped)
end


function DF:UpdateTestPowerBar(frame, testData)
    if not frame then return end

    local db = DF:GetFrameDB(frame)


    if not db.resourceBarEnabled then
        if frame.dfPowerBar then frame.dfPowerBar:Hide() end
        return
    end

    local showBar = DF:TestResourceBarWanted(frame, db, testData)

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



    if DF.UpdateTestManaStrip then
        local isSelf
        if frame.dfUFUnit then
            isSelf = frame.dfUFUnit == "player"
        else
            isSelf = not frame.isPinnedFrame and testData.index == (frame.isRaidFrame and 1 or 0)
        end
        DF:UpdateTestManaStrip(frame, db, isSelf)
    end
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
    if DF.NotifyTestModeChanged then DF:NotifyTestModeChanged("party") end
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
    if DF.NotifyTestModeChanged then DF:NotifyTestModeChanged("party") end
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
    if DF.NotifyTestModeChanged then DF:NotifyTestModeChanged("raid") end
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
    if DF.NotifyTestModeChanged then DF:NotifyTestModeChanged("raid") end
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




























function DF:CreateTestPanelKit(opts)
    local kit = { sections = {} }
    local GUIColors  = DF.GUI.Colors
    local C_PANEL    = GUIColors.panel
    local C_ELEMENT  = GUIColors.element
    local C_BORDER   = GUIColors.border
    local C_HOVER    = GUIColors.hover
    local C_TEXT     = GUIColors.text
    local C_TEXT_DIM = GUIColors.textDim
    local CONTENT_WIDTH = opts.contentWidth
    local GetThemeColor = opts.themeColor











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
            local db = opts.getDB()
            if setValue then
                setValue(db, container.checked)
            elseif db then
                db[dbKey] = container.checked
            end
            if callback then callback(container.checked, opts.callbackArg and opts.callbackArg()) end
            if opts.afterToggle then opts.afterToggle(container) end

            if container.section and container.section.UpdateBadge then
                container.section:UpdateBadge()
            end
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




    local allSections = kit.sections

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

            if self.sectionKey and opts.saveSection then opts.saveSection(self.sectionKey, self.expanded) end
            if opts.relayout then opts.relayout() end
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

    kit.Checkbox = CreateThemedCheckbox
    kit.Slider = CreateThemedSlider
    kit.Section = CreateSection
    return kit
end



























local POPUP_WIDTH  = 272
local RAIL_WIDTH   = 52
local PANE_PAD     = 8
local HEADER_H     = 30
local CHIP_H       = 18
local CHIP_GAP     = 4
local MIN_HEIGHT   = 200
local TEST_ICONS   = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"



local function SafeCall(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if not ok then
        if geterrorhandler then geterrorhandler()(a) end
        return nil
    end
    return a, b, c
end

local function ResolveValue(v)
    if type(v) == "function" then return (SafeCall(v)) end
    return v
end




local function PopupMemory()
    local ws = DF.GetWindowState and DF:GetWindowState()
    if type(ws) ~= "table" then
        DF._testPopupMemory = DF._testPopupMemory or {}
        ws = { testPopup = DF._testPopupMemory }
    end
    if type(ws.testPopup) ~= "table" then ws.testPopup = {} end
    if type(ws.testPopup.sections) ~= "table" then ws.testPopup.sections = {} end
    return ws.testPopup
end



function DF:TestModeSettingsLink(pageId)
    local function open()
        local GUI = DF.GUI
        if not (GUI and GUI.SelectTab) then return end
        if not DF.GUIFrame then
            if DF.ToggleGUI then DF:ToggleGUI() end
        elseif not DF.GUIFrame:IsShown() then
            DF.GUIFrame:Show()
        end
        GUI.SelectTab(pageId)
    end
    return open, L["Click to open settings"]
end

function DF:CreateTestPanel()
    if DF.TestPanel then return DF.TestPanel end

    local GUI = DF.GUI
    local C_BG, C_PANEL, C_BORDER = GUI.Colors.background, GUI.Colors.panel, GUI.Colors.border
    local C_TEXT, C_TEXT_DIM = GUI.Colors.text, GUI.Colors.textDim




    local panel = CreateFrame("Frame", "DandersFramesTestPanel", UIParent, "BackdropTemplate")
    panel:SetSize(POPUP_WIDTH, 320)
    panel:SetPoint("CENTER", UIParent, "CENTER", 300, 0)
    panel:SetFrameStrata("FULLSCREEN_DIALOG")
    panel:SetFrameLevel(100)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    GUI:CreatePanelBackdrop(panel, { bgAlpha = C_BG.a, borderColor = { r = 0, g = 0, b = 0, a = 1 } })
    panel:Hide()
    tinsert(UISpecialFrames, "DandersFramesTestPanel")






    local state = { modeId = nil, sectionId = nil, builtFor = nil, entered = false, switching = false }
    panel.state = state

    local function CurrentMode() return state.modeId and DF:GetTestMode(state.modeId) or nil end

    local function ModeAccent(def)
        local c = def and ResolveValue(def.accent)
        if type(c) ~= "table" then c = GUI:GetAccent() end
        return c
    end




    local rail = GUI:CreateIconRail(panel, {
        width = RAIL_WIDTH, itemHeight = 40, iconSize = 16, iconTop = 6,
        labelGap = 3, labelInset = 1, spacing = 1, paddingTop = 6, paddingBottom = 6,
        onSelect = function(id) panel:OnRailPick(id) end,
    })
    rail:SetPoint("TOPLEFT", panel, "TOPLEFT", 1, -1)
    rail:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 1, 1)
    local railBg = rail:CreateTexture(nil, "BACKGROUND", nil, -1)
    railBg:SetTexture("Interface\\Buttons\\WHITE8x8")
    railBg:SetAllPoints(rail)
    railBg:SetVertexColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.35)
    local railEdge = rail:CreateTexture(nil, "BORDER")
    railEdge:SetTexture("Interface\\Buttons\\WHITE8x8")
    railEdge:SetPoint("TOPRIGHT", rail, "TOPRIGHT", 0, 0)
    railEdge:SetPoint("BOTTOMRIGHT", rail, "BOTTOMRIGHT", 0, 0)
    railEdge:SetWidth(1)
    railEdge:SetVertexColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.6)

    rail:EnableMouse(true)
    rail:RegisterForDrag("LeftButton")
    rail:SetScript("OnDragStart", function() panel:StartMoving() end)
    rail:SetScript("OnDragStop", function() panel:StopMovingOrSizing() end)
    panel.rail = rail

    local paneX = RAIL_WIDTH + 1 + PANE_PAD
    local contentW = POPUP_WIDTH - paneX - PANE_PAD - 1




    local closeBtn = GUI:CreateCloseButton(panel, {
        size = 18,
        onClick = function() panel:Hide() end,
    })
    closeBtn:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -6, -6)
    panel.closeBtn = closeBtn

    local previewBtn = GUI:CreateGlyphButton(panel, {
        size = 18, iconSize = 14,
        texture = TEST_ICONS .. "preview.png",
        tooltip = function()
            local def = CurrentMode()
            local on = def and def.isPreviewOn and SafeCall(def.isPreviewOn)
            return { title = on and L["Disable Test Mode"] or L["Enable Test Mode"] }
        end,
        onClick = function() panel:TogglePreview() end,
    })
    previewBtn:SetPoint("RIGHT", closeBtn, "LEFT", -4, 0)
    panel.previewBtn = previewBtn

    local title = panel:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    title:SetPoint("TOPLEFT", panel, "TOPLEFT", paneX, -10)
    title:SetPoint("RIGHT", previewBtn, "LEFT", -6, 0)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
    panel.title = title




    local chips = CreateFrame("Frame", nil, panel)
    chips:SetPoint("TOPLEFT", panel, "TOPLEFT", paneX, -HEADER_H)
    chips:SetSize(contentW, 1)
    local chipPool, chipCount, chipsHeight = {}, 0, 0
    panel.chips = chipPool




    local list = GUI:CreateRowList(panel, {
        width = contentW,
        store = function()
            local def = CurrentMode()
            return def and ResolveValue(def.store) or nil
        end,
        accent = function() return ModeAccent(CurrentMode()) end,
        onWrite = function(spec, value)
            local def = CurrentMode()
            if def and def.onChanged then SafeCall(def.onChanged, spec.key, value, spec) end

            panel:RefreshPresetHighlight()
        end,
    })
    panel.list = list






    local function ReportsCurrent(def)
        if not def.isCurrent then return true end
        return SafeCall(def.isCurrent) and true or false
    end







    function panel:ResolveMode()
        local cur = CurrentMode()
        if cur and ReportsCurrent(cur) and (cur.isCurrent or DF:IsTestModeAvailable(cur.id)) then
            return cur.id
        end
        local modes = DF:GetTestModeList()
        if not cur then
            local remembered = DF:GetTestMode(PopupMemory().mode or "")
            if remembered and DF:IsTestModeAvailable(remembered.id) and ReportsCurrent(remembered) then
                return remembered.id
            end
        end
        for _, def in ipairs(modes) do
            if def.isCurrent and ReportsCurrent(def) then return def.id end
        end
        for _, def in ipairs(modes) do
            if DF:IsTestModeAvailable(def.id) then return def.id end
        end
        if cur then return cur.id end
        return modes[1] and modes[1].id or nil
    end



    local function ResolveSection(modeId)
        local secs = DF:GetTestModeSections(modeId)
        local want = state.sectionId or PopupMemory().sections[modeId]
        for _, sec in ipairs(secs) do
            if sec.id == want then return sec end
        end
        return secs[1]
    end
    panel.ResolveSection = function(_, modeId) return ResolveSection(modeId) end




    local function RailItems()
        local items = {}
        local modes = DF:GetTestModeList()
        for i, def in ipairs(modes) do
            items[#items + 1] = {
                id = "mode:" .. def.id, icon = def.icon, label = def.label, slot = "top",
                accent = function() return ModeAccent(def) end,
                tooltip = function()
                    local name = ResolveValue(def.title) or ResolveValue(def.label)
                    local ok, why, lines = DF:IsTestModeAvailable(def.id)
                    if ok then return { title = name } end
                    local body = {}
                    if why then body[#body + 1] = why end
                    for _, line in ipairs(type(lines) == "table" and lines or {}) do body[#body + 1] = line end
                    return { title = name, lines = body }
                end,
                dividerAfter = (i == #modes),
            }
        end
        local cur = CurrentMode()
        if cur then
            for _, sec in ipairs(DF:GetTestModeSections(cur.id)) do
                items[#items + 1] = {
                    id = "sec:" .. sec.id, icon = sec.icon, label = sec.label, slot = "top",
                    tooltip = sec.title or sec.label,
                    accent = function() return ModeAccent(CurrentMode()) end,
                }
            end
        end
        return items
    end

    local function PaintRailModes()
        for _, def in ipairs(DF:GetTestModeList()) do
            local id = "mode:" .. def.id
            local isCur = def.id == state.modeId
            rail:SetFilled(id, isCur)


            rail:SetDisabled(id, (not isCur) and not DF:IsTestModeAvailable(def.id))
        end
    end


    function panel:LayoutChips()
        local x, y = 0, 0
        for i = 1, chipCount do
            local btn = chipPool[i]
            local w = math.max(28, math.ceil((btn.Text:GetStringWidth() or 0) + 12))
            btn:SetWidth(w)
            if x > 0 and x + w > contentW then
                x = 0
                y = y + CHIP_H + CHIP_GAP
            end
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", chips, "TOPLEFT", x, -y)
            x = x + w + CHIP_GAP
        end
        chipsHeight = chipCount > 0 and (y + CHIP_H) or 0
        chips:SetHeight(math.max(chipsHeight, 1))
    end

    function panel:BuildChips()
        local def = CurrentMode()
        local presets = def and ResolveValue(def.presets)
        chipCount = 0
        for i, preset in ipairs(type(presets) == "table" and presets or {}) do
            local btn = chipPool[i]
            if not btn then
                btn = CreateFrame("Button", nil, chips, "BackdropTemplate")

                GUI:StyleButton(btn, { height = CHIP_H, text = "", font = "DFFontHighlightSmall", fitText = false })
                btn:SetScript("OnClick", function(self) panel:ApplyPreset(self.presetId) end)
                chipPool[i] = btn
            end
            btn.presetId = preset.id
            btn.Text:SetText(ResolveValue(preset.label) or tostring(preset.id))
            btn:Show()
            chipCount = i
        end
        for i = chipCount + 1, #chipPool do chipPool[i]:Hide() end
        self:LayoutChips()
    end


    function panel:Relayout()
        local h = math.max(math.ceil(rail:GetContentHeight()) + 2, MIN_HEIGHT)
        local top = HEADER_H + chipsHeight + (chipsHeight > 0 and 8 or 0)
        list:ClearAllPoints()
        list:SetPoint("TOPLEFT", panel, "TOPLEFT", paneX, -top)
        list:SetMaxHeight(math.max(h - top - PANE_PAD, 40))
        self:SetHeight(h)
    end

    function panel:RefreshPresetHighlight()
        local def = CurrentMode()
        local active = def and def.activePreset and SafeCall(def.activePreset)
        local c = ModeAccent(def)
        for i = 1, chipCount do
            local btn = chipPool[i]
            local isActive = active ~= nil and btn.presetId == active


            if btn.ApplyThemeColor then btn.ApplyThemeColor(c) end
            btn:SetActive(isActive)
            if isActive then
                btn.Text:SetTextColor(c.r, c.g, c.b)
            else
                btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            end
        end
    end

    function panel:RefreshHeader(sec)
        local def = CurrentMode()
        sec = sec or (def and ResolveSection(def.id))
        title:SetText(sec and (ResolveValue(sec.title) or ResolveValue(sec.label)) or L["Test Mode"])
        local c = ModeAccent(def)
        title:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        if def and def.isPreviewOn then
            local on = SafeCall(def.isPreviewOn) and true or false
            previewBtn:SetGlyph(TEST_ICONS .. (on and "preview.png" or "preview_off.png"),
                on and c or C_TEXT_DIM)
            previewBtn:Show()
        else
            previewBtn:Hide()
        end
    end


    function panel:Rebuild()
        local def = CurrentMode()
        rail:SetItems(RailItems())
        PaintRailModes()
        local sec = def and ResolveSection(def.id) or nil
        state.sectionId = sec and sec.id or nil
        rail:Select(sec and ("sec:" .. sec.id) or nil, true)
        self:BuildChips()
        list:Clear()
        if sec then SafeCall(sec.build, list, def) end
        self:Relayout()
        list:Refresh()
        self:RefreshHeader(sec)
        self:RefreshPresetHighlight()
        state.builtFor = (state.modeId or "") .. "|" .. (state.sectionId or "")


        if C_Timer and C_Timer.After then
            C_Timer.After(0, function()
                if panel:IsShown() then panel:LayoutChips(); panel:Relayout() end
            end)
        end
    end


    function panel:RefreshView()
        PaintRailModes()
        rail:Refresh(true)
        list:Refresh()
        self:RefreshHeader()
        self:RefreshPresetHighlight()
    end







    local function RunSwitch(fromDef, fromId, toId)
        state.switching = true
        if fromDef then SafeCall(fromDef.onExit, toId) end
        local toDef = toId and DF:GetTestMode(toId)
        if toDef then SafeCall(toDef.onEnter, fromId) end
        state.switching = false
    end

    function panel:SelectMode(id)
        if id == state.modeId or not DF:GetTestMode(id) then return end
        if not DF:IsTestModeAvailable(id) then return end
        local fromId, fromDef = state.modeId, CurrentMode()
        state.modeId, state.sectionId = id, nil
        PopupMemory().mode = id
        if state.entered then RunSwitch(fromDef, fromId, id) end
        self:UpdateState()
    end

    function panel:SelectSection(id)
        if id == state.sectionId then return end
        state.sectionId = id
        if state.modeId then PopupMemory().sections[state.modeId] = id end
        self:UpdateState()
    end

    function panel:OnRailPick(id)
        local kind, key = tostring(id):match("^(%a+):(.+)$")
        if kind == "mode" then
            self:SelectMode(key)
        elseif kind == "sec" then
            self:SelectSection(key)
        end
    end

    function panel:ApplyPreset(presetId)
        local def = CurrentMode()
        if not (def and def.applyPreset) then return end
        SafeCall(def.applyPreset, presetId)
        self:UpdateState()
    end




    function panel:TogglePreview()
        local def = CurrentMode()
        if not (def and def.togglePreview) then return end
        SafeCall(def.togglePreview)
        if def.isPreviewOn and not SafeCall(def.isPreviewOn) then
            self:Hide()
        else
            self:UpdateState()
        end
    end


    function panel:EnterCurrentMode()
        if state.entered then return end
        state.entered = true
        local def = CurrentMode()
        if def then
            state.switching = true
            SafeCall(def.onEnter, nil)
            state.switching = false
        end
    end




    local function UpdateStateInternal(self, callbackEnabled)
        if not state.switching then
            local want = self:ResolveMode()
            if want ~= state.modeId then


                local fromId, fromDef = state.modeId, CurrentMode()
                state.modeId, state.sectionId = want, nil
                if want then PopupMemory().mode = want end
                if state.entered then RunSwitch(fromDef, fromId, want) end
            end
        end
        local def = CurrentMode()
        local sec = def and ResolveSection(def.id)
        local key = (state.modeId or "") .. "|" .. (sec and sec.id or "")
        if key ~= state.builtFor then
            self:Rebuild()
        else
            self:RefreshView()
        end
        if callbackEnabled and GUI.UpdateTestButtonState then
            GUI.UpdateTestButtonState()
        end
    end

    function panel:UpdateState()
        UpdateStateInternal(self, true)
    end

    function panel:UpdateStateNoCallback()
        UpdateStateInternal(self, false)
    end



    DF:OnTestModesChanged(function()
        state.builtFor = nil
        if panel:IsShown() then panel:UpdateStateNoCallback() end
    end)




    panel:SetScript("OnShow", function(self)
        self:SetScale(DF:GetWindowState().scale or 1.0)
        self:UpdateState()
    end)

    panel:SetScript("OnHide", function()




        local def = CurrentMode()
        if state.entered and def then
            state.switching = true
            SafeCall(def.onExit, nil)
            state.switching = false
        end
        state.entered = false
        state.modeId, state.sectionId, state.builtFor = nil, nil, nil
        DF:SetTestModeOwner("party", "user", false)
        DF:SetTestModeOwner("raid", "user", false)
        if GUI.UpdateTestButtonState then GUI.UpdateTestButtonState() end
    end)

    DF.TestPanel = panel
    return panel
end

function DF:ToggleTestPanel()
    local panel = DF:CreateTestPanel()
    if panel:IsShown() then
        panel:Hide()
        return
    end
    panel:UpdateState()
    panel:Show()




    panel:EnterCurrentMode()
    panel:UpdateState()
end








local GROUP_SCOPES = { party = true, raid = true }

local function GroupDB(scope)
    return scope == "raid" and DF:GetRaidDB() or DF:GetDB()
end

local function GroupIsRaidView()
    return DF.GUI and DF.GUI.SelectedMode == "raid" or false
end




local function ModuleOwnsTestMode()
    local GUI = DF.GUI
    local def = GUI and GUI.GetModule and GUI:GetModule()
    local id = def and def.testModeId
    if type(id) == "function" then id = id() end
    return type(id) == "string" and DF:GetTestMode(id) ~= nil
end







local function SwitchGroupScope(scope)
    local GUI = DF.GUI
    if not GUI then return end
    local cur = GroupIsRaidView() and "raid" or "party"
    if cur == scope and not ModuleOwnsTestMode() then return end
    if not DF.GUIFrame and DF.CreateGUI then DF:CreateGUI() end
    if GUI.SelectModule then GUI:SelectModule("group", scope) end
end


local function RepaintGroupPreview(scope)
    if scope == "raid" then
        if DF.raidTestMode then
            DF:UpdateRaidTestFrames()








            C_Timer.After(0, function()
                if DF.raidTestMode and DF.UpdateRaidTestFrames then
                    DF:UpdateRaidTestFrames()
                end
            end)
        end
    elseif DF.testMode then



        DF:UpdateAllFrames_Now()
        if DF.RefreshTestFrames then DF:RefreshTestFrames() end
        C_Timer.After(0, function()
            if DF.testMode and DF.RefreshTestFrames then DF:RefreshTestFrames() end
        end)
    end
end


local function ThrottledGroupRepaint()
    if DF.raidTestMode then DF:ThrottledUpdateRaidTestFrames()
    elseif DF.testMode then DF:ThrottledUpdateAll() end
end

local function CountDragStart()
    DF:OnSliderDragStart(function() if DF.RefreshTestFrames then DF:RefreshTestFrames() end end)
end
local function CountDragStop() DF:OnSliderDragStop() end





local function GroupSwitch(rows, scope, label, key, pageId, after, extra)
    local spec = {
        label = label, key = key,
        default = TEST_TOGGLE_DEFAULT_ON[key] == true,
        onChanged = function(value)
            if after then after(value) end
            RepaintGroupPreview(scope)
        end,
    }
    if pageId then spec.link, spec.linkHint = DF:TestModeSettingsLink(pageId) end
    if extra then for k, v in pairs(extra) do spec[k] = v end end
    return rows:AddSwitch(spec)
end









local lastDefensiveCount = {}

local function BuildGeneral(rows, scope)
    GroupSwitch(rows, scope, L["Show Pets"], "testShowPets", "display_pets", function(on)
        if scope == "raid" then
            if not DF.raidTestMode then return end
            if on then
                if DF.InitializeTestRaidPetFrames then DF:InitializeTestRaidPetFrames() end
                if DF.UpdateAllRaidPetFrames then DF:UpdateAllRaidPetFrames(true) end
            elseif DF.HideAllTestRaidPetFrames then
                DF:HideAllTestRaidPetFrames()
            end
        else
            if not DF.testMode then return end
            if on then
                if DF.InitializeTestPetFrames then DF:InitializeTestPetFrames() end
                if DF.UpdateAllPetFrames then DF:UpdateAllPetFrames(true) end
            elseif DF.HideAllTestPetFrames then
                DF:HideAllTestPetFrames()
            end
        end
    end)
    GroupSwitch(rows, scope, L["Animate Health"], "testAnimateHealth", nil, function(on)
        local running = (scope == "raid") and DF.raidTestMode or DF.testMode
        if not running then return end
        if on then
            DF:StartTestAnimation()
        else


            local otherOn
            if scope == "raid" then
                otherOn = DF.testMode and DF:GetDB().testAnimateHealth
            else
                otherOn = DF.raidTestMode and DF:GetRaidDB().testAnimateHealth
            end
            if not otherOn then DF:StopTestAnimation() end
        end
    end)



    GroupSwitch(rows, scope, L["Indicator Info"], "testShowLabels", nil, function()
        if DF.UpdateTestLabels then DF:UpdateTestLabels() end
    end)

    local isRaid = scope == "raid"
    local fcKey = isRaid and "raidTestFrameCount" or "testFrameCount"
    rows:AddSlider({
        label = L["Frame Count"], key = fcKey,
        min = 1, max = isRaid and 40 or 5, step = 1,
        default = isRaid and 10 or 5,
        set = function(v) GroupDB(scope)[fcKey] = math.floor(v) end,
        onDragStart = function()
            DF:OnSliderDragStart(function()
                if DF.LightweightUpdateTestFrameCount then DF:LightweightUpdateTestFrameCount() end
            end)
        end,
        onDragStop = CountDragStop,
        onChanged = function()
            if isRaid and DF.raidTestMode then
                DF:ThrottledUpdateRaidTestFrames()
                if not DF.sliderDragging and DF.UpdateAllRaidPetFrames then DF:UpdateAllRaidPetFrames(true) end
            elseif not isRaid and DF.testMode then
                DF:ThrottledUpdateAll()
                if not DF.sliderDragging and DF.UpdateAllPetFrames then DF:UpdateAllPetFrames(true) end
            end

            C_Timer.After(0.1, function() DF:UpdatePermanentMoverAnchor(scope) end)
        end,
    })
end

local function BuildBars(rows, scope)
    GroupSwitch(rows, scope, L["Absorbs"], "testShowAbsorbs", "bars_absorb")
    GroupSwitch(rows, scope, L["Heal Prediction"], "testShowHealPrediction", "bars_healpred")
    GroupSwitch(rows, scope, L["Out of Range"], "testShowOutOfRange", "display_fading")
    GroupSwitch(rows, scope, L["Reduced Max Health"], "testShowReducedMaxHealth", "bars_health")

    if DF.UpdateTextDesigner then
        GroupSwitch(rows, scope, L["Text Designer"], "testShowTextDesigner", "text_designer", function()
            if not DF.UpdateTextDesigner then return end
            for i = 0, 4 do
                local f = DF.testPartyFrames and DF.testPartyFrames[i]
                if f then DF:UpdateTextDesigner(f, "all") end
            end
            for i = 1, 40 do
                local f = DF.testRaidFrames and DF.testRaidFrames[i]
                if f then DF:UpdateTextDesigner(f, "all") end
            end
        end)
    end
end

local function BuildAuras(rows, scope)
    GroupSwitch(rows, scope, L["Show Auras"], "testShowAuras", "auras_buffs", function(on)


        if scope == "party" and DF.testMode then
            if on then
                DF:RefreshTestFramesWithLayout()
            elseif DF.testPartyFrames then
                for i = 0, 4 do
                    local f = DF.testPartyFrames[i]
                    if f and f:IsShown() then DF:UpdateTestAuras(f) end
                end
            end
        elseif scope == "raid" and DF.raidTestMode and DF.testRaidFrames then
            for i = 1, 40 do
                local f = DF.testRaidFrames[i]
                if f and f:IsShown() then DF:UpdateTestAuras(f) end
            end
        end
    end)



    local function aurasOff() return not GroupDB(scope).testShowAuras end
    rows:AddSlider({
        label = L["Buffs"], key = "testBuffCount", min = 0, max = 5, step = 1, default = 3,
        disabled = aurasOff,
        onDragStart = CountDragStart, onDragStop = CountDragStop,
        onChanged = ThrottledGroupRepaint,
    })
    rows:AddSlider({
        label = L["Debuffs"], key = "testDebuffCount", min = 0, max = 5, step = 1, default = 3,
        disabled = aurasOff,
        onDragStart = CountDragStart, onDragStop = CountDragStop,
        onChanged = ThrottledGroupRepaint,
    })
    GroupSwitch(rows, scope, L["Dispel Overlay"], "testShowDispelGlow", "auras_dispel", function()
        if DF.testMode or DF.raidTestMode then DF:UpdateAllTestDispelGlow() end
    end)
    GroupSwitch(rows, scope, L["Missing Buff"], "testShowMissingBuff", "auras_missingbuffs", function()
        if DF.testMode or DF.raidTestMode then DF:UpdateAllTestMissingBuff() end
    end)
    GroupSwitch(rows, scope, L["Aura Designer"], "testShowAuraDesigner", "auras_auradesigner", function()
        if DF.testMode or DF.raidTestMode then DF:UpdateAllTestAuraDesigner() end
    end)
end

local function BuildIcons(rows, scope)





    rows:AddHeading(L["Defensive Icon"])
    local link, hint = DF:TestModeSettingsLink("auras_defensiveicon")
    rows:AddSwitch({
        label = L["Defensives"], key = "testDefensiveCount", link = link, linkHint = hint,
        get = function() return (GroupDB(scope).testDefensiveCount or 0) > 0 end,
        set = function(on)
            local db = GroupDB(scope)
            if on then
                local restore = lastDefensiveCount[scope]
                if not restore or restore <= 0 then restore = 1 end
                db.testDefensiveCount = restore
            else


                local cur = db.testDefensiveCount or 0
                if cur > 0 then lastDefensiveCount[scope] = cur end
                db.testDefensiveCount = 0
            end
        end,
        onChanged = ThrottledGroupRepaint,
    })


    rows:AddSlider({
        label = L["Max Icons"], key = "testDefensiveCount", min = 0, max = 5, step = 1, default = 0,
        onDragStart = CountDragStart, onDragStop = CountDragStop,
        onChanged = ThrottledGroupRepaint,
    })

    rows:AddHeading(L["Targeted Spells"])


    if scope == "party" then
        GroupSwitch(rows, scope, L["Targeted List"], "testShowTargetedList", "indicators_targetedlist", function()
            if DF.testMode or DF.raidTestMode then DF:UpdateAllTestTargetedList() end
        end)
        GroupSwitch(rows, scope, L["Animate Targeted List"], "testAnimateTargetedList", nil, function()
            if DF.testMode or DF.raidTestMode then DF:UpdateAllTestTargetedList() end
        end)
    end

    GroupSwitch(rows, scope, L["Personal Targeted"], "testShowPersonalTargeted", "indicators_personal_targeted", function()
        if DF.testMode or DF.raidTestMode then DF:UpdateAllTestTargetedSpell() end
    end)

    rows:AddHeading(L["Status Icons"])


    GroupSwitch(rows, scope, L["Icons"], "testShowStatusIcons", "indicators_icons", function()
        if DF.testMode or DF.raidTestMode then DF:RefreshTestFrames() end
    end)
end

local function BuildHighlights(rows, scope)
    local function repaint() if DF.UpdateAllTestHighlights then DF:UpdateAllTestHighlights() end end
    GroupSwitch(rows, scope, L["Selection"], "testShowSelection", "indicators_highlights", repaint)
    GroupSwitch(rows, scope, L["Aggro"], "testShowAggro", "indicators_highlights", repaint)
end

local function GroupSections(scope)
    return {
        { id = "general", label = function() return L["General"] end,
          icon = TEST_ICONS .. "tune.png",
          build = function(rows) BuildGeneral(rows, scope) end },
        { id = "bars", label = function() return L["Bars"] end,
          title = function() return L["Bars & Overlays"] end,
          icon = TEST_ICONS .. "favorite.png",
          build = function(rows) BuildBars(rows, scope) end },
        { id = "auras", label = function() return L["Auras"] end,
          icon = TEST_ICONS .. "auto_awesome.png",
          build = function(rows) BuildAuras(rows, scope) end },
        { id = "icons", label = function() return L["Icons"] end,
          title = function() return L["Indicators & Icons"] end,
          icon = TEST_ICONS .. "widget_small.png",
          build = function(rows) BuildIcons(rows, scope) end },
        { id = "highlights", label = function() return L["Highlights"] end,
          icon = TEST_ICONS .. "border_style.png",
          build = function(rows) BuildHighlights(rows, scope) end },
    }
end

local GROUP_PRESETS = {
    { id = "DEFAULT", label = function() return L["Default"] end },
    { id = "AURAS",   label = function() return L["Auras"] end },
    { id = "COMBAT",  label = function() return L["Combat"] end },
    { id = "HEALER",  label = function() return L["Healer"] end },
    { id = "FULL",    label = function() return L["Full"] end },
}




local function SeedGroupDefaults()
    if not DF.UpdateTextDesigner then return end
    local pdb, rdb = DF:GetDB(), DF:GetRaidDB()
    if pdb and pdb.testShowTextDesigner == nil then pdb.testShowTextDesigner = true end
    if rdb and rdb.testShowTextDesigner == nil then rdb.testShowTextDesigner = true end
end

local function RegisterGroupTestMode(scope, order)
    local isRaid = scope == "raid"
    DF:RegisterTestMode(scope, {
        label = function() return isRaid and L["Raid"] or L["Party"] end,
        icon = TEST_ICONS .. (isRaid and "grid_view.png" or "groups.png"),
        order = order,
        accent = function()
            local GUI = DF.GUI
            if GUI and GUI.GetThemeColorFor then return GUI.GetThemeColorFor(isRaid) end
            return nil
        end,
        isAvailable = function()
            local db = DF.db
            if isRaid and db and db.raidEnabled == false then
                return false, L["Raid frames are disabled. Enable them in General settings to use raid test mode."]
            elseif not isRaid and db and db.partyEnabled == false then
                return false, L["Party frames are disabled. Enable them in General settings to use party test mode."]
            end
            local GUI = DF.GUI
            if GUI and GUI.IsModulePickLocked and GUI:IsModulePickLocked("group", scope) then return false end
            return true
        end,


        isCurrent = function() return GroupIsRaidView() == isRaid and not ModuleOwnsTestMode() end,
        onEnter = function(fromId)
            SeedGroupDefaults()
            SwitchGroupScope(scope)



            if not GROUP_SCOPES[fromId or ""] then
                DF:SetTestModeOwner(scope, "user", true)
            end
        end,
        onExit = function(toId)


            if toId ~= nil and not GROUP_SCOPES[toId] then
                DF:SetTestModeOwner("party", "user", false)
                DF:SetTestModeOwner("raid", "user", false)
            end
        end,
        store = function() return GroupDB(scope) end,
        presets = GROUP_PRESETS,
        applyPreset = function(id) DF:ApplyTestPreset(id) end,
        activePreset = function() return DF:GetActiveTestPreset() end,
        isPreviewOn = function() return DF:IsTestModeOwnedBy(scope, "user") end,
        togglePreview = function() DF:ToggleTestMode() end,
        sections = GroupSections(scope),
    })
end

RegisterGroupTestMode("party", 10)
RegisterGroupTestMode("raid", 20)
