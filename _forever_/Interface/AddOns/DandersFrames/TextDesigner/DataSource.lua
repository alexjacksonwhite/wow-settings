local addonName, DF = ...









DF.TextDesigner = DF.TextDesigner or {}
local DataSource = {}
DF.TextDesigner.DataSource = DataSource

local MS = nil

local function getMS()
    if not MS then MS = DF.TextDesigner.MidnightSafe end
    return MS
end
















local MOCK_DATA = {

    name             = "Danders",
    surname          = "Frames",
    classToken       = "SHAMAN",
    classLocalized   = "Shaman",
    level            = 80,
    race             = "Draenei",
    raceLocalized    = "Draenei",
    faction          = "Alliance",
    groupNumber      = 2,

    hpCurrent        = 287456,
    hpMax            = 471140,
    hpPercent        = 61,
    hpDeficit        = 183684,
    hpMaxReductionPct = 0.05,

    powerCurrent     = 154000,
    powerMax         = 278460,
    powerPercent     = 55,
    powerDeficit     = 124460,
    powerTypeToken   = "MANA",
    powerTypeString  = "Mana",

    absorbAmount     = 25000,
    healAbsorbAmount = 5000,
    incomingHealTotal = 12000,
    incomingHealFromPlayer = 8000,

    isDead           = false,
    isGhost          = false,
    isConnected      = true,
    isFeignDeath     = false,
    aggroFlag        = 2,
    threatPercent    = 75,
    isInRange        = true,
    isAFK            = false,

    classification   = "elite",
    targetName       = "Thrall",
}








local function difficultyColor(level)
    if type(level) ~= "number" then return nil end
    if level <= 0 then return 1, 0.1, 0.1 end
    local fn = _G.GetCreatureDifficultyColor or _G.GetQuestDifficultyColor
    local c = fn and fn(level)
    if type(c) ~= "table" then return nil end
    return c.r, c.g, c.b
end
DataSource.DifficultyColor = difficultyColor











local function petCore()
    local PH = DF.PetHappiness
    if PH and DF.IS_FOREVER then return PH end
    return nil
end


local function petHappiness(mock)
    local PH = petCore()
    if not PH then return nil end
    if mock then
        local m = PH.MOCK
        return m.mood, m.damage, m.rate
    end
    return PH:Read()
end
local function petLoyalty(mock)
    local PH = petCore()
    return PH and PH:Loyalty(mock) or nil
end
local function petDiet(mock)
    local PH = petCore()
    return PH and PH.DietText(PH:Diet(mock)) or nil
end
local function petTrainingPoints(mock)
    local PH = petCore()
    return PH and PH:TrainingPoints(mock) or nil
end
local function petExperience(mock)
    local PH = petCore()
    if not PH then return nil end
    return PH:Experience(mock)
end






local mockSourceInstance

local MockSource = {}
MockSource.__index = MockSource





function MockSource:_isPreviewSample() return true end

function MockSource:GetName() return MOCK_DATA.name end
function MockSource:GetNameParts() return MOCK_DATA.name, MOCK_DATA.surname end
function MockSource:GetClassToken() return MOCK_DATA.classToken end
function MockSource:GetClassLocalized() return MOCK_DATA.classLocalized end
function MockSource:GetLevel() return MOCK_DATA.level end
function MockSource:GetRace() return MOCK_DATA.raceLocalized end
function MockSource:GetFaction() return MOCK_DATA.faction end
function MockSource:GetGroupNumber() return MOCK_DATA.groupNumber end

function MockSource:GetHPCurrent() return MOCK_DATA.hpCurrent end
function MockSource:GetHPMax() return MOCK_DATA.hpMax end
function MockSource:GetHPPercent() return MOCK_DATA.hpPercent end
function MockSource:GetHPDeficit() return MOCK_DATA.hpDeficit end
function MockSource:GetHPMaxReductionPct() return MOCK_DATA.hpMaxReductionPct end

function MockSource:GetPowerCurrent() return MOCK_DATA.powerCurrent end
function MockSource:GetPowerPercent() return MOCK_DATA.powerPercent end
function MockSource:GetPowerDeficit() return MOCK_DATA.powerDeficit end
function MockSource:GetPowerTypeString() return MOCK_DATA.powerTypeString end

function MockSource:GetAbsorbAmount() return MOCK_DATA.absorbAmount end
function MockSource:GetHealAbsorbAmount() return MOCK_DATA.healAbsorbAmount end
function MockSource:GetIncomingHealTotal() return MOCK_DATA.incomingHealTotal end
function MockSource:GetIncomingHealFromPlayer() return MOCK_DATA.incomingHealFromPlayer end

