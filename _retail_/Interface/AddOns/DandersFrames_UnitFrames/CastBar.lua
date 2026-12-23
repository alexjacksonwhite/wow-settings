local addonName, UF = ...
















































local DF = DandersFrames
if not DF then return end

local ipairs, pairs, type, pcall, select = ipairs, pairs, type, pcall, select
local tonumber, tostring = tonumber, tostring
local format = string.format

local CB = { NAME = "CastBar" }



CB.LEVEL = 18
UF.CastBar = CB

local E = UF.Elements
local K = E and E.Kit
if not (E and K) then return end
local IsSecret = K.IsSecret


CB.UNITS = { player = true, target = true, focus = true, pet = true, boss = true }

CB.KICK_UNITS = { target = true, focus = true, boss = true }

CB.EVENTS = {
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED",
    "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_CHANNEL_STOP",
    "UNIT_SPELLCAST_EMPOWER_START", "UNIT_SPELLCAST_EMPOWER_UPDATE", "UNIT_SPELLCAST_EMPOWER_STOP",
    "UNIT_SPELLCAST_INTERRUPTIBLE", "UNIT_SPELLCAST_NOT_INTERRUPTIBLE",
}


CB.HOLD = 0.6


CB.RETRIES, CB.RETRY_DELAY = 4, 0.05

CB.KICK_INTERVAL = 0.1

CB.TEXT_INTERVAL = 0.1

CB.CHECK_INTERVAL = 0.1





CB.INTERRUPTS = {
    WARRIOR     = { 6552 },
    PALADIN     = { 96231 },
    HUNTER      = { 147362, 187707 },
    ROGUE       = { 1766 },
    PRIEST      = { 15487 },
    DEATHKNIGHT = { 47528 },
    SHAMAN      = { 57994 },
    MAGE        = { 2139 },
    WARLOCK     = { 19647, 119910, 132409 },
    MONK        = { 116705 },
    DRUID       = { 106839, 78675 },
    DEMONHUNTER = { 183752 },
    EVOKER      = { 351338 },
}

local function Known(id)
    local SB = C_SpellBook
    if SB and SB.IsSpellKnownOrInSpellBook then
        local ok, known = pcall(SB.IsSpellKnownOrInSpellBook, id)
        if ok and known then return true end
        if Enum and Enum.SpellBookSpellBank then
            ok, known = pcall(SB.IsSpellKnownOrInSpellBook, id, Enum.SpellBookSpellBank.Pet)
            if ok and known then return true end
        end
        return false
    end
    if IsPlayerSpell then
        local ok, known = pcall(IsPlayerSpell, id)
        return ok and known and true or false
    end
    return false
end

function CB:PickInterrupt()
    if CB.interruptPicked then return CB.interruptID end
    CB.interruptPicked = true
    CB.interruptID = nil
    local class = UnitClass and select(2, UnitClass("player"))
    if type(class) ~= "string" or IsSecret(class) then return nil end
    for _, id in ipairs(CB.INTERRUPTS[class] or {}) do
        if Known(id) then
            CB.interruptID = id
            break
        end
    end
    return CB.interruptID
end

function CB:ForgetInterrupt()
    CB.interruptPicked, CB.interruptID = nil, nil
end




local function Enabled(db) return db and db.castbarEnabled and true or false end

local function Dir(channel)
    local D = Enum and Enum.StatusBarTimerDirection
    if not D then return nil end
    return channel and D.RemainingTime or D.ElapsedTime
end

local function Interp()
    local I = Enum and Enum.StatusBarInterpolation
    return I and I.Immediate or nil
end


local function FullDuration()
    local DU = C_DurationUtil
    if not (DU and DU.CreateDuration) then return nil end
    local ok, d = pcall(function()
        local x = DU.CreateDuration()
        x:SetTimeFromStart(GetTime() - 1, 1)
        return x
    end)
    return ok and d or nil
end


local function SampleDuration(total, elapsed)
    local DU = C_DurationUtil
    if not (DU and DU.CreateDuration) then return nil end
    local ok, d = pcall(function()
        local x = DU.CreateDuration()
        x:SetTimeFromStart(GetTime() - elapsed, total)
        return x
    end)
    return ok and d or nil
end


function CB.ApplyTimer(bar, dur, channel)
    if not (bar and dur and bar.SetTimerDuration) then return false end
    local ok = pcall(bar.SetTimerDuration, bar, dur, Interp(), Dir(channel))
    return ok and true or false
end


local Pick, AlphaFrom, IsNil = K.Pick, K.AlphaFrom, K.IsNil
CB.Pick, CB.AlphaFrom, CB.IsNil = Pick, AlphaFrom, IsNil




