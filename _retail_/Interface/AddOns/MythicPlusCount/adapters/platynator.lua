-- MythicPlusCount - Platynator adapter.
local ADDON_NAME, NS = ...
local MPC = NS.MPC

MPC.Adapters = MPC.Adapters or {}
MPC.Adapters.Platynator = MPC.Nameplates:MakeAdapter({
    name = "Platynator",
    isAvailable = function() return _G.Platynator ~= nil end,
})