function MockSource:IsDead() return MOCK_DATA.isDead end
function MockSource:IsGhost() return MOCK_DATA.isGhost end
function MockSource:IsConnected() return MOCK_DATA.isConnected end
function MockSource:IsFeignDeath() return MOCK_DATA.isFeignDeath end
function MockSource:GetAggroFlag() return MOCK_DATA.aggroFlag end
function MockSource:GetThreatPercent() return MOCK_DATA.threatPercent end
function MockSource:IsInRange() return MOCK_DATA.isInRange end
function MockSource:IsAFK() return MOCK_DATA.isAFK end
function MockSource:GetLevelColor() return difficultyColor(MOCK_DATA.level) end
function MockSource:GetClassification() return MOCK_DATA.classification end
function MockSource:GetTargetName() return MOCK_DATA.targetName end
function MockSource:GetPetHappiness() return petHappiness(true) end
function MockSource:GetPetLoyalty() return petLoyalty(true) end
function MockSource:GetPetDiet() return petDiet(true) end
function MockSource:GetPetTrainingPoints() return petTrainingPoints(true) end
function MockSource:GetPetExperience() return petExperience(true) end

function DataSource.Mock()
    if not mockSourceInstance then
        mockSourceInstance = setmetatable({}, MockSource)
    end
    return mockSourceInstance
end

DataSource.MOCK_DATA = MOCK_DATA









local LiveSource = {}
LiveSource.__index = LiveSource

function LiveSource:GetName()
    if DF.GetFrameName then return DF:GetFrameName(self.unit) end
    return UnitName(self.unit) or ""
end



function LiveSource:GetNameParts()
    return UnitName(self.unit)
end

function LiveSource:GetClassToken()
    local _, token = UnitClass(self.unit)






    if issecretvalue and issecretvalue(token) then return nil end
    return token or "WARRIOR"
end

function LiveSource:GetClassLocalized()
    local localized = UnitClass(self.unit)

    if getMS().IsSecret(localized) then return localized end
    if localized and localized ~= "" then return localized end


    return (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE.WARRIOR) or "Warrior"
end

function LiveSource:GetLevel()
    local lvl = UnitLevel(self.unit)
    if getMS().IsSecret(lvl) then return "??" end
    if not lvl or lvl <= 0 then return "??" end
    return lvl
end



function LiveSource:GetLevelColor()
    local lvl = UnitLevel(self.unit)
    if getMS().IsSecret(lvl) then return nil end
    return difficultyColor(lvl)
end



function LiveSource:GetClassification()
    local c = UnitClassification(self.unit)
    if getMS().IsSecret(c) then return nil end
    return c
end



function LiveSource:GetTargetName()
    local unit = self.unit
    if not unit then return "" end
    local tu = unit .. "target"
    if not UnitExists(tu) then return "" end
    if DF.GetFrameName then return DF:GetFrameName(tu) end
    return UnitName(tu) or ""
end

function LiveSource:GetRace()
    return UnitRace(self.unit) or ""
end

function LiveSource:GetFaction()
    return UnitFactionGroup(self.unit) or ""
end

function LiveSource:GetGroupNumber()
    local idx = UnitInRaid(self.unit)
    if not idx then return nil end
    local _, _, subgroup = GetRaidRosterInfo(idx)
    if getMS().IsSecret(subgroup) then return nil end
    return subgroup
end

function LiveSource:GetHPCurrent()
    return UnitHealth(self.unit)
end

function LiveSource:GetHPMax()
    return UnitHealthMax(self.unit)
end

function LiveSource:GetHPPercent()
    if _G.UnitHealthPercent then
        return UnitHealthPercent(self.unit, true, getMS().ScaleTo100)
    end
    return nil
end

function LiveSource:GetHPDeficit()
    if _G.UnitHealthMissing then
        return UnitHealthMissing(self.unit)
    end
    return nil
end

function LiveSource:GetHPMaxReductionPct()
    if _G.GetUnitTotalModifiedMaxHealthPercent then
        return GetUnitTotalModifiedMaxHealthPercent(self.unit)
    end
    return 0
end




local function barPowerType(self)
    local frame = self.frame
    if not (frame and DF.GetBarPowerType and DF.GetFrameDB) then return nil, nil end
    return DF:GetBarPowerType(self.unit, DF:GetFrameDB(frame))
end

function LiveSource:GetPowerCurrent()
    return UnitPower(self.unit, (barPowerType(self)))