function CB:Attach(f)
    if not f or f.dfUFCastBar or not CB.UNITS[f.dfUFUnit] then return end
    local cb = CreateFrame("Frame", nil, f)
    cb:Hide()
    cb.owner = f
    cb.unit = f.dfUFUnit
    f.dfUFCastBar = cb

    cb.bg = cb:CreateTexture(nil, "BACKGROUND")


    local bar = CreateFrame("StatusBar", nil, cb)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    cb.bar = bar
    cb.bg:SetAllPoints(bar)

    cb.spark = bar:CreateTexture(nil, "OVERLAY")
    cb.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
    cb.spark:SetBlendMode("ADD")
    cb.spark:SetWidth(10)


    cb.latency = bar:CreateTexture(nil, "ARTWORK", nil, 2)
    cb.latency:SetTexture(K.WHITE)
    cb.latency:SetVertexColor(1, 0, 0, 0.45)
    cb.latency:Hide()
    cb.stages = {}




    local clip = CreateFrame("Frame", nil, bar)
    clip:SetAllPoints(bar)
    if clip.SetClipsChildren then clip:SetClipsChildren(true) end
    cb.clip = clip
    local pos = CreateFrame("StatusBar", nil, clip)
    pos:SetStatusBarTexture(K.WHITE)
    pos:SetStatusBarColor(0, 0, 0, 0)
    pos:SetMinMaxValues(0, 1)
    pos:SetValue(0)
    pos:SetAllPoints(bar)
    cb.positioner = pos
    local kick = CreateFrame("StatusBar", nil, clip)
    kick:SetStatusBarTexture(K.WHITE)
    kick:SetStatusBarColor(0, 0, 0, 0)
    kick:SetMinMaxValues(0, 1)
    kick:SetValue(0)
    cb.kickBar = kick
    cb.kickTick = kick:CreateTexture(nil, "OVERLAY", nil, 7)
    cb.kickTick:SetTexture(K.WHITE)
    cb.kickTick:SetVertexColor(1, 1, 1, 1)
    cb.kickTick:SetWidth(2)

    cb.kickHost = kick
    kick:SetAlpha(0)


    local iconFrame = CreateFrame("Frame", nil, cb)
    cb.iconFrame = iconFrame
    cb.icon = iconFrame:CreateTexture(nil, "ARTWORK")
    cb.icon:SetAllPoints(iconFrame)
    cb.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)


    local shield = CreateFrame("Frame", nil, cb)
    shield:SetFrameLevel(bar:GetFrameLevel() + 5)
    cb.shield = shield
    cb.shieldTex = shield:CreateTexture(nil, "OVERLAY")
    cb.shieldTex:SetTexture("Interface\\CastingBar\\UI-CastingBar-Small-Shield")
    cb.shieldTex:SetAllPoints(shield)
    shield:SetAlpha(0)


    local glow = CreateFrame("Frame", nil, cb)
    glow:SetPoint("TOPLEFT", cb, "TOPLEFT", -2, 2)
    glow:SetPoint("BOTTOMRIGHT", cb, "BOTTOMRIGHT", 2, -2)
    glow:SetAlpha(0)
    cb.glow = glow


    local textHost = CreateFrame("Frame", nil, cb)
    textHost:SetAllPoints(bar)
    textHost:SetFrameLevel(bar:GetFrameLevel() + 6)
    cb.textHost = textHost
    cb.text = textHost:CreateFontString(nil, "OVERLAY")
    cb.timer = textHost:CreateFontString(nil, "OVERLAY")

    if not f.dfUFPreview then
        local listener = CreateFrame("Frame")
        listener:SetScript("OnEvent", function(_, event, unit, ...) CB:OnEvent(cb, event, unit, ...) end)
        cb.listener = listener
    end
    cb:SetScript("OnUpdate", function(self, elapsed) CB:OnUpdate(self, elapsed) end)
    return cb
end




local function PlaceText(fs, cb, anchor, x, y)
    fs:ClearAllPoints()
    local p = K.Point(anchor, "LEFT")
    fs:SetPoint(p, cb.bar, p, x or 0, y or 0)
    if p:find("LEFT") then fs:SetJustifyH("LEFT")
    elseif p:find("RIGHT") then fs:SetJustifyH("RIGHT")
    else fs:SetJustifyH("CENTER") end
end



function CB:IsDetached(f, db)
    if f and f.dfUFSlot then return false end
    db = db or K.DB(f)
    return db and db.castbarDetached and true or false
end
















function CB.BottomReserve(f, db)
    db = db or K.DB(f)
    if not db or not Enabled(db) or CB:IsDetached(f, db) or db.castbarSide == "TOP" then return 0 end
    local h = tonumber(db.castbarHeight) or 18
    local gap = tonumber(db.castbarGap) or 2
    local y = tonumber(db.castbarY) or 0

    local border = 0
    if db.castbarBorderEnabled ~= false then
        border = tonumber(db.castbarBorderSize) or 1
        if border < 1 then border = 1 end
    end
    local r = K.PowerBarBelow(f, db) + gap - y + h + border
    if r < 0 then r = 0 end
    return r
end

