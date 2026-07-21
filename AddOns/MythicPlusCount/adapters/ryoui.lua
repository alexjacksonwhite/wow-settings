-- MythicPlusCount - RyoUI adapter.
local ADDON_NAME, NS = ...
local MPC = NS.MPC

MPC.Adapters = MPC.Adapters or {}
MPC.Adapters.RyoUI = MPC.Nameplates:MakeAdapter({
    name = "RyoUI",
    isAvailable = function() return _G.RyoUI ~= nil end,
    getAnchor = function(nameplate)
        if nameplate.healthbar then return nameplate.healthbar end
        if nameplate.UnitFrame and nameplate.UnitFrame.healthBar then
            return nameplate.UnitFrame.healthBar
        end
        return nameplate
    end,
})
