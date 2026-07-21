-- MythicPlusCount - ThreatPlates adapter.
local ADDON_NAME, NS = ...
local MPC = NS.MPC

MPC.Adapters = MPC.Adapters or {}
MPC.Adapters.ThreatPlates = MPC.Nameplates:MakeAdapter({
    name = "ThreatPlates",
    isAvailable = function() return _G.TidyPlatesThreat ~= nil end,
    getAnchor = function(nameplate)
        local tp = nameplate.TPFrame and nameplate.TPFrame.visual
        if tp and tp.healthbar then return tp.healthbar end
        if nameplate.UnitFrame and nameplate.UnitFrame.healthBar then
            return nameplate.UnitFrame.healthBar
        end
        return nameplate
    end,
})