function CB:Layout(f)
    local cb = f and f.dfUFCastBar
    if not cb then return end
    local db = K.DB(f)
    if not db then return end
    if not Enabled(db) then
        CB:Halt(cb)
        cb:Hide()
        if UF.Mover and UF.Mover.SyncChild then UF.Mover:SyncChild(f.dfUFUnit, "castbar") end
        return
    end

    local w = db.castbarMatchWidth ~= false and K.FrameWidth(f, db) or (tonumber(db.castbarWidth) or 220)
    local h = tonumber(db.castbarHeight) or 18
    cb:SetSize(w, h)
    cb:SetScale(1)


    local showIcon = db.castbarShowIcon ~= false
    local iconSize = tonumber(db.castbarIconSize) or 0
    if iconSize <= 0 then iconSize = h end
    cb.iconFrame:ClearAllPoints()
    cb.bar:ClearAllPoints()
    local iconRight = db.castbarIconSide == "RIGHT"
    if showIcon then
        cb.iconFrame:SetSize(iconSize, iconSize)
        if iconRight then
            cb.iconFrame:SetPoint("RIGHT", cb, "RIGHT", 0, 0)
            cb.bar:SetPoint("TOPLEFT", cb, "TOPLEFT", 0, 0)
            cb.bar:SetPoint("BOTTOMRIGHT", cb, "BOTTOMRIGHT", -iconSize, 0)
        else
            cb.iconFrame:SetPoint("LEFT", cb, "LEFT", 0, 0)
            cb.bar:SetPoint("TOPLEFT", cb, "TOPLEFT", iconSize, 0)
            cb.bar:SetPoint("BOTTOMRIGHT", cb, "BOTTOMRIGHT", 0, 0)
        end
        cb.iconFrame:Show()
    else
        cb.iconFrame:Hide()
        cb.bar:SetAllPoints(cb)
    end
    cb.barWidth = showIcon and (w - iconSize) or w
    cb.shield:ClearAllPoints()
    if showIcon then
        cb.shield:SetAllPoints(cb.iconFrame)
    else
        cb.shield:SetSize(h, h)
        cb.shield:SetPoint("CENTER", cb.bar, iconRight and "RIGHT" or "LEFT", 0, 0)
    end


    cb.bar:SetStatusBarTexture(db.castbarTexture or K.BAR)
    cb.bar:SetReverseFill(db.castbarReverse and true or false)
    cb.bg:SetTexture(db.castbarBgTexture or K.BAR)
    cb.bg:SetVertexColor(K.RGBA(db.castbarBgColor, 0, 0, 0, 0.6))
    local tex = cb.bar:GetStatusBarTexture()
    cb.spark:ClearAllPoints()
    if tex then
        local edge = db.castbarReverse and "LEFT" or "RIGHT"
        cb.spark:SetPoint("CENTER", tex, edge, 0, 0)
    end
    cb.spark:SetHeight(h * 2)
    cb.showSpark = db.castbarSpark ~= false
    K.Border(cb, db.castbarBorderEnabled ~= false, db.castbarBorderSize, db.castbarBorderColor)
    K.Border(cb.glow, true, 2, db.castbarPriorityHighlightColor)
    cb.kickTick:SetHeight(h)


    K.Font(cb.text, db.castbarSpellFont, db.castbarSpellFontSize, db.castbarSpellOutline, db.castbarSpellColor)
    PlaceText(cb.text, cb, db.castbarSpellAnchor or "LEFT", db.castbarSpellX, db.castbarSpellY)
    cb.text:SetShown(db.castbarShowSpell ~= false)
    K.Font(cb.timer, db.castbarTimerFont, db.castbarTimerFontSize, db.castbarTimerOutline, db.castbarTimerColor)
    PlaceText(cb.timer, cb, db.castbarTimerAnchor or "RIGHT", db.castbarTimerX, db.castbarTimerY)
    cb.timer:SetShown(db.castbarShowTimer ~= false)



    cb.bindingKey = nil


    cb:ClearAllPoints()
    if CB:IsDetached(f, db) then
        cb:SetParent(K.DetachedParent(f))
        cb:SetScale(tonumber(db.frameScale) or 1)
        K.PlaceDetached(cb, f, db.castbarPosition)
    else
        cb:SetParent(f)
        local gap = tonumber(db.castbarGap) or 2
        local x, y = tonumber(db.castbarX) or 0, tonumber(db.castbarY) or 0
        if db.castbarSide == "TOP" then
            cb:SetPoint("BOTTOM", f, "TOP", x, gap + y)
        else

            cb:SetPoint("TOP", f, "BOTTOM", x, -(K.PowerBarBelow(f, db) + gap) + y)
        end
    end



    cb:SetFrameLevel(f:GetFrameLevel() + CB.LEVEL)
    if UF.Mover and UF.Mover.SyncChild then UF.Mover:SyncChild(f.dfUFUnit, "castbar") end


    if not cb.active and not cb.holding then CB:ShowIdle(cb) end
end




local VEHICLE_PAIR = { player = { "player", "vehicle" }, pet = { "pet", "player" } }

function CB:SetActive(f, on)
    local cb = f and f.dfUFCastBar
    if not cb or not cb.listener then return end
    local db = K.DB(f)
    on = on and Enabled(db) or false
    if cb.eventsOn == on then
        if not on then CB:Halt(cb); cb:Hide() end
        return
    end
    cb.eventsOn = on
    local unit = f.dfUFUnit
    for _, ev in ipairs(CB.EVENTS) do
        if on then
            local pair = VEHICLE_PAIR[unit]
            if pair then
                pcall(cb.listener.RegisterUnitEvent, cb.listener, ev, pair[1], pair[2])
            else

                pcall(cb.listener.RegisterUnitEvent, cb.listener, ev, f.unit or unit)
            end
        else
            pcall(cb.listener.UnregisterEvent, cb.listener, ev)
        end
    end
    if not on then
        CB:Halt(cb)
        cb:Hide()
    end
