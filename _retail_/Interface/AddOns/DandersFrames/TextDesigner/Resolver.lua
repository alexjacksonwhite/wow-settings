local addonName, DF = ...








DF.TextDesigner = DF.TextDesigner or {}
local Resolver = {}
DF.TextDesigner.Resolver = Resolver

local L = DF.L

local MS
local function getMS()
    if not MS then MS = DF.TextDesigner.MidnightSafe end
    return MS
end










local function applyNameFormat(name, elem, source)
    if not DF.IS_FOREVER or not source.GetNameParts then return name end
    local fmt = elem.nameFormat or "FULL"
    if fmt == "FIRST" then return name end
    local first, surname = source:GetNameParts()
    if getMS().IsSecret(first) or getMS().IsSecret(surname) then return name end
    if not surname or surname == "" or first ~= name then return name end
    if fmt == "FULL" then
        return first .. " " .. surname
    elseif fmt == "FIRST_INITIAL" then
        return first .. " " .. DF:UTF8Sub(surname, 1, 1)
    elseif fmt == "INITIALS" then
        return DF:UTF8Sub(first, 1, 1) .. " " .. DF:UTF8Sub(surname, 1, 1)
    end
    return name
end


local function applyNameTrunc(name, elem)
    local maxLen = elem.nameLength or 30



    if maxLen <= 0 then return name end



    if DF:UTF8Len(name) <= maxLen then return name end
    local mode = elem.truncateMode or "ELLIPSIS"
    if mode == "ELLIPSIS" then
        return DF:UTF8Sub(name, 1, maxLen) .. "..."
    else
        return DF:UTF8Sub(name, 1, maxLen)
    end
end





local function isBlankAmount(v)
    return getMS().IsZeroAmount(v)
end




local function formatAmount(v, abbreviate, hideWhenZero)
    if hideWhenZero ~= false and isBlankAmount(v) then return "" end
    return getMS().FormatNumber(v, abbreviate)
end




local function deadHidden(elem, source)
    return source:IsDead() or (not source:IsConnected()) or source:IsGhost()
end





local function colorize(text, c)
    if not c then return text end
    local floor = math.floor
    local a = floor((c.a or 1) * 255 + 0.5)
    local r = floor((c.r or 1) * 255 + 0.5)
    local g = floor((c.g or 1) * 255 + 0.5)
    local b = floor((c.b or 1) * 255 + 0.5)
    return string.format("|c%02x%02x%02x%02x", a, r, g, b) .. text .. "|r"
end






local function normalizeGroupItem(rawItem)
    if type(rawItem) == "table" then
        if rawItem.contentType == nil and rawItem.type ~= nil then
            rawItem.contentType = rawItem.type
            rawItem.type = nil
        end
        if rawItem.staticText == nil and rawItem.text ~= nil then
            rawItem.staticText = rawItem.text
            rawItem.text = nil
        end
        return rawItem
    end
    return { contentType = rawItem }
end





local RESOLVERS = {}






local function nameText(n, elem, source)
    if n == nil then return "" end


    if getMS().IsSecret(n) then return getMS().SafeText(n) end
    if n == "" then return "" end
    n = getMS().SafeText(n)
    if source then n = applyNameFormat(n, elem, source) end
    return applyNameTrunc(n, elem)
end

RESOLVERS.name = function(elem, source)
    return nameText(source:GetName(), elem, source)
end


RESOLVERS.target_name = function(elem, source)
    if not source.GetTargetName then return "" end
    return nameText(source:GetTargetName(), elem)
end

RESOLVERS.class = function(elem, source)

    return getMS().SafeText(source:GetClassLocalized())
end

RESOLVERS.group_number = function(elem, source)
    local n = source:GetGroupNumber()
    if not n then return "" end
    local fmt = elem.groupFormat or "STANDALONE"
    if fmt == "PREFIX" then return "G" .. tostring(n)
    elseif fmt == "SUFFIX" then return tostring(n)
    else return "G" .. tostring(n) end
end

RESOLVERS.level = function(elem, source)


    local lvl = source:GetLevel()
    if lvl == nil then return "" end
    return tostring(lvl)
end




