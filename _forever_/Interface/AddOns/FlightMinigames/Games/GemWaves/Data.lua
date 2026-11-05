local _, ns = ...
-- Tower Defense: the numbers. Towers and their upgrades, the creatures that
-- walk the road, the 40 waves, and the maps. Pure data; Game.lua reads
-- it and GemWaves.lua draws it.
local HL = ns.GemWaves or {}
ns.GemWaves = HL

------------------------------------------------------------------------
-- Gems, weakest first. A hit cracks one and leaves what it held
-- (`children`, by index; a gem without leaves the one below it). `speed` is
-- a multiple of the base walking speed.
------------------------------------------------------------------------
HL.LAYERS = {
    { key = "ruby",       speed = 1.00 },                                -- red
    { key = "sapphire",   speed = 1.40 },                                -- blue
    { key = "emerald",    speed = 1.80 },                                -- green
    { key = "citrine",    speed = 3.20 },                                -- yellow
    { key = "rosequartz", speed = 3.50 },                                -- pink
    { key = "shadowgem",  speed = 1.80, children = { 5, 5 }, immune = { explosive = true } },   -- black
    { key = "diamond",    speed = 2.00, children = { 5, 5 }, immune = { frost = true } },       -- white
    { key = "onyx",       speed = 1.80, children = { 6, 7 }, immune = { explosive = true, frost = true } },   -- zebra
    -- lead: bound in thorium, so armoured for as long as it holds
    { key = "thorium",    speed = 1.00, children = { 6, 6 }, lead = true },
    { key = "prismatic",  speed = 2.20, children = { 8, 8 } },           -- rainbow
    { key = "geode",      speed = 2.50, children = { 10, 10 }, shell = 10 },   -- ceramic: ten hits to crack
}
-- the geode, the heaviest layer: it never freezes and shrugs off half of
-- any slow but glue
HL.HEAVY_LAYER = #HL.LAYERS
HL.LAYERS_BY_KEY = {}
for i, def in ipairs(HL.LAYERS) do HL.LAYERS_BY_KEY[def.key] = i end

-- Elites: hit points instead of layers. When one falls it leaves `children`
-- of `childLayer` behind (or of the elite `childBoss`). One that gets
-- through costs every layer it still holds.
HL.BOSSES = {
    ogrelord = { hp = 200, speed = 1.00, children = 4, childLayer = 11 },
    -- `hold`: the share of a Wing Clip it feels
    whelp    = { hp = 500, speed = 0.42, children = 4, childLayer = 11, hold = 0.83 },    -- between Infernal and Drake: freeplay only
    -- the dragonflight's bigger kin, each carrying the one below it
    drake    = { hp = 700, speed = 0.25, children = 4, childBoss = "ogrelord", hold = 0.67 },
    dragon   = { hp = 4000, speed = 0.18, children = 4, childBoss = "drake", hold = 0.17 },
    -- a Dark Iron Steamtank: fast, stealthed and armoured (`traits`), with the
    -- Dark Iron's immunities (`immune`); it leaves four geodes (plain:
    -- `childTraits` would give them traits). Freeplay only
    steamtank = { hp = 300, speed = 1.3, children = 4, childLayer = 11, traits = "as",
        immune = { explosive = true, frost = true } },
    -- Onyxia herself, carrying two Black Dragons and
    -- three Steamtanks (`brood`: elites left behind, in order).
    -- `immovable`: no slow, stun, root, hook or wind moves her
    onyxia   = { hp = 20000, speed = 0.18, brood = { "dragon", "dragon", "steamtank", "steamtank", "steamtank" }, immovable = true },
}