end


function CB:Resync(f)
    local cb = f and f.dfUFCastBar
    if not cb or not cb.listener then return end
    local want = Enabled(K.DB(f)) and f:IsVisible() or false
    if (cb.eventsOn or false) ~= want then CB:SetActive(f, want) end
end


local function Plain(v)
    if IsSecret(v) or v == nil then return nil end
    return v
end


local function Match(a, b)
    a, b = Plain(a), Plain(b)
    if a == nil or b == nil then return nil end
    return a == b
end




local function AboutBar(cb, castGUID, spellID)
    local m = Match(cb.castGUID, castGUID)
    if m ~= nil then return m end
    return Match(cb.spellID, spellID)
end




function CB:OnCastStop(cb, castGUID, spellID)
    local kind, _, _, _, curSpell, _, curGUID = CB:QueryCast(cb.owner.unit)
    if not kind then CB:Finish(cb); return end
    local same = Match(castGUID, curGUID)
    if same == nil then same = Match(spellID, curSpell) end

    if same == nil and kind ~= "cast" then same = false end

    if same == true then CB:Finish(cb); return end


    if not cb.active then return end

    CB:Start(cb)
end




function CB:OnChannelStop(cb, spellID, interrupted)
    if not cb.active then return end
    if cb.kind == "cast" then


        if not CB:QueryCast(cb.owner.unit) then CB:Finish(cb) end
        return
    end

    if Match(cb.spellID, spellID) == false then return end
    if interrupted then CB:Flash(cb, "interrupted") else CB:Finish(cb) end
end

function CB:OnEvent(cb, event, unit, ...)
    local f = cb.owner
    if not f or not f:IsVisible() then return end
    if unit and unit ~= f.unit then return end
    if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START"
        or event == "UNIT_SPELLCAST_EMPOWER_START" then
        CB:Start(cb)
    elseif event == "UNIT_SPELLCAST_DELAYED" or event == "UNIT_SPELLCAST_CHANNEL_UPDATE"
        or event == "UNIT_SPELLCAST_EMPOWER_UPDATE" then
        if cb.active then CB:Start(cb, true) end
    elseif event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_FAILED" then

        local castGUID, spellID = ...





        local about = nil
        if cb.active then about = AboutBar(cb, castGUID, spellID) end
        if about == false then return end
        if about == nil and CB:QueryCast(f.unit) then return end
        if event == "UNIT_SPELLCAST_INTERRUPTED" then
            CB:Flash(cb, "interrupted")


        elseif cb.active and not cb.channel then
            CB:Flash(cb, "failed")
        end
    elseif event == "UNIT_SPELLCAST_STOP" then
        if cb.holding then return end
        local castGUID, spellID = ...
        CB:OnCastStop(cb, castGUID, spellID)
    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        if cb.holding then return end

        local _, spellID, interruptedBy = ...
        CB:OnChannelStop(cb, spellID, Plain(interruptedBy) ~= nil)
    elseif event == "UNIT_SPELLCAST_EMPOWER_STOP" then
        if cb.holding then return end

        local _, spellID, complete = ...
        CB:OnChannelStop(cb, spellID, Plain(complete) == false)
    elseif event == "UNIT_SPELLCAST_INTERRUPTIBLE" then
        CB:SetInterruptible(cb, false)
    elseif event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE" then
        CB:SetInterruptible(cb, true)
    end
end


function CB:Refresh(f)
    local cb = f and f.dfUFCastBar
    if not cb or f.dfUFPreview then return end
    CB:Resync(f)
    if not cb.eventsOn then return end
    if CB:QueryCast(f.unit) then CB:Start(cb) else CB:Halt(cb); CB:ShowIdle(cb) end
end

function CB:OnUnitChanged(f) CB:Refresh(f) end







function CB:QueryCast(unit)
    if not unit then return nil end
    if UnitCastingInfo then
        local name, _, texture, _, _, _, castID, ni, spellID = UnitCastingInfo(unit)
        if name then
            local dur = UnitCastingDuration and UnitCastingDuration(unit)
            return "cast", name, texture, ni, spellID, dur, castID
        end
    end
    if UnitChannelInfo then
        local name, _, texture, _, _, _, ni, spellID, isEmpowered = UnitChannelInfo(unit)
        if name then

            local emp = (not IsSecret(isEmpowered)) and isEmpowered and true or false
            local dur
            if emp and UnitEmpoweredChannelDuration then
                dur = UnitEmpoweredChannelDuration(unit, true)
            elseif UnitChannelDuration then
                dur = UnitChannelDuration(unit)
            end
            return emp and "empower" or "channel", name, texture, ni, spellID, dur
        end
    end
    return nil
end