local levelColor = {}
RESOLVERS.level_difficulty = function(elem, source)
    local lvl = source:GetLevel()
    if lvl == nil then return "" end
    local text = tostring(lvl)
    local r, g, b
    if source.GetLevelColor then r, g, b = source:GetLevelColor() end
    if not r then return text end
    levelColor.r, levelColor.g, levelColor.b, levelColor.a = r, g, b, 1
    return colorize(text, levelColor)
end


RESOLVERS.classification = function(elem, source)
    local c = source.GetClassification and source:GetClassification()
    if c == "elite" then return "+"
    elseif c == "rareelite" then return L["Rare Elite"]
    elseif c == "rare" then return L["Rare"]
    elseif c == "worldboss" then return L["Boss"]
    end
    return ""
end

RESOLVERS.race = function(elem, source)
    return getMS().SafeText(source:GetRace() or "")
end

RESOLVERS.faction = function(elem, source)
    return getMS().SafeText(source:GetFaction() or "")
end



RESOLVERS.race_level_faction = function(elem, source)



    local MS = getMS()
    local lvl = source:GetLevel()
    local race = source:GetRace()
    local fac = source:GetFaction()
    local function present(v)
        if v == nil then return false end
        if MS.IsSecret(v) then return true end
        return v ~= ""
    end
    local s, has = "", false
    if present(lvl) then s = s .. MS.SafeText(lvl); has = true end
    if present(race) then s = s .. (has and " " or "") .. MS.SafeText(race); has = true end
    if present(fac) then s = s .. (has and " " or "") .. "(" .. MS.SafeText(fac) .. ")" end
    return s
end

RESOLVERS.custom_static = function(elem, source)
    return elem.staticText or ""
end



RESOLVERS.hp_current = function(elem, source)
    if deadHidden(elem, source) then return "" end
    return formatAmount(source:GetHPCurrent(), elem.abbreviate, elem.hideWhenZero)
end

RESOLVERS.hp_max = function(elem, source)
    if deadHidden(elem, source) then return "" end
    return formatAmount(source:GetHPMax(), elem.abbreviate, elem.hideWhenZero)
end

RESOLVERS.hp_percent = function(elem, source)
    if deadHidden(elem, source) then return "" end
    return getMS().PctText(source:GetHPPercent(), elem.decimals or 0, elem.hidePercent)
end

RESOLVERS.hp_deficit = function(elem, source)
    if deadHidden(elem, source) then return "" end



    local v = source:GetHPDeficit()
    if v == nil then return "" end
    if isBlankAmount(v) then
        if elem.hideWhenZero ~= false then return "" end
        return "0"
    end
    return "-" .. getMS().FormatNumber(v, elem.abbreviate)
end

RESOLVERS.hp_max_reduction = function(elem, source)
    if deadHidden(elem, source) then return "" end
    local pct = source:GetHPMaxReductionPct()
    if pct == nil then return "" end


    if getMS().IsSecret(pct) then return "" end
    if pct == 0 then return "" end




    return string.format(elem.hidePercent and "-%.0f" or "-%.0f%%", pct * 100)
end



RESOLVERS.power_current = function(elem, source)
    if deadHidden(elem, source) then return "" end
    return formatAmount(source:GetPowerCurrent(), elem.abbreviate, elem.hideWhenZero)
end

RESOLVERS.power_percent = function(elem, source)
    if deadHidden(elem, source) then return "" end
    return getMS().PctText(source:GetPowerPercent(), elem.decimals or 0, elem.hidePercent)
end

RESOLVERS.power_deficit = function(elem, source)
    if deadHidden(elem, source) then return "" end
    local v = source:GetPowerDeficit()
    if v == nil then return "" end
    if isBlankAmount(v) then
        if elem.hideWhenZero ~= false then return "" end
        return "0"
    end
    return "-" .. getMS().FormatNumber(v, elem.abbreviate)
end

RESOLVERS.power_type_string = function(elem, source)
    return getMS().SafeText(source:GetPowerTypeString())
end



RESOLVERS.absorb_amount = function(elem, source)
    return formatAmount(source:GetAbsorbAmount(), elem.abbreviate, elem.hideWhenZero)
end

RESOLVERS.heal_absorb_amount = function(elem, source)
    return formatAmount(source:GetHealAbsorbAmount(), elem.abbreviate, elem.hideWhenZero)
end

