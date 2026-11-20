if not (CullResourceBars and CullResourceBars.PrimaryBar) then return end
if not UnitCastingInfo then return end

local UNIT = "player"
local COST_COLOR = CullColors.manaCost
local COST_LEVEL_OFFSET = 1
local Style = CullBarStyle
local Readable = Style.Readable
local SHORTFALL_COLOR = CullColors.powerShortfall
local SHORTFALL_SECONDS = 2
local PRESS_WINDOW = 0.2
local BUTTONS_PER_BAR = 12
local BAR_BUTTONS = {
    "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton",
    "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button",
}
local SHORTFALL_POWERS = {
    [0] = { key = "shortfallMana", name = "mana", error = "ERR_OUT_OF_MANA" },
    [1] = { key = "shortfallRage", name = "rage", error = "ERR_OUT_OF_RAGE" },
    [3] = { key = "shortfallEnergy", name = "energy", error = "ERR_OUT_OF_ENERGY" },
}
local SHORTFALL_ORDER = { 0, 1, 3 }

local castSpell, shownCost
local shortfallCost, shortfallPower, shortfallUntil, shownShortfall

local bar = CullResourceBars.PrimaryBar()
local clip = CreateFrame("Frame", nil, bar)
clip:SetAllPoints()
clip:SetFrameLevel(bar:GetFrameLevel() + COST_LEVEL_OFFSET)
clip:SetClipsChildren(true)
local predicted = CreateFrame("StatusBar", nil, clip)
predicted:SetStatusBarTexture(Style.FLAT_TEXTURE)
predicted:SetReverseFill(true)
predicted:SetStatusBarColor(unpack(COST_COLOR))
predicted:SetPoint("TOP", bar, "TOP")
predicted:SetPoint("BOTTOM", bar, "BOTTOM")
predicted:SetPoint("RIGHT", bar:GetStatusBarTexture(), "RIGHT")
predicted:Hide()

local missing = bar:CreateTexture(nil, "BACKGROUND", nil, 1)
missing:SetTexture(Style.FLAT_TEXTURE)
missing:SetVertexColor(unpack(SHORTFALL_COLOR))
missing:SetPoint("TOPLEFT", bar, "TOPLEFT")
missing:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT")
missing:Hide()

local function CostOf(spellID, powerID)
    if type(spellID) ~= "number" or not Readable(spellID) then return nil end
    local getCosts = C_Spell and C_Spell.GetSpellPowerCost or GetSpellPowerCost
    local costs = getCosts and getCosts(spellID)
    if type(costs) ~= "table" or not Readable(costs) then return nil end
    for _, info in ipairs(costs) do
        local applies = not info.requiredAuraID or info.requiredAuraID == 0 or info.hasRequiredAura
        if applies and Readable(info.type) and info.type == powerID and Readable(info.cost)
            and type(info.cost) == "number" and info.cost > 0 then
            return info.cost
        end
    end
    return nil
end

local ev = CreateFrame("Frame")

local function DrawCost()
    local powerID = CullResourceBars.Current()
    local cost = castSpell and powerID and CostOf(castSpell, powerID)
    if not cost then
        predicted:Hide()
        shownCost = nil
        return
    end
    predicted:SetWidth(bar:GetWidth())
    predicted:SetMinMaxValues(0, UnitPowerMax(UNIT, powerID))
    predicted:SetValue(cost)
    shownCost = cost
    predicted:Show()
end

local function ShortfallEnabled(info)
    return not (CullSwingDB and CullSwingDB.enabled and CullSwingDB.enabled[info.key] == false)
end

local function ReadMax(powerID)
    local max = UnitPowerMax(UNIT, powerID)
    if type(max) == "number" and Readable(max) and max > 0 then return max end
    return nil
end

local function ClearShortfall()
    shortfallCost, shortfallPower, shownShortfall = nil, nil, nil
    missing:Hide()
    ev:SetScript("OnUpdate", nil)
end

