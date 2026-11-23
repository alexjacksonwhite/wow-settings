local addonName, DF = ...



















local UNHEALABLE_SPELLS = {
    [27827] = true,
}




local COVER_LEVEL_OFFSET = 60

local DEFAULT_COLOR = { r = 0.05, g = 0.05, b = 0.05 }

local function coverTint(db)
    local c = type(db.fadeUnhealableColor) == "table" and db.fadeUnhealableColor or DEFAULT_COLOR


    local alpha = tonumber(db.fadeUnhealableAlpha) or 0.4
    return c.r or 0, c.g or 0, c.b or 0, 1 - math.max(0, math.min(1, alpha))
end

local function coverConfig(unit, db)
    local r, g, b, a = coverTint(db)
    return {
        unit = unit,
        mode = "overlay",
        filter = "HELPFUL",
        candidateFilters = { includeSpellIDs = UNHEALABLE_SPELLS },
        enabled = true,
        frameLevelOffset = COVER_LEVEL_OFFSET,
        style = { overlay = { tintColor = { r, g, b, a } } },
    }
end

local function dropCover(frame)
    local h = frame.dfUnhealableCover
    if h then
        h:Destroy()
        frame.dfUnhealableCover = nil
        frame.dfUnhealableCoverSig = nil
        frame.dfUnhealableCoverVer, frame.dfUnhealableCoverDB = nil, nil
    end
end

local version = 0

function DF:DriveUnhealableFade(frame)
    if not frame then return end
    local db = DF:GetFrameDB(frame)
    local AC = DF.AuraContainer
    local on = db and db.fadeUnhealableEnabled
        and AC and AC.IsSupported()
        and not frame.dfIsTestFrame and not DF:FrameInTestScope(frame, "any")
    if not on then
        dropCover(frame)
        return
    end


    if not frame.unit then return end



    local h = frame.dfUnhealableCover
    if h and frame.dfUnhealableCoverVer == version and frame.dfUnhealableCoverDB == db then
        if h:GetUnit() ~= frame.unit then h:SetUnit(frame.unit) end
        return
    end
    frame.dfUnhealableCoverVer, frame.dfUnhealableCoverDB = version, db

    local r, g, b, a = coverTint(db)
    local sig = r .. "," .. g .. "," .. b .. "," .. a
    if not h then
        h = AC:Create(frame, coverConfig(frame.unit, db))
        frame.dfUnhealableCover = h
        frame.dfUnhealableCoverSig = h and sig or nil
        if not h then return end
    elseif frame.dfUnhealableCoverSig ~= sig then
        frame.dfUnhealableCoverSig = sig
        h:ApplyStyle({ overlay = { tintColor = { r, g, b, a } } })
    end
    if h:GetUnit() ~= frame.unit then h:SetUnit(frame.unit) end
end


function DF:RefreshUnhealableFade()
    version = version + 1
    local function drive(frame) DF:DriveUnhealableFade(frame) end
    if DF.IterateAllFrames then DF:IterateAllFrames(drive) end
    if DF.IteratePinnedFrames then DF.IteratePinnedFrames(drive) end
end
