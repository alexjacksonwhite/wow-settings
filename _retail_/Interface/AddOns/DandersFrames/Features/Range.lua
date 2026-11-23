local addonName, DF = ...


























local pairs = pairs
local wipe = wipe
local UnitExists = UnitExists
local UnitIsUnit = UnitIsUnit
local UnitCanAttack = UnitCanAttack
local IsInGroup = IsInGroup
local IsInRaid = IsInRaid
local IsPlayerSpell = IsPlayerSpell
local GetSpecialization = C_SpecializationInfo.GetSpecialization
local GetSpecializationInfo = C_SpecializationInfo.GetSpecializationInfo
local CreateFrame = CreateFrame
local InCombatLockdown = InCombatLockdown
local CheckInteractDistance = CheckInteractDistance
local C_Spell = C_Spell
local C_Spell_IsSpellInRange = C_Spell.IsSpellInRange
local C_Spell_GetSpellName = C_Spell.GetSpellName
local C_Spell_GetOverrideSpell = C_Spell.GetOverrideSpell
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitIsConnected = UnitIsConnected
local UnitInRange = UnitInRange
local GetTime = GetTime
local issecretvalue = issecretvalue
local UnitPhaseReason = UnitPhaseReason


local _, playerClass = UnitClass("player")











local specSpells = {




    [250] = {
        friendly = nil,
        hostile = { 47541, 49576 },
        range = "40yd"
    },
    [251] = {
        friendly = nil,
        hostile = { 47541, 49576 },
        range = "40yd"
    },
    [252] = {
        friendly = nil,
        hostile = { 47541, 49576 },
        range = "40yd"
    },
    

    [577] = {
        friendly = nil,
        hostile = 185123,
        range = "30yd"
    },
    [581] = {
        friendly = nil,
        hostile = 185123,
        range = "30yd"
    },
    [1480] = {
        friendly = nil,
        hostile = { 185123, 473728 },
        range = "30yd"
    },
    

    [102] = {
        friendly = { 8936, 774 },
        hostile = 8921,
        range = "40yd"
    },
    [103] = {
        friendly = { 8936, 774 },
        hostile = 8921,
        range = "40yd"
    },
    [104] = {
        friendly = { 8936, 774 },
        hostile = 8921,
        range = "40yd"
    },
    [105] = {
        friendly = { 774, 8936, 88423 },
        hostile = 8921,
        range = "40yd"
    },
    





    [1467] = {
        friendly = { 361469, 431442, 355913 },
        hostile = { 361469, 431442, 362969 },
        range = "25yd"
    },
    [1468] = {
        friendly = { 361469, 431442, 355913 },
        hostile = { 361469, 431442, 362969 },
        range = "25yd"
    },
    [1473] = {
        friendly = { 361469, 431442, 355913 },
        hostile = { 361469, 431442, 362969 },
        range = "25yd"
    },
    




    [253] = {
        friendly = nil,
        hostile = { 193455, 75, 195645 },
        range = "40yd"
    },
    [254] = {
        friendly = nil,
        hostile = { 19434, 75, 195645 },
        range = "40yd"
    },
    [255] = {
        friendly = nil,
        hostile = { 259491, 75, 186270, 259387, 195645 },
        range = "40yd"
    },
    

    [62] = {
        friendly = { 1459, 475 },
        hostile = 30451,
        range = "40yd"
    },
    [63] = {
        friendly = { 1459, 475 },
        hostile = 133,
        range = "40yd"
    },
    [64] = {
        friendly = { 1459, 475 },
        hostile = 116,
        range = "40yd"
    },
    

    [268] = {
        friendly = { 116670, 218164 },
        hostile = 115546,
        range = "40yd"
    },
    [269] = {
        friendly = { 116670, 218164 },
        hostile = 115546,
        range = "40yd"
    },
    [270] = {
        friendly = { 116670, 115450 },
        hostile = 115546,
        range = "40yd"
    },
    

    [65] = {
        friendly = { 19750, 85673, 4987 },
        hostile = 62124,
        range = "40yd"
    },
    [66] = {
        friendly = { 19750, 85673, 213644 },
        hostile = 62124,
        range = "40yd"
    },
    [70] = {
        friendly = { 19750, 85673, 213644 },
        hostile = 62124,
        range = "40yd"
    },
    

    [256] = {
        friendly = { 17, 2061, 21562, 527 },
        hostile = { 585, 589 },
        range = "40yd"
    },
    [257] = {
        friendly = { 2061, 17, 21562, 527 },
        hostile = { 585, 589 },
        range = "40yd"
    },
    [258] = {
        friendly = { 17, 2061, 21562, 213634 },
        hostile = { 585, 589 },
        range = "40yd"
    },
    

    [259] = {
        friendly = 36554,
        hostile = 36554,
        range = "25yd"
    },
    [260] = {
        friendly = 36554,
        hostile = 185763,
        range = "20yd"
    },
    [261] = {
        friendly = 36554,
        hostile = 36554,
        range = "25yd"
    },
    

    [262] = {
        friendly = { 8004, 188070 },
        hostile = { 188196, 188389 },
        range = "40yd"
    },
    [263] = {
        friendly = { 8004, 188070 },
        hostile = { 188196, 188389 },
        range = "40yd"
    },
    [264] = {
        friendly = { 8004, 188070 },
        hostile = { 188196, 188389 },
        range = "40yd"
    },
    

    [265] = {
        friendly = 20707,
        hostile = 686,
        range = "40yd"
    },
    [266] = {
        friendly = 20707,
        hostile = 686,
        range = "40yd"
    },
    [267] = {
        friendly = 20707,
        hostile = 29722,
        range = "40yd"
    },
    

    [71] = {
        friendly = nil,
        hostile = 355,
        range = "30yd"
    },
    [72] = {
        friendly = nil,
        hostile = 355,
        range = "30yd"
    },
    [73] = {
        friendly = nil,
        hostile = 355,
        range = "30yd"
    },
}