RESOLVERS.incoming_heal = function(elem, source)
    local v = source:GetIncomingHealTotal()
    if v == nil then return "" end
    if elem.hideWhenZero ~= false and isBlankAmount(v) then return "" end
    return "+" .. getMS().FormatNumber(v, elem.abbreviate)
end

RESOLVERS.incoming_heal_mine = function(elem, source)
    local v = source:GetIncomingHealFromPlayer()
    if v == nil then return "" end
    if elem.hideWhenZero ~= false and isBlankAmount(v) then return "" end
    return "+" .. getMS().FormatNumber(v, elem.abbreviate)
end



RESOLVERS.status_text = function(elem, source)
    if not source:IsConnected() then return L["Offline"] end
    if source:IsFeignDeath() then return L["FD"] end
    if source:IsGhost() then return L["Ghost"] end
    if source:IsDead() then return L["Dead"] end


    if source._isPreviewSample and source:_isPreviewSample() then return L["Dead"] end
    return ""
end


RESOLVERS.status_afk = function(elem, source)
    local s = RESOLVERS.status_text(elem, source)
    if s ~= "" then return s end
    if source.IsAFK and source:IsAFK() then return L["AFK"] end
    return ""
end

RESOLVERS.aggro_flag = function(elem, source)


    local s = source:GetAggroFlag() or 0
    if s == 1 then return elem.aggroText1 or "+"
    elseif s == 2 then return elem.aggroText2 or "++"
    elseif s == 3 then return elem.aggroText3 or L["AGGRO"]
    end
    return ""
end

RESOLVERS.threat_percent = function(elem, source)
    local pct = source:GetThreatPercent()
    if not pct then return "" end



    if not getMS().IsSecret(pct) and pct == 0 then return "" end
    return getMS().PctText(pct, elem.decimals or 0, elem.hidePercent)
end

RESOLVERS.range_text = function(elem, source)


    if source:IsInRange() then
        local inText = elem.rangeInText or ""



        if inText == "" and source._isPreviewSample and source:_isPreviewSample() then
            return elem.rangeOutText or L["OOR"]
        end
        return inText
    end
    return elem.rangeOutText or L["OOR"]
end






local function petCore() return DF.PetHappiness end

local function petMood(source)
    if not source.GetPetHappiness then return nil end
    return source:GetPetHappiness()
end

RESOLVERS.pet_mood = function(elem, source)
    local PH = petCore()
    local mood = petMood(source)
    return (PH and mood and PH.MoodText(mood)) or ""
end



local petMoodColor = {}
RESOLVERS.pet_mood_color = function(elem, source)
    local PH = petCore()
    local mood = petMood(source)
    local text = PH and mood and PH.MoodText(mood)
    if not text then return "" end
    local c = PH.Color(mood)
    if not c then return text end
    petMoodColor.r, petMoodColor.g, petMoodColor.b, petMoodColor.a = c.r, c.g, c.b, 1
    return colorize(text, petMoodColor)
end

RESOLVERS.pet_damage = function(elem, source)
    if not source.GetPetHappiness then return "" end
    local _, damage = source:GetPetHappiness()
    if type(damage) ~= "number" then return "" end
    return string.format("%d%%", damage)
end




local function petArrow(dir)
    local PH = petCore()
    local file = PH and PH.BADGE_ART and PH.BADGE_ART[dir]
    local c = PH and PH.TITLE_COLORS and PH.TITLE_COLORS[dir < 0 and 1 or 3]
    if not (file and c) then return "" end
    local floor = math.floor
    return string.format("|T%s:0:0:0:0:64:64:0:64:0:64:%d:%d:%d|t", file,
        floor(c[1] * 255 + 0.5), floor(c[2] * 255 + 0.5), floor(c[3] * 255 + 0.5))
end

RESOLVERS.pet_loyalty_trend = function(elem, source)
    if not source.GetPetHappiness then return "" end
    local _, _, rate = source:GetPetHappiness()
    if type(rate) ~= "number" or rate == 0 then return "" end
    return petArrow(rate < 0 and -1 or 1)
end

RESOLVERS.pet_loyalty = function(elem, source)
    local s = source.GetPetLoyalty and source:GetPetLoyalty()
    return type(s) == "string" and s or ""
end

