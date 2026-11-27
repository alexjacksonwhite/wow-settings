local addonName, DF = ...












local issecretvalue = issecretvalue or function() return false end
local pairs, ipairs = pairs, ipairs
local wipe = wipe
local format = string.format
local tinsert = table.insert
local tsort = table.sort
local GetNumGroupMembers = GetNumGroupMembers
local GetNumSubgroupMembers = GetNumSubgroupMembers
local IsInRaid = IsInRaid
local UnitGUID = UnitGUID
local ceil = math.ceil
local InCombatLockdown = InCombatLockdown
local UnitExists = UnitExists
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local GetTime = GetTime
local IsShiftKeyDown = IsShiftKeyDown
local IsControlKeyDown = IsControlKeyDown
local IsAltKeyDown = IsAltKeyDown
local bindingTooltip = CreateFrame("GameTooltip", "DFBindingTooltip", UIParent, "GameTooltipTemplate")
bindingTooltip:SetFrameStrata("TOOLTIP")
if bindingTooltip.NineSlice then
    for _, piece in pairs({"TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner", "TopEdge", "BottomEdge", "LeftEdge", "RightEdge"}) do
        if bindingTooltip.NineSlice[piece] then bindingTooltip.NineSlice[piece]:SetAlpha(0) end
    end
end
DFBindingTooltipTextLeft1:SetFontObject(GameTooltipText)










function DF:CreateFrameBorder(frame, db)














    frame.border = DF.Border:New(frame, { frameLevelOffset = 14 })
    DF:ApplyFrameBorder(frame, db)
    return frame.border
end

function DF:ApplyFrameBorder(frame, db)
    if not frame or not frame.border then return end


    if frame.dfPinnedBorderDB then db = frame.dfPinnedBorderDB end
    db = db or (DF.GetFrameDB and DF:GetFrameDB(frame))
    if not db then return end








    DF.Border:Apply(frame.border, DF.Border:BuildSpec(db, "frame", {
        unit  = frame.unit,
        frame = frame,
    }))



    if frame.dfHappinessBorder and DF.PetHappiness then
        DF.PetHappiness.PaintBorder(frame.border, frame.dfHappinessBorder, db.frameBorderColor)
    end
end

local BINDING_SHORT_NAMES = {
    LeftButton = "Left", RightButton = "Right", MiddleButton = "Middle",
}
local BINDING_SORT_ORDER = {
    LeftButton = 1, MiddleButton = 2, RightButton = 3,
    Button4 = 4, Button5 = 5, Button6 = 6, Button7 = 7, Button8 = 8,
    Button9 = 9, Button10 = 10, Button11 = 11, Button12 = 12,
    Button13 = 13, Button14 = 14, Button15 = 15, Button16 = 16,
}


local lines = {}

local function getActiveModifier()
    local mods = ""
    if IsShiftKeyDown() then mods = mods .. "shift-" end
    if IsControlKeyDown() then mods = mods .. "ctrl-" end
    if IsAltKeyDown() then mods = mods .. "alt-" end
    if IsMetaKeyDown and IsMetaKeyDown() then mods = mods .. "meta-" end
    return mods
end

local function bindingMatchesMod(binding, activeMod)
    local mods = binding.modifiers or ""
    return mods == activeMod
end


local function positionBindingTooltip(anchorFrame, db)
    local anchor = db.tooltipBindingAnchor or "FRAME"
    local anchorPos = db.tooltipBindingAnchorPos or "TOPRIGHT"
    local offsetX = db.tooltipBindingX or 4
    local offsetY = db.tooltipBindingY or 0

    bindingTooltip:ClearAllPoints()
    if anchor == "CURSOR" then

        local cursorX, cursorY = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        bindingTooltip:SetOwner(anchorFrame, "ANCHOR_NONE")
        bindingTooltip:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", cursorX / scale + offsetX, cursorY / scale + offsetY)
    elseif anchor == "FRAME" then
        bindingTooltip:SetOwner(anchorFrame, "ANCHOR_NONE")

        local opposites = {
            TOPLEFT = "BOTTOMRIGHT", TOP = "BOTTOM", TOPRIGHT = "BOTTOMLEFT",
            LEFT = "RIGHT", CENTER = "CENTER", RIGHT = "LEFT",
            BOTTOMLEFT = "TOPRIGHT", BOTTOM = "TOP", BOTTOMRIGHT = "TOPLEFT",
        }
        local tooltipAnchor = opposites[anchorPos] or "BOTTOMLEFT"
        bindingTooltip:SetPoint(tooltipAnchor, anchorFrame, anchorPos, offsetX, offsetY)
    else

        bindingTooltip:SetOwner(anchorFrame, "ANCHOR_NONE")
        bindingTooltip:SetPoint("TOPLEFT", anchorFrame, "TOPRIGHT", 4, 0)
    end
end

function DF:ShowBindingTooltip(anchorFrame)
    local CC = DF.ClickCast
    if not CC or not CC.db or not CC.db.bindings then return end


    local db = DF:GetFrameDB(anchorFrame)
    if not db.tooltipBindingEnabled then return end

    local inCombat = DF.playerInCombat and true or false






    if not DF:TooltipAllowed(db, "Binding", "binding") then
        bindingTooltip:Hide()
        bindingTooltip.anchorFrame = nil
        return
    end

    local activeMod = getActiveModifier()
    bindingTooltip:ClearLines()
    positionBindingTooltip(anchorFrame, db)
    wipe(lines)
    local unit = anchorFrame.unit
    local isDead = false
    if anchorFrame.dfIsTestFrame then
        local testData = DF:GetTestDataForFrame(anchorFrame, anchorFrame.index, anchorFrame.isRaidFrame)
        isDead = testData and testData.status == "Dead"
    elseif unit and UnitExists(unit) then
        isDead = UnitIsDeadOrGhost(unit)
        if issecretvalue(isDead) then isDead = false end
    end
    local smartResMode = CC.db.options and CC.db.options.smartResurrection or "disabled"
    local resSpells = smartResMode ~= "disabled" and CC.GetPlayerResurrectionSpells and CC:GetPlayerResurrectionSpells() or nil
    for _, binding in ipairs(CC.db.bindings) do
        if binding.enabled ~= false and bindingMatchesMod(binding, activeMod) then
            local keyName
            local sortKey = 99
            if binding.bindType == "mouse" then
                keyName = BINDING_SHORT_NAMES[binding.button] or (binding.button and binding.button:match("Button(%d+)") and "Mouse " .. binding.button:match("Button(%d+)")) or binding.button
                sortKey = BINDING_SORT_ORDER[binding.button] or 99
            else
                keyName = binding.key or "?"
            end
            local action = binding.spellName or binding.actionType or "?"
            local r, g, b = 1, 1, 1
            local suffix = ""

            local smartResApplied = false
            if isDead and resSpells and not CC:IsResurrectionSpell(binding.spellName) and binding.targetType ~= "hostile" then
                if inCombat and smartResMode == "normal+combat" and resSpells.combat then
                    action = resSpells.combat
                    smartResApplied = true
                elseif not inCombat then
                    action = resSpells.mass or resSpells.normal or action
                    smartResApplied = true
                end
            end

            local spellRef = binding.spellId
            if not smartResApplied then
                if spellRef and C_Spell.GetOverrideSpell then
                    spellRef = C_Spell.GetOverrideSpell(spellRef) or spellRef
                end
                local ref = spellRef or binding.spellName
                if ref and C_Spell.GetSpellName then
                    action = C_Spell.GetSpellName(ref) or action
                end
            end
            if not inCombat and not smartResApplied then
                spellRef = spellRef or binding.spellName
                if spellRef and C_Spell.IsSpellUsable then
                    local usable = C_Spell.IsSpellUsable(spellRef)
                    if issecretvalue(usable) then usable = nil end
                    local cdLeft = 0
                    local hasSecretCD = false
                    if usable and C_Spell.GetSpellCharges then
                        local charges = C_Spell.GetSpellCharges(spellRef)
                        if charges then
                            if issecretvalue(charges.currentCharges) then
                                hasSecretCD = true
                            elseif charges.currentCharges == 0 then
                                usable = false
                                if not issecretvalue(charges.cooldownStartTime) then
                                    cdLeft = charges.cooldownStartTime + charges.cooldownDuration - GetTime()
                                end
                            end
                        end
                    end
                    if usable and C_Spell.GetSpellCooldown then
                        local cd = C_Spell.GetSpellCooldown(spellRef)
                        if cd and cd.duration then
                            if issecretvalue(cd.duration) then
                                hasSecretCD = true
                            elseif cd.duration > 1.5 then
                                usable = false
                                if not issecretvalue(cd.startTime) then
                                    cdLeft = cd.startTime + cd.duration - GetTime()
                                end
                            end
                        end
                    end
                    if usable ~= nil and not hasSecretCD then
                        r, g, b = usable and 0 or 1, usable and 1 or 0, 0
                    end
                    if cdLeft > 0 then
                        suffix = " (" .. ceil(cdLeft) .. "s)"
                    end
                end
            end

            if unit and binding.spellId and C_Spell.IsSpellInRange then
                local inRange = C_Spell.IsSpellInRange(binding.spellId, unit)
                if not issecretvalue(inRange) and inRange == false then r, g, b = 1, 0, 0; suffix = " (OOR)" end
            end

            if isDead and not smartResApplied then r, g, b = 1, 0, 0; suffix = " (DEAD)" end
            local hex = format("|cff%02x%02x%02x", r * 255, g * 255, b * 255)
            tinsert(lines, {text = keyName .. ": " .. hex .. action .. suffix .. "|r", sort = sortKey, smartRes = smartResApplied})
        end
    end
    tsort(lines, function(a, b) return a.sort < b.sort end)
    local smartResShown = false
    for _, line in ipairs(lines) do
        if line.smartRes and smartResShown then

        else
            if line.smartRes then smartResShown = true end
            bindingTooltip:AddLine(line.text, 0.7, 0.7, 0.7)
        end
    end
    if #lines > 0 then bindingTooltip:Show() else bindingTooltip:Hide() end
    bindingTooltip.anchorFrame = anchorFrame
end

bindingTooltip:RegisterEvent("MODIFIER_STATE_CHANGED")
bindingTooltip:RegisterEvent("SPELL_UPDATE_COOLDOWN")
bindingTooltip:SetScript("OnEvent", function(self)
    if self.anchorFrame then DF:ShowBindingTooltip(self.anchorFrame) end
end)







