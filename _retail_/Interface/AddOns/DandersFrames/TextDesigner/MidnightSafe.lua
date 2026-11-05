local addonName, DF = ...








DF.TextDesigner = DF.TextDesigner or {}
local MS = {}
DF.TextDesigner.MidnightSafe = MS




local issecretvalue = _G.issecretvalue
local type, tostring = type, tostring
local format = string.format



local AbbreviateNumbers = _G.AbbreviateNumbers or _G.AbbreviateLargeNumbers or tostring
local AbbreviateLargeNumbers = _G.AbbreviateLargeNumbers or tostring
local TruncateWhenZero = (_G.C_StringUtil and _G.C_StringUtil.TruncateWhenZero) or AbbreviateNumbers
local RoundToNearestString = (_G.C_StringUtil and _G.C_StringUtil.RoundToNearestString) or function(v) return tostring(v) end




MS.ScaleTo100 = _G.CurveConstants and _G.CurveConstants.ScaleTo100 or true




function MS.IsSecret(v)
    if not issecretvalue then return false end
    return issecretvalue(v) and true or false
end






function MS.SafeText(v)
    local t = type(v)
    if t == "string" or t == "number" then return v end
    if t == "boolean" then return v and "true" or "false" end
    return ""
end




function MS.Abbr(v)
    if v == nil then return "" end
    return AbbreviateNumbers(v)
end




function MS.Truncate(v)
    if v == nil then return "" end
    local result = TruncateWhenZero(v)
    return result or ""
end










local zeroScratch
function MS.IsZeroAmount(v)
    if v == nil then return true end
    if not zeroScratch then
        zeroScratch = UIParent:CreateFontString(nil, "BACKGROUND")


        zeroScratch:SetFontObject(GameFontNormal)
        zeroScratch:Hide()
    end





    zeroScratch:SetText(TruncateWhenZero(v))
    return not zeroScratch:GetText()
end




function MS.PctText(pct, decimals, hidePercent)
    if pct == nil then return "" end
    decimals = decimals or 0
    local suffix = hidePercent and "" or "%"
    if MS.IsSecret(pct) then

        local precision = decimals == 0 and 1 or (10 ^ -decimals)
        return RoundToNearestString(pct, precision) .. suffix
    end

    return format("%." .. decimals .. "f", pct) .. suffix
end



function MS.FormatNumber(v, abbreviate)
    if v == nil then return "" end
    if abbreviate then return MS.Abbr(v) end
    return MS.SafeText(v)
end





function MS.SafeBoolean(v, fallbackValue)
    if v == nil then return fallbackValue or false end
    if type(v) == "boolean" and not MS.IsSecret(v) then return v end

    return fallbackValue or false
end