------------------------------------------------------------------------
-- Towers, each with two upgrade paths of four tiers: one path to the top
-- and the other to the second tier at most.
--
-- Stats: range (px), rate (shots a second), dmg (layers a hit),
-- pierce (creatures one shot passes through), splash (radius), dtype
-- ("sharp" cannot hurt armour unless pierceArmor; nor can a tower with noArmor),
-- detect (sees stealth), slow (factor, for slowTime seconds), freeze (seconds),
-- spread (shots fanned out straight, not homing), multi (targets a volley),
-- bossMul (damage against elites), shock (stun a hit leaves), speed (px a
-- second the shot flies), style (how the shot looks), flight ("dart": flies
-- straight and strikes what it crosses; "lob": a lobbed shell),
-- chain / chainR (jumps to further creatures, and how far each reaches),
-- radial (a ring of this many straight shots), seek (straight shots steer
-- at the nearest creature), fan / nova (no shot: blades at up to that many
-- creatures, or everything in reach, at once), heavy (layers more a hit
-- against a Onyx or heavier), crush (layers more against a Geode),
-- pyro / pyroDmg / pyroMul / pyroSplash / pyroType (every pyro'th shot a
-- bigger one), cripple (seconds an elite is held by a hit), reveal (strips
-- stealth for good), frag (sharp fragments a blast throws), cluster
-- (little blasts round it), burny (seconds before a blast burns again),
-- glue / soak / glueDot / splat (Glue Gunner), chill / viral / shards /
-- iceLayers / perma / permaT (ice), distract (chance a hit sends a gem
-- back), whirl / whirlBack / whirlN / whirlPop (a whirlwind that blows
-- creatures back down the road), fly / flySpeed / wing (a rider circling the
-- field), noMain (the main attack is off), extra (a second weapon, with its
-- own stats), temple (sacrifice the towers near it), auto (a tier-4 power that
-- goes off by itself; see Game:Auto).
-- Farm: income (gold a wave; each tier adds its own). Village: auraR (reach),
-- discount, auraRate / auraRange / auraCash (multipliers), auraPierce /
-- auraDmg (added), auraDetect / auraAll.
--
-- A field adds to the stat, except rate and auraRate/auraRange/auraCash
-- (they multiply) and the switches (Game.lua), which replace it.
-- `xp` is what unlocks the tower; `t3` what unlocks its third and fourth tiers.
------------------------------------------------------------------------
local I = "Interface\\Icons\\"
HL.TOWERS = {
    {   -- Hunter: the cheap all-rounder, one arrow at a time. Range and
        -- heavy rolling shots on one path; pierce, a triple volley and
        -- Bestial Wrath on the other
        key = "hunter", cost = 200, xp = 0, t3 = 1000,
        icon = I .. "ClassIcon_Hunter", color = { 0.67, 0.83, 0.45 },
        base = { range = 88, rate = 1.1, dmg = 1, pierce = 1, dtype = "sharp", speed = 520, style = "arrow", flight = "dart", throw = 2 },
        paths = {
            {
                { key = "longrange", icon = { I .. "Ability_TrueShot", I .. "Ability_Hunter_EagleEye" },   cost = 90, range = 22 },
                { key = "eyesight",  icon = { I .. "Ability_TownWatch", I .. "Spell_Nature_RavenForm" }, cost = 120, range = 22, detect = true },
                { key = "spikepult", icon = { I .. "Ability_ImpalingBolt", I .. "INV_Misc_Bomb_08" }, cost = 500, pierce = 17, rate = 0.58,
                    speed = 300, flight = "dart", hitR = 17, style = "spikeball" },   -- rolls straight on
                { key = "juggernaut", icon = { I .. "Ability_Hunter_SniperShot", I .. "Ability_Hunter_Assassinate" }, cost = 1500, pierce = 82, rate = 1.1, range = 22,
                    speed = 560, dtype = "spike", crush = 4, style = "sniper", throw = 30 },   -- flies to the map's edge
            },
            {
                { key = "sharp",     icon = { I .. "Ability_PierceDamage", I .. "INV_Spear_07" },              cost = 140, pierce = 1 },
                { key = "razor",     icon = { I .. "Ability_Rogue_Rupture", I .. "Ability_Gouge", I .. "INV_Weapon_ShortBlade_05" }, cost = 170, pierce = 2 },
                { key = "triple",    icon = I .. "Ability_UpgradeMoonGlaive", cost = 330, spread = 3 },
                { key = "fanclub",   icon = { I .. "Ability_Druid_FerociousBite", I .. "Spell_Holy_PrayerOfHealing" }, cost = 8000,
                    -- it and the 9 Hunters nearest fire flat out for 15 s
                    auto = { kind = "fanclub", cd = 56, dur = 15, n = 10 } },
            },
        },
    },
    {   -- Warrior: a Cleave, a ring of `radial` throwing axes
        -- flung out all round; short reach, so it wants the bends and crossings
        key = "warrior", cost = 360, xp = 0, t3 = 2000,
        icon = I .. "ClassIcon_Warrior", color = { 0.78, 0.61, 0.43 },
        base = { range = 63, rate = 0.6, dmg = 1, pierce = 1, radial = 8, dtype = "sharp", speed = 600, style = "axe" },
        paths = {
            {
                { key = "adrenaline", icon = { I .. "Ability_GhoulFrenzy", I .. "Ability_Warrior_BattleShout" }, cost = 210, rate = 1.3 },
                { key = "evenfaster", icon = { I .. "Spell_Shadow_UnholyFrenzy", I .. "Ability_Racial_BloodRage" }, cost = 300, rate = 1.79 },
                { key = "sprayer",   icon = { I .. "Ability_Whirlwind", I .. "Ability_Warrior_Cleave" }, cost = 500, radial = 8 },
                { key = "ringoffire", icon = { I .. "Spell_Nature_ThunderClap", I .. "Ability_ThunderClap" }, cost = 2500, nova = true, novaCap = 60, dtype = "thunder",
                    rate = 2.1, range = 10, style = "thunderclap" },
            },
            {
                { key = "range",      icon = { I .. "Ability_Warrior_Charge", I .. "Ability_Throw" }, cost = 100, range = 14, novaCap = 10 },
                { key = "superrange", icon = { I .. "Ability_Warrior_Intercept", I .. "Ability_Rogue_Sprint" }, cost = 225, range = 14, novaCap = 10 },
                { key = "blade",      icon = { I .. "Ability_Rogue_SliceDice", I .. "Ability_Warrior_Cleave" }, cost = 680, pierce = 1, speed = 700, rate = 1.1 },
                { key = "maelstrom",  icon = { I .. "Ability_Warrior_Bladestorm", I .. "Ability_Whirlwind" }, cost = 2700,
                    -- two spirals of blades over 2 s, 100 pierce each
                    auto = { kind = "maelstrom", cd = 25, dur = 2, pierce = 100 } },
            },
        },
    },
    {   -- Frost Mage: Frost Nova freezes everything close round the mage
        key = "frost", cost = 300, xp = 0, t3 = 1500,
        icon = I .. "Spell_Frost_FrostBolt02", color = { 0.45, 0.75, 1 },
        base = { range = 56, rate = 0.3, dmg = 0, pierce = 1, nova = true, freeze = 1.5, dtype = "frost", speed = 300, style = "frostnova" },
        paths = {
            {
                { key = "enhanced",   icon = I .. "Spell_Frost_FrostArmor",  cost = 225, range = 12, freeze = 2.2, rate = 1.22 },
                { key = "snap",       icon = I .. "Spell_Frost_FrostShock",  cost = 400, dmg = 1 },
                { key = "arctic",     icon = { I .. "Spell_Frost_IceStorm", I .. "Spell_Frost_Glacier" },     cost = 6500, range = 28, chill = 0.25, chillLinger = 2, rate = 1.09 },
                { key = "viral",      icon = { I .. "Spell_Frost_WizardMark", I .. "Spell_Frost_ChainsOfIce" }, cost = 6000, viral = true },
            },
            {
                { key = "permafrost", icon = { I .. "Spell_Frost_Wisp", I .. "Spell_Frost_ColdHearted" }, cost = 100, perma = 0.5 },
                { key = "deepfreeze", icon = { I .. "Ability_Mage_DeepFreeze", I .. "Spell_Frost_ChainsOfIce" }, cost = 350, iceLayers = 2 },
                { key = "shards",     icon = { I .. "Spell_Frost_FrostBlast", I .. "Spell_Frost_IceStorm" },    cost = 2000, shards = 5 },
                { key = "abszero",    icon = { I .. "Spell_Frost_FrozenCore", I .. "Spell_Frost_IceStorm" }, cost = 2000,
                    -- freezes every gem on the field 4 s (Diamond, Onyx and stealthed too),
                    -- elites at half pace for good
                    auto = { kind = "abszero", cd = 56, secs = 4 } },
            },
        },
    },
    {   -- Fire Mage: one missile at a time, from a good way off, bursting
        -- where it lands. Hurts armour; never works on a Shadowgem
        key = "fire", cost = 650, xp = 0, t3 = 3000,
        icon = I .. "Spell_Fire_FlameBolt", color = { 1, 0.45, 0.1 },
        base = { range = 111, rate = 0.66, dmg = 1, pierce = 1, splash = 30, blast = 40, dtype = "explosive", speed = 480, style = "missile" },
        paths = {
            {
                { key = "extrarange", icon = { I .. "Spell_Fire_Fireball02", I .. "Spell_Fire_FlameBolt" },  cost = 200, range = 41 },
                { key = "frag",       icon = { I .. "INV_Misc_Bomb_05", I .. "Spell_Fire_Incinerate" },  cost = 300, frag = 8 },
                { key = "flamestrike", icon = { I .. "Spell_Fire_SelfDestruct", I .. "Spell_Fire_Fire" }, cost = 800, frag = 0, cluster = 8, blast = 180 },
                { key = "impact",     icon = { I .. "Spell_Fire_Fireball02", I .. "Spell_Fire_Fire" },        cost = 4000, shock = 0.6, shockSmall = true, popBlack = true },
            },
            {
                { key = "bigger",     icon = { I .. "Spell_Holy_Excorcism_02", I .. "Spell_Fire_Fireball" },    cost = 400, splash = 13, blast = 50 },
                { key = "missile",    icon = { I .. "Ability_Mage_HotStreak", I .. "Spell_Fire_SelfDestruct" }, cost = 400, rate = 1.15, range = 5, speed = 960, splash = 4, blast = 55 },
                { key = "mauler",     icon = { I .. "Spell_Fire_Meteorstorm", I .. "Spell_Fire_FelFlameStrike" }, cost = 900, bossMul = 10 },
                { key = "assassin",   icon = { I .. "Spell_Fire_SealOfFire", I .. "Spell_Fire_Fireball02" }, cost = 3200, rate = 1.1,
                    -- a missile for 750 at the strongest on the field
                    auto = { kind = "assassin", cd = 56, dmg = 750 } },
            },
        },
    },
    {   -- Dwarven Rifleman: reaches the whole map, slowly and hard; can't hurt
        -- armour until its first upgrade, can't see stealth without goggles
        key = "rifleman", cost = 350, xp = 0, t3 = 3250,
        icon = I .. "INV_Weapon_Rifle_01", color = { 0.85, 0.7, 0.45 },
        base = { range = 1000, rate = 0.595, dmg = 2, pierce = 1, dtype = "shot", noArmor = true, noFrozen = true, speed = 5000, style = "rifle" },
        paths = {
            {
                { key = "fmj",       icon = I .. "INV_Ammo_Bullet_02",        cost = 350, dmg = 2, pierceArmor = true, noFrozen = false },
                { key = "pointfive", icon = { I .. "INV_Ammo_FireTar", I .. "INV_Ammo_Bullet_03", I .. "INV_Misc_Bomb_04" },          cost = 2200, dmg = 3 },
                { key = "deadly",    icon = { I .. "Ability_Marksmanship", I .. "Ability_Hunter_SniperShot" }, cost = 4000, dmg = 11 },
                { key = "cripple",   icon = { I .. "Ability_Rogue_Trip", I .. "Ability_Hunter_Pet_Turtle" }, cost = 12500, cripple = 3 },
            },
            {
                { key = "faster",    icon = { I .. "Ability_Hunter_RunningShot", I .. "Ability_Hunter_RapidKilling" }, cost = 400, rate = 1.4 },
                { key = "goggles",   icon = I .. "INV_Misc_Spyglass_02",      cost = 300, detect = true },
                { key = "semi",      icon = { I .. "INV_Weapon_Bow_07", I .. "INV_Weapon_Bow_05", I .. "Ability_Hunter_Barrage" },    cost = 3500, rate = 3 },
                -- a crate of 500-1500 gold
                { key = "supplydrop", icon = { I .. "Racial_Dwarf_FindTreasure", I .. "INV_Misc_Coin_02" }, cost = 12000,
                    auto = { kind = "crate", cd = 75, lo = 500, hi = 1500 } },
            },
        },
    },
    {   -- Shaman: a bolt that pops two gems; lightning that
        -- jumps, a whirlwind that blows them back; or a fireball, a dragon's
        -- breath and a phoenix
        key = "shaman", cost = 550, xp = 0, t3 = 3750,
        icon = I .. "ClassIcon_Shaman", color = { 0.55, 0.75, 1 },
        base = { range = 110, rate = 1.57, dmg = 1, pierce = 2, dtype = "arcane", speed = 380, style = "arcane",
            flight = "dart", hitR = 19 },   -- a straight bolt that passes through
        paths = {
            {
                { key = "intense",   icon = { I .. "Spell_Shadow_ManaBurn", I .. "Spell_Nature_UnyieldingStamina" }, cost = 300, pierce = 5, hitR = 26 },
                { key = "lightning", icon = { I .. "Spell_Nature_ChainLightning", I .. "Spell_Lightning_LightningBolt01" }, cost = 1200,
                    -- a second attack (the bolt keeps firing) that strikes a gem and up
                    -- to 10 round it, then leaps on to 2 more and does the same: 33 at most
                    extra = { id = "lightning", rate = 0.55, dmg = 1, dtype = "arcane", speed = 3000, style = "lightning",
                        chain = 2, chainR = 80, arc = 10, arcR = 35 } },
                { key = "whirlwind", icon = { I .. "Spell_Nature_Cyclone", I .. "Spell_Nature_EarthBind" }, cost = 2000, whirl = 2.5, whirlBack = 110, whirlN = 20 },   -- 20 a gust, no damage, stopped by Thorium
                { key = "tempest",   icon = { I .. "Spell_Nature_CallStorm", I .. "Spell_Nature_Tranquility" }, cost = 8000, whirl = 1.75, whirlBack = 190,
                    whirlN = 70, whirlPop = true },   -- 70 a gust, each cracked once
            },
            {
                { key = "fireball",  icon = { I .. "Spell_Fire_FlameShock", I .. "Spell_Fire_FlameBolt" },       cost = 300,
                    extra = { id = "fireball", rate = 0.75, splash = 24, blast = 30, dmg = 1, dtype = "explosive", speed = 420, style = "missile" } },
                { key = "sense",     icon = { I .. "Spell_Nature_FarSight", I .. "Spell_Holy_DivineSpirit" },    cost = 300, detect = true },
                { key = "dragon",    icon = { I .. "Spell_Fire_SearingTotem", I .. "Spell_Fire_Burnout" },         cost = 4200,
                    -- a stream of flames, ~14 a second, each cracking 3
                    extra = { id = "dragon", rate = 14, range = 55, dmg = 1, pierce = 3, dtype = "fire", speed = 320, flight = "dart",
                        jitter = 0.52, hitR = 15, throw = 1, style = "flame" } },   -- a short stream: gone at its circle
                { key = "phoenix",   icon = { I .. "Spell_Fire_Elemental_Totem", I .. "Spell_Fire_Burnout" }, cost = 5000,
                    -- a phoenix circles the field for 20 s, raining flames
                    auto = { kind = "summon", cd = 75, dur = 20 },
                    extra = { id = "phoenix", summon = true, rate = 23, range = 70, dmg = 1, pierce = 5, dtype = "fire", speed = 520,
                        flight = "dart", style = "flame", fly = 170, flySpeed = 130, detect = true, riderIcon = I .. "Spell_Fire_Burnout" } },
            },
        },
    },
    {   -- Engineer: it fires at no creature but at the ground you choose,
        -- a zone of `zone` radius anywhere in its (long) reach, whenever
        -- something stands in it. Shells scatter `scatter` about the centre
        key = "engineer", cost = 750, xp = 700, t3 = 4500,
        icon = I .. "INV_Misc_Bomb_04", color = { 0.9, 0.7, 0.35 },
        base = { range = 200, rate = 0.5, dmg = 1, pierce = 1, splash = 40, blast = 40, zone = 55, scatter = 18, dtype = "explosive",
            speed = 420, style = "bomb", flight = "lob" },
        paths = {
            {
                { key = "accuracy",  icon = { I .. "INV_Gizmo_01", I .. "INV_Misc_Spyglass_03" },   cost = 200, scatter = -9 },
                { key = "blast",     icon = I .. "INV_Misc_Bomb_05", cost = 600, splash = 20 },
                { key = "buster",    icon = I .. "INV_Misc_Bomb_02", cost = 800, dmg = 1 },
                -- plain force: no Shadowgem shrugs it off
                { key = "bigone",    icon = I .. "INV_Misc_Bomb_08", cost = 10000, dmg = 3, splash = 10, blast = 100, rate = 1.17, dtype = "normal" },
            },
            {
                { key = "reload",    icon = { I .. "INV_Gizmo_03", I .. "INV_Gizmo_02" },   cost = 250, rate = 1.3 },
                { key = "burny",     icon = { I .. "Spell_Fire_Immolation", I .. "Spell_Fire_Burnout" }, cost = 500, burn = 6 },   -- alight 6 s, a layer every 2 s
                { key = "flare",     icon = { I .. "Spell_Fire_Flare", I .. "Spell_Holy_SearingLight" }, cost = 500, reveal = true },
                { key = "battery",   icon = { I .. "Spell_Nature_Earthquake", I .. "INV_Misc_Bomb_04" }, cost = 9000, rate = 3,
                    -- everything on the field held 5 s and burned a layer a second
                    auto = { kind = "awe", cd = 56, dur = 5 } },
            },
        },
    },
    {   -- Druid: roots cling to one gem and slow it. No damage at
        -- all until the solvent upgrades; can't touch an elite
        key = "druid", cost = 270, xp = 850, t3 = 4250,
        icon = I .. "ClassIcon_Druid", color = { 1, 0.49, 0.04 },
        base = { range = 122, rate = 1, dmg = 0, pierce = 1, dtype = "glue", slow = 0.5, slowTime = 11.4, glue = true,
            speed = 330, style = "glue" },
        paths = {
            {
                { key = "soak",       icon = I .. "Spell_Nature_NaturesWrath",   cost = 200, soak = true },
                { key = "corrosive",  icon = { I .. "Spell_Nature_InsectSwarm", I .. "Spell_Nature_CorrosiveBreath" }, cost = 300, glueDot = 0.5 },
                { key = "dissolver",  icon = { I .. "Ability_GhoulFrenzy", I .. "Spell_Shadow_CurseOfMannoroth" }, cost = 3300, glueDot = 2 },
                { key = "liquefier",  icon = I .. "Spell_Nature_AbolishMagic", cost = 12500, glueDot = 10, dmg = 1 },
            },
            {
                { key = "sticky",     icon = { I .. "Spell_Nature_Thorns", I .. "Spell_Nature_StrangleVines" },  cost = 120, slowTime = 11.4 },
                { key = "splatter",   icon = I .. "Spell_Nature_Web",            cost = 2200, splat = 5 },
                { key = "hose",       icon = I .. "Spell_Nature_Rejuvenation",   cost = 3250, rate = 3.3 },
                { key = "striker",    icon = { I .. "Spell_Nature_StrangleVines", I .. "Spell_Nature_Earthquake" }, cost = 5500,
                    -- roots every gem on the field, stealthed too
                    auto = { kind = "gluestrike", cd = 38 } },
            },
        },
    },
    {   -- Rogue: throwing knives; a rogue knows every trick
        -- of stealth, so always sees the stealthed
        key = "rogue", cost = 500, xp = 1000, t3 = 5500,
        icon = { I .. "Ability_Stealth", I .. "Ability_BackStab" }, color = { 1, 0.96, 0.41 },
        base = { range = 106, rate = 1.22, dmg = 1, pierce = 2, dtype = "sharp", detect = true, speed = 520, style = "knife", flight = "dart" },
        paths = {
            {
                { key = "discipline", icon = { I .. "INV_ThrowingKnife_04", I .. "Ability_Throw" }, cost = 300, range = 70, rate = 1.23 },
                { key = "sharpstar",  icon = { I .. "INV_Sword_17", I .. "Ability_Rogue_Rupture" }, cost = 350, pierce = 2 },
                { key = "double",     icon = { I .. "Ability_Warrior_PunishingBlow", I .. "Ability_Rogue_SliceDice" }, cost = 850, spread = 2 },
                { key = "bloonjitsu", icon = { I .. "Ability_Rogue_FanOfKnives", I .. "INV_ThrowingKnife_06" }, cost = 2750, spread = 5, rate = 1.25 },
            },
            {
                { key = "seeking",    icon = { I .. "Ability_Rogue_FindWeakness", I .. "Ability_Hunter_MarkedForDeath" }, cost = 250, seek = true, seekReach = 60 },
                { key = "distraction", icon = { I .. "Ability_Rogue_Distract", I .. "Spell_Shadow_MindSteal" },     cost = 350, distract = 0.1 },
                { key = "flashbomb",  icon = { I .. "INV_Misc_Ammo_Gunpowder_02", I .. "Spell_Shadow_MindSteal" }, cost = 2750,
                    extra = { id = "flash", rate = 0.45, splash = 36, blast = 60, dmg = 1, shock = 1, shockSmall = true, dtype = "flash", speed = 420, style = "bomb", flight = "lob" } },
                { key = "sabotage",   icon = { I .. "Ability_PoisonSting", I .. "Ability_Rogue_Sabotage" }, cost = 2800,
                    -- every gem at half pace for 15 s
                    auto = { kind = "sabotage", cd = 75, dur = 15, slow = 0.5 } },
            },
        },
    },
    {   -- Gryphon Rider: a Wildhammer rider circling the field on a loop round
        -- its aerie, flinging a ring of `radial` darts whenever something
        -- passes below. Flies, so nothing blocks its sight
        key = "gryphon", cost = 925, xp = 2000, t3 = 7500,
        icon = { I .. "Ability_Mount_Gryphon_01", I .. "Ability_Hunter_Pet_Owl" }, color = { 0.95, 0.8, 0.45 },
        base = { range = 100, rate = 0.5, dmg = 1, pierce = 5, radial = 8, dtype = "sharp", speed = 480,
            style = "arrow", flight = "dart", fly = 150, flySpeed = 100 },
        paths = {
            {
                { key = "rapid",     icon = { I .. "Ability_Rogue_Sprint", I .. "Spell_Nature_Invisibilty" },      cost = 700, rate = 1.6 },
                { key = "nevamiss",  icon = { I .. "Ability_Hunter_MarkedForDeath", I .. "Ability_Hunter_SniperShot" }, cost = 900, seek = true },
                { key = "sharper",   icon = { I .. "Ability_ThunderBolt", I .. "INV_Hammer_05" },          cost = 1500, pierce = 3 },
                { key = "spectre",   icon = { I .. "INV_Misc_Gear_01", I .. "Spell_Nature_CallStorm" }, cost = 18000, noRing = true,
                    flight = "dart", rate = 5, pierce = 42, pyro = 2, pyroDmg = 1, pyroMul = 1, pyroSplash = 40, pyroType = "any", pyroSpeed = 480 },
            },
            {
                -- hammers whirl round the rider
                { key = "hammers",   icon = { I .. "INV_Hammer_05", I .. "Spell_Nature_CallStorm" }, cost = 300, orbit = 2 },
                { key = "spyplane",  icon = { I .. "Ability_Hunter_EagleEye", I .. "Ability_EyeOfTheOwl" },    cost = 350, detect = true },
                { key = "dartstorm", icon = { I .. "Spell_Nature_Thunderstorm", I .. "Spell_Nature_CallStorm" }, cost = 3000, radial = 8, rate = 2.8, seek = true, pierce = 10 },
                { key = "groundzero", icon = { I .. "Spell_Fire_SelfDestruct", I .. "INV_Misc_Bomb_08" }, cost = 14000,
                    -- 350 to every gem on the field
                    auto = { kind = "groundzero", cd = 62, dmg = 350 } },
            },
        },
    },
    {   -- Bloodsail Buccaneer: sails only on water. A big dart that pops five
        key = "buccaneer", cost = 525, xp = 1150, t3 = 5750,
        icon = { I .. "INV_Misc_Bandana_03", I .. "INV_Helmet_66", I .. "Ability_Rogue_Sprint" }, color = { 0.75, 0.15, 0.12 },
        base = { range = 159, rate = 1, dmg = 1, pierce = 5, dtype = "sharp", speed = 520, style = "cannon", water = true, flight = "dart" },
        paths = {
            {
                { key = "fullsail",    icon = { I .. "Ability_Rogue_Sprint", I .. "Spell_Nature_Invisibilty" },   cost = 400, rate = 1.3 },
                { key = "longer",    icon = { I .. "INV_Weapon_Rifle_01", I .. "INV_Misc_Spyglass_03" }, cost = 180, range = 38 },
                { key = "destroyer", icon = I .. "INV_Misc_Bomb_07",       cost = 2200, rate = 3.85 },
                { key = "carrier",   icon = { I .. "Ability_Mount_Gryphon_01", I .. "INV_Misc_Bomb_07" }, cost = 15000, noMain = true,
                    extra = { id = "carrier", rate = 3, range = 60, pierce = 5, dmg = 1, dtype = "sharp", flight = "dart", radial = 8, burst = 4, speed = 480,
                        style = "arrow", fly = 130, flySpeed = 110, wing = 3, icon = "gryphon" } },
            },
            {
                { key = "grape",     icon = I .. "INV_Ammo_Bullet_01",     cost = 500,
                    extra = { id = "grape", throw = 6, pierce = 2, dmg = 1, dtype = "sharp", spread = 4, speed = 520, style = "arrow", flight = "dart" } },
                { key = "crowsnest", icon = I .. "INV_Misc_Spyglass_03",   cost = 250, detect = true },
                { key = "cannonship", icon = I .. "INV_Misc_Bomb_05",      cost = 1200,
                    extra = { id = "cannon", rate = 0.77, range = 160, splash = 22, blast = 28, dmg = 1, dtype = "explosive", speed = 400, flight = "lob", style = "bomb" } },
                { key = "pirates",   icon = { I .. "INV_Misc_Hook_01", I .. "Ability_Warrior_Disarm" }, cost = 4500,
                    -- the strongest elite (not a Black Dragon) hooked and brought down
                    auto = { kind = "takedown", cd = 75 } },
            },
        },
    },
    {   -- Goblin Merchant: Gold every wave; each upgrade adds
        -- a flat amount to it
        key = "merchant", cost = 1000, xp = 1500, t3 = 6500,
        icon = I .. "INV_Misc_Coin_02", color = { 1, 0.82, 0 },
        base = { range = 0, farm = true, income = 60 },
        paths = {
            {
                { key = "more",      icon = I .. "INV_Misc_Coin_03", cost = 300, income = 90 },
                { key = "plantation", icon = I .. "INV_Misc_Bag_10",  cost = 1400, income = 230 },
                { key = "republic",  icon = I .. "INV_Misc_Coin_04", cost = 3200, income = 420 },
                { key = "research",  icon = { I .. "INV_Crate_03", I .. "INV_Misc_Coin_01" }, cost = 14000, income = 1600 },
            },
            {
                { key = "longlife",  icon = I .. "INV_Misc_Food_15", cost = 500, income = 60 },
                { key = "valuable",  icon = I .. "INV_Misc_Coin_06", cost = 4000, income = 250 },
                { key = "bank",      icon = I .. "INV_Misc_Coin_01", cost = 4200, income = 500 },
                { key = "advisory",  icon = { I .. "INV_Misc_Note_01", I .. "INV_Misc_Coin_01" }, cost = 5500, income = 1100 },
            },
        },
    },
    {   -- Paladin: doesn't fight. Everything built within reach costs a
        -- tenth less; banners and drums for the towers around it
        key = "paladin", cost = 1600, xp = 1300, t3 = 6000,
        icon = I .. "ClassIcon_Paladin", color = { 0.96, 0.55, 0.73 },
        base = { range = 0, auraR = 121, discount = 0.1 },
        paths = {
            {
                { key = "beacon",    icon = { I .. "Ability_Paladin_BeaconofLight", I .. "Spell_Holy_FistOfJustice" },  cost = 500, auraRange = 1.15 },
                { key = "drums",     icon = { I .. "Spell_Holy_CrusaderAura", I .. "Ability_Warrior_BattleShout" }, cost = 1500, auraRate = 1.15 },
                { key = "town",      icon = I .. "INV_Misc_Coin_04",           cost = 10000, auraCash = 1.5, auraGrow = 13 },
                { key = "energy",    icon = { I .. "Spell_Holy_AuraOfLight", I .. "Spell_Holy_SearingLight" }, cost = 12000, auraDmg = 1, auraGrow = 13 },
            },
            {
                { key = "fort",      icon = { I .. "Spell_Holy_FistOfJustice", I .. "Spell_Holy_HolySmite" },       cost = 900, auraPierce = 1 },
                { key = "radar",     icon = { I .. "Spell_Holy_SenseUndead", I .. "Ability_Hunter_EagleEye" },    cost = 2000, auraDetect = true, auraGrow = 13 },
                { key = "bureau",    icon = { I .. "Spell_Holy_SealOfWisdom", I .. "Spell_Magic_MageArmor" },      cost = 4300, auraAll = true, auraGrow = 9 },
                { key = "calltoarms", icon = { I .. "Spell_Holy_AvengineWrath", I .. "Ability_Warrior_RallyingCry" }, cost = 24000, auraGrow = 9,
                    -- towers in reach attack twice as fast and pierce twice as many for 10 s
                    auto = { kind = "call", cd = 62, dur = 10 } },
            },
        },
    },
    {   -- Death Knight: the strongest damage there is, at a price to match.
        -- Darts that can't hurt armour until the lasers
        key = "deathknight", cost = 3500, xp = 2500, t3 = 10000,
        icon = I .. "Spell_Deathknight_ClassIcon", color = { 0.77, 0.12, 0.23 },
        base = { range = 137, rate = 15, dmg = 1, pierce = 1, dtype = "sharp", noArmor = true, speed = 3000, style = "runeblade" },
        paths = {
            {
                { key = "laser",     icon = { I .. "Spell_Deathknight_IcyTouch", I .. "Spell_Deathknight_ClassIcon" },   cost = 3500, pierce = 1, dtype = "laser" },
                { key = "plasma",    icon = { I .. "Spell_Deathknight_EmpowerRuneBlade", I .. "Spell_Shadow_DeathAndDecay" },    cost = 5000, rate = 1.76, pierce = 1, pierceArmor = true },
                { key = "sungod",    icon = { I .. "Spell_Deathknight_ScourgeStrike", I .. "INV_Sword_122" },                 cost = 16500, pierce = 12, multi = 3, swarm = true },
                { key = "temple",    icon = { I .. "Spell_Shadow_DeathPact", I .. "INV_Sword_122" }, cost = 100000, temple = true, dmg = 2,
                    pierce = 8, rate = 1.5, detect = true, noArmor = false, range = 88 },
            },
            {
                { key = "farreach", icon = { I .. "Spell_Deathknight_Strangulate", I .. "Spell_Shadow_DeathScream" },     cost = 1000, range = 39, pierce = 2 },
                { key = "epicrange", icon = I .. "Spell_Shadow_UnholyStrength",   cost = 1500, range = 29 },
                { key = "robo",      icon = { I .. "Ability_DualWield", I .. "INV_Gizmo_01" }, cost = 9000, multi = 2, swarm = true, pierce = 2, dtype = "normal", pierceArmor = true },
                { key = "terror",    icon = { I .. "Spell_Shadow_DeathAndDecay", I .. "Spell_Shadow_DeathCoil" }, cost = 25000,
                    -- 1000 to every gem near it
                    auto = { kind = "terror", cd = 75, dmg = 1000, r = 172 } },
            },
        },
    },
}