local function BaseColor(cb, db)
    if cb.channel then return K.RGBA(db.castbarChannelColor, 0.3, 0.7, 1) end
    if db.castbarClassColor and cb.unit == "player" and UnitClass then
        local class = select(2, UnitClass("player"))
        local c = (not IsSecret(class)) and class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        if c then return c.r, c.g, c.b end
    end
    return K.RGBA(db.castbarColor, 1, 0.7, 0)
end




function CB:PaintColor(cb, kickReady)
    local db = K.DB(cb.owner)
    if not db then return end
    local r, g, b = BaseColor(cb, db)
    if kickReady ~= nil then
        local kr, kg, kb = K.RGBA(db.castbarKickNotReadyColor, 0.9, 0.4, 0.1)
        r, g, b = Pick(kickReady, r, kr), Pick(kickReady, g, kg), Pick(kickReady, b, kb)
    end
    local nr, ng, nb = K.RGBA(db.castbarNonInterruptibleColor, 0.6, 0.6, 0.6)
    local ni = cb.ni
    cb.bar:SetStatusBarColor(Pick(ni, nr, r), Pick(ni, ng, g), Pick(ni, nb, b))
end

function CB:SetInterruptible(cb, notInterruptible)
    cb.ni = notInterruptible
    AlphaFrom(cb.shield, notInterruptible, 1, 0)
    if cb.kickOn then AlphaFrom(cb.clip, notInterruptible, 0, 1) end
    if cb.active then CB:PaintColor(cb, cb.kickReady) end
end

function CB:Start(cb, isUpdate)
    local f = cb.owner
    local db = K.DB(f)
    if not Enabled(db) then return end
    local kind, name, texture, ni, spellID, dur, castID = CB:QueryCast(f.unit)
    if not kind then CB:Finish(cb); return end
    if IsNil(dur) then



        cb.retries = (cb.retries or 0) + 1
        if cb.retries <= CB.RETRIES and C_Timer then
            local gen = cb.haltGen
            C_Timer.After(CB.RETRY_DELAY, function()
                if cb.haltGen ~= gen then return end
                if cb.owner:IsVisible() then CB:Start(cb, isUpdate) end
            end)
        end
        if cb.unit ~= "player" then return end
    end
    cb.retries = 0
    cb.active, cb.holding = true, false
    cb.kind = kind
    cb.channel = (kind == "channel")
    cb.dur = dur
    cb.spellID = spellID

    cb.castGUID = (kind == "cast") and Plain(castID) or nil
    cb.checkElapsed = 0
    cb.token = (cb.token or 0) + 1
    if IsNil(ni) then cb.ni = false else cb.ni = ni end


    local owned = dur and CB.ApplyTimer(cb.bar, dur, cb.channel)
    cb.fallback = nil
    if not owned then

        if cb.unit == "player" then cb.fallback = CB.PlayerFallbackStart(cb) end
        if not cb.fallback then
            cb.bar:SetMinMaxValues(0, 1)
            cb.bar:SetValue(0)
        end
    end


    if not IsNil(texture) then cb.icon:SetTexture(texture) end
    CB:PaintName(cb, name, db)
    CB:SetInterruptible(cb, cb.ni)
    CB:PaintImportant(cb, db)
    CB:SetupKick(cb, db)
    CB:PaintColor(cb, cb.kickReady)
    CB:StartTimerText(cb, db)


    if cb.unit == "player" then
        CB.PlayerLatency(cb, db)
        CB.PlayerStages(cb, db)
    else
        cb.latency:Hide()
        CB.HideStages(cb)
    end

    cb.spark:SetShown(cb.showSpark and true or false)
    CB.ShowFill(cb, true)
    CB:ApplyRange(f)
    cb:Show()
end

function CB:ApplyRange(f)
    local db = K.DB(f)
    K.RangeAlpha(f, f and f.dfUFCastBar, 1, tonumber(db and db.oorCastBarAlpha) or 0.5)
end

function CB:PaintName(cb, name, db)
    if db.castbarShowSpell == false then cb.text:SetText(""); return end
    if db.castbarShowTarget and UnitSpellTargetName then
        local ok, target = pcall(UnitSpellTargetName, cb.owner.unit)
        if ok and not IsNil(target) then
            cb.text:SetFormattedText("%s%s%s", name, db.castbarTargetSep or " > ", target)
            return
        end
    end
    cb.text:SetFormattedText("%s", name)
end

function CB:PaintImportant(cb, db)
    if not (db.castbarPriorityHighlight and not IsNil(cb.spellID) and C_Spell and C_Spell.IsSpellImportant) then
        cb.glow:SetAlpha(0)
        return
    end
    local ok, important = pcall(C_Spell.IsSpellImportant, cb.spellID)
    if ok then AlphaFrom(cb.glow, important, 1, 0) else cb.glow:SetAlpha(0) end
end


function CB:Halt(cb)
    cb.active, cb.holding, cb.dur, cb.fallback = false, false, nil, nil
    cb.kickReady, cb.kickOn = nil, nil
    cb.castGUID = nil
    cb.token = (cb.token or 0) + 1
    cb.haltGen = (cb.haltGen or 0) + 1
    if cb.binding then pcall(cb.binding.SetEnabled, cb.binding, false) end
    cb.timer:SetText("")
    cb.kickHost:SetAlpha(0)
    cb.glow:SetAlpha(0)
    cb.shield:SetAlpha(0)
    cb.latency:Hide()
    CB.HideStages(cb)
