
ElvCharacterDB = {
["ChatEditHistory"] = {
"/raid gg",
"/p o./",
"/p gg",
"/rat",
"/rl",
"/console Sound_EnablePetSounds 0",
"/run local v=GetCVar(\"Sound_EnablePetSounds\"); if v==\"1\" then SetCVar(\"Sound_EnablePetSounds\",\"0\"); print(\"||cffffcc00[Sound]||r Pet sounds: OFF\") else SetCVar(\"Sound_EnablePetSounds\",\"1\"); print(\"||cffffcc00[Sound]||r Pet sounds: ON\") end",
"/run local v=GetCVar(\"Sound_EnablePetSounds\"); local on=(v==\"1\"); SetCVar(\"Sound_EnablePetSounds\", on and \"0\" or \"1\"); print(\"\\124cffffcc00[Sound]\\124r Pet sounds: \"..(on and \"OFF\" or \"ON\"))",
"/run local v=GetCVar(\"Sound_EnablePetSounds\"); local on=(v==\"1\"); SetCVar(\"Sound_EnablePetSounds\", on and \"0\" or \"1\"); print(\"\\124cffffcc00[Sound]\\124r Pet sounds: \"..(on and \"\\124cffff0000OFF\\124r\" or \"\\124cff00ff00ON\\124r\"))",
"/run for k,v in pairs(C_CVar.GetCVarInfoTable()) do print(k,v) end",
"/run ConsoleExec(\"cvarlist\")",
"/run for _,c in ipairs(Settings.GetAllSettings()) do if c.variable then print(c.variable) end end",
"/run local function walk(t) for _,v in pairs(t) do if type(v)==\"table\" then if v.variable then print(v.variable) end walk(v) end end end walk(Settings)",
"/run print(\"PROXY_SICKNESS GetCVar =\", GetCVar(\"PROXY_SICKNESS\"))",
"/run local function scan(t, needle, path, seen) seen=seen or {}; if seen[t] then return end; seen[t]=true; for k,v in pairs(t) do local p=path..\".\"..tostring(k); if type(v)==\"string\" and v==needle then local var = rawget(t,\"variable\") or rawget(t,\"cvar\")",
"/run for n,i in next,{BloodB=54753,Gargon=61160,CloudS=62254,Undead=62255,Ottuk=66444,Dragon=72094,Fireowl=78842,Direhorn=138430,Mech=205154,Feather=242155}do local ok=(i<99999 and C_QuestLog.IsQuestFlaggedCompleted(i))or(i>99999 and IsPlayerSpell(i));pri",
"/run print(C_QuestLog.IsQuestFlaggedCompleted(86458))",
"/run for k,v in pairs({['Direhorns']=138430,['Mechanicals']=205154,['Feathermanes']=242155})do print(format('%s: %s', k, IsPlayerSpell(v) and 'Yes' or 'No')) end",
"/run for n,i in next,{BloodB=54753,Gargon=61160,CloudS=62254,Undead=62255,Ottuk=66444,Dragon=72094,Fireowl=78842,Direhorn=138430,Mech=205154,Feather=242155}do print(i<99999 and C_QuestLog.IsQuestFlaggedCompleted(i) or i>99999 and IsPlayerSpell(i),n)end",
"/run for k,v in pairs({['Dragonkin']=72094,['Ottok']=66444,['Blood Beasts']=54753,['Cloud Serpents']=62254,['Gargon']=61160,['Undead']=62255})do print(format('%s: %s', k, C_QuestLog.IsQuestFlaggedCompleted(v) and 'Yes' or 'No')) end",
},
["ChatHistoryLog"] = {
},
["ConvertKeybindings"] = true,
}