-- Every reach above is cut to this share (the whole-map rifle keeps its reach)
HL.RANGE_SCALE = 0.9
for _, t in ipairs(HL.TOWERS) do
    if t.base.range > 0 and t.base.range < 1000 then t.base.range = math.floor(t.base.range * HL.RANGE_SCALE + 0.5) end
    for _, path in ipairs(t.paths) do
        for _, tier in ipairs(path) do
            if tier.range then tier.range = math.floor(tier.range * HL.RANGE_SCALE + 0.5) end
            if tier.extra and tier.extra.range then tier.extra.range = math.floor(tier.extra.range * HL.RANGE_SCALE + 0.5) end
        end
    end
end
HL.TOWER_BY_KEY = {}
-- the towers page lists them in the order they unlock (ties keep the order above)
for i, t in ipairs(HL.TOWERS) do t.order = i end
table.sort(HL.TOWERS, function(a, b)
    if a.xp ~= b.xp then return a.xp < b.xp end
    return a.order < b.order
end)
for i, t in ipairs(HL.TOWERS) do t.index = i; HL.TOWER_BY_KEY[t.key] = t end

HL.INTEREST_CAP = 600
HL.SELL = 0.8      -- a tower sells back 80% of what was spent

------------------------------------------------------------------------
-- Difficulty
------------------------------------------------------------------------
-- Lives, the price of towers and upgrades, and the round that wins.
-- `speedAdd`: a flat pace added to every gem on Medium and Hard, in
-- distance units a second (Game.DIST_UNIT).
HL.DIFFICULTIES = {
    { key = "easy",   waves = 50, gold = 650, lives = 200, speed = 1.00, price = 0.85, score = 1,   xp = 1 },
    { key = "medium", waves = 65, gold = 650, lives = 150, speed = 1.00, speedAdd = 3.5, price = 1.00, score = 1.5, xp = 1.5 },
    { key = "hard",   waves = 85, gold = 650, lives = 100, speed = 1.00, speedAdd = 8.75, price = 1.08, score = 2,   xp = 2 },
}
HL.DIFF_BY_KEY = {}
for i, d in ipairs(HL.DIFFICULTIES) do d.index = i; HL.DIFF_BY_KEY[d.key] = d end