function DF:ShowRaiderIOFallback(tooltip, unit)
    local rio = _G.RaiderIO
    if not (rio and rio.ShowProfile) or not unit then return end
    if tooltip.GetPrimaryTooltipData then
        local data = tooltip:GetPrimaryTooltipData()
        local guid = data and data.guid
        if guid and not issecretvalue(guid) then return end
    else
        local _, ttUnit = tooltip:GetUnit()
        if ttUnit and not issecretvalue(ttUnit) then return end
    end
    rio.ShowProfile(tooltip, unit)
end







local tooltipRefreshTicker = nil
local tooltipRefreshFrame = nil
local tooltipRefreshModState = 0

local function GetModifierState()
    local s = 0
    if IsShiftKeyDown() then s = s + 1 end
    if IsControlKeyDown() then s = s + 2 end
    if IsAltKeyDown() then s = s + 4 end
    return s
end















local TOOLTIP_MOD_CHECK = {
    CTRL  = IsControlKeyDown,
    ALT   = IsAltKeyDown,
    SHIFT = IsShiftKeyDown,
}

















function DF:TooltipVisibilityMode(db, kind)
    if not db or not kind then return "SHOW" end

    local key = DF.playerInCombat and "Combat" or "OutOfCombat"
    return db["tooltip" .. kind .. key] or "SHOW"
end





local function TooltipOwnerName(owner)
    if not owner then return "nil" end
    return (owner.GetDebugName and owner:GetDebugName())
        or (owner.GetName and owner:GetName()) or "anonymous"
end

local function HideOwnedTooltipNow(frame, path)
    if not GameTooltip:IsShown() then return end
    local owner = GameTooltip:GetOwner()
    if owner == frame then
        GameTooltip:Hide()
        return
    end
    if DF.DebugActive and DF:DebugActive("TOOLTIP") then
        DF:Debug("TOOLTIP", "%s: suppressed, but a tooltip is up owned by %s - not ours, left alone",
            tostring(path or "?"), TooltipOwnerName(owner))
    end
end
















local tooltipDeferredCheck = nil
function DF:HideOwnedTooltip(frame, path)
    HideOwnedTooltipNow(frame, path)
    if tooltipDeferredCheck then return end
    tooltipDeferredCheck = true
    C_Timer.After(0, function()
        tooltipDeferredCheck = nil


        if not frame or not frame.dfIsHovered then return end
        HideOwnedTooltipNow(frame, (path or "?") .. "+deferred")
    end)
end




function DF:TooltipAllowed(db, kind, path)
    local mode = DF:TooltipVisibilityMode(db, kind)
    local allowed
    if mode == "HIDE" then
        allowed = false
    else
        local check = TOOLTIP_MOD_CHECK[mode]
        allowed = (not check) or (check() and true or false)
    end
    if DF.DebugActive and DF:DebugActive("TOOLTIP") then
        DF:Debug("TOOLTIP", "%s %s: mode=%s combat=%s -> %s",
            tostring(path or "?"), tostring(kind), tostring(mode),
            DF.playerInCombat and "y" or "n", allowed and "SHOW" or "suppress")
    end
    return allowed
end




local TOOLTIP_KINDS = { "Frame", "Binding" }
local function AnyTooltipModifierConfigured(db)
    if not db then return false end
    for i = 1, #TOOLTIP_KINDS do
        if TOOLTIP_MOD_CHECK[DF:TooltipVisibilityMode(db, TOOLTIP_KINDS[i])] then
            return true
        end
    end
    return false
end






local tooltipHoverFrame = nil
local tooltipHoverHandler = nil







function DF:NoteTooltipHover(frame, handler)
    tooltipHoverFrame, tooltipHoverHandler = frame, handler
end
function DF:ClearTooltipHover(frame)
    if tooltipHoverFrame == frame then
        tooltipHoverFrame, tooltipHoverHandler = nil, nil
    end
end

























GameTooltip:HookScript("OnShow", function(tt)
    local f = tooltipHoverFrame
    if not f or not f.dfIsHovered then return end
    if tt:GetOwner() ~= f then return end
    local db = DF.GetFrameDB and DF:GetFrameDB(f)
    if DF:TooltipAllowed(db, "Frame", "onshow") then return end
    tt:Hide()
end)

local tooltipModWatcher = CreateFrame("Frame")
tooltipModWatcher:RegisterEvent("MODIFIER_STATE_CHANGED")




tooltipModWatcher:RegisterEvent("PLAYER_REGEN_DISABLED")
tooltipModWatcher:SetScript("OnEvent", function(_, event)
    local f = tooltipHoverFrame
    if not f or not f.dfIsHovered then return end




    if event == "MODIFIER_STATE_CHANGED" then



        local db = DF.GetFrameDB and DF:GetFrameDB(f)
        if not AnyTooltipModifierConfigured(db) then return end
    end


    if tooltipHoverHandler then tooltipHoverHandler(f) end
end)

local function StartTooltipRefresh(frame)
    tooltipRefreshFrame = frame


    tooltipRefreshModState = GetModifierState()
    if tooltipRefreshTicker then return end
    tooltipRefreshTicker = C_Timer.NewTicker(0.25, function()
        local f = tooltipRefreshFrame
        if not f or not f.dfIsHovered or not GameTooltip:IsShown() then
            tooltipRefreshTicker:Cancel()
            tooltipRefreshTicker = nil
            tooltipRefreshFrame = nil
            return
        end








        local db = DF.GetFrameDB and DF:GetFrameDB(f)
        if not DF:TooltipAllowed(db, "Frame", "ticker") then
            DF:HideOwnedTooltip(f, "ticker")
            tooltipRefreshTicker:Cancel()
            tooltipRefreshTicker = nil
            tooltipRefreshFrame = nil
            return
        end



        local mod = GetModifierState()
        if mod == tooltipRefreshModState then return end
        tooltipRefreshModState = mod
        GameTooltip:SetUnit(f.unit)
        DF:ShowRaiderIOFallback(GameTooltip, f.unit)
    end)
end

local function StopTooltipRefresh()
    tooltipRefreshFrame = nil
    if tooltipRefreshTicker then
        tooltipRefreshTicker:Cancel()
        tooltipRefreshTicker = nil
    end
end


function DF:StartTooltipRefresh(frame) StartTooltipRefresh(frame) end
function DF:StopTooltipRefresh() StopTooltipRefresh() end