end

function LiveSource:GetPowerPercent()
    if _G.UnitPowerPercent then
        return UnitPowerPercent(self.unit, (barPowerType(self)), false, getMS().ScaleTo100)
    end
    return nil
end

function LiveSource:GetPowerDeficit()
    if _G.UnitPowerMissing then
        return UnitPowerMissing(self.unit, (barPowerType(self)))
    end
    return nil
end



local function prettyPowerToken(token)
    local parts = {}
    for word in token:gmatch("[^_]+") do
        parts[#parts + 1] = word:sub(1, 1):upper() .. word:sub(2):lower()
    end
    return table.concat(parts, " ")
end

function LiveSource:GetPowerTypeString()
    local _, token = barPowerType(self)
    if not token then _, token = UnitPowerType(self.unit) end
    if not token then return "" end





    local name = _G[token]
    if type(name) == "string" and name ~= "" then
        return name
    end
    return prettyPowerToken(token)
end

function LiveSource:GetAbsorbAmount()
    return UnitGetTotalAbsorbs(self.unit) or 0
end

function LiveSource:GetHealAbsorbAmount()
    return UnitGetTotalHealAbsorbs(self.unit) or 0
end

function LiveSource:GetIncomingHealTotal()





    if self.frame then
        local v = self.frame.dfTotalHeals
        if getMS().IsSecret(v) then return v end
        if v ~= nil then return v end
    end
    return UnitGetIncomingHeals(self.unit) or 0
end

function LiveSource:GetIncomingHealFromPlayer()
    if self.frame then
        local v = self.frame.dfMyHeals
        if getMS().IsSecret(v) then return v end
        if v ~= nil then return v end
    end
    return UnitGetIncomingHeals(self.unit, "player") or 0
end

function LiveSource:IsDead()
    return UnitIsDead(self.unit) or false
end

function LiveSource:IsGhost()
    return UnitIsGhost(self.unit) or false
end

function LiveSource:IsConnected()
    return UnitIsConnected(self.unit)
end

function LiveSource:IsFeignDeath()
    return UnitIsFeignDeath(self.unit) or false
end


function LiveSource:IsAFK()
    local afk = UnitIsAFK(self.unit)
    if getMS().IsSecret(afk) then return false end
    return afk and true or false
end

function LiveSource:GetAggroFlag()


    if self.frame and self.frame.dfThreatStatus ~= nil then
        return self.frame.dfThreatStatus
    end
    return UnitThreatSituation(self.unit) or 0
end

function LiveSource:GetThreatPercent()



    local _, _, pct = UnitDetailedThreatSituation(self.unit, self.unit .. "target")
    return pct
end

function LiveSource:IsInRange()


    if self.frame and self.frame.dfInRange ~= nil then
        return getMS().SafeBoolean(self.frame.dfInRange, true)
    end

    return getMS().SafeBoolean(UnitInRange(self.unit), true)
end


function LiveSource:GetPetHappiness()
    if self.unit ~= "pet" then return nil end
    return petHappiness(false)
end
function LiveSource:GetPetLoyalty()
    if self.unit ~= "pet" then return nil end
    return petLoyalty(false)
end
function LiveSource:GetPetDiet()
    if self.unit ~= "pet" then return nil end
    return petDiet(false)
end
function LiveSource:GetPetTrainingPoints()
    if self.unit ~= "pet" then return nil end
    return petTrainingPoints(false)
end
function LiveSource:GetPetExperience()
    if self.unit ~= "pet" then return nil end
    return petExperience(false)
end










function DataSource.Live(frame)
    local instance = frame and frame._tdLiveSource
    if not instance then
        instance = setmetatable({}, LiveSource)

        if frame then frame._tdLiveSource = instance end
    end
    instance.frame = frame
    instance.unit = frame and frame.unit or nil
    return instance
end









local TestSource = {}
TestSource.__index = TestSource

local function tdata(self) return self.data or {} end




local function animHP01(self)
    local f = self.frame
    if f and f.testAnimatedHealth ~= nil and DF.TestData and DF.TestData.animationTimer then
        return f.testAnimatedHealth
    end
    return tdata(self).healthPercent or 0
end

function TestSource:GetName() return tdata(self).name or "" end

local TEST_SURNAMES = { "Ashford", "Brightwood", "Coldwater", "Duskwalker", "Everhart" }
function TestSource:GetNameParts()
    return tdata(self).name or "", TEST_SURNAMES[((self.index or 0) % #TEST_SURNAMES) + 1]
end
function TestSource:GetClassToken() return tdata(self).class end
function TestSource:GetClassLocalized()
    local c = tdata(self).class
    if not c then return "" end
    return (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[c]) or c
end
function TestSource:GetGroupNumber()
    if self.isRaid and self.index then return math.ceil(self.index / 5) end
    return nil
end
function TestSource:GetLevel()
    local lvl = tdata(self).level
    if lvl and lvl <= 0 then return "??" end
    return lvl or UnitLevel("player") or 80
end
function TestSource:GetLevelColor()
    local lvl = tdata(self).level
    if lvl then return difficultyColor(lvl) end
    return difficultyColor(UnitLevel("player") or 80)
end
function TestSource:GetClassification() return tdata(self).classification end
function TestSource:GetTargetName() return tdata(self).targetName or "" end
function TestSource:GetRace() return tdata(self).race or "" end
function TestSource:GetFaction() return tdata(self).faction or "" end

function TestSource:GetHPMax() return tdata(self).maxHealth or 0 end
function TestSource:GetHPCurrent() return math.floor(animHP01(self) * (tdata(self).maxHealth or 0)) end
function TestSource:GetHPPercent() return animHP01(self) * 100 end
function TestSource:GetHPDeficit()
    local maxH = tdata(self).maxHealth or 0
    return maxH - math.floor(animHP01(self) * maxH)
end
function TestSource:GetHPMaxReductionPct() return tdata(self).reducedMaxPct or 0 end

function TestSource:GetPowerCurrent()
    local d = tdata(self)
    return math.floor((d.powerPercent or 0) * (d.maxHealth or 100000))
end
function TestSource:GetPowerPercent() return (tdata(self).powerPercent or 0) * 100 end
function TestSource:GetPowerDeficit()
    local d = tdata(self)
    local maxP = d.maxHealth or 100000
    return maxP - math.floor((d.powerPercent or 0) * maxP)
end
function TestSource:GetPowerTypeString() return _G["POWER_TYPE_MANA"] or "Mana" end

function TestSource:GetAbsorbAmount()
    local d = tdata(self); return (d.absorbPercent or 0) * (d.maxHealth or 0)
end
function TestSource:GetHealAbsorbAmount()
    local d = tdata(self); return (d.healAbsorbPercent or 0) * (d.maxHealth or 0)
end
function TestSource:GetIncomingHealTotal()
    local d = tdata(self); return (d.healPredictionPercent or 0) * (d.maxHealth or 0)
end
function TestSource:GetIncomingHealFromPlayer() return self:GetIncomingHealTotal() end



function TestSource:IsDead() return tdata(self).status == "Dead" end
function TestSource:IsGhost() return tdata(self).status == "Ghost" end
function TestSource:IsConnected() return tdata(self).status ~= "Offline" end
function TestSource:IsFeignDeath() return tdata(self).status == "FD" end
function TestSource:IsAFK() return tdata(self).isAFK and true or false end
function TestSource:GetAggroFlag() return 0 end
function TestSource:GetThreatPercent() return nil end
function TestSource:IsInRange() return not tdata(self).outOfRange end




local function petTest(self)
    return self.frame ~= nil and self.frame.dfUFUnit == "pet"
end
function TestSource:GetPetHappiness()
    if not petTest(self) then return nil end
    local mood, damage, rate = petHappiness(true)
    if not mood then return nil end
    local d = tdata(self)
    return d.petHappiness or mood, d.petDamage or damage, d.petLoyaltyRate or rate
end
function TestSource:GetPetLoyalty() return petTest(self) and petLoyalty(true) or nil end
function TestSource:GetPetDiet() return petTest(self) and petDiet(true) or nil end
function TestSource:GetPetTrainingPoints() return petTest(self) and petTrainingPoints(true) or nil end
function TestSource:GetPetExperience()
    if not petTest(self) then return nil end
    return petExperience(true)
end

function DataSource.Test(frame)
    local instance = setmetatable({}, TestSource)
    instance.frame = frame
    if frame and frame.dfIsPinnedTestFrame then
        instance.index = frame.dfTestIndex
        instance.isRaid = false
        instance.isBoss = true
    else
        instance.index = frame and frame.index
        instance.isRaid = frame and frame.isRaidFrame or false
        instance.isBoss = false
    end

    if frame and frame.dfTestData then
        instance.data = frame.dfTestData
    elseif DF.GetTestUnitData and instance.index ~= nil then
        instance.data = DF:GetTestDataForFrame(frame, instance.index, instance.isRaid, instance.isBoss)
    end
    return instance
end