local classFallbacks = {
    DEATHKNIGHT = { friendly = nil, hostile = { 47541, 49576 } },
    DEMONHUNTER = { friendly = nil, hostile = 185123 },
    DRUID       = { friendly = { 8936, 774, 88423, 2782 }, hostile = 8921 },
    EVOKER      = { friendly = { 361469, 431442, 355913 }, hostile = { 361469, 431442, 362969 } },
    HUNTER      = { friendly = nil, hostile = { 75, 195645, 186270 } },
    MAGE        = { friendly = { 1459, 475 }, hostile = 116 },
    MONK        = { friendly = { 116670, 115450, 218164 }, hostile = 115546 },
    PALADIN     = { friendly = { 19750, 85673, 4987, 213644 }, hostile = 62124 },
    PRIEST      = { friendly = { 2061, 17, 21562, 527, 213634 }, hostile = { 585, 589 } },
    ROGUE       = { friendly = nil, hostile = 36554 },
    SHAMAN      = { friendly = { 8004, 188070 }, hostile = { 188196, 188389 } },
    WARLOCK     = { friendly = 20707, hostile = 686 },
    WARRIOR     = { friendly = nil, hostile = 355 },
}





if DF.IS_FOREVER then
    classFallbacks = {
        DRUID   = { friendly = { 5185, 774, 8936 }, hostile = { 5176, 8921 } },
        HUNTER  = { friendly = nil, hostile = { 75, 2973 } },
        MAGE    = { friendly = { 1459 }, hostile = { 133, 116 } },
        PALADIN = { friendly = { 635, 19750 }, hostile = { 879 } },
        PRIEST  = { friendly = { 2050, 2061 }, hostile = { 585 } },
        ROGUE   = { friendly = nil, hostile = { 2764, 36554 } },
        SHAMAN  = { friendly = { 331, 8004 }, hostile = { 403 } },
        WARLOCK = { friendly = { 20707, 5697 }, hostile = { 686 } },
        WARRIOR = { friendly = nil, hostile = { 355, 100 } },
    }
end


local function FirstKnownSpell(entry)
    if type(entry) == "table" then
        for _, id in ipairs(entry) do
            if IsPlayerSpell(id) then return id end
        end
        return nil
    end
    return entry and IsPlayerSpell(entry) and entry or nil
end


