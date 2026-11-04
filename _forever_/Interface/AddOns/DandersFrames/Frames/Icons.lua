local addonName, DF = ...







local GetTime = GetTime
local UnitExists = UnitExists
local issecretvalue = issecretvalue or function() return false end

function DF:UpdateMissingBuffIcon(frame, forceUpdate)
    if not frame or not frame.unit then return end







    local db = DF:GetFrameDB(frame)






    if DF.UseFactoryForMissingBuff and DF:UseFactoryForMissingBuff(frame, db) then
        DF:DriveMissingBuffFactory(frame, db)
        return
    end

    if frame.missingBuffStrip and frame.dfMissingStripShown then
        frame.missingBuffStrip:Hide()
        frame.dfMissingStripShown = false
    end

end


function DF:UpdateAllMissingBuffIcons()

    if DF.testMode or DF.raidTestMode then
        if DF.UpdateAllTestMissingBuff then
            DF:UpdateAllTestMissingBuff()
        end
        return
    end


    local now = GetTime()
    if DF.lastMissingBuffUpdate and (now - DF.lastMissingBuffUpdate) < 0.1 then
        return
    end
    DF.lastMissingBuffUpdate = now

    local function updateFrame(frame)
        if frame and frame:IsShown() then
            DF:UpdateMissingBuffIcon(frame)
        end
    end
    

    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(updateFrame)
    end
    

    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(updateFrame)
    end


    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(updateFrame)
    end
end













function DF:UpdateDefensiveBar(frame)
    if not frame or not frame.unit then return end





    local db = DF:GetFrameDB(frame)
    local unit = frame.unit
    




    if not db.defensiveIconEnabled then
        if frame.defensiveFactory then
            frame.defensiveFactory:SetIntentShown(false)
            frame.dfDefFactoryShown = false
        end
        return
    end


    if not UnitExists(unit) then
        if frame.defensiveFactory then
            frame.defensiveFactory:SetIntentShown(false)
            frame.dfDefFactoryShown = false
        end
        return
    end



    if DF:UseFactoryForDefensive(frame, db) then
        DF:DriveDefensiveFactory(frame, db)
        return
    end


    if frame.defensiveFactory then
        frame.defensiveFactory:SetIntentShown(false)
        frame.dfDefFactoryShown = false
    end




end


function DF:UpdateAllDefensiveBars()


    if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end

    if DF.testMode or DF.raidTestMode then
        if DF.UpdateAllTestDefensiveBar then
            DF:UpdateAllTestDefensiveBar()
        end
        return
    end
    
    local function updateFrame(frame)
        if frame and frame:IsShown() then
            DF:UpdateDefensiveBar(frame)
        end
    end
    

    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(updateFrame)
    end
    

    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(updateFrame)
    end






    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(updateFrame)
    end
end


function DF:UpdateExternalDefIcon(frame)

    DF:UpdateDefensiveBar(frame)
end



























local AURA_CHUNK = 8
local updateAllGen = 0

function DF:UpdateAllAuras()
    local work = {}
    local function collect(frame)
        if frame then work[#work + 1] = frame end
    end


    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(collect)
    end


    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(collect)
    end


    if DF.PinnedFrames and DF.PinnedFrames.initialized and DF.PinnedFrames.headers then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local header = DF.PinnedFrames.headers[setIndex]
            if header then
                for i = 1, 40 do
                    local child = header:GetAttribute("child" .. i)
                    if child then
                        collect(child)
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
                    collect(frames[i])
                end
            end
        end
    end

    if #work == 0 then return end

    updateAllGen = updateAllGen + 1
    local gen, i = updateAllGen, 0
    local function step()

        if gen ~= updateAllGen then return end
        local stop = math.min(i + AURA_CHUNK, #work)
        while i < stop do
            i = i + 1
            local frame = work[i]


            if frame:IsShown() then
                DF:UpdateAuras(frame)
            end
        end
        if i < #work then C_Timer.After(0, step) end
    end


    step()
end