function DF:TestDurationDebug()
    local o = DF:Out("Aura Duration API")



    o:Section("C_UnitAuras", C_UnitAuras and "present" or "MISSING")
    if C_UnitAuras then
        local fns = {
            "GetAuraDurationRemainingPercent", "GetAuraDurationRemaining",
            "GetAuraDataByIndex", "DoesAuraHaveExpirationTime",
        }
        for _, fn in ipairs(fns) do
            o:Field(fn, C_UnitAuras[fn] ~= nil, C_UnitAuras[fn] and "GOOD" or "BAD")
        end
    end

    o:Section("C_CurveUtil", C_CurveUtil and "present" or "MISSING")
    if C_CurveUtil then
        o:Field("CreateColorCurve", C_CurveUtil.CreateColorCurve ~= nil,
            C_CurveUtil.CreateColorCurve and "GOOD" or "BAD")
    end

    o:Section("Sample aura")
    local auraData = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
        and C_UnitAuras.GetAuraDataByIndex("player", 1, "HELPFUL")
    if not auraData then
        o:Line("No buff in player slot 1 — buff yourself and re-run.", "NEUTRAL")
    else
        local auraName = "(protected)"
        pcall(function() auraName = auraData.name or "?" end)
        o:Field("name", auraName, "NEUTRAL")
        local dt = type(auraData.duration)
        o:Field("duration", tostring(auraData.duration) .. " (" .. dt .. ")", "NEUTRAL")
        o:Field("expirationTime", tostring(auraData.expirationTime), "NEUTRAL")
        if dt == "table" then
            local keys = {}
            for k, v in pairs(auraData.duration) do keys[#keys + 1] = "." .. tostring(k) .. " = " .. type(v) end
            table.sort(keys)
            o:Line("duration is a TABLE — fields:", "WARN")
            o:More(keys, 8)
        end
    end
end




DF:RegisterDebugSlash("DFDURATIONDEBUG", "Aura duration API availability dump", true, "/dfduration")
SlashCmdList["DFDURATIONDEBUG"] = function(msg)
    DF:TestDurationDebug()
end


local pairs, ipairs, type, wipe = pairs, ipairs, type, wipe
local CreateFrame = CreateFrame
local UnitExists = UnitExists
local InCombatLockdown = InCombatLockdown
local RegisterUnitWatch = RegisterUnitWatch


















local RESTED_Z = {
    sizes    = {8, 11, 14},
    offsetsX = {0, 5, 12},
    offsetsY = {0, 3, 7},
    width = 24, height = 18,
    cycle = 2.0,
}




local RESTED_GLOW = {
    FILL  = { mid = 0.3,  amp = 0.15, outset = 4 },
    OUTER = { mid = 0.75, amp = 0.25, outset = 0 },
}



local OUTER_GLOW_FILE = "Interface\\AddOns\\DandersFrames\\Media\\DF_OuterGlow"
local OUTER_GLOW_SPREAD = 10
local OG_LO, OG_HI = 24 / 64, 40 / 64


local OUTER_GLOW_PIECES = {
    { 0, OG_LO, 0, OG_LO,         { "BOTTOMRIGHT", "TOPLEFT" }, nil, "wh" },
    { OG_LO, OG_HI, 0, OG_LO,     { "BOTTOMLEFT", "TOPLEFT" }, { "BOTTOMRIGHT", "TOPRIGHT" }, "h" },
    { OG_HI, 1, 0, OG_LO,         { "BOTTOMLEFT", "TOPRIGHT" }, nil, "wh" },
    { 0, OG_LO, OG_LO, OG_HI,     { "TOPRIGHT", "TOPLEFT" }, { "BOTTOMRIGHT", "BOTTOMLEFT" }, "w" },
    { OG_HI, 1, OG_LO, OG_HI,     { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, "w" },
    { 0, OG_LO, OG_HI, 1,         { "TOPRIGHT", "BOTTOMLEFT" }, nil, "wh" },
    { OG_LO, OG_HI, OG_HI, 1,     { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" }, "h" },
    { OG_HI, 1, OG_HI, 1,         { "TOPLEFT", "BOTTOMRIGHT" }, nil, "wh" },
}



local function CreateOuterGlow(host, spread)
    local glow = CreateFrame("Frame", nil, host)
    glow:SetFrameLevel(host:GetFrameLevel())
    glow.spread = spread
    glow.pieces = {}
    for i, p in ipairs(OUTER_GLOW_PIECES) do
        local t = glow:CreateTexture(nil, "ARTWORK")
        t:SetTexture(OUTER_GLOW_FILE)
        t:SetTexCoord(p[1], p[2], p[3], p[4])
        t:SetVertexColor(1, 0.82, 0, 1)
        t:SetBlendMode("ADD")
        t:SetPoint(p[5][1], glow, p[5][2], 0, 0)
        if p[6] then t:SetPoint(p[6][1], glow, p[6][2], 0, 0) end
        if p[7] == "wh" then
            t:SetSize(spread, spread)
        elseif p[7] == "w" then
            t:SetWidth(spread)
        else
            t:SetHeight(spread)
        end
        glow.pieces[i] = t
    end
    glow:Hide()
    return glow
end




















local OUTER_GLOW_INNER_FILE = "Interface\\AddOns\\DandersFrames\\Media\\DF_OuterGlowInner"
local GLOW_SNAP = 3
local floor, sort = math.floor, table.sort



local GLOW_COORDS = {
    TOP    = { OG_LO, OG_HI, 0, OG_LO },
    BOTTOM = { OG_LO, OG_HI, OG_HI, 1 },
    LEFT   = { 0, OG_LO, OG_LO, OG_HI },
    RIGHT  = { OG_HI, 1, OG_LO, OG_HI },
    OUT_TL = { 0, OG_LO, 0, OG_LO },
    OUT_TR = { OG_HI, 1, 0, OG_LO },
    OUT_BL = { 0, OG_LO, OG_HI, 1 },
    OUT_BR = { OG_HI, 1, OG_HI, 1 },
    IN_TL  = { 0, 1, 0, 1 },
    IN_TR  = { 1, 0, 0, 1 },
    IN_BL  = { 0, 1, 1, 0 },
    IN_BR  = { 1, 0, 1, 0 },
}

local function Round(v) return floor(v + 0.5) end





local function SnapEdges(rects, field, low)
    local vals = {}
    for _, r in ipairs(rects) do vals[#vals + 1] = r[field] end
    sort(vals)
    local to = {}
    local i = 1
    while i <= #vals do
        local j = i
        while j < #vals and vals[j + 1] - vals[i] <= GLOW_SNAP do j = j + 1 end
        for k = i, j do to[vals[k]] = low and vals[i] or vals[j] end
        i = j + 1
    end
    for _, r in ipairs(rects) do r[field] = to[r[field]] end
end

local function UniqueSorted(rects, a, b)
    local seen, out = {}, {}
    for _, r in ipairs(rects) do
        for _, v in ipairs({ r[a], r[b] }) do
            if not seen[v] then seen[v] = true; out[#out + 1] = v end
        end
    end
    sort(out)
    return out
end



local function Bridge(cells, nx, ny, xs, ys, maxLen, along)
    local changed = false
    local outer, inner = (along == "x") and ny or nx, (along == "x") and nx or ny
    local coords = (along == "x") and xs or ys
    for o = 1, outer do
        local function get(n) if along == "x" then return cells[n][o] end return cells[o][n] end
        local function set(n) if along == "x" then cells[n][o] = true else cells[o][n] = true end end
        local n = 1
        while n <= inner do
            if not get(n) then
                local s = n
                while n <= inner and not get(n) do n = n + 1 end

                if s > 1 and n <= inner and coords[n] - coords[s] <= maxLen then
                    for k = s, n - 1 do set(k) end
                    changed = true
                end
            else
                n = n + 1
            end
        end
    end
    return changed
end







local function OutlineGrid(rects, maxGap, exact)
    local work = {}
    for _, r in ipairs(rects or {}) do
        local l, t, rr, b = r[1], r[2], r[3], r[4]
        if not exact then l, t, rr, b = Round(l), Round(t), Round(rr), Round(b) end
        if rr > l and b > t then work[#work + 1] = { l, t, rr, b } end
    end
    if #work == 0 then return nil end
    if not exact then
        SnapEdges(work, 1, true); SnapEdges(work, 3, false)
        SnapEdges(work, 2, true); SnapEdges(work, 4, false)
    end

    local xs, ys = UniqueSorted(work, 1, 3), UniqueSorted(work, 2, 4)
    local nx, ny = #xs - 1, #ys - 1
    local xi, yi = {}, {}
    for i, v in ipairs(xs) do xi[v] = i end
    for j, v in ipairs(ys) do yi[v] = j end
    local cells = {}
    for i = 1, nx do cells[i] = {} end
    for _, r in ipairs(work) do
        for i = xi[r[1]], xi[r[3]] - 1 do
            for j = yi[r[2]], yi[r[4]] - 1 do cells[i][j] = true end
        end
    end
    if maxGap and maxGap > 0 then
        for _ = 1, 4 do
            local a = Bridge(cells, nx, ny, xs, ys, maxGap, "x")
            local b = Bridge(cells, nx, ny, xs, ys, maxGap, "y")
            if not (a or b) then break end
        end
    end
    return cells, xs, ys, nx, ny
end
DF.OutlineGrid = OutlineGrid









local function OutlineLoops(cells, xs, ys, nx, ny)
    local function C(i, j) return i >= 1 and i <= nx and j >= 1 and j <= ny and cells[i][j] == true end
    local stride = ny + 2
    local out, segs = {}, {}
    local function Add(i1, j1, i2, j2)
        local id = i1 * stride + j1
        local list = out[id]
        if not list then list = {}; out[id] = list end
        local s = { i1, j1, i2, j2, i2 - i1, j2 - j1 }
        list[#list + 1] = s
        segs[#segs + 1] = s
    end
    for j = 1, ny + 1 do
        for i = 1, nx do
            local above, below = C(i, j - 1), C(i, j)
            if below and not above then Add(i, j, i + 1, j)
            elseif above and not below then Add(i + 1, j, i, j) end
        end
    end
    for i = 1, nx + 1 do
        for j = 1, ny do
            local left, right = C(i - 1, j), C(i, j)
            if left and not right then Add(i, j, i, j + 1)
            elseif right and not left then Add(i, j + 1, i, j) end
        end
    end

    local used, loops = {}, {}


    local function Next(seg, first)
        local best, bestRank
        for _, c in ipairs(out[seg[3] * stride + seg[4]] or {}) do
            if not used[c] or c == first then
                local cross = seg[5] * c[6] - seg[6] * c[5]
                local rank = (cross > 0 and 1) or (cross == 0 and 2) or 3
                if not bestRank or rank < bestRank then best, bestRank = c, rank end
            end
        end
        return best
    end
    for _, first in ipairs(segs) do
        if not used[first] then
            local chain, seg = {}, first
            repeat
                used[seg] = true
                chain[#chain + 1] = seg
                seg = Next(seg, first)
            until not seg or seg == first


            local lp = { n = 0, x = {}, y = {}, dx = {}, dy = {}, convex = {} }
            local m = #chain
            for k = 1, m do
                local prev, s = chain[(k == 1) and m or k - 1], chain[k]
                if prev[5] ~= s[5] or prev[6] ~= s[6] then
                    local n = lp.n + 1
                    lp.n = n
                    lp.x[n], lp.y[n] = xs[s[1]], ys[s[2]]
                    lp.dx[n], lp.dy[n] = s[5], s[6]
                    lp.convex[n] = (prev[5] * s[6] - prev[6] * s[5]) > 0
                end
            end
            if lp.n >= 4 then loops[#loops + 1] = lp end
        end
    end
    return loops
end
DF.OutlineLoops = OutlineLoops






local function GlowOutlinePieces(rects, spread)
    local cells, xs, ys, nx, ny = OutlineGrid(rects, spread * 2)
    if not cells then return {} end

    local function C(i, j) return i >= 1 and i <= nx and j >= 1 and j <= ny and cells[i][j] == true end

    local s = spread




    local function EdgeRun(i, j, right, down, horizontal)
        local len = 0
        if horizontal then
            local jq, jo = down and j or j - 1, down and j - 1 or j
            local c, step = right and i or i - 1, right and 1 or -1
            while len < s and C(c, jo) and not C(c, jq) do
                len = len + xs[c + 1] - xs[c]; c = c + step
            end
        else
            local iq, io = right and i or i - 1, right and i - 1 or i
            local r, step = down and j or j - 1, down and 1 or -1
            while len < s and C(io, r) and not C(iq, r) do
                len = len + ys[r + 1] - ys[r]; r = r + step
            end
        end
        return (len < s) and len or s
    end





    local pieces, inner = {}, {}
    for i = 1, nx + 1 do
        for j = 1, ny + 1 do
            local TL, TR, BL, BR = C(i - 1, j - 1), C(i, j - 1), C(i - 1, j), C(i, j)
            local vx, vy = xs[i], ys[j]

            local quads = {
                { "TL", TL, TR, BL, BR, false, false },
                { "TR", TR, TL, BR, BL, true,  false },
                { "BL", BL, BR, TL, TR, false, true },
                { "BR", BR, BL, TR, TL, true,  true },
            }
            for _, q in ipairs(quads) do
                if not q[2] then
                    local right, down = q[6], q[7]
                    if q[3] and q[4] then
                        local w = EdgeRun(i, j, right, down, true)
                        local h = EdgeRun(i, j, right, down, false)
                        if w > 0 and h > 0 then

                            local u0, v0 = 1 - w / s, 1 - h / s
                            local l, r = u0, 1
                            if right then l, r = 1, u0 end
                            local t, b = v0, 1
                            if down then t, b = 1, v0 end
                            pieces[#pieces + 1] = { "IN_" .. q[1], right and vx or vx - w, down and vy or vy - h, w, h, { l, r, t, b } }
                            inner[vx .. "," .. vy .. q[1]] = { w, h }



                            if h < s then
                                local c = GLOW_COORDS[down and "BOTTOM" or "TOP"]
                                local f = h / s
                                local bt, bb
                                if down then bt, bb = c[3] + (c[4] - c[3]) * f, c[4]
                                else bt, bb = c[3], c[4] - (c[4] - c[3]) * f end
                                pieces[#pieces + 1] = { down and "BOTTOM" or "TOP", right and vx or vx - w,
                                    down and (vy + h) or (vy - s), w, s - h, { c[1], c[2], bt, bb }, true }
                            end
                            if w < s then
                                local c = GLOW_COORDS[right and "RIGHT" or "LEFT"]
                                local f = w / s
                                local bl, br
                                if right then bl, br = c[1] + (c[2] - c[1]) * f, c[2]
                                else bl, br = c[1], c[2] - (c[2] - c[1]) * f end
                                pieces[#pieces + 1] = { right and "RIGHT" or "LEFT", right and (vx + w) or (vx - s),
                                    down and vy or vy - h, s - w, h, { bl, br, c[3], c[4] }, true }
                            end
                        end
                    elseif not q[3] and not q[4] and q[5] then
                        pieces[#pieces + 1] = { "OUT_" .. q[1], right and vx or vx - s, down and vy or vy - s, s, s }
                    end
                end
            end
        end
    end

    local function Trim(x, y, quad, horizontal)
        local c = inner[x .. "," .. y .. quad]
        if not c then return 0 end
        return horizontal and c[1] or c[2]
    end


    for j = 1, ny + 1 do
        local i = 1
        while i <= nx do
            local above, below = C(i, j - 1), C(i, j)
            if above ~= below then
                local side = below and "TOP" or "BOTTOM"
                local s0 = i
                while i + 1 <= nx and C(i + 1, j - 1) == above and C(i + 1, j) == below do i = i + 1 end
                local x1, x2, y = xs[s0], xs[i + 1], ys[j]
                local qa, qb = "TR", "TL"
                if side == "BOTTOM" then qa, qb = "BR", "BL" end
                x1, x2 = x1 + Trim(x1, y, qa, true), x2 - Trim(x2, y, qb, true)
                if x2 > x1 then
                    pieces[#pieces + 1] = { side, x1, (side == "TOP") and (y - s) or y, x2 - x1, s }
                end
            end
            i = i + 1
        end
    end

    for i = 1, nx + 1 do
        local j = 1
        while j <= ny do
            local left, right = C(i - 1, j), C(i, j)
            if left ~= right then
                local side = right and "LEFT" or "RIGHT"
                local s0 = j
                while j + 1 <= ny and C(i - 1, j + 1) == left and C(i, j + 1) == right do j = j + 1 end
                local y1, y2, x = ys[s0], ys[j + 1], xs[i]
                local qa, qb = "BL", "TL"
                if side == "RIGHT" then qa, qb = "BR", "TR" end
                y1, y2 = y1 + Trim(x, y1, qa, false), y2 - Trim(x, y2, qb, false)
                if y2 > y1 then
                    pieces[#pieces + 1] = { side, (side == "LEFT") and (x - s) or x, y1, s, y2 - y1 }
                end
            end
            j = j + 1
        end
    end
    return pieces
end
DF.GlowOutlinePieces = GlowOutlinePieces



local function ApplyOutlinePieces(glow, host, pieces)
    glow:ClearAllPoints()
    glow:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
    glow:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, 0)
    for _, t in ipairs(glow.pieces) do t:Hide() end
    local pool = glow.outlinePool
    if not pool then pool = {}; glow.outlinePool = pool end
    for n, p in ipairs(pieces) do
        local t = pool[n]
        if not t then
            t = glow:CreateTexture(nil, "ARTWORK")
            t:SetVertexColor(1, 0.82, 0, 1)
            t:SetBlendMode("ADD")
            pool[n] = t
        end
        local kind = p[1]
        t:SetTexture(kind:sub(1, 3) == "IN_" and OUTER_GLOW_INNER_FILE or OUTER_GLOW_FILE)
        local c = p[6] or GLOW_COORDS[kind]
        t:SetTexCoord(c[1], c[2], c[3], c[4])
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", glow, "TOPLEFT", p[2], -p[3])
        t:SetSize(p[4], p[5])
        t:Show()
    end
    for n = #pieces + 1, #pool do pool[n]:Hide() end
    glow.outlineCount = #pieces
end

local function RestedIndicator_OnUpdate(self, elapsed)
    self.animTime = self.animTime + elapsed
    local cycle = self.animTime % self.cycleDuration
    local progress = cycle / self.cycleDuration


    for i, z in ipairs(self.zTexts) do
        local zDelay = (i - 1) * 0.15
        local zProgress = (progress - zDelay) % 1

        local alpha, scale
        if zProgress < 0.4 then
            local t = zProgress / 0.4
            alpha = t
            scale = 0.5 + (t * 0.5)
        elseif zProgress < 0.7 then
            alpha = 1
            scale = 1
        else
            local t = (zProgress - 0.7) / 0.3
            alpha = 1 - t
            scale = 1
        end

        z:SetAlpha(alpha)
        DF:SafeSetFont(z, nil, z.baseSize * scale, "OUTLINE")
    end

    local glow = self.glow
    if glow and glow:IsShown() then
        local g = self.glowStyle
        glow:SetAlpha(g.mid + math.sin(self.animTime * 3) * g.amp)
    end
end

local function RestedIndicator_ApplyStatic(self)
    for _, z in ipairs(self.zTexts) do
        z:SetAlpha(1)
        DF:SafeSetFont(z, nil, z.baseSize, "OUTLINE")
    end
    if self.glow then self.glow:SetAlpha(self.glowStyle.mid) end
end

local function RestedIndicator_OnShow(self)
    self.animTime = 0
    for _, z in ipairs(self.zTexts) do
        z:Show()
    end
end

local function RestedIndicator_OnHide(self)
    for _, z in ipairs(self.zTexts) do
        z:Hide()
    end
end


local function RestedIndicator_SetAnimated(self, animated)
    animated = animated ~= false
    self.animated = animated
    if animated then
        self:SetScript("OnUpdate", RestedIndicator_OnUpdate)
    else
        self:SetScript("OnUpdate", nil)
        RestedIndicator_ApplyStatic(self)
    end
end



local function RestedIndicator_SetZScale(self, scale)
    scale = scale or 1
    self.zScale = scale
    for i, z in ipairs(self.zTexts) do
        z.baseSize = RESTED_Z.sizes[i] * scale
        z:ClearAllPoints()
        z:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", RESTED_Z.offsetsX[i] * scale, RESTED_Z.offsetsY[i] * scale)
        DF:SafeSetFont(z, nil, z.baseSize, "OUTLINE")
    end
    self:SetSize(RESTED_Z.width * scale, RESTED_Z.height * scale)
    if not self.animated then RestedIndicator_ApplyStatic(self) end
end



local function RestedIndicator_SetGlowExtents(self, left, right, top, bottom)
    local glow, host = self.glow, self.glowHost
    if not (glow and host) then return end
    local o = self.glowStyle.outset
    glow:ClearAllPoints()
    glow:SetPoint("TOPLEFT", host, "TOPLEFT", -(o + (left or 0)), o + (top or 0))
    glow:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", o + (right or 0), -(o + (bottom or 0)))
    if glow.circlePool then DF:HideCircleBands(glow.circlePool) end

    if glow.outlinePool then
        for _, t in ipairs(glow.outlinePool) do t:Hide() end
        for _, t in ipairs(glow.pieces) do t:Show() end
        glow.outlineCount = nil
    end
end

















local CIRCLE_DISC = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local CIRCLE_FILL = "Interface\\Buttons\\WHITE8X8"

function DF:PaintCircleBands(owner, pool, cx, cy, bands, hole, opts)
    local layer = (opts and opts.layer) or "OVERLAY"
    local n = 0
    for _, bnd in ipairs(bands or {}) do
        local outer, inner = bnd[1], bnd[2]
        if outer and outer > 0 then
            n = n + 1
            local e = pool[n]
            if not e then
                e = { tex = owner:CreateTexture(nil, layer, nil, opts and opts.sublevel or nil) }
                e.tex:SetTexture(CIRCLE_FILL)
                e.outer = owner:CreateMaskTexture()
                e.outer:SetTexture(CIRCLE_DISC, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                e.tex:AddMaskTexture(e.outer)
                e.inner = owner:CreateMaskTexture()
                pool[n] = e
            end
            local t = e.tex
            t:ClearAllPoints()
            t:SetPoint("CENTER", owner, "TOPLEFT", cx, -cy)
            t:SetSize(outer, outer)
            e.outer:ClearAllPoints()
            e.outer:SetPoint("CENTER", t, "CENTER", 0, 0)
            e.outer:SetSize(outer, outer)
            local cut = hole and inner and inner > 0
            if cut then
                if e.holePath ~= hole then
                    e.inner:SetTexture(hole, "CLAMPTOWHITE", "CLAMPTOWHITE")
                    e.holePath = hole
                end
                if not e.holeOn then
                    t:AddMaskTexture(e.inner)
                    e.holeOn = true
                end
                e.inner:ClearAllPoints()
                e.inner:SetPoint("CENTER", t, "CENTER", 0, 0)
                e.inner:SetSize(inner, inner)
            elseif e.holeOn then
                t:RemoveMaskTexture(e.inner)
                e.holeOn = false
            end
            t:SetVertexColor(bnd[3] or 1, bnd[4] or 1, bnd[5] or 1, bnd[6] or 1)
            if opts and opts.blend then t:SetBlendMode(opts.blend) end
            t:Show()
        end
    end
    for i = n + 1, #pool do pool[i].tex:Hide() end
    return n
end

function DF:HideCircleBands(pool)
    if not pool then return end
    for i = 1, #pool do pool[i].tex:Hide() end
end




local GLOW_CIRCLE_STEPS = 5
local function ApplyGlowCircle(self, spec)
    local glow, host = self.glow, self.glowHost
    local c = spec.circle
    local o = self.glowStyle.outset
    if self.glowStyleName ~= "OUTER" then

        local d = c.d + 2 * o
        glow:ClearAllPoints()
        glow:SetPoint("CENTER", host, "TOPLEFT", c.x, -c.y)
        glow:SetSize(d, d)
        return
    end
    glow:ClearAllPoints()
    glow:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
    glow:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, 0)
    for _, t in ipairs(glow.pieces) do t:Hide() end
    if glow.outlinePool then
        for _, t in ipairs(glow.outlinePool) do t:Hide() end
    end
    glow.outlineCount = nil
    local spread = glow.spread or OUTER_GLOW_SPREAD
    local base = c.d + 2 * o
    local step = spread / GLOW_CIRCLE_STEPS
    local bands = {}
    for j = 1, GLOW_CIRCLE_STEPS do
        local inner = base + 2 * step * (j - 1)
        bands[j] = { inner + 2 * step, inner, 1, 0.82, 0, 1 - (j - 0.5) / GLOW_CIRCLE_STEPS }
    end
    glow.circlePool = glow.circlePool or {}
    DF:PaintCircleBands(glow, glow.circlePool, c.x, c.y, bands, spec.hole, { layer = "ARTWORK", blend = "ADD" })
end






local function RestedIndicator_SetGlowRects(self, rects)
    local glow, host = self.glow, self.glowHost
    if not (glow and host) then return end

    if type(rects) == "table" and type(rects.circle) == "table" then
        return ApplyGlowCircle(self, rects)
    end
    if glow.circlePool then DF:HideCircleBands(glow.circlePool) end
    if not rects or #rects == 0 then return self:SetGlowExtents(0, 0, 0, 0) end
    local o = self.glowStyle.outset
    if self.glowStyleName ~= "OUTER" then
        local l, t, r, b
        for _, rc in ipairs(rects) do
            l = (l and l < rc[1]) and l or rc[1]
            t = (t and t < rc[2]) and t or rc[2]
            r = (r and r > rc[3]) and r or rc[3]
            b = (b and b > rc[4]) and b or rc[4]
        end
        glow:ClearAllPoints()
        glow:SetPoint("TOPLEFT", host, "TOPLEFT", l - o, -(t - o))
        glow:SetSize(r - l + 2 * o, b - t + 2 * o)
        return
    end
    local grown = {}
    for n, rc in ipairs(rects) do grown[n] = { rc[1] - o, rc[2] - o, rc[3] + o, rc[4] + o } end
    ApplyOutlinePieces(glow, host, GlowOutlinePieces(grown, glow.spread))
end



DF._RestedSetGlowRects = RestedIndicator_SetGlowRects






function DF:CreateRestedIndicator(parent, glowHost, opts)
    local ind = CreateFrame("Frame", nil, parent)
    ind:SetSize(RESTED_Z.width, RESTED_Z.height)
    ind:SetFrameLevel(parent:GetFrameLevel() + 5)
    ind:Hide()

    ind.zTexts = {}
    for i = 1, 3 do
        local z = ind:CreateFontString(nil, "OVERLAY")
        DF:SafeSetFont(z, nil, RESTED_Z.sizes[i], "OUTLINE")
        z:SetText("Z")
        z:SetTextColor(1, 0.82, 0, 1)
        z:SetPoint("BOTTOMLEFT", ind, "BOTTOMLEFT", RESTED_Z.offsetsX[i], RESTED_Z.offsetsY[i])
        z:SetAlpha(0)
        z.baseSize = RESTED_Z.sizes[i]
        ind.zTexts[i] = z
    end

    local styleName = (opts and opts.glowStyle == "OUTER") and "OUTER" or "FILL"
    ind.glowStyleName = styleName
    ind.glowStyle = RESTED_GLOW[styleName]
    ind.SetGlowExtents = RestedIndicator_SetGlowExtents
    ind.SetGlowRects = RestedIndicator_SetGlowRects
    if glowHost then
        local glow
        if styleName == "OUTER" then
            glow = CreateOuterGlow(glowHost, (opts and opts.glowSpread) or OUTER_GLOW_SPREAD)
        else
            glow = glowHost:CreateTexture(nil, "BACKGROUND", nil, -8)
            glow:SetTexture("Interface\\Buttons\\WHITE8x8")
            glow:SetVertexColor(1, 0.82, 0, 0.3)
            glow:SetBlendMode("ADD")
            glow:Hide()
        end
        ind.glow = glow
        ind.glowHost = glowHost
        ind:SetGlowExtents(0, 0, 0, 0)
    end

    ind.animTime = 0
    ind.cycleDuration = RESTED_Z.cycle
    ind.zScale = 1
    ind.SetAnimated = RestedIndicator_SetAnimated
    ind.SetZScale = RestedIndicator_SetZScale
    ind:SetScript("OnShow", RestedIndicator_OnShow)
    ind:SetScript("OnHide", RestedIndicator_OnHide)
    ind:SetAnimated(true)
    return ind
end






DF.pendingUnitWatchFrames = DF.pendingUnitWatchFrames or {}

DF.pendingUnitUnwatchFrames = DF.pendingUnitUnwatchFrames or {}


local function UpdatePendingFrameVisibility()
    for frame in pairs(DF.pendingUnitWatchFrames) do
        if frame and frame.unit then
            if UnitExists(frame.unit) then
                frame:Show()
            else
                frame:Hide()
            end
        end
    end
end


function DF:SafeRegisterUnitWatch(frame)
    if not frame then return end
    

    DF.pendingUnitUnwatchFrames[frame] = nil
    
    if InCombatLockdown() then

        DF.pendingUnitWatchFrames[frame] = true
        

        if frame.unit then
            if UnitExists(frame.unit) then
                frame:Show()
            else
                frame:Hide()
            end
        end
        

        if not DF.combatRosterWatcher then
            DF.combatRosterWatcher = CreateFrame("Frame")
            DF.combatRosterWatcher:RegisterEvent("GROUP_ROSTER_UPDATE")
            DF.combatRosterWatcher:SetScript("OnEvent", function()
                if InCombatLockdown() and next(DF.pendingUnitWatchFrames) then
                    UpdatePendingFrameVisibility()
                end
            end)
        end
    else
        RegisterUnitWatch(frame)
    end
end


function DF:SafeUnregisterUnitWatch(frame)
    if not frame then return end
    

    DF.pendingUnitWatchFrames[frame] = nil
    
    if InCombatLockdown() then

        DF.pendingUnitUnwatchFrames[frame] = true

        frame:Hide()
    else
        UnregisterUnitWatch(frame)
        frame:Hide()
    end
end


function DF:ProcessPendingUnitWatch()
    if InCombatLockdown() then return end
    

    for frame in pairs(DF.pendingUnitUnwatchFrames) do
        if frame and frame.GetName then
            UnregisterUnitWatch(frame)
            frame:Hide()
        end
    end
    wipe(DF.pendingUnitUnwatchFrames)
    

    for frame in pairs(DF.pendingUnitWatchFrames) do
        if frame and frame.GetName then
            RegisterUnitWatch(frame)
        end
    end
    wipe(DF.pendingUnitWatchFrames)
end















local UNIT_EVENTS_TO_FILTER = {
    "UNIT_HEALTH",
    "UNIT_MAXHEALTH",
    "UNIT_NAME_UPDATE",
    "UNIT_AURA",
    "UNIT_ABSORB_AMOUNT_CHANGED",
    "UNIT_HEAL_ABSORB_AMOUNT_CHANGED",
    "UNIT_HEAL_PREDICTION",
    "UNIT_CONNECTION",
}



function DF:RegisterUnitEventsForFrame(frame, unit)
    if not frame or not unit then return end
    

    if frame.dfRegisteredUnit and frame.dfRegisteredUnit ~= unit then
        for _, event in ipairs(UNIT_EVENTS_TO_FILTER) do
            frame:UnregisterEvent(event)
        end
    end
    

    for _, event in ipairs(UNIT_EVENTS_TO_FILTER) do
        frame:RegisterUnitEvent(event, unit)
    end
    
    frame.dfRegisteredUnit = unit
end







function DF:UpdatePowerEventRegistration(frame)
    if not frame then return end
    
    local db = DF:GetFrameDB(frame)
    local shouldRegister = db and db.resourceBarEnabled
    

    if frame.dfPowerEventsRegistered == shouldRegister then return end
    
    if shouldRegister then


        local unit = frame.unit
        if unit then
            frame:RegisterUnitEvent("UNIT_POWER_UPDATE", unit)
            frame:RegisterUnitEvent("UNIT_MAXPOWER", unit)
            frame:RegisterUnitEvent("UNIT_DISPLAYPOWER", unit)
        else

            frame:RegisterEvent("UNIT_POWER_UPDATE")
            frame:RegisterEvent("UNIT_MAXPOWER")
            frame:RegisterEvent("UNIT_DISPLAYPOWER")
        end
        frame.dfPowerEventsRegistered = true
    else
        frame:UnregisterEvent("UNIT_POWER_UPDATE")
        frame:UnregisterEvent("UNIT_MAXPOWER")
        frame:UnregisterEvent("UNIT_DISPLAYPOWER")
        frame.dfPowerEventsRegistered = false
    end
end



function DF:UpdateAllPowerEventRegistration()

    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(function(frame)

            if frame and not frame.dfIsHeaderChild and frame.RegisterEvent then
                DF:UpdatePowerEventRegistration(frame)
            end
        end)
    end
    

    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(function(frame)
            if frame and not frame.dfIsHeaderChild and frame.RegisterEvent then
                DF:UpdatePowerEventRegistration(frame)
            end
        end)
    end
end












function DF:CreateFrameElements(frame, isRaid)
    if not frame then return end
    if frame.dfElementsCreated then return end
    

    if isRaid == nil then
        isRaid = frame.isRaidFrame
    end
    
    local db = isRaid and DF:GetRaidDB() or DF:GetDB()
    

    frame.isRaidFrame = isRaid
    



    frame.background = frame:CreateTexture(nil, "BACKGROUND")
    frame.background:SetAllPoints()
    frame.background:SetColorTexture(0, 0, 0, 0.8)
    



    frame.missingHealthBar = CreateFrame("StatusBar", nil, frame)

    DF:SafeSetStatusBarTexture(frame.missingHealthBar, db.healthTexture or DF.STOCK_BAR_TEXTURE)
    frame.missingHealthBar:SetMinMaxValues(0, 1)
    frame.missingHealthBar:SetValue(0)
    frame.missingHealthBar:SetReverseFill(true)

    frame.missingHealthBar:SetFrameLevel(frame:GetFrameLevel() + 3)
    local missingColor = db.missingHealthColor or {r = 0.5, g = 0, b = 0, a = 0.8}
    frame.missingHealthBar:SetStatusBarColor(missingColor.r, missingColor.g, missingColor.b, missingColor.a or 0.8)
    frame.missingHealthBar:Hide()
    



    frame.healthBar = CreateFrame("StatusBar", nil, frame)

    DF:AnchorHealthBarsToPadding(frame, db)
    DF:SafeSetStatusBarTexture(frame.healthBar, db.healthTexture or DF.STOCK_BAR_TEXTURE)
    frame.healthBar:SetMinMaxValues(0, 1)
    frame.healthBar:SetValue(1)









    frame.healthBar:SetFrameLevel(frame:GetFrameLevel() + 3)




    frame.contentOverlay = CreateFrame("Frame", nil, frame)
    frame.contentOverlay:SetAllPoints()
    frame.contentOverlay:SetFrameLevel(frame:GetFrameLevel() + 25)
    frame.contentOverlay:EnableMouse(false)
    



    frame.nameText = frame.contentOverlay:CreateFontString(nil, "OVERLAY")
    local nameOutline = db.nameTextOutline or "OUTLINE"
    if nameOutline == "NONE" then nameOutline = "" end
    DF:SafeSetFont(frame.nameText, db.nameFont or "Fonts\\FRIZQT__.TTF", db.nameFontSize or 11, nameOutline)
    local nameAnchor = db.nameTextAnchor or "TOP"
    frame.nameText:SetPoint(nameAnchor, frame, nameAnchor, db.nameTextX or 0, db.nameTextY or -2)
    frame.nameText:SetTextColor(1, 1, 1, 1)
    frame.nameText:SetDrawLayer("OVERLAY", 7)
    



    frame.healthText = frame.contentOverlay:CreateFontString(nil, "OVERLAY")
    local healthOutline = db.healthTextOutline or "OUTLINE"
    if healthOutline == "NONE" then healthOutline = "" end
    DF:SafeSetFont(frame.healthText, db.healthFont or "Fonts\\FRIZQT__.TTF", db.healthFontSize or 10, healthOutline)
    local healthAnchor = db.healthTextAnchor or "CENTER"
    frame.healthText:SetPoint(healthAnchor, frame, healthAnchor, db.healthTextX or 0, db.healthTextY or 0)
    frame.healthText:SetTextColor(1, 1, 1, 1)
    frame.healthText:SetDrawLayer("OVERLAY", 7)
    



    frame.statusText = frame.contentOverlay:CreateFontString(nil, "OVERLAY")
    local statusOutline = db.statusTextOutline or "OUTLINE"
    if statusOutline == "NONE" then statusOutline = "" end
    DF:SafeSetFont(frame.statusText, db.statusTextFont or "Fonts\\FRIZQT__.TTF", db.statusTextFontSize or 10, statusOutline)
    local statusAnchor = db.statusTextAnchor or "CENTER"
    frame.statusText:SetPoint(statusAnchor, frame, statusAnchor, db.statusTextX or 0, db.statusTextY or 0)
    local statusColor = db.statusTextColor or {r = 1, g = 1, b = 1}
    frame.statusText:SetTextColor(statusColor.r, statusColor.g, statusColor.b, 1)
    frame.statusText:SetDrawLayer("OVERLAY", 7)
    frame.statusText:Hide()
    



    DF:CreateFrameElementsExtended(frame, db)
    

    frame.dfElementsCreated = true
end



function DF:CreateFrameElementsExtended(frame, db)
    if not frame or not db then return end
    



    DF:CreateFrameBorder(frame, db)
    



    frame.roleIcon = CreateFrame("Frame", nil, frame.contentOverlay)
    frame.roleIcon:SetSize(18, 18)
    frame.roleIcon:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -2)
    frame.roleIcon:SetFrameLevel(frame.contentOverlay:GetFrameLevel() + 5)
    frame.roleIcon:Hide()
    
    frame.roleIcon.texture = frame.roleIcon:CreateTexture(nil, "OVERLAY")
    frame.roleIcon.texture:SetAllPoints()
    frame.roleIcon.texture:SetDrawLayer("OVERLAY", 7)
    



    frame.leaderIcon = CreateFrame("Frame", nil, frame.contentOverlay)
    frame.leaderIcon:SetSize(12, 12)
    frame.leaderIcon:SetPoint("TOPLEFT", frame, "TOPLEFT", -2, 2)
    frame.leaderIcon:SetFrameLevel(frame.contentOverlay:GetFrameLevel() + 5)
    frame.leaderIcon:Hide()
    
    frame.leaderIcon.texture = frame.leaderIcon:CreateTexture(nil, "OVERLAY")
    frame.leaderIcon.texture:SetAllPoints()
    DF:SetUpgradedStatusIcon(frame.leaderIcon.texture, "Interface\\GroupFrame\\UI-Group-LeaderIcon")
    frame.leaderIcon.texture:SetDrawLayer("OVERLAY", 7)
    



    frame.raidTargetIcon = CreateFrame("Frame", nil, frame.contentOverlay)
    frame.raidTargetIcon:SetSize(16, 16)
    frame.raidTargetIcon:SetPoint("TOP", frame, "TOP", 0, 2)
    frame.raidTargetIcon:SetFrameLevel(frame.contentOverlay:GetFrameLevel() + 5)
    frame.raidTargetIcon:Hide()
    
    frame.raidTargetIcon.texture = frame.raidTargetIcon:CreateTexture(nil, "OVERLAY")
    frame.raidTargetIcon.texture:SetAllPoints()
    frame.raidTargetIcon.texture:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    frame.raidTargetIcon.texture:SetDrawLayer("OVERLAY", 6)
    



    frame.readyCheckIcon = CreateFrame("Frame", nil, frame.contentOverlay)
    frame.readyCheckIcon:SetSize(16, 16)
    frame.readyCheckIcon:SetPoint("CENTER", frame, "CENTER", 0, 0)
    frame.readyCheckIcon:SetFrameLevel(frame.contentOverlay:GetFrameLevel() + 5)
    frame.readyCheckIcon:Hide()
    
    frame.readyCheckIcon.texture = frame.readyCheckIcon:CreateTexture(nil, "OVERLAY")
    frame.readyCheckIcon.texture:SetAllPoints()
    frame.readyCheckIcon.texture:SetDrawLayer("OVERLAY", 7)




    if DF.CreatePingIcon then DF:CreatePingIcon(frame) end
    



    DF:CreateStatusIcons(frame)
    





    frame.restedIndicator = DF:CreateRestedIndicator(frame.contentOverlay, frame, { glowStyle = "OUTER" })
    frame.restedIndicator:SetPoint("BOTTOMLEFT", frame, "TOPRIGHT", -18, -14)
    frame.restedGlow = frame.restedIndicator.glow
    
    



    frame.dfPowerBar = CreateFrame("StatusBar", nil, frame)
    frame.dfPowerBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
    frame.dfPowerBar:SetMinMaxValues(0, 1)
    frame.dfPowerBar:SetValue(1)
    frame.dfPowerBar:SetAlpha(1)










    local powerDB = DF.GetFrameDB and DF:GetFrameDB(frame)
    frame.dfPowerBar:SetFrameLevel(frame:GetFrameLevel()
        + DF:ResolveResourceBarLevelOffset(frame, powerDB))
    frame.dfPowerBar:Hide()
    
    local powerBg = frame.dfPowerBar:CreateTexture(nil, "BACKGROUND")
    powerBg:SetAllPoints()
    powerBg:SetColorTexture(0, 0, 0, 0.8)
    frame.dfPowerBar.bg = powerBg
    




    frame.dfPowerBar.border = DF.Border:New(frame.dfPowerBar)
    








    frame.dfAbsorbBar = CreateFrame("StatusBar", nil, frame.healthBar)
    frame.dfAbsorbBar:SetStatusBarTexture("Interface\\RaidFrame\\Shield-Fill")
    frame.dfAbsorbBar:SetMinMaxValues(0, 1)
    frame.dfAbsorbBar:SetValue(0)






    frame.dfAbsorbBar:SetFrameLevel(frame.healthBar:GetFrameLevel() + 4)
    frame.dfAbsorbBar:Hide()

    local absorbBg = frame.dfAbsorbBar:CreateTexture(nil, "BACKGROUND")
    absorbBg:SetAllPoints()
    absorbBg:SetColorTexture(0, 0, 0, 0)
    frame.dfAbsorbBar.bg = absorbBg

    local absorbBorder = CreateFrame("Frame", nil, frame.dfAbsorbBar, "BackdropTemplate")
    absorbBorder:SetPoint("TOPLEFT", -1, 1)
    absorbBorder:SetPoint("BOTTOMRIGHT", 1, -1)
    absorbBorder:SetBackdrop({
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    absorbBorder:SetBackdropBorderColor(0, 0, 0, 1)
    absorbBorder:Hide()
    frame.dfAbsorbBar.border = absorbBorder




    frame.dfHealAbsorbBar = CreateFrame("StatusBar", nil, frame.healthBar)
    frame.dfHealAbsorbBar:SetStatusBarTexture("Interface\\RaidFrame\\Shield-Fill")
    frame.dfHealAbsorbBar:SetMinMaxValues(0, 1)
    frame.dfHealAbsorbBar:SetValue(0)
    frame.dfHealAbsorbBar:SetFrameLevel(frame.healthBar:GetFrameLevel() + 5)
    frame.dfHealAbsorbBar:Hide()

    local healAbsorbBg = frame.dfHealAbsorbBar:CreateTexture(nil, "BACKGROUND")
    healAbsorbBg:SetAllPoints()
    healAbsorbBg:SetColorTexture(0, 0, 0, 0)
    frame.dfHealAbsorbBar.bg = healAbsorbBg

    local healAbsorbBorder = CreateFrame("Frame", nil, frame.dfHealAbsorbBar, "BackdropTemplate")
    healAbsorbBorder:SetPoint("TOPLEFT", -1, 1)
    healAbsorbBorder:SetPoint("BOTTOMRIGHT", 1, -1)
    healAbsorbBorder:SetBackdrop({
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    healAbsorbBorder:SetBackdropBorderColor(0, 0, 0, 1)
    healAbsorbBorder:Hide()
    frame.dfHealAbsorbBar.border = healAbsorbBorder




    if DF.CreateReducedMaxHealthBar then
        DF:CreateReducedMaxHealthBar(frame, db)
    end




end

function DF:CreateUnitFrame(unit, index, isRaid)
    local db = isRaid and DF:GetRaidDB() or DF:GetDB()
    local parent = isRaid and DF.raidContainer or DF.container
    

    local frameName
    if isRaid then
        frameName = "DandersRaidFrame" .. index
    else
        frameName = "DandersFrames_" .. (unit == "player" and "Player" or "Party" .. index)
    end
    
    local frame = CreateFrame("Button", frameName, parent, "SecureUnitButtonTemplate,SecureHandlerEnterLeaveTemplate")
    frame:SetSize(db.frameWidth or 120, db.frameHeight or 50)
    frame.unit = unit
    frame.index = index
    frame.isRaidFrame = isRaid
    frame.dfIsDandersFrame = true
    

    frame:SetAttribute("unit", unit)

    

    if isRaid then
        DF:SafeRegisterUnitWatch(frame)
    end
    

    frame:RegisterForClicks("AnyUp")
    



    frame.background = frame:CreateTexture(nil, "BACKGROUND")
    frame.background:SetAllPoints()
    frame.background:SetColorTexture(0, 0, 0, 0.8)
    



    frame.missingHealthBar = CreateFrame("StatusBar", nil, frame)

    DF:SafeSetStatusBarTexture(frame.missingHealthBar, db.healthTexture or DF.STOCK_BAR_TEXTURE)
    frame.missingHealthBar:SetMinMaxValues(0, 1)
    frame.missingHealthBar:SetValue(0)
    frame.missingHealthBar:SetReverseFill(true)

    frame.missingHealthBar:SetFrameLevel(frame:GetFrameLevel() + 3)
    local missingColor = db.missingHealthColor or {r = 0.5, g = 0, b = 0, a = 0.8}
    frame.missingHealthBar:SetStatusBarColor(missingColor.r, missingColor.g, missingColor.b, missingColor.a or 0.8)

    frame.missingHealthBar:Hide()
    



    frame.healthBar = CreateFrame("StatusBar", nil, frame)

    DF:AnchorHealthBarsToPadding(frame, db)
    DF:SafeSetStatusBarTexture(frame.healthBar, db.healthTexture or DF.STOCK_BAR_TEXTURE)
    frame.healthBar:SetMinMaxValues(0, 1)
    frame.healthBar:SetValue(1)









    frame.healthBar:SetFrameLevel(frame:GetFrameLevel() + 3)




    frame.contentOverlay = CreateFrame("Frame", nil, frame)
    frame.contentOverlay:SetAllPoints()
    frame.contentOverlay:SetFrameLevel(frame:GetFrameLevel() + 25)
    frame.contentOverlay:EnableMouse(false)
    



    frame.nameText = frame.contentOverlay:CreateFontString(nil, "OVERLAY")
    local nameOutline = db.nameTextOutline or "OUTLINE"
    if nameOutline == "NONE" then nameOutline = "" end
    DF:SafeSetFont(frame.nameText, db.nameFont or "Fonts\\FRIZQT__.TTF", db.nameFontSize or 11, nameOutline)
    local nameAnchor = db.nameTextAnchor or "TOP"
    frame.nameText:SetPoint(nameAnchor, frame, nameAnchor, db.nameTextX or 0, db.nameTextY or -2)
    frame.nameText:SetTextColor(1, 1, 1, 1)
    frame.nameText:SetDrawLayer("OVERLAY", 7)
    



    frame.healthText = frame.contentOverlay:CreateFontString(nil, "OVERLAY")
    local healthOutline = db.healthTextOutline or "OUTLINE"
    if healthOutline == "NONE" then healthOutline = "" end
    DF:SafeSetFont(frame.healthText, db.healthFont or "Fonts\\FRIZQT__.TTF", db.healthFontSize or 10, healthOutline)
    local healthAnchor = db.healthTextAnchor or "CENTER"
    frame.healthText:SetPoint(healthAnchor, frame, healthAnchor, db.healthTextX or 0, db.healthTextY or 0)
    frame.healthText:SetTextColor(1, 1, 1, 1)
    frame.healthText:SetDrawLayer("OVERLAY", 7)
    



    frame.statusText = frame.contentOverlay:CreateFontString(nil, "OVERLAY")
    local statusOutline = db.statusTextOutline or "OUTLINE"
    if statusOutline == "NONE" then statusOutline = "" end
    DF:SafeSetFont(frame.statusText, db.statusTextFont or "Fonts\\FRIZQT__.TTF", db.statusTextFontSize or 10, statusOutline)
    local statusAnchor = db.statusTextAnchor or "CENTER"
    frame.statusText:SetPoint(statusAnchor, frame, statusAnchor, db.statusTextX or 0, db.statusTextY or 0)
    local statusColor = db.statusTextColor or {r = 1, g = 1, b = 1}
    frame.statusText:SetTextColor(statusColor.r, statusColor.g, statusColor.b, 1)
    frame.statusText:SetDrawLayer("OVERLAY", 7)
    frame.statusText:Hide()
    



    DF:CreateFrameBorder(frame, db)
    



    frame.roleIcon = CreateFrame("Frame", nil, frame.contentOverlay)
    frame.roleIcon:SetSize(18, 18)
    frame.roleIcon:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -2)
    frame.roleIcon:SetFrameLevel(frame.contentOverlay:GetFrameLevel() + 5)
    frame.roleIcon:Hide()
    
    frame.roleIcon.texture = frame.roleIcon:CreateTexture(nil, "OVERLAY")
    frame.roleIcon.texture:SetAllPoints()
    frame.roleIcon.texture:SetDrawLayer("OVERLAY", 7)
    



    frame.leaderIcon = CreateFrame("Frame", nil, frame.contentOverlay)
    frame.leaderIcon:SetSize(12, 12)
    frame.leaderIcon:SetPoint("TOPLEFT", frame, "TOPLEFT", -2, 2)
    frame.leaderIcon:SetFrameLevel(frame.contentOverlay:GetFrameLevel() + 5)
    frame.leaderIcon:Hide()
    
    frame.leaderIcon.texture = frame.leaderIcon:CreateTexture(nil, "OVERLAY")
    frame.leaderIcon.texture:SetAllPoints()
    DF:SetUpgradedStatusIcon(frame.leaderIcon.texture, "Interface\\GroupFrame\\UI-Group-LeaderIcon")
    frame.leaderIcon.texture:SetDrawLayer("OVERLAY", 7)
    



    frame.raidTargetIcon = CreateFrame("Frame", nil, frame.contentOverlay)
    frame.raidTargetIcon:SetSize(16, 16)
    frame.raidTargetIcon:SetPoint("TOP", frame, "TOP", 0, 2)
    frame.raidTargetIcon:SetFrameLevel(frame.contentOverlay:GetFrameLevel() + 5)
    frame.raidTargetIcon:Hide()
    
    frame.raidTargetIcon.texture = frame.raidTargetIcon:CreateTexture(nil, "OVERLAY")
    frame.raidTargetIcon.texture:SetAllPoints()
    frame.raidTargetIcon.texture:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    frame.raidTargetIcon.texture:SetDrawLayer("OVERLAY", 6)
    



    frame.readyCheckIcon = CreateFrame("Frame", nil, frame.contentOverlay)
    frame.readyCheckIcon:SetSize(16, 16)
    frame.readyCheckIcon:SetPoint("CENTER", frame, "CENTER", 0, 0)
    frame.readyCheckIcon:SetFrameLevel(frame.contentOverlay:GetFrameLevel() + 5)
    frame.readyCheckIcon:Hide()
    
    frame.readyCheckIcon.texture = frame.readyCheckIcon:CreateTexture(nil, "OVERLAY")
    frame.readyCheckIcon.texture:SetAllPoints()
    frame.readyCheckIcon.texture:SetDrawLayer("OVERLAY", 7)




    if DF.CreatePingIcon then DF:CreatePingIcon(frame) end
    



    DF:CreateStatusIcons(frame)
    





    frame.restedIndicator = DF:CreateRestedIndicator(frame.contentOverlay, frame, { glowStyle = "OUTER" })
    frame.restedIndicator:SetPoint("BOTTOMLEFT", frame, "TOPRIGHT", -18, -14)
    frame.restedGlow = frame.restedIndicator.glow
    
    



    frame.dfPowerBar = CreateFrame("StatusBar", nil, frame)
    frame.dfPowerBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
    frame.dfPowerBar:SetMinMaxValues(0, 1)
    frame.dfPowerBar:SetValue(1)
    frame.dfPowerBar:SetAlpha(1)










    local powerDB = DF.GetFrameDB and DF:GetFrameDB(frame)
    frame.dfPowerBar:SetFrameLevel(frame:GetFrameLevel()
        + DF:ResolveResourceBarLevelOffset(frame, powerDB))
    frame.dfPowerBar:Hide()
    
    local powerBg = frame.dfPowerBar:CreateTexture(nil, "BACKGROUND")
    powerBg:SetAllPoints()
    powerBg:SetColorTexture(0, 0, 0, 0.8)
    frame.dfPowerBar.bg = powerBg
    




    frame.dfPowerBar.border = DF.Border:New(frame.dfPowerBar)
    








    frame.dfAbsorbBar = CreateFrame("StatusBar", nil, frame.healthBar)
    frame.dfAbsorbBar:SetStatusBarTexture("Interface\\RaidFrame\\Shield-Fill")
    frame.dfAbsorbBar:SetMinMaxValues(0, 1)
    frame.dfAbsorbBar:SetValue(0)






    frame.dfAbsorbBar:SetFrameLevel(frame.healthBar:GetFrameLevel() + 4)
    frame.dfAbsorbBar:Hide()

    local absorbBg = frame.dfAbsorbBar:CreateTexture(nil, "BACKGROUND")
    absorbBg:SetAllPoints()
    absorbBg:SetColorTexture(0, 0, 0, 0)
    frame.dfAbsorbBar.bg = absorbBg


    local absorbBorder = CreateFrame("Frame", nil, frame.dfAbsorbBar, "BackdropTemplate")
    absorbBorder:SetPoint("TOPLEFT", -1, 1)
    absorbBorder:SetPoint("BOTTOMRIGHT", 1, -1)
    absorbBorder:SetBackdrop({
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    absorbBorder:SetBackdropBorderColor(0, 0, 0, 1)
    absorbBorder:Hide()
    frame.dfAbsorbBar.border = absorbBorder




    frame.dfHealAbsorbBar = CreateFrame("StatusBar", nil, frame.healthBar)
    frame.dfHealAbsorbBar:SetStatusBarTexture("Interface\\RaidFrame\\Shield-Fill")
    frame.dfHealAbsorbBar:SetMinMaxValues(0, 1)
    frame.dfHealAbsorbBar:SetValue(0)
    frame.dfHealAbsorbBar:SetFrameLevel(frame.healthBar:GetFrameLevel() + 5)
    frame.dfHealAbsorbBar:Hide()

    local healAbsorbBg = frame.dfHealAbsorbBar:CreateTexture(nil, "BACKGROUND")
    healAbsorbBg:SetAllPoints()
    healAbsorbBg:SetColorTexture(0, 0, 0, 0)
    frame.dfHealAbsorbBar.bg = healAbsorbBg


    local healAbsorbBorder = CreateFrame("Frame", nil, frame.dfHealAbsorbBar, "BackdropTemplate")
    healAbsorbBorder:SetPoint("TOPLEFT", -1, 1)
    healAbsorbBorder:SetPoint("BOTTOMRIGHT", 1, -1)
    healAbsorbBorder:SetBackdrop({
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    healAbsorbBorder:SetBackdropBorderColor(0, 0, 0, 1)
    healAbsorbBorder:Hide()
    frame.dfHealAbsorbBar.border = healAbsorbBorder




    if DF.CreateReducedMaxHealthBar then
        DF:CreateReducedMaxHealthBar(frame, db)
    end




    



    


    DF:RegisterUnitEventsForFrame(frame, unit)
    



    
    


    DF:UpdatePowerEventRegistration(frame)
    



    frame:SetScript("OnEvent", function(self, event, eventUnit)

        if not DF.initialized then return end
        

        if DF:MemTestDisabled("enableAllEvents") then return end
        


        if eventUnit and eventUnit ~= self.unit then return end
        

        if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
            if not DF:MemTestDisabled("enableHealthUpdates") then
                if DF.UpdateHealthFast then
                    DF:UpdateHealthFast(self)
                else
                    DF:UpdateUnitFrame(self, "UNIT_HEALTH")
                end
            end
        elseif event == "UNIT_NAME_UPDATE" then
            if not DF:MemTestDisabled("enableNameUpdates") then
                DF:UpdateName(self)
            end
        elseif event == "UNIT_AURA" then

            if DF.UpdateExternalDefIcon then
                DF:UpdateExternalDefIcon(self)
            end
        elseif event == "UNIT_POWER_UPDATE" or event == "UNIT_MAXPOWER" or event == "UNIT_DISPLAYPOWER" then
            if not DF:MemTestDisabled("enablePowerBar") then
                if DF.UpdatePower then
                    DF:UpdatePower(self)
                else
                    DF:UpdateUnitFrame(self, "UNIT_POWER")
                end
            end
        elseif event == "UNIT_ABSORB_AMOUNT_CHANGED" then

            if not DF:FrameInTestScope(self, "any") then
                DF:UpdateAbsorb(self)
            end
        elseif event == "UNIT_HEAL_ABSORB_AMOUNT_CHANGED" then

            if not DF:FrameInTestScope(self, "any") then
                DF:UpdateHealAbsorb(self)
            end
        elseif event == "UNIT_HEAL_PREDICTION" then

            if not DF:FrameInTestScope(self, "any") then
                DF:UpdateHealPrediction(self)
            end
        elseif event == "UNIT_CONNECTION" then
            if not DF:MemTestDisabled("enableConnectionStatus") then
                DF:UpdateUnitFrame(self)
            end
        elseif event == "READY_CHECK_CONFIRM" then
            if not DF:MemTestDisabled("enableStatusIcons") then
                DF:UpdateReadyCheckIcon(self)
            end
        elseif event == "INCOMING_SUMMON_CHANGED" or event == "INCOMING_RESURRECT_CHANGED" then
            if not DF:MemTestDisabled("enableStatusIcons") then
                DF:UpdateCenterStatusIcon(self)
            end
        end
    end)
    



    frame:SetScript("OnShow", function(self)
        if not DF.initialized then return end
        DF:UpdateUnitFrame(self)
    end)
    



    

    local function GetOppositeAnchor(anchor)
        local opposites = {
            TOPLEFT = "BOTTOMRIGHT",
            TOP = "BOTTOM",
            TOPRIGHT = "BOTTOMLEFT",
            LEFT = "RIGHT",
            CENTER = "CENTER",
            RIGHT = "LEFT",
            BOTTOMLEFT = "TOPRIGHT",
            BOTTOM = "TOP",
            BOTTOMRIGHT = "TOPLEFT",
        }
        return opposites[anchor] or "BOTTOMLEFT"
    end
    

    local function GetCursorAnchorType(anchorPos)


        if anchorPos == "LEFT" or anchorPos == "TOPLEFT" or anchorPos == "BOTTOMLEFT" then
            return "ANCHOR_CURSOR_RIGHT"
        elseif anchorPos == "RIGHT" or anchorPos == "TOPRIGHT" or anchorPos == "BOTTOMRIGHT" then
            return "ANCHOR_CURSOR_LEFT"
        elseif anchorPos == "TOP" then
            return "ANCHOR_CURSOR"
        elseif anchorPos == "BOTTOM" then
            return "ANCHOR_CURSOR"
        else
            return "ANCHOR_CURSOR"
        end
    end
    

    local function PositionFrameTooltip(anchorFrame)
        local db = DF:GetFrameDB(anchorFrame)
        local anchor = db.tooltipFrameAnchor or "DEFAULT"
        local anchorPos = db.tooltipFrameAnchorPos or "BOTTOMRIGHT"
        local offsetX = db.tooltipFrameX or 0
        local offsetY = db.tooltipFrameY or 0
        
        if anchor == "CURSOR" then

            local cursorAnchor = GetCursorAnchorType(anchorPos)
            GameTooltip:SetOwner(anchorFrame, cursorAnchor)
        elseif anchor == "FRAME" then
            GameTooltip:SetOwner(anchorFrame, "ANCHOR_NONE")
            GameTooltip:ClearAllPoints()
            local tooltipAnchor = GetOppositeAnchor(anchorPos)
            GameTooltip:SetPoint(tooltipAnchor, anchorFrame, anchorPos, offsetX, offsetY)
        else

            GameTooltip_SetDefaultAnchor(GameTooltip, anchorFrame)
        end
    end
    






    local function IsChildOfUnitFrame(focus, unitFrame)
        local parent = focus.GetParent and focus:GetParent()
        for _ = 1, 10 do
            if not parent then return false end
            if parent == unitFrame then return true end
            parent = parent.GetParent and parent:GetParent()
        end
        return false
    end






    local function GetCleanUnitForTooltip(frame)
        local guid = frame.unit and UnitGUID(frame.unit)
        if not guid or issecretvalue(guid) then return nil end

        if UnitGUID("player") == guid then return "player" end

        if IsInRaid() then
            for i = 1, GetNumGroupMembers() do
                local token = "raid" .. i
                if UnitGUID(token) == guid then return token end
            end
        else
            for i = 1, GetNumSubgroupMembers() do
                local token = "party" .. i
                if UnitGUID(token) == guid then return token end
            end
        end
        return nil
    end








    local function OnUnitFrameEnter(self)
        local db = DF:GetFrameDB(self)
        DF:NoteTooltipHover(self, OnUnitFrameEnter)


        self.dfIsHovered = true
        if DF.UpdateHighlights then
            DF:UpdateHighlights(self)
        end

        if DF.RefreshFrameFadeForHover then DF:RefreshFrameFadeForHover(self) end

        if DF.OnFrameHoverChanged then DF:OnFrameHoverChanged(self, self.dfIsHovered) end


        local focus = GetMouseFocus and GetMouseFocus() or GetMouseFoci and GetMouseFoci()[1]
        if focus and focus ~= self then

            if IsChildOfUnitFrame(focus, self) then
                return
            end
        end


        if not db.tooltipFrameEnabled then return end









        if not DF:TooltipAllowed(db, "Frame", "frame") then
            DF:HideOwnedTooltip(self, "frame")
            return
        end


        local inTestMode = DF:FrameInTestScope(self, self.isRaidFrame and "raid" or "party")

        if inTestMode then
            local testData = DF:GetTestDataForFrame(self, self.unit == "player" and 0 or tonumber(self.unit:match("%d+")))
            if testData then
                PositionFrameTooltip(self)
                GameTooltip:AddLine(testData.name, 1, 1, 1)
                GameTooltip:AddLine("Level 80 " .. (testData.class or "Unknown"), 0.8, 0.8, 0.8)
                GameTooltip:AddLine(testData.role or "DPS", 0.5, 0.5, 1)
                GameTooltip:AddLine(string.format("Health: %.0f%%", (testData.healthPercent or 1) * 100), 0, 1, 0)
                if testData.status then
                    GameTooltip:AddLine(testData.status, 1, 0, 0)
                end
                GameTooltip:Show()
            end
        else
            PositionFrameTooltip(self)
            local unit = GetCleanUnitForTooltip(self) or self.unit
            GameTooltip:SetUnit(unit)
            DF:ShowRaiderIOFallback(GameTooltip, unit)
            StartTooltipRefresh(self)
        end
        DF:ShowBindingTooltip(self)
    end



    frame:HookScript("OnEnter", OnUnitFrameEnter)

    frame:HookScript("OnLeave", function(self)
        DF:ClearTooltipHover(self)

        self.dfIsHovered = false
        if DF.UpdateHighlights then
            DF:UpdateHighlights(self)
        end
        if DF.RefreshFrameFadeForHover then DF:RefreshFrameFadeForHover(self) end

        if DF.OnFrameHoverChanged then DF:OnFrameHoverChanged(self, self.dfIsHovered) end


        local focus = GetMouseFocus and GetMouseFocus() or GetMouseFoci and GetMouseFoci()[1]
        if focus then
            if focus.unitFrame == self then return end
            if IsChildOfUnitFrame(focus, self) then return end
        end
        StopTooltipRefresh()
        GameTooltip:Hide()
        if DFBindingTooltip then DFBindingTooltip:Hide(); DFBindingTooltip.anchorFrame = nil end
    end)




    DF:RegisterFrameWithClickCast(frame)
    



    DF:RegisterFrameForPing(frame)
    
    return frame
end







function DF:RegisterFrameForPing(frame)
    if not frame then return end
    

    if PingableType_UnitFrameMixin then

        Mixin(frame, PingableType_UnitFrameMixin)

        frame:SetAttribute("ping-receiver", true)
        
    end
end