------------------------------------------------------------------------
-- Maps: 560 x 500 field; each road is a list of points from off-screen in
-- to off-screen out (the bends are rounded with short steps). A map unlocks
-- once the one before it has been won: three Beginner, three Intermediate,
-- two Advanced, one Expert, one Extreme.
-- ground: the map's stone, as it shows behind and round its picture (each map
-- is one baked picture with these lanes, water and decor carved in, so rebake
-- after moving any). water: circles no tower
-- can be built in (basins of lava with `lava`). decor: { x, y, r, kind }, what blocks building and sight: a
-- tree, or haystack, windmill, rock, basalt, graves, pine, tent, well, castle (carved
-- as such; all block alike). Every pool's rim rings stay 8 px clear of the
-- road's engraved line, the board's border and decor.
------------------------------------------------------------------------
HL.MAPS = {
    {   -- Beginner (one road, no water): in
        -- from the left, a broad loop round the top field, down the middle and
        -- back under itself, then out across the road it came by
        key = "goldshire",
        ground = { 0.22, 0.29, 0.23 },
        icon = I .. "INV_Misc_Bag_08",
        lanes = {
            { { -30, 400 }, { 24, 400 }, { 34, 399 }, { 44, 395 }, { 53, 390 }, { 60, 383 }, { 65, 374 },
              { 69, 364 }, { 70, 354 }, { 70, 101 }, { 71, 91 }, { 75, 81 }, { 80, 72 }, { 87, 65 }, { 96, 60 },
              { 106, 56 }, { 116, 55 }, { 379, 55 }, { 389, 56 }, { 399, 60 }, { 408, 65 }, { 415, 72 },
              { 420, 81 }, { 424, 91 }, { 425, 101 }, { 425, 409 }, { 424, 419 }, { 420, 429 }, { 415, 438 },
              { 408, 445 }, { 399, 450 }, { 389, 454 }, { 379, 455 }, { 181, 455 }, { 171, 454 }, { 161, 450 },
              { 152, 445 }, { 145, 438 }, { 140, 429 }, { 136, 419 }, { 135, 409 }, { 135, 341 }, { 136, 331 },
              { 140, 321 }, { 145, 312 }, { 152, 305 }, { 161, 300 }, { 171, 296 }, { 181, 295 }, { 469, 295 },
              { 479, 296 }, { 489, 300 }, { 498, 305 }, { 505, 312 }, { 510, 321 }, { 514, 331 }, { 515, 341 },
              { 515, 530 } },
        },
        decor = { { 250, 175, 15 }, { 280, 375, 16, "well" }, { 25, 470, 14 }, { 520, 150, 15 }, { 25, 120, 13 } },
    },
    {   -- Beginner (one road, water): the
        -- road rings the windmill, spiralling in, then strikes out across the
        -- outer ring
        key = "westfall",
        ground = { 0.51, 0.45, 0.35 },
        icon = I .. "INV_Misc_Food_11",
        water = { { 505, 54, 26 }, { 516, 250, 18 }, { 500, 442, 28 }, { 180, 272, 26 } },   -- a brook down the east side, a pond in the spiral
        lanes = {
            { { -30, 75 }, { 409, 75 }, { 419, 76 }, { 429, 80 }, { 438, 85 }, { 445, 92 }, { 450, 101 },
              { 454, 111 }, { 455, 121 }, { 455, 369 }, { 454, 379 }, { 450, 389 }, { 445, 398 }, { 438, 405 },
              { 429, 410 }, { 419, 414 }, { 409, 415 }, { 146, 415 }, { 136, 414 }, { 126, 410 }, { 117, 405 },
              { 110, 398 }, { 105, 389 }, { 101, 379 }, { 100, 369 }, { 100, 236 }, { 101, 226 }, { 105, 216 },
              { 110, 207 }, { 117, 200 }, { 126, 195 }, { 136, 191 }, { 146, 190 }, { 299, 190 }, { 309, 191 },
              { 319, 195 }, { 328, 200 }, { 335, 207 }, { 340, 216 }, { 344, 226 }, { 345, 236 }, { 345, 259 },
              { 344, 269 }, { 340, 279 }, { 335, 288 }, { 328, 295 }, { 319, 300 }, { 309, 304 }, { 299, 305 },
              { 281, 305 }, { 271, 306 }, { 261, 310 }, { 252, 315 }, { 245, 322 }, { 240, 331 }, { 236, 341 },
              { 235, 351 }, { 235, 530 } },
        },
        decor = { { 282, 250, 18, "windmill" }, { 400, 470, 13, "haystack" }, { 220, 135, 13, "haystack" } },
    },
    {   -- Beginner (one road, water): down from
        -- the north-west, a hook round the small pond, a long loop round the lake
        -- and back west, then a last bend south and out east
        key = "mulgore",
        ground = { 0.38, 0.39, 0.29 },
        icon = I .. "INV_Misc_Foot_Kodo",
        water = { { 380, 185, 50 }, { 155, 95, 22 }, { 55, 400, 18 } },   -- the lake in the big loop, a pond in the hook, a spring by the last bend
        lanes = {
            { { 60, -30 }, { 60, 179 }, { 61, 189 }, { 65, 199 }, { 70, 208 }, { 77, 215 }, { 86, 220 }, { 96, 224 },
              { 106, 225 }, { 204, 225 }, { 214, 224 }, { 224, 220 }, { 233, 215 }, { 240, 208 }, { 245, 199 },
              { 249, 189 }, { 250, 179 }, { 250, 96 }, { 251, 86 }, { 255, 76 }, { 260, 67 }, { 267, 60 }, { 276, 55 },
              { 286, 51 }, { 296, 50 }, { 459, 50 }, { 469, 51 }, { 479, 55 }, { 488, 60 }, { 495, 67 }, { 500, 76 },
              { 504, 86 }, { 505, 96 }, { 505, 274 }, { 504, 284 }, { 500, 294 }, { 495, 303 }, { 488, 310 },
              { 479, 315 }, { 469, 319 }, { 459, 320 }, { 181, 320 }, { 171, 321 }, { 161, 325 }, { 152, 330 },
              { 145, 337 }, { 140, 346 }, { 136, 356 }, { 135, 366 }, { 135, 409 }, { 136, 419 }, { 140, 429 },
              { 145, 438 }, { 152, 445 }, { 161, 450 }, { 171, 454 }, { 181, 455 }, { 590, 455 } },
        },
        decor = { { 540, 170, 13, "tent" }, { 300, 395, 13, "tent" }, { 30, 250, 13 }, { 520, 395, 13 } },
    },
    {   -- Intermediate (one road, water): the
        -- road rings the black pool once, crossing itself, then winds out past
        -- the smaller pools; a ship in the black pool sees the whole ring
        key = "dustwallow",
        ground = { 0.26, 0.29, 0.28 },
        icon = I .. "INV_Misc_Fish_14",
        water = { { 318, 255, 22 }, { 106, 400, 40 }, { 488, 292, 28 }, { 64, 165, 20 } },   -- the swamp shows either side of where the road crosses itself
        lanes = {
            { { 590, 90 }, { 186, 90 }, { 176, 91 }, { 166, 95 }, { 157, 100 }, { 150, 107 }, { 145, 116 },
              { 141, 126 }, { 140, 136 }, { 140, 274 }, { 141, 284 }, { 145, 294 }, { 150, 303 }, { 157, 310 },
              { 166, 315 }, { 176, 319 }, { 186, 320 }, { 354, 320 }, { 364, 319 }, { 374, 315 }, { 383, 310 },
              { 390, 303 }, { 395, 294 }, { 399, 284 }, { 400, 274 }, { 400, 236 }, { 399, 226 }, { 395, 216 },
              { 390, 207 }, { 383, 200 }, { 374, 195 }, { 364, 191 }, { 354, 190 }, { 296, 190 }, { 286, 191 },
              { 276, 195 }, { 267, 200 }, { 260, 207 }, { 255, 216 }, { 251, 226 }, { 250, 236 }, { 250, 384 },
              { 251, 394 }, { 255, 404 }, { 260, 413 }, { 267, 420 }, { 276, 425 }, { 286, 429 }, { 296, 430 },
              { 454, 430 }, { 464, 431 }, { 474, 435 }, { 483, 440 }, { 490, 447 }, { 495, 456 }, { 499, 466 },
              { 500, 476 }, { 500, 530 } },
        },
        decor = { { 380, 485, 14 }, { 520, 170, 13 }, { 160, 480, 13 } },
    },
    {   -- Intermediate (two ways in, one out,
        -- water): two roads come down either bank of the river, turn to face each
        -- other across it (a tower between reaches both), join, and wind on as
        -- one road to the way out
        key = "crossroads",
        ground = { 0.48, 0.38, 0.31 },
        icon = I .. "INV_Misc_Map_01",
        water = { { 280, 58, 30 }, { 384, 305, 44 }, { 172, 346, 22 } },   -- the river rises between the roads and pools in the south bend
        lanes = {
            { { 65, -30 }, { 65, 54 }, { 66, 64 }, { 70, 74 }, { 75, 83 }, { 82, 90 }, { 91, 95 }, { 101, 99 },
              { 111, 100 }, { 198, 100 }, { 209, 102 }, { 220, 107 }, { 228, 115 }, { 233, 126 }, { 235, 138 },
              { 235, 152 }, { 238, 164 }, { 246, 172 }, { 258, 175 }, { 269, 178 }, { 277, 186 }, { 280, 198 },
              { 280, 220 }, { 279, 230 }, { 276, 240 }, { 270, 248 }, { 263, 255 }, { 255, 261 }, { 245, 264 },
              { 235, 265 }, { 136, 265 }, { 126, 266 }, { 116, 270 }, { 107, 275 }, { 100, 282 }, { 95, 291 },
              { 91, 301 }, { 90, 311 }, { 90, 379 }, { 91, 389 }, { 95, 399 }, { 100, 408 }, { 107, 415 },
              { 116, 420 }, { 126, 424 }, { 136, 425 }, { 434, 425 }, { 444, 424 }, { 454, 420 }, { 463, 415 },
              { 470, 408 }, { 475, 399 }, { 479, 389 }, { 480, 379 }, { 480, 376 }, { 481, 366 }, { 485, 356 },
              { 490, 347 }, { 497, 340 }, { 506, 335 }, { 516, 331 }, { 526, 330 }, { 590, 330 } },
            { { 495, -30 }, { 495, 54 }, { 494, 64 }, { 490, 74 }, { 485, 83 }, { 478, 90 }, { 469, 95 },
              { 459, 99 }, { 449, 100 }, { 362, 100 }, { 351, 102 }, { 340, 107 }, { 332, 115 }, { 327, 126 },
              { 325, 138 }, { 325, 152 }, { 322, 164 }, { 314, 172 }, { 302, 175 }, { 291, 178 }, { 283, 186 },
              { 280, 198 }, { 280, 220 }, { 279, 230 }, { 276, 240 }, { 270, 248 }, { 263, 255 }, { 255, 261 },
              { 245, 264 }, { 235, 265 }, { 136, 265 }, { 126, 266 }, { 116, 270 }, { 107, 275 }, { 100, 282 },
              { 95, 291 }, { 91, 301 }, { 90, 311 }, { 90, 379 }, { 91, 389 }, { 95, 399 }, { 100, 408 },
              { 107, 415 }, { 116, 420 }, { 126, 424 }, { 136, 425 }, { 434, 425 }, { 444, 424 }, { 454, 420 },
              { 463, 415 }, { 470, 408 }, { 475, 399 }, { 479, 389 }, { 480, 379 }, { 480, 376 }, { 481, 366 },
              { 485, 356 }, { 490, 347 }, { 497, 340 }, { 506, 335 }, { 516, 331 }, { 526, 330 }, { 590, 330 } },
        },
        decor = { { 155, 185, 13, "tent" }, { 405, 185, 13, "tent" }, { 30, 480, 13, "rock" }, { 535, 250, 13, "rock" } },
    },
    {   -- Intermediate (one way in, two
        -- out; Redridge has its lake): one road in
        -- from the west splits; each half runs a loop round its own crag,
        -- crosses itself and leaves, one north and one south; the strip
        -- between the loops reaches both
        key = "redridge",
        ground = { 0.51, 0.36, 0.29 },
        icon = I .. "INV_Stone_15",
        water = { { 62, 82, 35 } },   -- Lake Everstill, in the north-west corner above the way in
        lanes = {
            { { -30, 250 }, { 94, 250 }, { 104, 249 }, { 114, 245 }, { 123, 240 }, { 130, 233 }, { 135, 224 },
              { 139, 214 }, { 140, 204 }, { 140, 91 }, { 141, 81 }, { 145, 71 }, { 150, 62 }, { 157, 55 }, { 166, 50 },
              { 176, 46 }, { 186, 45 }, { 409, 45 }, { 419, 46 }, { 429, 50 }, { 438, 55 }, { 445, 62 }, { 450, 71 },
              { 454, 81 }, { 455, 91 }, { 455, 139 }, { 454, 149 }, { 450, 159 }, { 445, 168 }, { 438, 175 },
              { 429, 180 }, { 419, 184 }, { 409, 185 }, { 311, 185 }, { 301, 184 }, { 291, 180 }, { 282, 175 },
              { 275, 168 }, { 270, 159 }, { 266, 149 }, { 265, 139 }, { 265, -30 } },
            { { -30, 250 }, { 94, 250 }, { 104, 251 }, { 114, 255 }, { 123, 260 }, { 130, 267 }, { 135, 276 },
              { 139, 286 }, { 140, 296 }, { 140, 409 }, { 141, 419 }, { 145, 429 }, { 150, 438 }, { 157, 445 },
              { 166, 450 }, { 176, 454 }, { 186, 455 }, { 409, 455 }, { 419, 454 }, { 429, 450 }, { 438, 445 },
              { 445, 438 }, { 450, 429 }, { 454, 419 }, { 455, 409 }, { 455, 361 }, { 454, 351 }, { 450, 341 },
              { 445, 332 }, { 438, 325 }, { 429, 320 }, { 419, 316 }, { 409, 315 }, { 311, 315 }, { 301, 316 },
              { 291, 320 }, { 282, 325 }, { 275, 332 }, { 270, 341 }, { 266, 351 }, { 265, 361 }, { 265, 530 } },
        },
        decor = { { 520, 250, 18, "rock" }, { 45, 190, 16, "rock" }, { 45, 405, 16, "rock" }, { 360, 115, 22, "castle" } },
    },
    {   -- Advanced (two roads, no water):
        -- each road climbs its own edge of the wood and turns in along the top,
        -- then both run the whole way down the middle side by side, with a strip
        -- between them where one tower reaches both
        key = "duskwood",
        ground = { 0.16, 0.15, 0.15 },
        icon = I .. "Spell_Shadow_Twilight",
        lanes = {
            { { -30, 480 }, { 34, 480 }, { 44, 478 }, { 52, 472 }, { 58, 464 }, { 60, 454 }, { 60, 71 },
              { 62, 61 }, { 68, 53 }, { 76, 47 }, { 86, 45 }, { 199, 45 }, { 209, 47 }, { 217, 53 },
              { 223, 61 }, { 225, 71 }, { 225, 530 } },
            { { 590, 480 }, { 526, 480 }, { 516, 478 }, { 508, 472 }, { 502, 464 }, { 500, 454 }, { 500, 71 },
              { 498, 61 }, { 492, 53 }, { 484, 47 }, { 474, 45 }, { 361, 45 }, { 351, 47 }, { 343, 53 },
              { 337, 61 }, { 335, 71 }, { 335, 530 } },
        },
        decor = { { 130, 250, 26, "graves" }, { 430, 250, 26, "graves" }, { 280, 25, 16, "graves" } },
    },
    {   -- Advanced (two roads, water): one road
        -- winds down and up the jungle, the other cuts across it and down,
        -- crossing it three times, with river pools between
        key = "stranglethorn",
        ground = { 0.25, 0.27, 0.19 },
        icon = I .. "INV_Misc_Head_Troll_01",
        water = { { 250, 80, 40 }, { 488, 66, 26 }, { 229, 340, 30 }, { 384, 410, 24 } },   -- a shore along the north
        lanes = {
            { { -30, 40 }, { 104, 40 }, { 114, 41 }, { 124, 45 }, { 133, 50 }, { 140, 57 }, { 145, 66 },
              { 149, 76 }, { 150, 86 }, { 150, 379 }, { 151, 389 }, { 155, 399 }, { 160, 408 }, { 167, 415 },
              { 176, 420 }, { 186, 424 }, { 196, 425 }, { 264, 425 }, { 274, 424 }, { 284, 420 }, { 293, 415 },
              { 300, 408 }, { 305, 399 }, { 309, 389 }, { 310, 379 }, { 310, 181 }, { 311, 171 }, { 315, 161 },
              { 320, 152 }, { 327, 145 }, { 336, 140 }, { 346, 136 }, { 356, 135 }, { 414, 135 }, { 424, 136 },
              { 434, 140 }, { 443, 145 }, { 450, 152 }, { 455, 161 }, { 459, 171 }, { 460, 181 }, { 460, 530 } },
            { { 590, 260 }, { 111, 260 }, { 101, 261 }, { 91, 265 }, { 82, 270 }, { 75, 277 }, { 70, 286 },
              { 66, 296 }, { 65, 306 }, { 65, 429 }, { 66, 439 }, { 70, 449 }, { 75, 458 }, { 82, 465 },
              { 91, 470 }, { 101, 474 }, { 111, 475 }, { 202, 475 }, { 213, 477 }, { 222, 483 }, { 228, 492 },
              { 230, 502 }, { 230, 530 } },
        },
        decor = { { 380, 480, 14 }, { 520, 380, 15 }, { 45, 170, 14 }, { 380, 55, 14 } },
    },
    {   -- Expert (two roads, no water): two drag
        -- strips, each a straight out, a U-turn and a straight back, with lava down
        -- the middle of each U; the ground between the near straights reaches both
        key = "spire",
        ground = { 0.10, 0.09, 0.08 }, lava = true,
        icon = I .. "INV_Misc_Head_Dragon_Black",
        water = { { 160, 140, 18 }, { 292, 140, 15 }, { 330, 360, 18 }, { 106, 428, 34 }, { 452, 212, 28 } },
        lanes = {
            { { -30, 80 }, { 320, 80 }, { 330, 81 }, { 341, 84 }, { 350, 88 }, { 359, 94 }, { 366, 101 },
              { 372, 110 }, { 376, 119 }, { 379, 130 }, { 380, 140 }, { 379, 150 }, { 376, 161 }, { 372, 170 },
              { 366, 179 }, { 359, 186 }, { 350, 192 }, { 341, 196 }, { 330, 199 }, { 320, 200 }, { -30, 200 } },
            { { 590, 420 }, { 240, 420 }, { 230, 419 }, { 219, 416 }, { 210, 412 }, { 201, 406 }, { 194, 399 },
              { 188, 390 }, { 184, 381 }, { 181, 370 }, { 180, 360 }, { 181, 350 }, { 184, 339 }, { 188, 330 },
              { 194, 321 }, { 201, 314 }, { 210, 308 }, { 219, 304 }, { 230, 301 }, { 240, 300 }, { 590, 300 } },
        },
        decor = { { 490, 140, 14, "basalt" }, { 70, 360, 14, "basalt" }, { 520, 250, 13, "basalt" }, { 40, 250, 13, "basalt" } },
    },
    {   -- Extreme (three roads, no water):
        -- the top road runs out along the north and folds back the way it came,
        -- the bottom road the same along the south, and the middle one runs
        -- straight between them; every strip between two roads reaches both
        key = "alterac",
        ground = { 0.58, 0.58, 0.58 },
        icon = I .. "Spell_Frost_WindWalkOn",
        lanes = {
            { { -30, 40 }, { 474, 40 }, { 484, 42 }, { 492, 48 }, { 498, 56 }, { 500, 66 }, { 500, 124 },
              { 498, 134 }, { 492, 142 }, { 484, 148 }, { 474, 150 }, { -30, 150 } },
            { { -30, 260 }, { 590, 260 } },
            { { 590, 460 }, { 86, 460 }, { 76, 458 }, { 68, 452 }, { 62, 444 }, { 60, 434 }, { 60, 396 },
              { 62, 386 }, { 68, 378 }, { 76, 372 }, { 86, 370 }, { 590, 370 } },
        },
        decor = { { 300, 95, 14, "pine" }, { 260, 415, 14, "pine" }, { 540, 95, 13, "pine" }, { 20, 415, 13, "pine" } },
    },
}
HL.MAP_BY_KEY = {}
for i, m in ipairs(HL.MAPS) do m.index = i; HL.MAP_BY_KEY[m.key] = m end

