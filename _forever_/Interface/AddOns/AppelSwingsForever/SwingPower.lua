local _, addon_data = ...
local swing = addon_data.swing
local Unsnap, TEXT_PAD = swing.P.Unsnap, swing.P.TEXT_PAD

-- The power and health bars.

--------------------------------------------------------------------------
-- Power bar: your rage, energy or mana, for every class
--------------------------------------------------------------------------
-- Forever hides your mana from addons in combat (a secret value: it cannot
-- be compared or counted with), so the fill cannot be measured out here as
-- the swing bars' is. Like Blizzard's personal resource bar, UnitPower goes
-- straight into a native status bar, which draws it. Layers, bottom up: the
-- bar's background (on the bar), the status bar one level up wearing the
-- bar's texture, then a top frame with everything else of the bar (border
-- lines, frame art, label, value) so the fill never covers them.

-- Your power: its token (MANA, RAGE, ENERGY) and kind number.
function swing.PowerToken()
    local ok, kind, token = pcall(UnitPowerType, "player")
    if not ok then return nil, nil end
    return token, kind
end

-- A power's colour (yours when none is named), from Blizzard's table, as
-- their bars wear it.
function swing.PowerColour(token)
    local kind
    if not token then token, kind = swing.PowerToken() end
    local col = PowerBarColor and ((token and PowerBarColor[token]) or (kind and PowerBarColor[kind]))
    if col and col.r then return { col.r, col.g, col.b, 1 } end
    return { 0.0, 0.55, 1.0, 1 }
end

-- The power bar's fill colour: your power's own pick (power_colors), else
-- the one pick for every power from before 1.6.4 (power_color), else the
-- game's colour for it.
function swing.PowerFill(cfg)
    local token = swing.PowerToken()
    local own = token and type(cfg.power_colors) == "table" and swing.Col(cfg.power_colors[token])
    return own or swing.Col(cfg.power_color) or swing.PowerColour(token)
end

-- The power bar's fill art, set as Blizzard sets its own power bars
-- (UnitFrameManaBar_UpdateType): the atlas or file NAME goes to the status
-- bar, which crops it itself as it fills, then the colour on top. A texture
-- we had already given an atlas and a crop of our own fought the bar's
-- cropping: under a few percent it showed in pieces that shrank with it.
local WHITE = "Interface\\Buttons\\WHITE8X8"
function swing.PaintStatus(f, cfg, c)
    local s = f.status
    local atlas, path = cfg.texture_atlas, cfg.texture_path
    -- A status bar crops its own texture, so an atlas Forever redrew
    -- (RetailSheet: Castbar stone) shows Forever's art here, not retail's.
    local isAtlas = atlas and atlas ~= "" and C_Texture and C_Texture.GetAtlasInfo
        and C_Texture.GetAtlasInfo(atlas) ~= nil
    s:SetStatusBarTexture(isAtlas and atlas or (path and path ~= "" and swing.TexturePath(path)) or WHITE)
    -- The bar's own texture now: the flash hangs on its edge.
    f.statusTex = s:GetStatusBarTexture() or f.statusTex or s:CreateTexture(nil, "ARTWORK")
    -- Not snapped to whole pixels, as Blizzard's bar textures.
    Unsnap(f.statusTex)
    -- Art drawn in slices (Cooldown manager: rounded ends that keep their
    -- size) is cut like any other, as the swing fills cut it: in slices, a
    -- fill narrower than its two ends showed them squeezed into pieces.
    local t = f.statusTex
    if t.ClearTextureSlice then
        pcall(t.ClearTextureSlice, t)
    elseif t.SetTextureSliceMargins then
        pcall(t.SetTextureSliceMargins, t, 0, 0, 0, 0)
    end
    -- An atlas is greyed and tinted (as the swing fills), unless its own
    -- colours are wanted (atlas_raw); a file or flat white is tinted.
    local raw = isAtlas and cfg.atlas_raw
    f.statusTex:SetDesaturated(isAtlas and not raw or false)
    if raw then
        s:SetStatusBarColor(1, 1, 1, c[4] or 1)
    else
        s:SetStatusBarColor(c[1], c[2], c[3], c[4] or 1)
    end
