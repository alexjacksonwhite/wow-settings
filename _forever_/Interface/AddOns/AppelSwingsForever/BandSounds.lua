local _, addon_data = ...

-- A sound when the range readout's band changes: each band its own sound
-- (cfg.sounds[band], a LibSharedMedia name; none by default), picked in the
-- options' band editor.
--
-- A band has to hold SETTLE before it counts, so a flicker on an edge stays
-- quiet, and two sounds are never closer than GAP. A sound the gap held back
-- still plays once the gap is over, if you're still in that band: the last
-- sound heard always names the band you settled in. Quiet for a new target's
-- first band, a lost target and the options' stand-in. Replayed on two saved
-- watches (the melee edge flips back within 0.3 s on about a third of
-- entries): 0.2 s and 1 s let only a few of those brief flip-backs speak,
-- and the sound comes about a step after the change.
local bands = addon_data.bands
if not bands then return end

local SETTLE, GAP, FORGET = 0.2, 1.0, 1.0

-- Shipped with the addon (Sounds\CREDITS.txt): the WeakAuras SharedMedia
-- sounds that state their licence, under WeakAuras' own names, so a player
-- with that addon too sees each sound once.
local FOLDER = "Interface\\AddOns\\AppelSwingsForever\\Sounds\\"
local SHIPPED = {
    { "Heartbeat Single", "HeartbeatSingle" }, { "Batman Punch", "BatmanPunch" },
    { "Bike Horn", "BikeHorn" }, { "Boxing Arena Gong", "BoxingArenaSound" },
    { "Bleat", "Bleat" }, { "Cat Meow", "CatMeow2" }, { "Kitten Meow", "KittenMeow" },
    { "Robot Blip", "RobotBlip" }, { "Sharp Punch", "SharpPunch" }, { "Water Drop", "WaterDrop" },
    { "Air Horn", "AirHorn" }, { "Applause", "Applause" }, { "Banana Peel Slip", "BananaPeelSlip" },
    { "Blast", "Blast" }, { "Cartoon Voice Baritone", "CartoonVoiceBaritone" },
    { "Cartoon Walking", "CartoonWalking" }, { "Cow Mooing", "CowMooing" },
    { "Ringing Phone", "RingingPhone" }, { "Roaring Lion", "RoaringLion" }, { "Shotgun", "Shotgun" },
    { "Squish Fart", "SquishFart" }, { "Temple Bell", "TempleBellHuge" }, { "Torch", "Torch" },
    { "Warning Siren", "WarningSiren" },
}
local function LSM()
    if not LibStub then return nil end
    local ok, lib = pcall(LibStub, "LibSharedMedia-3.0", true)
    return ok and lib or nil
end
do
    local lib = LSM()
    if lib then
        for _, s in ipairs(SHIPPED) do
            pcall(lib.Register, lib, "sound", s[1], FOLDER .. s[2] .. ".ogg")
        end
    end
end

-- Every sound on offer: None first, then all registered ones by name (other
-- addons' too, e.g. Nock's spoken range cues), asked when the menu opens so
-- ones registered late are in.
function bands.SoundList()
    local list = { { name = "None" } }
    local lib = LSM()
    if lib then
        local names = lib:List("sound") or {}
        for _, n in ipairs(names) do
            if n ~= "None" then list[#list + 1] = { name = n } end
        end
    end
    return list
end

-- Plays a sound by name now; false when there's no such sound (an addon it
-- came from was removed) or the game would not play it.
function bands.PlaySound(name)
    if not name or name == "" or name == "None" then return false end
    local lib = LSM()
    local path = lib and lib:Fetch("sound", name, true)
    if not path or not PlaySoundFile then return false end
    local ok, played = pcall(PlaySoundFile, path, bands.soundChannel or "Master")
    return ok and played ~= false
end

-- Whether a sound name is still there (shown as missing in the editor).
function bands.SoundKnown(name)
    if not name or name == "None" then return true end
    local lib = LSM()
    return lib and lib:Fetch("sound", name, true) ~= nil or false
end

local band, since, said, lastSay, fresh = nil, nil, nil, -1e9, true
-- A new target: its first band is no change.
addon_data.core.RegisterEvent("PLAYER_TARGET_CHANGED", function()
    band, since, said, fresh = nil, nil, nil, true
end)

-- Each poll of the readout (Bands.lua UpdateBands): the band shown now
-- (nil with no target), and whether it's the options' stand-in.
function bands.SoundTick(cur, standIn, now)
    if standIn or not cur then
        band, since = nil, nil
        if not cur then said, fresh = nil, true end
        return
    end
    if cur ~= band then band, since = cur, now end
    if band == said or now - since < SETTLE then return end
    if fresh then
        -- The first band on a target: settled in silence.
        said, fresh = band, false
        return
    end
    local name = bands.sounds and bands.sounds[band]
    -- A band with no sound: nothing heard and no gap started. What was last
    -- heard is only forgotten after a while away (FORGET), so a flicker out
    -- of a band with a sound and back doesn't play it again.
    if not name or name == "None" then
        if now - since >= FORGET then said = band end
        return
    end
    if now - lastSay < GAP then return end
    said, lastSay = band, now
    bands.PlaySound(name)
end
