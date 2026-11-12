local _, ns = ...
-- Tower Defense: drawing, input and menus for the game in Game.lua.
--
-- A tower defense dressed in Forever's own art: the faces and towers are the
-- game client's icons; the maps, trait marks and shots are in media\gemwaves.

local HL = ns.GemWaves
local Game = HL.Game
local Arcade, Widgets, Scores, Media, L = ns.Arcade, ns.Widgets, ns.Scores, ns.Media, ns.L

local W, MAP_H = Game.W, Game.H                -- the map, in its own (zoomed out) units
local ZOOM = Game.ZOOM
local SCREEN_W, SCREEN_H = 432, math.floor(MAP_H * ZOOM + 0.5)   -- what it covers on screen
local STRIP_H = 462 - SCREEN_H
-- The table the map is sunk in, Peg'gul's wood (UI\Table.lua): a plate along the top holding
-- the run's readouts (the window grows the playfield by it), a rail down either side, and the
-- tray under the map holding the shop and the controls, each piece cut into the wood.
local PLATE_H = 30
local PIT_SHADE, PIT_ALPHA = 28, 0.85     -- the shadow the wood's edges throw onto the map
local PIT_EDGE, PIT_EDGE_ALPHA = 2, 0.92 -- and hard along the wood itself, hiding the map under the frame's edge
local XP_FILL = "UI-HUD-ExperienceBar-Fill-Experience"
local MAX_FX = 110
local MAX_SPEED = 4     -- the speed button runs 1x, 2x, 4x

local Module = {
    id = "gemwaves",
    nameKey = "HL_NAME",
    descKey = "HL_DESC",
    personalTitleKey = "HL_MEDALS_BY_MAP",   -- the sidebar banner over each map's medals
    defaults = { games = 0, xp = 0, map = "goldshire", difficulty = "easy", auto = false },
    fieldGrow = PLATE_H,              -- the wood plate above the map
    sidePad = ns.Table.SIDE_PAD,      -- and the room either side of the field for the rails
}

------------------------------------------------------------------------
-- Client art, picked at run time: the first of each list this client has.
------------------------------------------------------------------------
local ICONS = "Interface\\Icons\\"
local QUESTION = ICONS .. "INV_Misc_QuestionMark"
local PORTRAIT_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"

-- The check is trusted only if it can find the question mark icon; a client
-- where it can't would otherwise turn every picture into one.
local canCheck
local function Exists(path)
    if canCheck == nil then
        canCheck = GetFileIDFromPath and (GetFileIDFromPath(QUESTION) or GetFileIDFromPath(QUESTION .. ".blp")) and true or false
    end
    if not canCheck then return true end
    return GetFileIDFromPath(path) or GetFileIDFromPath(path .. ".blp")
end

-- the badge each support buff shows on the tower it boosts
local BUFF_BADGES = {
    { "dmg",    "Interface\\Icons\\Spell_Holy_FistOfJustice" },     -- Blessing of Might
    { "rate",   "Interface\\Icons\\Ability_Warrior_BattleShout" },  -- Battle Shout
    { "range",  "Interface\\Icons\\INV_Banner_02" },                -- the Warchief's banner
    { "detect", "Interface\\Icons\\Ability_Hunter_EagleEye" },      -- Lookout
    { "armor",  "Interface\\Icons\\Spell_Holy_HolySmite" },         -- Blessed Weapons
}