end




function CB.ShowFill(cb, on)
    local tex = cb.bar:GetStatusBarTexture()
    if tex then tex:SetAlpha(on and 1 or 0) end
end


function CB:ShowIdle(cb)
    local db = K.DB(cb.owner)
    if not Enabled(db) or db.castbarHideIdle ~= false or not cb.owner:IsVisible() then
        cb:Hide()
        return
    end
    CB.ShowFill(cb, false)
    cb.bar:SetMinMaxValues(0, 1)
    cb.bar:SetValue(0)
    cb.text:SetText("")
    cb.timer:SetText("")
    cb.spark:Hide()
    cb:SetAlpha(1)
    cb:Show()
end


function CB:Finish(cb)
    CB:Halt(cb)
    CB:ShowIdle(cb)
end



function CB:Flash(cb, reason)
    local f = cb.owner
    local db = K.DB(f)
    if not Enabled(db) then return end
    CB:Halt(cb)
    cb.holding = true
    local token = cb.token
    local full = FullDuration()
    if not (full and CB.ApplyTimer(cb.bar, full, false)) then
        cb.bar:SetMinMaxValues(0, 1)
        cb.bar:SetValue(1)
    end
    CB.ShowFill(cb, true)
    cb.bar:SetStatusBarColor(K.RGBA(db.castbarFailedColor, 0.9, 0.2, 0.2))
    local L = DF.L or {}
    if db.castbarShowSpell ~= false then
        cb.text:SetText(reason == "interrupted" and (L["Interrupted"] or "Interrupted") or (L["Failed"] or "Failed"))
    end
    cb.spark:Hide()
    cb:SetAlpha(1)
    cb:Show()
    if C_Timer then
        C_Timer.After(CB.HOLD, function()
            if cb.token ~= token then return end
            cb.holding = false
            CB:ShowIdle(cb)
        end)
    end
end








local function Decimals(db)
    local d = tonumber(db.castbarTimerDecimals) or 1
    if d < 0 then d = 0 elseif d > 2 then d = 2 end
    return math.floor(d)
end



function CB.NumberFormat(db)
    return "%." .. Decimals(db) .. "f"
end

function CB:BuildBinding(cb, db)
    local DU, SU = C_DurationUtil, C_StringUtil
    local P = Enum and Enum.DurationTextBindingProperty
    if not (DU and DU.CreateDurationTextBinding and SU and SU.CreateNumericRuleFormatter and P) then
        return nil
    end
    local fmtKey = (db.castbarTimerFormat or "REMAINING") .. ":" .. Decimals(db)
    if cb.binding and cb.bindingKey == fmtKey then return cb.binding end
    local ok, b = pcall(function()
        local step = ({ [0] = 1, 0.1, 0.01 })[Decimals(db)]
        local nf = SU.CreateNumericRuleFormatter()
        nf:SetBreakpoints({ { threshold = 0, step = step, format = CB.NumberFormat(db) } })
        local binding = cb.binding or DU.CreateDurationTextBinding()
        binding:SetFontString(cb.timer)
        local mode = db.castbarTimerFormat or "REMAINING"
        if mode == "REMAINING_TOTAL" then
            binding:SetTextFormat("{} / {}", {
                { property = P.RemainingDuration, formatter = nf },
                { property = P.TotalDuration, formatter = nf },
            })
        elseif mode == "ELAPSED" then
            binding:SetTextFormat("{}", { { property = P.ElapsedDuration, formatter = nf } })
        else
            binding:SetTextFormat("{}", { { property = P.RemainingDuration, formatter = nf } })
        end
        if binding.SetUpdateInterval then binding:SetUpdateInterval(0.05) end
        return binding
    end)
    if not ok then
        DF:DebugWarn("UF", "cast bar timer binding unavailable: %s", tostring(b))
        CB.noBinding = true
        return nil
    end
    cb.binding, cb.bindingKey = b, fmtKey
    return b
end

function CB:StartTimerText(cb, db)
    cb.textElapsed = 0
    cb.textFallback = nil
    if db.castbarShowTimer == false then cb.timer:SetText(""); return end
    local b = (not CB.noBinding) and cb.dur and CB:BuildBinding(cb, db)
    if b then
        local ok = pcall(function()
            b:SetDuration(cb.dur)
            b:SetEnabled(true)
        end)
        if ok then return end
    end
    cb.textFallback = true
    cb.timer:SetText("")
end


function CB:FallbackText(cb)
    local db = K.DB(cb.owner)
    local dur = cb.dur
    if not (db and dur) then cb.timer:SetText(""); return end
    local mode = db.castbarTimerFormat or "REMAINING"
    local ok, v, total = pcall(function()
        if mode == "ELAPSED" then return dur:GetElapsedDuration() end
        if mode == "REMAINING_TOTAL" then return dur:GetRemainingDuration(), dur:GetTotalDuration() end
        return dur:GetRemainingDuration()
    end)
    if not ok or IsSecret(v) or IsSecret(total) or v == nil then
        cb.timer:SetText("")
        return
    end
    local nf = CB.NumberFormat(db)
    if total ~= nil then
        cb.timer:SetText(format(nf .. " / " .. nf, v, total))
    else
        cb.timer:SetText(format(nf, v))
    end