RESOLVERS.pet_training_points = function(elem, source)
    local n = source.GetPetTrainingPoints and source:GetPetTrainingPoints()
    if type(n) ~= "number" then return "" end
    return tostring(n)
end


RESOLVERS.pet_xp = function(elem, source)
    if not source.GetPetExperience then return "" end
    local cur, nxt = source:GetPetExperience()
    if type(cur) ~= "number" or type(nxt) ~= "number" then return "" end
    local ab = elem.abbreviate ~= false
    return getMS().FormatNumber(cur, ab) .. " / " .. getMS().FormatNumber(nxt, ab)
end

RESOLVERS.pet_xp_percent = function(elem, source)
    if not source.GetPetExperience then return "" end
    local cur, nxt = source:GetPetExperience()
    if type(cur) ~= "number" or type(nxt) ~= "number" or nxt <= 0 then return "" end
    return getMS().PctText(cur / nxt * 100, elem.decimals or 0, elem.hidePercent)
end

RESOLVERS.pet_diet = function(elem, source)
    local s = source.GetPetDiet and source:GetPetDiet()
    return type(s) == "string" and s or ""
end





















local groupParts = {}
local groupItemElem = {}

RESOLVERS.group = function(elem, source)




    if not elem.groupItems or #elem.groupItems == 0 then
        if DF:DebugActive("TD") then
            DF:Debug("TD", "group resolver: elem id=%s has no groupItems", tostring(elem.id))
        end
        return ""
    end





    local MS = getMS()
    local parts = groupParts
    for pi = #parts, 1, -1 do parts[pi] = nil end
    for i, rawItem in ipairs(elem.groupItems) do


        local item = normalizeGroupItem(rawItem)
        local typeKey = item.contentType
        local itemResolver = RESOLVERS[typeKey]
        if not itemResolver then
            if DF:DebugActive("TD") then
                DF:Debug("TD", "  [%d] %s: NO RESOLVER", i, tostring(typeKey))
            end
        else
            local ab = item.abbreviate; if ab == nil then ab = true end
            local hz = item.hideWhenZero; if hz == nil then hz = true end
            local itemElem = groupItemElem
            itemElem.contentType  = typeKey
            itemElem.abbreviate   = ab
            itemElem.hideWhenZero = hz
            itemElem.hidePercent  = item.hidePercent
            itemElem.decimals     = item.decimals or 0
            itemElem.staticText   = item.staticText
            itemElem.aggroText1   = item.aggroText1
            itemElem.aggroText2   = item.aggroText2
            itemElem.aggroText3   = item.aggroText3
            itemElem.rangeInText  = item.rangeInText
            itemElem.rangeOutText = item.rangeOutText
            itemElem.nameFormat   = item.nameFormat
            itemElem.nameLength   = item.nameLength
            itemElem.truncateMode = item.truncateMode
            itemElem.groupFormat  = item.groupFormat
            local v = itemResolver(itemElem, source)
            local isSec = MS.IsSecret(v)
            if v then




                if isSec or v ~= "" then


                    if item.useClassColor then
                        local token = source:GetClassToken()
                        local cc = token and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[token]
                        v = cc and colorize(v, cc) or v
                    elseif item.useColor then
                        v = colorize(v, item.color)
                    end
                    parts[#parts+1] = v
                end
            end
        end
    end


    if DF:DebugActive("TD") then
        DF:Debug("TD", "group resolver: elem id=%s items=%d parts=%d",
            tostring(elem.id), #elem.groupItems, #parts)
    end






    local separator = elem.groupSeparator or " / "
    local result
    for i, v in ipairs(parts) do
        if i == 1 then
            result = v
        else
            result = result .. separator .. v
        end
    end
    return result or ""
end










function Resolver:Resolve(elem, source)
    if not elem or not elem.contentType then return "" end
    local fn = RESOLVERS[elem.contentType]
    if not fn then
        if DF:DebugActive("TD") then
            DF:Debug("TD", "Resolver: unknown contentType '%s' for elem id=%s",
                tostring(elem.contentType), tostring(elem.id))
        end
        return ""
    end
    return fn(elem, source) or ""
end


DF.TextDesigner.Resolver._RESOLVERS = RESOLVERS



DF.TextDesigner.Resolver.NormalizeGroupItem = normalizeGroupItem