local function AddKnownSpells(list, entry)
    if type(entry) ~= "table" then entry = { entry } end
    for _, id in ipairs(entry) do
        if id and IsPlayerSpell(id) then
            local seen = false
            for i = 1, #list do
                if list[i] == id then seen = true break end
            end
            if not seen then list[#list + 1] = id end
        end
    end
end










local rezSpellByClass = {
    DRUID       = 20484,
    PRIEST      = 2006,
    PALADIN     = { 7328, 391054 },
    SHAMAN      = 2008,
    MONK        = 115178,
    DEATHKNIGHT = 61999,
    WARLOCK     = 20707,
    EVOKER      = 361227,
}


local rezSpells = {}
local currentRezSpell = nil




local friendlySpells = {}
local hostileSpells = {}
local currentFriendlySpell = nil
local currentHostileSpell = nil


local hostileUserFirst = false
local currentSpecID = nil



local function DescribeSpells(list)
    if #list == 0 then return "none" end
    local parts = {}
    for i, id in ipairs(list) do
        local info = C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(id)
        local range = info and info.maxRange
        parts[i] = id .. " (" .. (range and range > 0 and (math.floor(range) .. "yd") or "?yd") .. ")"
    end
    return table.concat(parts, ", ")
end





local function UpdateRangeSpell()
    local specIndex = GetSpecialization()
    local specID = specIndex and GetSpecializationInfo(specIndex) or nil
    currentSpecID = specID
    wipe(friendlySpells)
    wipe(hostileSpells)
    hostileUserFirst = false


    local userSpellID = nil
    if DF.db then
        local partyDB = DF.db.party
        local raidDB = DF.db.raid

        if partyDB and partyDB.rangeCheckSpellID and partyDB.rangeCheckSpellID > 0 then
            userSpellID = partyDB.rangeCheckSpellID
        elseif raidDB and raidDB.rangeCheckSpellID and raidDB.rangeCheckSpellID > 0 then
            userSpellID = raidDB.rangeCheckSpellID
        end
    end



    local source = "auto"
    if userSpellID and userSpellID > 0 then
        if IsPlayerSpell(userSpellID) then
            AddKnownSpells(friendlySpells, userSpellID)
            AddKnownSpells(hostileSpells, userSpellID)
            hostileUserFirst = true
            source = "user override"
        else


            DF:DebugWarn("RANGE", "user range spell %d is not known to this character - auto-detect will run instead", userSpellID)
        end
    end

    local autoFriendly, autoHostile = {}, {}
    local spells = specID and specSpells[specID]
    if spells then
        AddKnownSpells(autoFriendly, spells.friendly)
        AddKnownSpells(autoHostile, spells.hostile)
    end

    if #autoFriendly == 0 and #autoHostile == 0 and classFallbacks[playerClass] then
        spells = classFallbacks[playerClass]
        AddKnownSpells(autoFriendly, spells.friendly)
        AddKnownSpells(autoHostile, spells.hostile)
    end
    AddKnownSpells(friendlySpells, autoFriendly)
    AddKnownSpells(hostileSpells, autoHostile)
    currentFriendlySpell = friendlySpells[1]
    currentHostileSpell = hostileSpells[1]
    wipe(rezSpells)
    AddKnownSpells(rezSpells, rezSpellByClass[playerClass])
    currentRezSpell = rezSpells[1]

    if currentFriendlySpell or currentHostileSpell then
        if DF:DebugActive("RANGE") then
            DF:Debug("RANGE", "range spells (%s, spec %s): friendly=%s hostile=%s", source,
                tostring(specID), DescribeSpells(friendlySpells), DescribeSpells(hostileSpells))
        end
        return
    end





    if DF:DebugActive("RANGE") then
        DF:DebugWarn("RANGE", "no range spell for class %s (spec %s) - falling back to interact distance",
            tostring(playerClass), tostring(specID))
    end
end






local debugStats = {
    checks = 0,
    cacheHits = 0,
    cacheMisses = 0,
    lastReset = time(),
}


local DebugPrint = DF:MakeDebugPrinter("RANGE")

local function ResetStats()
    debugStats.checks = 0
    debugStats.cacheHits = 0
    debugStats.cacheMisses = 0
    debugStats.lastReset = time()
end





local rangeCache = {}


local function ClearRangeCache()
    wipe(rangeCache)
end














local function SpellRangeAnswer(id, unit)
    local inRange = C_Spell_IsSpellInRange(id, unit)
    if inRange == nil and C_Spell_GetOverrideSpell then
        local override = C_Spell_GetOverrideSpell(id)
        if override and override ~= id then
            inRange = C_Spell_IsSpellInRange(override, unit)
        end
    end
    return inRange
end




local lastFallbackNote = {}
local function NoteSpellFallback(unit)
    if not (DF.DebugActive and DF:DebugActive("RANGE")) then return end
    if UnitIsDeadOrGhost(unit) or not UnitIsConnected(unit) then return end
    local now = GetTime()
    if (lastFallbackNote[unit] or 0) + 30 > now then return end
    lastFallbackNote[unit] = now
    DF:DebugWarn("RANGE", "%s: no range spell answered (%s) - in combat the ~40yd UnitInRange fallback decides",
        unit, DescribeSpells(friendlySpells))
end

local function CheckUnitRange(unit)
    if DF.UnitIsUnit(unit, "player") then
        return true
    end

    if not UnitExists(unit) then
        return true
    end



    if UnitPhaseReason and UnitPhaseReason(unit) then
        return false
    end





    if UnitCanAttack("player", unit) then





        local first = 1
        if hostileUserFirst and hostileSpells[1] then
            local inRange = SpellRangeAnswer(hostileSpells[1], unit)
            if inRange ~= nil then
                return inRange
            end
            first = 2
        end
        local sawFalse = false
        for i = first, #hostileSpells do
            local inRange = SpellRangeAnswer(hostileSpells[i], unit)
            if inRange == true then
                return true
            elseif inRange == false then
                sawFalse = true
            end
        end

        return not sawFalse
    end






    local nFriendly = #friendlySpells
    for i = 1, nFriendly do
        local inRange = SpellRangeAnswer(friendlySpells[i], unit)
        if inRange == true then
            return true
        elseif inRange == false then



            if not InCombatLockdown() and CheckInteractDistance(unit, 4) then
                return true
            end
            return false
        end
    end


    if UnitIsDeadOrGhost(unit) then
        for i = 1, #rezSpells do
            local inRange = SpellRangeAnswer(rezSpells[i], unit)
            if inRange ~= nil then
                return inRange
            end
        end
    end




    if not InCombatLockdown() then
        return CheckInteractDistance(unit, 4) and true or false
    end


    if nFriendly > 0 then
        NoteSpellFallback(unit)
    end






    if UnitInRange then
        local inRange = UnitInRange(unit)
        if issecretvalue and issecretvalue(inRange) then
            return inRange
        end
        if inRange ~= nil then
            return inRange
        end
    end




    if nFriendly > 0 and UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit) then
        DebugPrint("OOR-NIL", unit, "spell AND UnitInRange both failed on alive/connected target in combat")
        return false
    end




    return true
