-- Cull: Cursor Ring Overlay
-- Renders a spec-colored ring around the cursor for visibility.
-- GCD: arc of dots draws clockwise around the cursor during global cooldown.
-- Ring wobbles in combat.
-- Works in combat, instances, raids — no taint (non-secure frame only).

local RING_SIZE = 32
local RING_ALPHA = 0.7
local RING_TEXTURE = [[Interface\Cooldown\star4]]
local RING_STRATA = "TOOLTIP"
local RING_LEVEL = 9999
local GCD_SPELL_ID = 61304
local GCD_SEGMENTS = 180
local GCD_FRAME_SIZE = 64
local GCD_SEG_TEXTURE = [[Interface\AddOns\Cull\textures\arc_segment]]
local GCD_COLOR_R, GCD_COLOR_G, GCD_COLOR_B = 1, 1, 1
local GCD_SEG_ALPHA = 0.9
local WOBBLE_DEGREES = 15
local WOBBLE_SPEED = 2
local WOBBLE_BLEND = 0.6
local WOBBLE_FREQ_RATIO = 3.17
local RESTED_SPIN_SPEED = 2.5

local SPEC_COLORS = {
    -- Death Knight
    [250]  = {0.77, 0.12, 0.23}, -- Blood        (dark red)
    [251]  = {0.50, 0.85, 1.00}, -- Frost        (ice blue)
    [252]  = {0.33, 0.70, 0.36}, -- Unholy       (sickly green)
    -- Demon Hunter
    [577]  = {0.64, 0.19, 0.79}, -- Havoc        (fel purple)
    [581]  = {0.40, 0.20, 0.50}, -- Vengeance    (dark purple)
    -- Druid
    [102]  = {0.50, 0.30, 0.80}, -- Balance      (moon purple)
    [103]  = {1.00, 0.49, 0.04}, -- Feral        (cat orange)
    [104]  = {0.55, 0.35, 0.17}, -- Guardian     (bear brown)
    [105]  = {0.30, 0.85, 0.45}, -- Restoration  (leaf green)
    -- Evoker
    [1467] = {0.80, 0.30, 0.20}, -- Devastation  (red bronze)
    [1468] = {0.20, 0.70, 0.45}, -- Preservation (emerald)
    [1473] = {0.95, 0.75, 0.30}, -- Augmentation (bronze)
    -- Hunter
    [253]  = {0.67, 0.50, 0.30}, -- Beast Mastery (pelt brown)
    [254]  = {0.67, 0.83, 0.45}, -- Marksmanship  (sage)
    [255]  = {0.85, 0.55, 0.20}, -- Survival      (amber)
    -- Mage
    [62]   = {0.40, 0.30, 0.85}, -- Arcane       (arcane purple)
    [63]   = {1.00, 0.40, 0.10}, -- Fire         (flame orange)
    [64]   = {0.45, 0.85, 1.00}, -- Frost        (ice blue)
    -- Monk
    [268]  = {0.30, 0.55, 0.30}, -- Brewmaster   (jade)
    [269]  = {0.00, 1.00, 0.60}, -- Windwalker   (chi green)
    [270]  = {0.30, 0.80, 0.65}, -- Mistweaver   (mist teal)
    -- Paladin
    [65]   = {1.00, 0.85, 0.30}, -- Holy         (gold)
    [66]   = {0.75, 0.75, 0.78}, -- Protection   (silver)
    [70]   = {0.95, 0.20, 0.10}, -- Retribution  (crusader red)
    -- Priest
    [256]  = {0.95, 0.95, 0.85}, -- Discipline   (pale gold)
    [257]  = {1.00, 1.00, 1.00}, -- Holy         (white)
    [258]  = {0.45, 0.20, 0.65}, -- Shadow       (void purple)
    -- Rogue
    [259]  = {0.20, 0.55, 0.30}, -- Assassination (poison green)
    [260]  = {0.95, 0.75, 0.30}, -- Outlaw        (doubloon gold)
    [261]  = {0.40, 0.20, 0.55}, -- Subtlety      (shadow purple)
    -- Shaman
    [262]  = {0.95, 0.50, 0.10}, -- Elemental    (lava orange)
    [263]  = {0.20, 0.45, 0.95}, -- Enhancement  (lightning blue)
    [264]  = {0.20, 0.70, 0.85}, -- Restoration  (water teal)
    -- Warlock
    [265]  = {0.40, 0.80, 0.30}, -- Affliction   (corruption green)
    [266]  = {0.80, 0.20, 0.20}, -- Demonology   (felblood red)
    [267]  = {1.00, 0.50, 0.10}, -- Destruction  (fire orange)
    -- Warrior
    [71]   = {0.78, 0.10, 0.10}, -- Arms         (blood red)
    [72]   = {1.00, 0.85, 0.20}, -- Fury         (rage yellow)
    [73]   = {0.70, 0.50, 0.25}, -- Protection   (shield bronze)
}

-- UnitClass is identity-restricted in 12.1, so it can return a secret string.
local issecretvalue = issecretvalue or function() return false end

