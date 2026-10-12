-- MythicPlusCount - Plater adapter.
local ADDON_NAME, NS = ...
local MPC = NS.MPC

MPC.Adapters = MPC.Adapters or {}
MPC.Adapters.Plater = MPC.Nameplates:MakeAdapter({
    name = "Plater",
    isAvailable = function() return _G.Plater ~= nil end,
    getAnchor = function(nameplate)
        local u = nameplate.unitFrame or nameplate.UnitFrame
        if u and u.healthBar then return u.healthBar end
        return nameplate
    end,
})