end

function swing.StylePower(f, cfg, c)
    f.powerColour = c  -- for the spend flash and full glow
    f.fill:Hide()
    if f.fill.boost then f.fill.boost:Hide() end
    if not f.status then
        f.status = CreateFrame("StatusBar", nil, f)
        f.top = CreateFrame("Frame", nil, f)
        f.top:SetAllPoints()
        f.value = f.top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.pct = f.top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    end
    local base = f:GetFrameLevel()
    -- The fill, then the spend flash (FlashLevels, base + 2), then the rest.
    f.status:SetFrameLevel(base + 1)
    f.top:SetFrameLevel(base + 3)
    swing.FlashLevels(f)
    -- The fill's room: inside a frame art, as the swing bars' fill.
    local ix = f.track and f.track[1] or 0
    local iy = f.track and f.track[2] or 0
    f.status:ClearAllPoints()
    f.status:SetPoint("TOPLEFT", f, "TOPLEFT", ix, -iy)
    f.status:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -ix, iy)
    swing.PaintStatus(f, cfg, c)
    -- Everything drawn on the bar above its background goes on top.
    for _, r in ipairs({ f:GetRegions() }) do
        if r ~= f.bg and r ~= f.fill and r ~= f.fill.boost and r.GetDrawLayer
            and r:GetDrawLayer() ~= "BACKGROUND" then
            r:SetParent(f.top)
        end
    end
    if f.cbHolder then f.cbHolder:SetFrameLevel(base + 3) end
    -- The value takes the timer's place; the label names the power.
    f.timer:Hide()
    local tx = (f.track and f.track[1] or 0) + TEXT_PAD
    -- The value and the % each on the left, in the middle or on the right
    -- (right-click on their boxes); in the same spot they share one text.
    local vOn, pOn = cfg.show_timer == true, cfg.show_pct == true
    local vPos, pPos = cfg.value_pos or "CENTER", cfg.pct_pos or "RIGHT"
    f.pctJoined = vOn and pOn and vPos == pPos
    local fontPath = cfg.font_path or STANDARD_TEXT_FONT
    local tc = cfg.font_color or { 1, 1, 1, 1 }
    for fs, pos in pairs({ [f.value] = vPos, [f.pct] = pPos }) do
        fs:ClearAllPoints()
        fs:SetPoint(pos, f, pos, pos == "LEFT" and tx or pos == "RIGHT" and -tx or 0, 0)
        -- The value and % are this bar's second text: the timer's font.
        if fontPath then
            swing.SetFontSafe(fs, cfg.timer_font_path or fontPath, cfg.timer_size or cfg.font_size or 11,
                cfg.timer_flags or cfg.font_flags, cfg.font_shadow)
        end
        fs:SetTextColor(tc[1], tc[2], tc[3], tc[4] or 1)
    end
    f.value:SetShown(vOn or f.pctJoined)
    f.pct:SetShown(pOn and not f.pctJoined)
    f.powerToken = nil  -- the label and value are set afresh below
    if f == swing.bars.health then swing.RefreshHealth() else swing.RefreshPower() end
end

-- Your power and health arrive in steps, so the game's own easing glides
-- the fill from one to the next, as Blizzard's bars move. Allowed with a
-- hidden value; the setting itself is never secret.
local function Ease()
    local SI = Enum and Enum.StatusBarInterpolation
    local ease = SI and SI.ExponentialEaseOut
    if SI and ease == nil then
        -- Named otherwise in this client: any choice but the instant one.
        for k, v in pairs(SI) do
            if k ~= "Immediate" then ease = v break end
        end
    end
    return ease
end