local picked = {}
-- The first of these icons the client has. A list among them (an icon with
-- fallbacks of its own, as Data.lua gives some) counts as its entries.
local function Pick(...)
    -- one name or one list, the usual call, is looked up by itself, with no list built
    local one = select("#", ...) == 1 and (...)
    if one and picked[one] then return picked[one] end
    local list = {}
    for i = 1, select("#", ...) do
        local p = select(i, ...)
        if type(p) == "table" then
            for _, q in ipairs(p) do list[#list + 1] = q end
        elseif p then
            list[#list + 1] = p
        end
    end
    local key = table.concat(list, "|")
    if picked[key] then return picked[key] end
    local found
    for i = 1, #list do
        local p = list[i]
        if p then
            if not p:find("\\", 1, true) then p = ICONS .. p end
            if Exists(p) then found = p; break end
        end
    end
    picked[key] = found or QUESTION
    if one then picked[one] = picked[key] end
    return picked[key]
end

local ENEMY_ART = {
    -- the gems: the client's gem icons, each with fallbacks
    ruby = { "INV_Misc_Gem_Ruby_01", "INV_Misc_Gem_Ruby_02", "INV_Misc_Gem_Bloodstone_01" },
    sapphire = { "INV_Misc_Gem_Sapphire_02", "INV_Misc_Gem_Sapphire_01" },
    emerald = { "INV_Misc_Gem_Emerald_02", "INV_Misc_Gem_Emerald_01", "INV_Misc_Gem_Emerald_03" },
    citrine = { "INV_Misc_Gem_Topaz_02", "INV_Misc_Gem_Topaz_01", "INV_Misc_Gem_Opal_02" },
    rosequartz = { "INV_Misc_Gem_Opal_01", "INV_Misc_Gem_Pearl_04", "INV_Misc_Gem_Crystal_02" },
    -- the faceted oval for the black and the zebra: dark facets that keep their shape once tinted
    shadowgem = { "INV_Misc_Gem_01", "INV_Misc_Gem_Amethyst_01", "INV_Misc_Gem_Amethyst_02" },
    diamond = { "INV_Misc_Gem_Diamond_02", "INV_Misc_Gem_Diamond_01", "INV_Misc_Gem_Crystal_02" },
    onyx = { "INV_Misc_Gem_03", "INV_Misc_Gem_Pearl_04", "INV_Misc_Gem_Crystal_02" },
    thorium = { "INV_Ore_Thorium_01", "INV_Ingot_Thorium", "INV_Ore_Mithril_02", "INV_Misc_Gem_Stone_01" },
    prismatic = { "INV_Misc_Gem_Variety_02", "INV_Misc_Gem_Variety_01", "INV_Misc_Gem_Opal_02" },
    geode = { "INV_Misc_Gem_Stone_01", "INV_Stone_15", "INV_Stone_05" },
    ogrelord = { "Spell_Shadow_SummonInfernal", "Spell_Fire_Fire", "INV_Misc_MonsterHead_01" },   -- the Infernal
    whelp = { "INV_Misc_Head_Dragon_Black", "INV_Misc_Head_Dragon_01", "Ability_Hunter_Pet_DragonHawk" },
    drake = { "Ability_Mount_Drake_Proto", "Ability_Mount_BlackDragon", "INV_Misc_Head_Dragon_01" },
    dragon = { "Ability_Mount_BlackDragon", "INV_Misc_Head_Dragon_Black", "Spell_Shadow_DeathScream" },
    -- the Dark Iron Steamtank: a siege engine where the client has one, else gears
    steamtank = { "Ability_Vehicle_SiegeEngineCharge", "Ability_Vehicle_SiegeEngineCannon", "INV_Misc_Gear_08", "INV_Gizmo_02" },
    -- Onyxia: the Head of Onyxia, as every Alliance and Horde hero brought it home
    onyxia = { "INV_Misc_Head_Dragon_01", "Achievement_Boss_Onyxia", "INV_Misc_Head_Dragon_Black" },
}
-- Each gem in its own colour: the icon drained of its own colour and
-- tinted (`tint`), or striped dark to light (`stripe`, the onyx), or left as
-- it is (the many-coloured prismatic and the stone geode). `rim`: the ring
-- round it, so a crowd reads at a glance. `shine`: how much of its colour is
-- added back over it (PaintCreature), so the bright gems look like candy,
-- not tinted glass; `sheen`, that added colour when it isn't the tint (the
-- shadowgem's pale glints). The black and the white are kept off pure black
-- and white, or their facets go and they read as plain dots.
local GEM = {
    { tint = { 1, 0.18, 0.15 }, shine = 0.9 },                      -- ruby
    { tint = { 0.2, 0.55, 1 }, shine = 0.8 },                       -- sapphire
    { tint = { 0.16, 0.66, 0.18 }, shine = 0.35, rim = { 0.25, 1, 0.25 } },   -- emerald: dimmer than the rest, ring unchanged
    { tint = { 1, 0.88, 0.15 }, shine = 0.6 },                      -- citrine
    { tint = { 1, 0.42, 0.75 }, shine = 0.7 },                      -- opal
    { tint = { 0.34, 0.31, 0.4 }, shine = 0.2, sheen = { 0.85, 0.8, 1 }, rim = { 0.32, 0.28, 0.4 } },   -- shadowgem
    { tint = { 0.86, 0.92, 1 }, shine = 0.12, rim = { 0.85, 0.93, 1 } },   -- diamond
    { stripe = true, rim = { 0.6, 0.6, 0.6 } },                     -- onyx: black and white
    { tint = { 0.68, 0.72, 0.78 }, rim = { 0.45, 0.48, 0.55 } },    -- thorium: lead
    { rim = { 0.85, 0.55, 1 }, shine = 0.35 },                      -- prismatic: rainbow
    { rim = { 0.7, 0.45, 0.22 } },                                  -- geode: ceramic
}
local LAYER_RIM = {}
for i, g in ipairs(GEM) do LAYER_RIM[i] = g.rim or g.tint end
-- sizes: Shadowgem, Diamond, Onyx and Thorium the small ones
local LAYER_SIZE = { 25, 27, 28, 30, 31, 23, 23, 24, 24, 31, 31 }

-- Paint `tex` as creature `key`: a gem in its colour, times `mul` (a frozen
-- or burning tint), or an elite's face as it is. `shine` (optional): the same
-- icon added over it in its colour, shown for the gems that have a GEM.shine.
local function PaintCreature(tex, key, layer, mul, shine)
    local g = layer and GEM[layer]
    local mr, mg, mb = 1, 1, 1
    if mul then mr, mg, mb = mul[1], mul[2], mul[3] end
    if shine then
        local k = g and g.shine
        shine:SetShown(k ~= nil)
        if k then
            local c = g.sheen or g.tint or { 1, 1, 1 }
            shine:SetDesaturated(g.tint ~= nil)
            shine:SetVertexColor(c[1] * mr * k, c[2] * mg * k, c[3] * mb * k)
        end
    end
    tex:SetDesaturated(g and (g.tint or g.stripe) and true or false)
    if g and g.stripe then
        -- dark to light, top to bottom; a client without gradients gets grey
        local ok = CreateColor and pcall(tex.SetGradient, tex, "VERTICAL",
            CreateColor(0.12 * mr, 0.12 * mg, 0.12 * mb, 1), CreateColor(mr, mg, mb, 1))
        if not ok then tex:SetVertexColor(0.55 * mr, 0.55 * mg, 0.55 * mb) end
    elseif g and g.tint then
        tex:SetVertexColor(g.tint[1] * mr, g.tint[2] * mg, g.tint[3] * mb)
    else
        tex:SetVertexColor(mr, mg, mb)
    end
end
local ENEMY_BAND = 200          -- frame levels the creatures are spread over, the leader on top
local ENEMY_BUILDS = 6          -- creature pieces built from nothing in one frame, at most
local ENEMY_SPARE = 24          -- built ahead during a wave, one a frame
local STEEL = { 0.78, 0.82, 0.9 }
local GOLD = { 1, 0.82, 0 }
local SMOKE = { 1, 1, 1 }             -- the haze over a stealthed gem (grey in the art)
local HAZE_SIZE, HAZE_RISE = 1.67, 0.25   -- x the ring: haze square (its disc fits the gem), lift above the gem's centre

-- A stealthed gem's haze: a faint grey veil over the gem trailing wisps off its top,
-- drifting gently by the client (no Lua per frame). Returns the texture and its drift.
local function MakeSmoke(parent, sub)
    local t = parent:CreateTexture(nil, "ARTWORK", nil, sub)
    t:SetTexture(Media.Tex("gemwaves/mark_haze"))
    t:SetVertexColor(SMOKE[1], SMOKE[2], SMOKE[3], 1)
    local g = t:CreateAnimationGroup()
    g:SetLooping("BOUNCE")
    local bob = g:CreateAnimation("Translation")
    bob:SetOffset(0, 1.5); bob:SetDuration(2.6); bob:SetSmoothing("IN_OUT")
    return t, g
end
local BRONZE = { 0.62, 0.47, 0.25 }
local RED = { 1, 0.25, 0.2 }
local GREEN = { 0.3, 1, 0.4 }
local ICE = { 0.55, 0.85, 1 }
local FLAME = { 1, 0.5, 0.12 }
local SHADOW = { 0.7, 0.4, 1 }
local STORM = { 0.75, 0.88, 1 }
local NATURE = { 0.55, 0.9, 0.4 }
local HOLY = { 1, 0.88, 0.5 }

local SMOKE = { 0.13, 0.11, 0.1 }
-- Blizzard's own four-point sparkle, the one a finished cooldown flashes
local STAR = "Interface\\Cooldown\\star4"
-- a tower drawn this much past its old 30 across, as its footprint grew (Game.TOWER_R 12 -> 15)
local PIECE = 4 / 3
local TOWER_RING_SIZE = 37 * PIECE


-- Round masks are mask textures, the way the arcade's own cards are cut;
-- a texture's crop must be set before the mask goes on.
local maskFile
local function MaskFile()
    if not maskFile then maskFile = Exists(PORTRAIT_MASK) and PORTRAIT_MASK or Media.Tex("dot") end
    return maskFile
end

local function Round(tex, crop)
    if crop ~= false then tex:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
    local m = tex:GetParent():CreateMaskTexture()
    m:SetTexture(MaskFile(), "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    m:SetAllPoints(tex)
    tex:AddMaskTexture(m)
    return tex
end

-- the Death Knight's aim arrowhead: stripes, length along the heading, width at the base
local CHEV = { N = 6, LEN = 7, W = 11 }
local Place = Media.Place

local function Friz()
    local f = Media.FontFile()
    return (f == "Fonts\\ARKai_T.ttf" or f == "Fonts\\FRIZQT___CYR.TTF") and f or "Fonts\\FRIZQT__.TTF"
end

-- A soft blob from the arcade's glow texture, tinted.
local function Blob(parent, layer, sub, x, y, size, color, alpha, add)
    local t = parent:CreateTexture(nil, layer, nil, sub)
    t:SetTexture(Media.Tex("glow"))
    if add then t:SetBlendMode("ADD") end
    t:SetVertexColor(color[1], color[2], color[3], alpha or 1)
    t:SetSize(size, size)
    Place(t, x, y)
    return t
end

local function Shade(c, f) return { math.min(1, c[1] * f), math.min(1, c[2] * f), math.min(1, c[3] * f) } end

-- A tower's level as an item quality, the colours every player already reads:
-- uncommon for its first upgrades, rare from three, epic once a path reaches
-- its third tier, legendary at the fourth. Nil while unupgraded.
local QUALITY = {
    { 0.12, 1, 0 },          -- uncommon
    { 0, 0.44, 0.87 },       -- rare
    { 0.5, 0.1, 0.78 },      -- epic: deep purple
    { 1, 0.5, 0 },           -- legendary
}
function HL.Quality(t)
    local n, top = t.a + t.b, math.max(t.a, t.b)
    if n == 0 then return nil, 0 end
    local rank = (top == 4 and 4) or (top == 3 and 3) or (n >= 3 and 2) or 1
    return QUALITY[rank], rank
end

-- Each path tints its tower's shots once it has an upgrade or two.
local TINT = {
    hunter = { nil, { 0.7, 1, 0.55 } },                         -- Survival: green-fletched
    frost = { { 0.88, 0.97, 1 }, { 0.4, 0.68, 1 } },            -- Frost: white; Ice: deep blue
    warrior = { { 1, 0.55, 0.35 }, { 0.85, 0.92, 1 } },         -- Fury: blood-hot steel; Arms: bright steel
    rogue = { { 1, 0.85, 0.4 }, { 0.75, 0.6, 1 } },             -- Combat: polished; Subtlety: shadowed
    fire = { { 1, 0.35, 0.08 }, { 1, 0.75, 0.2 } },             -- deep flame; white-hot
    engineer = { { 1, 0.6, 0.25 }, { 0.55, 0.8, 1 } },          -- goblin powder; gnomish blue
    druid = { { 0.75, 1, 0.4 }, { 0.6, 1, 0.5 } },               -- glue, in its greens
    deathknight = { { 0.5, 1, 0.4 }, { 0.6, 0.88, 1 } },         -- Unholy green; Frost blue
}
function HL.ShotTint(sh)
    if (sh.power or 0) < 1 or not sh.key then return nil end
    local tints = TINT[sh.key]
    return tints and tints[sh.path or 1]
end

-- a long soft stroke (the arcade's dot, stretched and turned)
local function Stroke(parent, layer, sub, x, y, len, thick, angle, c, a)
    local t = parent:CreateTexture(nil, layer, nil, sub)
    t:SetTexture(Media.Tex("dot"))
    t:SetVertexColor(c[1], c[2], c[3], a or 1)
    t:SetSize(len, thick)
    t:SetPoint("CENTER", parent, "TOPLEFT", x, -y)
    t:SetRotation(angle)
    return t
end

------------------------------------------------------------------------
-- Sound: Tower Defense's own short pops (media\gemwaves), and the game's kits
------------------------------------------------------------------------
local lastSound = {}
local function Kit(...)
    for i = 1, select("#", ...) do
        local id = SOUNDKIT and SOUNDKIT[select(i, ...)]
        if id then PlaySound(id, "SFX"); return true end
    end
end
local function Sound(name, gap)
    if ns.db and ns.db.mute then return end
    local now = GetTime()
    if now - (lastSound[name] or 0) < (gap or 0.08) then return end
    lastSound[name] = now
    if name == "pop" then       -- one light tick (with a little wood under it) in seven pitches
        Media.Play("gemwaves/pop" .. math.random(7))
    elseif name == "whip" then Media.Play("gemwaves/whip")
    elseif name == "whip_sniper" then Media.Play("gemwaves/whip_sniper")      -- 75% quieter
    elseif name == "whip_hunter" then Media.Play("gemwaves/whip_hunter")      -- 25% quieter
    elseif name == "zap" then Media.Play("gemwaves/zap")
    elseif name == "zap_shaman" then Media.Play("gemwaves/zap_shaman")        -- 35% quieter
    elseif name == "slash" then Media.Play("gemwaves/slash")
    elseif name == "slash_rogue" then Media.Play("gemwaves/slash_rogue")      -- 25% quieter
    elseif name == "frost" then Media.Play("gemwaves/frost")
    elseif name == "shadow" then Media.Play("gemwaves/shadow")
    elseif name == "boom" then Media.Play("gemwaves/boom")
    elseif name == "boom_warrior" then Media.Play("gemwaves/boom_warrior")    -- the Warrior's Thunderclap, barely there
    elseif name == "boom_bomb" then Media.Play("gemwaves/boom_bomb")          -- 50% quieter
    elseif name == "fire_launch" then Media.Play("gemwaves/fire_launch")      -- the Fire Mage's own, soft
    elseif name == "fire_burst" then Media.Play("gemwaves/fire_burst")
    elseif name == "coin" then      -- Classic's money-loot clink (sound/interface/lootcoinsmall)
        -- the client's file by its FileDataID, else its kit; our copy of the same file last
        if not (PlaySoundFile and PlaySoundFile(567428, "SFX")) and not Kit("LOOT_WINDOW_COIN_SOUND") then
            Media.Play("gemwaves/coin")
        end
    elseif name == "power" then Media.Play("gemwaves/power")     -- a tier-4 power: Peg'gul's enchanted-peg pop
    elseif name == "place" then Kit("IG_ABILITY_ICON_DROP", "IG_MAINMENU_OPTION_CHECKBOX_ON")
    elseif name == "click" then Kit("IG_MAINMENU_OPTION")
    elseif name == "wave" then Kit("IG_QUEST_LIST_OPEN", "IG_MAINMENU_OPTION")
    elseif name == "clear" then Kit("IG_QUEST_LIST_COMPLETE")
    elseif name == "leak" then      -- the client's own sound where it has one; ours otherwise
        if not Kit("IG_MAINMENU_OPTION_CHECKBOX_OFF") then Media.Play("sounds/drop") end
    elseif name == "over" then
        Media.Play("sounds/gameover")      -- a short falling run on Peg'gul's wood and gem taps
    end
end

-- A regrowing gem wears Rejuvenation: a few green motes rising up its sides
-- and going out, as the heal over time looks on a player. The client runs
-- them (no Lua a frame); each mote waits its turn in a shared loop, so about
-- two are up at once. Odd ones rise behind the gem, even ones in front.
local REJUV = {          -- start delay, rise time, side (-1 left), art
    { 0, 1.2, -1, STAR }, { 0.4, 1.0, 1, "glow" }, { 0.8, 1.2, 1, STAR }, { 1.2, 1.0, -1, "glow" },
    { 1.6, 0.7, 1, STAR }, { 2.0, 0.4, -1, "glow" },
}
local REJUV_LOOP = 2.4
local REJUV_STAR = { 0.7, 1, 0.55 }
local REJUV_DOT = { 0.4, 1, 0.3 }

local function MakeRejuv(parent, anchor)
    local r = {}
    for i, m in ipairs(REJUV) do
        local t = parent:CreateTexture(nil, i % 2 == 1 and "BORDER" or "OVERLAY", nil, i % 2 == 1 and 4 or 0)
        t:SetTexture(m[4] == STAR and STAR or Media.Tex(m[4]))
        t:SetBlendMode("ADD")
        t:SetAlpha(0)
        t:Hide()
        local g = t:CreateAnimationGroup()
        g:SetLooping("REPEAT")
        local d, rise = m[1], m[2]
        local rest = REJUV_LOOP - d - rise
        local up = g:CreateAnimation("Translation")
        up:SetStartDelay(d); up:SetDuration(rise); up:SetEndDelay(rest)
        up:SetSmoothing("OUT")
        local on = g:CreateAnimation("Alpha")
        on:SetFromAlpha(0); on:SetToAlpha(1)
        on:SetStartDelay(d); on:SetDuration(rise * 0.3)
        local off = g:CreateAnimation("Alpha")
        off:SetFromAlpha(1); off:SetToAlpha(0)
        off:SetStartDelay(d + rise * 0.3); off:SetDuration(rise * 0.7); off:SetEndDelay(rest)
        r[i] = { tex = t, group = g, up = up }
    end
    -- placed for a gem `size` across; `faint` for a stealthed one
    function r.Show(size, faint)
        for i, m in ipairs(REJUV) do
            local p = r[i]
            local star = m[4] == STAR
            local side = size * (star and 0.5 or 0.34)
            local c = star and REJUV_STAR or REJUV_DOT
            p.group:Stop()
            p.tex:SetSize(side, side)
            p.tex:SetVertexColor(c[1], c[2], c[3], faint and 0.7 or 1)
            p.tex:ClearAllPoints()
            p.tex:SetPoint("CENTER", anchor, "CENTER", m[3] * size * (0.3 + 0.06 * (i % 2)), -size * 0.25)
            -- up past the top, drifting a little in toward the middle
            p.up:SetOffset(-m[3] * size * 0.12, size * 0.8)
            p.tex:Show()
            p.group:Play()
        end
        r.on = true
    end
    function r.Hide()
        if not r.on then return end
        r.on = false
        for i = 1, #REJUV do r[i].group:Stop(); r[i].tex:Hide() end
    end
    return r
end

------------------------------------------------------------------------
-- Glossary: the guide's drawn pages, each gem and elite in small and
-- the trait marks round a ruby, painted as the map paints them (Dress)
------------------------------------------------------------------------
local Glossary = {}

-- one creature, centred at x, y down from the holder's top left; `trait`: "a",
-- "f", "s" or "r" for that mark round it
function Glossary.Token(f, key, x, y, trait, size)
    local layer = HL.LAYERS_BY_KEY[key]
    size = size or (layer and LAYER_SIZE[layer]) or 30
    local art = Pick(unpack(ENEMY_ART[key]))
    local function Tex(draw, sub, file, side)
        local t = f:CreateTexture(nil, draw, nil, sub)
        if file then t:SetTexture(file) end
        t:SetSize(side, side)
        t:SetPoint("CENTER", f, "TOPLEFT", x, -y)
        return t
    end
    local ring = math.max(size + 6, (size + 3) / 0.88)
    local edge = Tex("ARTWORK", 0, Media.Tex("dot"), ring + 3)
    edge:SetVertexColor(0, 0, 0, 1)
    local icon = Tex("ARTWORK", 1, art, size)
    icon:SetTexCoord(0.15, 0.85, 0.15, 0.85)
    Round(icon, false)
    local shine = Tex("ARTWORK", 2, art, size)
    shine:SetBlendMode("ADD")
    shine:SetTexCoord(0.15, 0.85, 0.15, 0.85)
    Round(shine, false)
    PaintCreature(icon, key, layer, nil, shine)
    if layer and GEM[layer].shine then
        local gloss = f:CreateTexture(nil, "ARTWORK", nil, 3)
        gloss:SetTexture(Media.Tex("glow"))
        gloss:SetBlendMode("ADD")
        gloss:SetSize(size * 0.5, size * 0.4)
        gloss:SetPoint("CENTER", f, "TOPLEFT", x - size * 0.17, -y + size * 0.2)
    end
    local rim = Tex("ARTWORK", 2, Media.Tex("ring"), ring)
    local c = layer and LAYER_RIM[layer] or RED
    rim:SetVertexColor(c[1], c[2], c[3], 1)
    if trait == "a" or trait == "f" then
        local band = Tex("ARTWORK", 4, Media.Tex("gemwaves/mark_plate"), ring + 10)
        local s = trait == "f" and GOLD or STEEL
        band:SetVertexColor(s[1], s[2], s[3])
    elseif trait == "s" then
        local t, g = MakeSmoke(f, 5)
        t:SetSize(ring * HAZE_SIZE, ring * HAZE_SIZE)
        t:SetPoint("CENTER", f, "TOPLEFT", x, -y + ring * HAZE_RISE)
        g:Play()
        icon:SetAlpha(0.4); edge:SetAlpha(0.4); rim:SetAlpha(0.4); shine:SetAlpha(0.4)
    elseif trait == "r" then
        MakeRejuv(f, icon).Show(size)
    end
end

-- creatures in a grid, `cols` across, each with its name beside it
function Glossary.Grid(f, width, keys, cols, size)
    local cell, row = width / cols, 40
    for i, key in ipairs(keys) do
        local col, line = (i - 1) % cols, math.floor((i - 1) / cols)
        local x, y = col * cell + 20, line * row + 20
        Glossary.Token(f, key, x, y, nil, size)
        local name = Widgets.Text(f, 11, "white")
        name:SetPoint("LEFT", f, "TOPLEFT", x + 22, -y)
        name:SetText(L["HL_E_" .. key:upper()])
        local layer = HL.LAYERS_BY_KEY[key]
        local c = layer and LAYER_RIM[layer] or GOLD
        -- lifted toward white so the dark gems' names still read
        name:SetTextColor(0.6 * c[1] + 0.4, 0.6 * c[2] + 0.4, 0.6 * c[3] + 0.4)
    end
end

function Glossary.Gems(f, width)
    local keys = {}
    for i, def in ipairs(HL.LAYERS) do keys[i] = def.key end
    Glossary.Grid(f, width, keys, 3)
end

function Glossary.Elites(f, width)
    Glossary.Grid(f, width, { "ogrelord", "whelp", "drake", "dragon", "steamtank", "onyxia" }, 2, 30)
end

function Glossary.Marks(f, width)
    for i, m in ipairs({ { "a", "ARMOR" }, { "f", "FORTIFIED" }, { "s", "STEALTH" }, { "r", "REGROW" } }) do
        local y = (i - 1) * 48 + 24
        Glossary.Token(f, "ruby", 24, y, m[1])
        local name = Widgets.Text(f, 12, "gold")
        name:SetPoint("TOPLEFT", f, "TOPLEFT", 58, -y + 14)
        name:SetText(L["HL_MARK_" .. m[2]])
        local desc = Widgets.Text(f, 11, "gray")
        desc:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -2)
        desc:SetWidth(width - 60)
        desc:SetJustifyH("LEFT")
        desc:SetText(L["HL_MARK_" .. m[2] .. "_DESC"])
    end
end

function Glossary.Pages()
    return {
        { L.HL_GLOSSARY_GEMS_TITLE, L.HL_GLOSSARY_GEMS, draw = Glossary.Gems },
        { L.HL_GLOSSARY_ELITES_TITLE, L.HL_GLOSSARY_ELITES, draw = Glossary.Elites },
        { L.HL_GLOSSARY_MARKS_TITLE, L.HL_GLOSSARY_MARKS, draw = Glossary.Marks },
    }
end

------------------------------------------------------------------------
-- Progress: experience, unlocks, maps won, the saved run
------------------------------------------------------------------------
function Module:Settings()
    local s = Arcade.Settings(self)
    if type(s.won) ~= "table" then s.won = {} end
    if not HL.MAP_BY_KEY[s.map] then s.map = "goldshire" end
    if not HL.DIFF_BY_KEY[s.difficulty] then s.difficulty = "easy" end
    if type(s.records) ~= "table" then s.records = {} end
    s.xp = tonumber(s.xp) or 0
    return s
end

function Module:MapUnlocked(map)
    if map.index == 1 then return true end
    local won = self:Settings().won
    -- a map once won stays open, even if the maps have been reordered since
    if next(won[map.key] or {}) ~= nil then return true end
    local before = HL.MAPS[map.index - 1]
    return next(won[before.key] or {}) ~= nil
end

-- Which towers and tier 3s the experience so far has opened; written into
-- the same tables the running game holds, so an unlock counts at once.
function Module:Unlocks()
    self.unlocked = self.unlocked or {}
    self.t3 = self.t3 or {}
    local xp = self:Settings().xp
    for _, def in ipairs(HL.TOWERS) do
        self.unlocked[def.key] = xp >= def.xp or nil
        self.t3[def.key] = xp >= def.t3 or nil
    end
    return self.unlocked, self.t3
end

------------------------------------------------------------------------
-- Records: medals, nothing else. A run is won or lost; each map has a medal
-- for each difficulty won, and the one number kept -- and shared with the
-- guild -- is the total, out of every map and difficulty there is.
------------------------------------------------------------------------
local MEDALS_BUCKET = "medals"

function Module:Bucket() return MEDALS_BUCKET end

-- s.records[map] = { medals = { [diff] = true } }
function Module:Record(mapKey)
    local s = self:Settings()
    s.records = s.records or {}
    s.records[mapKey] = s.records[mapKey] or { medals = {} }
    s.records[mapKey].medals = s.records[mapKey].medals or {}
    return s.records[mapKey]
end

function Module:Medals(mapKey)
    local n = 0
    for _, d in ipairs(HL.DIFFICULTIES) do
        if self:Record(mapKey).medals[d.key] then n = n + 1 end
    end
    return n
end

-- A medal for each difficulty, lit when won: copper, silver, gold.
local MEDAL = { easy = "INV_Misc_Coin_05", medium = "INV_Misc_Coin_03", hard = "INV_Misc_Coin_01" }
function Module:MedalIcons(mapKey, size)
    local rec, parts = self:Record(mapKey), {}
    for _, d in ipairs(HL.DIFFICULTIES) do
        local path = Pick(MEDAL[d.key])
        local tint = rec.medals[d.key] and "255:255:255" or "70:70:70"
        parts[#parts + 1] = ("|T%s:%d:%d:0:0:64:64:5:59:5:59:%s|t"):format(path, size or 14, size or 14, tint)
    end
    return table.concat(parts, " ")
end

function Module:MedalTotal() return #HL.MAPS * #HL.DIFFICULTIES end

function Module:BestScore()
    local n = 0
    for _, m in ipairs(HL.MAPS) do n = n + self:Medals(m.key) end
    return n
end

-- The card's record: the medal line, as big as another card's "Best".
function Module:BestParts()
    return L.HL_MEDALS:format(self:BestScore(), self:MedalTotal()), nil
end

function Module:BestText()
    return L.HL_MEDALS:format(self:BestScore(), self:MedalTotal())
end

-- A medal total as an item quality: grey junk at the start, then white,
-- green, blue and purple as it climbs; legendary orange only for every medal.
local TOTAL_QUALITY = {
    { 0.2, "ff9d9d9d" }, { 0.4, "ffffffff" }, { 0.6, "ff1eff00" }, { 0.8, "ff0070dd" }, { 1, "ffa335ee" },
}
function Module:MedalColor(n)
    local all = self:MedalTotal()
    if n >= all then return "ffff8000" end
    local share = n / all
    for _, q in ipairs(TOTAL_QUALITY) do
        if share < q[1] then return q[2] end
    end
    return "ffa335ee"
end

-- How the total reads in the lists: "7 medals" (short: "7"), in its quality.
function Module:FormatScore(score, entry, compact)
    local n = tonumber(score) or 0
    return "|c" .. self:MedalColor(n) .. (compact and L.HL_MEDAL_SHORT or L.HL_MEDAL_COUNT):format(n) .. "|r"
end

-- The sidebar's own section: each map with its three medals, lit for the
-- difficulties won. The total heads the sidebar, so it isn't repeated here.
function Module:BuildPersonal(panel, width)
    self.personalHeight = 10 + #HL.MAPS * 14     -- the window places the guild's records under it
    panel.rows = {}
    for i, map in ipairs(HL.MAPS) do
        local y = -8 - (i - 1) * 14
        local name = Widgets.Text(panel, 10, "white")
        name:SetPoint("TOPLEFT", 10, y)
        name:SetJustifyH("LEFT")
        local medals = Widgets.Text(panel, 10, "white")
        medals:SetPoint("TOPRIGHT", -10, y + 1)
        panel.rows[i] = { map = map, name = name, medals = medals }
    end
end

function Module:RefreshPersonal(panel)
    for _, r in ipairs(panel.rows) do
        local open = self:MapUnlocked(r.map)
        r.name:SetText((open and "" or "|cff777777") .. L["HL_MAP_" .. r.map.key:upper()] .. (open and "" or "|r"))
        r.medals:SetText(self:MedalIcons(r.map.key, 12))
    end
end

-- The list holds one entry, the total, kept in step with the medals; a rise
-- goes to the guild. Returns true when the total went up.
function Module:SyncMedals()
    local total = self:BestScore()
    local list = Scores.List(self.id, MEDALS_BUCKET)
    local had = list[1] and list[1].score or 0
    if had == total and #list <= 1 then return false end
    wipe(list)
    if total > 0 then Scores.Record(self.id, MEDALS_BUCKET, { score = total }) end
    return total > had
end

-- A won run earns its medal.
function Module:NoteRun(mapKey, diffKey, won)
    if won then self:Record(mapKey).medals[diffKey] = true end
end

function Module:AddXP(amount)
    if amount <= 0 then return end
    amount = math.floor(amount * 1.375 + 0.5)   -- +37.5% experience on everything earned (+10%, then +25%)
    local s = self:Settings()
    local before = {}
    for _, def in ipairs(HL.TOWERS) do before[def.key] = { s.xp >= def.xp, s.xp >= def.t3 } end
    s.xp = s.xp + amount
    self:Unlocks()
    for _, def in ipairs(HL.TOWERS) do
        local name = L["HL_T_" .. def.key:upper()]
        if not before[def.key][1] and s.xp >= def.xp then
            self:FloatText(W / 2, MAP_H / 2 + 30, L.HL_UNLOCKED:format(name), 16, GREEN, 30, 2.6)
        elseif not before[def.key][2] and s.xp >= def.t3 then
            self:FloatText(W / 2, MAP_H / 2 + 50, L.HL_UNLOCKED:format(name .. " III"), 14, GREEN, 30, 2.6)
        end
    end
    self:RefreshShop()
end

-- Clearing (Main.lua): history is the medals, records and play count (the
-- run lists go with the arcade's high scores); progress is experience, the
-- maps opened, and any saved run, since its towers may no longer be unlocked.
function Module:ClearHistory()
    local s = self:Settings()
    s.records, s.games = {}, 0
end

function Module:ClearProgress()
    local s = self:Settings()
    s.xp, s.won, s.save = 0, {}, nil
    s.map = "goldshire"
    self:Unlocks()
end

-- A run is kept only between waves, so Continue starts the wave it was on.
function Module:SaveRun()
    local g = self.game
    if not self.running or not g then return end
    local state = g.state == "PAUSED" and g.resumeState or g.state
    if state == "BUILD" then self:Settings().save = g:Snapshot() end
end

------------------------------------------------------------------------
-- Build
------------------------------------------------------------------------
function Module:Build(container)
    self.container = container
    self.fx, self.fxFree = {}, {}
    self.eVis, self.tVis, self.sVis = {}, {}, {}
    self.frameNo = 0
    self.speed = 1
    self.mapFrames = {}

    local world = CreateFrame("Frame", nil, container)
    world:SetSize(W, MAP_H)
    world:SetScale(ZOOM)
    world:SetPoint("TOPLEFT", 0, -PLATE_H / ZOOM)      -- (offsets are in its own, zoomed units)
    world:SetClipsChildren(true)
    self.world = world

    local base = world:CreateTexture(nil, "BACKGROUND", nil, -8)
    base:SetAllPoints()
    self.groundBase = base

    local function Layer(level)
        local f = CreateFrame("Frame", nil, world)
        f:SetAllPoints()
        f:SetFrameLevel(world:GetFrameLevel() + level)
        return f
    end
    self.roadLayer = Layer(1)
    self.pitLayer = Layer(2)                   -- the wood's shadows on the map, over the roads, under the towers
    self.towerLayer = Layer(3)
    self.enemyLayer = Layer(4)                 -- each creature a level of its own above it
    self.shotLayer = Layer(ENEMY_BAND + 10)
    self.fxLayer = Layer(ENEMY_BAND + 11)
    self.ghostLayer = Layer(ENEMY_BAND + 12)
    -- the plates along the top are read, not part of the map: full size, over it
    local hudLayer = CreateFrame("Frame", nil, container)
    hudLayer:SetAllPoints(world)
    hudLayer:SetFrameLevel(world:GetFrameLevel() + ENEMY_BAND + 13)
    self.hudLayer = hudLayer
    self:BuildTable(container)

    -- the range: a faint disc out to exactly the tower's reach
    local rangeFill = self.ghostLayer:CreateTexture(nil, "BACKGROUND")
    rangeFill:SetColorTexture(1, 1, 1, 1)
    Round(rangeFill, false)
    rangeFill:Hide()
    self.rangeFill = rangeFill

    -- the ground a mortar shells
    local zoneFill = self.ghostLayer:CreateTexture(nil, "BACKGROUND")
    zoneFill:SetColorTexture(1, 1, 1, 1)
    Round(zoneFill, false)
    zoneFill:Hide()
    self.zoneFill = zoneFill

    local ghost = self.ghostLayer:CreateTexture(nil, "ARTWORK")
    ghost:SetSize(26 * PIECE, 26 * PIECE)
    Round(ghost)
    ghost:Hide()
    self.ghost = ghost

    -- creatures
    local enemyLayer = self.enemyLayer
    local ROOT_SCALE, ROOT_ALPHA = 0.85, 0.85     -- the Druid's roots: soft cartoon vines, kept modest
    self.enemyPool = Media.Pool(function()
        local v = { d = {} }        -- d: how Dress last left each piece
        v.frame = CreateFrame("Frame", nil, enemyLayer)
        v.frame:SetAllPoints(enemyLayer)
        local enemyLayer = v.frame
        v.shadow = enemyLayer:CreateTexture(nil, "BACKGROUND")
        v.shadow:SetTexture(Media.Tex("glow"))
        v.shadow:SetVertexColor(0, 0, 0, 0.55)
        v.icon = enemyLayer:CreateTexture(nil, "ARTWORK", nil, 1)
        -- zoomed in 20% past the usual crop, so the face fills the circle and
        -- reads at small window sizes (the crop must come before the mask)
        v.icon:SetTexCoord(0.15, 0.85, 0.15, 0.85)
        Round(v.icon, false)
        v.shadow:SetPoint("CENTER", v.icon, "CENTER", 2, -3)
        -- a gem's colour added back over it, and a gloss at its top left: bright and cartoony
        v.shine = enemyLayer:CreateTexture(nil, "ARTWORK", nil, 2)
        v.shine:SetBlendMode("ADD")
        v.shine:SetTexCoord(0.15, 0.85, 0.15, 0.85)
        v.shine:SetAllPoints(v.icon)
        Round(v.shine, false)
        v.gloss = enemyLayer:CreateTexture(nil, "ARTWORK", nil, 3)
        v.gloss:SetTexture(Media.Tex("glow"))
        v.gloss:SetBlendMode("ADD")
        -- a thin black edge round the rim, so gems piled together stay apart
        v.edge = enemyLayer:CreateTexture(nil, "ARTWORK", nil, 0)
        v.edge:SetTexture(Media.Tex("dot"))
        v.edge:SetVertexColor(0, 0, 0, 1)
        v.edge:SetPoint("CENTER", v.icon)
        v.rim = enemyLayer:CreateTexture(nil, "ARTWORK", nil, 2)
        v.rim:SetTexture(Media.Tex("ring"))
        v.rim:SetPoint("CENTER", v.icon)
        -- the trait marks: armour a riveted band over
        -- the rim, stealth smoke drifting round it, regrowing Rejuvenation's
        -- motes (MakeRejuv, built the first time this creature regrows)
        v.armor = enemyLayer:CreateTexture(nil, "ARTWORK", nil, 4)
        v.armor:SetTexture(Media.Tex("gemwaves/mark_plate"))
        v.armor:SetVertexColor(STEEL[1], STEEL[2], STEEL[3])
        v.armor:SetPoint("CENTER", v.icon)
        v.smoke, v.drift = MakeSmoke(enemyLayer, 5)
        v.smoke:Hide()
        v.hpBg = enemyLayer:CreateTexture(nil, "OVERLAY", nil, 1)
        v.hpBg:SetColorTexture(0, 0, 0, 0.75)
        v.hpBg:SetSize(54, 6)
        v.hpBg:SetPoint("TOP", v.icon, "BOTTOM", 0, -2)
        v.hp = enemyLayer:CreateTexture(nil, "OVERLAY", nil, 2)
        v.hp:SetColorTexture(0.9, 0.15, 0.1)
        v.hp:SetHeight(4)
        v.hp:SetPoint("LEFT", v.hpBg, "LEFT", 1, 0)
        -- the Druid's roots: a dark tangle round the
        -- gem's feet, half behind it and half over its lower rim, a vein down
        -- each root and a glow under them in the colour of the Dot upgrades.
        -- Built the first time this creature is glued (most never are)
        v.roots = {}
        v.MakeRoots = function()
            local function Part(art, layer, sub, add)
                local t = enemyLayer:CreateTexture(nil, layer, nil, sub)
                t:SetTexture(Media.Tex("gemwaves/" .. art))
                if add then t:SetBlendMode("ADD") else t:SetAlpha(ROOT_ALPHA) end
                t:Hide()
                v.roots[#v.roots + 1] = t
                return t
            end
            v.rootGlow = Part("roots_glow", "BORDER", 1, true)
            v.rootBack = Part("roots_back", "BORDER", 2)
            v.rootBackVein = Part("roots_backvein", "BORDER", 3, true)
            v.rootFront = Part("roots_front", "ARTWORK", 6)
            v.rootFrontVein = Part("roots_frontvein", "ARTWORK", 7, true)
            v.rootPulse = v.rootGlow:CreateAnimationGroup()
            v.rootPulse:SetLooping("BOUNCE")
            local fade = v.rootPulse:CreateAnimation("Alpha")
            fade:SetFromAlpha(0.45); fade:SetToAlpha(1); fade:SetDuration(0.6)
            fade:SetSmoothing("IN_OUT")
            v.SizeRoots()
        end
        -- the art's gem is 72 of its 128 across; drawn at ROOT_SCALE of that,
        -- dropped so the art's ground still meets the gem's feet
        v.SizeRoots = function()
            local size = v.size or 26
            if v.rootsFor == size then return end     -- already sized for this gem
            v.rootsFor = size
            local side = size * 128 / 72 * ROOT_SCALE
            local drop = size / 2 * (1 - ROOT_SCALE)
            for _, t in ipairs(v.roots) do
                t:SetSize(side, side)
                t:ClearAllPoints()
                t:SetPoint("CENTER", v.icon, "CENTER", 0, -drop)
            end
        end
        return v
    end, function(v)
        -- every piece hangs off the creature's own frame, so hiding that puts
        -- it all away; Dress remembers how each piece was left (v.d) and only
        -- changes what the next creature wears differently
        v.frame:Hide()
        if v.d.drift then v.drift:Stop(); v.d.drift = false end
        if v.rooted then for _, r in ipairs(v.roots) do r:Hide() end; v.rootPulse:Stop() end      -- only shown while rooted
        if v.rejuv then v.rejuv.Hide() end
        v.rooted, v.rootTier = nil, nil
        v.look, v.tint, v.eid, v.px, v.py, v.hpw = nil, nil, nil, nil, nil, nil
    end)

    -- towers: a shadow, a dark base, the icon, a bronze ring, and a ring in the colour of its level
    local towerLayer = self.towerLayer
    self.towerPool = Media.Pool(function()
        local v = {}
        v.shadow = towerLayer:CreateTexture(nil, "BACKGROUND")
        v.shadow:SetTexture(Media.Tex("glow"))
        v.shadow:SetVertexColor(0, 0, 0, 0.6)
        v.shadow:SetSize(46 * PIECE, 46 * PIECE)
        v.aura = towerLayer:CreateTexture(nil, "BACKGROUND", nil, 1)
        v.aura:SetTexture(Media.Tex("glow"))
        v.aura:SetBlendMode("ADD")
        v.aura:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 0.35)
        v.aura:SetSize(44 * PIECE, 44 * PIECE)
        v.base = towerLayer:CreateTexture(nil, "BORDER")
        v.base:SetColorTexture(0.06, 0.05, 0.04, 1)
        v.base:SetSize(30 * PIECE, 30 * PIECE)
        Round(v.base, false)
        v.icon = towerLayer:CreateTexture(nil, "ARTWORK", nil, 1)
        v.icon:SetSize(24 * PIECE, 24 * PIECE)
        Round(v.icon)
        v.base:SetPoint("CENTER", v.icon)
        v.shadow:SetPoint("CENTER", v.icon, "CENTER", 3, -5)
        v.aura:SetPoint("CENTER", v.icon)
        -- the upgrade border: none until the first upgrade, then one ring of
        -- the same size and weight in the item-quality colour of its level.
        -- From rare up a glow behind it; epic and legendary are the same band.
        v.ring = towerLayer:CreateTexture(nil, "ARTWORK", nil, 3)
        v.ring:SetTexture(Media.Tex("ring"))
        v.ring:SetSize(TOWER_RING_SIZE, TOWER_RING_SIZE)
        v.ring:SetPoint("CENTER", v.icon)
        v.qGlow = towerLayer:CreateTexture(nil, "BACKGROUND", nil, 2)
        v.qGlow:SetTexture(Media.Tex("glow"))
        v.qGlow:SetBlendMode("ADD")
        v.qGlow:SetSize(52 * PIECE, 52 * PIECE)
        v.qGlow:SetPoint("CENTER", v.icon)
        -- the Death Knight's aim: a small chevron on the ring, pointing at its target
        v.chev = {}
        for i = 1, CHEV.N do
            local bar = towerLayer:CreateTexture(nil, "OVERLAY", nil, 1)
            bar:SetColorTexture(1, 1, 1, 1)
            bar:SetSize(2, 2)
            bar:Hide()
            v.chev[i] = bar
        end
        -- boosted by a Merchant's banner: a tiny banner badge at its top right
        -- one tiny badge per buff it carries (Might, Battle Shout...), in a
        -- row along the top right
        v.buffBack, v.buff = {}, {}
        for i = 1, 5 do
            local back = towerLayer:CreateTexture(nil, "OVERLAY", nil, 2)
            back:SetColorTexture(0.05, 0.04, 0.03, 1)
            back:SetSize(12, 12)
            back:SetPoint("CENTER", v.icon, "CENTER", 16 - (i - 1) * 11, 17)
            Round(back, false)
            local tex = towerLayer:CreateTexture(nil, "OVERLAY", nil, 3)
            tex:SetSize(10, 10)
            tex:SetPoint("CENTER", back)
            Round(tex)
            back:Hide(); tex:Hide()
            v.buffBack[i], v.buff[i] = back, tex
        end
        -- born hidden: shown only once a tower is drawn with them
        v.ring:Hide(); v.qGlow:Hide(); v.aura:Hide()
        return v
    end, function(v)
        v.icon:Hide(); v.ring:Hide(); v.base:Hide(); v.shadow:Hide(); v.aura:Hide()
        v.qGlow:Hide(); for i = 1, CHEV.N do v.chev[i]:Hide() end; v.aims, v.aimA = nil, nil
        for i = 1, #v.buff do v.buff[i]:Hide(); v.buffBack[i]:Hide() end
    end)

    -- gryphon riders, above everything on the ground
    self.fVis = {}
    self.flierPool = Media.Pool(function()
        local v = {}
        v.shadow = self.shotLayer:CreateTexture(nil, "BACKGROUND")
        v.shadow:SetTexture(Media.Tex("glow"))
        v.shadow:SetVertexColor(0, 0, 0, 0.45)
        v.shadow:SetSize(26, 18)
        v.wings = self.shotLayer:CreateTexture(nil, "ARTWORK", nil, 3)
        v.wings:SetTexture(Media.Tex("dot"))
        v.wings:SetVertexColor(0.95, 0.85, 0.6, 0.85)
        v.wings:SetSize(10, 40)
        v.icon = self.shotLayer:CreateTexture(nil, "ARTWORK", nil, 4)
        v.icon:SetSize(22, 22)
        Round(v.icon)
        v.shadow:Hide(); v.wings:Hide(); v.icon:Hide()
        v.orbs = {}         -- the Storm path's spinning hammers, made as they're needed
        return v
    end, function(v)
        v.shadow:Hide(); v.wings:Hide(); v.icon:Hide()
        for _, o in ipairs(v.orbs) do o:Hide(); o.on = false end
    end)

    -- caltrop piles on the road
    self.mVis = {}
    self.caltropPool = Media.Pool(function()
        local v = {}
        v.icon = towerLayer:CreateTexture(nil, "OVERLAY", nil, 1)
        v.icon:SetSize(15, 15)
        -- cropped in close, so the spikes read from across the board
        Round(v.icon, false)
        v.icon:SetTexCoord(0.22, 0.78, 0.22, 0.78)
        v.base = towerLayer:CreateTexture(nil, "OVERLAY", nil, 0)
        v.base:SetTexture(Media.Tex("ring"))
        v.base:SetVertexColor(0.1, 0.08, 0.05)
        v.base:SetSize(20, 20)
        v.base:SetPoint("CENTER", v.icon)
        -- spikes left in the pile
        v.count = towerLayer:CreateFontString(nil, "OVERLAY")
        v.count:SetFont(Friz(), 10, "OUTLINE")
        v.count:SetPoint("CENTER", v.icon, "BOTTOMRIGHT", 2, 1)
        return v
    end, function(v) v.icon:Hide(); v.base:Hide(); v.count:Hide() end)

    -- shots in flight: a sprite, a streak, a glow and a ground shadow, dressed by the shot's style
    local shotLayer = self.shotLayer
    self.shotPool = Media.Pool(function()
        local v = {}
        v.glow = shotLayer:CreateTexture(nil, "ARTWORK")
        v.glow:SetTexture(Media.Tex("glow"))
        v.glow:SetBlendMode("ADD")
        v.core = shotLayer:CreateTexture(nil, "ARTWORK", nil, 1)
        v.tail = shotLayer:CreateTexture(nil, "ARTWORK", nil, -1)
        v.tail:SetTexture(Media.Tex("gemwaves/shot_tail"))
        v.shade = shotLayer:CreateTexture(nil, "ARTWORK", nil, -2)
        v.shade:SetTexture(Media.Tex("glow"))
        v.shade:SetVertexColor(0, 0, 0)
        v.glow:Hide(); v.core:Hide(); v.tail:Hide(); v.shade:Hide()   -- born hidden, shown as a shot needs them
        return v
    end, function(v)
        v.core:Hide()
        if v.glowOn then v.glowOn = nil; v.glow:Hide() end
        if v.tailOn then v.tailOn = nil; v.tail:Hide() end
        if v.shadeOn then v.shadeOn = nil; v.shade:Hide() end
    end)

    local fxLayer = self.fxLayer
    self.texPool = Media.Pool(function()
        return fxLayer:CreateTexture(nil, "OVERLAY")
    end, function(t) t:Hide(); t:SetAlpha(1); t:SetVertexColor(1, 1, 1); t:SetRotation(0) end)
    self.linePool = Media.Pool(function()
        return fxLayer:CreateLine(nil, "OVERLAY")
    end, function(l) l:Hide() end)
    self.textPool = Media.Pool(function()
        local fs = fxLayer:CreateFontString(nil, "OVERLAY")
        fs:SetFont(Friz(), 14, "OUTLINE")
        fs:SetShadowColor(0, 0, 0, 0.9)
        fs:SetShadowOffset(1, -1)
        return fs
    end, function(fs) fs:Hide(); fs:SetAlpha(1) end)

    self:BuildHud()

    world:EnableMouse(true)
    world:SetScript("OnMouseDown", function(_, button) self:OnMapClick(button) end)

    self:BuildStrip(container)

    self:Unlocks()
    local s = self:Settings()
    local game = Game.New({ map = s.map, difficulty = s.difficulty, unlocked = self.unlocked, t3 = self.t3 })
    game.onEvent = function(name, data) self:OnGameEvent(name, data) end
    self.game = game

    self.overlay = Widgets.NewOverlay(container)
    self:CreatePages()
    -- no highscores page: the medals are in the sidebar, map by map
    Widgets.GuidePage(self.overlay, SCREEN_W, "HL_GUIDE", { Widgets.HowToPlay("HL_RULES"), "HL_GUIDE_CREATURES", "HL_GUIDE_ELITES", "HL_GUIDE_TRAITS", "HL_GUIDE_DAMAGE", Glossary.Pages },
        function()
            -- back to wherever the guide was opened from: the pause screen or the menu
            if self.guideFromPause then
                self.guideFromPause = nil
                self.overlay:Show("pause", self.pauseInfo)
            else
                self.overlay:Show("menu")
            end
        end)
    -- under a menu the table is bare wood, dark with the board: the readouts and the tray's
    -- pieces are put away (the menu's own dim covers the field; the wood outside it dims as much)
    local function Chrome()
        local page = self.overlay.current
        self.woods:Dim(page ~= nil)
        self.strip:SetShown(not page)
        self.plateInner:SetShown(not page and self.running)
    end
    hooksecurefunc(self.overlay, "Show", Chrome)
    hooksecurefunc(self.overlay, "Hide", Chrome)
    self:ResetView()
    self.overlay:Show("menu")
end

-- The table round the map: the plate's wood along the top (out under the title band), a rail
-- down either side, the map sunk between them in the group finder's inner frame with the wood's
-- edges throwing their shadow onto it, and the bronze trim along the plate's foot. The tray's
-- wood is laid with the strip (BuildStrip).
function Module:BuildTable(container)
    local Table = ns.Table
    self.woods = Table.Woods()
    Table.ChromeWood(self.woods, container, "TOP", PLATE_H + Table.WOOD_TOP, 0.4)
    Table.ChromeRails(self.woods, container, PLATE_H, STRIP_H)

    -- the shadows, in the map's own units (it is drawn zoomed out)
    local pit = self.pitLayer
    local depth = PIT_SHADE / ZOOM
    local dark, clear = { 0, 0, 0, PIT_ALPHA }, { 0, 0, 0, 0 }
    for _, e in ipairs({ "TOP", "BOTTOM" }) do
        local t = pit:CreateTexture(nil, "OVERLAY")
        Media.Gradient(t, "VERTICAL", e == "TOP" and clear or dark, e == "TOP" and dark or clear)
        t:SetPoint(e .. "LEFT"); t:SetPoint(e .. "RIGHT")
        t:SetHeight(depth)
    end
    for _, e in ipairs({ "LEFT", "RIGHT" }) do
        local t = pit:CreateTexture(nil, "OVERLAY")
        Media.Gradient(t, "HORIZONTAL", e == "LEFT" and dark or clear, e == "LEFT" and clear or dark)
        t:SetPoint("TOP" .. e); t:SetPoint("BOTTOM" .. e)
        t:SetWidth(depth)
    end
    local edge = PIT_EDGE / ZOOM
    for _, e in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local t = pit:CreateTexture(nil, "OVERLAY", nil, 1)
        t:SetColorTexture(0, 0, 0, PIT_EDGE_ALPHA)
        if e == "TOP" or e == "BOTTOM" then
            t:SetPoint(e .. "LEFT"); t:SetPoint(e .. "RIGHT")
            t:SetHeight(edge)
        else
            t:SetPoint("TOP" .. e); t:SetPoint("BOTTOM" .. e)
            t:SetWidth(edge)
        end
    end

    -- the frame and the trim over everything on the map, under the menus
    local trim = CreateFrame("Frame", nil, container)
    trim:SetAllPoints()
    trim:SetFrameLevel(self.hudLayer:GetFrameLevel() + 1)
    Table.InsideFrame(trim, 0, -(PLATE_H + 1), 0, STRIP_H)
    local plate = CreateFrame("Frame", nil, container)
    plate:SetPoint("TOPLEFT")
    plate:SetSize(SCREEN_W, PLATE_H)
    plate:SetFrameLevel(trim:GetFrameLevel() + 1)
    Table.Trim(trim, plate, "OVERLAY", 6, 1)
    self.plate = plate
end

-- A readout cut into the plate: a recess with an icon (`icon`, optional) and a figure in it,
-- as wide as its figure. r:Fit() after setting r.text.
local READOUT_H = 20
local function Readout(parent, icon, color, sample)
    local r = CreateFrame("Frame", nil, parent)
    r:SetHeight(READOUT_H)
    ns.Table.Recess(r, r, "BACKGROUND", 0, 0, 0.72)
    ns.Table.Lid(r, r, 0, 4)
    if icon then
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(14, 14)
        r.icon:SetPoint("LEFT", 4, 0)
        r.icon:SetTexture(icon)
        if icon:find("Icons", 1, true) then r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
    end
    r.text = r:CreateFontString(nil, "OVERLAY")
    r.text:SetFont(Friz(), 12, "OUTLINE")
    r.text:SetPoint("LEFT", icon and 21 or 7, 0)
    r.text:SetTextColor(color[1], color[2], color[3])
    -- fixed width: as wide as its widest figure (`sample`), so a live value never shifts it
    r.text:SetText(sample)
    local fixed = math.floor((r.text:GetStringWidth() or 20) + (icon and 28 or 14) + 0.5)
    r:SetWidth(fixed)
    r.Fit = function() r:SetWidth(math.max(fixed, math.floor((r.text:GetStringWidth() or 20) + (icon and 28 or 14) + 0.5))) end
    return r
end

-- The run's readouts along the plate: lives, gold and the wave on the left, what the next wave
-- brings on the right; and the placing hint over the map's foot.
function Module:BuildHud()
    local plate = self.plate
    local inner = CreateFrame("Frame", nil, plate)
    inner:SetAllPoints()
    inner:Hide()
    self.plateInner = inner
    local y = 2         -- up from the plate's middle, so the boxes sit centred in the bar
    local lives = Readout(inner, "Interface\\Icons\\INV_Shield_06", { 1, 1, 1 }, "999")
    lives:SetPoint("LEFT", plate, "LEFT", 8, y)
    local gold = Readout(inner, "Interface\\MoneyFrame\\UI-GoldIcon", GOLD, ns.FormatNumber(99999))
    gold:SetPoint("LEFT", lives, "RIGHT", 8, 0)
    local wave = Readout(inner, nil, { 0.75, 0.9, 1 }, L.HL_WAVE_OF:format(65, 65))
    wave:SetPoint("LEFT", gold, "RIGHT", 8, 0)
    self.readouts = { lives = lives, gold = gold, wave = wave }

    -- what the next wave brings: its creatures and their traits
    local next = CreateFrame("Frame", nil, inner)
    next:SetPoint("RIGHT", plate, "RIGHT", -8, y)
    next:SetSize(120, READOUT_H)
    ns.Table.Recess(next, next, "BACKGROUND", 0, 0, 0.72)
    ns.Table.Lid(next, next, 0, 4)
    next.label = next:CreateFontString(nil, "OVERLAY")
    next.label:SetFont(Friz(), 11, "OUTLINE")
    next.label:SetPoint("LEFT", 6, 0)
    next.label:SetTextColor(0.75, 0.9, 1)
    next.icons = {}
    for k = 1, 8 do
        local t = next:CreateTexture(nil, "ARTWORK")
        t:SetSize(16, 16)
        Round(t)
        next.icons[k] = t
    end
    next:EnableMouse(true)
    next:SetScript("OnEnter", function(f) self:PreviewTooltip(f) end)
    next:SetScript("OnLeave", function() GameTooltip:Hide() end)
    next:Hide()
    self.nextPlate = next

    -- while a tower is being placed: how to build it, and how not to
    local hint = CreateFrame("Frame", nil, self.hudLayer)
    hint:SetPoint("BOTTOM", self.world, "BOTTOM", 0, 8)
    hint:SetSize(SCREEN_W - 40, 22)
    local hbg = hint:CreateTexture(nil, "BACKGROUND")
    hbg:SetAllPoints()
    hbg:SetColorTexture(0, 0, 0, 0.55)
    Widgets.Rim(hint, hint)
    hint.text = hint:CreateFontString(nil, "OVERLAY")
    hint.text:SetFont(Friz(), 12, "OUTLINE")
    hint.text:SetPoint("CENTER")
    hint.text:SetTextColor(1, 0.92, 0.6)
    Widgets.OnRefresh(function() hint.text:SetText(L.HL_PLACE_HINT) end)
    hint:Hide()
    self.placeHint = hint
end

-- The next wave, summed up: its creatures (toughest first) and traits.
local TRAIT_ICON = {
    s = "Ability_Stealth", a = "INV_Shield_06", r = "Spell_Nature_Rejuvenation",
    f = { "INV_Shield_05", "INV_Shield_04", "Spell_Holy_DevotionAura" },
}
local TRAIT_KEY = { s = "HL_TRAIT_STEALTH", a = "HL_TRAIT_ARMOR", r = "HL_TRAIT_REGROW",
    f = "HL_TRAIT_FORTIFIED" }

function Module:NextWave()
    local g = self.game
    if not (self.running and g:CanSendWave()) then return nil end
    return g.wave + 1, Game.WaveGroups(g.wave + 1)
end

function Module:UpdatePreview()
    local plate = self.nextPlate
    local w, groups = self:NextWave()
    if not w then plate:Hide(); return end
    plate.label:SetText(L.HL_NEXT:format(w))
    -- faces: elites first, then the toughest layers; then each trait once
    local faces, seen, traits = {}, {}, {}
    for _, grp in ipairs(groups) do
        local key = grp.boss or HL.LAYERS[grp.layer].key
        if not seen[key] then
            seen[key] = true
            faces[#faces + 1] = { key = key, layer = not grp.boss and grp.layer or nil, rank = grp.boss and 99 or grp.layer }
        end
        for c in Game.GroupTraits(grp):gmatch(".") do traits[c] = true end
    end
    table.sort(faces, function(a, b) return a.rank > b.rank end)
    local icons, n = plate.icons, 0
    local x = plate.label:GetStringWidth() + 10
    local function Add(path, c, face)
        n = n + 1
        local t = icons[n]
        if not t then return end
        t:SetTexture(path)
        if face then
            PaintCreature(t, face.key, face.layer)
        else
            t:SetDesaturated(false)
            t:SetVertexColor(c and c[1] or 1, c and c[2] or 1, c and c[3] or 1)
        end
        t:ClearAllPoints()
        t:SetPoint("LEFT", plate, "LEFT", x, 0)
        t:Show()
        x = x + 18
    end
    for i = 1, math.min(3, #faces) do Add(Pick(unpack(ENEMY_ART[faces[i].key])), nil, faces[i]) end
    for _, c in ipairs({ "s", "a", "f", "r" }) do
        if traits[c] then Add(Pick(TRAIT_ICON[c])) end
    end
    for k = n + 1, #icons do icons[k]:Hide() end
    -- fixed width: what is left of the plate after the readouts; the icons shrink to fit it
    local r = self.readouts
    local left = 8 + r.lives:GetWidth() + r.gold:GetWidth() + r.wave:GetWidth() + 8 * 3
    local width = math.floor(self.plate:GetWidth() - 8 - left - 6)
    local labelW = plate.label:GetStringWidth() + 10
    local size = 16
    if n > 0 then size = math.max(8, math.min(16, math.floor((width - labelW - 3) / n) - 2)) end
    for k = 1, n do
        icons[k]:SetSize(size, size)
        icons[k]:ClearAllPoints()
        icons[k]:SetPoint("LEFT", plate, "LEFT", labelW + (k - 1) * (size + 2), 0)
    end
    plate:SetWidth(width)
    plate:Show()
    self.previewWave = w
end

function Module:PreviewTooltip(owner)
    local w, groups = self:NextWave()
    if not w then return end
    GameTooltip:SetOwner(owner, "ANCHOR_BOTTOMLEFT")
    GameTooltip:AddLine(L.HL_NEXT:format(w), 1, 0.82, 0)
    -- one line per creature and trait set: a wave sets out in bursts, the same kind more than once
    local merged, byKey = {}, {}
    for _, grp in ipairs(groups) do
        local gt = Game.GroupTraits(grp)
        local key = (grp.boss or ("L" .. grp.layer)) .. "|" .. gt
        local m = byKey[key]
        if m then
            m.n = m.n + grp.n
        else
            m = { boss = grp.boss, layer = grp.layer, traits = gt, n = grp.n }
            byKey[key] = m
            merged[#merged + 1] = m
        end
    end
    for _, grp in ipairs(merged) do
        local name = grp.boss and L["HL_E_" .. grp.boss:upper()] or L["HL_E_" .. HL.LAYERS[grp.layer].key:upper()]
        local extra = {}
        for c in (grp.traits or ""):gmatch(".") do extra[#extra + 1] = L[TRAIT_KEY[c]] end
        local line = grp.n .. " x " .. name
        if #extra > 0 then line = line .. "  |cffbfe6ff(" .. table.concat(extra, ", ") .. ")|r" end
        GameTooltip:AddLine(line, 1, 1, 1)
    end
    GameTooltip:Show()
end

-- A gem under the cursor: a small tooltip of what it is and what is on it,
-- its traits and then the effects the towers have left on it. Not while a
-- tower is being placed or aimed; refreshed a few times a second as effects
-- come and go.
local GEM_TIP_EVERY = 0.2

function Module:GemUnderCursor()
    local x, y = self:CursorOnMap()
    if not x then return end
    local best, bestLevel
    for e, v in pairs(self.eVis) do
        if not e.dead and v.px then
            local r = (v.size or 26) / 2 + 3
            local dx, dy = v.px - x, v.py - y
            if dx * dx + dy * dy <= r * r then
                -- the one drawn on top: the earliest to set out
                local level = ENEMY_BAND - e.id % ENEMY_BAND
                if not bestLevel or level > bestLevel then best, bestLevel = e, level end
            end
        end
    end
    return best
end

function Module:UpdateGemHover(dt, off)
    local e = not (off or self.placing or self.aiming) and self:GemUnderCursor() or nil
    if not e then
        if self.gemTip then
            self.gemTip = nil
            if GameTooltip:GetOwner() == self.world then GameTooltip:Hide() end
        end
        return
    end
    self.gemTipTimer = (self.gemTipTimer or 0) - dt
    if e == self.gemTip and self.gemTipTimer > 0 and GameTooltip:GetOwner() == self.world then return end
    self.gemTip, self.gemTipTimer = e, GEM_TIP_EVERY
    self:GemTooltip(e)
end

function Module:GemTooltip(e)
    local now = self.game.t
    GameTooltip:SetOwner(self.world, "ANCHOR_CURSOR")
    local name = e.boss and L["HL_E_" .. e.boss:upper()] or L["HL_E_" .. HL.LAYERS[e.layer].key:upper()]
    GameTooltip:AddLine(name, 1, 0.82, 0)
    if e.boss and e.maxHp then
        GameTooltip:AddLine(L.HL_GEM_HP:format(ns.FullNumber(math.ceil(e.hp)), ns.FullNumber(e.maxHp)), 1, 1, 1)
    elseif e.shell and e.maxShell then
        GameTooltip:AddLine(L.HL_GEM_SHELL:format(ns.FullNumber(math.ceil(e.shell)), ns.FullNumber(e.maxShell)), 1, 1, 1)
    end
    -- traits it was born with (or still has): blue, as in the wave preview
    local traits = {}
    if e.stealth then traits[#traits + 1] = L.HL_TRAIT_STEALTH end
    if e.fortified then traits[#traits + 1] = L.HL_TRAIT_FORTIFIED
    elseif e.armored then traits[#traits + 1] = L.HL_TRAIT_ARMOR end
    if e.regrow then traits[#traits + 1] = L.HL_TRAIT_REGROW end
    for _, t in ipairs(traits) do GameTooltip:AddLine((t:gsub("^%l", string.upper)), 0.75, 0.9, 1) end
    -- what the towers have done to it, while it lasts
    local states = {}
    if e.freezeT > now then states[#states + 1] = L.HL_STATE_FROZEN end
    if e.stunT and e.stunT > now then states[#states + 1] = L.HL_STATE_STUNNED end
    if e.glueT and e.glueT > now then states[#states + 1] = L.HL_STATE_GLUED
    elseif e.slowT > now and e.slowF < 1 then states[#states + 1] = L.HL_STATE_SLOWED end
    if e.burnT and e.burnT > now then states[#states + 1] = L.HL_STATE_BURNING end
    if e.reverseT and e.reverseT > now then states[#states + 1] = L.HL_STATE_DISTRACTED end
    for _, t in ipairs(states) do GameTooltip:AddLine(t, 1, 0.65, 0.4) end
    if #traits == 0 and #states == 0 then GameTooltip:AddLine(L.HL_GEM_PLAIN, 0.6, 0.6, 0.6) end
    GameTooltip:Show()
end

------------------------------------------------------------------------
-- The map: one picture per map, a slab of polished stone with the road carved
-- into it, its pools cut as basins and what blocks building in low relief
------------------------------------------------------------------------
-- the picture fills its texture's width and this much of its height
local MAP_TEX_H = 457 / 512

-- The map's frame, painted on first use. Given a `host` frame it paints a
-- private copy, whole and at the map's own size, for the hub card to scale.
function Module:MapFrame(map, host)
    local f = not host and self.mapFrames[map.key]
    if f then return f end
    f = CreateFrame("Frame", nil, host or self.roadLayer)
    if host then f:SetSize(W, MAP_H) else f:SetAllPoints() end
    if not host then self.mapFrames[map.key] = f end

    local slab = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    slab:SetTexture(Media.Blp("gemwaves/map_" .. map.key))
    slab:SetTexCoord(0, 1, 0, MAP_TEX_H)
    slab:SetAllPoints()

    -- where the creatures come in (green) and leave (red): chevrons down the road,
    -- both pointing the way they travel; only up until the first wave goes
    f.arrows = CreateFrame("Frame", nil, f)
    f.arrows:SetAllPoints()
    local function Chevrons(cx0, cy0, ux, uy, color)
        local angle = -math.atan2(uy, ux)
        for k = 0, 2 do
            local cx, cy = cx0 + ux * k * 12, cy0 + uy * k * 12
            for side = -1, 1, 2 do
                local wing = angle + side * 2.4
                Stroke(f.arrows, "BORDER", 7, cx + math.cos(wing) * 4.5, cy - math.sin(wing) * 4.5, 12, 3.2, wing, color, 0.7)
            end
        end
    end
    local IN_COLOR, OUT_COLOR = { 0.55, 1, 0.5 }, { 1, 0.45, 0.4 }
    for _, pts in ipairs(map.lanes) do
        local n = #pts
        -- in: the first point on the field
        local a, b = pts[1], pts[2]
        local dx, dy = b[1] - a[1], b[2] - a[2]
        local len = math.sqrt(dx * dx + dy * dy)
        local ux, uy = dx / len, dy / len
        local t0 = 0
        if a[1] < 0 then t0 = -a[1] / ux elseif a[1] > W then t0 = (a[1] - W) / -ux
        elseif a[2] < 0 then t0 = -a[2] / uy elseif a[2] > MAP_H then t0 = (a[2] - MAP_H) / -uy end
        Chevrons(a[1] + ux * (t0 + 14), a[2] + uy * (t0 + 14), ux, uy, IN_COLOR)
        -- out: where the last stretch leaves the field
        a, b = pts[n - 1], pts[n]
        dx, dy = b[1] - a[1], b[2] - a[2]
        len = math.sqrt(dx * dx + dy * dy)
        ux, uy = dx / len, dy / len
        local te = len
        if ux < 0 then te = math.min(te, -a[1] / ux) elseif ux > 0 then te = math.min(te, (W - a[1]) / ux) end
        if uy < 0 then te = math.min(te, -a[2] / uy) elseif uy > 0 then te = math.min(te, (MAP_H - a[2]) / uy) end
        Chevrons(a[1] + ux * (te - 40), a[2] + uy * (te - 40), ux, uy, OUT_COLOR)
    end

    -- molten rock breathes: a soft glow over each lava basin
    f.anims = {}
    if map.lava then
        for _, wtr in ipairs(map.water or {}) do
            local glow = Blob(f, "ARTWORK", 4, wtr[1], wtr[2], wtr[3] * 2.4, { 1, 0.4, 0.1 }, 0.2, true)
            f.anims[#f.anims + 1] = glow
        end
    end
    return f
end

-- The one thing on a map that moves: a lava glow.
function Module:AnimateMap(dt)
    local f = self.mapFrames[self.game.map.key]
    if not (f and f.anims and #f.anims > 0) then return end
    local alpha = 0.16 + 0.1 * math.sin(GetTime() * 2)
    for _, tex in ipairs(f.anims) do tex:SetAlpha(alpha) end
end

function Module:ShowMap()
    local map = self.game.map
    for key, f in pairs(self.mapFrames) do f:SetShown(key == map.key) end
    local f = self:MapFrame(map)
    f:Show()
    f.arrows:SetShown(self.game.wave == 0)
    local gc = map.ground
    self.groundBase:SetColorTexture(gc[1], gc[2], gc[3])
end

------------------------------------------------------------------------
-- The strip under the map: the shop, the chosen tower, and wave controls,
-- every piece sitting down in its own cut in the tray's wood
------------------------------------------------------------------------

-- A cut in the wood round `region` (on it, so it shows and hides with it), `pad` wider all
-- round (`padY`, else `pad`, above and below), its upper wall's shadow over the top of whatever
-- sits in it when `lid`.
local function Cut(region, pad, floorAlpha, lid, padY)
    ns.Table.Recess(region, region, "BACKGROUND", -7, pad, floorAlpha or 0.7, padY)
    if lid then ns.Table.Lid(region, region, pad, 5, padY) end
end

-- An upgrade path's panel: a broad shallow cut in the wood, lit on hover.
local function Panel(parent, w, h)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, h)
    Cut(b, 0, 0.62)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 0.82, 0.3, 0.1)
    b:RegisterForClicks("LeftButtonUp")
    return b
end

local function SmallText(parent, size, color)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(Friz(), size, "OUTLINE")
    if color then fs:SetTextColor(color[1], color[2], color[3]) end
    return fs
end

-- The shop's rows: might above, magic and support below, each left to right
-- in the order they unlock (Data.lua's xp), so a column is roughly a stage of
-- progress. A tower not named here takes the first empty slot.
local SHOP_COLS = 7
local SHOP_ROWS = {
    { "hunter", "warrior", "rifleman", "engineer", "buccaneer", "gryphon", "deathknight" },
    { "frost", "fire", "shaman", "druid", "rogue", "paladin", "merchant" },
}
local function ShopRows()
    local rows, seen = {}, {}
    for r, keys in ipairs(SHOP_ROWS) do
        rows[r] = {}
        for _, k in ipairs(keys) do
            if HL.TOWER_BY_KEY[k] then rows[r][#rows[r] + 1] = k; seen[k] = true end
        end
    end
    for _, def in ipairs(HL.TOWERS) do
        if not seen[def.key] then
            local r = #rows[1] < SHOP_COLS and 1 or 2
            if #rows[r] >= SHOP_COLS then rows[#rows + 1] = {}; r = #rows end
            rows[r][#rows[r] + 1] = def.key
        end
    end
    return rows
end

-- the main menu bar's art, where the client has it
local QUICKSLOT = "Interface\\Buttons\\UI-Quickslot2"
local LOCK = "Interface\\Buttons\\LockButton-Locked-Up"

-- a pile of caltrops: the client's spiked trap, or the nearest thing to it
local function CALTROPS_ICON() return Pick("Ability_Hunter_SteelTrap", "Spell_Nature_Thorns", "Ability_Ensnare") end

-- "200", "1.4k", "16.5k": a price small enough for an action button's corner
local function Short(n)
    return ns.FormatNumber(n, 1000)
end
HL.Short = Short

-- An action button as the game's own bars draw one (Forever's HUD art, shared
-- with Peg'gul's buff bar): the icon in its bronze frame, the hover light,
-- the yellow glow of an action in use (`b.lit`), and a count in the bottom
-- right corner (`b.cost`). An empty slot is just the slot.
local function ActionSlot(parent, size, filled)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(size, size)
    Widgets.ActionArt(b, size, filled)
    Widgets.ActionFilled(b, filled)
    if not filled then b:EnableMouse(false); return b end
    b.lit = b:CreateTexture(nil, "OVERLAY", nil, 1)
    b.lit:SetTexture("Interface\\Buttons\\CheckButtonHilight")
    b.lit:SetBlendMode("ADD")
    b.lit:SetAllPoints()
    b.lit:Hide()
    if Exists(LOCK) then
        b.lock = b:CreateTexture(nil, "OVERLAY", nil, 2)
        b.lock:SetTexture(LOCK)
        b.lock:SetSize(size * 0.7, size * 0.7)
        b.lock:SetPoint("CENTER")
        b.lock:Hide()
    end
    b.cost = SmallText(b, 9, { 1, 1, 1 })
    b.cost:SetPoint("BOTTOMRIGHT", -1, 2)
    b.cost:SetJustifyH("RIGHT")
    b:RegisterForClicks("LeftButtonUp")
    b:SetScript("PostClick", function() Widgets.Click("select") end)
    return b
end

-- The action bar's frame round an icon that is not a button.
local function SlotFrame(parent, icon, size)
    local frame = parent:CreateTexture(nil, "OVERLAY")
    if Widgets.HasAtlas("UI-HUD-ActionBar-IconFrame") then
        frame:SetAtlas("UI-HUD-ActionBar-IconFrame")
        ns.Media.Bronze(frame)
        frame:SetPoint("TOPLEFT", icon, "TOPLEFT")
        frame:SetSize(size * 46 / 45, size)
    elseif Exists(QUICKSLOT) then
        frame:SetTexture(QUICKSLOT)
        frame:SetSize(size * 1.83, size * 1.83)
        frame:SetPoint("CENTER", icon, "CENTER", 0, -1)
    end
end

function Module:BuildStrip(container)
    local strip = CreateFrame("Frame", nil, container)
    strip:SetSize(SCREEN_W, STRIP_H)
    strip:SetPoint("TOPLEFT", 0, -(PLATE_H + SCREEN_H))
    -- the tray: the strip's own plate goes clear, its bronze line along the top stays, and the
    -- wood runs out under the window's border on the left, right and foot (shown with the game:
    -- the strip itself is put away under the menus)
    Widgets.BarPlate(strip):SetColorTexture(0, 0, 0, 0)
    ns.Table.ChromeWood(self.woods, container, "BOTTOM", STRIP_H + ns.Table.WOOD_FOOT)
    self.strip = strip

    -- the shop: two plain action bars, might above and magic below
    local shop = CreateFrame("Frame", nil, strip)
    shop:SetPoint("TOPLEFT"); shop:SetSize(304, STRIP_H)
    self.shop = shop
    self.shopButtons = {}
    -- icons as big as the strip allows, each in its own cut with a rim of wood
    -- between it and the next
    local PAD, SEND_W, gap, vgap = 7, 100, 7, 6
    local size = math.min(math.floor((STRIP_H - 2 * 3 - vgap) / 2),
        math.floor((SCREEN_W - PAD - SEND_W - 16 - (SHOP_COLS - 1) * gap) / SHOP_COLS))
    local barW, barH = SHOP_COLS * size + (SHOP_COLS - 1) * gap, 2 * size + vgap
    local barTop = math.floor((STRIP_H - barH) / 2)
    -- the wave controls hug the window's right edge; Undo above Caltrops stand
    -- in a column of their own, centred between the bar and them
    local RIGHT_INSET, SIDE = 9, 20
    local sideX = PAD + barW + math.floor((SCREEN_W - RIGHT_INSET - 4 - SEND_W - PAD - barW - SIDE) / 2)
    local bar = CreateFrame("Frame", nil, shop)
    bar:SetSize(barW, barH)
    bar:SetPoint("TOPLEFT", PAD, -barTop)
    local slot = 0
    for row, keys in ipairs(ShopRows()) do
        for col = 1, SHOP_COLS do
            local def = HL.TOWER_BY_KEY[keys[col] or ""]
            local x, y = (col - 1) * (size + gap), -(row - 1) * (size + vgap)
            local b = ActionSlot(bar, size, def ~= nil)
            b:SetPoint("TOPLEFT", x, y)
            Cut(b, 2, 0.75, true, 0)   -- flush above and below, clear of the tray's bronze lines
            if def then
                slot = slot + 1
                b.icon:SetTexture(Pick(def.icon, "INV_Misc_QuestionMark"))
                b.def = def
                b:SetScript("OnClick", function()
                    if self.placing == def.key then self:CancelPlacing() else self:BeginPlacing(def.key) end
                end)
                b:SetScript("OnEnter", function() self:ShopTooltip(b) end)
                b:SetScript("OnLeave", function() GameTooltip:Hide() end)
                self.shopButtons[slot] = b
            end
        end
    end

    -- the chosen tower, in the shop's place
    local sel = CreateFrame("Frame", nil, strip)
    sel:SetPoint("TOPLEFT"); sel:SetSize(304, STRIP_H)
    sel:Hide()
    self.sel = sel
    sel.icon = sel:CreateTexture(nil, "ARTWORK")
    sel.icon:SetSize(28, 28)
    sel.icon:SetPoint("TOPLEFT", 4, -7)
    sel.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    SlotFrame(sel, sel.icon, 28)
    ns.Table.Recess(sel, sel.icon, "BACKGROUND", -7, 2, 0.75)
    sel.name = SmallText(sel, 11, GOLD)
    sel.name:SetPoint("TOPLEFT", 36, -7)
    sel.name:SetWidth(60)
    sel.name:SetJustifyH("LEFT")
    sel.pops = SmallText(sel, 9, { 0.75, 0.75, 0.75 })
    sel.pops:SetPoint("TOPLEFT", 4, -38)
    sel.pops:SetWidth(90)
    sel.pops:SetJustifyH("LEFT")
    local target = Widgets.Button(sel, 90, 22, nil, function()
        if self.selected then
            if self.selected.s.zone then
                Sound("click")
                self:BeginAiming(self.selected)
                return
            end
            self.game:CycleMode(self.selected)
            Sound("click")
            self:RefreshSelection()
        end
    end)
    target:SetPoint("TOPLEFT", 4, -50)
    Cut(target, 2)
    target:HookScript("OnEnter", function(f)
        GameTooltip:SetOwner(f, "ANCHOR_TOP")
        if self.selected and self.selected.s.zone then
            GameTooltip:AddLine(L.HL_AIM, 1, 0.82, 0)
            GameTooltip:AddLine(L.HL_AIM_TIP, 1, 1, 1, true)
        else
            local fly = self.selected and self.selected.s.fly
            GameTooltip:AddLine(fly and L.HL_FLIGHT_PATH or L.HL_TARGET_MODE, 1, 0.82, 0)
        end
        GameTooltip:Show()
    end)
    target:HookScript("OnLeave", function() GameTooltip:Hide() end)
    sel.target = target
    sel.paths = {}
    for p = 1, 2 do
        local b = Panel(sel, 90, 64)
        b:SetPoint("TOPLEFT", 96 + (p - 1) * 91, -7)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetSize(22, 22)
        b.icon:SetPoint("TOPLEFT", 5, -5)
        b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        SlotFrame(b, b.icon, 22)
        b.pips = {}
        for k = 1, 4 do
            local pip = b:CreateTexture(nil, "ARTWORK")
            pip:SetSize(8, 8)
            pip:SetPoint("TOPLEFT", 32 + (k - 1) * 11, -12)
            b.pips[k] = pip
        end
        b.name = SmallText(b, 10, { 1, 1, 1 })
        b.name:SetPoint("TOPLEFT", 5, -30)
        b.name:SetWidth(80)
        b.name:SetJustifyH("LEFT")
        if b.name.SetMaxLines then b.name:SetMaxLines(2) end
        b.cost = SmallText(b, 10, GOLD)
        b.cost:SetPoint("BOTTOMLEFT", 5, 5)
        b:SetScript("OnClick", function()
            if not self.selected then return end
            local ok, why = self.game:Upgrade(self.selected, p)
            if ok then Sound("place") else Sound("click"); self:Flash(why) end
            self:RefreshSelection()
        end)
        b:SetScript("OnEnter", function() self:PathTooltip(b, p) end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        sel.paths[p] = b
    end

    -- Undo: an action button level with the bar's top row
    local undo = ActionSlot(strip, SIDE, true)
    undo:SetPoint("CENTER", strip, "TOPLEFT", sideX + SIDE / 2, -(barTop + size / 2))
    Cut(undo, 2, 0.75, true)
    self.undoButton = undo
    undo.icon:SetTexture(Pick("INV_Misc_PocketWatch_01", "Spell_Holy_BorrowedTime", "Ability_Rogue_Sprint"))
    undo:SetScript("OnClick", function() self:Undo() end)
    undo:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_TOP")
        GameTooltip:AddLine(L.HL_UNDO, 1, 0.82, 0)
        GameTooltip:AddLine(L.HL_UNDO_TIP, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    undo:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Caltrops: under Undo, level with the bar's bottom row; bought a pile at a
    -- time and scattered on the road
    local spikes = ActionSlot(strip, SIDE, true)
    spikes:SetPoint("CENTER", strip, "TOPLEFT", sideX + SIDE / 2, -(barTop + size + vgap + size / 2))
    Cut(spikes, 2, 0.75, true)
    spikes.icon:SetTexture(CALTROPS_ICON())
    spikes:SetScript("OnClick", function()
        if self.placing == "caltrops" then self:CancelPlacing() else self:BeginPlacing("caltrops") end
    end)
    spikes:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_TOP")
        GameTooltip:AddLine(L.HL_CALTROPS, 1, 0.82, 0)
        GameTooltip:AddLine(L.HL_CALTROPS_TIP:format(Game.CALTROP_POPS), 1, 1, 1, true)
        if self.game then GameTooltip:AddLine(L.HL_COST:format(self.game:CaltropCost()), 1, 0.82, 0) end
        GameTooltip:Show()
    end)
    spikes:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self.caltropButton = spikes

    -- experience: a slim groove cut into the wood under Send wave, the client's own
    -- experience fill running along its floor toward the next unlock; it shares its
    -- place with Sell, so it only shows with no tower chosen
    local xp = CreateFrame("Frame", nil, shop)
    xp:SetSize(84, 12)
    xp:SetPoint("TOPRIGHT", strip, "TOPRIGHT", -RIGHT_INSET - 6, -35)
    xp:EnableMouse(true)
    local xpBg = xp:CreateTexture(nil, "BACKGROUND", nil, -5)
    xpBg:SetAllPoints()
    xpBg:SetColorTexture(0.05, 0.03, 0.07, 1)      -- the empty groove
    ns.Table.Recess(xp, xp, "BACKGROUND", -7, 2, 0.85)
    xp.fill = xp:CreateTexture(nil, "ARTWORK")
    xp.fill:SetPoint("TOPLEFT"); xp.fill:SetPoint("BOTTOMLEFT")
    if Widgets.HasAtlas(XP_FILL) then
        xp.fill:SetAtlas(XP_FILL)
    else
        xp.fill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
        xp.fill:SetVertexColor(0.58, 0.0, 0.55)
    end
    xp.fillW = 84
    local sheen = xp:CreateTexture(nil, "ARTWORK", nil, 1)
    sheen:SetColorTexture(1, 1, 1, 0.12)
    sheen:SetPoint("TOPLEFT", xp.fill, "TOPLEFT", 0, -1)
    sheen:SetPoint("TOPRIGHT", xp.fill, "TOPRIGHT", 0, -1)
    sheen:SetHeight(1)
    -- the groove's upper wall shades the top of the fill
    local lid = xp:CreateTexture(nil, "ARTWORK", nil, 2)
    lid:SetColorTexture(0, 0, 0, 0.45)
    lid:SetPoint("TOPLEFT"); lid:SetPoint("TOPRIGHT")
    lid:SetHeight(2)
    xp.text = SmallText(xp, 9, { 1, 1, 1 })
    xp.text:SetPoint("CENTER", 0, 0)
    xp:SetScript("OnEnter", function(f)
        GameTooltip:SetOwner(f, "ANCHOR_TOP")
        local s = self:Settings()
        GameTooltip:AddLine(L.HL_XP:format(ns.FullNumber(s.xp)), 1, 0.82, 0)
        local name, need = self:NextUnlock()
        if name then
            GameTooltip:AddLine(L.HL_XP_NEXT:format(name, ns.FullNumber(need), ns.FullNumber(need - s.xp)), 1, 1, 1, true)
        end
        GameTooltip:Show()
    end)
    xp:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self.xpBar = xp

    -- wave controls, always on the right
    local send = Widgets.Button(strip, SEND_W, 22, nil, function() self:SendWave() end)
    send:SetPoint("TOPRIGHT", -RIGHT_INSET - 4, -4)   -- flush with the XP bar's cut
    Cut(send, 2)
    self.sendButton = send
    local sell = Widgets.Button(strip, 84, 20, nil, function()
        if not self.selected then return end
        if self.game:Sell(self.selected) then Sound("coin") end
    end)
    sell:SetPoint("TOPRIGHT", -RIGHT_INSET - 6, -31)
    Cut(sell, 2)
    self.sellButton = sell
    local speed = Widgets.Button(strip, 48, 18, nil, function() self:CycleSpeed() end)
    speed:SetPoint("TOPLEFT", send, "BOTTOMLEFT", 0, -30)    -- left edge level with Send wave
    Cut(speed, 2)
    speed:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:SetText(L.HL_SPEED_TIP); GameTooltip:Show()
    end)
    speed:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self.speedButton = speed
    local auto = CreateFrame("CheckButton", nil, strip, "UICheckButtonTemplate")
    auto:SetSize(20, 20)
    auto:SetScript("OnClick", function(b)
        self:Settings().auto = b:GetChecked() and true or false
        Widgets.Click(self:Settings().auto and "on" or "off")
    end)
    auto:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:AddLine(L.HL_AUTO_TIP, 1, 1, 1, true); GameTooltip:Show()
    end)
    auto:SetScript("OnLeave", function() GameTooltip:Hide() end)
    local autoText = SmallText(strip, 10, { 1, 1, 1 })
    autoText:SetPoint("RIGHT", strip, "TOPRIGHT", -RIGHT_INSET - 6, -65)    -- flush with the XP bar's right edge
    auto:SetPoint("RIGHT", autoText, "LEFT", 0, 0)
    Widgets.OnRefresh(function() autoText:SetText(L.HL_AUTO) end)
    self.autoCheck = auto
end

local function StatLines(s)
    if s.rate and s.range > 0 then
        GameTooltip:AddLine(L.HL_STATS:format(s.range, ("%.1f"):format(s.rate), s.dmg), 0.75, 0.9, 1)
        if s.detect then GameTooltip:AddLine(L.HL_DETECT_TIP, 0.75, 0.9, 1) end
    end
    if s.income then GameTooltip:AddLine(L.HL_INCOME_LINE:format(s.income), 0.75, 0.9, 1) end
    if s.discount then GameTooltip:AddLine(L.HL_DISCOUNT_LINE:format(math.floor(s.discount * 100 + 0.5)), 0.75, 0.9, 1) end
    if s.auraR and not s.rate then GameTooltip:AddLine(L.HL_AURA_LINE:format(s.auraR), 0.75, 0.9, 1) end
end

function Module:ShopTooltip(b)
    local def = b.def
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    GameTooltip:AddLine(L["HL_T_" .. def.key:upper()], 1, 0.82, 0)
    GameTooltip:AddLine(L["HL_T_" .. def.key:upper() .. "_DESC"], 1, 1, 1, true)
    StatLines(Game.Stats(def, 0, 0))
    if not self.unlocked[def.key] then
        GameTooltip:AddLine(L.HL_UNLOCK_AT:format(ns.FormatNumber(def.xp)), 1, 0.3, 0.3)
    else
        GameTooltip:AddLine(L.HL_COST:format(self.game:TowerCost(def, self.game:BestDiscountSpot())), 1, 0.82, 0)
        if not self.t3[def.key] then GameTooltip:AddLine(L.HL_T3_AT:format(ns.FormatNumber(def.t3)), 0.6, 0.6, 0.6) end
    end
    GameTooltip:Show()
end

function Module:PathTooltip(b, p)
    local t = self.selected
    if not t then return end
    local tier = (p == 1 and t.a or t.b) + 1
    local up = t.def.paths[p][math.min(4, tier)]
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    GameTooltip:AddLine(L["HL_P_" .. t.key:upper() .. "_" .. p], 0.6, 0.6, 0.6)
    GameTooltip:AddLine(L["HL_U_" .. up.key:upper()], 1, 0.82, 0)
    GameTooltip:AddLine(L["HL_U_" .. up.key:upper() .. "_DESC"], 1, 1, 1, true)
    GameTooltip:Show()
end

-- The nearest experience that opens something: a tower, or a tower's third tier.
function Module:NextUnlock()
    local xp = self:Settings().xp
    local name, need
    for _, def in ipairs(HL.TOWERS) do
        local n = L["HL_T_" .. def.key:upper()]
        if def.xp > xp and (not need or def.xp < need) then name, need = n, def.xp end
        if def.t3 > xp and (not need or def.t3 < need) then name, need = n .. " III", def.t3 end
    end
    return name, need
end

function Module:RefreshXP()
    local bar = self.xpBar
    if not bar then return end
    local xp = self:Settings().xp
    local name, need = self:NextUnlock()
    bar:SetShown(need ~= nil)          -- nothing left to unlock: the bar goes away
    if not need then return end
    local prev = 0
    for _, def in ipairs(HL.TOWERS) do
        if def.xp <= xp and def.xp > prev then prev = def.xp end
        if def.t3 <= xp and def.t3 > prev then prev = def.t3 end
    end
    local frac = (xp - prev) / (need - prev)
    bar.fill:SetWidth(math.max(1, bar.fillW * math.min(1, math.max(0, frac))))
    bar.text:SetText(Short(xp) .. " / " .. Short(need))
end

function Module:RefreshShop()
    if not self.shopButtons or not self.game then return end
    self:RefreshXP()
    local g = self.game
    for _, b in ipairs(self.shopButtons) do
        local def = b.def
        local open = self.unlocked[def.key]
        local cost = g:TowerCost(def, g:BestDiscountSpot())
        local placing = self.placing == def.key
        b.lit:SetShown(placing)
        b.icon:SetDesaturated(not open)
        if b.lock then b.lock:SetShown(not open) end
        if not open then
            -- locked: grey, the experience it waits for in its corner
            b.icon:SetVertexColor(0.55, 0.55, 0.55)
            b.cost:SetText(b.lock and "" or (Short(def.xp) .. "xp"))
            b.cost:SetTextColor(0.6, 0.6, 0.6)
        elseif g.gold >= cost or placing then
            b.icon:SetVertexColor(1, 1, 1)
            b.cost:SetText(Short(cost))
            b.cost:SetTextColor(1, 1, 1)
        else
            -- too dear for now: the blue of a spell without the mana for it
            b.icon:SetVertexColor(0.4, 0.4, 1)
            b.cost:SetText(Short(cost))
            b.cost:SetTextColor(1, 0.3, 0.25)
        end
    end
    local spikes = self.caltropButton
    if spikes then
        local cost, placing = g:CaltropCost(), self.placing == "caltrops"
        spikes.lit:SetShown(placing)
        spikes.cost:SetText(Short(cost))
        local can = g.gold >= cost or placing
        spikes.icon:SetVertexColor(can and 1 or 0.4, can and 1 or 0.4, 1)
        if can then spikes.cost:SetTextColor(1, 1, 1) else spikes.cost:SetTextColor(1, 0.3, 0.25) end
    end
    if self.placeHint then
        self.placeHint:SetShown(self.placing ~= nil)
        self.placeHint.text:SetText(self.placing == "caltrops" and L.HL_CALTROPS_HINT or L.HL_PLACE_HINT)
    end
end

function Module:RefreshSelection()
    local t = self.selected
    local g = self.game
    if t then
        local still = false
        for _, o in ipairs(g.towers) do if o == t then still = true end end
        if not still then t = nil; self.selected = nil end
    end
    self.shop:SetShown(t == nil)
    self.sel:SetShown(t ~= nil)
    self.sellButton:SetShown(t ~= nil)
    if self.aiming ~= t then self.aiming = nil end
    if not t then
        if not self.placing then self:HideRange() end
        self:HideZone()
        return
    end
    local sel = self.sel
    sel.icon:SetTexture(Pick(t.def.icon))
    sel.name:SetText(L["HL_T_" .. t.key:upper()])
    local info = t.s.income and L.HL_INCOME_LINE:format(t.s.income)
        or t.s.discount and not t.s.rate and L.HL_DISCOUNT_LINE:format(math.floor(t.s.discount * 100 + 0.5))
        or L.HL_POPS:format(ns.FormatNumber(math.floor(t.pops)))
    if t.buffed then info = info .. "\n|cffffd100" .. L.HL_BUFFED .. "|r" end
    sel.pops:SetText(info)
    sel.target:SetShown(t.s.rate ~= nil)
    local shown = t.mode
    if t.s.fly and shown ~= "small" and shown ~= "eight" then shown = "large" end
    sel.target:SetText(t.s.zone and L.HL_AIM or L["HL_MODE_" .. shown:upper()])
    self.sellButton:SetText(L.HL_SELL:format(ns.FormatNumber(g:SellValue(t))))
    for p, b in ipairs(sel.paths) do
        local owned = p == 1 and t.a or t.b
        local cost, why = g:UpgradeInfo(t, p)
        local up = t.def.paths[p][math.min(4, owned + 1)]
        b.icon:SetTexture(Pick(up.icon, t.def.icon))
        b.icon:SetDesaturated(cost == nil)
        b.name:SetText(L["HL_U_" .. up.key:upper()])
        for k, pip in ipairs(b.pips) do
            if k <= owned then pip:SetColorTexture(GOLD[1], GOLD[2], GOLD[3])
            elseif why == "locked" and k >= 3 then pip:SetColorTexture(0.5, 0.15, 0.1)
            else pip:SetColorTexture(0.25, 0.25, 0.25) end
        end
        if why == "max" then
            b.cost:SetText(L.HL_MAXED); b.cost:SetTextColor(0.6, 0.6, 0.6)
        elseif why == "locked" then
            b.cost:SetText(L.HL_PATH_LOCKED); b.cost:SetTextColor(0.6, 0.6, 0.6)
        elseif why == "xp" then
            b.cost:SetText(L.HL_NEED_XP:format(ns.FormatNumber(t.def.t3))); b.cost:SetTextColor(1, 0.3, 0.3)
        else
            b.cost:SetText(L.HL_COST:format(cost))
            local c = g.gold >= cost and GOLD or RED
            b.cost:SetTextColor(c[1], c[2], c[3])
        end
    end
    if t.s.zone and t.zone and not self.aiming then self:ShowZone(t.zone.x, t.zone.y, t.s.zone) else self:HideZone() end
    if t.s.fly then
        local cx, cy, rx = Game.LoopCentre(t)
        self:ShowRange(cx, cy, rx + t.s.range, false)
        self:HideSight()
    elseif t.s.auraR and not t.s.rate then
        self:ShowRange(t.x, t.y, t.s.auraR, false, GOLD)
        self:HideSight()
    else
        self:ShowRange(t.x, t.y, t.s.range, false)
        self:ShowSight(t.x, t.y, t.s.range, Game.SeesOver(t.s))
    end
end

-- Undo is grey whenever there's nothing it may take back.
function Module:RefreshUndo()
    local b, g = self.undoButton, self.game
    if not (b and g) then return end
    local can = self.running and g:CanUndo() and not self.overlay.current or false
    if self.undoShown == can then return end
    self.undoShown = can
    b.icon:SetDesaturated(not can)
    b.icon:SetVertexColor(can and 1 or 0.5, can and 1 or 0.5, can and 1 or 0.5)
    b:EnableMouse(true)
end

function Module:Undo()
    if not self.running or self.overlay.current then return end
    if self.game:Undo() then Sound("coin") else Sound("click") end
end

function Module:RefreshControls()
    local g = self.game
    if not g or not self.sendButton then return end
    self:RefreshUndo()
    self.sendButton:SetText(g.state == "WAVE" and L.HL_SEND_NEXT or L.HL_SEND)
    self.sendButton:SetEnabled(self.running and g:CanSendWave() and not self.overlay.current
        and (self.sendLock or 0) <= GetTime())
    self.speedButton:SetText(self.speed .. "x")
    self.autoCheck:SetChecked(self:Settings().auto)
    self.shownState = g.state
end

------------------------------------------------------------------------
-- Placing and choosing towers
------------------------------------------------------------------------
function Module:CursorOnMap()
    local w = self.world
    if not (w and w:IsMouseOver()) then return end
    local left, top = w:GetLeft(), w:GetTop()
    if not (left and top) then return end
    local cx, cy = GetCursorPosition()
    local s = w:GetEffectiveScale()
    return cx / s - left, top - cy / s
end

function Module:ShowRange(x, y, r, bad, color)
    if not r or r <= 0 then self:HideRange(); return end
    self.rangeFill:SetSize(r * 2, r * 2)
    Place(self.rangeFill, x, y)
    local c = bad and RED or color or { 1, 1, 1 }
    self.rangeFill:SetVertexColor(c[1], c[2], c[3], 0.14)
    self.rangeFill:Show()
end

-- Blind spots: behind each prop in reach, the cone the tower can't see into,
-- drawn as a shadow across its range (a quad bent to shape where the client
-- can, a band where it can't). Lobbed bombs and fliers see over everything.
function Module:ShowSight(x, y, range, lobbed)
    local key = lobbed and "" or (math.floor(x) .. ":" .. math.floor(y) .. ":" .. math.floor(range))
    if key == self.sightKey then return end
    self.sightKey = key
    local shades = self.sightShades
    if not shades then shades = {}; self.sightShades = shades end
    local n = 0
    if not lobbed then
        for _, o in ipairs(self.game.blockers) do
            local bx, by, r = o[1], o[2], o[3]
            local dx, dy = bx - x, by - y
            local d = math.sqrt(dx * dx + dy * dy)
            if d > r + 2 and d - r < range then
                n = n + 1
                local t = shades[n]
                if not t then
                    t = self.ghostLayer:CreateTexture(nil, "BACKGROUND", nil, 2)
                    t:SetColorTexture(0, 0, 0, 0.32)
                    shades[n] = t
                end
                local th, half = math.atan2(dy, dx), math.asin(math.min(1, r / d))
                local near = math.sqrt(math.max(0, d * d - r * r))
                local p1x, p1y = x + math.cos(th + half) * near, y + math.sin(th + half) * near
                local p2x, p2y = x + math.cos(th - half) * near, y + math.sin(th - half) * near
                local f1x, f1y = x + math.cos(th + half) * range, y + math.sin(th + half) * range
                local f2x, f2y = x + math.cos(th - half) * range, y + math.sin(th - half) * range
                local minX, maxX = math.min(p1x, p2x, f1x, f2x), math.max(p1x, p2x, f1x, f2x)
                local minY, maxY = math.min(p1y, p2y, f1y, f2y), math.max(p1y, p2y, f1y, f2y)
                t:ClearAllPoints()
                if t.SetVertexOffset then
                    t:SetPoint("TOPLEFT", self.ghostLayer, "TOPLEFT", minX, -minY)
                    t:SetSize(math.max(1, maxX - minX), math.max(1, maxY - minY))
                    -- corners: upper left, lower left, upper right, lower right
                    t:SetVertexOffset(1, p1x - minX, -(p1y - minY))
                    t:SetVertexOffset(2, p2x - minX, maxY - p2y)
                    t:SetVertexOffset(3, f1x - maxX, -(f1y - minY))
                    t:SetVertexOffset(4, f2x - maxX, maxY - f2y)
                else
                    -- no bending on this client: a band from the prop outward
                    local len = range - near
                    t:SetSize(len, r * 2)
                    t:SetPoint("CENTER", self.ghostLayer, "TOPLEFT", x + math.cos(th) * (near + len / 2), -(y + math.sin(th) * (near + len / 2)))
                    t:SetRotation(-th)
                end
                t:Show()
            end
        end
    end
    for k = n + 1, #shades do shades[k]:Hide() end
end

function Module:HideSight()
    self.sightKey = nil
    for _, t in ipairs(self.sightShades or {}) do t:Hide() end
end

function Module:HideRange()
    self:HideSight()
    self.rangeFill:Hide()
end

-- The ground a mortar shells: an orange disc (red when the click would fall out of reach)
function Module:ShowZone(x, y, r, bad)
    self.zoneFill:SetSize(r * 2, r * 2)
    Place(self.zoneFill, x, y)
    local c = bad and RED or { 1, 0.6, 0.2 }
    self.zoneFill:SetVertexColor(c[1], c[2], c[3], 0.3)
    self.zoneFill:Show()
end

function Module:HideZone()
    self.zoneFill:Hide()
end

-- Choosing a mortar's ground: the disc follows the cursor until a click (or right-click to cancel)
function Module:BeginAiming(t)
    if not self.running or self.overlay.current then return end
    self.aiming = t
    self:CancelPlacing()
    self:RefreshSelection()
end

function Module:CancelAiming()
    self.aiming = nil
    self:RefreshSelection()
end

function Module:UpdateAim()
    local t = self.aiming
    local x, y = self:CursorOnMap()
    if not x then
        if t.zone then self:ShowZone(t.zone.x, t.zone.y, t.s.zone) end
        return
    end
    local dx, dy = x - t.x, y - t.y
    self:ShowZone(x, y, t.s.zone, dx * dx + dy * dy > t.s.range * t.s.range)
end

function Module:BeginPlacing(key)
    if not self.running or self.overlay.current then return end
    if key == "caltrops" then
        if not self.game:CanBuyCaltrops() then self:Flash("gold"); return end
        Sound("click")
        self.selected = nil
        self.placing = key
        self:RefreshSelection()
        self.ghost:SetTexture(CALTROPS_ICON())
        self.ghost:SetSize(16, 16)
        self:RefreshShop()
        return
    end
    local def = HL.TOWER_BY_KEY[key]
    if not self.unlocked[key] then self:Flash("xp"); return end
    if self.game.gold < self.game:TowerCost(def, self.game:BestDiscountSpot()) then self:Flash("gold"); return end
    Sound("click")
    self.selected = nil
    self.placing = key
    self:RefreshSelection()
    self.ghost:SetTexture(Pick(def.icon))
    self.ghost:SetSize(26 * PIECE, 26 * PIECE)
    self:RefreshShop()
end

function Module:CancelPlacing()
    self.placing = nil
    self.ghost:Hide()
    if not self.selected then self:HideRange() end
    self:RefreshShop()
end

function Module:UpdateGhost()
    if self.aiming then return self:UpdateAim() end
    if not self.placing then return end
    local x, y = self:CursorOnMap()
    if not x then
        self.ghost:Hide(); self:HideRange()
        return
    end
    if self.placing == "caltrops" then
        -- the pile snaps to the middle of the road under the cursor
        local lane, _, cx, cy = self.game:RoadSpot(x, y)
        local bad = not lane or not self.game:CanBuyCaltrops()
        Place(self.ghost, cx or x, cy or y)
        self.ghost:Show()
        self.ghost:SetDesaturated(bad)
        self.ghost:SetAlpha(bad and 0.6 or 0.95)
        self:ShowRange(cx or x, cy or y, Game.CALTROP_R, bad)
        self:HideSight()
        return
    end
    local def = HL.TOWER_BY_KEY[self.placing]
    local bad = self.game:PlaceProblem(x, y, self.placing) ~= nil or self.game.gold < self.game:TowerCost(def, x, y)
    Place(self.ghost, x, y)
    self.ghost:Show()
    self.ghost:SetDesaturated(bad)
    self.ghost:SetAlpha(bad and 0.6 or 0.95)
    if def.base.fly then
        -- a gryphon covers its whole loop
        local cx, cy, rx = Game.LoopCentre({ x = x, y = y, s = def.base })
        self:ShowRange(cx, cy, rx + def.base.range, bad)
        self:HideSight()
    elseif def.base.range > 0 then
        local r = def.base.range
        self:ShowRange(x, y, r, bad)
        self:ShowSight(x, y, r, Game.SeesOver(def.base))
    else
        self:ShowRange(x, y, def.base.auraR or 30, bad, GOLD)
        self:HideSight()
    end
end

function Module:OnMapClick(button)
    if not self.running or self.overlay.current then return end
    if self.aiming and button == "RightButton" then self:CancelAiming(); return end
    local x, y = self:CursorOnMap()
    if not x then return end
    if self.aiming then
        local t = self.aiming
        if self.game:SetZone(t, x, y) then
            Sound("place")
            self:CancelAiming()
        else
            Sound("click")
            self:FloatText(x, y - 18, L.HL_OUT_OF_RANGE, 12, RED, 16, 0.9)
        end
        return
    end
    if self.placing == "caltrops" then
        local pile, why = self.game:PlaceCaltrops(x, y)
        if pile then
            Sound("place")
            -- shift keeps scattering
            if not IsShiftKeyDown() or not self.game:CanBuyCaltrops() then self:CancelPlacing() end
        else
            Sound("click")
            self:Flash(why == "road" and "road" or "gold")
        end
        return
    end
    if self.placing then
        local key = self.placing
        local t = self.game:Place(key, x, y)
        if t then
            Sound("place")
            -- shift keeps placing the same tower
            if not IsShiftKeyDown() or self.game.gold < self.game:TowerCost(t.def, x, y) then
                self:CancelPlacing()
                -- a mortar asks for its ground straight away (right-click keeps the auto-picked spot)
                if t.s.zone then self.selected = t; self:BeginAiming(t) end
            end
        else
            Sound("click")
            local why = self.game:PlaceProblem(x, y, key)
            self:Flash(why == "land" and "land" or why and "spot" or "gold")
        end
        return
    end
    -- choose the tower under the cursor
    local best, bestD
    for _, t in ipairs(self.game.towers) do
        local d = (t.x - x) ^ 2 + (t.y - y) ^ 2
        if d <= 16 * 16 and (not bestD or d < bestD) then best, bestD = t, d end
    end
    if best then Sound("click") end
    self.selected = best
    self:RefreshSelection()
end

function Module:Flash(why)
    local text = (why == "gold" and L.HL_NO_GOLD) or (why == "spot" and L.HL_BAD_SPOT)
        or (why == "land" and L.HL_NEED_WATER) or (why == "road" and L.HL_NEED_ROAD) or nil
    if not text then return end
    local x, y = self:CursorOnMap()
    self:FloatText(x or W / 2, (y or MAP_H / 2) - 18, text, 12, RED, 16, 0.9)
end

------------------------------------------------------------------------
-- Towers, creatures and shots on the map
------------------------------------------------------------------------
function Module:RefreshTowers()
    for _, v in pairs(self.tVis) do self.towerPool.Release(v) end
    wipe(self.tVis)
    for _, t in ipairs(self.game.towers) do
        local v = self.towerPool.Acquire()
        v.icon:SetTexture(Pick(t.def.icon))
        Place(v.icon, t.x, t.y)
        v.icon:Show(); v.base:Show(); v.shadow:Show()
        local s = t.s
        v.aura:SetShown((s.auraR and (s.auraRate or s.auraRange or s.auraDmg or s.auraDetect or s.auraArmor)) and true or false)
        local n = 0
        if t.buffed and t.buffs then
            for _, b in ipairs(BUFF_BADGES) do
                if t.buffs[b[1]] and n < #v.buff then
                    n = n + 1
                    v.buff[n]:SetTexture(Pick(b[2], "INV_Misc_QuestionMark"))
                    v.buff[n]:Show(); v.buffBack[n]:Show()
                end
            end
        end
        for i = n + 1, #v.buff do v.buff[i]:Hide(); v.buffBack[i]:Hide() end
        -- no border until the first upgrade; then the quality colours. Every
        -- piece is set shown or hidden each time: a texture is born visible,
        -- so one left alone shows as a bare white ring on a new tower.
        local q, rank = HL.Quality(t)
        if q then
            v.ring:SetVertexColor(q[1], q[2], q[3], 1)
            v.qGlow:SetVertexColor(q[1], q[2], q[3], 0.55)
        end
        v.ring:SetShown(q ~= nil)
        v.qGlow:SetShown(q ~= nil and rank >= 2)
        v.aims = t.def.key == "deathknight"
        local c = q or BRONZE
        for i = 1, CHEV.N do v.chev[i]:SetVertexColor(c[1], c[2], c[3], 1); v.chev[i]:Hide() end
        v.aimA = nil
        self.tVis[t] = v
    end
end

-- elites grow with what they carry
local BOSS_SIZE = { ogrelord = 51, whelp = 54, drake = 61, dragon = 72, onyxia = 86, steamtank = 46 }

-- Dresses `v` as creature `e`. A creature is dressed again each time it loses
-- a layer, and its pieces come off the shelf as the last wearer left them, so
-- each piece is only touched when it must change (v.d holds how it was left).
local function Dress(v, e)
    local d = v.d
    local key = e.boss or HL.LAYERS[e.layer].key
    if d.art ~= key then
        d.art = key
        v.icon:SetTexture(Pick(ENEMY_ART[key]))
    end
    local size = e.boss and (BOSS_SIZE[e.boss] or 34) or LAYER_SIZE[e.layer]
    v.size = size
    -- the gloss: a soft white spot up and to the left, as a cartoon gem catches the light
    -- (the gems with a shine: the same art added over them, PaintCreature shows it)
    local glossy = not e.boss and GEM[e.layer] and GEM[e.layer].shine ~= nil or false
    if glossy and d.shineArt ~= key then
        d.shineArt = key
        v.shine:SetTexture(Pick(ENEMY_ART[key]))
    end
    if d.gloss ~= glossy then d.gloss = glossy; v.gloss:SetShown(glossy) end
    if glossy and d.glossSize ~= size then
        d.glossSize = size
        v.gloss:SetSize(size * 0.5, size * 0.4)
        v.gloss:ClearAllPoints()
        v.gloss:SetPoint("CENTER", v.icon, "CENTER", -size * 0.17, size * 0.2)
    end
    if d.size ~= size then
        d.size = size
        v.icon:SetSize(size, size)
        -- the ring art's band ends at 90% of its square, so a big face needs a bigger square than +6
        local ring = math.max(size + 6, (size + 3) / 0.88)
        v.shadow:SetSize(ring + 6, ring + 6)
        v.rim:SetSize(ring, ring)
        v.edge:SetSize(ring + 3, ring + 3)
        -- the plate's band sits over the rim; the haze covers the gem, trailing up
        v.armor:SetSize(ring + 10, ring + 10)
        v.smoke:SetSize(ring * HAZE_SIZE, ring * HAZE_SIZE)
        v.smoke:ClearAllPoints()
        v.smoke:SetPoint("CENTER", v.icon, "CENTER", 0, ring * HAZE_RISE)
    end
    if v.rooted then v.SizeRoots() end
    local rim = e.boss or e.layer
    if d.rim ~= rim then
        d.rim = rim
        local c = (e.boss and RED) or LAYER_RIM[e.layer]
        v.rim:SetVertexColor(c[1], c[2], c[3], 1)
    end
    -- armour: a steel band; fortified, a gold one (round armour, a shell or an elite)
    local armor = (e.armored or e.fortified) and true or false
    if d.armor ~= armor then d.armor = armor; v.armor:SetShown(armor) end
    local gold = e.fortified and true or false
    if d.gold ~= gold then
        d.gold = gold
        if gold then v.armor:SetVertexColor(GOLD[1], GOLD[2], GOLD[3]) else v.armor:SetVertexColor(STEEL[1], STEEL[2], STEEL[3]) end
    end
    -- stealth: the gem faded under a grey haze;
    -- regrowing: Rejuvenation's motes rising (fainter on a stealthed gem)
    local smoky = e.stealth and true or false
    if d.smoke ~= smoky then d.smoke = smoky; v.smoke:SetShown(smoky) end
    if d.drift ~= smoky then
        d.drift = smoky
        if smoky then v.drift:Play() else v.drift:Stop() end
    end
    if e.regrow then
        v.rejuv = v.rejuv or MakeRejuv(v.frame, v.icon)
        local r = v.rejuv
        if not r.on or r.size ~= size or r.faint ~= smoky then
            r.size, r.faint = size, smoky
            r.Show(size, e.stealth)
        end
    elseif v.rejuv then
        v.rejuv.Hide()
    end
    if d.faint ~= smoky then
        d.faint = smoky
        local a = smoky and 0.4 or 1
        v.icon:SetAlpha(a); v.edge:SetAlpha(a); v.rim:SetAlpha(a); v.shadow:SetAlpha(a * 0.55); v.shine:SetAlpha(a); v.gloss:SetAlpha(a * 0.7)
        v.armor:SetAlpha(smoky and 0.7 or 1)
    end
    local bar = e.boss ~= nil or e.shell ~= nil
    if d.bar ~= bar then
        d.bar = bar
        v.hpBg:SetShown(bar)
        v.hp:SetShown(bar)
    end
    if not d.shown then
        d.shown = true
        v.icon:Show(); v.edge:Show(); v.rim:Show(); v.shadow:Show()
    end
    v.look = key
    v.layer, v.armored, v.stealth, v.fortified = e.layer, e.armored, e.stealth, e.fortified
    v.tint = nil        -- painted afresh below, in its colour and state
end

-- the states that tint a creature, by DrawEnemies' number: slowed, burning,
-- frozen, in a storm, cursed, rooted, marked
local STATE_TINT = { { 0.75, 0.9, 1 }, { 1, 0.65, 0.45 }, { 0.5, 0.75, 1 }, { 0.55, 0.45, 0.7 },
    { 0.8, 0.55, 1 }, { 0.55, 0.85, 0.4 }, { 1, 0.6, 1 } }

-- The Druid's roots by how far up the solvent path its tower is: plain bark,
-- then Corrosive, Dissolver, Liquefier. The roots stay dark; their veins and
-- the glow under them take the colour, and the last one pulses.
--   root  the tangle's tint   vein, veinA  its veins'   glowA  the glow's (0: none)
local ROOT_TIER = {
    { root = { 0.36, 0.26, 0.17 }, vein = { 0.75, 0.55, 0.3 }, veinA = 0.12, glowA = 0 },
    { root = { 0.25, 0.27, 0.16 }, vein = { 0.55, 0.9, 0.25 }, veinA = 0.45, glowA = 0.1 },
    { root = { 0.26, 0.23, 0.12 }, vein = { 1, 0.85, 0.2 }, veinA = 0.55, glowA = 0.18 },
    { root = { 0.16, 0.24, 0.12 }, vein = { 0.35, 1, 0.25 }, veinA = 0.65, glowA = 0.3, pulse = true },
}

local function PaintRoots(v, t)
    local r, vn = t.root, t.vein
    v.rootBack:SetVertexColor(r[1], r[2], r[3])
    v.rootFront:SetVertexColor(r[1], r[2], r[3])
    v.rootBackVein:SetVertexColor(vn[1], vn[2], vn[3], t.veinA)
    v.rootFrontVein:SetVertexColor(vn[1], vn[2], vn[3], t.veinA)
    v.rootGlow:SetVertexColor(vn[1], vn[2], vn[3], t.glowA)
    v.rootGlow:SetShown(t.glowA > 0)
    if t.pulse then
        if not v.rootPulse:IsPlaying() then v.rootPulse:Play() end
    else
        v.rootPulse:Stop()
    end
end

-- Where a creature or shot is drawn: between where it stood before the last
-- step and where it stands now, by how far the clock is into the next step
-- (steps are 1/30 s, frames usually shorter). A jump (spawned, knocked back
-- far) draws where it is.
local function Between(o, f)
    local ox, x = o.ox, o.x
    if not ox or f >= 1 then return x, o.y end
    local dx, dy = x - ox, o.y - o.oy
    if dx * dx + dy * dy > 3600 then return x, o.y end
    return ox + dx * f, o.oy + dy * f
end

-- The Death Knight's chevron rides the ring round to where it last aimed:
-- a flat, solid arrowhead whose sides curve inward to the tip, built from
-- CHEV.N stripes across the heading (screen space: y up).
local CHEV_R = TOWER_RING_SIZE / 2 + 5
function Module:DrawAims()
    for t, v in pairs(self.tVis) do
        if v.aims and t.angle and t.angle ~= v.aimA then
            v.aimA = t.angle
            local ux, uy = math.cos(t.angle), -math.sin(t.angle)
            local rot = math.atan2(uy, ux)
            for i = 1, CHEV.N do
                local s = (i - 1) / (CHEV.N - 1)          -- 0 at the base, 1 at the tip
                local w = math.max(1.5, CHEV.W * (1 - s) ^ 1.7)
                local at = CHEV_R - CHEV.LEN * (1 - s)
                local bar = v.chev[i]
                bar:SetSize(CHEV.LEN / (CHEV.N - 1) + 0.8, w)
                bar:SetRotation(rot)
                bar:ClearAllPoints()
                bar:SetPoint("CENTER", v.icon, "CENTER", ux * at, uy * at)
                bar:Show()
            end
        end
    end
end

function Module:DrawEnemies()
    local g = self.game
    self.frameNo = self.frameNo + 1
    local stamp = self.frameNo
    local now = g.t
    local f = g.state == "WAVE" and math.min(1, (g.stepDebt or 0) / Game.STEP) or 1
    self.stepF = f
    local pool = self.enemyPool
    -- the fallen give their pieces back first, so what they cracked into reuses them
    for e, v in pairs(self.eVis) do
        if e.dead then
            pool.Release(v)
            self.eVis[e] = nil
        end
    end
    local built = 0
    for _, e in ipairs(g.enemies) do
        local v = self.eVis[e]
        if not v and (pool.Spare() > 0 or built < ENEMY_BUILDS) then
            -- a creature built from nothing is two dozen widgets: an elite
            -- breaking open can't ask for hundreds at once, so past
            -- ENEMY_BUILDS the rest wait a frame or two to be drawn
            if pool.Spare() == 0 then built = built + 1 end
            v = pool.Acquire()
            v.frame:Show()
            self.eVis[e] = v
        end
        if v then
            if v.eid ~= e.id then
                -- the earlier a creature set out, the further ahead it walks: on top
                v.eid = e.id
                v.frame:SetFrameLevel(self.enemyLayer:GetFrameLevel() + 1 + (ENEMY_BAND - e.id % ENEMY_BAND))
            end
            if v.look == nil or v.layer ~= e.layer or v.armored ~= e.armored or v.stealth ~= e.stealth or v.fortified ~= e.fortified then Dress(v, e) end
            -- held still (frozen, rooted, stunned): nothing to move
            local x, y = Between(e, f)
            if v.px ~= x or v.py ~= y then
                v.px, v.py = x, y
                Place(v.icon, x, y)
            end
            local tint = (e.freezeT > now and 3) or (e.faerieT and e.faerieT > now and 7) or (e.stormT and e.stormT > now and 4) or (e.rootT and e.rootT > now and 6)
                or ((e.slowT > now or (e.glueT and e.glueT > now)) and 1) or 0
            if v.tint ~= tint then
                v.tint = tint
                -- a creature's paint is its layer's (an elite's: none) in its state's tint
                local paint = (e.boss and 0 or e.layer) * 8 + tint
                if v.d.paint ~= paint then
                    v.d.paint = paint
                    PaintCreature(v.icon, v.look, not e.boss and e.layer or nil,
                        STATE_TINT[tint] or nil, v.shine)
                end
            end
            local glued = e.glueT and e.glueT > now
            local rooted = glued or (e.rootT and e.rootT > now) or false
            if (v.rooted or false) ~= rooted then
                v.rooted = rooted
                if rooted then
                    if v.roots[1] then v.SizeRoots() else v.MakeRoots() end
                end
                for _, r in ipairs(v.roots) do r:SetShown(rooted) end
                if not rooted then v.rootPulse:Stop(); v.rootTier = nil end
            end
            if rooted then
                local dot = glued and e.glueDotRate or 0
                local tier = (dot >= 10 and 4) or (dot >= 2 and 3) or (dot > 0 and 2) or 1
                if v.rootTier ~= tier then
                    v.rootTier = tier
                    PaintRoots(v, ROOT_TIER[tier])
                end
            end
            local hpw = (e.boss and math.max(1, math.floor(52 * e.hp / e.maxHp)))
                or (e.shell and e.maxShell and math.max(1, math.floor(52 * e.shell / e.maxShell))) or nil
            if hpw and hpw ~= v.hpw then v.hpw = hpw; v.hp:SetWidth(hpw) end
            v.stamp = stamp
        end
    end
    for e, v in pairs(self.eVis) do
        if v.stamp ~= stamp then
            pool.Release(v)
            self.eVis[e] = nil
        end
    end
    -- in a wave, a few spare creatures are kept built ahead, one a frame,
    -- so the next elite to break open is met from the shelf
    if g.state == "WAVE" and built == 0 and pool.Spare() < ENEMY_SPARE then pool.Stock() end
end

-- How each style of shot looks in flight. One rule for all of them: a small
-- painted sprite in a dark outline, so it reads on the pale road, the dark marble and over a gem
-- alike, and at most a streak behind it for speed. No particle trails.
--   sprite  the art (square; it points along +x)     size  its side, field units
--   turn    "point" (along its flight) or "spin"     tail  streak length (0: none)
--   color   orbs: the spell's colour (the art is grey); others: the streak's
--   glow    a soft light under a spell               lob   a thrown arc's height
-- Upgrades: the shot grows a little, takes its path's colour, and a shot
-- without a streak gains one once well upgraded.
local PALE = { 0.95, 0.9, 0.78 }
local SHOT_LOOK = {
    arrow = { sprite = "bolt", size = 24, turn = "point", tail = 0, color = PALE },
    -- the Impaler: the same bolt, heavier; Sniper Shot: bigger and fast, with a long streak
    spikeball = { sprite = "bolt", size = 30, turn = "point", tail = 0, color = PALE },
    sniper = { sprite = "bolt", size = 36, turn = "point", tail = 40, color = PALE },
    knife = { sprite = "gemwaves/shot_knife", size = 22, turn = "point", tail = 0, color = PALE },
    axe = { sprite = "gemwaves/shot_axe", size = 18, turn = "spin", tail = 0, color = PALE },
    cannon = { sprite = "gemwaves/shot_ball", size = 14, tail = 14, color = { 0.55, 0.52, 0.48 } },
    glue = { sprite = "gemwaves/shot_glue", size = 15, turn = "point", tail = 0, color = { 0.7, 1, 0.35 } },
    bomb = { sprite = "gemwaves/shot_bomb", size = 17, tail = 0, lob = 30, color = { 1, 0.8, 0.4 } },
    missile = { orb = true, size = 10, tail = 22, glow = 20, flicker = true, color = FLAME },
    pyro = { orb = true, size = 15, tail = 34, glow = 30, flicker = true, color = { 1, 0.35, 0.1 } },
    arcane = { orb = true, size = 10, tail = 20, glow = 20, color = { 0.65, 0.5, 1 } },
}
local SHOT_ART, ORB, TAIL = {}, "gemwaves/shot_orb", "gemwaves/shot_tail"
for _, look in pairs(SHOT_LOOK) do SHOT_ART[look] = Media.Tex(look.orb and ORB or look.sprite) end

function Module:DrawShots(dt)
    local g = self.game
    local stamp = self.frameNo
    local now = GetTime()
    for _, sh in ipairs(g.shots) do
        local look = SHOT_LOOK[sh.style] or SHOT_LOOK.arrow
        local v = self.sVis[sh]
        if not v then
            v = self.shotPool.Acquire()
            self.sVis[sh] = v
            local power = sh.power or 0
            local scale = 1 + 0.07 * power
            local tint = HL.ShotTint(sh)
            local c = tint or look.color
            v.core:SetTexture(SHOT_ART[look])
            v.core:SetRotation(0)
            v.coreRot, v.tailRot = 0, nil
            if look.orb then
                -- a spell: the grey orb in its colour, a white heart, a soft light
                local k = 0.35
                v.core:SetVertexColor(c[1] + (1 - c[1]) * k, c[2] + (1 - c[2]) * k, c[3] + (1 - c[3]) * k)
            else
                v.core:SetVertexColor(1, 1, 1)
            end
            v.size = look.size * scale
            v.core:SetSize(v.size, v.size)
            v.core:Show()
            local glow = (look.glow or 0) * scale
            if glow > 0 then
                v.glow:SetVertexColor(c[1], c[2], c[3], 0.7)
                v.glow:SetSize(glow, glow)
                v.glow:Show()
                v.glowOn = true
            end
            -- the streak: the look's own, or one in the path's colour once upgraded
            local tail = look.tail > 0 and look.tail * (1 + 0.12 * power) or (power >= 2 and tint and not look.lob and 12 + 3 * power) or 0
            if tail > 0 then
                v.tail:SetVertexColor(c[1], c[2], c[3], look.orb and 0.9 or 0.75)
                v.tail:SetSize(tail, math.max(4, v.size * (look.orb and 0.9 or 0.45)))
                v.tail:Show()
                v.tailOn = true
            end
            if look.lob then
                v.shade:SetSize(v.size * 0.8, v.size * 0.4)
                v.shade:Show()
                v.shadeOn = true
            end
            v.glowSize, v.tailLen = glow, tail
            v.core:SetAlpha(1); v.glow:SetAlpha(1); v.tail:SetAlpha(1)
            v.alpha = 1
            v.seed = math.random() * 6
        end
        local x, y = Between(sh, self.stepF or 1)
        if look.lob then
            -- a bomb is thrown in an arc, its shadow running on the ground beneath
            local left = math.sqrt((sh.tx - x) ^ 2 + (sh.ty - y) ^ 2)
            local p = 1 - math.min(1, left / sh.dist0)
            local h = math.sin(p * math.pi) * look.lob * math.min(1, sh.dist0 / 80)
            Place(v.shade, x, y + v.size * 0.35)
            v.shade:SetAlpha(0.55 - h / look.lob * 0.3)
            y = y - h
        end
        Place(v.core, x, y)
        if v.glowSize > 0 then
            Place(v.glow, x, y)
            if look.flicker then
                local s = v.glowSize * (0.9 + 0.1 * math.sin(now * 31 + v.seed))
                v.glow:SetSize(s, s)
            end
        end
        if look.turn == "spin" then v.core:SetRotation(now * 9 + v.seed) end
        if look.turn == "point" or v.tailLen > 0 then
            local dx, dy
            if sh.ux then dx, dy = sh.ux, sh.uy else dx, dy = sh.tx - sh.x, sh.ty - sh.y end
            local a = -math.atan2(dy, dx)
            if look.turn == "point" and a ~= v.coreRot then v.coreRot = a; v.core:SetRotation(a) end
            if v.tailLen > 0 then
                -- the streak starts at the shot's middle and runs back along its path
                local d = math.sqrt(dx * dx + dy * dy)
                if d > 0 then
                    local back = v.tailLen / 2 - (look.orb and 0 or v.size * 0.15)
                    Place(v.tail, x - dx / d * back, y - dy / d * back)
                    if a ~= v.tailRot then v.tailRot = a; v.tail:SetRotation(a) end
                end
            end
        end
        -- a straight shot that has met nothing fades over its last stretch
        if sh.straight then
            local a = math.min(1, sh.left / 35)
            if a ~= v.alpha then v.alpha = a; v.core:SetAlpha(a); v.glow:SetAlpha(a); v.tail:SetAlpha(a) end
        end
        v.stamp = stamp
    end
    for sh, v in pairs(self.sVis) do
        if v.stamp ~= stamp then
            self.shotPool.Release(v)
            self.sVis[sh] = nil
        end
    end
end

------------------------------------------------------------------------
-- Effects: plain records, no closures, a fixed cap
------------------------------------------------------------------------
function Module:AddFx(kind, obj, life, a, b, c, d, r, k)
    if #self.fx >= MAX_FX then
        if kind == "text" then self.textPool.Release(obj)
        elseif kind == "beam" then self.linePool.Release(obj)
        else self.texPool.Release(obj) end
        return
    end
    -- the records are kept and reused, so a busy field makes no garbage
    local free = self.fxFree
    local f = free[#free]
    if f then free[#free] = nil else f = {} end
    f.kind, f.tex, f.t, f.life, f.x1, f.y1, f.x2, f.y2, f.r, f.k = kind, obj, 0, life, a, b, c, d, r, k or 1
    self.fx[#self.fx + 1] = f
end

function Module:Ring(x, y, r, color, life, k)
    if #self.fx >= MAX_FX - 10 then return end
    local tex = self.texPool.Acquire()
    tex:SetTexture(Media.Tex("ring"))
    tex:SetBlendMode("ADD")
    tex:SetVertexColor(color[1], color[2], color[3])
    Place(tex, x, y)
    tex:Show()
    self:AddFx("ring", tex, life or 0.3, x, y, nil, nil, r, k)
end

function Module:Flare(x, y, size, color, life, k)
    if #self.fx >= MAX_FX - 10 then return end
    local tex = self.texPool.Acquire()
    tex:SetTexture(Media.Tex("glow"))
    tex:SetBlendMode("ADD")
    tex:SetVertexColor(color[1], color[2], color[3])
    Place(tex, x, y)
    tex:Show()
    self:AddFx("flare", tex, life or 0.25, x, y, nil, nil, size, k)
end

-- A mote of light; with a velocity (vx, vy a second) it drifts as it fades.
function Module:Spark(x, y, color, size, life, vx, vy)
    if #self.fx >= MAX_FX - 25 then return end
    local tex = self.texPool.Acquire()
    tex:SetTexture(Media.Tex("spark"))
    tex:SetBlendMode("ADD")
    tex:SetVertexColor(color[1], color[2], color[3])
    Place(tex, x, y)
    tex:Show()
    self:AddFx("spark", tex, life or 0.25, x, y, vx, vy, size or 14)
end

-- Blizzard's sparkle: it swells, turns and goes out (frost, the stars).
function Module:Star(x, y, color, size, life, k)
    if #self.fx >= MAX_FX - 25 then return end
    local tex = self.texPool.Acquire()
    tex:SetTexture(STAR)
    tex:SetBlendMode("ADD")
    tex:SetVertexColor(color[1] * 0.5 + 0.5, color[2] * 0.5 + 0.5, color[3] * 0.5 + 0.5)
    tex:SetRotation(math.random() * 1.5)
    Place(tex, x, y)
    tex:Show()
    self:AddFx("star", tex, life or 0.3, x, y, nil, nil, size or 14, k)
end

-- A puff of dark smoke after a blast, spreading as it thins.
function Module:Puff(x, y, size, life)
    if #self.fx >= MAX_FX - 25 then return end
    local tex = self.texPool.Acquire()
    tex:SetTexture(Media.Tex("glow"))
    tex:SetBlendMode("BLEND")
    tex:SetVertexColor(SMOKE[1], SMOKE[2], SMOKE[3])
    Place(tex, x, y)
    tex:Show()
    self:AddFx("puff", tex, life or 0.5, x, y - 2, nil, nil, size)
end

-- A blade strike: two bright streaks crossing over the target, opening out
-- as they fade, and a flash where they cross. Upgrades make it bigger and
-- give it the path's colour (green poison, gold steel).
function Module:Slash(x, y, color, power)
    if #self.fx >= MAX_FX - 20 then return end
    power = power or 0
    local len = (22 + 4 * power) * 1.25
    local a = math.random() * math.pi
    for k = 0, 1 do
        local tex = self.texPool.Acquire()
        tex:SetTexture(Media.Tex("dot"))
        tex:SetBlendMode("ADD")
        tex:SetVertexColor(color[1], color[2], color[3])
        tex:SetRotation(a + k * 1.25)
        Place(tex, x, y)
        tex:Show()
        self:AddFx("slash", tex, 0.2, x, y, (3 + power * 0.4) * 1.25, nil, len)
    end
    self:Flare(x, y, (18 + 3 * power) * 1.25, color, 0.15)
end

local BEAM_RED, STORM_PALE = { 1, 0.3, 0.25 }, { 0.85, 0.75, 1 }
function Module:Beam(x1, y1, x2, y2, color, thickness)
    if #self.fx >= MAX_FX - 10 then return end
    local line = self.linePool.Acquire()
    local c = color or BEAM_RED
    line:SetColorTexture(c[1], c[2], c[3], 1)
    line:SetThickness(thickness or 3)
    line:SetStartPoint("TOPLEFT", self.fxLayer, x1, -y1)
    line:SetEndPoint("TOPLEFT", self.fxLayer, x2, -y2)
    line:Show()
    self:AddFx("beam", line, 0.1)
end

-- Chain Lightning: a jagged bolt from point to point, with a flash at each.
function Module:Lightning(points, storm)
    local c = storm and STORM_PALE or STORM
    for i = 1, #points - 2, 2 do
        local x1, y1, x2, y2 = points[i], points[i + 1], points[i + 2], points[i + 3]
        local mx = (x1 + x2) / 2 + (math.random() - 0.5) * 14
        local my = (y1 + y2) / 2 + (math.random() - 0.5) * 14
        self:Beam(x1, y1, mx, my, c, storm and 5 or 4)
        self:Beam(mx, my, x2, y2, c, storm and 5 or 4)
        if i > 1 then self:Flare(x1, y1, 16, c, 0.15) end
    end
    local n = #points
    if n >= 4 then self:Flare(points[n - 1], points[n], 16, c, 0.15) end
end

-- Totems on the road: the Shaman's icon on a small dark plinth, fading as
-- its charges run out.
-- Gryphon riders over the field: the mount, its shadow on the ground below
-- (well off to the side: it flies high), banking with its loop.
function Module:DrawFliers()
    local stamp = self.frameNo
    local list = self.flierList or {}
    self.flierList = list
    for i = #list, 1, -1 do list[i] = nil end
    for _, t in ipairs(self.game.towers) do
        list[#list + 1] = t
        if t.subList then for _, sub in ipairs(t.subList) do list[#list + 1] = sub end end
        if t.temps then for _, tp in ipairs(t.temps) do list[#list + 1] = tp.sub end end
    end
    for n, t in ipairs(list) do
        if t.fly then
            for k, p in ipairs(t.fly) do
                local key = n * 10 + k
                local v = self.fVis[key]
                if not v or v.src ~= t then
                    if v then self.flierPool.Release(v) end
                    v = self.flierPool.Acquire()
                    v.src = t
                    v.icon:SetTexture(Pick(t.s.riderIcon or t.def.icon))
                    v.icon:Show(); v.shadow:Show(); v.wings:Show()
                    v.fx, v.fa = nil, nil
                    self.fVis[key] = v
                end
                -- the sim steps slower than the frames: placed again only when it has moved
                if p.x ~= v.fx or p.y ~= v.fy then
                    v.fx, v.fy = p.x, p.y
                    Place(v.shadow, p.x + 9, p.y + 14)
                    Place(v.wings, p.x, p.y)
                    Place(v.icon, p.x, p.y)
                end
                if p.angle ~= v.fa then
                    v.fa = p.angle
                    v.wings:SetRotation(-p.angle - math.pi / 2)    -- spread across its flight
                end
                -- Storm: hammers spinning round the rider
                local n = t.s.orbit and t.orbitA and t.s.orbit or 0
                for i = 1, math.max(n, #v.orbs) do
                    local o = v.orbs[i]
                    if i <= n then
                        if not o then
                            o = self.shotLayer:CreateTexture(nil, "ARTWORK", nil, 5)
                            o:SetTexture(Media.Tex("spark"))
                            o:SetBlendMode("ADD")
                            o:SetVertexColor(STORM[1], STORM[2], STORM[3])
                            o:SetSize(22, 22)
                            v.orbs[i] = o
                        end
                        local hx, hy = Game.OrbitPoint(t, p, i)
                        if hx ~= o.hx or hy ~= o.hy then o.hx, o.hy = hx, hy; Place(o, hx, hy) end
                        if not o.on then o.on = true; o:Show() end
                    elseif o and o.on then
                        o.on = false
                        o:Hide()
                    end
                end
                v.stamp = stamp
            end
        end
    end
    for key, v in pairs(self.fVis) do
        if v.stamp ~= stamp then
            self.flierPool.Release(v)
            self.fVis[key] = nil
        end
    end
end

-- The caltrop piles on the road, each with the spikes it has left.
function Module:DrawCaltrops()
    local stamp = self.frameNo
    for _, p in ipairs(self.game.caltrops) do
        local v = self.mVis[p]
        if not v then
            v = self.caltropPool.Acquire()
            self.mVis[p] = v
            v.icon:SetTexture(CALTROPS_ICON())
            v.icon:Show(); v.base:Show(); v.count:Show()
            Place(v.icon, p.x, p.y)
        end
        if v.left ~= p.left then
            v.left = p.left
            v.count:SetText(p.left)
        end
        v.stamp = stamp
    end
    for p, v in pairs(self.mVis) do
        if v.stamp ~= stamp then
            self.caltropPool.Release(v)
            self.mVis[p] = nil
        end
    end
end

function Module:FloatText(x, y, text, size, color, rise, life)
    local fs = self.textPool.Acquire()
    -- the map is drawn zoomed out; its words keep their size on screen
    fs:SetFont(Friz(), math.floor((size + 2) / ZOOM + 0.5), "OUTLINE")
    fs:SetTextColor(color[1], color[2], color[3])
    fs:SetText(text)
    Place(fs, x, y)
    fs:Show()
    self:AddFx("text", fs, life or 1, x, y, nil, rise or 20)
end

function Module:UpdateFx(dt)
    local fx = self.fx
    local i = 1
    while i <= #fx do
        local f = fx[i]
        f.t = f.t + dt
        local p = f.t / f.life
        if p >= 1 then
            if f.kind == "text" then self.textPool.Release(f.tex)
            elseif f.kind == "beam" then self.linePool.Release(f.tex)
            else self.texPool.Release(f.tex) end
            fx[i] = fx[#fx]
            fx[#fx] = nil
            f.tex = nil
            self.fxFree[#self.fxFree + 1] = f
        else
            local tex = f.tex
            if f.kind == "ring" then
                local s = f.r * 2 * (0.25 + 0.75 * (1 - (1 - p) ^ 2))
                tex:SetSize(s, s)
                tex:SetAlpha((1 - p) * f.k)
            elseif f.kind == "flare" then
                local s = f.r * (0.6 + 0.6 * p)
                tex:SetSize(s, s)
                tex:SetAlpha((f.k or 0.9) * (1 - p))
            elseif f.kind == "spark" then
                local s = f.r * (1 - p * 0.5)
                tex:SetSize(s, s)
                tex:SetAlpha(1 - p)
                if f.x2 then Place(tex, f.x1 + f.x2 * f.t, f.y1 + f.y2 * f.t) end
            elseif f.kind == "star" then
                local s = f.r * (0.4 + 0.8 * math.sin(p * math.pi))
                tex:SetSize(s, s)
                tex:SetRotation(p * 1.2 + f.r)
                tex:SetAlpha((1 - p * p) * f.k)
            elseif f.kind == "puff" then
                local s = f.r * (0.6 + 0.7 * p)
                tex:SetSize(s, s)
                tex:SetAlpha(0.5 * (1 - p))
                Place(tex, f.x1, f.y1 - 8 * p)
            elseif f.kind == "slash" then
                tex:SetSize(f.r * (0.55 + 0.6 * p), f.x2 * (1 - 0.5 * p))
                tex:SetAlpha(1 - p * p)
            elseif f.kind == "beam" then
                tex:SetAlpha(1 - p)
            else
                Place(tex, f.x1, f.y1 - f.y2 * (1 - (1 - p) ^ 3))
                tex:SetAlpha(p < 0.65 and 1 or (1 - (p - 0.65) / 0.35))
            end
            i = i + 1
        end
    end
end

function Module:ClearFx()
    for _, f in ipairs(self.fx) do
        if f.kind == "text" then self.textPool.Release(f.tex)
        elseif f.kind == "beam" then self.linePool.Release(f.tex)
        else self.texPool.Release(f.tex) end
        f.tex = nil
        self.fxFree[#self.fxFree + 1] = f
    end
    wipe(self.fx)
end

------------------------------------------------------------------------
-- Menus
------------------------------------------------------------------------
function Module:CreatePages()
    local menu = self.overlay:AddPage("menu")
    -- the hub's dress, as Peg'gul's menu: a marble board, the game's name over bronze trim, the
    -- map and difficulty pickers, one big way in (carry on, or play), then a row of icons
    local board = Widgets.MenuBoard(menu, 368, 400)
    board:SetPoint("CENTER", menu, "CENTER", 0, 0)
    Widgets.MenuHeading(board, "HL_NAME")

    local mapCycler = Widgets.Cycler(board, 260, function(dir)
        local s = self:Settings()
        local i = HL.MAP_BY_KEY[s.map].index
        s.map = HL.MAPS[(i - 1 + dir) % #HL.MAPS + 1].key
        self:PreviewMenuMap()
        menu.refresh()
    end)
    mapCycler:SetPoint("TOP", board, "TOP", 0, -72)
    local mapNote = Widgets.Text(board, 11, "gray")
    mapNote:SetPoint("TOP", mapCycler, "BOTTOM", 0, -2)
    local diffCycler = Widgets.Cycler(board, 260, function(dir)
        local s = self:Settings()
        local i = HL.DIFF_BY_KEY[s.difficulty].index
        s.difficulty = HL.DIFFICULTIES[(i - 1 + dir) % #HL.DIFFICULTIES + 1].key
        menu.refresh()
        ns.Window:UpdateSidebar()
    end)
    diffCycler:SetPoint("TOP", mapNote, "BOTTOM", 0, -6)

    local function NewGame()
        if not self:MapUnlocked(HL.MAP_BY_KEY[self:Settings().map]) then return end
        ns.ConfirmNewGame("GemWaves", self:Settings().save ~= nil, function() self:NewRun() end)
    end
    -- carry on with the saved run, or with none, play the map picked
    local primary = Widgets.CategoryButton(board, "questing", function()
        if self:Settings().save then self:ContinueRun() else NewGame() end
    end, 304, 46, 15)
    local play = Widgets.Button(board, 304, 26, "HL_PLAY", NewGame)
    local I = "Interface\\Icons\\"
    local towers = Widgets.IconTile(board, 36, I .. "Ability_TownWatch", "HL_TOWERS", function() self.overlay:Show("towers") end)
    local guide = Widgets.IconTile(board, 36, I .. "INV_Misc_Book_09", "HL_GUIDE", function() self.overlay:Show("guide") end)
    local xpLine = Widgets.Text(board, 12, "gold")
    local tipLine = Widgets.DailyTip(board, "HL_TIP_")
    tipLine:ClearAllPoints()
    tipLine:SetPoint("BOTTOM", board, "BOTTOM", 0, 20)

    menu.refresh = function()
        tipLine.refresh()
        local s = self:Settings()
        local map = HL.MAP_BY_KEY[s.map]
        local open = self:MapUnlocked(map)
        mapCycler.label:SetText((open and "" or "|cff888888") .. L["HL_MAP_" .. map.key:upper()] .. (open and "" or "|r"))
        if open then
            mapNote:SetText(self:MedalIcons(map.key, 13))
        else
            local before = HL.MAPS[map.index - 1]
            mapNote:SetText(L.HL_MAP_LOCKED:format(L["HL_MAP_" .. before.key:upper()]))
        end
        diffCycler.label:SetText(L.HL_DIFF_LINE:format(L["HL_DIFF_" .. s.difficulty:upper()], HL.DIFF_BY_KEY[s.difficulty].waves))
        local save = s.save
        -- a locked map can't be played: the big button goes grey with nothing saved to carry on
        local live = save ~= nil or open
        primary:SetEnabled(live)
        primary:SetAlpha(live and 1 or 0.5)
        primary.label:SetText(save and L.HL_CONTINUE:format((save.wave or 0) + 1) or L.HL_PLAY)
        play:SetEnabled(open)
        -- down the board: the big button, Play under it while a run is saved, then the icons
        local y = -168
        primary:SetPoint("TOP", board, "TOP", 0, y)
        y = y - 46 - 10
        play:SetShown(save ~= nil)
        if save then
            play:SetPoint("TOP", board, "TOP", 0, y)
            y = y - 26 - 6
        end
        y = y - 20
        Widgets.TileRow(board, { towers, guide }, y, 90)
        y = y - 36 - 26
        xpLine:SetPoint("TOP", board, "TOP", 0, y)
        xpLine:SetText(L.HL_XP:format(ns.FormatNumber(s.xp)))
        y = y - 16
        board:SetHeight(-y + 20 + 34)
        self:PreviewMenuMap()
    end

    self:CreateTowersPage()

    -- paused: the menu's board, smaller: Resume the big button, Menu under it, the Guide's icon
    local pause = self.overlay:AddPage("pause")
    local pauseBoard = Widgets.MenuBoard(pause, 368, 262)
    pauseBoard:SetPoint("CENTER", pause, "CENTER", 0, 0)
    Widgets.MenuHeading(pauseBoard, "PAUSED")
    local landed = Widgets.Text(pauseBoard, 13, "blue")
    landed:SetPoint("TOP", pauseBoard, "TOP", 0, -68)
    local resume = Widgets.CategoryButton(pauseBoard, "questing", function() self:Resume() end, 304, 46, 15)
    resume:SetPoint("TOP", pauseBoard, "TOP", 0, -88)
    Widgets.OnRefresh(function() resume.label:SetText(L.RESUME) end)
    local pauseMenu = Widgets.Button(pauseBoard, 304, 26, "MENU", function() self:ShowMenu() end)
    pauseMenu:SetPoint("TOP", resume, "BOTTOM", 0, -10)
    local pauseGuide = Widgets.IconTile(pauseBoard, 36, "Interface\\Icons\\INV_Misc_Book_09", "HL_GUIDE", function()
        self.guideFromPause = true
        self.overlay:Show("guide")
    end)
    pauseGuide:SetPoint("TOP", pauseMenu, "BOTTOM", 0, -20)
    pause.refresh = function(data)
        self.pauseInfo = data
        landed:SetText((data and data.landed) and L.LANDED or "")
    end

    local over = self.overlay:AddPage("over")
    -- the menus' board under each end screen, round its lines and buttons
    Widgets.MenuBack(over).Fit(-34, -230 - 32 - 26 - 22)
    local overTitle = Widgets.PageTitle(over, "GAME_OVER", -60)
    local final = Widgets.Text(over, 18, "white")
    final:SetPoint("TOP", overTitle, "BOTTOM", 0, -12)
    local reached = Widgets.Text(over, 13, "blue")
    reached:SetPoint("TOP", final, "BOTTOM", 0, -8)
    local record = Widgets.Text(over, 14, "gold")
    record:SetPoint("TOP", reached, "BOTTOM", 0, -8)
    local again = Widgets.Button(over, 200, 26, "AGAIN", function() self:NewRun() end)
    local overMenu = Widgets.Button(over, 200, 26, "MENU", function() self:ShowMenu() end)
    Widgets.Stack(over, { again, overMenu }, -230)
    -- played out: the title drops in, the medals count up, the lines rise in (UI/EndScreen.lua)
    local overShow = ns.EndScreen.New(self.overlay, over, {
        title = overTitle, score = final, lines = { reached, record }, record = record, buttons = { again, overMenu },
    })
    over.refresh = function(data)
        final:SetText(self:FormatScore(data.score))
        reached:SetText(L.HL_REACHED:format(data.wave, L["HL_MAP_" .. data.map:upper()], L["HL_DIFF_" .. data.diff:upper()]))
        record:SetText(data.rank == 1 and L.NEW_RECORD or "")
        overShow:Play({ record = data.rank == 1, score = data.score, format = function(n) return self:FormatScore(n) end })
    end

    local won = self.overlay:AddPage("won")
    Widgets.MenuBack(won).Fit(-34, -220 - 32 - 26 - 22)
    local wonTitle = Widgets.PageTitle(won, "HL_WON", -60)
    local wonLine = Widgets.Text(won, 13, "white")
    wonLine:SetPoint("TOP", wonTitle, "BOTTOM", 0, -12)
    wonLine:SetWidth(SCREEN_W - 60)
    local unlockLine = Widgets.Text(won, 14, "gold")
    unlockLine:SetPoint("TOP", wonLine, "BOTTOM", 0, -10)
    local keepGoing = Widgets.Button(won, 220, 26, "HL_FREEPLAY", function()
        self.game:ContinueFreeplay()
        self.overlay:Hide()
        self:SaveRun()
        self:RefreshControls()
    end)
    local finish = Widgets.Button(won, 220, 26, "HL_FINISH", function() self:FinishRun() end)
    Widgets.Stack(won, { keepGoing, finish }, -220)
    local wonShow = ns.EndScreen.New(self.overlay, won, {
        title = wonTitle, lines = { wonLine, unlockLine }, medal = unlockLine, buttons = { keepGoing, finish },
    })
    won.refresh = function(data)
        local waves = HL.DIFF_BY_KEY[data.diff] and HL.DIFF_BY_KEY[data.diff].waves or HL.WIN_WAVE
        wonLine:SetText(L.HL_WON_LINE:format(waves, L["HL_MAP_" .. data.map:upper()], L["HL_DIFF_" .. data.diff:upper()]))
        local unlock = data.newMap and L.HL_MAP_UNLOCKED:format(L["HL_MAP_" .. data.newMap:upper()]) or ""
        local medal = data.flawless and L.HL_MEDAL_EARNED:format(L["HL_DIFF_" .. data.diff:upper()]) or L.HL_NO_MEDAL
        unlockLine:SetText(medal .. (unlock ~= "" and ("\n" .. unlock) or ""))
        wonShow:Play({ won = true, medal = not data.resumed and (data.flawless or data.newMap ~= nil), flawless = data.flawless })
    end
end

local TOWERS_PER_PAGE = 7

function Module:CreateTowersPage()
    local page = self.overlay:AddPage("towers")
    Widgets.PageTitle(page, "HL_TOWERS", -22)
    local xp = Widgets.Text(page, 12, "gold")
    xp:SetPoint("TOP", 0, -58)
    local rows = {}
    for i = 1, TOWERS_PER_PAGE do
        local y = -80 - (i - 1) * 41
        local icon = page:CreateTexture(nil, "ARTWORK")
        icon:SetSize(30, 30)
        icon:SetPoint("TOPLEFT", 30, y)
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local name = Widgets.Text(page, 13, "gold")
        name:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, 0)
        local desc = Widgets.Text(page, 10, "white")
        desc:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -2)
        desc:SetWidth(SCREEN_W - 110)
        desc:SetJustifyH("LEFT")
        local status = Widgets.Text(page, 10, "blue")
        status:SetPoint("TOPRIGHT", page, "TOPRIGHT", -26, y - 1)
        rows[i] = { icon = icon, name = name, desc = desc, status = status }
    end
    local pages = math.ceil(#HL.TOWERS / TOWERS_PER_PAGE)
    page.at = 1
    local pager = Widgets.Cycler(page, 160, function(dir)
        page.at = (page.at - 1 + dir) % pages + 1
        page.refresh()
    end)
    pager:SetPoint("BOTTOM", 0, 50)
    local back = Widgets.Button(page, 200, 26, "BACK", function() self.overlay:Show("menu") end)
    back:SetPoint("BOTTOM", 0, 18)
    page.refresh = function()
        local s = self:Settings()
        self:Unlocks()
        xp:SetText(L.HL_XP:format(ns.FormatNumber(s.xp)))
        pager.label:SetText(L.HL_PAGE:format(page.at, pages))
        for i, r in ipairs(rows) do
            local def = HL.TOWERS[(page.at - 1) * TOWERS_PER_PAGE + i]
            r.icon:SetShown(def ~= nil); r.name:SetShown(def ~= nil); r.desc:SetShown(def ~= nil); r.status:SetShown(def ~= nil)
            if def then
                local key = def.key:upper()
                local open = self.unlocked[def.key]
                r.icon:SetTexture(Pick(def.icon))
                r.icon:SetDesaturated(not open)
                r.name:SetText(L["HL_T_" .. key])
                r.desc:SetText(L["HL_T_" .. key .. "_DESC"])
                if not open then
                    r.status:SetText("|cffff5544" .. L.HL_UNLOCK_AT:format(ns.FormatNumber(def.xp)) .. "|r")
                elseif not self.t3[def.key] then
                    r.status:SetText(L.HL_T3_AT:format(ns.FormatNumber(def.t3)))
                else
                    r.status:SetText("|cff55ff66" .. L.HL_T3_OPEN .. "|r")
                end
            end
        end
    end
end

-- The chosen map drawn behind the menu, with no run on it.
function Module:PreviewMenuMap()
    if self.running then return end
    local s = self:Settings()
    if self.game.map.key ~= s.map or self.game.diff.key ~= s.difficulty then
        self.game:Start({ map = s.map, difficulty = s.difficulty, unlocked = self.unlocked, t3 = self.t3 })
        self:ShowMap()
        self:RefreshTowers()
    end
end

------------------------------------------------------------------------
-- Game flow
------------------------------------------------------------------------
function Module:ResetView()
    self:ClearFx()
    self:CancelPlacing()
    self.selected, self.aiming = nil, nil
    self:HideZone()
    for e, v in pairs(self.eVis) do self.enemyPool.Release(v); self.eVis[e] = nil end
    for sh, v in pairs(self.sVis) do self.shotPool.Release(v); self.sVis[sh] = nil end
    for p, v in pairs(self.mVis) do self.caltropPool.Release(v); self.mVis[p] = nil end
    for key, v in pairs(self.fVis) do self.flierPool.Release(v); self.fVis[key] = nil end
    self:ShowMap()
    self:RefreshTowers()
    self:RefreshSelection()
    self:RefreshShop()
    self:RefreshControls()
    self:UpdateHud()
end

function Module:NewRun()
    local s = self:Settings()
    if not self:MapUnlocked(HL.MAP_BY_KEY[s.map]) then return end
    self:Unlocks()
    self.game:Start({ map = s.map, difficulty = s.difficulty, unlocked = self.unlocked, t3 = self.t3 })
    self.running = true
    self.speed = 1
    self.xpWave = 0
    s.games = (s.games or 0) + 1
    self.overlay:Hide()
    self:ResetView()
    self:SaveRun()
end

function Module:ContinueRun()
    local s = self:Settings()
    if not s.save then return end
    self:Unlocks()
    self.game:Restore(s.save)
    s.map, s.difficulty = self.game.map.key, self.game.diff.key
    self.running = true
    self.speed = 1
    self.xpWave = self.game.cleared
    self.overlay:Hide()
    self:ResetView()
    -- won, and the choice between freeplay and finishing not yet made
    if self.game.won and not self.game.freeplay then
        self.game.state = "WON"
        self.overlay:Show("won", { map = self.game.map.key, diff = self.game.diff.key, flawless = self.game.flawlessWin, resumed = true })
    end
end

function Module:ShowMenu()
    if self.running then self:SaveRun() end
    self.running = false
    local s = self:Settings()
    self.game:Start({ map = s.map, difficulty = s.difficulty, unlocked = self.unlocked, t3 = self.t3 })
    self:ResetView()
    self.overlay:Show("menu")
    ns.Window:UpdateSidebar()
end

function Module:ResetRun() self:ShowMenu() end

-- "Clear history" (Main.lua): back to the menu without saving the run first.
function Module:ShowMenuBoard()
    self.running = false
    self:ShowMenu()
end

-- Close the run, a loss or a finished win; a win's medal counts now.
-- Returns the medal total, and true when it went up.
function Module:EndRun()
    local g = self.game
    local s = self:Settings()
    s.save = nil
    -- the medal only for a win without a life lost
    self:NoteRun(g.map.key, g.diff.key, g.won and g.flawlessWin and true or false)
    local rose = self:SyncMedals()
    self.running = false
    ns.Window:UpdateSidebar()
    return self:BestScore(), rose
end

function Module:FinishRun()
    self:EndRun()
    self:ShowMenu()
end

function Module:SendWave()
    if not self.running or self.overlay.current then return end
    local g = self.game
    if (self.sendLock or 0) > GetTime() then return end
    local fromBreak = g.state == "BUILD"
    if fromBreak then self:SaveRun() end
    if g:SendWave() then
        Sound("wave", 0.3)
        -- a wave sent from the break takes a moment to show; stop a double click sending the next
        if fromBreak then
            self.sendLock = GetTime() + 2.5
            C_Timer.After(2.5, function() self:RefreshControls() end)
        end
        self:RefreshControls()
    end
end

function Module:CycleSpeed()
    self.speed = self.speed >= MAX_SPEED and 1 or self.speed * 2
    Sound("click")
    self:RefreshControls()
end

function Module:Resume()
    self.game:Resume()
    self.overlay:Hide()
    self:RefreshControls()
end

function Module:Pause(info)
    local g = self.game
    if not g or not self.running then return end
    self:CancelPlacing()
    if g.state ~= "PAUSED" and g.state ~= "OVER" and g.state ~= "WON" then
        if self.overlay.current then return end
        g:Pause()
        self:SaveRun()
        self.overlay:Show("pause", info)
    elseif info.landed and g.state == "PAUSED" then
        self.overlay:Show("pause", info)
    end
end

function Module:Sidebar()
    local g = self.game
    local s = self:Settings()
    -- The playfield's bar has the wave, lives and gold, and the list below has
    -- each map's medals; up here only the total (in its quality), experience
    -- and the map being played.
    local mapKey = self.running and g.map.key or s.map
    local diffKey = self.running and g.diff.key or s.difficulty
    local n = self:BestScore()
    return { bucket = MEDALS_BUCKET, scoreLabel = L.HL_MEDALS_LABEL,
        scoreText = "|c" .. self:MedalColor(n) .. n .. " / " .. self:MedalTotal() .. "|r",
        progress = n / self:MedalTotal(),
        bestText = L.HL_XP:format(ns.FormatNumber(s.xp)), bestValue = s.xp,
        stats = {
            { L.HL_STAT_MAP, L["HL_MAP_" .. mapKey:upper()] },
            { L.DIFFICULTY, L["HL_DIFF_" .. diffKey:upper()] },
        } }
end

-- The medal list has one line, the total; nothing else to say beside it.
function Module:ScoreDetail(entry, compact)
    return L.HL_MEDALS_TOTAL
end

function Module:UpdateHud()
    local g = self.game
    -- the readouts are cut into the plate; with no run (or under a menu) it is bare wood
    self.plateInner:SetShown(self.running and not self.overlay.current)
    if not self.running then self.nextPlate:Hide(); return end
    local r = self.readouts
    r.lives.text:SetText(g.lives)
    r.gold.text:SetText(ns.FormatNumber(g.gold))
    if not r.gold.hover then r.gold.hover = Widgets.NumberHover(r.gold, r.gold.text) end
    r.gold.hover.Set(g.gold)
    r.wave.text:SetText(g.freeplay and L.HL_WAVE:format(g.wave) or L.HL_WAVE_OF:format(g.wave, g:WinWave()))
    r.lives:Fit(); r.gold:Fit(); r.wave:Fit()
    self.hudGold, self.hudLives, self.hudWave = g.gold, g.lives, g.wave
    self:UpdatePreview()
end

------------------------------------------------------------------------
-- What the game tells us
------------------------------------------------------------------------
function Module:CreditXP()
    local g = self.game
    local waves = g.cleared - (self.xpWave or 0)
    if waves <= 0 then return end
    self.xpWave = g.cleared
    self:AddXP(math.floor(waves * 10 * g.diff.xp + 0.5))
end

-- Where a blast lands, as its spell looks in the game: a flash, the reach of
-- it as a ring (dimmed by `ring`, none when false), and what flies out --
-- Blizzard's sparkles for frost, rising embers for fire, smoke for powder.
local IMPACT = {
    frost = { ICE, 0.3, ring = 0.7, stars = 1 },
    blizzard = { ICE, 0.4, ring = 0.4, stars = 3 },
    -- Frost Nova and the Warrior's ring: a ring out from the tower to the edge of its reach
    frostnova = { ICE, 0.35, ring = 0.8, noFlare = true, stars = 3 },
    flurry = { { 1, 0.96, 0.75 }, 0.2, ring = 0.45, noFlare = true },
    -- Hurricane: the storm's edge, pulsing
    hurricane = { { 0.8, 0.95, 0.8 }, 0.35, ring = 0.6, noFlare = true, stars = 1 },
    missile = { FLAME, 0.22, ring = 0.5, embers = 1, alpha = 0.85, flare = 1 },
    firestorm = { { 1, 0.4, 0.1 }, 0.25, ring = 0.55, embers = 1, hot = true },
    pyro = { { 1, 0.35, 0.1 }, 0.45, ring = 1, embers = 6, hot = true, smoke = true },
    bomb = { { 1, 0.75, 0.35 }, 0.35, ring = 0.5, embers = 4, hot = true, smoke = true },
    seaforium = { { 1, 0.6, 0.25 }, 0.5, ring = 0.8, embers = 7, hot = true, smoke = true },
    rifle = { { 1, 0.85, 0.55 }, 0.2, ring = 0.5, embers = 2 },
    volley = { { 0.95, 0.9, 0.75 }, 0.25, ring = 0.55, noFlare = true },
    beam = { RED, 0.2, noFlare = true },
    nova = { FLAME, 0.4, ring = 1, embers = 4 },
    -- Thunder Clap: a crack of storm-light out to the edge of its reach
    thunderclap = { { 0.25, 0.5, 1 }, 0.4, ring = 1, noFlare = true, stars = 2, alpha = 0.5 },
    hammer = { STORM, 0.3, ring = 0.7, stars = 1 },
    cannon = { { 1, 0.7, 0.35 }, 0.3, ring = 0.45, embers = 2, smoke = true },
    -- Consecration: the holy ground flares gold under them, no flash
    consecrate = { HOLY, 0.45, ring = 0.35, noFlare = true, stars = 2 },
}
-- single-target bolts: a small burst where they land (colour, size, sparkle)
local HIT = {
    shadow = { SHADOW, 16 }, shadowbolt = { SHADOW, 15 }, wrath = { NATURE, 14 }, chaosbolt = { { 0.45, 1, 0.3 }, 22, true },
    rifle = { { 1, 0.88, 0.6 }, 9 }, beam = { RED, 12 },
    hammer = { STORM, 14, true }, holy = { HOLY, 14, true }, cannon = { { 1, 0.7, 0.35 }, 12 },
}

function Module:Blast(data)
    local x, y, r, st = data.x, data.y, data.r, data.style
    local look = IMPACT[st] or { data.tower.def.color, 0.3, ring = 0.6 }
    local c, life = look[1], look[2]
    if look.ring ~= false then self:Ring(x, y, r, look.ring and Shade(c, look.ring) or c, life, look.alpha) end
    if not look.noFlare then
        self:Flare(x, y, r * 1.3, c, life, look.flare)
        if look.hot then self:Flare(x, y, r * 0.6, { 1, 0.95, 0.75 }, life * 0.6) end
    end
    if look.smoke then self:Puff(x, y, r * 1.1, 0.55) end
    for _ = 1, look.embers or 0 do
        local a = math.random() * math.pi * 2
        local v = 25 + math.random() * 35
        self:Spark(x, y, c, 7 + math.random() * 4, 0.4, math.cos(a) * v, math.sin(a) * v - 20)
    end
    for _ = 1, look.stars or 0 do
        local a, d = math.random() * math.pi * 2, math.random() * r * 0.6
        self:Star(x + math.cos(a) * d, y + math.sin(a) * d, c, 12 + math.random() * 6, 0.35, look.alpha)
    end
end

-- the colours the game's events flash in: made once, not on every event
local EV_C1 = { 1, 0.75, 0.4 }
local EV_C2 = { 1, 0.92, 0.65 }
local EV_C3 = { 1, 0.8, 0.45 }

local EV_C6 = { 0.8, 0.95, 0.8 }
local EV_C7 = { 1, 0.45, 0.15 }
local EV_C8 = { 1, 0.5, 0.2 }
local EV_C9 = { 1, 0.4, 0.3 }
local EV_C12 = { 1, 0.96, 0.8 }
local EV_C13 = { 1, 1, 0.85 }
local EV_C14 = { 0.55, 0.85, 1 }
function Module:OnGameEvent(name, data)
    local g = self.game
    if name == "launch" then
        local style = data.style
        -- each tower its own sound, each at most a few times a second
        if style == "arrow" or style == "trueshot" or style == "volley" then Sound("whip_hunter", 0.16)
        elseif style == "knife" then Sound("slash_rogue", 0.2)
        elseif style == "axe" then Sound("slash", 0.16)
        elseif style == "hammer" then Sound("whip", 0.16)
        elseif style == "missile" or style == "firestorm" then Sound("fire_launch", 0.14)
        elseif style == "cannon" then
            self:Flare(data.x, data.y, 12, EV_C1, 0.08)
            Sound("whip", 0.2)
        elseif style == "shadow" or style == "chaosbolt" or style == "shuriken" or style == "shadowbolt" then Sound("shadow", 0.2)
        elseif style == "spikeball" or style == "sniper" then Sound("whip", 0.2)
        elseif style == "arcane" then Sound("zap_shaman", 0.12)
        elseif style == "beam" then self:Beam(data.x, data.y, data.tx, data.ty); Sound("zap", 0.15)
        elseif style == "rifle" then
            -- a muzzle flash, and a tracer from the muzzle to the mark
            self:Beam(data.x, data.y, data.tx, data.ty, HL.ShotTint(data) or EV_C2, 1)
            self:Flare(data.x, data.y, 12, EV_C3, 0.08)
            Sound("whip_sniper", 0.2)
        end
    elseif name == "cyclone" then
        -- Cyclone: a twist of wind where it was taken, and where it lands
        self:Ring(data.x1, data.y1, 16, NATURE, 0.35)
        self:Beam(data.x1, data.y1, data.x, data.y, EV_C6, 1.5)
        self:Ring(data.x, data.y, 20, EV_C6, 0.45)
        Sound("whip", 0.2)
    elseif name == "conflag" then
        -- Conflagrate: the Corruption goes up all at once
        self:Flare(data.x, data.y, 26, EV_C7, 0.3)
        self:Ring(data.x, data.y, 18, SHADOW, 0.3)
        for _ = 1, 3 do
            local a = math.random() * math.pi * 2
            self:Spark(data.x, data.y, EV_C8, 9, 0.35, math.cos(a) * 40, math.sin(a) * 40 - 20)
        end
        Sound("boom", 0.2)
    elseif name == "reveal" then
        -- Hunter's Mark: a stealthed creature lit up for every tower
        self:Star(data.x, data.y, EV_C9, 18, 0.4)
    elseif name == "stun" then
        -- Hammer of Justice: a golden hammer's flash on the elite
        self:Beam(data.x1, data.y1, data.x, data.y, HOLY, 2)
        self:Star(data.x, data.y, HOLY, 30, 0.45)
        self:Ring(data.x, data.y, 22, HOLY, 0.35)
        Sound("slash", 0.3)
    elseif name == "auto" then
        -- a tier-4 power going off by itself: its name over the tower, a ring out from it
        local t = data.tower
        self:Ring(t.x, t.y, data.r or 46, GOLD, 0.6)
        local text = L["HL_U_" .. (data.key or ""):upper()] or ""
        if data.gold then text = text .. "  " .. L.HL_AUTO_GOLD:format(ns.FormatNumber(data.gold)) end
        self:FloatText(t.x, t.y - 22, text, 11, GOLD, 18, 1.4)
        Sound("power", 0.3)
        if data.gold then Sound("coin", 0.3) end
    elseif name == "chain" then
        self:Lightning(data.points, data.style == "storm")
        Sound("zap_shaman", 0.15)
    elseif name == "seed" then
        self:Beam(data.x1, data.y1, data.x2, data.y2, SHADOW, 2)
        self:Spark(data.x2, data.y2, SHADOW, 14)
    elseif name == "impact" then
        if data.style == "flurry" then
            -- Blade Flurry: a glint of steel on each it strikes
            self:Spark(data.tx, data.ty, HL.ShotTint(data) or EV_C12, 12, 0.18)
        elseif data.style == "slash" then
            self:Slash(data.tx, data.ty, HL.ShotTint(data) or EV_C13, data.power)
            Sound("slash_rogue", 0.12)
        elseif data.style == "runeblade" then
            self:Slash(data.tx, data.ty, HL.ShotTint(data) or EV_C14, data.power)
            Sound("slash", 0.15)
        elseif data.tower.s.splash <= 0 then
            local hit = HIT[data.style]
            if hit then
                local c = HL.ShotTint(data) or hit[1]
                local size = hit[2] * (1 + 0.08 * (data.power or 0))
                self:Flare(data.tx, data.ty, size, c, 0.16)
                if hit[3] then self:Star(data.tx, data.ty, c, size, 0.3) end
            end
        end
    elseif name == "splash" then
        self:Blast(data)
        local st = data.style
        if st == "frost" or st == "blizzard" or st == "frostnova" then
            Sound("frost", 0.18)
        elseif st == "flurry" then
            Sound("slash_rogue", 0.12)
        elseif st == "missile" or st == "firestorm" then
            Sound("fire_burst", 0.12)
        elseif st == "bomb" or st == "seaforium" then
            Sound("boom_bomb", 0.15)
        elseif st == "thunderclap" then
            Sound("boom_warrior", 0.15)
        elseif st == "pyro" or st == "nova" then
            Sound("boom", 0.15)
        end
    elseif name == "regrow" then
        -- a layer grown back: one soft green ring out from it
        local e = data.e
        self:Ring(e.x, e.y, (LAYER_SIZE[e.layer] or 28) * 0.8, GREEN, 0.35, 0.6)
    elseif name == "pop" then
        Sound("pop", 0.045)
        self:Spark(data.x, data.y, data.dead and GOLD or LAYER_RIM[data.layer] or GOLD, data.dead and 10 or 13)
    elseif name == "caltropsGone" then
        self:Puff(data.pile.x, data.pile.y, 18, 0.4)
    elseif name == "blocked" then
        if (self.lastBlocked or 0) + 0.6 < GetTime() then
            self.lastBlocked = GetTime()
            local text, color = L.HL_ARMOR, STEEL
            if data.why == "frozen" then text, color = L.HL_FROZEN, ICE
            elseif data.why == "darkiron" then text, color = L.HL_DARKIRON_IMMUNE, STEEL end
            self:FloatText(data.x, data.y - 14, text, 10, color, 14, 0.7)
        end
    elseif name == "leak" then
        Sound("leak", 0.25)
        self:FloatText(math.min(W - 20, math.max(20, data.x)), math.min(MAP_H - 20, math.max(20, data.y)),
            L.HL_LEAK:format(data.lives), 14, RED, 20, 1)
    elseif name == "bossDown" then
        Sound("boom")
        self:Ring(data.x, data.y, 60, RED, 0.5)
        self:Flare(data.x, data.y, 90, FLAME, 0.4)
        self:FloatText(data.x, data.y - 24, L.HL_BOSS_DOWN, 16, GOLD, 26, 1.6)
    elseif name == "waveStart" then
        local mf = self.mapFrames[self.game.map.key]
        if mf then mf.arrows:Hide() end
        local groups = Game.WaveGroups(data.wave)
        for _, grp in ipairs(groups) do
            if grp.boss then self:FloatText(W / 2, 70, L.HL_BOSS, 20, RED, 20, 2) end
        end
        self:RefreshControls()
    elseif name == "waveEnd" then
        Sound("coin", 0.3)
        local text = L.HL_WAVE_PAY:format(data.wave, ns.FormatNumber(data.bonus))
        if data.income > 0 then text = text .. "  " .. L.HL_INCOME:format(ns.FormatNumber(data.income)) end
        if data.lives > 0 then text = text .. "  " .. L.HL_LIVES_GAIN:format(data.lives) end
        self:FloatText(W / 2, MAP_H - 30, text, 12, GOLD, 18, 1.8)
    elseif name == "clear" then
        self:CreditXP()
        self:FloatText(W / 2, MAP_H / 2, L.HL_CLEARED:format(data.wave), 18, GOLD, 24, 1.6)
        self:SaveRun()
        self:RefreshControls()
        if self:Settings().auto and g:CanSendWave() then
            C_Timer.After(0.6, function()
                if self.running and g.state == "BUILD" and not self.overlay.current and self:Settings().auto then self:SendWave() end
            end)
        end
    elseif name == "won" then
        ns.EndScreen.Sting(true)
        self:CreditXP()
        local s = self:Settings()
        local mapKey, diffKey = g.map.key, g.diff.key
        local nextMap = HL.MAPS[g.map.index + 1]
        local newMap = nextMap and not self:MapUnlocked(nextMap) and nextMap.key or nil
        s.won[mapKey] = s.won[mapKey] or {}
        s.won[mapKey][diffKey] = true
        self:AddXP(math.floor(100 * g.diff.xp))
        s.save = g:Snapshot()       -- resumes on this page, never on wave 30 again
        self.overlay:Show("won", { map = mapKey, diff = diffKey, newMap = newMap, flawless = g.flawlessWin })
        self:RefreshControls()
    elseif name == "over" then
        ns.EndScreen.Sting(false)
        self:CreditXP()
        local mapKey, diffKey = g.map.key, g.diff.key
        local medals, rose = self:EndRun()
        C_Timer.After(0.8, function()
            self.overlay:Show("over", { score = medals, wave = data.wave, map = mapKey, diff = diffKey, rank = rose and 1 or nil })
            self:RefreshControls()
        end)
    elseif name == "place" or name == "sell" or name == "upgrade" or name == "undo" then
        self:RefreshTowers()
        if name == "sell" or name == "undo" then self.selected = nil end
        self:RefreshUndo()
        self:RefreshShop()
        self:RefreshSelection()
        if g.state == "BUILD" then self:SaveRun() end
    end
end

------------------------------------------------------------------------
-- Arcade hooks
------------------------------------------------------------------------

function Module:Enter()
    self:Unlocks()
    self:RefreshShop()
    self:RefreshControls()
    self.overlay:Refresh()
end

function Module:Leave()
    self:Pause({})
end

function Module:RefreshTexts()
    self.overlay:Refresh()
    self:RefreshControls()
    self:RefreshSelection()
end


function Module:OnUpdate(dt)
    local g = self.game
    if not g then return end
    -- under a menu or the pause screen nothing moves: no work
    if self.overlay and self.overlay.current then self:UpdateGemHover(0, true); return end
    if self.running and g.state == "WAVE" then g:Update(dt * self.speed) end
    if self.running then
        self:DrawEnemies()
        self:DrawShots(dt)
        self:DrawFliers()
        self:DrawCaltrops()
        self:DrawAims()
        self:UpdateGhost()
        self:UpdateGemHover(dt)
        -- the controls follow the game's state, whatever changed it
        if self.shownState ~= g.state then self:RefreshControls() end
        -- the text that moves with gold and lives: only when they change,
        -- and at most ten times a second however fast the coins come in
        self.hudTimer = (self.hudTimer or 0) - dt
        if self.hudTimer <= 0 and (self.hudGold ~= g.gold or self.hudLives ~= g.lives or self.hudWave ~= g.wave) then
            self.hudTimer = 0.1
            self:UpdateHud()
            self:RefreshShop()
            if self.selected then self:RefreshSelection() end
        end
        self.undoTimer = (self.undoTimer or 0) - dt
        if self.undoTimer <= 0 then self.undoTimer = 0.2; self:RefreshUndo() end
        self.sideTimer = (self.sideTimer or 0) - dt
        if self.sideTimer <= 0 then
            self.sideTimer = 0.5
            ns.Window:UpdateSidebar()
        end
    end
    self:UpdateFx(dt)
    self:AnimateMap(dt)
end

HL.Module = Module
Arcade.RegisterGame(Module)