end





function DF:UpdateRange(frame)
    if not frame or not frame.unit then return end
    
    if DF:MemTestDisabled("enableRange") then return end
    if DF:FrameInTestScope(frame, "any") then return end
    
    local unit = frame.unit







    local sdb = frame.dfStandalone and frame.dfDB
    if sdb and sdb.rangeFadeEnabled == false then
        local dfSecret = issecretvalue and issecretvalue(frame.dfInRange)
        if dfSecret or frame.dfInRange ~= true then
            frame.dfInRange = true
            if DF.UpdateRangeAppearance then
                DF:UpdateRangeAppearance(frame)
            end
        end
        return
    end





    if DF.UnitIsUnit(unit, "player") then
        local dfSecret = issecretvalue and issecretvalue(frame.dfInRange)
        if dfSecret or frame.dfInRange ~= true then
            frame.dfInRange = true
            if DF.UpdateRangeAppearance then
                DF:UpdateRangeAppearance(frame)
            end
        end
        return
    end



    if not frame.dfStandalone and not IsInGroup() and not IsInRaid() then
        local dfSecret = issecretvalue and issecretvalue(frame.dfInRange)
        if dfSecret or frame.dfInRange ~= true then
            frame.dfInRange = true
            if DF.UpdateRangeAppearance then
                DF:UpdateRangeAppearance(frame)
            end
        end
        return
    end

    local inRange = CheckUnitRange(unit)
    
    debugStats.checks = debugStats.checks + 1
    



    local cached = rangeCache[unit]
    local isSecret = issecretvalue and (issecretvalue(inRange) or issecretvalue(cached))
    if not isSecret and cached == inRange then
        debugStats.cacheHits = debugStats.cacheHits + 1









        local dfSecret = issecretvalue and issecretvalue(frame.dfInRange)
        if dfSecret or frame.dfInRange ~= inRange then
            frame.dfInRange = inRange
            if DF.UpdateRangeAppearance then
                DF:UpdateRangeAppearance(frame)
            end
        end
        return
    end

    debugStats.cacheMisses = debugStats.cacheMisses + 1
    rangeCache[unit] = inRange
    if DF:DebugActive("RANGE") then
        DebugPrint("UPDATE", unit, "was:", tostring(cached), "now:", tostring(inRange))
    end








    if DF.AuraContainer and DF.AuraContainer.NoteRangeTransition then
        pcall(DF.AuraContainer.NoteRangeTransition, unit, inRange)
    end















    local rangeSecret = issecretvalue and issecretvalue(inRange) or false
    if not rangeSecret and inRange
        and DF.AuraContainer and DF.AuraContainer.ReconcileUnitLatch then
        pcall(DF.AuraContainer.ReconcileUnitLatch, unit)
    end

    frame.dfInRange = inRange

    if DF.UpdateRangeAppearance then
        DF:UpdateRangeAppearance(frame)
    end

end





