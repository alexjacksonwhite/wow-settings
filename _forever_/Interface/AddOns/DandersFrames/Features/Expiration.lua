local addonName, DF = ...




































local tconcat = table.concat
local mfloor, mmax = math.floor, math.max




local BORDER_ICON_RATIO = 0.75




local function readColor(c)
    if type(c) ~= "table" then return 1, 1, 1, 1 end
    return c[1] or c.r or 1, c[2] or c.g or 1, c[3] or c.b or 1, c[4] or c.a or 1
end
local function colorSig(c)
    if type(c) ~= "table" then return "" end
    local r, g, b, a = readColor(c)
    return tconcat({ tostring(r), tostring(g), tostring(b), tostring(a) }, ",")
end

DF.Expiration = DF.Expiration or {}
local Expiration = DF.Expiration




function Expiration:Mode(cfg)
    if not (cfg and cfg.expiryAlertEnabled) then return nil end
    local m = cfg.expiryAlertMode
    if m == "TEXT" or m == "GLYPH" or m == "BORDER" or m == "TINT" then return m end
    return nil
end





local function isFrameMode(m) return m == "BORDER" or m == "TINT" end
local function resolveThickness(cfg, mode)
    if mode == "TINT" then return "FILL" end
    return cfg.expiryAlertBorderThickness or "MEDIUM"
end








function Expiration:EffectiveSize(cfg, geometry)
    if not isFrameMode(self:Mode(cfg)) then
        local s = mmax(1, mfloor(tonumber(cfg.expiryAlertSize) or 14))
        return s, s
    end
    local inset = tonumber(cfg.expiryAlertBorderInset) or 0
    local gw = tonumber(geometry and geometry.width)
    local gh = tonumber(geometry and geometry.height)
    if gw and gh then
        return mmax(1, mfloor(gw * BORDER_ICON_RATIO - inset + 0.5)),
               mmax(1, mfloor(gh * BORDER_ICON_RATIO - inset + 0.5))
    end
    local base = (cfg.expiryAlertBorderMatchIcon ~= false)
        and ((tonumber(geometry and geometry.baseSize) or 24) * BORDER_ICON_RATIO)
        or (tonumber(cfg.expiryAlertSize) or 18)
    local s = mmax(1, mfloor(base - inset + 0.5))
    return s, s
end






function Expiration:Unit(cfg)
    return (cfg and cfg.expiryAlertThresholdUnit == "PERCENT") and "PERCENT" or "SECONDS"
end






function Expiration:Threshold(cfg)
    if self:Unit(cfg) == "PERCENT" then
        return tonumber(cfg and cfg.expiryAlertThresholdPercent) or 30
    end
    return tonumber(cfg and cfg.expiryAlertThreshold) or 5
end
Expiration.PERCENT_THRESHOLD_DEFAULT = 30



function Expiration:EffectiveAnchor(cfg)
    if isFrameMode(self:Mode(cfg)) then return "CENTER" end
    return cfg.expiryAlertAnchor or "TOP"
end







function Expiration:StructSig(cfg, geometry)
    local mode = self:Mode(cfg)
    if not mode then return "" end
    local sw, sh = self:EffectiveSize(cfg, geometry)
    local key = (DF.GetExpiryAlertFmtKey and DF:GetExpiryAlertFmtKey(mode,
            self:Threshold(cfg), cfg.expiryAlertText, cfg.expiryAlertGlyph) or "")



        .. ":U" .. self:Unit(cfg)
        .. ":S" .. tostring(sw) .. "x" .. tostring(sh)
        .. ":P" .. self:EffectiveAnchor(cfg)
        .. "," .. tostring(tonumber(cfg.expiryAlertOffsetX) or 0)
        .. "," .. tostring(tonumber(cfg.expiryAlertOffsetY) or 0)
    if isFrameMode(mode) then
        local cm = cfg.expiryAlertBorderColorMode or "STATIC"
        key = key .. ":B" .. cm .. ":" .. ((cm == "BYTIME")


            and (DF.GetDurationBreakpointsSig and DF.GetDurationRampKey
                 and DF:GetDurationBreakpointsSig(DF:GetDurationRampKey(self:Unit(cfg))) or "")
            or colorSig(cfg.expiryAlertBorderColor))
            .. ":T" .. tostring(resolveThickness(cfg, mode))
            .. ":A" .. tostring(tonumber(cfg.expiryAlertBorderAlpha) or 1)
    end
    return key
end







function Expiration:BuildDurationSpec(cfg, geometry)
    local mode = self:Mode(cfg)
    if not mode then return nil end
    local w, h = self:EffectiveSize(cfg, geometry)
    local formatter
    if isFrameMode(mode) then
        formatter = DF.GetExpiryBorderElementFormatter and DF:GetExpiryBorderElementFormatter(
            self:Threshold(cfg), w, h,
            cfg.expiryAlertBorderColorMode, cfg.expiryAlertBorderColor,
            resolveThickness(cfg, mode), self:Unit(cfg))
    else
        formatter = DF.GetExpiryAlertElementFormatter and DF:GetExpiryAlertElementFormatter(
            mode, self:Threshold(cfg),
            cfg.expiryAlertText, cfg.expiryAlertGlyph, w)
    end
    if not formatter then return nil end




    local textFormat
    if self:Unit(cfg) == "PERCENT" and Enum and Enum.DurationTextBindingProperty then
        textFormat = { formatString = "{}", components = {
            { property = Enum.DurationTextBindingProperty.RemainingPercent, formatter = formatter },
        } }
    end
    return {
        show      = true,
        formatter = formatter,
        textFormat = textFormat,
        font      = (geometry and geometry.font) or cfg.durationFont,
        size      = h,
        outline   = "OUTLINE",
        anchor    = self:EffectiveAnchor(cfg),
        offsetX   = tonumber(cfg.expiryAlertOffsetX) or 0,
        offsetY   = tonumber(cfg.expiryAlertOffsetY) or 0,
        alpha     = isFrameMode(mode) and (tonumber(cfg.expiryAlertBorderAlpha) or 1) or nil,
        level     = 7,
    }
end













