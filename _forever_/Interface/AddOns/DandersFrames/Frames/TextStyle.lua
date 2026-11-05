local addonName, DF = ...


































local type = type

DF.TextStyle = DF.TextStyle or {}
local TextStyle = DF.TextStyle








function TextStyle:BuildSpec(db, prefix, opts)
    opts = opts or {}
    local function g(suffix) return db[prefix .. suffix] end
    local jH, jV = g("JustifyH"), g("JustifyV")
    if jH == "" then jH = nil end
    if jV == "" then jV = nil end
    return {
        font     = g("Font"),
        size     = (opts.baseSize or 10) * (g("Scale") or 1),
        outline  = g("Outline"),
        anchor   = g("Anchor") or opts.defaultAnchor or "CENTER",
        offsetX  = g("X") or opts.defaultOffsetX or 0,
        offsetY  = g("Y") or opts.defaultOffsetY or 0,
        justifyH = jH,
        justifyV = jV,
        boxW     = opts.boxW,
        boxH     = opts.boxH,
        color    = g("Color"),
    }
end








function TextStyle:Apply(fs, spec, anchorFrame)
    if not fs or type(spec) ~= "table" then return end
    anchorFrame = anchorFrame or fs:GetParent()

    local anchor = spec.anchor or "CENTER"
    local offX, offY = spec.offsetX or 0, spec.offsetY or 0




    local edgeH = anchor:find("LEFT", 1, true) and "LEFT" or anchor:find("RIGHT", 1, true) and "RIGHT" or "CENTER"
    local edgeV = anchor:find("TOP", 1, true) and "TOP" or anchor:find("BOTTOM", 1, true) and "BOTTOM" or "MIDDLE"
















    if spec.stableCenter and not (spec.justifyH or spec.justifyV)
       and type(spec.outline) == "string" and spec.outline:find("SHADOW") then
        local db = (DF.GetDB and DF:GetDB())
            or (DF.db and DF.db[(DF.GUI and DF.GUI.SelectedMode) or "party"])
        local halfX = ((db and db.fontShadowOffsetX) or 1) / 2
        local halfY = ((db and db.fontShadowOffsetY) or -1) / 2

        if edgeH == "CENTER" then
            offX = offX + (halfX >= 0 and math.floor(halfX + 0.5) or math.ceil(halfX - 0.5))
        end
        if edgeV == "MIDDLE" then
            offY = offY + (halfY >= 0 and math.floor(halfY + 0.5) or math.ceil(halfY - 0.5))
        end
    end

    fs:ClearAllPoints()
    fs:SetPoint(anchor, anchorFrame, anchor, offX, offY)

    if DF.SafeSetFont then
        DF:SafeSetFont(fs, spec.font, spec.size or 10, spec.outline or "NONE")
    end









    local userJustify = spec.justifyH or spec.justifyV
    if spec.stableCenter and not userJustify then
        local w = spec.boxW or 0
        local minW = (spec.size or 10) * 6
        if w < minW then w = minW end
        fs:SetSize(w, spec.boxH or 0)
        fs:SetWordWrap(false)
        fs:SetJustifyH(edgeH)
        fs:SetJustifyV(edgeV)
    elseif userJustify then
        fs:SetSize(spec.boxW or 0, spec.boxH or 0)
        fs:SetWordWrap(true)
        fs:SetJustifyH(spec.justifyH or "CENTER")
        fs:SetJustifyV(spec.justifyV or "MIDDLE")
    else
        fs:SetSize(0, 0)
        fs:SetWordWrap(false)
        fs:SetJustifyH("CENTER")
        fs:SetJustifyV("MIDDLE")
    end



    local c = spec.color
    if type(c) == "table" then
        fs:SetTextColor(c.r or c[1] or 1, c.g or c[2] or 1, c.b or c[3] or 1, c.a or c[4] or 1)
    end





    fs:SetAlpha(spec.alpha or 1)
end