function DF:UpdatePetRange(frame)
    if not frame or not frame.unit then return end
    if not UnitExists(frame.unit) then return end
    
    local db = DF:GetFrameDB(frame)
    if not db then return end
    
    local ownerUnit = frame.ownerUnit
    if not ownerUnit then return end
    
    local inRange = true
    if UnitExists(ownerUnit) and not DF.UnitIsUnit(ownerUnit, "player") then
        if IsInGroup() or IsInRaid() then
            inRange = CheckUnitRange(ownerUnit)
        end
    end
    
    local cacheKey = "pet_" .. frame.unit
    local cached = rangeCache[cacheKey]
    local isSecret = issecretvalue and (issecretvalue(inRange) or issecretvalue(cached))
    if not isSecret and cached == inRange then
        return
    end
    rangeCache[cacheKey] = inRange

    frame.dfInRange = inRange





    local outOfRangeAlpha = db.rangeFadeAlpha or 0.4












    local base = DF.GetFrameBaseAlpha and DF:GetFrameBaseAlpha(db, frame) or 1
    if frame.SetAlphaFromBoolean then
        frame:SetAlphaFromBoolean(inRange, base, outOfRangeAlpha * base)
    else
        frame:SetAlpha(inRange and base or outOfRangeAlpha * base)
    end
end







local function UpdatePetForOwner(ownerUnit)
    if ownerUnit == "player" then

        if DF.petFrames and DF.petFrames.player then
            local petFrame = DF.petFrames.player
            if not petFrame.dfPetHidden then
                DF:UpdatePetRange(petFrame)
            end
        end
    else

        local prefix, index = ownerUnit:match("^(%a+)(%d+)$")
        if not index then return end
        index = tonumber(index)

        if prefix == "party" and DF.partyPetFrames then
            local petFrame = DF.partyPetFrames[index]
            if petFrame and not petFrame.dfPetHidden then
                DF:UpdatePetRange(petFrame)
            end
        elseif prefix == "raid" and DF.raidPetFrames then
            local petFrame = DF.raidPetFrames[index]
            if petFrame and not petFrame.dfPetHidden then
                DF:UpdatePetRange(petFrame)
            end
        end
    end
end









local rangeAnimFrame = CreateFrame("Frame")
local rangeAnimGroup = rangeAnimFrame:CreateAnimationGroup()
local rangeAnim = rangeAnimGroup:CreateAnimation()
rangeAnim:SetDuration(0.5)
rangeAnimGroup:SetLooping("REPEAT")


local function RangeCheckFrame(frame)
    if frame and frame:IsShown() then
        DF:UpdateRange(frame)
        if DF.UpdateHealthFade then
            DF:UpdateHealthFade(frame)
        end
    end
end








local registeredRangeFrames = setmetatable({}, { __mode = "k" })

function DF:RegisterRangeFrame(frame)
    if not frame then return end
    registeredRangeFrames[frame] = true
end

function DF:UnregisterRangeFrame(frame)
    if not frame then return end
    registeredRangeFrames[frame] = nil
end

rangeAnimGroup:SetScript("OnLoop", function()
    if DF:MemTestDisabled("enableRange") then return end
    for frame in pairs(registeredRangeFrames) do
        RangeCheckFrame(frame)
    end

    if not (DF.GroupHeadersReady and DF:GroupHeadersReady()) then return end

    local contentType = DF:GetContentType()

    if contentType == "arena" then

        if DF.IterateArenaFrames then
            DF:IterateArenaFrames(RangeCheckFrame)
        end












        if DF.arenaPetFrames then
            for i = 1, 5 do
                local frame = DF.arenaPetFrames[i]
                if frame and not frame.dfPetHidden then
                    DF:UpdatePetRange(frame)
                    if DF.UpdatePetHealthFade then
                        DF:UpdatePetHealthFade(frame)
                    end
                end
            end
        end
    elseif contentType then

        DF:IterateRaidFrames(RangeCheckFrame)


        if DF.PinnedFrames and DF.PinnedFrames.initialized and DF.PinnedFrames.currentMode == "raid" then
            for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
                local header = DF.PinnedFrames.headers[setIndex]
                if header and header:IsShown() then
                    for i = 1, 40 do
                        local child = header:GetAttribute("child" .. i)
                        if child then
                            RangeCheckFrame(child)
                        end
                    end
                end
            end
        end

        if DF.raidPetFrames then
            for i = 1, 40 do
                local frame = DF.raidPetFrames[i]
                if frame and not frame.dfPetHidden then
                    DF:UpdatePetRange(frame)
                    if DF.UpdatePetHealthFade then
                        DF:UpdatePetHealthFade(frame)
                    end
                end
            end
        end
    else

        DF:IteratePartyFrames(RangeCheckFrame)


        if DF.PinnedFrames and DF.PinnedFrames.initialized and DF.PinnedFrames.currentMode == "party" then
            for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
                local header = DF.PinnedFrames.headers[setIndex]
                if header and header:IsShown() then
                    for i = 1, 5 do
                        local child = header:GetAttribute("child" .. i)
                        if child then
                            RangeCheckFrame(child)
                        end
                    end
                end
            end
        end

        if DF.petFrames and DF.petFrames.player then
            local petFrame = DF.petFrames.player
            if not petFrame.dfPetHidden then
                DF:UpdatePetRange(petFrame)
                if DF.UpdatePetHealthFade then
                    DF:UpdatePetHealthFade(petFrame)
                end
            end
        end

        if DF.partyPetFrames then
            for i = 1, 4 do
                local frame = DF.partyPetFrames[i]
                if frame and not frame.dfPetHidden then
                    DF:UpdatePetRange(frame)
                    if DF.UpdatePetHealthFade then
                        DF:UpdatePetHealthFade(frame)
                    end
                end
            end
        end
    end



    if contentType and contentType ~= "arena" and DF.PinnedFrames and DF.PinnedFrames.bossFrames then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local frames = DF.PinnedFrames.bossFrames[setIndex]
            if frames then
                for i = 1, 8 do
                    local f = frames[i]
                    if f and f:IsShown() then
                        RangeCheckFrame(f)
                    end
                end
            end
        end
    end
end)