-- Made once, not per event (mana and energy update many times a second):
-- the game's % of the power type last read, and a hidden value's drawing.
local percentKind
local function PowerPercent()
    return UnitPowerPercent("player", percentKind, false, CurveConstants.ScaleTo100)
end
local function HealthPercent()
    return UnitHealthPercent("player", false, CurveConstants.ScaleTo100)
end
local function SetHidden(f, cur, max, ease, Percent)
    f.status:SetMinMaxValues(0, max)
    f.status:SetValue(cur, ease)
    swing.PowerText(f, cur, max, Percent)
end

-- Max and value into the status bar, the value's text, and on a change of
-- power type (a druid's forms) the colour and the power's name.
function swing.RefreshPower()
    local f = swing.bars.power
    if not (f and f.status and f.cfg) then return end
    -- Switched off (most players): nothing to draw. Turning it on applies
    -- the settings (StylePower), and edit mode's preview (SetPreview) both
    -- refresh it, so it is current the moment it shows.
    if f.cfg.hidden and not swing.preview then
        f.pCur = nil
        return
    end
    local ok, kind, token = pcall(UnitPowerType, "player")
    if not ok then return end
    local ease = Ease()
    local cur, max = UnitPower("player", kind), UnitPowerMax("player", kind)
    percentKind = kind
    local Percent = PowerPercent
    -- Readable (not hidden): the addon may count with it, so the fill glides
    -- between updates (GlidePower) and spends flash and filling up glows.
    -- Hidden (mana in combat): only the game's easing, which can take it.
    local hidden = issecretvalue and (issecretvalue(cur) or issecretvalue(max))
    local readable = not hidden and type(cur) == "number" and type(max) == "number" and max > 0
    -- Another power now (a druid's shift): the old one's value says nothing
    -- of a spend or a fill, so no flash or glow from it.
    local prev = token == f.powerToken and f.pCur or nil
    if readable then
        f.pCur, f.pMax, f.pAt, f.pRegen = cur, max, GetTime(), swing.PowerRegen()
        f.status:SetMinMaxValues(0, max)
        f.status:SetValue(cur)
        swing.PowerText(f, cur, max, Percent)
        local cfg = f.cfg
        -- A spend of at least 5% of the bar flashes the part just used.
        if prev and cfg.power_flash ~= false and prev - cur >= max * 0.05 then
            swing.PowerFlash(f, cur, prev, max)
        end
        -- Reaching full glows once, as Blizzard's bar pulses.
        if prev and cfg.power_glow ~= false and cur >= max and prev < max then swing.PowerGlow(f) end
    else
        f.pCur = nil
        pcall(SetHidden, f, cur, max, ease, Percent)
    end
    if token ~= f.powerToken then
        local first = f.powerToken == nil
        f.powerToken = token
        -- Left at its default "Power", the label names the power: Mana, Rage...
        local name = f.cfg.label == "Power" and type(token) == "string" and _G[token]
        if type(name) == "string" then f.text:SetText(name) end
        if not first then swing.ApplyStyle("power", f.cfg) end
    end
end
-- The value and % texts. A hidden value's % comes from the game (Percent,
-- e.g. UnitPowerPercent), which may work it out (the text shows it; the
-- addon never sees it).
function swing.PowerText(f, cur, max, Percent)
    local vOn, pOn = f.value:IsShown(), f.pct:IsShown()
    if not (vOn or pOn) then return end
    local pct
    if pOn or f.pctJoined then
        local ok = false
        if CurveConstants and CurveConstants.ScaleTo100 then ok, pct = pcall(Percent) end
        if not ok then pct = cur * 100 / max end  -- readable only (a hidden one errors here)
    end
    if f.pctJoined then
        f.value:SetFormattedText("%d  %d%%", cur, pct)
    else
        if vOn then f.value:SetFormattedText("%d", cur) end
        if pOn then f.pct:SetFormattedText("%d%%", pct) end
    end
end

-- Your regen per second now (energy, mana; rage decays out of combat), or 0
-- when the game hides or lacks it.
function swing.PowerRegen()
    local ok, idle, active = pcall(GetPowerRegen)
    if not ok then return 0 end
    local ok2, fight = pcall(UnitAffectingCombat, "player")
    local r = (ok2 and fight == true) and active or idle
    if type(r) ~= "number" or (issecretvalue and issecretvalue(r)) then return 0 end
    return r
end

-- Every frame, with a readable power: the fill keeps moving at your regen
-- between the game's updates, as a glide, instead of waiting for the next
-- step. Each update puts it back on the real value.
function swing.GlidePower(f, now)
    if not (f.pCur and f.pRegen and f.pRegen ~= 0) then return end
    local v = f.pCur + f.pRegen * (now - f.pAt)
    if v > f.pMax then v = f.pMax elseif v < 0 then v = 0 end
    f.status:SetValue(v)
end

-- The part just spent, lit in the bar's colour and fading (Blizzard's bar
-- does the same for a big spend), over 0.45s. It lives in a frame that
-- clips to the bar, between the fill and the border (StylePower's levels),
-- so a flash riding the fill's edge never shows past the bar's end.
function swing.EnsureFlash(f)
    if f.flash then return end
    local s = f.status
    local clip = CreateFrame("Frame", nil, s)
    clip:SetAllPoints(s)
    clip:SetClipsChildren(true)
    local art = CreateFrame("Frame", nil, clip)
    art:SetAllPoints(clip)
    f.flashClip, f.flashArt = clip, art
    f.flash = art:CreateTexture(nil, "OVERLAY")
    f.flash:SetBlendMode("ADD")
    local ag = f.flash:CreateAnimationGroup()
    local a = ag:CreateAnimation("Alpha")
    a:SetFromAlpha(0.9)
    a:SetToAlpha(0)
    a:SetDuration(0.45)
    a:SetSmoothing("OUT")
    ag:SetScript("OnFinished", function() f.flash:Hide() end)
    f.flashAnim = ag
    swing.FlashLevels(f)
end
function swing.FlashLevels(f)
    if not f.flashClip then return end
    local base = f:GetFrameLevel()
    f.flashClip:SetFrameLevel(base + 2)
    f.flashArt:SetFrameLevel(base + 2)
end
function swing.PlayFlash(f, width)
    local c = f.powerColour or { 1, 1, 1, 1 }
    f.flash:SetColorTexture(math.min(1, c[1] + 0.35), math.min(1, c[2] + 0.35), math.min(1, c[3] + 0.35), 1)
    f.flash:SetWidth(math.max(1, width))
    f.flash:Show()
    f.flashAnim:Stop()
    f.flashAnim:Play()
end
-- Readable power: the spent part, from the new value to the old.
function swing.PowerFlash(f, cur, prev, max)
    swing.EnsureFlash(f)
    local s = f.status
    local w = s:GetWidth() or 0
    f.flash:ClearAllPoints()
    f.flash:SetPoint("TOPLEFT", s, "TOPLEFT", w * cur / max, 0)
    f.flash:SetPoint("BOTTOMLEFT", s, "BOTTOMLEFT", w * cur / max, 0)
    swing.PlayFlash(f, w * (prev - cur) / max)
end
-- Hidden power (energy, mana in combat): where the fill ends cannot be
-- read, but the spell's cost and your max can, and a texture can hang on
-- the fill's moving edge without reading it. So the flash rides that edge,
-- the cost's share of the bar wide: the part just spent, right of what is left.
function swing.PowerFlashAtEdge(f, cost, max)
    swing.EnsureFlash(f)
    local w = f.status:GetWidth() or 0
    f.flash:ClearAllPoints()
    f.flash:SetPoint("TOPLEFT", f.statusTex, "TOPRIGHT", 0, 0)
    f.flash:SetPoint("BOTTOMLEFT", f.statusTex, "BOTTOMRIGHT", 0, 0)
    swing.PlayFlash(f, w * cost / max)
end

-- What a spell you just cast cost in your current power, or nil. The
-- cost is the spell's own data (readable), with your talents applied.
function swing.SpellCost(spellID, kind, token)
    local ok, costs = pcall(C_Spell and C_Spell.GetSpellPowerCost or GetSpellPowerCost, spellID)
    if not ok or type(costs) ~= "table" then return nil end
    for _, c in ipairs(costs) do
        local okc, n = pcall(function()
            if (c.type == kind or c.name == token) and type(c.cost) == "number" and c.cost > 0 then
                return c.cost
            end
        end)
        if okc and n then return n end
    end
end
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, _, spellID)
    local f = swing.bars.power
    -- Readable power flashes from its own values (RefreshPower).
    if not (f and f.status and f.cfg and f:IsShown()) or f.cfg.power_flash == false or f.pCur then return end
    local ok, kind, token = pcall(UnitPowerType, "player")
    local cost = ok and swing.SpellCost(spellID, kind, token)
    local max = cost and UnitPowerMax("player", kind)
    if not max or (issecretvalue and issecretvalue(max)) or type(max) ~= "number" or max <= 0 then return end
    swing.PowerFlashAtEdge(f, cost, max)
