





local DF = DandersFrames




















local pairs, ipairs = pairs, ipairs
local format = string.format
local tinsert, tsort = table.insert, table.sort
local pcall = pcall
local EnumerateFrames = EnumerateFrames
local issecretvalue = issecretvalue or function() return false end



local KNOWN_ADDONS = {
    { pat = "quartz",     name = "Quartz" },
    { pat = "weakauras",  name = "WeakAuras" },
    { pat = "plater",     name = "Plater" },
    { pat = "omnicc",     name = "OmniCC" },
    { pat = "minicc",     name = "MiniCC" },
    { pat = "details",    name = "Details!" },
    { pat = "bigwigs",    name = "BigWigs" },
    { pat = "littlewigs", name = "LittleWigs" },
    { pat = "cell",       name = "Cell" },
    { pat = "elvuf",      name = "ElvUI" },
    { pat = "elvui",      name = "ElvUI" },
    { pat = "grid2",      name = "Grid2" },
    { pat = "vuhdo",      name = "VuhDo" },
    { pat = "clique",     name = "Clique" },
    { pat = "gladius",    name = "Gladius" },
    { pat = "sarena",     name = "sArena" },
    { pat = "tellmewhen", name = "TellMeWhen" },
    { pat = "nugrunning", name = "NugRunning" },
    { pat = "hekili",     name = "Hekili" },
    { pat = "exrt",       name = "MethodRaidTools/exRT" },
    { pat = "w-method",   name = "MethodRaidTools" },
}




local function DerivePrefix(name)

    local prefix = name:match("^(%a+)")
    if not prefix or #prefix < 3 then return nil end



    local lower = prefix:lower()
    if lower == "frame" or lower == "button" or lower == "container"
       or lower == "ui" or lower == "status" or lower == "uiparent"
       or lower == "worldframe" then
        return nil
    end
    return prefix
end




local IGNORE_ADDON = { DandersFrames = true }



local function GlobalTaint(name)
    if not name or name == "" then return nil end
    local ok, isSecure, addon = pcall(issecurevariable, name)
    if ok and not isSecure and addon and addon ~= "" and not IGNORE_ADDON[addon] then
        return addon
    end
    return nil
end




local function FieldTaint(frame)
    local n = 0
    for k in pairs(frame) do
        if type(k) == "string" then
            local ok, isSecure, addon = pcall(issecurevariable, frame, k)
            if ok and not isSecure and addon and addon ~= "" and not IGNORE_ADDON[addon] then
                return addon
            end
        end
        n = n + 1
        if n >= 80 then break end
    end
    return nil
end



