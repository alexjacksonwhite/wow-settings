-- Per-dungeon milestone markers keyed by Challenge Mode map ID.
-- Unknown mapIDs fall back to a generic 95% Last Boss marker via __index.
-- Users can override/extend via Options UI (stored in
-- MPC.db.progressBar.milestones.dungeons[mapID]) — those merge with defaults.
local ADDON_NAME, NS = ...
local MPC = NS.MPC
local L = NS.L

local LAST_BOSS = (L and L["Last Boss"]) or "Last Boss"

local MILESTONES = {
    -- The War Within — Season 1
    [503] = { { pct = 95,   label = LAST_BOSS } }, -- Ara-Kara, City of Echoes
    [505] = { { pct = 95,   label = LAST_BOSS } }, -- The Dawnbreaker
    [506] = { { pct = 95,   label = LAST_BOSS } }, -- Cinderbrew Meadery
    [507] = { { pct = 95,   label = LAST_BOSS } }, -- Darkflame Cleft
    [525] = { { pct = 95,   label = LAST_BOSS } }, -- Operation: Floodgate

    -- The War Within — Season 2
    [499] = { { pct = 95,   label = LAST_BOSS } }, -- Priory of the Sacred Flame
    [542] = { { pct = 95,   label = LAST_BOSS } }, -- The Rookery
    [378] = { { pct = 95,   label = LAST_BOSS } }, -- Halls of Atonement
    [391] = { { pct = 95,   label = LAST_BOSS } }, -- Tazavesh: Streets of Wonder
    [392] = { { pct = 95,   label = LAST_BOSS } }, -- Tazavesh: So'leah's Gambit

    -- Shadowlands pool
    [370] = { { pct = 95,   label = LAST_BOSS } }, -- Mechagon: Workshop
    [369] = { { pct = 95,   label = LAST_BOSS } }, -- Mechagon: Junkyard
    [375] = { { pct = 95,   label = LAST_BOSS } }, -- Mists of Tirna Scithe
    [376] = { { pct = 95,   label = LAST_BOSS } }, -- The Necrotic Wake
    [377] = { { pct = 95,   label = LAST_BOSS } }, -- De Other Side
    [379] = { { pct = 95,   label = LAST_BOSS } }, -- Plaguefall
    [380] = { { pct = 95,   label = LAST_BOSS } }, -- Sanguine Depths
    [381] = { { pct = 95,   label = LAST_BOSS } }, -- Spires of Ascension
    [382] = { { pct = 95,   label = LAST_BOSS } }, -- Theater of Pain
    [168] = { { pct = 95,   label = LAST_BOSS } }, -- The Everbloom

    -- Dragonflight pool
    [399] = { { pct = 95,   label = LAST_BOSS } }, -- Ruby Life Pools
    [400] = { { pct = 95,   label = LAST_BOSS } }, -- The Nokhud Offensive
    [401] = { { pct = 95,   label = LAST_BOSS } }, -- The Azure Vault
    [402] = { { pct = 95,   label = LAST_BOSS } }, -- Algeth'ar Academy
    [403] = { { pct = 95,   label = LAST_BOSS } }, -- Uldaman: Legacy of Tyr
    [404] = { { pct = 95,   label = LAST_BOSS } }, -- Neltharus
    [405] = { { pct = 95,   label = LAST_BOSS } }, -- Brackenhide Hollow
    [406] = { { pct = 95,   label = LAST_BOSS } }, -- Halls of Infusion
    [463] = { { pct = 95,   label = LAST_BOSS } }, -- DotI: Galakrond's Fall
    [464] = { { pct = 95,   label = LAST_BOSS } }, -- DotI: Murozond's Rise

    -- Midnight — Season 1
    [556] = { { pct = 78.4, label = LAST_BOSS } }, -- Pit of Saron
    [239] = { { pct = 81.3, label = LAST_BOSS } }, -- The Seat of the Triumvirate
    [560] = { { pct = 72.2, label = LAST_BOSS } }, -- Maisara Caverns
    [559] = { { pct = 77.5, label = LAST_BOSS } }, -- Nexus-Point Xenas
    [557] = { { pct = 63.8, label = LAST_BOSS } }, -- Windrunner Spire

    -- Legion / WoD re-runs
    [558] = { { pct = 67.5, label = LAST_BOSS } }, -- Magisters' Terrace
    [227] = { { pct = 95,   label = LAST_BOSS } }, -- Lower Karazhan
    [234] = { { pct = 95,   label = LAST_BOSS } }, -- Upper Karazhan
    [199] = { { pct = 95,   label = LAST_BOSS } }, -- Black Rook Hold
    [198] = { { pct = 95,   label = LAST_BOSS } }, -- Darkheart Thicket
    [206] = { { pct = 95,   label = LAST_BOSS } }, -- Neltharion's Lair
    [210] = { { pct = 95,   label = LAST_BOSS } }, -- Court of Stars
    [200] = { { pct = 95,   label = LAST_BOSS } }, -- Halls of Valor
    [161] = { { pct = 95,   label = LAST_BOSS } }, -- Skyreach
}

local FALLBACK = { { pct = 95, label = LAST_BOSS } }
setmetatable(MILESTONES, { __index = function() return FALLBACK end })

MPC.Data.DEFAULT_MILESTONES = MILESTONES