end)

-- Filling up: the whole bar pulses once in its colour.
function swing.PowerGlow(f)
    local s = f.status
    if not f.glow then
        f.glow = s:CreateTexture(nil, "OVERLAY", nil, 1)
        f.glow:SetAllPoints(s)
        f.glow:SetBlendMode("ADD")
        local ag = f.glow:CreateAnimationGroup()
        local up = ag:CreateAnimation("Alpha")
        up:SetFromAlpha(0)
        up:SetToAlpha(0.75)
        up:SetDuration(0.15)
        up:SetOrder(1)
        local down = ag:CreateAnimation("Alpha")
        down:SetFromAlpha(0.75)
        down:SetToAlpha(0)
        down:SetDuration(0.5)
        down:SetSmoothing("OUT")
        down:SetOrder(2)
        ag:SetScript("OnFinished", function() f.glow:Hide() end)
        f.glowAnim = ag
    end
    local c = f.powerColour or { 1, 1, 1, 1 }
    f.glow:SetColorTexture(c[1], c[2], c[3], 1)
    f.glow:Show()
    f.glowAnim:Stop()
    f.glowAnim:Play()
end

addon_data.core.RegisterPlayerEvent("UNIT_POWER_FREQUENT", function() swing.RefreshPower() end)
addon_data.core.RegisterPlayerEvent("UNIT_MAXPOWER", function() swing.RefreshPower() end)
addon_data.core.RegisterPlayerEvent("UNIT_DISPLAYPOWER", function() swing.RefreshPower() end)
addon_data.core.RegisterEvent("PLAYER_ENTERING_WORLD", function() swing.RefreshPower() end)

--------------------------------------------------------------------------
-- Health bar: the power bar's build (StylePower), filled with your health
--------------------------------------------------------------------------
-- UnitHealth is always hidden from addons on Forever, so it only ever goes
-- straight into the status bar and the texts; no glide, flash or glow.
function swing.RefreshHealth()
    local f = swing.bars.health
    if not (f and f.status and f.cfg) then return end
    if f.cfg.hidden and not swing.preview then return end
    local cur, max = UnitHealth("player"), UnitHealthMax("player")
    pcall(SetHidden, f, cur, max, Ease(), HealthPercent)
end

addon_data.core.RegisterPlayerEvent("UNIT_HEALTH", function() swing.RefreshHealth() end)
addon_data.core.RegisterPlayerEvent("UNIT_MAXHEALTH", function() swing.RefreshHealth() end)
addon_data.core.RegisterEvent("PLAYER_ENTERING_WORLD", function() swing.RefreshHealth() end)