local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
eventFrame:RegisterEvent("PLAYER_TALENT_UPDATE")





pcall(eventFrame.RegisterEvent, eventFrame, "TRAIT_CONFIG_UPDATED")
eventFrame:RegisterEvent("SPELLS_CHANGED")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")


local unitFrameMap





local rangeSubscriber = {}
function rangeSubscriber:OnUnitInRange(event, unit)
    if not unit then return end

    if unit == "player" then return end


    if not unitFrameMap then
        unitFrameMap = DF.unitFrameMap
        if not unitFrameMap then return end
    end


    local frame = unitFrameMap[unit]
    if frame and frame:IsShown() then
        DF:UpdateRange(frame)
    end


    if DF.PinnedFrames and DF.PinnedFrames.initialized and DF.PinnedFrames.headers then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local header = DF.PinnedFrames.headers[setIndex]
            if header and header:IsShown() then
                local maxChildren = DF.PinnedFrames.currentMode == "raid" and 40 or 5
                for i = 1, maxChildren do

                    local child = header:GetAttribute(DF.CHILD_ATTR[i])
                    if child and child:IsShown() and child.unit == unit then
                        DF:UpdateRange(child)
                    end
                end
            end
        end
    end



    if DF.PinnedFrames and DF.PinnedFrames.bossFrames then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local frames = DF.PinnedFrames.bossFrames[setIndex]
            if frames then
                for i = 1, 8 do
                    local f = frames[i]
                    if f and f:IsShown() and f.unit == unit then
                        DF:UpdateRange(f)
                    end
                end
            end
        end
    end



    UpdatePetForOwner(unit)
end
DF:RegisterRosterUnitEvent(rangeSubscriber, "UNIT_IN_RANGE_UPDATE", "OnUnitInRange")










function rangeSubscriber:OnUnitRangeReseed(event, unit)
    if not unit or unit == "player" then return end
    DF:ClearRangeCacheForUnit(unit)
    if not unitFrameMap then
        unitFrameMap = DF.unitFrameMap
        if not unitFrameMap then return end
    end
    local frame = unitFrameMap[unit]
    if frame and frame:IsShown() then
        frame.dfInRange = nil
        DF:UpdateRange(frame)
    end


    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(function(child)
            if child.unit == unit then
                child.dfInRange = nil
                DF:UpdateRange(child)
            end
        end)
    end
    UpdatePetForOwner(unit)
end
DF:RegisterRosterUnitEvent(rangeSubscriber, "UNIT_PHASE", "OnUnitRangeReseed")
DF:RegisterRosterUnitEvent(rangeSubscriber, "UNIT_CONNECTION", "OnUnitRangeReseed")




local prevFriendly, prevHostile, prevRez = {}, {}, {}
local function SnapshotDiffers(prev, list)
    local changed = #prev ~= #list
    for i = 1, #list do
        if prev[i] ~= list[i] then changed = true end
        prev[i] = list[i]
    end
    for i = #list + 1, #prev do prev[i] = nil end
    return changed
end

eventFrame:SetScript("OnEvent", function(self, event, ...)
    if event == "TRAIT_CONFIG_UPDATED" or event == "SPELLS_CHANGED" then


        UpdateRangeSpell()
        local a = SnapshotDiffers(prevFriendly, friendlySpells)
        local b = SnapshotDiffers(prevHostile, hostileSpells)
        local c = SnapshotDiffers(prevRez, rezSpells)
        if a or b or c then ClearRangeCache() end
    elseif event == "PLAYER_SPECIALIZATION_CHANGED" or event == "PLAYER_TALENT_UPDATE" then
        local unit = ...

        if event == "PLAYER_TALENT_UPDATE" or unit == "player" then
            UpdateRangeSpell()
            ClearRangeCache()
        end
    elseif event == "PLAYER_ENTERING_WORLD" then

        UpdateRangeSpell()
        ClearRangeCache()
    elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then



        ClearRangeCache()
    end
end)






