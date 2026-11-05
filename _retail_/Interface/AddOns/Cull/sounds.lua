-- Cull: Sound Muting
-- MuteSoundFile(fileDataID) — mutes at the audio file level
-- To find IDs: https://wago.tools/files
-- To identify live: /script hooksecurefunc("PlaySound", function(id) print("PlaySound:", id) end)

local muteFileIDs = {
  -- Mount vendor NPC voice lines (original: MuteMountMerchants by Jerek Dain)

  -- Grand Expedition Yak: Cousin Slowhands
  640336, 640338, 640340,                         -- Welcome (SoundKit 31613)
  640314, 640316, 640318, 640320,                 -- Farewell (SoundKit 31616)
  -- Grand Expedition Yak: Mystic Birdhat
  640180, 640182, 640184,                         -- Welcome (SoundKit 31595)
  640158, 640160, 640162, 640164,                 -- Farewell (SoundKit 31598)
  -- Mighty Caravan Brutosaur: Merchant Maku
  1998117, 1998118, 1998119,                      -- Welcome (SoundKit 109415)
  1998112, 1998114, 1998115,                      -- Farewell (SoundKit 109416)
  -- Mighty Caravan Brutosaur: Collector Unta
  1998116,                                        -- Welcome (SoundKit 109419)
  1998113,                                        -- Farewell (SoundKit 109418)
  -- Traveler's Tundra Mammoth: Hakmud of Argus
  557341, 557335, 557328, 557331, 557325, 557324, -- Welcome (SoundKit 9772)
  557342, 557326, 557322, 557332, 557338, 557334, -- Farewell (SoundKit 9769)
  -- Traveler's Tundra Mammoth: Mojodishu
  562812, 562802, 562815, 562814, 562816, 562807, 562804, 562803, -- Welcome (SoundKit 6657)
  562809, 562808, 562813, 562817, 562806,         -- Farewell (SoundKit 5953)
  -- Traveler's Tundra Mammoth: Drix Blackwrench
  550818, 550817, 550805, 550813, 550819, 550806, 550820, 550809, -- Welcome (SoundKit 6632)
  550807, 550808, 550812,                         -- Farewell (SoundKit 5965)

  -- Delve companion voice lines: Brann Bronzebeard & Magni
  5769020,5768808,5768801,5768809,5768841,5768797,5768799,5768838,5768837,5768796,
  5769018,5768836,5768802,5769017,5769019,5769016,5768826,5769071,5768819,5768820,
  5768839,5768967,5768828,5769036,5768827,5768810,5768814,5768975,5768823,5768979,
  5768963,5768811,5768977,5768800,5768965,5768849,5769037,5769059,5768972,5768824,
  5768840,5768833,5768962,5768978,5768805,5769031,5769060,5768973,5768974,5768806,
  5769069,5768816,5768822,5769038,5768821,5768971,5768803,5769039,5768807,5768815,
  5768818,5768825,5769058,5768976,5768817,5769075,5768829,5768804,5768964,5768966,
  6715145,6715140,

  -- Valeera (delves)
  7243762,7243934,7329273,7430043,7430047,7430050,7430053,7430056,7430059,7430063,
  7430066,7430069,7430072,7430075,7430078,7430082,7430086,7430089,7430092,7430095,
  7430098,7430101,7430104,7430107,7430110,7430113,7430116,7430119,7430122,7430125,
  7430156,7430159,7430162,7430165,7430168,7430171,7430174,7430177,7430180,7430183,
  7430186,7430189,7430192,7430196,7430199,7430202,7430205,7430208,7430211,7430230,
  7430233,7430237,7430257,7430268,7430275,7430283,7430294,7430314,7430324,7430333,
  7430336,7430339,7430342,7430345,7430348,7430351,7430354,7430357,7430360,7430363,
  7430366,7430369,7430372,7430375,7430378,7430381,7430384,7430388,7430391,7430394,
  7430397,7430400,7430405,7430416,7430423,7430428,7430431,7430434,7430437,7430440,
  7430443,7430446,7430449,7430452,7430456,7430459,7430462,7430465,7430468,7430471,
  7430474,7430477,7430480,7430483,7430486,7430489,7430492,7430498,7430506,7430512,
  7430516,7430519,7430538,7430547,7430550,7430555,7430561,7430565,7430733,7430740,
  7430751,7430754,7430778,7430781,7430784,7430787,7430790,7430793,7430796,7430799,
  7430864,7430867,7430870,7430881,7430973,7430985,7430989,7431077,7431084,7431087,
  7431093,7431103,7431106,7431109,7431112,7431115,7431119,7431123,7440991,7461759,

  -- Error and spell fizzle sounds (interface/error.ogg, spells/fizzle/*)
  567415, 569772, 569773, 569774, 569775, 569776,
}

for _, id in ipairs(muteFileIDs) do
  MuteSoundFile(id)
end


local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
if LSM then
  LSM:Register("sound", "Cull: Wilhelm Scream", "Interface\\AddOns\\Cull\\Media\\wilhelm.ogg")
end

table.insert(CullFeatures, { module = "Sounds", label = "Mount Vendor Voices", description = "Mutes Yak, Brutosaur, Mammoth vendor NPCs" })
table.insert(CullFeatures, { module = "Sounds", label = "Delve Companion Voices", description = "Mutes Brann, Magni, Valeera voice lines" })
table.insert(CullFeatures, { module = "Sounds", label = "Error Sounds", description = "Mutes the generic error sound and spell fizzle sounds" })
-- GENERATED, edit src/modules/sounds.lua