local function GuessAddon(frame)
    local name = frame:GetName()


    if name and name ~= "" and _G[name] == frame then
        local a = GlobalTaint(name)
        if a then return a, true end
    end


    local a = FieldTaint(frame)
    if a then return a, true end





    local p, guard = frame:GetParent(), 0
    while p and guard < 5 do
        if p == UIParent or p == WorldFrame or p:IsForbidden() then break end
        local pn = p:GetName()
        local pa = (pn and _G[pn] == p and GlobalTaint(pn)) or FieldTaint(p)
        if pa then return pa, true end
        p = p:GetParent()
        guard = guard + 1
    end


    local names = {}
    if name and name ~= "" then names[#names + 1] = name end
    if frame.GetDebugName then
        local ok, dn = pcall(frame.GetDebugName, frame)
        if ok and dn and dn ~= "" then names[#names + 1] = dn end
    end
    for _, s in ipairs(names) do
        local low = s:lower()
        for _, entry in ipairs(KNOWN_ADDONS) do
            if low:find(entry.pat, 1, true) then
                return entry.name, true
            end
        end
    end
    for _, s in ipairs(names) do
        local prefix = DerivePrefix(s)
        if prefix then return prefix, false end
    end
    return nil, false
end


local function IsWidget(v)
    return type(v) == "table" and type(v.GetObjectType) == "function"
        and type(v.GetParent) == "function"
end








local function BuildDFFrameSet()
    local set = {}

    local SUBS = {
        healthBar = ".healthBar", powerBar = ".powerBar", castBar = ".castBar",
        contentOverlay = ".contentOverlay", border = ".border",
        background = ".background", nameText = ".nameText", healthText = ".healthText",
    }



    local function collectOwned(frame, label)
        for k, v in pairs(frame) do
            if IsWidget(v) then
                if not set[v] then set[v] = label .. "#" .. tostring(k) end
            elseif type(v) == "table" then
                for _, vv in pairs(v) do
                    if IsWidget(vv) and not set[vv] then
                        set[vv] = label .. "#" .. tostring(k)
                    end
                end
            end
        end
    end

    local function addUnit(frame, label)
        if not frame then return end
        set[frame] = label
        for key, suffix in pairs(SUBS) do
            local sub = frame[key]
            if sub then set[sub] = label .. suffix end
        end
        collectOwned(frame, label)
    end

    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(function(f, _, unit) addUnit(f, unit) end)
    end
    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(function(f, _, unit) addUnit(f, unit) end)
    end
    if DF.IterateArenaFrames then
        DF:IterateArenaFrames(function(f, _, unit) addUnit(f, "arena:" .. unit) end)
    end



    local roots = { DF.partyHeader, DF.partyContainer, DF.arenaHeader }
    if DF.raidSeparatedHeaders then
        for _, h in pairs(DF.raidSeparatedHeaders) do roots[#roots + 1] = h end
    end
    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
        roots[#roots + 1] = DF.FlatRaidFrames.header
    end
    for _, h in ipairs(roots) do
        if h and not set[h] then set[h] = (h.GetName and h:GetName()) or "DFHeader" end
    end

    return set
end















local function DFAnchorOf(f, dfSet)
    local np = f:GetNumPoints()
    if type(np) ~= "number" or issecretvalue(np) then return nil end
    for i = 1, np do
        local _, relTo = f:GetPoint(i)
        if relTo and not issecretvalue(relTo) and dfSet[relTo] then
            return dfSet[relTo]
        end
    end
    return nil
end





local SCAN_CHUNK = 1500

local scanRunning = false

function DF:ScanFrameAttachments()



    if scanRunning then
        DF:Err("An attachment scan is already running.")
        return
    end
    scanRunning = true

    local dfSet = BuildDFFrameSet()

    local results = {}
    local total = 0

    local function record(label, foreign, kind)
        local addon, curated = GuessAddon(foreign)
        results[label] = results[label] or {}
        tinsert(results[label], {
            otype   = foreign:GetObjectType() or "?",
            name    = foreign:GetName(),
            addon   = addon,
            curated = curated,
            kind    = kind,
        })
        total = total + 1
    end






    local verdict, path = {}, {}
    local function isInDFTree(frame)
        local node, guard, n = frame, 0, 0
        while node and guard < 80 do
            local cached = verdict[node]
            if cached ~= nil then
                for i = 1, n do verdict[path[i]] = cached end
                return cached
            end
            if dfSet[node] then
                for i = 1, n do verdict[path[i]] = true end
                verdict[node] = true
                return true
            end
            n = n + 1; path[n] = node
            node = node:GetParent()
            guard = guard + 1
        end
        for i = 1, n do verdict[path[i]] = false end
        return false
    end

    local scanned = 0
    local cursor = nil

    local function Report()
        local o = DF:Out("Attachment Scan", format("%d frames scanned", scanned))
        if total == 0 then

            o:Line("No other addons appear to be attached to DandersFrames unit frames.", "GOOD")
            o:Line("A foreign frame re-parented onto ours with no name cannot be detected.", "NEUTRAL")
            return
        end

        local labels = {}
        for label in pairs(results) do labels[#labels + 1] = label end
        tsort(labels)

        for _, label in ipairs(labels) do
            o:Section(label, #results[label])
            for _, e in ipairs(results[label]) do
                local who
                if e.addon and e.curated then
                    who = e.addon
                elseif e.addon then
                    who = e.addon .. "?"
                else
                    who = "unknown addon"
                end
                local nm = e.name or "<anonymous>"
                o:Item(who, format("%s [%s, %s]", nm, e.otype, e.kind))
            end
        end


        o:Line(format("%d attachment(s) found across %d frame(s).", total, #labels), "WARN")
    end













    local function Step()


        local ok, more = pcall(function()
            local budget = 0
            local f = EnumerateFrames(cursor)
            while f and budget < SCAN_CHUNK do
                scanned = scanned + 1
                budget = budget + 1
                if not f:IsForbidden() and not isInDFTree(f) then
                    local parent = f:GetParent()
                    if parent and dfSet[parent] then



                        local nm = f:GetName()
                        if nm and not nm:find("Danders", 1, true) then
                            record(dfSet[parent], f, "parented")
                        end
                    else

                        local okA, label = pcall(DFAnchorOf, f, dfSet)
                        if okA and label then record(label, f, "anchored") end
                    end
                end
                cursor = f
                f = EnumerateFrames(f)
            end
            return f ~= nil
        end)
        if not ok then
            scanRunning = false
            DF:Err("Attachment scan aborted: " .. tostring(more))
            return
        end
        if more then
            C_Timer.After(0, Step)
        else
            scanRunning = false
            Report()
        end
    end

    Step()
end
