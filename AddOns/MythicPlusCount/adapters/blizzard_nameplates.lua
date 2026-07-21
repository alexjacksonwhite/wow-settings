-- MythicPlusCount - Blizzard Nameplates adapter.
local ADDON_NAME, NS = ...
local MPC = NS.MPC

MPC.Adapters = MPC.Adapters or {}
MPC.Adapters.Blizzard = MPC.Nameplates:MakeAdapter({
    name = "Blizzard",
    getAnchor = function(nameplate)
        if nameplate.UnitFrame and nameplate.UnitFrame.healthBar then
            return nameplate.UnitFrame.healthBar
        end
        return nameplate
    end,
})
