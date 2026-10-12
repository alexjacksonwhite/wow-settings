-- Cull: Sound Muting
-- MuteSoundFile(fileDataID) — mutes at the audio file level
-- To find IDs: https://wago.tools/files
-- To identify live: /script hooksecurefunc("PlaySound", function(id) print("PlaySound:", id) end)

-- Mount vendor NPC voice lines (Yak, Brutosaur, Mammoth) are all retail-era mounts
-- with no equivalent vendor NPCs on this channel; nothing left to mute here.

local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
if LSM then
  LSM:Register("sound", "Cull: Wilhelm Scream", "Interface\\AddOns\\Cull\\Media\\wilhelm.ogg")
end