end




function CB:SetupKick(cb, db)
    cb.kickReady, cb.kickOn = nil, false
    cb.kickHost:SetAlpha(0)
    if not (CB.KICK_UNITS[cb.unit] and db.castbarKickTick ~= false and cb.dur) then return end
    if not (C_Spell and C_Spell.GetSpellCooldownDuration) then return end
    if not CB:PickInterrupt() then return end
    local ok = pcall(function()
        local total = cb.dur:GetTotalDuration()
        local w = cb.barWidth or cb.bar:GetWidth()
        local rev = (cb.channel and true or false) ~= (db.castbarReverse and true or false)
        local pos, kick = cb.positioner, cb.kickBar
        pos:SetMinMaxValues(0, total)
        pos:SetReverseFill(rev)
        pos:SetValue(0)
        kick:SetMinMaxValues(0, total)
        kick:SetReverseFill(rev)
        kick:ClearAllPoints()
        kick:SetWidth(w)
        kick:SetPoint("TOP", cb.bar, "TOP")
        kick:SetPoint("BOTTOM", cb.bar, "BOTTOM")
        cb.kickTick:ClearAllPoints()
        local ptex, ktex = pos:GetStatusBarTexture(), kick:GetStatusBarTexture()
        if rev then
            kick:SetPoint("RIGHT", ptex, "LEFT")
            cb.kickTick:SetPoint("CENTER", ktex, "LEFT")
        else
            kick:SetPoint("LEFT", ptex, "RIGHT")
            cb.kickTick:SetPoint("CENTER", ktex, "RIGHT")
        end
    end)
    if not ok then return end
    cb.kickOn = true
    cb.kickElapsed = CB.KICK_INTERVAL
    CB:UpdateKick(cb)
end


function CB:UpdateKick(cb)
    if not cb.kickOn then return end
    local id = CB.interruptID
    local ok, cd = pcall(C_Spell.GetSpellCooldownDuration, id, true)
    if not ok or IsNil(cd) then
        cb.kickHost:SetAlpha(0)
        return
    end
    local ok2, ready = pcall(cd.IsZero, cd)
    if not ok2 then cb.kickHost:SetAlpha(0); return end
    pcall(function() cb.kickBar:SetValue(cd:GetRemainingDuration()) end)





    AlphaFrom(cb.clip, cb.ni, 0, 1)
    AlphaFrom(cb.kickHost, ready, 0, 1)
    cb.kickReady = ready
    CB:PaintColor(cb, ready)
end






function CB:Expired(cb)
    if cb.fallback then return CB.PlayerFallbackExpired(cb) end
    local d = cb.dur
    if not (d and d.GetRemainingDuration) then return false end
    local ok, rem = pcall(d.GetRemainingDuration, d)
    if not ok or IsSecret(rem) or type(rem) ~= "number" then return false end
    return rem <= 0
end

function CB:OnUpdate(cb, elapsed)
    if not cb.active then return end


    cb.checkElapsed = (cb.checkElapsed or 0) + elapsed
    if cb.checkElapsed >= CB.CHECK_INTERVAL and not cb.owner.dfUFPreview then
        cb.checkElapsed = 0
        if CB:Expired(cb) and not CB:QueryCast(cb.owner.unit) then
            CB:Finish(cb)
            return
        end
    end
    if cb.kickOn and cb.dur then

        pcall(function() cb.positioner:SetValue(cb.dur:GetElapsedDuration()) end)
        cb.kickElapsed = (cb.kickElapsed or 0) + elapsed
        if cb.kickElapsed >= CB.KICK_INTERVAL then
            cb.kickElapsed = 0
            CB:UpdateKick(cb)
        end
    end
    if cb.textFallback then
        cb.textElapsed = (cb.textElapsed or 0) + elapsed
        if cb.textElapsed >= CB.TEXT_INTERVAL then
            cb.textElapsed = 0
            CB:FallbackText(cb)
        end
    end
    if cb.fallback then CB.PlayerFallbackTick(cb) end
end







local function PlayerTimes(cb)
    if cb.unit ~= "player" then return nil end
    local unit = cb.owner.unit
    local s, e
    if cb.channel or cb.kind == "empower" then
        s, e = select(4, UnitChannelInfo(unit))
    else
        s, e = select(4, UnitCastingInfo(unit))
    end
    if type(s) ~= "number" or type(e) ~= "number" or IsSecret(s) or IsSecret(e) or e <= s then return nil end
    return s, e
end


function CB.PlayerFallbackStart(cb)
    local s, e = PlayerTimes(cb)
    if not s then return nil end
    cb.bar:SetMinMaxValues(s, e)
    return { s = s, e = e }
end