UpdateRangeSpell()

C_Timer.After(1, function()

    UpdateRangeSpell()

    if DF.db then
        local db = DF:GetDB()
        local interval = db and db.rangeUpdateInterval or 0.5
        rangeAnim:SetDuration(interval)
    end
    rangeAnimGroup:Play()
end)


function DF:SetRangeUpdateInterval(interval)
    interval = interval or 0.5
    rangeAnim:SetDuration(interval)
end






function DF:GetRangeSpellOptions()
    local options = {
        { value = 0, label = "Auto (Spec Default)" }
    }
    

    local function GetSpellRange(spellID, fallback)
        if spellID and C_Spell.GetSpellInfo then
            local spellInfo = C_Spell.GetSpellInfo(spellID)
            if spellInfo and spellInfo.maxRange and spellInfo.maxRange > 0 then
                return math.floor(spellInfo.maxRange) .. "yd"
            end
        end
        return fallback or "?yd"
    end
    

    if currentSpecID and specSpells[currentSpecID] then
        local spells = specSpells[currentSpecID]
        if spells.friendly then
            local autoID = FirstKnownSpell(spells.friendly)
                or (type(spells.friendly) == "table" and spells.friendly[1] or spells.friendly)
            local name = C_Spell_GetSpellName(autoID)
            if name then
                options[1].label = "Auto: " .. name .. " (" .. GetSpellRange(autoID, spells.range) .. ")"
            end
        else


            options[1].label = "Auto: UnitInRange (~40yd)"
        end
    end
    

    local commonSpells = {

        { id = 774,    name = "Rejuvenation",       class = "DRUID" },
        { id = 8936,   name = "Regrowth",            class = "DRUID" },
        { id = 2061,   name = "Flash Heal",          class = "PRIEST" },
        { id = 17,     name = "Power Word: Shield",  class = "PRIEST" },
        { id = 8004,   name = "Healing Surge",       class = "SHAMAN" },
        { id = 19750,  name = "Flash of Light",      class = "PALADIN" },
        { id = 116670, name = "Vivify",              class = "MONK" },
        { id = 361469, name = "Living Flame",        class = "EVOKER" },
        { id = 355913, name = "Emerald Blossom",     class = "EVOKER" },

        { id = 1459,   name = "Arcane Intellect",    class = "MAGE" },
        { id = 20707,  name = "Soulstone",           class = "WARLOCK" },
    }
    

    for _, spell in ipairs(commonSpells) do
        if IsPlayerSpell(spell.id) or spell.class == playerClass then
            local name = C_Spell_GetSpellName(spell.id) or spell.name
            table.insert(options, {
                value = spell.id,
                label = name .. " (" .. GetSpellRange(spell.id) .. ")"
            })
        end
    end
    
    return options
end


function DF:SetRangeCheckSpell(spellID)


    UpdateRangeSpell()
    ClearRangeCache()
end


function DF:GetCurrentRangeSpellInfo()
    local spellID = currentFriendlySpell or currentHostileSpell
    local spellName, range

    if currentFriendlySpell then

        spellName = C_Spell_GetSpellName(currentFriendlySpell) or "Unknown"
        if C_Spell.GetSpellInfo then
            local spellInfo = C_Spell.GetSpellInfo(currentFriendlySpell)
            if spellInfo and spellInfo.maxRange and spellInfo.maxRange > 0 then
                range = math.floor(spellInfo.maxRange) .. "yd"
            end
        end
    else

        spellName = "UnitInRange"
        range = "~40yd"
    end


    if not range and currentSpecID and specSpells[currentSpecID] then
        range = specSpells[currentSpecID].range or "40yd"
    end
    range = range or "Unknown"
    

    local isCustom = false
    local userSpellID = nil
    if DF.db then
        local partyDB = DF.db.party
        local raidDB = DF.db.raid
        if partyDB and partyDB.rangeCheckSpellID and partyDB.rangeCheckSpellID > 0 then
            userSpellID = partyDB.rangeCheckSpellID
        elseif raidDB and raidDB.rangeCheckSpellID and raidDB.rangeCheckSpellID > 0 then
            userSpellID = raidDB.rangeCheckSpellID
        end
    end
    
    if userSpellID and userSpellID > 0 then
        isCustom = true
    end
    
    return {
        spellID = spellID,
        spellName = spellName or "None",
        range = range,
        specID = currentSpecID,
        isCustom = isCustom,
    }