-- The marker sits under the power fill, so only the stretch the fill does not reach shows, and power is never read.
local function DrawShortfall()
    if not shortfallCost then return end
    local powerID = CullResourceBars.Current()
    local info = powerID and SHORTFALL_POWERS[powerID]
    local max = info and powerID == shortfallPower and ShortfallEnabled(info) and ReadMax(powerID)
    if not max or GetTime() >= shortfallUntil then
        ClearShortfall()
        return
    end
    missing:SetWidth(bar:GetWidth() * math.min(shortfallCost, max) / max)
    shownShortfall = shortfallCost
    missing:Show()
end

local function Draw()
    DrawCost()
    DrawShortfall()
end

local function ExpireShortfall()
    if GetTime() >= shortfallUntil then DrawShortfall() end
end

local lastError, errorAt, errorPower, pressedSlot, pressedAt

local function MacroSpells(macroID)
    local spells = {}
    local shown = GetMacroSpell and GetMacroSpell(macroID)
    if type(shown) == "number" and Readable(shown) then spells[1] = shown end
    local body = GetMacroBody and GetMacroBody(macroID)
    if type(body) ~= "string" or not Readable(body) or not (C_Spell and C_Spell.GetSpellInfo) then return spells end
    for line in body:gmatch("[^\r\n]+") do
        local text = line:match("^%s*/cast%s+(.+)$") or line:match("^%s*/castsequence%s+(.+)$")
        if text then
            text = text:gsub("%b[]", "")
            local name = text:match("^%s*!?%s*([^;,]+)")
            name = name and name:match("^(.-)%s*$")
            local info = name and name ~= "" and C_Spell.GetSpellInfo(name)
            if type(info) == "table" and type(info.spellID) == "number" then spells[#spells + 1] = info.spellID end
        end
    end
    return spells
end

local function MacroCost(macroID, powerID)
    for _, spellID in ipairs(MacroSpells(macroID)) do
        local cost = CostOf(spellID, powerID)
        if cost then return cost, spellID end
    end
    return nil
end

local function TryShow()
    if not (errorAt and pressedSlot) then return end
    local now = GetTime()
    if now - errorAt > PRESS_WINDOW or math.abs(errorAt - pressedAt) > PRESS_WINDOW then return end
    local powerID = errorPower
    errorAt = nil
    local kind, id, subType = GetActionInfo(pressedSlot)
    local cost, spellID
    if Readable(kind) and (kind == "spell" or (kind == "macro" and Readable(subType) and subType == "spell")) then
        cost, spellID = CostOf(id, powerID), id
    elseif Readable(kind) and kind == "macro" and Readable(id) then
        cost, spellID = MacroCost(id, powerID)
    end
    if not cost then
        lastError = "action slot " .. pressedSlot .. " holds " .. tostring(Readable(kind) and kind or "?") .. " "
            .. tostring(Readable(id) and id or "?") .. " " .. tostring(Readable(subType) and subType or "-")
            .. ", not a spell with a cost in this power"
        return
    end
    shortfallCost, shortfallPower, shortfallUntil = cost, powerID, now + SHORTFALL_SECONDS
    ev:SetScript("OnUpdate", ExpireShortfall)
    DrawShortfall()
    lastError = "shown, spell " .. tostring(spellID) .. " from slot " .. pressedSlot .. ", marker at " .. cost
end

local function Verdict(powerID, info, message)
    if not info then return "bar power " .. tostring(powerID) .. " has no shortfall" end
    if not ShortfallEnabled(info) then return info.name .. " flag is off" end
    if type(message) ~= "string" or not Readable(message) then return "message unreadable" end
    if message ~= _G[info.error] then return "message differs from " .. info.error .. " (" .. tostring(_G[info.error]) .. ")" end
    if not ReadMax(powerID) then return "max power unreadable" end
    if not GetActionInfo then return "GetActionInfo missing" end
    errorAt, errorPower = GetTime(), powerID
    return "waiting for the action button press"
end

local function OnPowerError(errorType, message)
    local powerID = CullResourceBars.Current()
    local verdict = Verdict(powerID, powerID and SHORTFALL_POWERS[powerID], message)
    lastError = tostring(errorType) .. ": " .. (type(message) == "string" and Readable(message) and message or "?") .. " -> " .. verdict
    TryShow()
end

local function OnPress(slot)
    if type(slot) ~= "number" or not Readable(slot) then return end
    pressedSlot, pressedAt = slot, GetTime()
    TryShow()
end

if TryUseActionButton then
    hooksecurefunc("TryUseActionButton", function(button) OnPress(button and button.action) end)
end
for _, prefix in ipairs(BAR_BUTTONS) do
    for index = 1, BUTTONS_PER_BAR do
        local button = _G[prefix .. index]
        if button and button.HookScript then button:HookScript("PostClick", function(self) OnPress(self.action) end) end
    end
end

local function IsCasting()
    return UnitCastingInfo(UNIT) ~= nil
end

local function OnStart(spellID)
    local _, _, _, startTime, endTime = UnitCastingInfo(UNIT)
    if Readable(startTime) and Readable(endTime) and startTime == endTime then return end
    castSpell = Readable(spellID) and spellID or nil
end

local function OnEnd()
    if not IsCasting() then castSpell = nil end
end

for _, event in ipairs({
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_SUCCEEDED",
    "UNIT_DISPLAYPOWER", "UNIT_MAXPOWER", "UNIT_POWER_UPDATE", "UI_ERROR_MESSAGE", "PLAYER_DEAD", "PLAYER_ENTERING_WORLD",
}) do
    CullRegisterEvent(ev, event)
end
ev:SetScript("OnEvent", function(_, event, unit, message, spellID)
    if event == "PLAYER_DEAD" or event == "PLAYER_ENTERING_WORLD" then
        castSpell = nil
        ClearShortfall()
    elseif event == "UI_ERROR_MESSAGE" then
        OnPowerError(unit, message)
    elseif unit ~= UNIT or not Readable(unit) then
        return
    elseif event == "UNIT_POWER_UPDATE" then
        DrawShortfall()
        return
    elseif event == "UNIT_SPELLCAST_START" then
        OnStart(spellID)
    elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_FAILED" or event == "UNIT_SPELLCAST_SUCCEEDED" then
        OnEnd()
    end
    Draw()
end)

bar:HookScript("OnShow", Draw)
bar:HookScript("OnSizeChanged", Draw)

local function HandleShortfall(_, words)
    local action, name = words[2] and words[2]:lower(), words[3] and words[3]:lower()
    local chosen
    for _, powerID in ipairs(SHORTFALL_ORDER) do
        if SHORTFALL_POWERS[powerID].name == name then chosen = SHORTFALL_POWERS[powerID] end
    end
    if (action == "enable" or action == "disable") and chosen then
        CullSwingDB = CullSwingDB or {}
        CullSwingDB.enabled = CullSwingDB.enabled or {}
        CullSwingDB.enabled[chosen.key] = action == "enable"
        Draw()
        CullPrint(chosen.name .. " shortfall " .. (action == "enable" and "enabled" or "disabled"))
    elseif action == "status" then
        CullPrint("last error " .. (lastError or "none seen"))
        for _, powerID in ipairs(SHORTFALL_ORDER) do
            local info = SHORTFALL_POWERS[powerID]
            CullPrint(info.name .. " shortfall " .. (ShortfallEnabled(info) and "enabled" or "disabled"))
        end
    else
        CullPrint("Usage: /cull shortfall " .. CullCommandUsage["shortfall"])
    end
end

CullCommands = CullCommands or {}
CullCommands["shortfall"] = HandleShortfall
CullCommandUsage = CullCommandUsage or {}
CullCommandUsage["shortfall"] = "enable or disable mana, rage or energy; status"

CullManaCost = {
    Cost = function() return shownCost end,
    Shortfall = function() return shownShortfall end,
}

table.insert(CullFeatures, {
    module = "Mana Cost Prediction",
    label = "Mana spent by the spell being cast",
    description = "While you cast a spell with a cast time, the end of the mana bar shows the mana it will spend when it lands, and clears when the cast ends, fails or is interrupted",
})

table.insert(CullFeatures, {
    module = "Power Shortfall",
    label = "Mana, rage or energy still missing",
    description = "After the spell you press fails for lack of mana, rage or energy, an amber marker on the bar shows for two seconds where that spell's cost would be filled, so the gap to your current power is what you lack. Each power has its own switch: /cull shortfall enable or disable mana, rage or energy",
})
-- GENERATED, edit src/modules/manacost.lua