------------------------------------------------------------------------
-- Rounds: 85 of them. Each line is a round's groups in order: a count, then
-- the gem (by its colour, see COLOUR) or elite (moab = Infernal,
-- bfb = Black Drake, zomg = Black Dragon), with "camo" (stealthed) and
-- "regen" (regrowing), and "@start+duration": when the group sets out and
-- how long it takes to come out, in seconds.
-- Traits in a group: a = armoured, s = stealthed, r = regrowing,
-- f = fortified. Past the last round Game.lua builds waves from a
-- formula (freeplay), where the other traits come too.
------------------------------------------------------------------------
local ROUNDS = {
    "20 red @0+17.51",
    "30 red @0+16.56",
    "10 red @0+5.14, 5 blue @5.71+2.28, 10 red @8.56+5.14",
    "20 red @0+10.85, 15 blue @11.42+7.99, 10 red @19.98+2.89",
    "10 blue @0+5.14, 5 red @5.71+2.28, 15 blue @8.56+7.99",
    "4 green @0+1.71, 15 red @2.28+7.99, 15 blue @10.85+9.99",
    "10 blue @0+5.14, 5 green @5.71+4.95, 20 red @11.81+10.85, 15 blue @22.82+3.99",
    "20 blue @0+10.85, 2 green @11.42+0.57, 10 red @12.56+1.97, 12 green @18.27+10.65",
    "30 green @0+18.96",
    "60 blue @0+35, 20 blue @35+9, 22 blue @44+4",                          -- 10
    "2 yellow @0+0.57, 12 green @3.8+6.28, 10 blue @10.24+3.8, 10 red @13.62+4.58",
    "10 green @0+5.14, 15 blue @5.71+6.08, 5 yellow @14.28+3.12",
    "100 red @0+27.42, 4 yellow @11.42+1.35, 23 green @17.13+13.7",
    "18 red @0+9.71, 5 blue @2.85+1.12, 5 green @5.71+1.12, 4 yellow @8.56+0.95, 31 red @9.5+17.13, 10 blue @15.96+1.39, 5 green @19.84+1.39, 5 yellow @23.71+1.55",
    "20 red @0+10.85, 3 pink @12.42+0.83, 12 green @15.13+8, 5 yellow @23.2+2.65",
    "20 green @0+10.85, 4 pink @1.68+14.59, 8 yellow @13.58+1.43",
    "8 regen yellow @0+4",
    "60 green @0+25, 20 green @25+1.82",
    "10 green @0+2.89, 5 regen yellow @2.33+2.85, 7 pink @5.95+7.62, 4 yellow @13.5+2.28",
    "6 black @0+5.25",                                                      -- 20
    "10 pink @0+5.14, 4 pink @5.71+1.44",
    "8 white @0+4.57",
    "5 black @0+1.94, 4 white @5.76+1.85",
    "1 camo green @0",
    "31 regen yellow @0+17.13",
    "23 pink @0+8.7, 4 zebra @11+3.42",
    "45 yellow @0+7.72, 45 green @9.42+7.34, 55 blue @19+5.53, 120 red @24.58+6.44",
    "4 lead @0+4",
    "25 yellow @0+9, 12 regen pink @13.5+2.11",
    "9 lead @0+13",                                                         -- 30
    "8 zebra @0+5.08, 2 regen zebra @5.92+1.71",
    "25 black @0+13.7, 28 white @14.28+16.5, 8 lead @31.41+4",
    "20 camo yellow @0+25.5",
    "140 yellow @0+34.11, 5 zebra @7.5+18.1",
    "25 white @0+10, 5 rainbow @14.35+2.28, 35 pink @19.21+7",
    "20 pink @3.5+1.51, 20 pink @11.92+1.34, 41 pink @20.42+2.83",
    "20 black @0+10.85, 20 white @11.42+10.85, 15 lead @22.84+7.99, 10 zebra @31.41+5.14, 7 camo white @41.92+1.59",
    "17 white @0+3.6, 42 regen pink @2+23.41, 14 lead @4.83+8.56, 10 zebra @12.09+6.28, 4 rainbow @25.73+2.85",
    "10 black @0+5.14, 10 white @5.71+5.14, 20 lead @11.42+7.26, 20 zebra @22.84+10.85, 18 rainbow @34.26+9.71",
    "10 rainbow @0+5.14, 4 ceramic @7.96+1.71",                             -- 40
    "60 black @0+18.77, 60 zebra @18.85+27.36",
    "6 regen rainbow @0+5, 6 camo rainbow @6+5",
    "10 rainbow @0+5.14, 7 ceramic @5.71+3.55",
    "10 zebra @0+10, 10 zebra @9.92+7, 10 zebra @20.75+2, 10 zebra @22.67+1",
    "25 rainbow @0+13.7, 200 pink @14.28+60.73, 8 lead @75+4",
    "1 moab @0",
    "12 ceramic @0+6.28, 70 camo pink @6.5+18.14",
    "120 regen pink @0+39.7, 50 rainbow @39.68+23.39",
    "343 green @0+55.34, 10 rainbow @4+5.14, 18 ceramic @15.5+6.54, 20 zebra @29.27+3.51, 10 rainbow @43+5.14, 10 regen rainbow @43+5.14",
    "1 moab @0, 8 lead @0.57+4, 20 red @9.89+1.34, 20 ceramic @16.56+10.85, 1 moab @28",-- 50
    "20 ceramic @0+15.42, 18 regen rainbow @15.99+5.14",
    "25 rainbow @0+13.7, 1 moab @14.28, 5 ceramic @14.85+2.28, 1 moab @17.7, 5 ceramic @18.27+2.28",
    "80 camo pink @0+45.11, 1 moab @27.96, 1 moab @31.98, 1 moab @35.73",
    "35 ceramic @0+19.41, 1 moab @6.23, 1 moab @11.99",
    "10 ceramic @1.17+1.64, 10 ceramic @7.83+1.47, 10 ceramic @14.42+1.47, 10 ceramic @22.17+0.91, 1 moab @28.78",
    "40 regen rainbow @0+12, 1 moab @15.18",
    "2 moab @0+0.57, 40 rainbow @0.97+25.25, 2 moab @12.56+0.57",
    "5 moab @0+43.98, 29 ceramic @0+44.15",
    "50 ceramic @0+27.98, 28 camo lead @10.2+7.45",
    "1 bfb @0",                                                             -- 60
    "150 regen zebra @0+20, 5 moab @1.92+14",
    "6 moab @1.08+25, 300 camo pink @1.14+56.52, 15 camo regen rainbow @57.5+7.99",
    "75 lead @0+42.25, 40 ceramic @3.88+0.2, 40 ceramic @20.08+0.2, 42 ceramic @36.42+0.2",
    "9 moab @0+5.75",
    "100 zebra @0+32.35, 70 rainbow @32.59+14.31, 50 ceramic @47.32+10.85, 3 moab @58.57+0.57, 2 bfb @60+2",
    "2 moab @0+0.5, 2 moab @7+0.5, 4 moab @13.92+1, 4 moab @20.75+0.75",
    "5 moab @0+2.28, 15 ceramic @9.1+7.99, 5 moab @24.15+2.28",
    "4 moab @0+1.71, 1 bfb @7.44",
    "60 lead @0+16.55, 70 regen ceramic @17.13+41.94",
    "200 camo rainbow @0+40, 4 moab @40+1.14",                              -- 70
    "30 ceramic @0+16.55, 10 moab @4.42+5",
    "38 regen ceramic @0+21.68, 1 bfb @3.42, 1 bfb @16.12",
    "7 moab @0+2.28, 2 bfb @13.4+3, 2 moab @26.38+0.57",
    "100 ceramic @0+56.53, 1 bfb @41.43",
    "1 bfb @0, 14 lead @0.57+7.43, 2 moab @8.56+0.57, 1 bfb @9.71, 14 lead @10.28+7.43, 2 moab @18.27+0.57, 1 bfb @22.49",
    "60 regen ceramic @0+1.77",
    "14 moab @0+58.92, 5 bfb @26.67+4.55",
    "150 rainbow @0+90, 75 ceramic @10+1.17, 1 bfb @44.08, 72 camo ceramic @77.92+1.2",
    "500 regen rainbow @0+60, 7 bfb @3.2+52.95",
    "31 moab @0+20",                                                        -- 80
    "9 bfb @0+20",
    "400 camo regen rainbow @0+60, 10 bfb @0+20",
    "50 ceramic @0+60, 50 ceramic @0.1+60, 50 ceramic @0.2+60, 30 moab @10+10",
    "50 moab @0+25, 10 bfb @5+20",
    "1 zomg @0",
}

