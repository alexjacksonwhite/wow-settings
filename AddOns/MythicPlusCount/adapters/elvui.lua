-- MythicPlusCount - ElvUI adapter.
local ADDON_NAME, NS = ...
local MPC = NS.MPC

MPC.Adapters = MPC.Adapters or {}
MPC.Adapters.ElvUI = MPC.Nameplates:MakeAdapter({
    name = "ElvUI",
    isAvailable = function() return _G.ElvUI ~= nil end,
    getParent = function(nameplate)
        if nameplate.unitFrame then
            return nameplate.unitFrame.Health or nameplate.unitFrame
        end
        return nameplate
    end,
    getAnchor = function(nameplate)
        if nameplate.unitFrame and nameplate.unitFrame.Health then
            return nameplate.unitFrame.Health
        elseif nameplate.UnitFrame and nameplate.UnitFrame.healthBar then
            return nameplate.UnitFrame.healthBar
        end
        return nameplate
    end,
})