local playerClass

local function CachePlayerClass()
    if playerClass then return end
    local _, class = UnitClass("player")
    if class and not issecretvalue(class) then playerClass = class end
end

-- GetSpecialization doesn't exist on this client at all (not just nil-returning);
-- guard the call itself, not just its result.
local hasSpecialization = GetSpecialization ~= nil

local function GetSpecColor()
    local spec = hasSpecialization and GetSpecialization()
    if spec then
        local id = GetSpecializationInfo(spec)
        local c = id and SPEC_COLORS[id]
        if c then return c[1], c[2], c[3] end
    end
    local c = playerClass and RAID_CLASS_COLORS[playerClass]
    if c then return c.r, c.g, c.b end
    return 1, 1, 1
end

local function IsHealer()
    if not hasSpecialization then return false end
    local spec = GetSpecialization()
    if not spec then return false end
    return GetSpecializationRole(spec) == "HEALER"
end

local isHealer = false

local ring = CreateFrame("Frame", "CullCursorRing", UIParent)
ring:SetSize(RING_SIZE, RING_SIZE)
ring:SetFrameStrata(RING_STRATA)
ring:SetFrameLevel(RING_LEVEL)
ring:EnableMouse(false)

local tex = ring:CreateTexture(nil, "OVERLAY")
tex:SetAllPoints()
tex:SetTexture(RING_TEXTURE)
tex:SetBlendMode("ADD")
tex:SetAlpha(RING_ALPHA)

local gcdFrame = CreateFrame("Frame", nil, ring)
gcdFrame:SetSize(GCD_FRAME_SIZE, GCD_FRAME_SIZE)
gcdFrame:SetPoint("CENTER")
gcdFrame:EnableMouse(false)

local gcdSegs = {}
for i = 1, GCD_SEGMENTS do
    local seg = gcdFrame:CreateTexture(nil, "ARTWORK")
    seg:SetAllPoints()
    seg:SetTexture(GCD_SEG_TEXTURE)
    seg:SetRotation(math.rad((i - 1) * (360 / GCD_SEGMENTS)))
    seg:SetVertexColor(GCD_COLOR_R, GCD_COLOR_G, GCD_COLOR_B, GCD_SEG_ALPHA)
    seg:Hide() -- unlit segments stay hidden rather than alpha'd to 0, so /fstack doesn't list all 180 every frame
    gcdSegs[i] = seg
end

local gcdStart, gcdDuration = 0, 0
local lastX, lastY = 0, 0
local moving = false
local wobbleRad = math.rad(WOBBLE_DEGREES)
local wobbleFreq1 = WOBBLE_SPEED * 2 * math.pi
local wobbleFreq2 = WOBBLE_SPEED * WOBBLE_FREQ_RATIO * math.pi
local spinDirection = (math.random() < 0.5) and 1 or -1

local function HideAllGcdSegs()
    for i = 1, GCD_SEGMENTS do
        gcdSegs[i]:Hide()
    end
end

ring:SetScript("OnUpdate", function(self)
    local cx, cy = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    local x, y = cx / scale, cy / scale
    self:ClearAllPoints()
    self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)

    moving = (x ~= lastX or y ~= lastY)
    lastX, lastY = x, y

    local t = GetTime()
    if InCombatLockdown() then
        tex:SetRotation(wobbleRad * (WOBBLE_BLEND * math.sin(t * wobbleFreq1) + (1 - WOBBLE_BLEND) * math.sin(t * wobbleFreq2)))
    elseif IsResting() then
        tex:SetRotation(t * RESTED_SPIN_SPEED * spinDirection)
    else
        tex:SetRotation(0)
    end

    if isHealer and gcdDuration > 0 then
        local progress = (t - gcdStart) / gcdDuration
        if progress >= 1 then
            HideAllGcdSegs()
            gcdDuration = 0
        else
            local lit = math.floor(progress * GCD_SEGMENTS + 0.5)
            for i = 1, GCD_SEGMENTS do
                if i <= lit then
                    gcdSegs[i]:Show()
                else
                    gcdSegs[i]:Hide()
                end
            end
        end
    end
end)

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
ev:RegisterEvent("SPELL_UPDATE_COOLDOWN")
ev:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_SPECIALIZATION_CHANGED" then
        CachePlayerClass()
        local r, g, b = GetSpecColor()
        tex:SetVertexColor(r, g, b, 1)
        isHealer = IsHealer()
    elseif event == "SPELL_UPDATE_COOLDOWN" and isHealer then
        local info = C_Spell.GetSpellCooldown(GCD_SPELL_ID)
        if info and info.duration and info.duration > 0 then
            gcdStart = info.startTime
            gcdDuration = info.duration
        end
    end
end)

table.insert(CullFeatures, {
    module = "Cursor",
    label = "Cursor Ring",
    description = "Spec-colored ring overlay that follows the cursor; wobbles in combat; GCD arc indicator",
})
-- GENERATED, edit src/modules/cursor.lua