function CB.PlayerFallbackExpired(cb)
    local fb = cb.fallback
    if not fb then return false end
    return GetTime() * 1000 >= fb.e
end

function CB.PlayerFallbackTick(cb)
    local fb = cb.fallback
    if not fb then return end
    local now = GetTime() * 1000
    if cb.channel then
        cb.bar:SetValue(fb.e - (now - fb.s))
    else
        cb.bar:SetValue(now)
    end
end


function CB.PlayerLatency(cb, db)
    cb.latency:Hide()
    if cb.unit ~= "player" or not db.castbarLatency or cb.channel or not GetNetStats then return end
    local s, e = PlayerTimes(cb)
    if not s then return end
    local lat = select(4, GetNetStats())
    if type(lat) ~= "number" or IsSecret(lat) or lat <= 0 then return end
    local frac = lat / (e - s)
    if frac > 1 then frac = 1 end
    local w = (cb.barWidth or 0) * frac
    if w < 1 then return end
    cb.latency:ClearAllPoints()
    local edge = db.castbarReverse and "LEFT" or "RIGHT"
    cb.latency:SetPoint("TOP" .. edge, cb.bar, "TOP" .. edge, 0, 0)
    cb.latency:SetPoint("BOTTOM" .. edge, cb.bar, "BOTTOM" .. edge, 0, 0)
    cb.latency:SetWidth(w)
    cb.latency:Show()
end

function CB.HideStages(cb)
    for _, t in ipairs(cb.stages) do t:Hide() end
end


function CB.PlayerStages(cb, db)
    CB.HideStages(cb)
    if cb.unit ~= "player" or cb.kind ~= "empower" or db.castbarEmpower == false then return end
    if not UnitEmpoweredStagePercentages then return end
    local ok, pcts = pcall(UnitEmpoweredStagePercentages, cb.owner.unit, true)
    if not ok or type(pcts) ~= "table" then return end
    local w = cb.barWidth or 0

    local scale = 1
    for i = 1, #pcts do
        local p = pcts[i]
        if type(p) ~= "number" or IsSecret(p) then return end
        if p > 1 then scale = 100 end
    end
    local sum = 0

    for i = 1, #pcts - 1 do
        sum = sum + pcts[i] / scale
        local t = cb.stages[i]
        if not t then
            t = cb.bar:CreateTexture(nil, "OVERLAY", nil, 3)
            t:SetTexture(K.WHITE)
            t:SetVertexColor(1, 1, 1, 0.8)
            t:SetWidth(1)
            cb.stages[i] = t
        end
        local x = sum * w
        t:ClearAllPoints()
        t:SetPoint("TOP", cb.bar, "TOPLEFT", x, 0)
        t:SetPoint("BOTTOM", cb.bar, "BOTTOMLEFT", x, 0)
        t:Show()
    end
end






CB.PREVIEW_TOTAL, CB.PREVIEW_ELAPSED = 2.5, 1.2

function CB:Preview(f)
    local cb = f and f.dfUFCastBar
    if not cb then return end
    local db = K.DB(f)
    CB:Layout(f)
    if not Enabled(db) then cb:Hide(); return end
    CB:Halt(cb)


    local P = UF.Preview
    if f.dfUFPreviewIdle or (P and P.TestOn and not P:TestOn("showCastBars")) then
        CB:ShowIdle(cb)
        return
    end
    local dur = SampleDuration(CB.PREVIEW_TOTAL, CB.PREVIEW_ELAPSED)
    cb.active, cb.channel, cb.kind, cb.dur, cb.ni = true, false, "cast", dur, false
    if not (dur and CB.ApplyTimer(cb.bar, dur, false)) then
        cb.bar:SetMinMaxValues(0, 1)
        cb.bar:SetValue(CB.PREVIEW_ELAPSED / CB.PREVIEW_TOTAL)
    end
    local name = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(116)) or "Frostbolt"
    local icon = (C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(116)) or 135846
    cb.icon:SetTexture(icon)
    CB:PaintName(cb, name, { castbarShowSpell = db.castbarShowSpell })
    CB:SetInterruptible(cb, false)
    CB:PaintColor(cb, nil)
    CB:StartTimerText(cb, db)
    cb.spark:SetShown(cb.showSpark and true or false)
    CB.ShowFill(cb, true)
    cb:SetAlpha(1)
    cb:Show()
    if C_Timer and not cb.previewLoop then
        cb.previewLoop = true
        C_Timer.After(CB.PREVIEW_TOTAL - CB.PREVIEW_ELAPSED + 0.5, function()
            cb.previewLoop = nil
            if f:IsVisible() then CB:Preview(f) end
        end)
    end
end




if CreateFrame then
    local driver = CreateFrame("Frame")
    for _, ev in ipairs({ "PLAYER_SPECIALIZATION_CHANGED", "SPELLS_CHANGED", "PLAYER_TALENT_UPDATE",
                          "TRAIT_CONFIG_UPDATED", "PLAYER_ENTERING_WORLD" }) do
        pcall(driver.RegisterEvent, driver, ev)
    end
    driver:SetScript("OnEvent", function() CB:ForgetInterrupt() end)
    CB.driver = driver
end

E:Register(CB)