-- the round list's colours, as the gems' places in HL.LAYERS
local COLOUR = { red = 1, blue = 2, green = 3, yellow = 4, pink = 5, black = 6, white = 7, zebra = 8,
    lead = 9, rainbow = 10, ceramic = 11 }
local ELITE = { moab = "ogrelord", bfb = "drake", zomg = "dragon" }
HL.COLOUR = COLOUR

HL.WAVES = {}
for w, line in ipairs(ROUNDS) do
    local groups = {}
    for part in line:gmatch("[^,]+") do
        -- "<count> <gem> @<start>+<duration>": the first sets out at `start`
        -- seconds into the round, the last `duration` seconds after it
        local n, rest, start, dur = part:match("^%s*(%d+)%s+(.-)%s*@([%d%.]+)%+?([%d%.]*)%s*$")
        assert(n, "round " .. w .. ": no timing in '" .. part .. "'")
        n, start, dur = tonumber(n), tonumber(start), tonumber(dur) or 0
        local traits = (rest:find("camo", 1, true) and "s" or "") .. (rest:find("regen", 1, true) and "r" or "")
        local name = rest:match("(%a+)$")
        local boss, layer = ELITE[name], COLOUR[name]
        assert(boss or layer, "round " .. w .. ": no such gem " .. tostring(name))
        groups[#groups + 1] = { layer = layer, boss = boss, n = n, gap = n > 1 and dur / (n - 1) or 1, at = start,
            traits = traits ~= "" and traits or nil }
    end
    HL.WAVES[w] = groups
end
HL.WIN_WAVE = #HL.WAVES      -- the designed waves; past these, freeplay's formula
-- A run is won at its difficulty's last round: 50 on Easy, 65 on
-- Medium, all 85 on Hard.
