local addonName, DF = ...
























local pairs = pairs

DF.AuraBlacklist = DF.AuraBlacklist or {}







DF.AuraBlacklist.DebuffSpells = {

    { spellId = 57724,  display = "Sated",                  icon = 136090  },
    { spellId = 57723,  display = "Exhaustion",             icon = 136090  },
    { spellId = 80354,  display = "Temporal Displacement",  icon = 236502  },
    { spellId = 160455, display = "Fatigued",               icon = 132307  },
    { spellId = 95809,  display = "Insanity",               icon = 132127  },

    { spellId = 26013,  display = "BG Deserter",            icon = 135971  },
    { spellId = 71041,  display = "Dungeon Deserter",       icon = 135971  },

    { spellId = 427490, display = "Ride Along Available",   icon = 4640493 },
    { spellId = 447959, display = "Ride Along Active",      icon = 4640493 },
    { spellId = 447960, display = "Ride Along Inactive",    icon = 4640493 },





    { spellId = 206151, display = "Challenger's Burden" },
}






DF.AuraBlacklist.AlternateSpellIDs = {
    [390435] = 57723,
    [264689] = 160455,
}









function DF.AuraBlacklist.BuildExcludeMap(enabledSet)
    if type(enabledSet) ~= "table" then return nil end
    local map, any = {}, false
    for id, on in pairs(enabledSet) do
        if on then map[id] = true; any = true end
    end
    if not any then return nil end
    for alt, primary in pairs(DF.AuraBlacklist.AlternateSpellIDs) do
        if map[primary] then map[alt] = true end
    end
    return map
end