end


function DF:RefreshRangeSpell()
    UpdateRangeSpell()
    ClearRangeCache()
end





DF:RegisterDebugSlash("DFRANGE", "Range fading diagnostics", false, "/dfrange")
SlashCmdList["DFRANGE"] = function(msg)
    local cmd = msg:lower():trim()
    
    if cmd == "debug" then
        DF:Say("Range tracing is in the debug console", "enable the RANGE category", "NEUTRAL")

    elseif cmd == "stats" then
        local elapsed = time() - debugStats.lastReset
        local total = debugStats.cacheHits + debugStats.cacheMisses
        local hitRate = total > 0 and math.floor((debugStats.cacheHits / total) * 100) or 0

        local o = DF:Out("Range", "last " .. elapsed .. "s")
        o:Section("Cache")
        o:Field("checks", debugStats.checks, "NEUTRAL")
        o:Field("hits", debugStats.cacheHits, "GOOD")


        o:Field("misses", debugStats.cacheMisses, "NEUTRAL")
        o:Field("hit rate", hitRate .. "%", hitRate >= 70 and "GOOD" or "WARN")
        o:Siblings("range")

    elseif cmd == "clear" then
        ClearRangeCache()
        ResetStats()
        DF:Say("Range cache cleared")

    elseif cmd == "spell" then
        local info = DF:GetCurrentRangeSpellInfo()
        local specIndex = GetSpecialization()
        local specID = specIndex and GetSpecializationInfo(specIndex) or nil
        local o = DF:Out("Range", "current spell")
        local function spellLine(id)
            if not id then return "none", "WARN" end
            return id .. " (" .. (C_Spell_GetSpellName(id) or "?") .. ")", "GOOD"
        end

        o:Section("Spec")
        o:Field("class", tostring(playerClass), "NEUTRAL")
        o:Field("spec", tostring(specID) .. " (index " .. tostring(specIndex) .. ")", "NEUTRAL")


        o:Field("cached spec", tostring(currentSpecID), currentSpecID == specID and "GOOD" or "BAD")

        o:Section("Resolved spells")
        o:Field("friendly", spellLine(currentFriendlySpell))
        if #friendlySpells > 1 then
            o:Field("then tried", DescribeSpells({ select(2, unpack(friendlySpells)) }), "NEUTRAL")
        end
        o:Field("hostile", spellLine(currentHostileSpell))
        o:Field("rez", spellLine(currentRezSpell))

        o:Section("Display")
        o:Field("showing", (info.spellName or "none") .. " (" .. (info.range or "?") .. ")",
            info.spellName and "GOOD" or "WARN")
        o:Field("custom override", info.isCustom, info.isCustom and "WARN" or "NEUTRAL")
        o:Field("timer interval", tostring(rangeAnim:GetDuration()) .. "s", "NEUTRAL")
        if DF.db then
            o:Field("saved spell ID", "party " .. tostring(DF.db.party and DF.db.party.rangeCheckSpellID or "none")
                .. ", raid " .. tostring(DF.db.raid and DF.db.raid.rangeCheckSpellID or "none"), "NEUTRAL")
        end
        if UnitExists("party1") then
            for _, id in ipairs(friendlySpells) do
                local testResult = SpellRangeAnswer(id, "party1")
                o:Field("live test on party1: " .. id, tostring(testResult), testResult ~= nil and "GOOD" or "BAD")
            end
        end
        o:Siblings("range")

    elseif cmd == "dump" then
        local entries = {}
        for unit, inRange in pairs(rangeCache) do
            entries[#entries + 1] = unit .. " = " .. DF.OUT[inRange and "GOOD" or "NEUTRAL"]
                .. tostring(inRange) .. "|r"
        end
        table.sort(entries)
        local o = DF:Out("Range", "cache")
        o:Section("Entries", #entries)
        o:More(entries, 12, "/df debug range stats")
        o:Siblings("range")

    else
        local o = DF:Out("Range")
        o:Section("Commands")
        o:Item("stats", "cache hit/miss counters")
        o:Item("spell", "which range spell resolved, and why")
        o:Item("dump", "cache contents")
        o:Item("clear", "clear the cache and reset counters")
        o:Line("Ongoing tracing is in the debug console — enable the RANGE category.", "NEUTRAL")
        o:Hints("/df debug range spell", "/df console")
    end
end





function DF:ClearRangeCache()
    ClearRangeCache()
end


function DF:ClearRangeCacheForUnit(unit)
    if unit then
        rangeCache[unit] = nil
        rangeCache["pet_" .. unit] = nil
    end
end
