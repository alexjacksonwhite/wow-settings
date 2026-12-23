local addonName, DF = ...


local pairs, ipairs, type, tonumber, tostring = pairs, ipairs, type, tonumber, tostring
local min, max = math.min, math.max
local format, sub, len, byte = string.format, string.sub, string.len, string.byte


_G[addonName] = DF


local GetAddOnMetadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
DF.VERSION = GetAddOnMetadata(addonName, "Version") or "Unknown"


DF.L = LibStub("AceLocale-3.0"):GetLocale("DandersFrames")
local L = DF.L










DF._localeRefreshers = DF._localeRefreshers or {}
function DF:RegisterLocaleRefresh(fn)
    DF._localeRefreshers[#DF._localeRefreshers + 1] = fn
end
function DF:RunLocaleRefreshers()





    local failed = 0
    for i = 1, #DF._localeRefreshers do
        local ok, err = pcall(DF._localeRefreshers[i])
        if not ok then
            failed = failed + 1
            if DF.DebugError then
                if DF:DebugActive("SCRIPT") then
                    DF:DebugError("SCRIPT", "LocaleRefresh failed: %s", tostring(err))
                end
            end
        end
    end
    if DF:DebugActive("SCRIPT") then
        DF:Debug("SCRIPT", "RunLocaleRefreshers: %d refresher(s), %d failed",
            #DF._localeRefreshers, failed)
    end
end




DF.localeWarningsEnabled = false
function DF:SetLocaleWarnings(enabled)
    if enabled then
        setmetatable(DF.L, { __index = function(self, key)
            rawset(self, key, key)
            geterrorhandler()(("AceLocale-3.0: DandersFrames: Missing entry for '%s'"):format(tostring(key)))
            return key
        end })
    else
        setmetatable(DF.L, { __index = function(self, key)
            rawset(self, key, key)
            return key
        end })
    end
    DF.localeWarningsEnabled = enabled and true or false
end














DF.initialized = false





function DF:EnableFlagsDifferFromLoaded()
    if not DF.db then return false end
    local curParty = DF.db.partyEnabled ~= false
    local curRaid  = DF.db.raidEnabled  ~= false
    return curParty ~= (DF.loadedPartyEnabled ~= false)
        or curRaid  ~= (DF.loadedRaidEnabled  ~= false)
end





function DF:PromptReloadIfEnableFlagsChanged(message)
    if not DF:EnableFlagsDifferFromLoaded() then return end
    if not DF.ShowPopupAlert then return end
    local L = DF.L
    DF:ShowPopupAlert({
        title = L["Reload Required"],
        message = message or L["The new profile changes which frame modes are enabled. A UI reload is required to apply this.\n\nReload now?"],
        buttons = {
            { label = L["Reload Now"], onClick = function() ReloadUI() end },
            { label = L["Later"] },
        },
    })
end










DF.DebugCommands = {}

function DF:IsDevBuild()
    return DF.RELEASE_CHANNEL ~= "release"
end























DF.DebugSlashBySub = {}

function DF:RegisterDebugSlash(key, desc, devOnly, ...)
    local entry = { key = key, desc = desc, dev = devOnly, cmds = { ... } }
    entry.active = not devOnly or DF:IsDevBuild()
    local first = select("#", ...) > 0 and (select(1, ...)) or nil
    entry.sub = type(first) == "string" and first:match("^/df(.+)$") or nil
    table.insert(DF.DebugCommands, entry)
    if entry.active then
        local n = 0
        for i = 1, select("#", ...) do
            local alias = select(i, ...)
            if type(alias) == "string" then
                local word = alias:match("^/df(.+)$")
                if word then




                    DF.DebugSlashBySub[word] = key
                else


                    n = n + 1
                    _G["SLASH_" .. key .. n] = alias
                end
            end
        end
    end
end










DF.EVERYDAY_COMMANDS = {
    help = true, console = true, users = true, reset = true, resetgui = true,
    test = true, hide = true, lock = true, unlock = true, raidlock = true,
    raidunlock = true, clearoverride = true,
}


function DF:CmdPath(word)
    return (DF.EVERYDAY_COMMANDS[word] and "/df " or "/df debug ") .. word
end












DF.DebugSubCommands = {}






DF.DEBUG_SUB_DEV = {}



















DF.DEBUG_SUB_KNOWN = {}





























DF.OUT = {
    BRAND   = "|cff7373f2",
    TITLE   = "|cffffffff",
    SECTION = "|cffffcc00",
    GOOD    = "|cff40d073",
    BAD     = "|cffff6b5e",
    WARN    = "|cffffa832",
    NEUTRAL = "|cff909090",
    CMD     = "|cffeda55f",
}
local O = DF.OUT






local function tone(t) return O[t] or (t and O[t:upper()]) or "" end

local Out = {}
Out.__index = Out
















local RULE = O.NEUTRAL .. ("—"):rep(14) .. "|r"













function DF:Out(module, suffix)
    print(RULE)
    print(O.BRAND .. "DandersFrames|r " .. O.NEUTRAL .. "·|r "
        .. O.TITLE .. (module or ""):upper() .. "|r"
        .. (suffix and (" " .. O.NEUTRAL .. suffix .. "|r") or ""))
    return setmetatable({ module = module }, Out)
end


function Out:Section(name, count)
    print("  " .. O.SECTION .. name .. "|r"
        .. (count and (" " .. O.NEUTRAL .. "(" .. count .. ")|r") or ""))
    return self
end



function Out:Field(key, value, status)
    if type(value) == "boolean" then value = value and "yes" or "no" end
    print("    " .. key .. ": " .. tone(status) .. tostring(value) .. (status and "|r" or ""))
    return self
end


function Out:Line(text, status)
    print("    " .. tone(status) .. text .. (status and "|r" or ""))
    return self
end


function Out:Item(label, detail, status)
    print("    " .. label
        .. (detail and (" " .. O.NEUTRAL .. "—|r " .. tone(status) .. detail .. (status and "|r" or "")) or ""))
    return self
end







function Out:More(items, max, fullCmd)
    local n = #items
    for i = 1, math.min(n, max) do print("    " .. items[i]) end
    if n > max then
        print("    " .. O.NEUTRAL .. "… " .. (n - max) .. " more|r"
            .. (fullCmd and (" " .. O.NEUTRAL .. "—|r " .. O.CMD .. fullCmd .. "|r") or ""))
    end
    return self
end














DF.COMMAND_SIBLINGS = {
    auras     = { "<unit>" },
    auradata  = { "<unit>" },
    dispel    = { "<unit>", "ids", "render" },




    idgate    = {},
    guiwidth  = {},
    adpin     = {},
    gapcheck  = { "all", "clear" },
    guiperf   = { "start", "stop", "report" },
    admissing = { "mark" },



    headers   = { "info", "map", dev = { "init", "refresh", "sort <type>", "horizontal|vertical", "grow <pos>", "center", "self <pos>" } },
    pinned    = { "info", "test", "reinit", "bosstest <1-8>", "bossspawn demo" },
    range     = { "stats", "spell", "dump", "clear" },
    sort      = { "refresh", "clear" },
    flatraid  = { "info", "reinit", "test" },


    api       = { "test", "fire", "snippet", "watch", "list" },
    colorhook = { "on", "off", "api" },
    spelldump = { "<search term>" },
}







function Out:Siblings(cmd)
    local list = DF.COMMAND_SIBLINGS[cmd]
    if not list then return self end


    local path = DF:CmdPath(cmd)
    local parts = {}
    for _, sub in ipairs(list) do
        parts[#parts + 1] = O.CMD .. path .. " " .. sub .. "|r"
    end
    if list.dev and DF:IsDevBuild() then
        for _, sub in ipairs(list.dev) do
            parts[#parts + 1] = O.CMD .. path .. " " .. sub .. "|r"
        end
    end
    if #parts == 0 then return self end
    print("  " .. O.NEUTRAL .. "Also:|r " .. table.concat(parts, " " .. O.NEUTRAL .. "·|r "))
    return self
end


function Out:Hints(...)
    local n = select("#", ...)
    if n == 0 then return self end
    local parts = {}
    for i = 1, n do parts[i] = O.CMD .. (select(i, ...)) .. "|r" end
    print("  " .. O.NEUTRAL .. "More:|r " .. table.concat(parts, " " .. O.NEUTRAL .. "·|r "))
    return self
end








function DF:Say(text, value, status)
    print(O.BRAND .. "DandersFrames|r " .. O.NEUTRAL .. "·|r " .. text
        .. (value and (" " .. tone(status or "GOOD") .. value .. "|r") or ""))
end


function DF:Err(text)
    print(O.BRAND .. "DandersFrames|r " .. O.NEUTRAL .. "·|r " .. O.BAD .. text .. "|r")
end








DF.DEBUG_GROUP_ORDER = { "auras", "frames", "click", "gui", "data", "system", "other" }
DF.DEBUG_GROUP_NAMES = {
    auras  = "Auras, dispel and the aura container",
    frames = "Frames, layout and sorting",
    click  = "Click-casting",
    gui    = "Settings window",
    data   = "Profiles, spell data and exports",
    system = "System, API and performance",
    other  = "Other",
}


DF.DEBUG_GROUP_OF = {
    auras = "auras", auradata = "auras", dispel = "auras", auraexp = "auras",
    duration = "auras", idgate = "auras", ppdump = "auras", ppbadge = "auras",
    ownpreview = "auras",
    admissing = "auras", cbt = "auras",

    headers = "frames", flatraid = "frames", sort = "frames",
    roster = "frames", pinned = "frames", range = "frames", arena = "frames",
    attached = "frames", zorder = "frames", mousefoci = "frames",
    flatdebug = "frames", flatoverlay = "frames", raidbg = "frames",
    rostertest = "frames",

    cc = "click", clickcast = "click", spelldump = "click",
    casthistory = "click", clearhistory = "click", resetconflict = "click",

    pixelcheck = "gui", gapcheck = "gui", navprobe = "gui", guiwidth = "gui",
    guiperf = "gui",
    tdmirror = "gui", colorhook = "gui", overridedebug = "gui", atlas = "gui",
    icons = "gui",

    auditspells = "data", exportaudit = "data", overrides = "data",
    localewarn = "data", testids = "data", autotest = "data", searchdrift = "data",

    api = "system", profiler = "system", profile = "system",
    memtest = "system", debugrested = "system",


    debugfonts = "system",
}













function DF:RegisterDebugSub(cmd, desc, devOnly, args, hidden)
    table.insert(DF.DebugSubCommands, { cmd = cmd, desc = desc, dev = devOnly, args = args, hidden = hidden })



    if devOnly then DF.DEBUG_SUB_DEV[cmd] = true end


    DF.DEBUG_SUB_KNOWN[cmd] = true
end
























function DF:MemTestDisabled(key)
    return DF.MemTestArmed == true
        and DF.MemTest ~= nil
        and DF.MemTest[key] == false
end



DF.auraLayoutVersion = 1





do
    local UnitIsUnit, issecretvalue = UnitIsUnit, issecretvalue
    local CanCompareUnitTokens = C_Secrets and C_Secrets.CanCompareUnitTokens
    function DF.UnitIsUnit(unit1, unit2)
        if not (unit1 and unit2) then return nil end
        if CanCompareUnitTokens and not CanCompareUnitTokens(unit1, unit2) then return nil end
        local same = UnitIsUnit(unit1, unit2)
        if issecretvalue and issecretvalue(same) then return nil end
        return same
    end
end

function DF:InvalidateAuraLayout()
    DF.auraLayoutVersion = (DF.auraLayoutVersion or 0) + 1



    if DF.RefreshFactoryRows then DF:RefreshFactoryRows() end











    if DF.UpdateAllTestAuras then DF:UpdateAllTestAuras() end
    if DF.UpdateAllTestMissingBuff then DF:UpdateAllTestMissingBuff() end
    if DF.UpdateAllTestDefensiveBar then DF:UpdateAllTestDefensiveBar() end
end





















DF.sliderDragCount = 0
DF.sliderDragging = false
DF.sliderLightweightFunc = nil
DF.sliderLightweightName = nil
DF.sliderUpdateCallCount = 0


local SIZE_UPDATE_INTERVAL = 0.033
local lastSizeUpdate = 0





function DF:OnSliderDragStart(lightweightFunc, funcName, usePreviewMode)
    DF.sliderDragCount = (DF.sliderDragCount or 0) + 1
    DF.sliderDragging = true






    DF.sliderLightweightFunc = lightweightFunc
    DF.sliderLightweightName = funcName or "unknown"
    DF.sliderUpdateCallCount = 0

    if DF:DebugActive("GUI") then
        DF:Debug("GUI", "Slider drag START (%d held) - %s%s",
            DF.sliderDragCount,
            lightweightFunc and ("lightweight: " .. tostring(DF.sliderLightweightName))
                or "no lightweight function (will skip until release)",
            usePreviewMode and " (PREVIEW MODE)" or "")
    end
end


function DF:OnSliderDragStop()
    local count = (DF.sliderDragCount or 0) - 1
    if count < 0 then



        DF:DebugWarn("GUI", "Slider drag STOP with no drag held - refcount underflow")
        count = 0
    end
    DF.sliderDragCount = count
    DF.sliderDragging = count > 0

    if DF:DebugActive("GUI") then
        DF:Debug("GUI", "Slider drag STOP (%d still held) - %s lightweight calls",
            count, tostring(DF.sliderUpdateCallCount))
    end



    if count > 0 then return end

    DF.sliderLightweightFunc = nil
    DF.sliderLightweightName = nil







    local isRaidMode = DF.GUI and DF.GUI.SelectedMode == "raid"
    if isRaidMode and DF.raidTestMode then
        if DF.UpdateRaidTestFrames then
            DF:UpdateRaidTestFrames()
        end
        if DF.UpdateAllRaidPetFrames then
            DF:UpdateAllRaidPetFrames()
        end
    end
end








function DF:ThrottledUpdateAll()
    DF:UpdateAll()
end








local function IterateFramesInMode(mode, updateFunc)
    if mode == "raid" then

        if DF.raidTestMode and DF.testRaidFrames then
            local raidDb = DF:GetRaidDB()
            local testFrameCount = raidDb and raidDb.raidTestFrameCount or 10
            for i = 1, testFrameCount do
                local frame = DF.testRaidFrames[i]
                if frame and frame:IsShown() then
                    if updateFunc(frame, i, "raid" .. i) then return end
                end
            end
        elseif DF.IterateRaidFrames then

            DF:IterateRaidFrames(updateFunc)
        end
    else

        if DF.testMode and DF.testPartyFrames then
            local db = DF:GetDB()
            local testFrameCount = db and db.testFrameCount or 5
            for i = 0, testFrameCount - 1 do
                local frame = DF.testPartyFrames[i]
                if frame and frame:IsShown() then
                    local unit = (i == 0) and "player" or ("party" .. i)
                    if updateFunc(frame, i, unit) then return end
                end
            end
        elseif DF.IteratePartyFrames then

            DF:IteratePartyFrames(updateFunc)
        end
    end
end










function DF:LightweightUpdateFrameSize(force)

    local now = GetTime()
    if not force and now - lastSizeUpdate < SIZE_UPDATE_INTERVAL then
        return
    end
    lastSizeUpdate = now
    
    DF.sliderUpdateCallCount = DF.sliderUpdateCallCount + 1
    
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    
    if mode == "raid" then

        if DF.raidTestMode then

            if DF.RefreshTestFramesWithLayout then
                DF:RefreshTestFramesWithLayout()
            end
        else

            if DF.UpdateRaidLayout then
                DF:UpdateRaidLayout()
            end
        end
    else

        local db = DF.db[mode]
        if not db then return end





        if DF.testMode and DF.RefreshTestFramesWithLayout then
            DF:RefreshTestFramesWithLayout()
            return
        end

        local frameWidth = db.frameWidth or 120
        local frameHeight = db.frameHeight or 50












        local skipResize = InCombatLockdown()

        local function UpdateFrame(frame)
            if not frame then return end
            if not (skipResize and frame.dfIsHeaderChild) then
                frame:SetSize(frameWidth, frameHeight)
            end





            DF:AnchorHealthBarsToPadding(frame, db)

            if db.resourceBarMatchWidth and frame.dfPowerBar and DF.ApplyResourceBarLayout then
                DF:ApplyResourceBarLayout(frame)
            end
        end

        IterateFramesInMode(mode, UpdateFrame)



        if DF.headersInitialized and DF.ApplyHeaderSettings then
            DF:ApplyHeaderSettings()
        end


        if DF.testMode and DF.LightweightPositionPartyTestFrames then
            local testFrameCount = db.testFrameCount or 5
            DF:LightweightPositionPartyTestFrames(testFrameCount)
        end
        

        if DF.UpdateAllPetFrames then
            DF:UpdateAllPetFrames(true)
        end
    end
end


function DF:LightweightUpdateFrameSpacing()

    local now = GetTime()
    if now - lastSizeUpdate < SIZE_UPDATE_INTERVAL then
        return
    end
    lastSizeUpdate = now
    

    if not DF.testMode and not DF.raidTestMode then
        if DF.headersInitialized and DF.ApplyHeaderSettings then
            DF:ApplyHeaderSettings()
        end
    end
    
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    
    if mode == "raid" then

        if DF.raidTestMode then

            if DF.RefreshTestFramesWithLayout then
                DF:RefreshTestFramesWithLayout()
            end
        else
            if DF.UpdateRaidLayout then
                DF:UpdateRaidLayout()
            end
        end
    else

        if DF.testMode then

            if DF.LightweightPositionPartyTestFrames then
                local db = DF:GetDB()
                local testFrameCount = db and db.testFrameCount or 5
                DF:LightweightPositionPartyTestFrames(testFrameCount)
            elseif DF.UpdateAllFrames then
                DF:UpdateAllFrames()
            end
        else

            if DF.UpdateAllFrames then
                DF:UpdateAllFrames()
            end
        end

        if DF.UpdateAllPetFrames then
            DF:UpdateAllPetFrames()
        end
    end
end

function DF:LightweightUpdateRaidLayout()
    DF:LightweightUpdateFrameSize()
end

function DF:LightweightUpdateFrameScale()

    local now = GetTime()
    if now - lastSizeUpdate < SIZE_UPDATE_INTERVAL then
        return
    end
    lastSizeUpdate = now

    local mode = DF.GUI and DF.GUI.SelectedMode or "party"

    if mode == "raid" then
        DF:UpdateRaidContainerPosition()
        if DF.raidTestMode then
            if DF.RefreshTestFramesWithLayout then
                DF:RefreshTestFramesWithLayout()
            end
        elseif DF.UpdateRaidLayout then
            DF:UpdateRaidLayout()
        end
    else
        DF:UpdateContainerPosition()
        if DF.testMode and DF.LightweightPositionPartyTestFrames then
            local db = DF:GetDB()
            local testFrameCount = db and db.testFrameCount or 5
            DF:LightweightPositionPartyTestFrames(testFrameCount)
        end
        if DF.UpdateAllPetFrames then
            DF:UpdateAllPetFrames(true)
        end
    end


    DF:UpdatePermanentMoverAnchor("party")
    DF:UpdatePermanentMoverAnchor("raid")
end














DF.STOCK_BAR_TEXTURE = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist"
local _df_warnedMissingTexture = {}



local _df_missingTextures = {}


function DF:GetMissingTextures()
    local out = {}
    for path in pairs(_df_missingTextures) do out[#out + 1] = path end
    table.sort(out)
    return out
end

DF.OUR_MEDIA_PREFIX = "interface\\addons\\dandersframes\\media\\"


local function ourMediaKey(asset)
    if type(asset) ~= "string" then return nil end
    local lower = asset:lower()
    if lower:find(DF.OUR_MEDIA_PREFIX, 1, true) ~= 1 then return nil end
    return lower:sub(#DF.OUR_MEDIA_PREFIX + 1)
end
DF.GetOurMediaKey = ourMediaKey













local function textureKnown(asset)
    if asset == nil then return nil end
    local key = ourMediaKey(asset)
    if key then
        local manifest = DF.SHIPPED_MEDIA


        if manifest and not manifest[key] then return false end















        if not asset:find("%.%w+$") then
            local real = DF.SHIPPED_MEDIA_FILENAME and DF.SHIPPED_MEDIA_FILENAME[key]
            if not real then return true end
            asset = DF.OUR_MEDIA_PREFIX .. real
        end
    end
    local api = C_UIFileAsset
    if not (api and api.IsKnownFile) then return nil end
    local ok, known = pcall(api.IsKnownFile, asset)
    if not ok then return nil end
    return known and true or false
end
DF.IsTexturePresent = textureKnown






local function warnMissingTexture(path)
    if not path or _df_warnedMissingTexture[path] then return end
    _df_warnedMissingTexture[path] = true
    _df_missingTextures[path] = true




    if DF.DebugActive and DF:DebugActive("TEXTURE") then DF:DebugWarn("TEXTURE", "Missing texture '%s' — using stock fallback", tostring(path)) end

    local shown = tostring(path)



    local key = DF.GetOurMediaKey and DF.GetOurMediaKey(path)
    local tail
    if key then
        shown = shown:match("([^\\]+)$") or shown



        if DF.SHIPPED_MEDIA and DF.SHIPPED_MEDIA[key] then
            tail = "It ships with DandersFrames but is missing from disk — your install may be incomplete. Reinstalling should restore it."
        else
            tail = "It is no longer part of DandersFrames — pick a new one in the texture settings."
        end
    else
        tail = "It belongs to another addon — reinstall or re-enable it, or pick a different texture."
    end
    print(("|cff66ccffDandersFrames|r: texture |cffffd200%s|r is missing, using a stock texture instead. %s")
        :format(shown, tail))
end







local function recordBarTexture(bar, requested, applied)
    bar.dfBaseTexture = requested
    bar.dfAppliedTexture = applied



    local fill = bar.GetStatusBarTexture and bar:GetStatusBarTexture()
    if fill then fill.dfWrapPath = nil end
    DF:ApplyBarTextureTiling(bar, applied)
end









function DF:SafeSetStatusBarTexture(bar, path, stock)
    if not bar then return end
    if textureKnown(path) == false then
        local fallback = stock or DF.STOCK_BAR_TEXTURE
        bar:SetStatusBarTexture(fallback)
        warnMissingTexture(path)

        recordBarTexture(bar, fallback, fallback)
        return false
    end







    bar:SetStatusBarTexture(path)
    recordBarTexture(bar, path, path)
    return true
end









function DF:SafeSetTexture(region, path, stock)
    if not region then return end
    local applied, ok = path, true
    if textureKnown(path) == false then
        applied = stock or DF.STOCK_BAR_TEXTURE
        warnMissingTexture(path)
        ok = false
    end
    local mode = DF:GetBarTextureTiling(applied)
    if mode and DF.TileWrapArgs then
        region:SetTexture(applied, DF.TileWrapArgs(mode))
    else
        region:SetTexture(applied)
    end
    DF:ApplyTextureTiling(region, applied, true)
    return ok
end











































local ABSORB_TILES = { "DF_Absorb_V1", "DF_Absorb_V1_Medium", "DF_Absorb_V1_Wide", "DF_Absorb_V1_Wider" }





















local SYMBOL_TILES = {
    "DF_Absorb_V2_Plus_Small",  "DF_Absorb_V2_Plus_Medium",  "DF_Absorb_V2_Plus_Large",
    "DF_Absorb_V2_Minus_Small", "DF_Absorb_V2_Minus_Medium", "DF_Absorb_V2_Minus_Large",
}

DF.TILED_BAR_TEXTURES = {}



DF.TILED_BAR_TILE_SIZE = {}
for _, list in ipairs({ ABSORB_TILES, SYMBOL_TILES }) do
    for _, name in ipairs(list) do
        DF.TILED_BAR_TEXTURES["Interface\\AddOns\\DandersFrames\\Media\\" .. name .. ".png"] = "BOTH"
    end
end






































DF.TILED_VERTICAL_COMPANION = {}
DF.TILED_COMPANION_BASE = DF.TILED_COMPANION_BASE or {}
for _, name in ipairs(ABSORB_TILES) do
    local base = "Interface\\AddOns\\DandersFrames\\Media\\" .. name
    DF.TILED_VERTICAL_COMPANION[base .. ".png"] = base .. "_Vert.png"
    DF.TILED_COMPANION_BASE[base .. "_Vert.png"] = base .. ".png"


    DF.TILED_BAR_TEXTURES[base .. "_Vert.png"] = "BOTH"
end












DF.TILED_MIRROR_COMPANION = {}
do
    local MEDIA = "Interface\\AddOns\\DandersFrames\\Media\\"
    for _, name in ipairs({ "DF_Absorb_V1", "DF_Absorb_V1_Medium", "DF_Absorb_V1_Wide", "DF_Absorb_V1_Wider", "DF_Layer_Diagonal", "DF_Layer_Diagonal_HD" }) do
        local base, mirror = MEDIA .. name .. ".png", MEDIA .. name .. "_Mirror.png"
        local mirrorVert = MEDIA .. name .. "_Mirror_Vert.png"
        DF.TILED_MIRROR_COMPANION[base] = mirror
        DF.TILED_VERTICAL_COMPANION[mirror] = mirrorVert


        DF.TILED_COMPANION_BASE[mirror] = base
        DF.TILED_COMPANION_BASE[mirrorVert] = base
        DF.TILED_BAR_TEXTURES[mirror] = "BOTH"
        DF.TILED_BAR_TEXTURES[mirrorVert] = "BOTH"
    end
end


function DF:CanMirrorTexture(path)
    if not path then return false end
    local base = DF.TILED_COMPANION_BASE[path] or path
    return DF.TILED_MIRROR_COMPANION[base] ~= nil
end






do
    local MEDIA = "Interface\\AddOns\\DandersFrames\\Media\\"
    local patterns = { "DF_Layer_Diagonal", "DF_Layer_Diagonal_HD", "DF_Layer_Dots", "DF_Layer_Grid", "DF_Layer_Checker" }
    local leaning = { DF_Layer_Diagonal = true, DF_Layer_Diagonal_HD = true }
    for _, name in ipairs(patterns) do
        local path = MEDIA .. name .. ".png"
        DF.TILED_BAR_TEXTURES[path] = "BOTH"
        if leaning[name] then
            local vert = MEDIA .. name .. "_Vert.png"
            DF.TILED_VERTICAL_COMPANION[path] = vert
            DF.TILED_COMPANION_BASE[vert] = path
            DF.TILED_BAR_TEXTURES[vert] = "BOTH"
        end
    end

    for _, name in ipairs({ "DF_Pattern_Biohazard_V1", "DF_Pattern_Heart_V1", "DF_Pattern_Heart_V2", "DF_Pattern_Minus_B_V1", "DF_Pattern_Plus_B_V1", "DF_Pattern_Plus_B_V2", "DF_Pattern_Plus_BG_V1", "DF_Pattern_Radioactive_V1", "DF_Pattern_Shield_V1", "DF_Pattern_Star_V1", "DF_Pattern_X_B_V1", "DF_Pattern_X_B_V2" }) do
        DF.TILED_BAR_TEXTURES[MEDIA .. name .. ".png"] = "BOTH"
        DF.TILED_BAR_TILE_SIZE[MEDIA .. name .. ".png"] = 64
    end
    for _, name in ipairs({ "DF_Layer_Shade_Top", "DF_Layer_Shade_Bottom", "DF_Layer_Shade_Bevel", "DF_Layer_Shade_Tube" }) do
        local path, vert = MEDIA .. name .. ".png", MEDIA .. name .. "_Vert.png"
        DF.TILED_BAR_TEXTURES[path] = "HORIZ"
        DF.TILED_VERTICAL_COMPANION[path] = vert
        DF.TILED_COMPANION_BASE[vert] = path
        DF.TILED_BAR_TEXTURES[vert] = "VERT"
    end
end











function DF:ResolveBarTexture(path, isVertical, mirror)
    if not path then return path end
    local base = DF.TILED_COMPANION_BASE and DF.TILED_COMPANION_BASE[path] or path

    if mirror then base = DF.TILED_MIRROR_COMPANION and DF.TILED_MIRROR_COMPANION[base] or base end
    if isVertical then
        return DF.TILED_VERTICAL_COMPANION[base] or base
    end
    return base
end












function DF:ResolveBarTextureForFill(db, tex, mode, floatingOrientKey)
    local orient = (mode == "FLOATING") and (db[floatingOrientKey] or "HORIZONTAL")
        or (db.healthOrientation or "HORIZONTAL")
    local isVertical = (orient == "VERTICAL" or orient == "VERTICAL_INV")
    local mirror = floatingOrientKey and db[(floatingOrientKey:gsub("Orientation$", "TileMirror"))]
    return DF:ResolveBarTexture(tex, isVertical, mirror), isVertical
end


function DF:GetBarTextureTiling(path)
    return path ~= nil and DF.TILED_BAR_TEXTURES[path] or nil
end



function DF:GetBarTextureTileSize(path)
    local sizes = DF.TILED_BAR_TILE_SIZE
    if not (path and sizes) then return nil end
    local base = DF.TILED_COMPANION_BASE and DF.TILED_COMPANION_BASE[path] or path
    return sizes[base] or sizes[path]
end




function DF:ResolveTileMode(path, override)
    if override == "OFF" then return nil end
    if override == "BOTH" or override == "HORIZ" or override == "VERT" then return override end
    return DF:GetBarTextureTiling(path)
end



local function tileWrapArgs(mode)
    return (mode == "BOTH" or mode == "HORIZ") and "REPEAT" or "CLAMP",
           (mode == "BOTH" or mode == "VERT")  and "REPEAT" or "CLAMP"
end


DF.TileWrapArgs = tileWrapArgs







function DF:ApplyBarTextureTiling(bar, path)
    if not bar or not bar.GetStatusBarTexture then return false end
    local fill = bar:GetStatusBarTexture()
    if not fill then return false end
    local mode = DF:ResolveTileMode(path, bar.dfTileOverride)















    if mode then
        if fill.dfWrapPath ~= path or fill.dfWrapMode ~= mode then
            fill:SetTexture(path, tileWrapArgs(mode))
            fill.dfWrapPath, fill.dfWrapMode = path, mode
        end
    else
        fill.dfWrapPath, fill.dfWrapMode = nil, nil
    end
    fill:SetHorizTile(mode == "BOTH" or mode == "HORIZ")
    fill:SetVertTile(mode == "BOTH" or mode == "VERT")


    if not mode then fill:SetTexCoord(0, 1, 0, 1) end
    return mode ~= nil
end




function DF:ApplyTextureTiling(region, path, wrapAlreadySet, override)
    if not (region and region.SetHorizTile) then return false end
    local mode = DF:ResolveTileMode(path, override)







    if mode and region.SetTexture and not wrapAlreadySet then
        region:SetTexture(path, tileWrapArgs(mode))
    end
    region:SetHorizTile(mode == "BOTH" or mode == "HORIZ")
    region:SetVertTile(mode == "BOTH" or mode == "VERT")
    return mode ~= nil
end









function DF:ApplyBarFillOrientation(bar, isVertical)
    if not bar then return end
    isVertical = isVertical and true or false
    local base = bar.dfBaseTexture
    if base and DF:ResolveTileMode(base, bar.dfTileOverride) then
        if bar.SetRotatesTexture then bar:SetRotatesTexture(false) end

        local want = DF:ResolveBarTexture(base, isVertical, bar.dfTileMirror)
        if want ~= bar.dfAppliedTexture then
            bar:SetStatusBarTexture(want)
            bar.dfAppliedTexture = want


            local fill = bar:GetStatusBarTexture()
            if fill then fill.dfWrapPath = nil end
            DF:ApplyBarTextureTiling(bar, want)
        end
    elseif bar.SetRotatesTexture then
        bar:SetRotatesTexture(isVertical)
    end
end


function DF:LightweightUpdateFontShadows()



    if DF.RefreshFontFamilyShadows then DF:RefreshFontFamilyShadows() end




    if DF.RefreshAllFonts then DF:RefreshAllFonts() end


    if DF.TextDesigner and DF.TextDesigner.Preview and DF.TextDesigner.Preview.RefreshLiveFrames then
        DF.TextDesigner.Preview:RefreshLiveFrames()
    end
end





















local function RelayoutResourceBars()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db or not DF.LayoutResourceBar then return end
    IterateFramesInMode(mode, function(frame)
        if frame and frame.dfPowerBar then DF:LayoutResourceBar(frame, db) end
    end)
end


function DF:LightweightUpdatePowerBarSize()
    RelayoutResourceBars()
end








function DF:LightweightUpdateBorder()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db or not DF.ApplyFrameBorder then return end




    local function UpdateBorder(frame)
        if not frame or not frame.border then return end
        DF:ApplyFrameBorder(frame, db)
        if frame.dfPowerBar and frame.dfPowerBar:IsShown() and DF.LayoutResourceBar then
            DF:LayoutResourceBar(frame, db)
        end
        if DF.SyncHealthBarRect then DF:SyncHealthBarRect(frame, db) end
    end

    IterateFramesInMode(mode, UpdateBorder)
end




function DF:LightweightUpdateIconPosition(iconType)
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end
    
    local function UpdateIcon(frame)
        if not frame then return end
        
        local icon, scale, x, y, anchor
        if iconType == "role" then
            icon = frame.roleIcon
            scale = db.roleIconScale or 1
            x = db.roleIconX or 0
            y = db.roleIconY or 0
            anchor = db.roleIconAnchor or "TOPLEFT"
        elseif iconType == "raidTarget" then
            icon = frame.raidTargetIcon
            scale = db.raidTargetIconScale or 1
            x = db.raidTargetIconX or 0
            y = db.raidTargetIconY or 0
            anchor = db.raidTargetIconAnchor or "CENTER"
        elseif iconType == "readyCheck" then
            icon = frame.readyCheckIcon
            scale = db.readyCheckIconScale or 1
            x = db.readyCheckIconX or 0
            y = db.readyCheckIconY or 0
            anchor = db.readyCheckIconAnchor or "CENTER"
        elseif iconType == "ping" then
            icon = frame.pingIcon
            scale = db.pingIconScale or 1
            x = db.pingIconX or 0
            y = db.pingIconY or 0
            anchor = db.pingIconAnchor or "CENTER"
        elseif iconType == "leader" then
            icon = frame.leaderIcon
            scale = db.leaderIconScale or 1
            x = db.leaderIconX or 0
            y = db.leaderIconY or 0
            anchor = db.leaderIconAnchor or "TOPLEFT"
        elseif iconType == "summon" then
            icon = frame.summonIcon
            scale = db.summonIconScale or 1
            x = db.summonIconX or 0
            y = db.summonIconY or 0
            anchor = db.summonIconAnchor or "CENTER"
        elseif iconType == "resurrection" then
            icon = frame.resurrectionIcon
            scale = db.resurrectionIconScale or 1
            x = db.resurrectionIconX or 0
            y = db.resurrectionIconY or 0
            anchor = db.resurrectionIconAnchor or "CENTER"
        elseif iconType == "phased" then
            icon = frame.phasedIcon
            scale = db.phasedIconScale or 1
            x = db.phasedIconX or 0
            y = db.phasedIconY or 0
            anchor = db.phasedIconAnchor or "TOPRIGHT"
        elseif iconType == "afk" then
            icon = frame.afkIcon
            scale = db.afkIconScale or 1
            x = db.afkIconX or 0
            y = db.afkIconY or 0
            anchor = db.afkIconAnchor or "CENTER"
        elseif iconType == "vehicle" then
            icon = frame.vehicleIcon
            scale = db.vehicleIconScale or 1
            x = db.vehicleIconX or 0
            y = db.vehicleIconY or 0
            anchor = db.vehicleIconAnchor or "BOTTOMRIGHT"
        elseif iconType == "raidRole" then
            icon = frame.raidRoleIcon
            scale = db.raidRoleIconScale or 1
            x = db.raidRoleIconX or 0
            y = db.raidRoleIconY or 0
            anchor = db.raidRoleIconAnchor or "BOTTOMLEFT"
        end
        
        if icon then
            icon:SetScale(scale)
            icon:ClearAllPoints()
            icon:SetPoint(anchor, frame, anchor, x, y)
            DF:SnapPointToPixelGrid(icon, db.pixelPerfect)
        end
    end

    IterateFramesInMode(mode, UpdateIcon)
end


function DF:LightweightUpdateIconAlpha(iconType)
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end
    
    local function UpdateAlpha(frame)
        if not frame then return end
        
        local icon, alpha
        if iconType == "role" then
            icon = frame.roleIcon
            alpha = db.roleIconAlpha or 1
        elseif iconType == "raidTarget" then
            icon = frame.raidTargetIcon
            alpha = db.raidTargetIconAlpha or 1
        elseif iconType == "readyCheck" then
            icon = frame.readyCheckIcon
            alpha = db.readyCheckIconAlpha or 1
        elseif iconType == "ping" then
            icon = frame.pingIcon
            alpha = db.pingIconAlpha or 1
        elseif iconType == "leader" then
            icon = frame.leaderIcon
            alpha = db.leaderIconAlpha or 1
        elseif iconType == "summon" then
            icon = frame.summonIcon
            alpha = db.summonIconAlpha or 1
        elseif iconType == "resurrection" then
            icon = frame.resurrectionIcon
            alpha = db.resurrectionIconAlpha or 1
        elseif iconType == "phased" then
            icon = frame.phasedIcon
            alpha = db.phasedIconAlpha or 1
        elseif iconType == "afk" then
            icon = frame.afkIcon
            alpha = db.afkIconAlpha or 1
        elseif iconType == "vehicle" then
            icon = frame.vehicleIcon
            alpha = db.vehicleIconAlpha or 1
        elseif iconType == "raidRole" then
            icon = frame.raidRoleIcon
            alpha = db.raidRoleIconAlpha or 1
        end
        
        if icon then
            icon:SetAlpha(alpha)
        end
    end
    
    IterateFramesInMode(mode, UpdateAlpha)
end


function DF:LightweightUpdateAuraPosition(auraType)


    DF:InvalidateAuraLayout()
end


function DF:LightweightUpdateHighlight(highlightType)
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end
    
    local function UpdateHighlight(frame)
        if not frame then return end
        
        local highlight, thickness, inset, alpha, color
        if highlightType == "selection" then
            highlight = frame.selectionHighlight or frame.dfSelectionHighlight
            thickness = db.selectionHighlightThickness or 2
            inset = db.selectionHighlightInset or 0
            alpha = db.selectionHighlightAlpha or 1
            color = db.selectionHighlightColor or {r = 1, g = 1, b = 1}
        elseif highlightType == "hover" then
            highlight = frame.hoverHighlight or frame.dfHoverHighlight
            thickness = db.hoverHighlightThickness or 2
            inset = db.hoverHighlightInset or 0
            alpha = db.hoverHighlightAlpha or 0.8
            color = db.hoverHighlightColor or {r = 1, g = 1, b = 1}
        elseif highlightType == "aggro" then
            highlight = frame.aggroHighlight or frame.dfAggroHighlight
            thickness = db.aggroHighlightThickness or 2
            inset = db.aggroHighlightInset or 0
            alpha = db.aggroHighlightAlpha or 1

            if frame.dfAggroColor then
                color = frame.dfAggroColor
            else

                local status = frame.unit and UnitThreatSituation(frame.unit) or 3
                if db.aggroUseCustomColors then
                    if status == 3 then
                        color = db.aggroColorTanking or {r = 1, g = 0, b = 0}
                    elseif status == 2 then
                        color = db.aggroColorHighestThreat or {r = 1, g = 0.5, b = 0}
                    elseif status == 1 then
                        color = db.aggroColorHighThreat or {r = 1, g = 1, b = 0}
                    else
                        color = db.aggroColorTanking or {r = 1, g = 0, b = 0}
                    end
                else

                    if status == 3 then
                        color = {r = 1, g = 0, b = 0}
                    elseif status == 2 then
                        color = {r = 1, g = 0.5, b = 0}
                    elseif status == 1 then
                        color = {r = 1, g = 1, b = 0}
                    else
                        color = {r = 1, g = 0, b = 0}
                    end
                end
            end
        end
        

        if not highlight then
            if DF.UpdateHighlights then
                DF:UpdateHighlights(frame)
            end

            if highlightType == "selection" then
                highlight = frame.selectionHighlight or frame.dfSelectionHighlight
            elseif highlightType == "hover" then
                highlight = frame.hoverHighlight or frame.dfHoverHighlight
            elseif highlightType == "aggro" then
                highlight = frame.aggroHighlight or frame.dfAggroHighlight
            end
        end
        
        if highlight and highlight:IsShown() then




            if DF.InvalidateHighlightStyle then DF:InvalidateHighlightStyle(highlight) end





            if frame.dfHighlightShape then
                if DF.UpdateHighlights then DF:UpdateHighlights(frame) end
                return
            end
            highlight:SetAlpha(alpha)













            local hlScale = highlight.GetEffectiveScale and highlight:GetEffectiveScale()
            if hlScale and DF.SnapHighlightThickness then
                thickness = DF:SnapHighlightThickness(thickness, hlScale)
                inset = DF:SnapHighlightInset(inset, hlScale)
            end


            local top = highlight.top or highlight.topLine
            local bottom = highlight.bottom or highlight.bottomLine
            local left = highlight.left or highlight.leftLine
            local right = highlight.right or highlight.rightLine
            
            if top then
                top:SetHeight(thickness)
                top:ClearAllPoints()
                top:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -inset)
                top:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -inset, -inset)
                top:SetColorTexture(color.r, color.g, color.b, 1)
            end
            if bottom then
                bottom:SetHeight(thickness)
                bottom:ClearAllPoints()
                bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", inset, inset)
                bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)
                bottom:SetColorTexture(color.r, color.g, color.b, 1)
            end
            if left then
                left:SetWidth(thickness)
                left:ClearAllPoints()
                left:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -inset)
                left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", inset, inset)
                left:SetColorTexture(color.r, color.g, color.b, 1)
            end
            if right then
                right:SetWidth(thickness)
                right:ClearAllPoints()
                right:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -inset, -inset)
                right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)
                right:SetColorTexture(color.r, color.g, color.b, 1)
            end
        end
    end
    
    IterateFramesInMode(mode, UpdateHighlight)
end




function DF:LightweightUpdatePowerBarPosition()
    RelayoutResourceBars()
end


function DF:LightweightUpdateAbsorbBar()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end
    
    local width = db.absorbBarWidth or 50
    local height = db.absorbBarHeight or 6
    local anchor = db.absorbBarAnchor or "BOTTOM"
    local x = db.absorbBarX or 0
    local y = db.absorbBarY or 0
    
    local function UpdateBar(frame)
        if frame and frame.dfAbsorbBar then
            frame.dfAbsorbBar:SetSize(width, height)
            frame.dfAbsorbBar:ClearAllPoints()
            frame.dfAbsorbBar:SetPoint(anchor, frame, anchor, x, y)
        end
    end
    
    IterateFramesInMode(mode, UpdateBar)
end


function DF:LightweightUpdateHealAbsorbBar()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end
    
    local width = db.healAbsorbBarWidth or 50
    local height = db.healAbsorbBarHeight or 6
    local anchor = db.healAbsorbBarAnchor or "BOTTOM"
    local x = db.healAbsorbBarX or 0
    local y = db.healAbsorbBarY or -10
    
    local function UpdateBar(frame)
        if frame and frame.dfHealAbsorbBar then
            frame.dfHealAbsorbBar:SetSize(width, height)
            frame.dfHealAbsorbBar:ClearAllPoints()
            frame.dfHealAbsorbBar:SetPoint(anchor, frame, anchor, x, y)
        end
    end
    
    IterateFramesInMode(mode, UpdateBar)
end


function DF:LightweightUpdateDispelOverlay()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end





    if DF.testMode or DF.raidTestMode then
        if DF.UpdateAllDispelOverlays then DF:UpdateAllDispelOverlays() end
        return
    end





    DF:InvalidateAuraLayout()
end


function DF:LightweightUpdateDefensiveIcons()


    DF:InvalidateAuraLayout()
end


function DF:LightweightUpdateMissingBuff()


    DF:InvalidateAuraLayout()
end



function DF:LightweightUpdateGroupLabels()
    if not DF.raidGroupLabels then return end
    if not DF.raidContainer then return end
    

    DF:UpdateRaidGroupLabels()
end


function DF:LightweightUpdateAuraStackText(auraType)


    DF:InvalidateAuraLayout()
end


function DF:LightweightUpdateAuraDurationText(auraType)


    DF:InvalidateAuraLayout()
end


function DF:SyncLinkedSections()
    if not DF.GUI or not DF.db or not DF.db.linkedSections then return end
    if not next(DF.db.linkedSections) then return end


    local apu = DF.AutoProfilesUI
    if apu and apu:IsEditing() then return end
    local mode = DF.GUI.SelectedMode
    if mode ~= "party" and mode ~= "raid" then return end

    for pageId, prefixes in pairs(DF.SectionRegistry or {}) do
        if DF.db.linkedSections[pageId] then
            DF:CopySectionSettingsRaw(prefixes, mode)
        end
    end
end


function DF:LightweightUpdateAuraBorder(auraType)


    DF:InvalidateAuraLayout()
end


function DF:LightweightUpdateFrameLevel(elementType)
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end




    if (elementType == "defensive" and DF.UseFactoryForDefensive and DF:UseFactoryForDefensive(nil, db))
       or (elementType == "missingBuff" and DF.UseFactoryForMissingBuff and DF:UseFactoryForMissingBuff(nil, db)) then
        DF:InvalidateAuraLayout()
    end




    local SIMPLE_LEVEL_ICONS = {
        resurrection = "resurrectionIcon",
        phased       = "phasedIcon",
        afk          = "afkIcon",
        vehicle      = "vehicleIcon",
        raidRole     = "raidRoleIcon",
        summon       = "summonIcon",
        bgCarrier    = "bgCarrierIcon",
        combat       = "combatIcon",
        ping         = "pingIcon",
    }

    local function UpdateLevel(frame)
        if not frame then return end
        
        local baseLevel = frame.contentOverlay and frame.contentOverlay:GetFrameLevel() or frame:GetFrameLevel()
        local frameBaseLevel = frame:GetFrameLevel()
        
        if elementType == "absorb" and frame.dfAbsorbBar then





            local lvl = DF.ResolveAbsorbBarLevel and DF:ResolveAbsorbBarLevel(frame, db)
            frame.dfAbsorbBar:SetFrameLevel(lvl
                or (frame:GetFrameLevel() + (db.absorbBarFrameLevel or 11)))
        elseif elementType == "role" and frame.roleIcon then
            frame.roleIcon:SetFrameLevel(frameBaseLevel + (db.roleIconFrameLevel or 30))
        elseif elementType == "leader" and frame.leaderIcon then
            frame.leaderIcon:SetFrameLevel(frameBaseLevel + (db.leaderIconFrameLevel or 30))
        elseif elementType == "raidTarget" and frame.raidTargetIcon then
            frame.raidTargetIcon:SetFrameLevel(frameBaseLevel + (db.raidTargetIconFrameLevel or 30))
        elseif elementType == "readyCheck" and frame.readyCheckIcon then
            frame.readyCheckIcon:SetFrameLevel(frameBaseLevel + (db.readyCheckIconFrameLevel or 30))
        else

            local field = SIMPLE_LEVEL_ICONS[elementType]
            local icon = field and frame[field]
            if icon then
                local level = db[field .. "FrameLevel"] or 30
                icon:SetFrameLevel(icon:GetParent():GetParent():GetFrameLevel() + level)
            end
        end
    end
    
    IterateFramesInMode(mode, UpdateLevel)
end







local DEFAULT_CLASS_COLOR = { r = 0.5, g = 0.5, b = 0.5 }

function DF:GetClassColor(class)




    if issecretvalue and issecretvalue(class) then return DEFAULT_CLASS_COLOR end
    if not class then return DEFAULT_CLASS_COLOR end

    if DF.db and DF.db.classColors and DF.db.classColors[class] then
        return DF.db.classColors[class]
    end
    return RAID_CLASS_COLORS[class] or DEFAULT_CLASS_COLOR
end




















function DF:GetUnitRole(unit)
    if not unit or not UnitExists(unit) then return nil end
    local role = UnitGroupRolesAssigned and UnitGroupRolesAssigned(unit)




    if issecretvalue and issecretvalue(role) then role = nil end

    if (not role or role == "NONE") and DF.UnitIsUnit(unit, "player")
       and GetSpecializationRole and not DF.IS_FOREVER then
        local spec = C_SpecializationInfo.GetSpecialization()
        if spec then role = GetSpecializationRole(spec) or role end
    end
    return role
end








function DF:GetFrameBorderColor(frame, db)
    local base = db.frameBorderColor or DEFAULT_CLASS_COLOR
    local br, bg, bb, ba = base.r or 0, base.g or 0, base.b or 0, base.a or 1







    local tint = frame and frame.dfHappinessBorder
    if tint then return tint.r, tint.g, tint.b, ba end






    local source = db.frameBorderColorSource
    if not source then
        if db.frameBorderUseClassColor     then source = "CLASS"
        elseif db.frameBorderUseRoleColor  then source = "ROLE"
        else                                    source = "STATIC" end
    end
    if source == "STATIC" or not frame then
        return br, bg, bb, ba
    end





    local a = ba

    if source == "CLASS" then
        local class
        if frame.dfIsTestFrame then
            local testData = DF:GetTestDataForFrame(frame)
            class = testData and testData.class
        elseif frame.unit and UnitExists(frame.unit) then



            class = select(2, UnitClass(frame.unit))


            if issecretvalue and issecretvalue(class) then class = nil end
        end
        if class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class] then
            local c = DF:GetClassColor(class)
            return c.r, c.g, c.b, a
        end
        return br, bg, bb, a
    elseif source == "ROLE" then
        local rc = DF.db and DF.db.roleColors
        local role
        if frame.dfIsTestFrame then
            local testData = DF:GetTestDataForFrame(frame)
            role = testData and testData.role
        else


            role = DF:GetUnitRole(frame.unit)
        end
        local c = rc and role and role ~= "NONE" and (rc[role] or rc[string.lower(role)])
        if c then
            return c.r or br, c.g or bg, c.b or bb, a
        end
        return br, bg, bb, a
    end

    return br, bg, bb, ba
end







function DF:UpdateFrameBorderUnitColor(frame)
    if not (frame and frame.unit and frame.border and frame.border.SetBorderColor) then return end
    local db = DF:GetFrameDB(frame)
    if not db then return end
    local source = db.frameBorderColorSource
    if source == "STATIC" or (not source and not db.frameBorderUseClassColor
        and not db.frameBorderUseRoleColor) then
        return
    end
    frame.border:SetBorderColor(DF:GetFrameBorderColor(frame, db))
end



function DF:GetPowerColor(powerToken, powerType)

    if powerToken and DF.db and DF.db.powerColors and DF.db.powerColors[powerToken] then
        return DF.db.powerColors[powerToken]
    end

    if powerToken then
        local info = PowerBarColor[powerToken]
        if info then return info end
    end
    if powerType then
        local info = PowerBarColor[powerType]
        if info then return info end
    end
    return DEFAULT_CLASS_COLOR
end


































DF.BAR_POWER_SPECS = {
    [102] = "DRUID", [103] = "DRUID", [104] = "DRUID", [105] = "DRUID",
    [258] = "PRIEST",
    [262] = "SHAMAN",
}
DF.BAR_POWER_FOREVER_KEY = "FOREVER"




function DF:GetBarPowerSpecKey()
    local key = DF._barPowerSpecKey
    if key ~= nil then return key or nil end
    if DF.IS_FOREVER then
        local _, classToken = UnitClass("player")
        key = (classToken == "DRUID") and DF.BAR_POWER_FOREVER_KEY or false
    else
        local index = C_SpecializationInfo and C_SpecializationInfo.GetSpecialization
            and C_SpecializationInfo.GetSpecialization()
        if not index then return nil end
        local specID = C_SpecializationInfo.GetSpecializationInfo(index)
        if not specID then return nil end
        key = DF.BAR_POWER_SPECS[specID] and specID or false
    end
    DF._barPowerSpecKey = key
    return key or nil
end

function DF:InvalidateBarPowerSpec()
    DF._barPowerSpecKey = nil
end






function DF:GetBarPowerType(unit, db)
    if not unit or not db then return nil end
    local bySpec = db.resourceBarPowerBySpec
    if type(bySpec) ~= "table" or next(bySpec) == nil then return nil end
    if not DF.UnitIsUnit(unit, "player") then return nil end
    local key = DF:GetBarPowerSpecKey()
    if key == nil or bySpec[key] ~= "MANA" then return nil end
    local mana = Enum and Enum.PowerType and Enum.PowerType.Mana or 0
    return mana, "MANA"
end

function DF:GetResourceBarColor(unit, db, classOverride, powerTokenOverride)


    if not powerTokenOverride and unit then
        local _, overrideToken = DF:GetBarPowerType(unit, db)
        powerTokenOverride = overrideToken
    end
    local mode = db.resourceBarColorMode
    if not mode then
        mode = db.resourceBarClassColor and "CLASS" or "POWER_TYPE"
    end

    if mode == "CUSTOM" then
        local c = db.resourceBarCustomColor or {r = 0, g = 0.5, b = 1, a = 1}
        return c.r or 0, c.g or 0.5, c.b or 1
    elseif mode == "CLASS" then
        local classToken = classOverride
        if not classToken and unit then
            local _
            _, classToken = UnitClass(unit)



            if issecretvalue and issecretvalue(classToken) then classToken = nil end
        end
        local cc = classToken and DF:GetClassColor(classToken)
        if cc then return cc.r, cc.g, cc.b end

    end


    if powerTokenOverride then
        local info = DF:GetPowerColor(powerTokenOverride)
        if info then return info.r, info.g, info.b end
        return 0, 0, 1
    end
    local pType, pToken, altR, altG, altB = UnitPowerType(unit)
    local info = DF:GetPowerColor(pToken, pType)
    if info then return info.r, info.g, info.b end
    if altR then return altR, altG, altB end
    return 0, 0, 1
end
















function DF:IsManaStripOwner(frame, unit)
    if not frame or not unit then return false end
    local ufUnit = frame.dfUFUnit
    if ufUnit ~= nil then return ufUnit == "player" end
    if unit == "player" then return true end
    return DF.UnitIsUnit(unit, "player") and true or false
end

function DF:ShouldShowManaStrip(frame, db)
    if not frame or not db or not db.resourceBarManaStripEnabled then return false end
    local unit = frame.unit
    if not DF:IsManaStripOwner(frame, unit) then return false end

    if DF:GetBarPowerType(unit, db) ~= nil then return false end

    local mana = Enum and Enum.PowerType and Enum.PowerType.Mana or 0
    local maxMana = UnitPowerMax("player", mana)
    local hasPool
    if issecretvalue and issecretvalue(maxMana) then
        hasPool = DF._manaStripHasPool
    else
        hasPool = (tonumber(maxMana) or 0) > 0
        DF._manaStripHasPool = hasPool
    end
    if not hasPool then return false end


    if unit ~= "player" and frame.dfUFUnit == "player" then return true end

    local pType = UnitPowerType(unit)
    if pType == nil or (issecretvalue and issecretvalue(pType)) then return false end
    return pType ~= mana
end





function DF:MigrateResourceBarColorMode(modeDb)
    if not modeDb then return end
    if modeDb.resourceBarColorMode == nil and modeDb.resourceBarClassColor ~= nil then
        modeDb.resourceBarColorMode = modeDb.resourceBarClassColor and "CLASS" or "POWER_TYPE"
    end
end






function DF:MigratePinnedLayoutOverrides()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    local stripped = 0
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        local autoDb = profile.raidAutoProfiles
        if type(autoDb) == "table" then
            for _, ct in pairs(autoDb) do
                if type(ct) == "table" and type(ct.profiles) == "table" then
                    for _, layout in ipairs(ct.profiles) do
                        local ov = layout.overrides
                        if type(ov) == "table" then
                            for key in pairs(ov) do
                                local _, setting = key:match("^pinned%.(%d+)%.(.+)$")
                                if setting and setting ~= "enabled" then
                                    ov[key] = nil
                                    stripped = stripped + 1
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    if stripped > 0 then
        DF:Debug("LAYOUT", "MigratePinnedLayoutOverrides: stripped %d stale pinned override(s)", stripped)
    end
end















function DF:MigratePinnedMatchMode()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        for _, mode in ipairs({ "party", "raid" }) do
            local modeDb = profile[mode]
            local pf = modeDb and modeDb.pinnedFrames
            if pf and type(pf.sets) == "table" then
                for _, set in pairs(pf.sets) do
                    if type(set) == "table" then
                        if set.matchMode ~= "party" and set.matchMode ~= "raid" then
                            set.matchMode = mode
                        end





                        if not set._matchOverridesV1 then
                            if set.useCustomSize ~= nil then
                                if set.useCustomSize ~= true then
                                    set.customWidth = nil
                                    set.customHeight = nil
                                end
                                set.useCustomSize = nil
                            end



                            if set.scale == 1.0 then set.scale = nil end




                            if set.horizontalSpacing == 2 then set.horizontalSpacing = nil end
                            if set.verticalSpacing == 2 then set.verticalSpacing = nil end
                            set._matchOverridesV1 = true
                        end



                        if set.growDirection == nil then set.growDirection = "HORIZONTAL" end
                    end
                end
            end
        end
    end
end













function DF:SetTestModeStateDrivers()


    local partyCondition = "[combat,group:raid] hide; [combat] show; hide"
    local raidCondition = "[combat,group:raid] show; hide"
    

    if DF.partyContainer then
        RegisterStateDriver(DF.partyContainer, "visibility", partyCondition)
    end
    if DF.partyHeader then
        RegisterStateDriver(DF.partyHeader, "visibility", partyCondition)
    end
    



    local raidDb = DF:GetRaidDB()
    local useFlatMode = raidDb and not raidDb.raidUseGroups
    
    if DF.raidContainer then
        RegisterStateDriver(DF.raidContainer, "visibility", raidCondition)
    end
    if useFlatMode then

        if DF.FlatRaidFrames then
            if DF.FlatRaidFrames.header then
                RegisterStateDriver(DF.FlatRaidFrames.header, "visibility", raidCondition)
            end
            if DF.FlatRaidFrames.innerContainer then
                RegisterStateDriver(DF.FlatRaidFrames.innerContainer, "visibility", raidCondition)
            end
        end
    else

        if DF.raidSeparatedHeaders then
            for i = 1, 8 do
                if DF.raidSeparatedHeaders[i] then
                    RegisterStateDriver(DF.raidSeparatedHeaders[i], "visibility", raidCondition)
                end
            end
        end
    end
    
    DF.testModeStateDriversActive = true
end





function DF:SetGroupTransitionStateDrivers()



    if DF.IsInArena and DF:IsInArena() then

        if DF.testModeStateDriversActive then
            DF:ClearTestModeStateDrivers()
        end
        return
    end
    
    local partyCondition = "[group:raid] hide; show"
    local raidCondition = "[group:raid] show; hide"
    

    if DF.partyContainer then
        RegisterStateDriver(DF.partyContainer, "visibility", partyCondition)
    end
    if DF.partyHeader then
        RegisterStateDriver(DF.partyHeader, "visibility", partyCondition)
    end
    



    local raidDb = DF:GetRaidDB()
    local useFlatMode = raidDb and not raidDb.raidUseGroups
    
    if DF.raidContainer then
        RegisterStateDriver(DF.raidContainer, "visibility", raidCondition)
    end
    if useFlatMode then

        if DF.FlatRaidFrames then
            if DF.FlatRaidFrames.header then
                RegisterStateDriver(DF.FlatRaidFrames.header, "visibility", raidCondition)
            end
            if DF.FlatRaidFrames.innerContainer then
                RegisterStateDriver(DF.FlatRaidFrames.innerContainer, "visibility", raidCondition)
            end
        end
    else

        if DF.raidSeparatedHeaders then
            for i = 1, 8 do
                if DF.raidSeparatedHeaders[i] then
                    RegisterStateDriver(DF.raidSeparatedHeaders[i], "visibility", raidCondition)
                end
            end
        end
    end
    
    DF.testModeStateDriversActive = true
end




function DF:ClearTestModeStateDrivers()
    if not DF.testModeStateDriversActive then return end
    

    if DF.partyContainer then
        UnregisterStateDriver(DF.partyContainer, "visibility")
    end
    if DF.partyHeader then
        UnregisterStateDriver(DF.partyHeader, "visibility")
    end
    

    if DF.raidContainer then
        UnregisterStateDriver(DF.raidContainer, "visibility")
    end
    if DF.raidSeparatedHeaders then
        for i = 1, 8 do
            if DF.raidSeparatedHeaders[i] then
                UnregisterStateDriver(DF.raidSeparatedHeaders[i], "visibility")
            end
        end
    end
    if DF.FlatRaidFrames then
        if DF.FlatRaidFrames.header then
            UnregisterStateDriver(DF.FlatRaidFrames.header, "visibility")
        end
        if DF.FlatRaidFrames.innerContainer then
            UnregisterStateDriver(DF.FlatRaidFrames.innerContainer, "visibility")
        end
    end
    
    DF.testModeStateDriversActive = false
end


function DF:LightweightUpdateHealthColor()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end
    

    local inTestMode = (mode == "raid" and DF.raidTestMode) or (mode == "party" and DF.testMode)
    

    if db.healthColorMode == "PERCENT" then
        DF:UpdateColorCurve()
    end
    
    local function UpdateFrame(frame, index)
        if not frame or not frame.healthBar then return end


        if frame.dfAD and frame.dfAD.healthbar and frame.dfAD.healthbarMode == "replace" then return end

        if db.healthColorMode == "CUSTOM" and db.healthColor then
            local c = db.healthColor
            frame.healthBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
        elseif db.healthColorMode == "PERCENT" and inTestMode then

            local isRaid = frame.isRaidFrame
            local testData = DF:GetTestUnitData(index, isRaid)
            if testData then
                local health = testData.healthPercent or testData.health or 0.75
                local color = DF:GetHealthGradientColor(health, db, testData.class)
                if color then
                    frame.healthBar:SetStatusBarColor(color.r, color.g, color.b)
                end
            end
        elseif db.healthColorMode == "CLASS" and inTestMode then

            local isRaid = frame.isRaidFrame
            local testData = DF:GetTestUnitData(index, isRaid)
            if testData and testData.class then
                local classColor = DF:GetClassColor(testData.class)
                if classColor then
                    frame.healthBar:SetStatusBarColor(classColor.r, classColor.g, classColor.b)
                end
            end
        end
    end
    
    IterateFramesInMode(mode, function(frame) UpdateFrame(frame, 0) end)
    



    if not inTestMode and not DF.sliderDragging and (db.healthColorMode == "PERCENT" or db.healthColorMode == "CLASS") then
        DF:ThrottledUpdateAll()
    end
end

function DF:LightweightUpdateBackgroundColor()

    DF.isAdjustingBackgroundColor = true
    

    if DF.bgColorAdjustTimer then
        DF.bgColorAdjustTimer:Cancel()
    end
    DF.bgColorAdjustTimer = C_Timer.NewTimer(0.3, function()
        DF.isAdjustingBackgroundColor = false
    end)
    
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end
    
    local bgTexture = db.backgroundTexture or "Solid"
    local bgMode = db.backgroundColorMode or "CUSTOM"
    
    local function UpdateFrame(frame, testClass)
        if not frame or not frame.background then return end
        











        local cr, cg, cb = 0, 0, 0
        if bgMode == "CLASS" then
            local cc
            if testClass then

                cc = DF:GetClassColor(testClass)
            elseif frame.unit and UnitExists(frame.unit) then

                local _, class = UnitClass(frame.unit)
                cc = class and DF:GetClassColor(class)
            end
            if cc then cr, cg, cb = cc.r, cc.g, cc.b end
        end
        
        if bgTexture == "Solid" or bgTexture == "" then

            frame.dfCurrentBgTexture = "Solid"
            if bgMode == "CUSTOM" and db.backgroundColor then
                local c = db.backgroundColor
                frame.background:SetColorTexture(c.r, c.g, c.b, c.a or 0.8)
            elseif bgMode == "CLASS" then
                local bgAlpha = db.backgroundClassAlpha or 0.3
                frame.background:SetColorTexture(cr, cg, cb, bgAlpha)
            else

                local c = db.backgroundColor or {r = 0.1, g = 0.1, b = 0.1, a = 0.8}
                frame.background:SetColorTexture(c.r, c.g, c.b, c.a or 0.8)
            end
        else


            frame.background:SetTexture(bgTexture)
            DF:ApplyTextureTiling(frame.background, bgTexture)
            frame.dfCurrentBgTexture = bgTexture
            

            frame.background:SetAlpha(1.0)
            
            if bgMode == "CUSTOM" and db.backgroundColor then
                local c = db.backgroundColor
                frame.background:SetVertexColor(c.r, c.g, c.b, c.a or 0.8)
            elseif bgMode == "CLASS" then
                local bgAlpha = db.backgroundClassAlpha or 0.3
                frame.background:SetVertexColor(cr, cg, cb, bgAlpha)
            else

                local c = db.backgroundColor or {r = 0.1, g = 0.1, b = 0.1, a = 0.8}
                frame.background:SetVertexColor(c.r, c.g, c.b, c.a or 0.8)
            end
        end
    end
    
    IterateFramesInMode(mode, function(frame) UpdateFrame(frame, nil) end)
end

function DF:LightweightUpdateBorderColor()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end

    local function UpdateFrame(frame)
        if not frame or not frame.border then return end





        if frame.border.SetBorderColor then
            frame.border:SetBorderColor(DF:GetFrameBorderColor(frame, db))
        end
    end

    IterateFramesInMode(mode, UpdateFrame)
end


function DF:LightweightUpdateAbsorbBarColor()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end
    
    local function UpdateFrame(frame)
        if not frame then return end
        

        if frame.dfAbsorbBar and db.absorbBarColor then
            local c = db.absorbBarColor
            frame.dfAbsorbBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)

            if frame.dfAbsorbBreakout then
                frame.dfAbsorbBreakout:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
            end
        end
        if frame.dfAbsorbBar and frame.dfAbsorbBar.bg and db.absorbBarBackgroundColor then
            local c = db.absorbBarBackgroundColor
            frame.dfAbsorbBar.bg:SetColorTexture(c.r, c.g, c.b, c.a or 1)
        end
        

        if frame.absorbOverflowBar and db.absorbBarColor then
            local c = db.absorbBarColor
            frame.absorbOverflowBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
        end
    end
    
    IterateFramesInMode(mode, UpdateFrame)
end

function DF:LightweightUpdateReducedMaxHealthColor()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db or not db.reducedMaxHealthColor then return end
    local c = db.reducedMaxHealthColor

    local function UpdateFrame(frame)
        if frame and frame.dfReducedMaxHealthBar then
            frame.dfReducedMaxHealthBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
        end
    end

    IterateFramesInMode(mode, UpdateFrame)
end

function DF:LightweightUpdateHealAbsorbBarColor()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end
    
    local function UpdateFrame(frame)
        if not frame or not frame.dfHealAbsorbBar then return end
        if db.healAbsorbBarColor then
            local c = db.healAbsorbBarColor
            frame.dfHealAbsorbBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
        end
        if frame.dfHealAbsorbBar.bg and db.healAbsorbBarBackgroundColor then
            local c = db.healAbsorbBarBackgroundColor
            frame.dfHealAbsorbBar.bg:SetColorTexture(c.r, c.g, c.b, c.a or 1)
        end
    end
    
    IterateFramesInMode(mode, UpdateFrame)
end

function DF:LightweightUpdateSelectionHighlightColor()

    DF:LightweightUpdateHighlight("selection")
end


function DF:LightweightUpdateMissingBuffBorderColor()

    DF:InvalidateAuraLayout()
end


function DF:LightweightUpdateDefensiveIconColors()

    DF:InvalidateAuraLayout()

    if (DF.testMode or DF.raidTestMode) and DF.UpdateAllTestDefensiveBar then
        DF:UpdateAllTestDefensiveBar()
    end
end


function DF:LightweightUpdateGroupLabelColor()
    if not DF.raidGroupLabels then return end
    
    local db = DF:GetRaidDB()
    local color = db.groupLabelColor or {r = 1, g = 1, b = 1, a = 1}
    
    for _, label in pairs(DF.raidGroupLabels) do
        if label then
            label:SetTextColor(color.r, color.g, color.b, color.a or 1)
        end
    end
end


function DF:LightweightUpdateResourceBarBackgroundColor()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end
    
    local bgColor = db.resourceBarBackgroundColor or {r = 0.1, g = 0.1, b = 0.1, a = 0.8}
    
    local function UpdateFrame(frame)
        if not frame or not frame.dfPowerBar or not frame.dfPowerBar.bg then return end
        frame.dfPowerBar.bg:SetColorTexture(bgColor.r, bgColor.g, bgColor.b, bgColor.a or 0.8)
    end
    
    IterateFramesInMode(mode, UpdateFrame)
end


function DF:LightweightUpdateResourceBarBorder()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end

    local function UpdateFrame(frame)
        if not frame or not frame.dfPowerBar or not frame.dfPowerBar.border then return end



        DF.Border:Apply(frame.dfPowerBar.border,
            DF.Border:BuildSpec(db, "resourceBar", {
                unit  = frame.unit,
                frame = frame,
            }))
    end

    IterateFramesInMode(mode, UpdateFrame)
end


function DF:LightweightUpdateResourceBarBorderColor()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end

    local function UpdateFrame(frame)
        if not frame or not frame.dfPowerBar or not frame.dfPowerBar.border then return end
        DF.Border:Apply(frame.dfPowerBar.border,
            DF.Border:BuildSpec(db, "resourceBar", {
                unit  = frame.unit,
                frame = frame,
            }))
    end

    IterateFramesInMode(mode, UpdateFrame)
end


function DF:LightweightUpdateResourceBarFrameLevel()
    local mode = DF.GUI and DF.GUI.SelectedMode or "party"
    local db = DF.db[mode]
    if not db then return end

    local function UpdateFrame(frame)
        if not frame or not frame.dfPowerBar then return end
        local bar = frame.dfPowerBar
        local baseLevel = frame:GetFrameLevel()
        bar:SetFrameLevel(baseLevel + DF:ResolveResourceBarLevelOffset(frame, db))

        if bar.border then
            bar.border:SetFrameLevel(bar:GetFrameLevel() + 1)
        end
    end
    
    IterateFramesInMode(mode, UpdateFrame)
end









function DF:UTF8Len(str)
    if not str then return 0 end
    

    if issecretvalue and issecretvalue(str) then return 0 end
    
    local len = 0
    local i = 1
    local strLen = #str
    while i <= strLen do
        local byte = string.byte(str, i)
        if not byte then break end
        if byte < 128 then

            i = i + 1
        elseif byte < 224 then

            i = i + 2
        elseif byte < 240 then

            i = i + 3
        else

            i = i + 4
        end
        len = len + 1
    end
    return len
end


function DF:UTF8Sub(str, startChar, endChar)
    if not str then return "" end
    

    if issecretvalue and issecretvalue(str) then return "" end
    
    local strLen = #str
    local charCount = 0
    local startByte = 1
    local endByte = strLen
    
    local i = 1
    while i <= strLen do
        charCount = charCount + 1
        

        if charCount == startChar then
            startByte = i
        end
        

        local byte = string.byte(str, i)
        local charBytes
        if byte < 128 then
            charBytes = 1
        elseif byte < 224 then
            charBytes = 2
        elseif byte < 240 then
            charBytes = 3
        else
            charBytes = 4
        end
        

        if charCount == endChar then
            endByte = i + charBytes - 1
            break
        end
        
        i = i + charBytes
    end
    
    return string.sub(str, startByte, endByte)
end











function DF:DebugAuraFilters(unit)
    if not UnitExists(unit) then
        DF:Err("Unit '" .. unit .. "' does not exist.")
        return
    end
    
    local filters = {
        "HELPFUL",
        "HELPFUL|PLAYER",
        "HELPFUL|RAID",
        "HELPFUL|PLAYER|RAID",
        "HELPFUL|CANCELABLE",
    }
    
    local o = DF:Out("Aura Data", "unit " .. unit)
    
    for _, filter in ipairs(filters) do
        local count = 0
        local found = {}
        for i = 1, 40 do
            local auraData = nil
            if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
                auraData = C_UnitAuras.GetAuraDataByIndex(unit, i, filter)
            end
            if not auraData then break end
            
            local name = "?"
            local spellId = "?"
            pcall(function() name = auraData.name or "?" end)
            pcall(function() spellId = auraData.spellId or "?" end)
            
            found[#found + 1] = { i, tostring(name) .. " (ID: " .. tostring(spellId) .. ")" }
            count = count + 1
        end
        o:Section(filter, count)
        for _, row in ipairs(found) do
            o:Item(row[1], row[2])
        end
        if count == 0 then


            o:Line("none", "neutral")
        end
    end
    




    o:Section("Blizzard filter functions")
    local hasSDB = AuraUtil and AuraUtil.ShouldDisplayBuff ~= nil
    local hasFEA = AuraUtil and AuraUtil.ForEachAura ~= nil
    o:Field("AuraUtil.ShouldDisplayBuff", hasSDB and "present" or "absent", hasSDB and "good" or "warn")
    o:Field("AuraUtil.ForEachAura", hasFEA and "present" or "absent", hasFEA and "good" or "warn")





    o:Section("Edit Mode isolation")
    local ac = DF.AuraContainer
    local deafOK = ac and ac._providerDeafOK
    if not ac or deafOK == nil then
        o:Field("strategy", "not probed yet (no container built)", "neutral")
    elseif deafOK then
        o:Field("strategy", "deafened container — rows keep live auras", "good")
    else
        o:Field("strategy", "rebirth fallback — rebuild on switch (OOC), hide in combat", "warn")
    end
    if ac and ac._providerDeafWhy then
        o:Field("unregister probe", tostring(ac._providerDeafWhy), deafOK and "good" or "neutral")
    end





    local srcOK = ac and ac._editSourceOK
    if ac and ac._editSourceWhy then
        o:Field("per-container sample source", tostring(ac._editSourceWhy),
            srcOK and "good" or "neutral")
    elseif ac then
        o:Field("per-container sample source", "not probed yet (needs a build during test mode)", "neutral")
    end




    if ac and ac._inlineDispatch then
        o:Field("inline reset dispatch", ac._inlineDispatch,
                ac._inlineDispatch == "QUEUED" and "good" or "warn")
    elseif ac then
        o:Field("inline reset dispatch", "not observed yet (open Edit Mode once)", "neutral")
    end

    o:Section("ShouldDisplayBuff per aura")
    if AuraUtil and AuraUtil.ForEachAura then
        local rows = {}





        AuraUtil.ForEachAura(unit, "HELPFUL", nil, function(auraData)
            local name, spellId, verdict = "?", "?", "N/A"
            pcall(function() name = auraData.name or "?" end)
            pcall(function() spellId = auraData.spellId or "?" end)


            if AuraUtil.ShouldDisplayBuff then
                local ok, result = pcall(function()
                    return AuraUtil.ShouldDisplayBuff(auraData.sourceUnit, auraData.spellId, auraData.canApplyAura)
                end)
                verdict = ok and tostring(result) or ("ERROR: " .. tostring(result))
            end

            table.insert(rows, { name = name, spellId = spellId, verdict = verdict })
            return false
        end, true)

        if #rows == 0 then
            o:Line("none", "neutral")
        end
        for _, r in ipairs(rows) do


            o:Item(tostring(r.name) .. " (ID: " .. tostring(r.spellId) .. ")", r.verdict,
                r.verdict:match("^ERROR") and "bad" or nil)
        end
    else
        o:Line("AuraUtil.ForEachAura not available", "bad")
    end

    o:Siblings("auradata")
end





function DF:GetDB(mode)
    if not DF.db then
        return mode == "raid" and DF.RaidDefaults or DF.PartyDefaults
    end
    return DF.db[mode or "party"]
end

function DF:GetRaidDB()
    return DF:GetDB("raid")
end


















DF.forceArenaMode = false



function DF:GetContentType()

    if DF.forceArenaMode then
        return "arena"
    end







    if not DF._contentTypeHintCaptured and DandersFramesCharDB then
        DF._contentTypeHintCaptured = true
        DF._contentTypeHintAtLoad = DandersFramesCharDB.lastContentType
    end

    local inInstance, instanceType = IsInInstance()







    if instanceType == "arena" and (GetNumGroupMembers() or 0) > 5 then
        DF.useContentTypeFallback = nil
        if DandersFramesCharDB then DandersFramesCharDB.lastContentType = "battleground" end
        return "battleground"
    end
    if instanceType == "arena" then
        DF.useContentTypeFallback = nil
        if DandersFramesCharDB then DandersFramesCharDB.lastContentType = "arena" end
        return "arena"
    end
    

    if instanceType == "pvp" then
        DF.useContentTypeFallback = nil
        if DandersFramesCharDB then DandersFramesCharDB.lastContentType = "battleground" end
        return "battleground"
    end
    

    if not IsInRaid() then



        if DF.useContentTypeFallback and not inInstance
           and (instanceType == "none" or instanceType == nil)
           and DF._contentTypeHintAtLoad == "arena" then
            return "arena"
        end
        
        DF.useContentTypeFallback = nil
        if DandersFramesCharDB then DandersFramesCharDB.lastContentType = nil end
        return nil
    end
    

    if instanceType == "raid" then
        local difficultyID = select(3, GetInstanceInfo())
        if difficultyID == 16 then
            DF.useContentTypeFallback = nil
            if DandersFramesCharDB then DandersFramesCharDB.lastContentType = "mythic" end
            return "mythic"
        end
        DF.useContentTypeFallback = nil
        if DandersFramesCharDB then DandersFramesCharDB.lastContentType = "instanced" end
        return "instanced"
    end
    

    if IsInRaid() then





        if DF.useContentTypeFallback and not inInstance
           and (instanceType == "none" or instanceType == nil)
           and DF._contentTypeHintAtLoad == "arena" then
            return "arena"
        end

        DF.useContentTypeFallback = nil
        if DandersFramesCharDB then DandersFramesCharDB.lastContentType = "openWorld" end
        return "openWorld"
    end
    
    DF.useContentTypeFallback = nil
    if DandersFramesCharDB then DandersFramesCharDB.lastContentType = nil end
    return nil
end


function DF:IsInArena()
    local contentType = DF:GetContentType()
    return contentType == "arena"
end


function DF:IsInBattleground()
    local contentType = DF:GetContentType()
    return contentType == "battleground"
end










DF:RegisterDebugSlash("DFARENA", "Toggle arena test mode (raid group)", false, "/dfarena")
SlashCmdList["DFARENA"] = function(msg)
    if InCombatLockdown() then
        DF:Say(L["Cannot toggle arena mode during combat"])
        return
    end
    
    DF.forceArenaMode = not DF.forceArenaMode
    
    if DF.forceArenaMode then
        local o = DF:Out("Arena", "test mode enabled")
        o:Line(L["Join a raid group (2-5 players works best)"], "NEUTRAL")
        o:Line(L["Arena header will show using raid1-5 unit IDs"], "NEUTRAL")
        o:Line(L["Uses party frame settings/position"], "NEUTRAL")


        o:Line(format(L["Run %s again to turn this off."], "/df debug arena"), "NEUTRAL")
    else
        DF:Say(format(L["Arena mode %sDISABLED%s"], "|cffff0000", "|r"))
    end
    

    if DF.ApplyHeaderSettings then
        DF:ApplyHeaderSettings()
    end
    

    if DF.UpdateHeaderVisibility then
        DF:UpdateHeaderVisibility()
    end
    

    if DF.ProcessRosterUpdate then
        DF:ProcessRosterUpdate()
    end
    

    if DF.RefreshLiveFrames then
        C_Timer.After(0.1, function()
            DF:RefreshLiveFrames()
        end)
    end
end


function DF:GetCurrentMode()
    if IsInRaid() then
        return "raid"
    end
    return "party"
end














local function DeepEquals(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do
        if not DeepEquals(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end







function DF:WrapDB()

    self._realProfile = self.db
    self._realRaidDB  = self._realProfile.raid


    local raidProxy = setmetatable({}, {
        __realTable = self._realRaidDB,
        __index = function(_, key)
            local overrides = DF.raidOverrides
            if overrides and overrides[key] ~= nil then
                return overrides[key]
            end
            return DF._realRaidDB[key]
        end,
        __newindex = function(_, key, value)



            local overrides = DF.raidOverrides
            if overrides and overrides[key] ~= nil then
                local apu = DF.AutoProfilesUI
                if apu and apu.activeRuntimeProfile and not apu:IsEditing() then
                    if DeepEquals(value, overrides[key]) then
                        return
                    end
                end
            end
            DF._realRaidDB[key] = value
        end,
    })
    self._raidProxy = raidProxy


    self.db = setmetatable({}, {
        __isDBProxy = true,
        __index = function(_, key)
            if key == "raid" then
                return raidProxy
            end
            return DF._realProfile[key]
        end,
        __newindex = function(_, key, value)
            if key == "raid" then

                DF._realProfile.raid = value
                DF._realRaidDB = value

                local mt = getmetatable(raidProxy)
                mt.__realTable = value
            else
                DF._realProfile[key] = value
            end
        end,
    })
end













do
    local MIN_INTERFACE = 120100
    local clientToc = select(4, GetBuildInfo())


    if type(clientToc) == "number" and clientToc < MIN_INTERFACE and not DF.IS_FOREVER then
        local guardFrame = CreateFrame("Frame")
        guardFrame:RegisterEvent("PLAYER_LOGIN")
        guardFrame:SetScript("OnEvent", function(self)
            self:UnregisterAllEvents()
            local L = DF.L
            if DF.ShowPopupAlert then
                DF:ShowPopupAlert({
                    title = L["Unsupported Game Version"],
                    message = L["DandersFrames doesn't support this version of the game.\n\nThis build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago."],
                    icon = "Interface\\Icons\\INV_Misc_QuestionMark",
                    buttons = {
                        { label = L["OK"], onClick = nil },
                    },
                })
            end
        end)
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
eventFrame:RegisterEvent("PLAYER_ROLES_ASSIGNED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")










eventFrame:RegisterEvent("PLAYER_DEAD")
eventFrame:RegisterEvent("PLAYER_ALIVE")
eventFrame:RegisterEvent("PLAYER_UNGHOST")
eventFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
eventFrame:RegisterEvent("PLAYER_TALENT_UPDATE")
eventFrame:RegisterEvent("UNIT_PET")






eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_UPDATE_RESTING")








function DF:MigrateFrameBorderKeys(modeDb)
    if not modeDb then return end
    local function adopt(newKey, oldKey)
        if modeDb[newKey] == nil and modeDb[oldKey] ~= nil then
            modeDb[newKey] = modeDb[oldKey]
        end
    end
    adopt("frameShowBorder",         "showFrameBorder")
    adopt("frameBorderSize",         "borderSize")
    adopt("frameBorderColor",        "borderColor")
    adopt("frameBorderStyle",        "borderStyle")
    adopt("frameBorderTexture",      "borderTexture")
    adopt("frameBorderUseClassColor","borderClassColor")





    if modeDb.frameBorderColorSource == nil then
        if modeDb.frameBorderUseClassColor     then modeDb.frameBorderColorSource = "CLASS"
        elseif modeDb.frameBorderUseRoleColor  then modeDb.frameBorderColorSource = "ROLE"
        end
    end






    local function adoptGradientStyle(prefix)
        local styleKey   = prefix .. "BorderStyle"
        local enabledKey = prefix .. "BorderGradientEnabled"
        if modeDb[enabledKey] == true and modeDb[styleKey] ~= "TEXTURE"
                and modeDb[styleKey] ~= "GRADIENT" then
            modeDb[styleKey] = "GRADIENT"
        end
    end
    adoptGradientStyle("frame")
    adoptGradientStyle("defensiveIcon")
end











function DF:MigrateColorPickerToGlobal()
    if not DF.db then return end
    local g = DF:GetGlobalDB()
    if g._colorPickerGlobalMigrated then return end
    g._colorPickerGlobalMigrated = true

    local party, raid = DF.db.party, DF.db.raid
    if type(party) == "table" and party.colorPickerOverride ~= nil then
        g.colorPickerOverride = party.colorPickerOverride and true or false
    end
    local partyGlobal = type(party) == "table" and party.colorPickerGlobalOverride
    local raidGlobal  = type(raid)  == "table" and raid.colorPickerGlobalOverride
    if partyGlobal ~= nil or raidGlobal ~= nil then
        g.colorPickerGlobalOverride = (partyGlobal or raidGlobal) and true or false
    end
end






























local TEXTURE_REPAIR_KEYS = {
    "healthTexture", "backgroundTexture", "missingHealthTexture", "reducedMaxHealthTexture",
    "absorbBarTexture", "healAbsorbBarTexture", "healPredictionTexture",
    "petTexture", "resourceBarTexture", "targetedListTexture",
    "buffDurationBarTexture", "debuffDurationBarTexture", "defensiveDurationBarTexture",
    "buffPandemicBorderTexture",
}


local TEXTURE_KEY_LABELS = {
    healthTexture = "Health Bar", backgroundTexture = "Background",
    missingHealthTexture = "Missing Health", reducedMaxHealthTexture = "Reduced Max Health",
    absorbBarTexture = "Absorb Shield", healAbsorbBarTexture = "Heal Absorb",
    healPredictionTexture = "Heal Prediction", petTexture = "Pet Health",
    resourceBarTexture = "Resource Bar", targetedListTexture = "Targeted List",
    buffDurationBarTexture = "Buff Duration Bar", debuffDurationBarTexture = "Debuff Duration Bar",
    defensiveDurationBarTexture = "Defensive Duration Bar",
    buffPandemicBorderTexture = "Buff Pandemic Border",
}


for _, prefix in ipairs(DF.TEXTURE_LAYER_BARS or {}) do
    local label = TEXTURE_KEY_LABELS[prefix .. "Texture"] or prefix
    for _, n in ipairs(DF.TEXTURE_LAYER_EXTRA or {}) do
        local key = prefix .. "Layer" .. n .. "Texture"
        TEXTURE_REPAIR_KEYS[#TEXTURE_REPAIR_KEYS + 1] = key
        TEXTURE_KEY_LABELS[key] = label .. " Layer " .. n
    end
end















function DF:MigrateStaleTexturePaths()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end



    local manifest = DF.SHIPPED_MEDIA
    if not manifest or not next(manifest) then return end










    local diskCheckUsable = DF.IsTexturePresent("Interface\\Buttons\\WHITE8x8") ~= false







    local function pickFallback(defaults, key, deadValue)
        local candidates = { defaults and defaults[key], DF.STOCK_BAR_TEXTURE, "Interface\\Buttons\\WHITE8x8" }
        for _, c in ipairs(candidates) do
            if type(c) == "string" and c ~= deadValue and DF.IsTexturePresent(c) ~= false then
                return c
            end
        end
    end

    local repaired = {}
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" then
            for _, mode in ipairs({ "party", "raid" }) do
                local modeDb = profile[mode]
                local defaults = (mode == "party") and DF.PartyDefaults or DF.RaidDefaults
                if type(modeDb) == "table" then
                    for _, key in ipairs(TEXTURE_REPAIR_KEYS) do
                        local v = modeDb[key]



                        local mediaKey = type(v) == "string" and ourMediaKey(v) or nil



                        local why
                        if mediaKey then
                            if not manifest[mediaKey] then
                                why = "retired"
                            elseif diskCheckUsable and DF.IsTexturePresent(v) == false then
                                why = "absent"
                            end
                        end
                        if why then
                            local fallback = pickFallback(defaults, key, v)
                            if fallback then
                                modeDb[key] = fallback
                                local label = TEXTURE_KEY_LABELS[key] or key
                                local file = v:match("([^\\]+)$") or v
                                repaired[why .. "|" .. label .. "|" .. file] = true





                                _df_warnedMissingTexture[v] = true
                            end
                        end
                    end
                end
            end
        end
    end



    local list = {}
    for k in pairs(repaired) do list[#list + 1] = k end
    if #list == 0 then return end
    table.sort(list)
    local anyAbsent = false
    print(("|cff66ccffDandersFrames|r: %d texture setting%s pointed at a file that couldn't be found and %s been reset to the default:")
        :format(#list, #list == 1 and "" or "s", #list == 1 and "has" or "have"))
    for _, k in ipairs(list) do
        local why, label, file = k:match("^(.-)|(.-)|(.*)$")
        if why == "absent" then anyAbsent = true end
        print(("  |cffffd200%s|r  (was %s)%s"):format(label, file,
            why == "absent" and " |cffff7f3f*|r" or ""))
    end


    if anyAbsent then
        print("  |cffff7f3f*|r This file ships with DandersFrames but is missing from disk — your install may be incomplete. Reinstalling should restore it.")
    end
end










function DF:MigrateRoleBorderColors(profile)
    profile = profile or DF.db
    if not profile then return end
    if not profile.roleColors then profile.roleColors = {} end
    local rc = profile.roleColors

    local DEFAULTS = {
        TANK    = {r = 0.20, g = 0.55, b = 0.95, a = 1},
        HEALER  = {r = 0.20, g = 0.80, b = 0.30, a = 1},
        DAMAGER = {r = 0.85, g = 0.20, b = 0.20, a = 1},
    }













    local sources = { profile.party, profile.raid }
    local function adopt(role, modeKey)
        if rc[role] then return end
        for _, m in ipairs(sources) do
            if m and m[modeKey] then rc[role] = m[modeKey]; return end
        end
        rc[role] = DEFAULTS[role]
    end
    adopt("TANK",    "roleBorderColorTank")
    adopt("HEALER",  "roleBorderColorHealer")
    adopt("DAMAGER", "roleBorderColorDamager")
end





function DF:MigrateResourceBarBorderKeys(modeDb)
    if not modeDb then return end
    if modeDb.resourceBarShowBorder == nil and modeDb.resourceBarBorderEnabled ~= nil then
        modeDb.resourceBarShowBorder = modeDb.resourceBarBorderEnabled
    end
end





function DF:MigrateAuraBorderKeys(modeDb)
    if not modeDb then return end
    for _, p in ipairs({ "buff", "debuff" }) do
        if modeDb[p .. "ShowBorder"] == nil and modeDb[p .. "BorderEnabled"] ~= nil then
            modeDb[p .. "ShowBorder"] = modeDb[p .. "BorderEnabled"]
        end
        if modeDb[p .. "BorderSize"] == nil and modeDb[p .. "BorderThickness"] ~= nil then
            modeDb[p .. "BorderSize"] = modeDb[p .. "BorderThickness"]
        end
    end
end


























local AD_BORDER_SIZE_MAX = 5

local function FoldIndicatorBorderInset(ind, seen)
    if type(ind) ~= "table" then return end
    if seen[ind] then return end
    seen[ind] = true
    local t = ind.type
    if t ~= "icon" and t ~= "square" then return end
    local inset = ind.BorderInset or ind.borderInset
    if not inset or inset == 0 then


        ind.borderInset = nil
        return
    end
    local function foldSize(v)
        local folded = (v or 1) + inset
        if folded < 0 then folded = 0 end
        if folded > AD_BORDER_SIZE_MAX then folded = AD_BORDER_SIZE_MAX end
        return folded
    end
    ind.BorderSize = foldSize(ind.BorderSize or ind.borderThickness)
    if ind.ExpiringBorderSize then
        ind.ExpiringBorderSize = foldSize(ind.ExpiringBorderSize)
    end
    ind.BorderInset = 0


    ind.borderThickness = nil
    ind.borderInset = nil
end

local function FoldAuraDesignerConfig(cfg, seen)
    if type(cfg) ~= "table" or type(cfg.auras) ~= "table" then return end
    for _, entry in pairs(cfg.auras) do
        if type(entry) == "table" then
            if entry.indicators then

                for _, ind in ipairs(entry.indicators) do
                    FoldIndicatorBorderInset(ind, seen)
                end
            else

                for _, auraCfg in pairs(entry) do
                    if type(auraCfg) == "table" and type(auraCfg.indicators) == "table" then
                        for _, ind in ipairs(auraCfg.indicators) do
                            FoldIndicatorBorderInset(ind, seen)
                        end
                    end
                end
            end
        end
    end
end



local function ZeroBuffDebuffBorderInset(profile)
    for _, modeKey in ipairs({ "party", "raid" }) do
        local mode = profile[modeKey]
        if type(mode) == "table" then
            mode.buffBorderInset = 0
            mode.debuffBorderInset = 0
        end
    end



    local autoDb = profile.raidAutoProfiles
    if type(autoDb) == "table" then
        local function stripLayout(layout)
            local ov = layout and layout.overrides
            if type(ov) ~= "table" then return end
            ov.buffBorderInset = nil
            ov.debuffBorderInset = nil
        end
        for _, ctKey in ipairs({ "instanced", "openWorld" }) do
            local ct = autoDb[ctKey]
            if type(ct) == "table" and type(ct.profiles) == "table" then
                for _, layout in pairs(ct.profiles) do stripLayout(layout) end
            end
        end
        if type(autoDb.mythic) == "table" then stripLayout(autoDb.mythic.profile) end
    end
end

































function DF:LegacyStopsFor(tbl, prefix)
    if type(tbl) ~= "table" then return nil end
    local pts = {}
    for _, stage in ipairs({ "Low", "Medium", "High" }) do
        local c = tbl[prefix .. stage]


        if type(c) == "table" then
            local w = math.max(1, math.floor(tbl[prefix .. stage .. "Weight"] or 1))
            local useClass = tbl[prefix .. stage .. "UseClass"] and true or false
            for _ = 1, w do
                pts[#pts + 1] = {
                    color = { r = c.r or 0.5, g = c.g or 0.5, b = c.b or 0.5, a = c.a or 1 },
                    useClass = useClass,
                }
            end
        end
    end
    if #pts < 2 then return nil end
    for i, p in ipairs(pts) do
        p.threshold = math.floor(((i - 1) / (#pts - 1)) * 100 + 0.5)
    end
    return pts
end

function DF:MigrateHealthColorStops()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" then
            for _, modeKey in ipairs({ "party", "raid" }) do
                local m = profile[modeKey]
                if type(m) == "table" then
                    for _, prefix in ipairs({ "healthColor", "missingHealthColor" }) do
                        local listKey = prefix .. "Stops"
                        if type(m[listKey]) ~= "table" or #m[listKey] < 2 then



                            local pts = DF:LegacyStopsFor(m, prefix)
                            if pts then m[listKey] = pts end
                        end
                    end
                end
            end
        end
    end
end












function DF:MigrateDispelRingInset()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    local function foldMode(t)
        if type(t) ~= "table" or t.debuffDispelBorderInset == nil then return end
        local v = tonumber(t.debuffDispelBorderInset)
        if v then t.debuffDispelRingInset = -v end
        t.debuffDispelBorderInset = nil
    end
    local function foldAD(cfg, seen)
        if type(cfg) ~= "table" or seen[cfg] or type(cfg.debuffGroups) ~= "table" then return end
        seen[cfg] = true
        for _, group in ipairs(cfg.debuffGroups) do
            local s = type(group) == "table" and group.style
            if type(s) == "table" and s.BorderDispelInset ~= nil then
                local v = tonumber(s.BorderDispelInset)
                if v then s.BorderDispelRingInset = -v end
                s.BorderDispelInset = nil
            end
        end
    end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" then
            local seen = {}
            for _, modeKey in ipairs({ "party", "raid" }) do
                local m = profile[modeKey]
                foldMode(m)
                if type(m) == "table" then foldAD(m.auraDesigner, seen) end
            end
            if type(profile.auraDesignerPresets) == "table" then
                for _, presetCfg in pairs(profile.auraDesignerPresets) do
                    foldAD(presetCfg, seen)
                end
            end
            if DF.ForEachRaidLayoutOverride then
                DF.ForEachRaidLayoutOverride(profile, function(layout)
                    foldMode(layout.overrides)
                end)
            end
        end
    end
end





















function DF:MigrateHealPredictionBelowAbsorb()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    local function fold(t)
        if type(t) == "table" and t.healPredictionFrameLevel == 12 then
            t.healPredictionFrameLevel = 10
        end
    end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do



        if type(profile) == "table" and not profile._healPredBelowAbsorbV1 then
            for _, modeKey in ipairs({ "party", "raid" }) do
                fold(profile[modeKey])
            end
            if DF.ForEachRaidLayoutOverride then
                DF.ForEachRaidLayoutOverride(profile, function(layout)
                    fold(layout.overrides)
                end)
            end
            profile._healPredBelowAbsorbV1 = true
        end
    end
end






function DF:MigrateAbsorbClampMode()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    local function fold(t)
        if type(t) ~= "table" then return end
        local v = t.absorbBarAttachedClampMode
        if v == 0 or v == 2 then t.absorbBarAttachedClampMode = 1 end
    end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" then
            fold(profile.party)
            fold(profile.raid)
            if DF.ForEachRaidLayoutOverride then
                DF.ForEachRaidLayoutOverride(profile, function(layout)
                    fold(layout.overrides)
                end)
            end
        end
    end
end










local function MigratePinnedAnchorKeys(pos, hasSet)
    if type(pos) ~= "table" then return end
    local function fix(block)
        if type(block) ~= "table" or type(block.target) ~= "string" then return end
        local scope, n = block.target:match("^DandersFrames:(party)%.pinned(%d+)$")
        if not scope then
            scope, n = block.target:match("^DandersFrames:(raid)%.pinned(%d+)$")
        end
        if not scope then return end
        n = tonumber(n)
        if not n or not hasSet(scope, n) then return end
        block.target = "DandersFrames:" .. scope .. ".pinned." .. n
    end
    fix(pos.anchor)
    fix(pos.anchor and pos.anchor.fallback)
end













function DF:MigrateContainerPositionRecords()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end

    local function seed(modeDb, key, xKey, yKey, defX, defY)
        if type(modeDb) ~= "table" then return end

        if type(modeDb[key]) == "table" then return end
        modeDb[key] = {
            point = "CENTER",
            x = tonumber(modeDb[xKey]) or defX,
            y = tonumber(modeDb[yKey]) or defY,
        }
    end







    local uiW, uiH = DF:GetTrustedUIParentSize()

    for _, profile in pairs(DandersFramesDB_v2.profiles) do



        if type(profile) == "table" and not profile._moverPositionRecordsV1 then
            seed(profile.party, "position", "anchorX", "anchorY", 0, -325)
            seed(profile.raid, "position", "raidAnchorX", "raidAnchorY", -6.666610717773438, -25)









            if DF.ForEachRaidLayoutOverride then
                DF.ForEachRaidLayoutOverride(profile, function(layout)
                    layout.overrides.position = nil
                end)
            end

            profile._moverPositionRecordsV1 = true
        end





        if type(profile) == "table" and not profile._moverPositionRecordsV2 then
            seed(profile.party, "personalTargetedPosition", "personalTargetedSpellX", "personalTargetedSpellY", 0, -150)
            seed(profile.raid,  "personalTargetedPosition", "personalTargetedSpellX", "personalTargetedSpellY", 0, -150)
            seed(profile.party, "targetedListPosition", "targetedListX", "targetedListY", 0, -10)
            if DF.ForEachRaidLayoutOverride then
                DF.ForEachRaidLayoutOverride(profile, function(layout)
                    layout.overrides.personalTargetedPosition = nil
                    layout.overrides.targetedListPosition = nil
                end)
            end
            profile._moverPositionRecordsV2 = true
        end






        if type(profile) == "table" and not profile._moverLegacyPrefsRemovedV1 then
            for _, modeKey in ipairs({ "party", "raid" }) do
                local m = profile[modeKey]
                if type(m) == "table" then
                    m.gridSize, m.snapToGrid, m.pinnedSnapToGrid = nil, nil, nil
                    m.pinnedHideMover, m.hideDragOverlay = nil, nil
                    if m.permanentMoverActionLeft == "RESET_POSITION" then m.permanentMoverActionLeft = "NONE" end
                    if m.permanentMoverActionRight == "RESET_POSITION" then m.permanentMoverActionRight = "NONE" end
                    if m.permanentMoverActionShiftLeft == "RESET_POSITION" then m.permanentMoverActionShiftLeft = "NONE" end
                    if m.permanentMoverActionShiftRight == "RESET_POSITION" then m.permanentMoverActionShiftRight = "NONE" end
                end
            end



            if DF.ForEachRaidLayoutOverride then
                DF.ForEachRaidLayoutOverride(profile, function(layout)
                    layout.overrides.gridSize = nil
                    layout.overrides.snapToGrid = nil
                    layout.overrides.pinnedSnapToGrid = nil
                    layout.overrides.pinnedHideMover = nil
                    layout.overrides.hideDragOverlay = nil
                end)
            end
            profile._moverLegacyPrefsRemovedV1 = true
        end












        if type(profile) == "table" and not profile._pinnedUidsV1 then
            local function hasSet(scope, n)
                local p = profile[scope] and profile[scope].pinnedFrames
                return (p and p.sets and p.sets[n]) and true or false
            end

            for _, modeKey in ipairs({ "party", "raid" }) do
                local pfr = profile[modeKey] and profile[modeKey].pinnedFrames
                if type(pfr) == "table" and type(pfr.sets) == "table" then
                    local maxUid = 0
                    for i, set in ipairs(pfr.sets) do
                        if type(set) == "table" then
                            if type(set.uid) ~= "number" then set.uid = i end
                            if set.uid > maxUid then maxUid = set.uid end
                        end
                    end


                    if not pfr.nextUid or pfr.nextUid <= maxUid then
                        pfr.nextUid = maxUid + 1
                    end
                end
            end



            for _, modeKey in ipairs({ "party", "raid" }) do
                local m = profile[modeKey]
                if type(m) == "table" then
                    MigratePinnedAnchorKeys(m.position, hasSet)
                    MigratePinnedAnchorKeys(m.personalTargetedPosition, hasSet)
                    MigratePinnedAnchorKeys(m.targetedListPosition, hasSet)
                    local pfr = m.pinnedFrames
                    if type(pfr) == "table" and type(pfr.sets) == "table" then
                        for _, set in ipairs(pfr.sets) do
                            if type(set) == "table" then
                                MigratePinnedAnchorKeys(set.position, hasSet)
                            end
                        end
                    end
                end
            end





            if DF.ForEachRaidLayoutOverride then
                DF.ForEachRaidLayoutOverride(profile, function(layout)
                    MigratePinnedAnchorKeys(layout.overrides.position, hasSet)
                    MigratePinnedAnchorKeys(layout.overrides.personalTargetedPosition, hasSet)
                    MigratePinnedAnchorKeys(layout.overrides.targetedListPosition, hasSet)
                end)
            end

            profile._pinnedUidsV1 = true
        end




        if type(profile) == "table" and DF.PinnedFrames and DF.PinnedFrames.MigrateProfileRecords then
            DF.PinnedFrames.MigrateProfileRecords(profile, uiW, uiH)
        end



        if type(profile) == "table" and DF.StripGlobalLayoutOverrides then
            DF:StripGlobalLayoutOverrides(profile)
        end
    end















    if DandersFramesDB_v2 and not DandersFramesDB_v2._pinnedUidRenameV1 then
        local Mover = LibStub and LibStub("DandersMover-1.0", true)
        if Mover and Mover.RenameKey then
            for _, scope in ipairs({ "party", "raid" }) do
                for i = 1, 4 do
                    Mover:RenameKey("DandersFrames", scope .. ".pinned" .. i, scope .. ".pinned." .. i)
                end
            end
            DandersFramesDB_v2._pinnedUidRenameV1 = true
        end
    end
end





function DF:GetTrustedUIParentSize()
    if not DF.uiGeometryTrusted or not UIParent then return nil end
    local w, h = UIParent:GetWidth(), UIParent:GetHeight()
    if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return nil end
    return w, h
end

function DF:MigrateOORTextAlpha()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" then
            for _, modeKey in ipairs({ "party", "raid" }) do
                local m = profile[modeKey]
                if type(m) == "table" then









                    if m.oorNameTextAlpha ~= nil and m.oorNameTextAlpha ~= 1 then
                        m.oorTextAlpha = m.oorNameTextAlpha
                    end






                    m.oorNameTextAlpha = nil
                    m.oorHealthTextAlpha = nil
                end
            end







        end
    end
end



























function DF:MigrateRaidCenterMode()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" and not profile._raidCenterModeV1 then
            local raid = profile.raid
            if type(raid) == "table" then

                local grouped = raid.raidUseGroups ~= false
                local wrap = tonumber(raid.raidGroupsPerRow) or 8



                local playersEnd = (raid.raidPlayerAnchor or "START") == "END"
                local wrapEnd = (raid.raidGroupRowGrowth or "START") == "END"
                if grouped and (raid.raidGroupAnchor or "START") == "CENTER"
                    and wrap < 8 and playersEnd ~= wrapEnd then
                    raid.raidGroupCenterMode = "MAIN"
                end
            end
            profile._raidCenterModeV1 = true
        end
    end
end











function DF:MigrateBorderInsetFold()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" then

            if not profile._borderInsetFoldV1 then
                local seen = {}


                local lib = profile.auraDesignerPresets
                if type(lib) == "table" then
                    for _, presetCfg in pairs(lib) do
                        FoldAuraDesignerConfig(presetCfg, seen)
                    end
                end
                if type(profile.party) == "table" then
                    FoldAuraDesignerConfig(profile.party.auraDesigner, seen)
                end
                if type(profile.raid) == "table" then
                    FoldAuraDesignerConfig(profile.raid.auraDesigner, seen)
                end
                profile._borderInsetFoldV1 = true
            end

            if not profile._buffDebuffInsetZeroV1 then
                ZeroBuffDebuffBorderInset(profile)
                profile._buffDebuffInsetZeroV1 = true
            end
        end
    end
end
























function DF:MigrateImportantDebuffOn()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" and not profile._importantDebuffOnV1 then


            for _, mode in ipairs({ "party", "raid" }) do
                local modeDb = profile[mode]
                if type(modeDb) == "table" then
                    modeDb.debuffImportantHighlight = true
                end
            end
            profile._importantDebuffOnV1 = true
        end
    end
end








function DF:MigrateDeprecateRaidGroupOrder()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" and not profile._raidGroupOrderRetiredV1 then
            if type(profile.party) == "table" and profile.party.raidGroupOrder == "REVERSE" then
                profile.party.raidGroupOrder = "NORMAL"
            end
            if type(profile.raid) == "table" and profile.raid.raidGroupOrder == "REVERSE" then
                profile.raid.raidGroupOrder = "NORMAL"
            end
            profile._raidGroupOrderRetiredV1 = true
        end
    end
end










local ABS_LEVEL_SENTINEL_DEFAULT = {
    roleIconFrameLevel = 30, leaderIconFrameLevel = 30, raidTargetIconFrameLevel = 30,
    readyCheckIconFrameLevel = 30, resurrectionIconFrameLevel = 30,
    phasedIconFrameLevel = 30, afkIconFrameLevel = 30, vehicleIconFrameLevel = 30,
    raidRoleIconFrameLevel = 30, summonIconFrameLevel = 30, bgCarrierIconFrameLevel = 30,
    combatIconFrameLevel = 30, missingBuffIconFrameLevel = 35, defensiveIconFrameLevel = 65,
}









function DF:MigrateAbsoluteFrameLevels()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end


    for profileName, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" and not profile._absoluteFrameLevelsV1 then
            for _, mode in ipairs({ "party", "raid" }) do
                local modeDb = profile[mode]
                if type(modeDb) == "table" then
                    for key, builtin in pairs(ABS_LEVEL_SENTINEL_DEFAULT) do


                        if modeDb[key] == 0 or modeDb[key] == nil then modeDb[key] = builtin end
                    end

                    local ad = modeDb.auraDesigner
                    if type(ad) == "table" and type(ad.defaults) == "table" then
                        ad.defaults.indicatorFrameLevel = (tonumber(ad.defaults.indicatorFrameLevel) or 0) + 40
                    end
                end
            end
            profile._absoluteFrameLevelsV1 = true
        end













        if type(profile) == "table" and profile._absoluteFrameLevelsV1
           and not profile._defensiveBaselineV2 then
            for _, mode in ipairs({ "party", "raid" }) do
                local modeDb = profile[mode]
                if type(modeDb) == "table" and modeDb.defensiveIconFrameLevel == 51 then
                    modeDb.defensiveIconFrameLevel = 65
                end
            end
            profile._defensiveBaselineV2 = true
        end















        if type(profile) == "table" and not profile._missingBuffBaselineV3 then
            for _, mode in ipairs({ "party", "raid" }) do
                local modeDb = profile[mode]
                if type(modeDb) == "table" and modeDb.missingBuffIconFrameLevel == 35 then
                    modeDb.missingBuffIconFrameLevel = 60
                end
            end
            profile._missingBuffBaselineV3 = true
        end












        if type(profile) == "table" and not profile._buffPresetBaselineV1 then
            for _, mode in ipairs({ "party", "raid" }) do
                local modeDb = profile[mode]
                local sel = type(modeDb) == "table" and modeDb.buffFilterSelection




















                do
                    local n = 0
                    if type(sel) == "table" and type(sel.presets) == "table" then
                        for _ in pairs(sel.presets) do n = n + 1 end
                    end
                    DF._migrationTrace = DF._migrationTrace or {}
                    DF._migrationTrace[#DF._migrationTrace + 1] = string.format(
                        "buffPresetBaseline: profile=%s mode=%s sel=%s presets=%s",
                        tostring(profileName or "?"), tostring(mode),
                        (type(sel) == "table") and "table" or "absent",
                        (type(sel) == "table" and type(sel.presets) == "table")
                            and tostring(n) or "absent")
                end
                if type(sel) == "table" and type(sel.presets) == "table" then
                    sel.presets.raidDefensives     = true
                    sel.presets.offensiveCooldowns = true
                    sel.presets.powerExternals     = true
                end
            end
            profile._buffPresetBaselineV1 = true
        end
    end
end







function DF:ConvertPreV5FrameLevels(payload)
    if type(payload) ~= "table" then return end
    local major = tonumber(tostring(payload.version or ""):match("^v?(%d+)%."))
    if major and major >= 5 then return end
    for _, mode in ipairs({ "party", "raid" }) do
        local modeDb = payload[mode]
        if type(modeDb) == "table" then
            for key, builtin in pairs(ABS_LEVEL_SENTINEL_DEFAULT) do
                if modeDb[key] == 0 then modeDb[key] = builtin end
            end
            if modeDb.missingBuffIconFrameLevel == 35 then modeDb.missingBuffIconFrameLevel = 60 end
        end
    end
end




















local FRESH_PROFILE_MIGRATION_FLAGS = {
    _absoluteFrameLevelsV1  = true,
    _defensiveBaselineV2    = true,
    _missingBuffBaselineV3  = true,
    _buffPresetBaselineV1   = true,




    _importantDebuffOnV1    = true,



    _healPredBelowAbsorbV1  = true,




    _moverPositionRecordsV1 = true,

    _moverPositionRecordsV2 = true,


    _moverLegacyPrefsRemovedV1 = true,



    _pinnedUidsV1 = true,




}
local FRESH_PROFILE_PARTY_MIGRATION_FLAGS = {
    _personalContainerCenterMigrated = true,
}

function DF:StampFreshProfileMigrations(profile)
    if type(profile) ~= "table" then return end
    for k, v in pairs(FRESH_PROFILE_MIGRATION_FLAGS) do
        profile[k] = v
    end
    if type(profile.party) == "table" then
        for k, v in pairs(FRESH_PROFILE_PARTY_MIGRATION_FLAGS) do
            profile.party[k] = v
        end
    end
end







function DF:MigrateTargetedSpellImportantBorder()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    local styleToAnim = { glow = "DF_PROC", marchingAnts = "DF_DASH", pulse = "DF_PULSATE",
                          solidBorder = "NONE", none = "NONE" }









    local function mapHighlight(m, p)
        if m[p.."HighlightColor"] ~= nil then



            local c = m[p.."HighlightColor"]
            m[p.."ImportantBorderColor"] = { r = c.r, g = c.g, b = c.b, a = c.a }
            m[p.."ImportantBorderAnimationColor"] = { r = c.r, g = c.g, b = c.b, a = c.a }
        end
        if m[p.."HighlightSize"] ~= nil then
            m[p.."ImportantBorderSize"] = m[p.."HighlightSize"]
        end
        if m[p.."HighlightInset"] ~= nil then
            m[p.."ImportantBorderInset"] = m[p.."HighlightInset"]
        end
        if m[p.."HighlightStyle"] ~= nil then
            m[p.."ImportantBorderAnimationType"] = styleToAnim[m[p.."HighlightStyle"]] or "DF_PROC"
        end
    end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" then





            if not profile._personalTsImportantBorderV1 then
                for _, modeKey in ipairs({ "party", "raid" }) do
                    local m = profile[modeKey]
                    if type(m) == "table" then mapHighlight(m, "personalTargetedSpell") end
                end
                profile._personalTsImportantBorderV1 = true
            end
        end
    end
end





DF._MainEventDispatcher = function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then

        if not DandersFramesDB_v2 then
            DandersFramesDB_v2 = {
                currentProfile = "Default",
                profiles = {
                    ["Default"] = {
                        party = DF:DeepCopy(DF.PartyDefaults),
                        raid = DF:DeepCopy(DF.RaidDefaults),
                    }
                },
            }

            DF:StampFreshProfileMigrations(DandersFramesDB_v2.profiles["Default"])
        end
        

        if not DandersFramesCharDB then
            DandersFramesCharDB = {
                enableSpecSwitch = false,
                specProfiles = {},
                currentProfile = nil,
            }
        end
        

        if DandersFramesDB_v2.char then

            if not DandersFramesCharDB.enableSpecSwitch and DandersFramesDB_v2.char.enableSpecSwitch then
                DandersFramesCharDB.enableSpecSwitch = DandersFramesDB_v2.char.enableSpecSwitch
            end


        end
        

        if DandersFramesCharDB.specProfiles == nil then DandersFramesCharDB.specProfiles = {} end













        if not DF._contentTypeHintCaptured then
            DF._contentTypeHintCaptured = true
            DF._contentTypeHintAtLoad = DandersFramesCharDB.lastContentType
        end
        if UnitExists("player") then
            DF.useContentTypeFallback = true
        end




        if DandersFramesCharDB.languageOverride == nil then

            local migrated = "AUTO"
            if DandersFramesDB_v2.profiles then
                for _, profile in pairs(DandersFramesDB_v2.profiles) do
                    if profile.languageOverride and profile.languageOverride ~= "AUTO" then
                        migrated = profile.languageOverride
                        break
                    end
                end
            end
            DandersFramesCharDB.languageOverride = migrated
        end

        if DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                profile.languageOverride = nil
            end
        end







        if DF_AllLocales then
            local override = DandersFramesCharDB.languageOverride
            local active = (override and override ~= "AUTO") and override or GetLocale()
            if active ~= "enUS" and DF_AllLocales[active] then
                local aceL = DF.L
                for k, v in pairs(DF_AllLocales[active]) do








                    rawset(aceL, k, (v == true or v == "") and k or v)
                end
            end




            DF_AllLocales = nil
        end



        DF:RunLocaleRefreshers()


        if not DandersFramesCharDB.currentProfile then
            DandersFramesCharDB.currentProfile = DandersFramesDB_v2.currentProfile
        end


        if DandersFramesDB_v2.profile and not DandersFramesDB_v2.profiles then
            DandersFramesDB_v2.profiles = {
                ["Default"] = DandersFramesDB_v2.profile
            }
            DandersFramesDB_v2.currentProfile = "Default"
            DandersFramesDB_v2.profile = nil
        end
        

        if not DandersFramesDB_v2.profiles then DandersFramesDB_v2.profiles = {} end
        if not DandersFramesDB_v2.currentProfile then DandersFramesDB_v2.currentProfile = "Default" end




        if DF.FlavorCorrection then DF.FlavorCorrection.RunLoginPass(DandersFramesDB_v2) end




        if not DandersFramesDB_v2.global then DandersFramesDB_v2.global = {} end


        if not DandersFramesDB_v2.lastSeenVersion then
            DandersFramesDB_v2.lastSeenVersion = DF.VERSION
        end
        if not DandersFramesDB_v2.profiles["Default"] then
            DandersFramesDB_v2.profiles["Default"] = {
                party = DF:DeepCopy(DF.PartyDefaults),
                raid = DF:DeepCopy(DF.RaidDefaults),
                raidAutoProfiles = DF:DeepCopy(DF.RaidAutoProfilesDefaults),
                classColors = {},
                powerColors = {},
                linkedSections = {},
                partyEnabled = true,
                raidEnabled = true,



                settingsFont = "DF Roboto SemiBold",
                settingsFontOutline = "NONE",
            }

            DF:StampFreshProfileMigrations(DandersFramesDB_v2.profiles["Default"])
        end
        

        local currentProfile = DandersFramesCharDB.currentProfile or DandersFramesDB_v2.currentProfile
        if not DandersFramesDB_v2.profiles[currentProfile] then
            currentProfile = "Default"
        end

        DandersFramesCharDB.currentProfile = currentProfile
        DandersFramesDB_v2.currentProfile = currentProfile





        if not DandersFramesDB_v2.windowState then
            local ws = {}
            local src = DandersFramesDB_v2.profiles[currentProfile]
            src = src and src.party
            if type(src) == "table" then
                ws.scale, ws.width, ws.height = src.guiScale, src.guiWidth, src.guiHeight
                ws.point, ws.relPoint, ws.x, ws.y = src.guiPoint, src.guiRelPoint, src.guiX, src.guiY
            end
            DandersFramesDB_v2.windowState = ws
        end





        for _, profile in pairs(DandersFramesDB_v2.profiles) do
            if type(profile) == "table" then
                for _, modeKey in ipairs({ "party", "raid" }) do
                    local m = profile[modeKey]
                    if type(m) == "table" then
                        m.guiScale, m.guiWidth, m.guiHeight = nil, nil, nil
                        m.guiPoint, m.guiRelPoint, m.guiX, m.guiY = nil, nil, nil, nil
                    end
                end
            end
        end

        DF.db = DandersFramesDB_v2.profiles[currentProfile]
        

        if not DF.db.party then DF.db.party = DF:DeepCopy(DF.PartyDefaults) end
        if not DF.db.raid then DF.db.raid = DF:DeepCopy(DF.RaidDefaults) end
        

        if not DF.db.raidAutoProfiles then
            DF.db.raidAutoProfiles = DF:DeepCopy(DF.RaidAutoProfilesDefaults)
        end




















        if DF.MigrateHealthColorStops then
            DF:MigrateHealthColorStops()
        end
        if DF.MigrateDispelRingInset then
            DF:MigrateDispelRingInset()
        end


































        function DF:MigrateTooltipVisibility(modeDb)
            if type(modeDb) ~= "table" then return end
            if modeDb.tooltipModifier then
                local old = modeDb.tooltipModifier
                if old ~= "NONE" then
                    if (modeDb.tooltipFrameModifier or "NONE") == "NONE" then
                        modeDb.tooltipFrameModifier = old
                    end
                    if (modeDb.tooltipBindingModifier or "NONE") == "NONE" then
                        modeDb.tooltipBindingModifier = old
                    end
                end
                modeDb.tooltipModifier = nil
            end
            local KINDS = { Frame = true, Binding = false }
            for kind, oldDefault in pairs(KINDS) do
                local disableKey = "tooltip" .. kind .. "DisableInCombat"
                local modKey     = "tooltip" .. kind .. "Modifier"
                local disable, mod = modeDb[disableKey], modeDb[modKey]

                if disable ~= nil or mod ~= nil then
                    if disable == nil then disable = oldDefault end
                    modeDb["tooltip" .. kind .. "Combat"] = disable and "HIDE" or "SHOW"


                    modeDb["tooltip" .. kind .. "OutOfCombat"] =
                        (mod and mod ~= "NONE") and mod or "SHOW"


                    modeDb[disableKey] = nil
                    modeDb[modKey] = nil
                end
            end
        end












        local function RunLegacyKeyAdoption(profile)
            if type(profile) ~= "table" then return end
            for _, modeDb in ipairs({ profile.party, profile.raid }) do
                if modeDb then
                    if DF.MigrateFrameBorderKeys then DF:MigrateFrameBorderKeys(modeDb) end
                    if DF.MigrateResourceBarBorderKeys then DF:MigrateResourceBarBorderKeys(modeDb) end
                    if DF.MigrateResourceBarColorMode then DF:MigrateResourceBarColorMode(modeDb) end
                    if DF.MigrateAuraBorderKeys then DF:MigrateAuraBorderKeys(modeDb) end
                    DF:MigrateTooltipVisibility(modeDb)
                end
            end


            if DF.MigrateRoleBorderColors then DF:MigrateRoleBorderColors(profile) end
        end

        RunLegacyKeyAdoption(DF.db)
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                RunLegacyKeyAdoption(profile)
            end
        end








        if DF.MigrateContainerPositionRecords then
            DF:MigrateContainerPositionRecords()
        end







        if DF.MigrateStaleTexturePaths then DF:MigrateStaleTexturePaths() end


        if DF.MigratePinnedLayoutOverrides then
            DF:MigratePinnedLayoutOverrides()
        end


        if DF.MigratePinnedMatchMode then
            DF:MigratePinnedMatchMode()
        end






        if DF.MigrateColorPickerToGlobal then
            DF:MigrateColorPickerToGlobal()
        end


        if DF.MigrateAbsoluteFrameLevels then
            DF:MigrateAbsoluteFrameLevels()
        end
        

        if not DF.db.classColors then
            DF.db.classColors = {}
        end
        

        if not DF.db.powerColors then
            DF.db.powerColors = {}
        end


        if not DF.db.linkedSections then
            DF.db.linkedSections = {}
        end


        if DF.db.partyEnabled == nil then DF.db.partyEnabled = true end
        if DF.db.raidEnabled == nil then DF.db.raidEnabled = true end



        if DF.db.settingsFont        == nil then DF.db.settingsFont        = "DF Roboto SemiBold" end


        if DF.db.settingsFontOutline == nil or DF.db.settingsFontOutline == "" then DF.db.settingsFontOutline = "NONE" end


        if DF.db.fontSlug == nil then DF.db.fontSlug = false end





        DF.loadedPartyEnabled = DF.db.partyEnabled ~= false
        DF.loadedRaidEnabled  = DF.db.raidEnabled  ~= false


        if DF.Attention and DF.Attention.SnapshotLoaded then DF.Attention:SnapshotLoaded() end



        DF:SyncSettingsFont()


        if not DF.db.auraBlacklist then
            DF.db.auraBlacklist = { buffs = {}, debuffs = {} }
        end
        if not DF.db.auraBlacklist.buffs then DF.db.auraBlacklist.buffs = {} end
        if not DF.db.auraBlacklist.debuffs then DF.db.auraBlacklist.debuffs = {} end


        for _, key in ipairs({"buffs", "debuffs"}) do
            for spellId, val in pairs(DF.db.auraBlacklist[key]) do
                if val == true then
                    DF.db.auraBlacklist[key][spellId] = { combat = true, ooc = true }
                end
            end
        end


        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                if profile.party then
                    for key, value in pairs(DF.PartyDefaults) do
                        if profile.party[key] == nil then
                            profile.party[key] = DF:DeepCopy(value)
                        end
                    end
                end
                if profile.raid then
                    for key, value in pairs(DF.RaidDefaults) do
                        if profile.raid[key] == nil then
                            profile.raid[key] = DF:DeepCopy(value)
                        end
                    end
                end


                DF:ApplyProfileRootDefaults(profile)
















                if type(profile.dispelColors) ~= "table" and DF.BuildDispelColorsFromLegacy then
                    profile.dispelColors = DF:BuildDispelColorsFromLegacy(profile.party, profile.raid)
                end

                if profile.partyEnabled == nil then profile.partyEnabled = true end
                if profile.raidEnabled == nil then profile.raidEnabled = true end


                if profile.settingsFont        == nil then profile.settingsFont        = "DF Roboto SemiBold" end





                if not profile._settingsFontRobotoDefaultV1 then
                    if profile.settingsFont == "Friz Quadrata TT" then
                        profile.settingsFont = "DF Roboto SemiBold"
                    end
                    profile._settingsFontRobotoDefaultV1 = true
                end
                if profile.settingsFontOutline == nil or profile.settingsFontOutline == "" then profile.settingsFontOutline = "NONE" end




                for _, mode in ipairs({ "party", "raid" }) do
                    local ad = profile[mode] and profile[mode].auraDesigner
                    if ad then
                        if not ad.defaults then ad.defaults = {} end
                        if ad.defaults.indicatorFrameStrata == nil then
                            ad.defaults.indicatorFrameStrata = "INHERIT"
                        end














                        if ad.defaults.indicatorFrameLevel == nil then
                            ad.defaults.indicatorFrameLevel = 40
                        end
                    end
                end
            end
        end


        for key, value in pairs(DF.RaidAutoProfilesDefaults) do
            if DF.db.raidAutoProfiles[key] == nil then
                DF.db.raidAutoProfiles[key] = DF:DeepCopy(value)
            end
        end
        

















        local function migrateBorderStyle(modeDb)
            if modeDb and not modeDb._borderStyleMigrated then
                local tex = modeDb.borderTexture
                if tex and tex ~= "SOLID" and tex ~= "" then
                    modeDb.borderStyle = "TEXTURE"
                end
                modeDb._borderStyleMigrated = true
            end
        end
        for _, mode in ipairs({"party", "raid"}) do
            migrateBorderStyle(DF.db[mode])
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    migrateBorderStyle(profile[mode])
                end
            end
        end









        local function recolorReducedMaxHealth(modeDb)
            if modeDb and not modeDb._reducedMaxHealthRecolorV2 then
                local c = modeDb.reducedMaxHealthColor
                local isOldBlack = c and c.r == 0 and c.g == 0 and c.b == 0 and c.a == 1
                local isDevGrey  = c and c.r == 0.4588 and c.g == 0.4588 and c.b == 0.4588 and c.a == 0.7961
                if isOldBlack or isDevGrey then
                    modeDb.reducedMaxHealthColor = { r = 0.502, g = 0.502, b = 0.502, a = 0.8039 }
                end
                modeDb._reducedMaxHealthRecolorV2 = true
            end
        end
        for _, mode in ipairs({"party", "raid"}) do
            recolorReducedMaxHealth(DF.db[mode])
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    recolorReducedMaxHealth(profile[mode])
                end
            end
        end






        local function mergeIconsToggle(modeDb)
            if modeDb and not modeDb._iconsToggleMergeV1 then
                if modeDb.testShowStatusIcons == false then
                    modeDb.testShowStatusIcons = true
                end
                modeDb._iconsToggleMergeV1 = true
            end
        end
        for _, mode in ipairs({"party", "raid"}) do
            mergeIconsToggle(DF.db[mode])
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    mergeIconsToggle(profile[mode])
                end
            end
        end













        local function restyleDefensiveStack(modeDb)
            if modeDb and not modeDb._defensiveStackRestyleV1 then
                local s = modeDb.defensiveIconStackScale
                if s == nil or s == 1 then
                    modeDb.defensiveIconStackScale = 0.7
                end
                modeDb._defensiveStackRestyleV1 = true
            end
        end
        for _, mode in ipairs({"party", "raid"}) do
            restyleDefensiveStack(DF.db[mode])
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    restyleDefensiveStack(profile[mode])
                end
            end
        end





        local function migrateGroupLabelShadow(modeDb)
            if modeDb and modeDb.groupLabelShadow ~= nil then
                if modeDb.groupLabelShadow == true then
                    local outline = modeDb.groupLabelOutline or ""
                    if not outline:find("^SHADOW") then
                        modeDb.groupLabelOutline = "SHADOW;" .. outline
                    end
                end
                modeDb.groupLabelShadow = nil
            end
        end
        for _, mode in ipairs({"party", "raid"}) do
            migrateGroupLabelShadow(DF.db[mode])
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    migrateGroupLabelShadow(profile[mode])
                end
            end
        end






        local function MigrateTexturePath(path)
            if type(path) ~= "string" then return path end

            if path:find("AddOns\\DandersFrames\\DF_") or path:find("AddOns/DandersFrames/DF_") then

                path = path:gsub("DandersFrames\\DF_", "DandersFrames\\Media\\DF_")
                path = path:gsub("DandersFrames/DF_", "DandersFrames/Media/DF_")
            end
            return path
        end
        

        local textureSettings = {
            "healthBarTexture", "healthTexture", "backgroundTexture", 
            "absorbBarTexture", "healAbsorbBarTexture", "healPredictionTexture", 
            "powerBarTexture", "powerBarBackgroundTexture", "petTexture"
        }
        
        for _, mode in ipairs({"party", "raid"}) do
            local modeDb = DF.db[mode]
            if modeDb then
                for _, setting in ipairs(textureSettings) do
                    if modeDb[setting] then
                        modeDb[setting] = MigrateTexturePath(modeDb[setting])
                    end
                end
            end
        end
        

        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for profileName, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    local modeDb = profile[mode]
                    if modeDb then
                        for _, setting in ipairs(textureSettings) do
                            if modeDb[setting] then
                                modeDb[setting] = MigrateTexturePath(modeDb[setting])
                            end
                        end
                    end
                end
            end
        end
        


        


        local function MigrateBlizzardBackground(modeDb)
            if modeDb and modeDb.backgroundColorMode == "BLIZZARD" then
                modeDb.backgroundColorMode = "CUSTOM"
                modeDb.backgroundColor = {r = 0, g = 0, b = 0, a = 1}
            end
        end
        

        MigrateBlizzardBackground(DF.db.party)
        MigrateBlizzardBackground(DF.db.raid)
        

        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for profileName, profile in pairs(DandersFramesDB_v2.profiles) do
                MigrateBlizzardBackground(profile.party)
                MigrateBlizzardBackground(profile.raid)
            end
        end
        

        local function MigrateGroupOrder(modeDb)
            if modeDb and modeDb.raidReverseGroupOrder ~= nil then
                modeDb.raidGroupOrder = modeDb.raidReverseGroupOrder and "REVERSE" or "NORMAL"
                modeDb.raidReverseGroupOrder = nil
            end
        end
        

        MigrateGroupOrder(DF.db.raid)
        

        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for profileName, profile in pairs(DandersFramesDB_v2.profiles) do
                MigrateGroupOrder(profile.raid)
            end
        end
        

        local function MigrateGroupLabelPosition(modeDb)
            if modeDb and (modeDb.groupLabelAnchor ~= nil or modeDb.groupLabelRelativeAnchor ~= nil) then




                if not modeDb.groupLabelPosition then
                    modeDb.groupLabelPosition = "START"
                end

                modeDb.groupLabelAnchor = nil
                modeDb.groupLabelRelativeAnchor = nil
            end
        end
        

        MigrateGroupLabelPosition(DF.db.raid)
        

        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for profileName, profile in pairs(DandersFramesDB_v2.profiles) do
                MigrateGroupLabelPosition(profile.raid)
            end
        end
        




        local function MigrateSortAlphabetical(modeDb)
            if modeDb and type(modeDb.sortAlphabetical) == "boolean" then
                modeDb.sortAlphabetical = false
            end
        end
        

        MigrateSortAlphabetical(DF.db.party)
        MigrateSortAlphabetical(DF.db.raid)
        

        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for profileName, profile in pairs(DandersFramesDB_v2.profiles) do
                MigrateSortAlphabetical(profile.party)
                MigrateSortAlphabetical(profile.raid)
            end
        end
        



        local function MigrateResourceBarRoleFilter(modeDb)
            if modeDb and modeDb.resourceBarHealerOnly ~= nil then
                if modeDb.resourceBarHealerOnly then
                    modeDb.resourceBarShowHealer = true
                    modeDb.resourceBarShowTank = false
                    modeDb.resourceBarShowDPS = false
                else
                    modeDb.resourceBarShowHealer = true
                    modeDb.resourceBarShowTank = true
                    modeDb.resourceBarShowDPS = true
                end
                modeDb.resourceBarHealerOnly = nil
            end
        end


        MigrateResourceBarRoleFilter(DF.db.party)
        MigrateResourceBarRoleFilter(DF.db.raid)


        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for profileName, profile in pairs(DandersFramesDB_v2.profiles) do
                MigrateResourceBarRoleFilter(profile.party)
                MigrateResourceBarRoleFilter(profile.raid)
            end
        end




        local AD_PLACED_TYPE_KEYS = { "icon", "square", "bar" }


        local function MigrateAuraConfigs(aurasTable)
            for auraName, auraCfg in pairs(aurasTable) do
                if type(auraCfg) == "table" and not auraCfg.indicators then

                    local hasOldKeys = false
                    for _, typeKey in ipairs(AD_PLACED_TYPE_KEYS) do
                        if auraCfg[typeKey] then hasOldKeys = true; break end
                    end
                    if hasOldKeys then
                        local indicators = {}
                        local nextID = 1
                        for _, typeKey in ipairs(AD_PLACED_TYPE_KEYS) do
                            if auraCfg[typeKey] then
                                local instance = DF:DeepCopy(auraCfg[typeKey])
                                instance.id = nextID
                                instance.type = typeKey
                                indicators[#indicators + 1] = instance
                                nextID = nextID + 1
                                auraCfg[typeKey] = nil
                            end
                        end
                        if #indicators > 0 then
                            auraCfg.indicators = indicators
                        end
                        auraCfg.nextIndicatorID = nextID
                    end
                end
            end
        end

        local function MigrateAuraDesignerToInstances(modeDb)
            local adDB = modeDb and modeDb.auraDesigner
            if not adDB or not adDB.auras then return end


            for key, val in pairs(adDB.auras) do
                if type(val) == "table" then
                    if val.priority ~= nil or val.indicators ~= nil or val.border ~= nil then

                        MigrateAuraConfigs(adDB.auras)
                    else

                        for specKey, specAuras in pairs(adDB.auras) do
                            if type(specAuras) == "table" then
                                MigrateAuraConfigs(specAuras)
                            end
                        end
                    end
                end
                break
            end
        end


        DF.MigrateAuraDesignerToInstances = MigrateAuraDesignerToInstances


        MigrateAuraDesignerToInstances(DF.db.party)
        MigrateAuraDesignerToInstances(DF.db.raid)


        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for profileName, profile in pairs(DandersFramesDB_v2.profiles) do
                MigrateAuraDesignerToInstances(profile.party)
                MigrateAuraDesignerToInstances(profile.raid)
            end
        end






        if DF.MigrateAuraDesignerIconBorderKeys then
            DF.MigrateAuraDesignerIconBorderKeys(DF.db.party)
            DF.MigrateAuraDesignerIconBorderKeys(DF.db.raid)



            if DF.MigrateAuraDesignerPresetBorderKeys then
                DF.MigrateAuraDesignerPresetBorderKeys(DF.db)
            end
            if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
                for _, profile in pairs(DandersFramesDB_v2.profiles) do
                    DF.MigrateAuraDesignerIconBorderKeys(profile.party)
                    DF.MigrateAuraDesignerIconBorderKeys(profile.raid)
                    if DF.MigrateAuraDesignerPresetBorderKeys then
                        DF.MigrateAuraDesignerPresetBorderKeys(profile)
                    end
                end
            end
        end


        if DandersFramesDB_v2 and not DandersFramesDB_v2._seenTabsReset_430 then
            DandersFramesDB_v2.seenTabs = nil
            DandersFramesDB_v2._seenTabsReset_430 = true
        end


        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for profileName, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    local modeDb = profile[mode]
                    if modeDb and modeDb.directDebuffDispellableMode == nil then
                        if modeDb.directDebuffFilterAllDispellable == true then
                            modeDb.directDebuffDispellableMode = "ALL"
                        else
                            modeDb.directDebuffDispellableMode = "PLAYER"
                        end
                        modeDb.directDebuffFilterRaidPlayerDispellable = nil
                        modeDb.directDebuffFilterAllDispellable = nil
                    end














                    if modeDb and modeDb.directDebuffDispellableMode == "ANY" then
                        modeDb.directDebuffDispellableMode = "ALL"
                    end




                    if modeDb and mode == "raid" and DF.MigrateRaidDebuffOverrides then
                        DF:MigrateRaidDebuffOverrides(modeDb, profile.raidAutoProfiles)
                    end
                    if modeDb and DF.MigrateRaidDebuffRow then DF:MigrateRaidDebuffRow(modeDb) end






                end
            end
        end





        if DF.db.raidAutoEditingRecovery then
            local recovery = DF.db.raidAutoEditingRecovery
            local autoDb = DF.db.raidAutoProfiles
            local profile
            if recovery.contentType == "mythic" then
                profile = autoDb and autoDb.mythic and autoDb.mythic.profile
            else
                local ct = autoDb and autoDb[recovery.contentType]
                profile = ct and ct.profiles and ct.profiles[recovery.profileIndex]
            end
            if profile and profile.overrides and recovery.snapshotKeys then
                local recovered = 0
                local snapshotValues = recovery.snapshotValues
                for _, key in ipairs(recovery.snapshotKeys) do
                    local overrideVal = profile.overrides[key]
                    if overrideVal ~= nil and DeepEquals(DF.db.raid[key], overrideVal) then











                        local snapVal = snapshotValues and snapshotValues[key]
                        if snapVal ~= nil then
                            if type(snapVal) == "table" then
                                DF.db.raid[key] = DF:DeepCopy(snapVal)
                            else
                                DF.db.raid[key] = snapVal
                            end
                            recovered = recovered + 1
                        else
                            local default = DF.RaidDefaults[key]
                            if default ~= nil then
                                if type(default) == "table" then
                                    DF.db.raid[key] = DF:DeepCopy(default)
                                else
                                    DF.db.raid[key] = default
                                end
                                recovered = recovered + 1
                            end
                        end
                    end
                end
                if recovered > 0 then
                    DF:Say(format(L["Recovered %d raid settings from interrupted auto layout editing session."], recovered))
                end
            end
            DF.db.raidAutoEditingRecovery = nil
        end










        for _, mode in ipairs({"party", "raid"}) do
            local modeDb = DF.db[mode]
            if modeDb and not modeDb._hideBlizzRaidV407 then
                modeDb.hideBlizzardRaidFrames = true
                modeDb._hideBlizzRaidV407 = true
            end
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    if profile[mode] and not profile[mode]._hideBlizzRaidV407 then
                        profile[mode].hideBlizzardRaidFrames = true
                        profile[mode]._hideBlizzRaidV407 = true
                    end
                end
            end
        end









        local function ComputeDispelSource(modeDb)



            if modeDb.dispelOverlayEnabled == nil and modeDb.bossDebuffsContainerOverlayEnabled == nil then
                return nil
            end
            local dfOn = modeDb.dispelOverlayEnabled and true or false
            local blizOn = modeDb.bossDebuffsContainerOverlayEnabled and true or false
            if dfOn and blizOn then return "both"
            elseif dfOn then return "dandersframes"
            elseif blizOn then return "blizzard"
            else return "off" end
        end
        local function MigrateDispelSource(modeDb, partyDb)
            if modeDb._dispelSourceMigratedV434 then return end
            local src = ComputeDispelSource(modeDb)
            if src then modeDb.dispelOverlaySource = src end



            local legacyInd = partyDb and partyDb._blizzDispelIndicator
            if legacyInd ~= nil then
                modeDb.dispelOverlayDispelType = (legacyInd == 2) and 1 or 2
            end
            modeDb._dispelSourceMigratedV434 = true
        end
        for _, mode in ipairs({"party", "raid"}) do
            local modeDb = DF.db[mode]
            if modeDb then
                MigrateDispelSource(modeDb, DF.db.party)
            end
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                local partyDb = profile.party
                for _, mode in ipairs({"party", "raid"}) do
                    if profile[mode] then
                        MigrateDispelSource(profile[mode], partyDb)
                    end
                end
            end
        end




        local function MigrateAFKTextColor(modeDb)
            local c = modeDb and modeDb.afkIconTextColor
            if type(c) == "table"
               and math.abs((c.g or 0) - 0.7725490927696228) < 0.0001
               and math.abs((c.b or 0) - 0.5411764979362488) < 0.0001 then
                modeDb.afkIconTextColor = { r = 1, g = 0.5, b = 0, a = 1 }
            end
        end
        for _, mode in ipairs({"party", "raid"}) do
            MigrateAFKTextColor(DF.db[mode])
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    MigrateAFKTextColor(profile[mode])
                end
            end
        end






        if DandersFramesDB_v2 and not DandersFramesDB_v2.afkTimerMonoUnstamped then
            local function UnstampAFKTimerFont(modeDb)
                if modeDb and modeDb.afkIconTimerFont == "DF Roboto Mono SemiBold" then
                    modeDb.afkIconTimerFont = nil
                end
            end
            for _, mode in ipairs({"party", "raid"}) do
                UnstampAFKTimerFont(DF.db[mode])
            end
            if DandersFramesDB_v2.profiles then
                for _, profile in pairs(DandersFramesDB_v2.profiles) do
                    for _, mode in ipairs({"party", "raid"}) do
                        UnstampAFKTimerFont(profile[mode])
                    end
                end
            end
            DandersFramesDB_v2.afkTimerMonoUnstamped = true
        end





        local function MigrateDandersToHybrid(modeDb)
            if modeDb._dandersToHybridV434 then return end
            if modeDb.dispelOverlaySource == "dandersframes" then
                modeDb.dispelOverlaySource = "both"
            end
            modeDb._dandersToHybridV434 = true
        end
        for _, mode in ipairs({"party", "raid"}) do
            local modeDb = DF.db[mode]
            if modeDb then
                MigrateDandersToHybrid(modeDb)
            end
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    if profile[mode] then
                        MigrateDandersToHybrid(profile[mode])
                    end
                end
            end
        end










        local function MigrateDispelSourceToEnabled(modeDb)
            if modeDb._dispelEnabledV5 then return end
            modeDb.dispelOverlayEnabled = (modeDb.dispelOverlaySource or "both") ~= "off"
            modeDb.dispelOverlaySource = nil

            modeDb.bossDebuffsContainerOverlayEnabled = nil
            modeDb.bossDebuffsContainerOverlayGradientDir = nil
            modeDb.bossDebuffsContainerOverlayAlpha = nil
            modeDb.bossDebuffsContainerOverlayFrameLevel = nil
            modeDb.bossDebuffsContainerOverlayStrata = nil
            modeDb.bossDebuffsContainerOverlaySizeAdjust = nil
            modeDb.bossDebuffsContainerOverlayPulse = nil
            modeDb.bossDebuffsContainerOverlayDispelMode = nil

            modeDb.dispelOverlayMode = nil
            modeDb.dispelOnlyPlayerTypes = nil
            modeDb.dispelShowMagic = nil
            modeDb.dispelShowCurse = nil
            modeDb.dispelShowDisease = nil
            modeDb.dispelShowPoison = nil
            modeDb.dispelShowBleed = nil
            modeDb.dispelShowEnrage = nil
            modeDb._dispelEnabledV5 = true
        end
        for _, mode in ipairs({"party", "raid"}) do
            local modeDb = DF.db[mode]
            if modeDb then
                MigrateDispelSourceToEnabled(modeDb)
            end
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    if profile[mode] then
                        MigrateDispelSourceToEnabled(profile[mode])
                    end
                end
            end
        end




        local LEGACY_AURA_KEYS = {
            "myBuffIndicatorAnimate", "myBuffIndicatorBorderAlpha",
            "myBuffIndicatorBorderInset", "myBuffIndicatorBorderSize",
            "myBuffIndicatorColor", "myBuffIndicatorEnabled",
            "myBuffIndicatorGradientAlpha", "myBuffIndicatorGradientOnCurrentHealth",
            "myBuffIndicatorGradientSize", "myBuffIndicatorGradientStyle",
            "myBuffIndicatorShowBorder", "myBuffIndicatorShowGradient",
            "oorMyBuffIndicatorAlpha", "testShowMyBuffIndicator",
            "buffUseFactory", "debuffUseFactory", "defensiveUseFactory",
            "missingBuffUseFactory", "dispelOverlayUseFactory", "adUseFactory",


            "bossDebuffHighlight", "bossDebuffScale", "bossDebuffsAnchor",
            "bossDebuffsBorderScale", "bossDebuffsEnabled", "bossDebuffsFrameLevel",
            "bossDebuffsStrata", "bossDebuffsGrowth", "bossDebuffsHideTooltip",
            "bossDebuffsIconSize", "bossDebuffsIconWidth", "bossDebuffsIconHeight",
            "bossDebuffsMax", "bossDebuffsOffsetX", "bossDebuffsOffsetY",
            "bossDebuffsShowCountdown", "bossDebuffsShowNumbers",
            "bossDebuffsSpacing", "bossDebuffsTextScale", "testShowBossDebuffs",
            "bossDebuffsLegacyAnchors", "testBossDebuffCount", "_paIconSizeMigrated", "_paStrataHighV434",


            "_blizzDispelIndicator",


            "masqueBorderControl",


            "externalDefAnchor", "externalDefBorderColor", "externalDefBorderSize",
            "externalDefEnabled", "externalDefFrameLevel", "externalDefScale",
            "externalDefShowDuration", "externalDefStrata", "externalDefX",
            "externalDefY", "_defensiveIconMigrated",
        }
        local function StripLegacyAuraKeys(modeDb)
            for _, key in ipairs(LEGACY_AURA_KEYS) do
                modeDb[key] = nil
            end
        end
        for _, mode in ipairs({"party", "raid"}) do
            if DF.db[mode] then StripLegacyAuraKeys(DF.db[mode]) end
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    if profile[mode] then StripLegacyAuraKeys(profile[mode]) end
                end
            end
        end


        local ROOT_LEGACY_KEYS = { "buffUseFactory", "debuffUseFactory",
            "defensiveUseFactory", "missingBuffUseFactory", "dispelOverlayUseFactory",
            "adUseFactory" }
        local function StripRootLegacyKeys(root)
            if not root then return end
            for _, key in ipairs(ROOT_LEGACY_KEYS) do root[key] = nil end
        end
        StripRootLegacyKeys(DF.db)
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                StripRootLegacyKeys(profile)
            end
        end










        local RETIRED_ANIM_REMAP = { PULSATE = "DF_PIXEL", CHASE = "DF_ORBIT",
                                     FLASH = "DF_FLASH", PROC = "DF_PROC",
                                     COMET = "NONE", SIDES_ONLY = "NONE",
                                     WIPE = "NONE", RIPPLE = "NONE",
                                     SEGMENT_REVEAL = "NONE" }
        local function remapRetiredAnims(t, seen)
            if type(t) ~= "table" or seen[t] then return end
            seen[t] = true
            for k, v in pairs(t) do
                if type(v) == "string" then
                    if type(k) == "string" and k:sub(-13) == "AnimationType" and RETIRED_ANIM_REMAP[v] then
                        t[k] = RETIRED_ANIM_REMAP[v]
                    end
                elseif type(v) == "table" then
                    remapRetiredAnims(v, seen)
                end
            end
        end
        remapRetiredAnims(DF.db, {})
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                remapRetiredAnims(profile, {})
            end
        end








        local function DropDispelCustomMode(modeDb)



















            if not modeDb._dispelGradientIntensityFoldedV5 then
                if type(modeDb.dispelGradientIntensity) == "number" then
                    modeDb.dispelGradientAlpha = math.min(
                        (modeDb.dispelGradientAlpha or 1) * modeDb.dispelGradientIntensity, 1.0)
                end
                modeDb.dispelGradientIntensity = nil
                modeDb._dispelGradientIntensityFoldedV5 = true
            end
            if modeDb._dispelCustomRemovedV5 then return end
            modeDb.dispelOverlayColorSource = nil
            modeDb.dispelMagicColor = nil
            modeDb.dispelCurseColor = nil
            modeDb.dispelDiseaseColor = nil
            modeDb.dispelPoisonColor = nil
            modeDb.dispelBleedColor = nil
            modeDb._dispelCustomRemovedV5 = true
        end
        for _, mode in ipairs({"party", "raid"}) do
            local modeDb = DF.db[mode]
            if modeDb then
                DropDispelCustomMode(modeDb)
            end
        end
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                for _, mode in ipairs({"party", "raid"}) do
                    if profile[mode] then
                        DropDispelCustomMode(profile[mode])
                    end
                end
            end
        end










        function DF:RunV5LegacyMigrations()
            if not (DandersFramesDB_v2 and DandersFramesDB_v2.profiles) then return end
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                if type(profile) == "table" then
                    for _, mode in ipairs({"party", "raid"}) do
                        local m = profile[mode]
                        if type(m) == "table" then
                            MigrateDispelSourceToEnabled(m)
                            StripLegacyAuraKeys(m)
                            DropDispelCustomMode(m)
                        end
                    end
                    StripRootLegacyKeys(profile)
                    remapRetiredAnims(profile, {})
                end
            end
        end






        local function MigratePersonalContainerPosition(partyDb)
            if not partyDb or partyDb._personalContainerCenterMigrated then return end
            local iconSize = partyDb.personalTargetedSpellSize or 40
            local scale = partyDb.personalTargetedSpellScale or 1.0
            local maxIcons = partyDb.personalTargetedSpellMaxIcons or 5
            local spacing = partyDb.personalTargetedSpellSpacing or 4
            local growthDirection = partyDb.personalTargetedSpellGrowth or "RIGHT"
            local x = partyDb.personalTargetedSpellX or 0
            local y = partyDb.personalTargetedSpellY or -150

            local scaledSize = iconSize * scale
            local scaledSpacing = spacing * scale
            local halfBlock = (maxIcons - 1) / 2 * (scaledSize + scaledSpacing)

            if growthDirection == "RIGHT" then
                partyDb.personalTargetedSpellX = x + halfBlock
            elseif growthDirection == "LEFT" then
                partyDb.personalTargetedSpellX = x - halfBlock
            elseif growthDirection == "UP" then
                partyDb.personalTargetedSpellY = y + halfBlock
            elseif growthDirection == "DOWN" then
                partyDb.personalTargetedSpellY = y - halfBlock

            end
            partyDb._personalContainerCenterMigrated = true
        end
        MigratePersonalContainerPosition(DF.db.party)
        if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
            for _, profile in pairs(DandersFramesDB_v2.profiles) do
                MigratePersonalContainerPosition(profile.party)
            end
        end



        DF:WrapDB()


        if DF.DebugConsole then
            DF.DebugConsole:Init()
        end








        if DF._migrationTrace then
            for _, line in ipairs(DF._migrationTrace) do
                DF:Debug("FILTER", "%s", line)
            end
            DF._migrationTrace = nil
        end




        local globalDB = DF.GetGlobalDB and DF:GetGlobalDB()
        if not globalDB or globalDB.showLoginMessage ~= false then
            print("|cff00ff00DandersFrames|r " .. format(L["v%s loaded. %s/df%s for settings, %s/df help%s for commands."], (DF.VERSION:gsub("^[vV]", "")), "|cffeda55f", "|r", "|cffeda55f", "|r"))
        end










        if DF.InitializeFrames then
            DF:InitializeFrames()
        end






        if DF.MoverBridge then
            DF.MoverBridge:Init()
        end

    elseif event == "PLAYER_LOGIN" then






        




        








        local sub = function(...) DF:RegisterDebugSub(...) end









        sub("help",         "command list", nil, nil, true)
        sub("console",      "open the debug console page", nil, nil, true)
        sub("users",        "group members running DandersFrames", nil, nil, true)
        sub("reset",        "reset the whole profile", nil, nil, true)





        sub("headers",      "secure header state dump, or a /dfheaders subcommand", nil, "[cmd]", true)
        sub("attached",     "foreign frames anchored to ours")
        sub("zorder",       "frame level / strata / alpha map (add a test frame index)", nil, "[index]")
        sub("mousefoci",    "identify the frame under the cursor after 2s")

        sub("auradata",     "live aura data enumeration (add a unit token)", nil, "[unit]")
        sub("dispel",       "dispel overlay state: a unit token, or ids | render", nil, "[unit|cmd]", true)

















        sub("dispelids",    "dispel type-enum and colour probe (also: /dfdispel ids)", nil, nil, true)
        sub("dispeldbg",    "dispel gradient render state (also: /dfdispel render)", nil, nil, true)
        sub("idgate",       "aura latches, slot audit and the latch trail", true)
        sub("adgate",       "Aura Designer placement gate dump", true)
        sub("ppdump",       "missing-buff layout-push dump", true)


        sub("ppbadge",      "force the missing-buff badge to stay visible (geometry probe)", true)
        sub("ownpreview",   "A/B test mode: our own frames (default) vs the global sample provider", true)
        sub("admissing",    "Aura Designer missing-buff trace (add 'mark')", true, "[mark]")
        sub("adpin",        "Aura Designer canvas: every slot's pin vs the live resolver", true)
        sub("cbt",          "colour-by-time curve dump", true, "<spellID>")



        sub("auditspells",  "spell database curation drift check", true)
        sub("exportaudit",  "export category drift check", true)
        sub("overrides",    "active auto-layout overrides")
        sub("localewarn",   "toggle missing-locale-key warnings", true)
        sub("searchdrift",  "settings search: live settings missing from the prebuilt index", true)

        sub("pixelcheck",   "report GUI elements off the device pixel grid", true)
        sub("gapcheck",     "GUI spacing probe (add 'all' or 'clear')", true, "[all|clear]")
        sub("navprobe",     "nav menu row probe", true, "[n]")
        sub("guiwidth",     "GUI width dump", true)
        sub("guiperf",      "count the hook calls a settings change drives", true, "<start|stop|report>")
        sub("tdmirror",     "Text Designer mirror state", true)

        sub("profiler",     "open the profiler UI")
        sub("profile",      "quick profile for N seconds", nil, "<sec>")

        sub("debugfonts",   "font / SharedMedia availability dump")
        sub("debugrested",  "rested indicator state")


        sub("clickcast",    "moved to /df debug cc registration", nil, nil, true)
        sub("casthistory",  "cast history")
        sub("clearhistory", "clear the cast history buffer")


        sub("resetgui",     "reset GUI scale, size and position", nil, nil, true)
        sub("resetconflict", "moved to /df debug cc resetconflict", nil, nil, true)

        sub("test",         "toggle the test frame panel", nil, nil, true)
        sub("testids",      "audit test-pool spell IDs against this client", true)
        sub("hide",         "hide the test frames", nil, nil, true)
        sub("lock",         "lock frame movers (also: unlock, raidlock, raidunlock)", nil, nil, true)
        sub("raidbg",       "toggle raid debug backgrounds", true)
        SLASH_DANDERSFRAMES1 = "/df"
        SLASH_DANDERSFRAMES2 = "/dandersframes"
        SlashCmdList["DANDERSFRAMES"] = function(msg)
            local rawMsg = msg or ""
            msg = msg and msg:lower() or ""









            local dbgWord, dbgRest = rawMsg:match("^%s*[Dd][Ee][Bb][Uu][Gg]%s+(%S+)%s*(.-)%s*$")

            if dbgWord and dbgWord:lower() ~= "on" and dbgWord:lower() ~= "off" then
                local dbgLower = dbgWord:lower()
                local dbgKey = DF.DebugSlashBySub[dbgLower]











                if not dbgKey and not DF.DEBUG_SUB_KNOWN[dbgLower]
                        and not DF._optionsAddonLoaded
                        and DF.EnsureOptionsLoaded and DF:EnsureOptionsLoaded() then
                    dbgKey = DF.DebugSlashBySub[dbgLower]
                end
                if dbgKey and SlashCmdList[dbgKey] then
                    SlashCmdList[dbgKey](dbgRest or "")
                else




                    DF._viaDebug = true
                    SlashCmdList["DANDERSFRAMES"](
                        dbgWord .. ((dbgRest and dbgRest ~= "") and (" " .. dbgRest) or ""))
                    DF._viaDebug = nil
                end
                return
            end














            local bareWord = rawMsg:match("^%s*(%S+)")
            local lw = bareWord and bareWord:lower()
            if lw and lw ~= "debug" and not DF.EVERYDAY_COMMANDS[lw] and not DF._viaDebug then
                if DF.ToggleGUI then DF:ToggleGUI() else DF:Err("GUI not loaded yet.") end
                return
            end







            if lw and DF.DEBUG_SUB_DEV[lw] and not DF:IsDevBuild() then
                if DF.ToggleGUI then DF:ToggleGUI() else DF:Err("GUI not loaded yet.") end
                return
            end

            local firstWord, restRaw = rawMsg:match("^%s*(%S+)%s*(.-)%s*$")
            if firstWord and firstWord:lower() == "clearoverride" then
                if DF.AutoProfilesUI and DF.AutoProfilesUI.ClearOverrideCommand then
                    DF.AutoProfilesUI:ClearOverrideCommand(restRaw ~= "" and restRaw or nil)
                else
                    DF:Say("Auto profiles module not loaded.")
                end
                return
            end





            local zorderArg = msg:match("^zorder%s+(%d+)$")
            if msg == "zorder" or zorderArg then












                local frame
                local function consider(f)
                    if not (f and f:IsShown()) then return end
                    frame = frame or f
                    if f.defensiveFactory then frame = f end
                end
                local wantIdx = tonumber(zorderArg)
                if wantIdx then
                    local pool = (DF.raidTestMode and DF.testRaidFrames) or DF.testPartyFrames
                    local f = pool and pool[wantIdx]
                    if not f then
                        DF:Say("no test frame at index " .. wantIdx .. ".", nil, "WARN")
                        return
                    end
                    frame = f
                else
                    if DF.testMode and DF.testPartyFrames then
                        for i = 0, 4 do consider(DF.testPartyFrames[i]) end
                    end
                    if DF.raidTestMode and DF.testRaidFrames then
                        for i = 1, 40 do consider(DF.testRaidFrames[i]) end
                    end
                    if not frame then
                        for _, f in pairs(DF.unitFrameMap or {}) do consider(f) end
                    end
                end
                if not frame then
                    DF:Say("no shown frame — enable test mode first.", nil, "WARN")
                    return
                end
                local o = DF:Out("Z-Order", "unit " .. tostring(frame.unit)
                    .. (frame.dfIsTestFrame and "  [TEST FRAME]" or "  [live frame]"))
                o:Section("Frame")
                o:Field("level", frame:GetFrameLevel(), "NEUTRAL")
                o:Field("strata", tostring(frame:GetFrameStrata()), "NEUTRAL")



















                local function zLvl(w)
                    if not w or not w.GetFrameLevel then return "-" end
                    local ok, v = pcall(w.GetFrameLevel, w)
                    return ok and tostring(v) or "|cffff4040refused|r"
                end
                local function zStrata(w)
                    if not w or not w.GetFrameStrata then return "-" end
                    local ok, v = pcall(w.GetFrameStrata, w)
                    return ok and tostring(v) or "?"
                end
                o:Section("Bars")
                local base = frame:GetFrameLevel()
                local bdb = DF.GetFrameDB and DF:GetFrameDB(frame)
                local absLvl = DF.ResolveAbsorbBarLevel and DF:ResolveAbsorbBarLevel(frame, bdb)
                local ov = frame.dfDispelOverlay
                for _, e in ipairs({
                    { "healthBar",       frame.healthBar,            3 },
                    { "dfHealAbsorbBar", frame.dfHealAbsorbBar,
                        DF.ResolveHealAbsorbBarLevel
                        and select(2, pcall(function()
                            local v = DF:ResolveHealAbsorbBarLevel(frame, bdb)
                            return v and (v - base)
                        end)) },
                    { "dfAbsorbBar",     frame.dfAbsorbBar,          absLvl and (absLvl - base) },
                    { "absorbOverflow",  frame.absorbOverflowBar,    absLvl and (absLvl - base) },
                    { "dfHealPrediction", frame.dfHealPredictionBar,
                        DF.ResolveHealPredictionBarLevel
                        and select(2, pcall(function()
                            local v = DF:ResolveHealPredictionBarLevel(frame, bdb)
                            return v and (v - base)
                        end)) },



                    { "dispelOverlay",   ov,                         nil },
                    { "dispel gradient", ov and ov.gradient,
                        DF.ResolveDispelGradientLevel and DF:ResolveDispelGradientLevel(0, bdb) },







                    { "overshieldHost", frame.dfOvershieldHost,      13 },
                    { "frame.border",    frame.border,               14 },
                    { "dfPowerBar",      frame.dfPowerBar,
                        DF:ResolveResourceBarLevelOffset(frame, bdb) },
                    { "contentOverlay",  frame.contentOverlay,       25 },
                }) do
                    local nm, w, want = e[1], e[2], e[3]
                    if not w or not w.GetFrameLevel then
                        print(("    %-16s |cff888888(absent)|r"):format(nm))
                    else


                        local ok, lvl, shown, st = pcall(function()
                            return w:GetFrameLevel(), w:IsShown(), w:GetFrameStrata()
                        end)
                        if not ok then
                            print(("    %-16s |cffff4040(read refused)|r"):format(nm))
                        else
                            local off = lvl - base
                            local tag = ""
                            if want and off ~= want then
                                tag = ("  |cffff4040<- EXPECTED +%d|r"):format(want)
                            end
                            if st and st ~= frame:GetFrameStrata() then
                                tag = tag .. ("  |cffff4040strata=%s|r"):format(tostring(st))
                            end
                            print(("    %-16s level=%-4d (+%-3d) shown=%-5s%s")
                                :format(nm, lvl, off, tostring(shown), tag))
                        end
                    end
                end














                print(("  %-10s key=%-5s pick=%-5s fillOK=%-5s fastPath=%-5s session=%-3s predShown=%-5s pred2Shown=%s")
                    :format("Chain",
                        tostring(DF.ChainEndKey and DF.ChainEndKey(frame, bdb)),
                        tostring(frame.dfAbsorbChainPick),
                        tostring(frame.dfAbsorbState and frame.healthBar
                            and frame.dfAbsorbState.healthFillTex == frame.healthBar:GetStatusBarTexture()),
                        tostring(frame.dfAbsorbFastPath), tostring(DF.testSessionId),
                        tostring(frame.dfHealPredictionBar and frame.dfHealPredictionBar:IsShown()),
                        tostring(frame.dfHealPredictionBar2 and frame.dfHealPredictionBar2:IsShown())))







                do
                    local function sv(x)
                        if issecretvalue and issecretvalue(x) then return "secret" end
                        if type(x) == "number" then return string.format("%.0f", x) end
                        return tostring(x)
                    end







                    local function probe(f, bar)
                        if not bar then return "(absent)" end
                        local hbFill = f.healthBar and f.healthBar.GetStatusBarTexture
                            and f.healthBar:GetStatusBarTexture()
                        local pb = f.dfHealPredictionBar
                        local predFill = pb and pb.GetStatusBarTexture and pb:GetStatusBarTexture()
                        local ok, s = pcall(function()
                            local _, rel = bar:GetPoint(1)
                            local which = (rel == hbFill and "fill")
                                or (rel == predFill and "pred")
                                or (rel and "STALE" or "nil")
                            local v = bar:GetValue()
                            local _, mx = bar:GetMinMaxValues()
                            local ft = bar.GetStatusBarTexture and bar:GetStatusBarTexture()
                            local fw = ft and ft:GetWidth() or -1
                            return ("anchor=%-5s val=%s/%s fillW=%s alpha=%.2f shown=%s")
                                :format(which, sv(v), sv(mx), sv(fw),
                                    bar:GetAlpha() or -1, tostring(bar:IsShown()))
                        end)
                        return ok and s or "(read refused)"
                    end
                    print("  Pred      " .. probe(frame, frame.dfHealPredictionBar))
                    print("  Absorb    " .. probe(frame, frame.dfAbsorbBar))
                    if DF.testPartyFrames then
                        for i = 0, 4 do
                            local f = DF.testPartyFrames[i]
                            if f and f ~= frame and f:IsShown() then
                                print(("    party %d pred   %s"):format(i, probe(f, f.dfHealPredictionBar)))
                                print(("    party %d absorb %s"):format(i, probe(f, f.dfAbsorbBar)))
                            end
                        end
                    end
                end

                local rows = {
                    { "buff", frame.buffFactory }, { "debuff", frame.debuffFactory },
                    { "defensive", frame.defensiveFactory },
                }
                for _, row in ipairs(rows) do
                    local name, h = row[1], row[2]
                    if not h then
                        print(("  %-10s |cff888888(no handle)|r"):format(name))
                    else
                        local hf = h.GetFrame and h:GetFrame()
                        local cont = h.backend and h.backend.container
                        local btn = h.buttons and h.buttons[1]
                        print(("  %-10s anchor=%s  container=%s  button1=%s  cfgOffset=%s  strata=%s")
                            :format(name,
                                zLvl(hf),
                                zLvl(cont),
                                zLvl(btn),
                                tostring(h.config and h.config.frameLevelOffset or "nil(->40)"),
                                zStrata(hf)))

                        if btn then
                            for _, k in ipairs({ "dfBorderHost", "dfBorder", "dfCD", "dfBar" }) do
                                local w = btn[k]
                                if w and w.GetFrameLevel then
                                    print(("      .%-14s level=%s"):format(k, zLvl(w)))
                                end
                            end
                        end
                    end
                end






                o:Section("Aura Designer")
                local adStore = frame.dfADFactory
                if not adStore then
                    print("  |cff888888(no AD factory store on this frame)|r")
                else
                    local any = false
                    for _, storeKey in ipairs({ "placed", "fgroups", "dgroups", "healthbar",
                                                "background", "border", "nametext", "healthtext" }) do
                        local t = adStore[storeKey]
                        if t then
                            for id, entry in pairs(t) do
                                local h = entry and entry.handle
                                if h then
                                    any = true
                                    local hf = h.GetFrame and h:GetFrame()
                                    local cont = h.backend and h.backend.container
                                    local btn = h.buttons and h.buttons[1]
                                    print(("  %-9s %-12s anchor=%s  container=%s  button1=%s  cfgOffset=%s  strata=%s")
                                        :format(storeKey, tostring(id):sub(1, 12),
                                            zLvl(hf),
                                            zLvl(cont),
                                            zLvl(btn),
                                            tostring(h.config and h.config.frameLevelOffset or "nil"),
                                            zStrata(hf)))
                                    if btn then
                                        for _, k in ipairs({ "dfBorderHost", "dfBorder", "dfADBorder",
                                                             "dfCD", "dfBar" }) do
                                            local w = btn[k]
                                            if w and w.GetFrameLevel then
                                                print(("      .%-14s level=%s"):format(k, zLvl(w)))
                                            end
                                        end
                                    end








                                    local badge = h.GetBadgeFrame and h:GetBadgeFrame()
                                    if badge and badge.GetFrameLevel then
                                        print(("      .%-14s level=%d  strata=%s"):format("badge",
                                            badge:GetFrameLevel(), tostring(badge:GetFrameStrata())))
                                        local bb = badge.dfADBorder
                                        local bf = bb and ((bb.GetFrameLevel and bb)
                                            or (bb.frame and bb.frame.GetFrameLevel and bb.frame)
                                            or (bb.host and bb.host.GetFrameLevel and bb.host))
                                        if bf then
                                            print(("      .%-14s level=%d  strata=%s"):format(
                                                "badge.dfADBorder", bf:GetFrameLevel(),
                                                tostring(bf:GetFrameStrata())))
                                        end
                                    end
                                end
                            end
                        end
                    end
                    if not any then
                        print("  |cff888888(store present but no live handles)|r")
                    end
                end




                o:Section("Missing Buff")
                local mStrip = frame.missingBuffStrip
                if not mStrip then
                    print("  |cff888888(no strip on this frame)|r")
                else
                    print(("  %-10s level=%d  shown=%s")
                        :format("strip", mStrip:GetFrameLevel(), tostring(mStrip:IsShown())))


                    local cells = frame.missingFactory
                    if type(cells) == "table" then
                        for key, h in pairs(cells) do
                            local hf = h and h.GetFrame and h:GetFrame()
                            local badge = h and h.GetBadgeFrame and h:GetBadgeFrame()
                            print(("    %-12s anchor=%s  badge=%s  cfgOffset=%s")
                                :format(tostring(key):sub(1, 12),
                                    zLvl(hf),
                                    badge and tostring(badge:GetFrameLevel()) or "-",
                                    tostring(h and h.config and h.config.frameLevelOffset or "nil(->40)")))
                            local bw = badge and badge.dfBorder
                            if bw and bw.GetFrameLevel then
                                print(("      .%-14s level=%d"):format("dfBorder", bw:GetFrameLevel()))
                            end
                        end
                    end
                end



                o:Section("Configured")
                local zdb = DF.GetDB and DF:GetDB()
                o:Field("defensiveIconFrameLevel", tostring(zdb and zdb.defensiveIconFrameLevel), "NEUTRAL")
                o:Field("missingBuffIconFrameLevel", tostring(zdb and zdb.missingBuffIconFrameLevel), "NEUTRAL")




                local zad = DF.ResolveAuraDesigner and DF:ResolveAuraDesigner(frame)
                local zdef = zad and zad.defaults
                o:Field("AD indicatorFrameLevel", tostring(zdef and zdef.indicatorFrameLevel), "NEUTRAL")
                o:Field("AD indicatorFrameStrata", tostring(zdef and zdef.indicatorFrameStrata), "NEUTRAL")









                local function A(v)
                    if type(v) ~= "number" then return "-" end
                    return string.format("%.2f", v)
                end
                o:Section("Alpha")
                o:Field("frame", A(frame:GetAlpha()), "NEUTRAL")
                o:Field("dfInRange", tostring(frame.dfInRange), "NEUTRAL")
                o:Field("dfIsDead", tostring(frame.dfIsDead), "NEUTRAL")
                o:Field("oorEnabled", tostring(zdb and zdb.oorEnabled), "NEUTRAL")
                o:Field("testShowOutOfRange", tostring(zdb and zdb.testShowOutOfRange), "NEUTRAL")
                o:Field("rangeFadeAlpha", tostring(zdb and zdb.rangeFadeAlpha), "NEUTRAL")
                o:Field("oorDefensiveIconAlpha", tostring(zdb and zdb.oorDefensiveIconAlpha), "NEUTRAL")
                o:Field("oorAuraDesignerAlpha", tostring(zdb and zdb.oorAuraDesignerAlpha), "NEUTRAL")
                for _, r in ipairs(rows) do
                    local h = r[2]
                    local rf = h and h.GetFrame and h:GetFrame()
                    if rf then o:Field(r[1] .. " row", A(rf:GetAlpha()), "NEUTRAL") end
                end
                if frame.missingBuffStrip then
                    o:Field("missingBuff strip", A(frame.missingBuffStrip:GetAlpha()), "NEUTRAL")
                end
                local adN = 0
                if DF.ForEachAuraDesignerAlphaHost then
                    DF:ForEachAuraDesignerAlphaHost(frame, function(host, base)
                        adN = adN + 1
                        o:Field("AD host " .. adN,
                            A(host:GetAlpha()) .. "  (base " .. A(base) .. ")", "NEUTRAL")
                    end)
                end
                if adN == 0 then



                    o:Field("AD hosts", "NONE WALKED (dfADFactory="
                        .. tostring(frame.dfADFactory ~= nil) .. ")", "WARN")








                    local adStore = frame.dfADFactory
                    if adStore then
                        local ver = DF.auraLayoutVersion or 0
                        o:Field("AD layoutVersion", tostring(ver), "NEUTRAL")
                        for _, bucket in pairs(adStore) do
                            if type(bucket) == "table" then
                                for id, entry in pairs(bucket) do
                                    local h = type(entry) == "table" and entry.handle
                                    if h then
                                        local okH, host = pcall(function()
                                            return h.GetAlphaHost and h:GetAlphaHost() or nil
                                        end)
                                        local okA, alpha
                                        if okH and host then okA, alpha = pcall(host.GetAlpha, host) end
                                        o:Field("  entry " .. tostring(id),
                                            ("deniedVer=%s  host=%s  alpha=%s"):format(
                                                tostring(h._dfAlphaHostDeniedVer),
                                                okH and (host and "yes" or "NIL") or "refused",
                                                okA and A(alpha) or "-"),
                                            (h._dfAlphaHostDeniedVer == ver) and "WARN" or "NEUTRAL")
                                    end
                                end
                            end
                        end
                    end
                end









                if DF.UpdateAuraDesignerAppearance and DF.ForEachAuraDesignerAlphaHost then
                    local before, after = {}, {}
                    DF:ForEachAuraDesignerAlphaHost(frame, function(h) before[#before + 1] = h:GetAlpha() end)
                    DF:UpdateAuraDesignerAppearance(frame)
                    DF:ForEachAuraDesignerAlphaHost(frame, function(h)
                        after[#after + 1] = h:GetAlpha()



                        local p, chain, hops = h:GetParent(), "", 0
                        while p and hops < 4 do
                            chain = chain .. "<-" .. tostring(p:GetFrameLevel())
                            p, hops = p:GetParent(), hops + 1
                        end
                        o:Field("AD host parents", tostring(h:GetFrameLevel()) .. chain, "NEUTRAL")
                    end)
                    for i = 1, #before do
                        o:Field("AD host " .. i .. " re-applied",
                            A(before[i]) .. "  ->  " .. A(after[i]),
                            (before[i] ~= after[i]) and "GOOD" or "WARN")
                    end
                end






                if DF.testMode or DF.raidTestMode then
                    o:Section("Alpha per test frame")
                    local function line(f, label)
                        if not (f and f:IsShown()) then return end
                        local defRow = f.defensiveFactory and f.defensiveFactory.GetFrame
                            and f.defensiveFactory:GetFrame()
                        local ad = "-"
                        if DF.ForEachAuraDesignerAlphaHost then
                            DF:ForEachAuraDesignerAlphaHost(f, function(host)
                                ad = (ad == "-") and A(host:GetAlpha())
                                    or (ad .. "/" .. A(host:GetAlpha()))
                            end)
                        end






                        local buffRow = f.buffFactory and f.buffFactory.GetFrame
                            and f.buffFactory:GetFrame()
                        local debuffRow = f.debuffFactory and f.debuffFactory.GetFrame
                            and f.debuffFactory:GetFrame()
                        o:Field(label, string.format(
                            "inRange=%-5s frame=%s  buff=%s  debuff=%s  def=%s  AD=%s",
                            tostring(f.dfInRange), A(f:GetAlpha()),
                            buffRow and A(buffRow:GetAlpha()) or "-",
                            debuffRow and A(debuffRow:GetAlpha()) or "-",
                            defRow and A(defRow:GetAlpha()) or "-", ad), "NEUTRAL")
                    end
                    if DF.testMode and DF.testPartyFrames then
                        for i = 0, 4 do line(DF.testPartyFrames[i], "party " .. i) end
                    end
                    if DF.raidTestMode and DF.testRaidFrames then
                        for i = 1, 10 do line(DF.testRaidFrames[i], "raid " .. i) end
                    end
                end
                return
            end
            if msg == "unlock" then
                if DF.UnlockFrames then DF:UnlockFrames() end
            elseif msg == "lock" then
                if DF.LockFrames then DF:LockFrames() end
            elseif msg == "raidunlock" then





                if DF.AutoProfilesUI and DF.AutoProfilesUI.IsLayoutActive and DF.AutoProfilesUI:IsLayoutActive() then
                    local name = DF.AutoProfilesUI.GetActiveLayoutName and DF.AutoProfilesUI:GetActiveLayoutName()
                    DF:Say(string.format(L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."], name or "?"))
                elseif DF.UnlockRaidFrames then
                    DF:UnlockRaidFrames()
                end
            elseif msg == "raidlock" then
                if DF.LockRaidFrames then DF:LockRaidFrames() end
            elseif msg == "reset" then
                DF:ResetFullProfile()
            elseif msg == "resetgui" then





                local wd = (DF.GUI and DF.GUI.WindowDefaults) or { width = 700, height = 600 }
                local ws = DF:GetWindowState()
                ws.scale = 1.0
                ws.width = wd.width
                ws.height = wd.height
                ws.point = nil
                ws.relPoint = nil
                ws.x = nil
                ws.y = nil
                if DF.GUIFrame then
                    DF.GUIFrame:ClearAllPoints()
                    DF.GUIFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
                    DF.GUIFrame:SetSize(wd.width, wd.height)
                    DF.GUIFrame:SetScale(1.0)
                    if DF.GUI and DF.GUI.ScaleSlider then
                        DF.GUI.ScaleSlider:SetValue(1.0)
                    end
                    DF.GUIFrame:Show()





                    if DF.GUI then
                        if DF.GUI.SelectedMode == "clicks" then
                            if DF.ClickCast and DF.ClickCast.RefreshSpellGrid then
                                DF.ClickCast:RefreshSpellGrid(true)
                            end
                        elseif DF.GUI.RefreshCurrentPage then
                            DF.GUI:RefreshCurrentPage()
                        end
                    end
                end
                DF:Say(L["GUI reset to default size, scale, and position."])
            elseif msg == "pixelcheck" then



                if DF.GUI and DF.GUI.PixelCheck then
                    DF.GUI.PixelCheck()
                else
                    DF:Say("GUI module not loaded.")
                end
            elseif msg == "gapcheck" or msg == "gapcheck all" or msg == "gapcheck clear" then





                if DF.GUI and DF.GUI.GapCheck then
                    DF.GUI.GapCheck(msg:match("^gapcheck%s+(%a+)$"))
                else
                    DF:Say("GUI module not loaded.")
                end
            elseif msg == "searchdrift" then


                if DF.Search and DF.Search.ReportPrebuiltDrift then
                    DF.Search:ReportPrebuiltDrift()
                else
                    DF:Say("Settings window not loaded -- open /df first.")
                end
            elseif msg == "navprobe" or msg:match("^navprobe%s+%d+$") then



                if DF.GUI and DF.GUI.NavProbe then
                    DF.GUI.NavProbe(tonumber(msg:match("(%d+)$")))
                else
                    DF:Say("GUI module not loaded.")
                end
            elseif msg == "guiperf" or msg:match("^guiperf%s+%a+$") then



                if DF.GUIPerf then
                    DF:GUIPerf(msg:match("^guiperf%s+(%a+)$"))
                else
                    DF:Say("GUI module not loaded.")
                end
            elseif msg == "overrides" then
                if DF.AutoProfilesUI and DF.AutoProfilesUI.PrintOverrides then
                    DF.AutoProfilesUI:PrintOverrides()
                else
                    DF:Say("Auto profiles module not loaded.")
                end
            elseif msg == "help" then


                local o = DF:Out("Commands")
                local C = DF.OUT.CMD
                local function cmd(text, desc, status)
                    o:Item(C .. text .. "|r", desc, status)
                end
                cmd("/df", L["open settings"])
                cmd("/df lock|r / " .. C .. "unlock", L["lock/unlock party frames"])
                cmd("/df raidlock|r / " .. C .. "raidunlock", L["lock/unlock raid frames"])
                cmd("/df test", L["toggle the test mode panel"])
                if DF.UnitFrames then cmd("/df test units", L["toggle the unit frames test mode panel"]) end
                cmd("/df hide", L["hide test frames"])
                cmd("/df users", L["show DandersFrames users in your group"])
                cmd("/df clearoverride <key|all>", L["clear stuck auto-layout overrides"])
                cmd("/df resetgui", L["reset settings window size/position"])

                cmd("/df reset", L["reset party + raid profiles to defaults"], "BAD")
                cmd("/df console", L["open the debug console page"])
                cmd("/df debug", L["list debug commands (on/off toggles debug logging)"])



            elseif msg == "test" then



                if DF.EnsureOptionsLoaded and not DF:EnsureOptionsLoaded() then return end
                if DF.ToggleTestPanel then DF:ToggleTestPanel() end
            elseif msg == "test units" then


                if not DF.UnitFrames then
                    DF:Say(L["Unit Frames is not loaded."])
                    return
                end
                if DF.EnsureOptionsLoaded and not DF:EnsureOptionsLoaded() then return end
                local UFO = DF.GUI and DF.GUI.UnitFrameOptions
                if UFO and UFO.ToggleTestPopup then UFO.ToggleTestPopup() end
            elseif msg == "hide" then
                if DF.HideTestFrames then DF:HideTestFrames() end
            elseif msg == "debug" then





                local dev = DF:IsDevBuild()
                local o = DF:Out(L["debug commands"], dev and ("(" .. L["dev build"] .. ")") or nil)
                o:Field(L["Debug logging"],
                    DF.OUT.CMD .. "/df debug on|r / " .. DF.OUT.CMD .. "/df debug off|r")
                o:Field(L["console page"], DF.OUT.CMD .. "/df console|r")









                local byGroup = {}
                local function bucket(isDev, key, name, desc)
                    local g = DF.DEBUG_GROUP_OF[key or ""] or "other"
                    byGroup[isDev] = byGroup[isDev] or {}
                    byGroup[isDev][g] = byGroup[isDev][g] or {}
                    table.insert(byGroup[isDev][g], { name = name, desc = desc })
                end
                for _, e in ipairs(DF.DebugCommands) do
                    local key = e.sub or (e.cmds[1] or ""):match("^/(.+)$")
                    bucket(not not e.dev, key,
                        e.sub and DF:CmdPath(e.sub) or table.concat(e.cmds, " "), e.desc)
                end
                for _, e in ipairs(DF.DebugSubCommands) do
                    if not e.hidden then
                        bucket(not not e.dev, e.cmd,
                            DF:CmdPath(e.cmd) .. (e.args and (" " .. e.args) or ""), e.desc)
                    end
                end

                local function printSection(isDev, heading)
                    local groups = byGroup[isDev]
                    if not groups then return end
                    o:Section(heading)
                    for _, g in ipairs(DF.DEBUG_GROUP_ORDER) do
                        local rows = groups[g]
                        if rows then









                            o:Line(DF.DEBUG_GROUP_NAMES[g], "NEUTRAL")
                            for _, r in ipairs(rows) do

                                o:Item(DF.OUT.CMD .. r.name .. "|r", r.desc)
                            end
                        end
                    end
                end
                printSection(false, L["Support / diagnostics"])
                if dev then printSection(true, L["Dev tools (alpha/beta builds only)"]) end
            elseif msg == "debug on" or msg == "debug off" then
                local newState = msg == "debug on"


                if not DF.DebugConsole then
                    DF:Err(L["Debug console module not loaded."])
                    return
                end
                DF.DebugConsole:SetEnabled(newState)
                DF:Say(format(L["Debug logging %s"], newState and L["enabled"] or L["disabled"]))
            elseif msg == "users" then
                if DF.VersionCheck then DF.VersionCheck:PrintUsers() end
            elseif msg == "console" then

                if not DF.GUIFrame then
                    DF:ToggleGUI()
                elseif not DF.GUIFrame:IsShown() then
                    DF:ToggleGUI()
                end
                if DF.GUI and DF.GUI.SelectTab then
                    DF.GUI.SelectTab("debug_console")
                end
            elseif msg == "debugrested" then
                if DF.DebugRestedIndicator then
                    DF:DebugRestedIndicator()
                end
            elseif msg == "auradata" then



                DF:DebugAuraFilters("player")
            elseif msg == "ppdump" then


                if DF.AuraContainer and DF.AuraContainer.DebugDumpPP then DF.AuraContainer.DebugDumpPP() end
            elseif msg == "adpin" then





                local AD = DF.AuraDesigner
                if AD and AD.DebugDumpCanvasPins then
                    AD.DebugDumpCanvasPins()
                else
                    DF:Say("Aura Designer canvas not loaded — open the Aura Designer first")
                end
            elseif msg == "ownpreview" then



                if DF.AuraContainer and DF.AuraContainer.ToggleOwnPreview then DF.AuraContainer.ToggleOwnPreview() end
            elseif msg == "ppbadge" then


                if DF.AuraContainer and DF.AuraContainer.ToggleBadgeParkDebug then DF.AuraContainer.ToggleBadgeParkDebug() end
            elseif msg == "cbt" or msg:match("^cbt%s+%d") then





                if DF.DebugDumpColorByTime then DF:DebugDumpColorByTime(tonumber(msg:match("(%d+)"))) end
            elseif msg == "guiwidth" then



                if DF.GUI and DF.GUI.DebugDumpWidths then DF.GUI:DebugDumpWidths() end
            elseif msg == "idgate" or msg:match("^idgate%s") then


                if DF.AuraContainer and DF.AuraContainer.DebugDumpIdentityGate then
                    DF.AuraContainer.DebugDumpIdentityGate()
                end
            elseif msg == "dispelcap" then




                if DF.DebugDispelCapability then DF:DebugDispelCapability() end
            elseif msg == "adalpha" or msg:match("^adalpha%s") then






                local unit = msg:match("^adalpha%s+(%S+)$")
                if DF.DebugADAlphaHosts then DF:DebugADAlphaHosts(unit) end
            elseif msg == "adgate" then



                if DF.AuraDesigner and DF.AuraDesigner.Factory
                    and DF.AuraDesigner.Factory.DebugDumpADGate then
                    DF.AuraDesigner.Factory:DebugDumpADGate()
                end
            elseif msg == "dispelids" then





                local o = DF:Out("Dispel IDs", "colour probe")
                DF._dispelTypeEnum = nil
                local E = DF.FindDispelTypeEnum and DF:FindDispelTypeEnum()
                if E then
                    o:Section("Enum." .. tostring(DF._dispelTypeEnumName))
                    for name, val in pairs(E) do
                        o:Field(tostring(name), tostring(val))
                    end
                else

                    o:Line("no Enum table with Magic/Curse/Disease/Poison found", "bad")
                end
                o:Section("Border style enums")
                local function dumpEnum(label, t)
                    if type(t) == "table" then
                        local parts = {}
                        for k, v in pairs(t) do parts[#parts + 1] = tostring(k) .. "=" .. tostring(v) end
                        o:Field(label, table.concat(parts, "  "))
                    else
                        o:Field(label, "nil", "neutral")
                    end
                end
                dumpEnum("Enum.CustomAuraButtonBorderStyle", Enum and Enum.CustomAuraButtonBorderStyle)
                dumpEnum("AuraButtonBorderStyle (legacy global)", _G.AuraButtonBorderStyle)
                if DF.InvalidateDispelColorCurve then DF:InvalidateDispelColorCurve() end
                o:Section("Shared builders")
                local curve = DF.GetDispelColorCurve and DF:GetDispelColorCurve()
                o:Field("curve built", curve and "yes" or "no", curve and "good" or "bad")
                local map = DF.GetDispelColorMap and DF:GetDispelColorMap()
                o:Field("colour map built", map and "yes" or "no", map and "good" or "bad")
                local hasDTC = C_UnitAuras and C_UnitAuras.GetAuraDispelTypeColor ~= nil
                o:Field("GetAuraDispelTypeColor", hasDTC and "present" or "absent",
                    hasDTC and "good" or "warn")



                local be = DF._dispelBindErr
                o:Section("Overlay binds")
                if be then
                    for site, res in pairs(be) do
                        o:Field(tostring(site), tostring(res), res == "ok" and "good" or "bad")
                    end
                else
                    o:Line("no attempts recorded - no dispellable aura styled since reload?", "neutral")
                end
            elseif msg == "admissing" then

                if DF.DebugADMissing then DF:DebugADMissing() end
            elseif msg == "admissing mark" then

                if DF.DebugADMissingMark then DF:DebugADMissingMark() end
            elseif msg == "tdmirror" then

                if DF.DebugTDMirror then DF:DebugTDMirror() end
            elseif msg == "debugfonts" then

                local o = DF:Out("Fonts")
                local LSM = DF.GetLSM and DF.GetLSM()
                if LSM then
                    local total = #LSM:List("font")
                    local available = 0
                    for _ in pairs(DF:GetFontList()) do available = available + 1 end
                    o:Field("Total in SharedMedia", total)
                    o:Field("Available in DandersFrames", available)
                else


                    o:Line("LibSharedMedia not available", "warn")
                end
            elseif msg:match("^auradata ") then
                local unit = msg:match("^auradata (.+)")
                DF:DebugAuraFilters(unit)
            elseif msg == "clickcast" then



                if SlashCmdList["DFCCREGISTRATION"] then
                    SlashCmdList["DFCCREGISTRATION"]()
                else
                    DF:Err("Click-casting module not loaded")
                end
            elseif msg == "dispel" or msg:match("^dispel ") then


                local arg = msg:match("^dispel (.+)")
                if SlashCmdList["DFDISPEL"] then
                    SlashCmdList["DFDISPEL"](arg or "")
                else
                    DF:Err("Dispel debug not loaded")
                end
            elseif msg == "resetconflict" then

                if SlashCmdList["DFCCRESETCONFLICT"] then
                    SlashCmdList["DFCCRESETCONFLICT"]()
                else
                    DF:Err("Click-casting module not loaded")
                end
            elseif msg == "casthistory" then

                if DF.ShowCastHistory then
                    DF:ShowCastHistory()
                else
                    DF:Err("Cast history not available")
                end
            elseif msg == "clearhistory" then

                if DF.ClearCastHistory then
                    DF:ClearCastHistory()
                else
                    DF:Err("Cast history not available")
                end
            elseif msg == "headers" or msg:match("^headers ") then



                local arg = msg:match("^headers (.+)")
                if arg then
                    if SlashCmdList["DFHEADERS"] then
                        SlashCmdList["DFHEADERS"](arg)
                    else
                        DF:Err("Header tool not loaded")
                    end
                elseif DF.DumpHeaderInfo then
                    DF:DumpHeaderInfo()
                else
                    DF:Err("Header info not available")
                end
            elseif msg == "attached" then




                if DF.EnsureOptionsLoaded and not DF:EnsureOptionsLoaded() then return end
                if DF.ScanFrameAttachments then
                    DF:ScanFrameAttachments()
                else
                    DF:Err("Attachment scan not available")
                end
            elseif msg == "raidbg" then

                if DF.ToggleRaidDebugBackgrounds then
                    DF:ToggleRaidDebugBackgrounds()
                else
                    DF:Err("Raid debug not available")
                end
            elseif msg == "exportaudit" then



                if DF.EnsureOptionsLoaded and not DF:EnsureOptionsLoaded() then return end
                if DF.AuditExportCategories then
                    DF:AuditExportCategories()
                end
            elseif msg == "auditspells" then


                if DF.FilterRegistry and DF.FilterRegistry.AuditSpellData then
                    DF.FilterRegistry:AuditSpellData()
                else
                    DF:Err("Filter Registry not available")
                end
            elseif msg == "testids" then






                if DF.EnsureOptionsLoaded and not DF:EnsureOptionsLoaded() then return end
                if not DF.TestData then DF:Err("test data unavailable") return end
                local dump = {}
                local o = DF:Out("Test IDs", "spell-ID audit")
                for _, poolName in ipairs({ "buffs", "debuffs" }) do
                    o:Section(poolName, #(DF.TestData[poolName] or {}))
                    for i, e in ipairs(DF.TestData[poolName] or {}) do
                        local stored = "-"
                        if e.spellID then
                            local ok, nm = pcall(C_Spell.GetSpellName, e.spellID)
                            stored = e.spellID .. " -> " .. tostring(ok and nm or "ERR")
                        end
                        local byName = "-"
                        local ok2, info = pcall(C_Spell.GetSpellInfo, e.name)
                        if ok2 and type(info) == "table" and info.spellID then
                            byName = tostring(info.spellID) .. " (" .. tostring(info.name) .. ")"
                        end
                        local line = ("%s | %d. %s | stored: %s | byName: %s"):format(poolName, i, e.name, stored, byName)


                        o:Item(i .. ". " .. e.name,
                            ("stored: %s | byName: %s"):format(stored, byName),
                            stored:match("ERR") and "bad" or nil)
                        dump[#dump + 1] = line
                    end
                end
                if DandersFramesDB_v2 then
                    DandersFramesDB_v2.testIDsDump = dump
                    DF:Say("dump saved — /reload to flush it to disk.")
                end
            elseif msg == "mousefoci" then


                DF:Say("hover the target for 2 seconds...")
                C_Timer.After(2, function()
                    local foci = GetMouseFoci and GetMouseFoci() or {}
                    DF:Out("Mouse Foci", #foci .. " frame(s) under the cursor")
                    for i, f in ipairs(foci) do
                        local name = "?"
                        pcall(function() name = f:GetName() or "(anon)" end)
                        local ftype = "?"
                        pcall(function() ftype = f:GetObjectType() end)
                        local motion, level = "?", "?"
                        pcall(function() motion = tostring(f:IsMouseMotionEnabled()) end)
                        pcall(function() level = tostring(f:GetFrameLevel()) end)
                        local isTip = ""
                        pcall(function()
                            if f._name or f._spellID then isTip = " " .. DF.OUT.NEUTRAL .. "(test tip: " .. tostring(f._name) .. ")|r" end
                        end)
                        print(("  %d. %s (%s) motion=%s level=%s%s"):format(i, name, ftype, motion, level, isTip))
                    end
                end)
            elseif msg == "dispeldbg" then




                local o = DF:Out("Dispel Render", "gradient state")
                local function num(v)
                    if v == nil then return "nil" end
                    if issecretvalue and issecretvalue(v) then return "SECRET" end
                    if type(v) == "number" then return string.format("%.1f", v) end
                    return tostring(v)
                end







                local function tryv(fn, ...)
                    if type(fn) ~= "function" then return nil end
                    local ok, a, b = pcall(fn, ...)
                    if ok then return a, b end
                    return nil
                end




                local function dumpBar(tag, bar, hostFrame)
                    if not bar then o:Line(("%s: ABSENT"):format(tag), "bad") return end
                    local mn, mx, val, w, h, pw, lvl, blend, alpha, shown, orient, rev
                    pcall(function() mn, mx = bar:GetMinMaxValues() end)
                    pcall(function() val = bar:GetValue() end)
                    pcall(function() w, h = bar:GetSize() end)
                    pcall(function() lvl = bar:GetFrameLevel() end)
                    pcall(function() orient = bar:GetOrientation() end)
                    pcall(function() rev = bar:GetReverseFill() end)
                    pcall(function()
                        local t = bar.GetStatusBarTexture and bar:GetStatusBarTexture()
                        if t then blend = t:GetBlendMode(); alpha = t:GetAlpha(); shown = t:IsShown() end
                    end)
                    pcall(function() if hostFrame and hostFrame.healthBar then pw = hostFrame.healthBar:GetWidth() end end)

                    local barShown; pcall(function() barShown = bar:IsShown() end)
                    o:Line(("%s: shown=%s rect=%sx%s (hb w=%s) val=%s/%s-%s orient=%s rev=%s blend=%s texAlpha=%s texShown=%s lvl=%s"):format(
                        tag, num(barShown), num(w), num(h), num(pw), num(val), num(mn), num(mx),
                        num(orient), num(rev), num(blend), num(alpha), num(shown), num(lvl)))
                end
                local function dumpTex(tag, tex)
                    if not tex then o:Line(("%s: ABSENT"):format(tag), "bad") return end
                    local w, h, blend, alpha, shown, layer, sub
                    pcall(function() w, h = tex:GetSize() end)
                    pcall(function() blend = tex:GetBlendMode() end)
                    pcall(function() alpha = tex:GetAlpha() end)
                    pcall(function() shown = tex:IsShown() end)
                    pcall(function() layer, sub = tex:GetDrawLayer() end)






                    o:Line(("%s: shown=%s rect=%sx%s blend=%s alpha=%s layer=%s/%s"):format(
                        tag, num(shown), num(w), num(h), num(blend), num(alpha), num(layer), num(sub)))
                end
                local function dumpFrame(frame, label)
                    if not frame then return end
                    local db2 = DF:GetFrameDB(frame)
                    o:Section(label)
                    o:Line(("style=%s onCur=%s hbLvl=%s frameLvl=%s"):format(
                        tostring(db2 and db2.dispelGradientStyle),
                        tostring(db2 and db2.dispelGradientOnCurrentHealth),
                        frame.healthBar and tostring(frame.healthBar:GetFrameLevel()) or "?",
                        tostring(frame:GetFrameLevel())), "neutral")
                    local legacy = frame.dfDispelOverlay
                    if legacy then
                        o:Line(("legacy overlay shown=%s lvl=%s tracks=%s"):format(
                            tostring(legacy:IsShown()), tostring(legacy:GetFrameLevel()),
                            tostring(legacy.gradientTracksHealth)))
                        dumpBar("legacy.gradient", legacy.gradient, frame)
                    end
                    local hnd = frame.dispelFactory
                    local slots = hnd and hnd.GetOverlaySlots and hnd:GetOverlaySlots()
                    if slots then










                        o:Line(("factory styledVer=%s (cur=%s) styledGen=%s (cur=%s) cfgAlpha=%s resolved=%s"):format(
                            tostring(frame.dfDispelFactoryVersion), tostring(DF.auraLayoutVersion),
                            tostring(frame.dfDispelStyledGen), tostring(hnd and hnd._gen),
                            tostring(db2 and db2.dispelGradientAlpha),
                            tostring(db2 and DF.ResolveDispelGradientAlpha and DF:ResolveDispelGradientAlpha(db2))))
                        for key, btn in pairs(slots) do

















                            local nCar = btn._dfDispelCarriers and #btn._dfDispelCarriers
                            o:Line(("slot[%s] styleErr=%s bind=%s carriers=%s"):format(
                                tostring(key), tostring(btn._dfDispelStyleErr),
                                tostring(btn._dfDispelBindRes or "never recorded"),
                                nCar and tostring(nCar) or "NONE (init did not finish)"),
                                nCar and "neutral" or "bad")








                            if btn._dfDispelInitErr then
                                o:Line(("slot[%s] INIT REFUSED AT BIRTH: %s"):format(
                                    tostring(key), tostring(btn._dfDispelInitErr)), "bad")
                            end
                            local dRoles = btn._dfDispelRoles
                            if dRoles then
                                local want = {}
                                if dRoles.gradient then want[#want + 1] = "gradient=" .. tostring(dRoles.gradient) end
                                if dRoles.border then want[#want + 1] = "border" end
                                if dRoles.edges then want[#want + 1] = "edges" end
                                if dRoles.badge then want[#want + 1] = "badge" end
                                o:Line(("slot[%s] declares: %s"):format(tostring(key),
                                    #want > 0 and table.concat(want, " ") or "(nothing)"))
                            else
                                o:Line(("slot[%s] declares: NOTHING RECORDED — secure init never reached its roles stamp"):format(
                                    tostring(key)), "bad")
                            end
                            local okSlot = true
                            do
                                local wdg = btn.dfDispelWidget
                                if wdg then



                                    local wShown = tryv(wdg.IsShown, wdg)
                                    local wLvl   = tryv(wdg.GetFrameLevel, wdg)
                                    if wShown == nil and wLvl == nil then okSlot = false end
                                    o:Line(("slot[%s] widget shown=%s lvl=%s tracks=%s"):format(
                                        tostring(key), num(wShown), num(wLvl),
                                        tostring(wdg.gradientTracksHealth)))
                                    dumpBar("slot.gradient", wdg.gradient, frame)
                                    dumpTex("slot.nativeGradient", wdg.nativeGradient)
                                    local ng = wdg.nativeGradient







                                    do
                                        local nPts = ng and tryv(ng.GetNumPoints, ng)
                                        local _, relTo
                                        if ng then _, relTo = tryv(ng.GetPoint, ng, 1) end
                                        local healthFill = frame.healthBar
                                            and tryv(frame.healthBar.GetStatusBarTexture, frame.healthBar)
                                        local relName = "?"
                                        if not ng then relName = "NO CARRIER"
                                        elseif relTo == btn then relName = "btn"
                                        elseif relTo == wdg.gradient then relName = "gradRect"
                                        elseif healthFill and relTo == healthFill then relName = "healthFill"
                                        elseif relTo == wdg then relName = "widget"
                                        elseif relTo == nil then relName = "nil/refused" end




                                        local dimA = wdg.nativeGradientDim
                                            and tryv(wdg.nativeGradientDim.GetAlpha, wdg.nativeGradientDim)
                                        local ringA = btn.dfDispelRingDim
                                            and tryv(btn.dfDispelRingDim.GetAlpha, btn.dfDispelRingDim)
                                        local badgeA = btn.dfDispelBadgeDim
                                            and tryv(btn.dfDispelBadgeDim.GetAlpha, btn.dfDispelBadgeDim)
                                        o:Line(("slot[%s] carrier points=%s rel=%s gradDim=%s ringDim=%s badgeDim=%s"):format(
                                            tostring(key), tostring(nPts), relName,
                                            num(dimA), num(ringA), num(badgeA)),
                                            ng and "neutral" or "bad")
                                    end
                                end






                                local dR = btn._dfDispelRoles
                                if not dR or dR.border then
                                    dumpTex("slot[" .. tostring(key) .. "].ring", btn.dfDispelRing)
                                end


                                if not dR or dR.edges then
                                    local et = btn.dfDispelEdgeTex
                                    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
                                        dumpTex("slot[" .. tostring(key) .. "].edge" .. side,
                                            type(et) == "table" and et[side] or nil)
                                    end
                                end
                            end
                            if not okSlot then
                                o:Line(("slot[%s] widget reads REFUSED (auras secret) — every DF-owned field above is still valid, including bind=, carriers=, declares= and rel=NO CARRIER; only values read OFF the slot widgets degrade, and those need an out-of-combat run"):format(
                                    tostring(key)), "neutral")
                            end
                        end
                    end

                    dumpBar("healPrediction", frame.dfHealPredictionBar, frame)
                    dumpBar("absorb", frame.dfAbsorbBar, frame)
                end

                if DF.IterateAllFrames then
                    DF:IterateAllFrames(function(f)
                        if f and f:IsShown() and (f.dfDispelOverlay or f.dispelFactory or f.dispelIconRow) then
                            dumpFrame(f, tostring(f.unit))
                        end
                    end)
                end
                if DF.testPartyFrames then
                    for i = 0, 4 do
                        local f = DF.testPartyFrames[i]
                        if f and f:IsShown() then dumpFrame(f, "test" .. i) end
                    end
                end
            elseif msg == "localewarn" then

                DF:SetLocaleWarnings(not DF.localeWarningsEnabled)


                DF:Say("Locale warnings for this session",
                    DF.localeWarningsEnabled and "enabled" or "disabled",
                    DF.localeWarningsEnabled and "GOOD" or "NEUTRAL")
            elseif msg == "profiler" then

                if DF.Profiler then
                    DF.Profiler:ToggleUI()
                else
                    DF:Err("Profiler not loaded")
                end
            elseif msg == "profiler hook" then

                if not DandersFramesDB_v2 then DandersFramesDB_v2 = {} end
                local newState = not DandersFramesDB_v2.profilerOnUpdateHook
                DandersFramesDB_v2.profilerOnUpdateHook = newState
                if newState then
                    DF:Say("Profiler OnUpdate hook |cff00ff00ENABLED|r. Type |cffeda55f/rl|r to apply.")
                else
                    DF:Say("Profiler OnUpdate hook |cffff9900DISABLED|r. Type |cffeda55f/rl|r to apply.")
                end
            elseif msg == "profile" or msg:match("^profile %d") then

                if DF.Profiler then
                    local duration = tonumber(msg:match("(%d+)")) or 10
                    DF.Profiler:QuickProfile(duration)
                else
                    DF:Err("Profiler not loaded")
                end
            else



                if DF.ToggleGUI then
                    DF:ToggleGUI()
                else
                    DF:Err("GUI not loaded yet.")
                end
            end
        end
        





        SLASH_DFRL1 = "/rl"
        SlashCmdList["DFRL"] = function()
            ReloadUI()
        end

        if DF.VersionCheck then DF.VersionCheck:Init() end
        if DF.Nicknames then DF.Nicknames:Init() end



        C_Timer.After(0.5, function()










            if DF.MigrateDesignerPresets then
                DF:MigrateDesignerPresets()
            end



            if DF.MigrateTargetedSpellImportantBorder then
                DF:MigrateTargetedSpellImportantBorder()
            end

            if DF.MigrateTextDesignerFromLegacy then
                DF:MigrateTextDesignerFromLegacy()
            end


            if DF.CorrectStrayMigratedHealthText then
                DF:CorrectStrayMigratedHealthText()
            end



            if DF.CleanupLegacyTextLayoutOverrides then
                DF:CleanupLegacyTextLayoutOverrides()
            end





            if DF.MigrateBorderInsetFold then
                DF:MigrateBorderInsetFold()
            end



            if DF.MigrateOORTextAlpha then
                DF:MigrateOORTextAlpha()
            end







            if DF.MigrateHealPredictionBelowAbsorb then
                DF:MigrateHealPredictionBelowAbsorb()
            end


            if DF.MigrateAbsorbClampMode then
                DF:MigrateAbsorbClampMode()
            end



            if DF.MigrateDeprecateRaidGroupOrder then
                DF:MigrateDeprecateRaidGroupOrder()
            end








            if DF.MigrateRaidCenterMode then
                DF:MigrateRaidCenterMode()
            end

            if DF.MigrateImportantDebuffOn then
                DF:MigrateImportantDebuffOn()
            end




            if DF.UpdatePower then

                if DF.IteratePartyFrames then
                    DF:IteratePartyFrames(function(frame)
                        DF:UpdatePower(frame)
                    end)
                end

                if DF.IterateRaidFrames then
                    DF:IterateRaidFrames(function(frame)
                        DF:UpdatePower(frame)
                    end)
                end
            end
            

            if not InCombatLockdown() then
                if IsInRaid() and not DF:IsInArena() then
                    if DF.UpdateLiveRaidFrames then
                        DF:UpdateLiveRaidFrames()
                    end
                else




                    if DF.UpdateAllFrames_Now then
                        DF:UpdateAllFrames_Now()
                    end
                end
            end


            if DF.RegisterClickCastFrames then
                DF:RegisterClickCastFrames()
            end
            if DF.RegisterRaidClickCastFrames then
                DF:RegisterRaidClickCastFrames()
            end
            

            if DF.UpdateRestedIndicator then
                DF:UpdateRestedIndicator()
            end

            if DF.UpdateDefaultPlayerFrame then
                DF:UpdateDefaultPlayerFrame()
            end
            


            if DF.RefreshAllFonts then
                DF:RefreshAllFonts()
            end
            

            local raidDb = DF:GetRaidDB()
            if IsInRaid() and not raidDb.raidUseGroups and not InCombatLockdown() then



                if DF.headersInitialized then
                    DF:ApplyHeaderSettings_Now()
                end
                if DF.UpdateRaidLayout_Now then
                    DF:UpdateRaidLayout_Now()
                end
            end


            if DF.UpdateRaidGroupLabels then
                DF:UpdateRaidGroupLabels()
            end
        end)






    elseif event == "PLAYER_DEAD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then




        if DF.SetPlayerDeadState then DF:SetPlayerDeadState(UnitIsDeadOrGhost("player")) end
        return

    elseif event == "GROUP_ROSTER_UPDATE" then
        if DF.RosterDebugEvent then DF:RosterDebugEvent("Core.lua:GROUP_ROSTER_UPDATE") end











        if DF.UpdateAllMissingBuffIcons then
            C_Timer.After(0.3, function() DF:UpdateAllMissingBuffIcons() end)
        end
        return
        
    elseif event == "PLAYER_ROLES_ASSIGNED" then


        return
        
    elseif event == "PLAYER_SPECIALIZATION_CHANGED" or event == "PLAYER_TALENT_UPDATE" then











        if (event ~= "PLAYER_SPECIALIZATION_CHANGED" or not arg1 or arg1 == "player")
            and DF.InvalidateBarPowerSpec then
            DF:InvalidateBarPowerSpec()
        end
        if (event ~= "PLAYER_SPECIALIZATION_CHANGED" or not arg1 or arg1 == "player")
            and not DF._specTalentRefreshScheduled then
            DF._specTalentRefreshScheduled = true
            C_Timer.After(0.15, function()
                DF._specTalentRefreshScheduled = false

                if DF.CheckProfileAutoSwitch then
                    DF:CheckProfileAutoSwitch()
                end

                if DF.UpdateAllFrames then
                    DF:UpdateAllFrames()
                end


                if DF.UpdateRaidContainerPosition and not InCombatLockdown() then
                    DF:UpdateRaidContainerPosition()
                end




                if DF.AuraDesigner and DF.AuraDesigner.Adapter and DF.AuraDesigner.Adapter.InvalidateSpecCache then
                    DF.AuraDesigner.Adapter:InvalidateSpecCache()
                end
                if DF.AuraDesigner and DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                    DF.AuraDesigner.Engine:ForceRefreshAllFrames()
                end











                if DF.InvalidateAuraLayout then
                    DF:InvalidateAuraLayout()
                end
            end)
        end

    elseif event == "UNIT_PET" then

        if DF.HandleUnitPetEvent then
            DF:HandleUnitPetEvent(arg1)
        end
        
    elseif event == "PLAYER_ENTERING_WORLD" then




        DF.playerInCombat = UnitAffectingCombat("player") and true or false






        if not DF.uiGeometryTrusted then
            local function FoldPinnedRecords()
                DF.uiGeometryTrusted = true
                local w, h = DF:GetTrustedUIParentSize()
                if not w then
                    DF.uiGeometryTrusted = nil
                    C_Timer.After(0.1, FoldPinnedRecords)
                    return
                end
                DF:Debug("LAYOUT", "Pinned record fold: UIParent %.1fx%.1f", w, h)
                if DF.MigrateContainerPositionRecords then DF:MigrateContainerPositionRecords() end
            end
            C_Timer.After(0, FoldPinnedRecords)
        end





        if DF.SetPlayerDeadState then DF:SetPlayerDeadState(UnitIsDeadOrGhost("player")) end

























        if DF.UpdateAllRaidPetFrames then
            local inArena = DF.IsInArena and DF:IsInArena()
            local tries = 0
            local function DriveArenaPets()
                tries = tries + 1
                DF:UpdateAllRaidPetFrames(true)



                if not (DF.IsInArena and DF:IsInArena()) then return end
                local sawUnit = false
                if DF.IterateArenaFrames then
                    DF:IterateArenaFrames(function(frame)
                        if frame and frame.unit then sawUnit = true end
                    end)
                end
                if sawUnit or tries >= 5 then return end
                C_Timer.After(0.5, DriveArenaPets)
            end
            if inArena then
                C_Timer.After(0, DriveArenaPets)
            else

                C_Timer.After(0, function() DF:UpdateAllRaidPetFrames(true) end)
            end
        end

    elseif event == "PLAYER_REGEN_ENABLED" then

        DF.playerInCombat = false




        if DF.pendingArenaPetUpdate then
            DF.pendingArenaPetUpdate = nil
            if DF.UpdateAllRaidPetFrames then DF:UpdateAllRaidPetFrames(true) end
        end

        if DF.pendingPlayerFrameUpdate then
            DF.pendingPlayerFrameUpdate = nil
            DF:UpdateDefaultPlayerFrame()
        end














        if DF.pendingPetVisibilityUpdate then
            DF.pendingPetVisibilityUpdate = nil
            if DF.InitializePetFrames then DF:InitializePetFrames() end
            if DF.UpdateAllPetFrames then DF:UpdateAllPetFrames(true) end
            if DF.UpdateAllRaidPetFrames then DF:UpdateAllRaidPetFrames(true) end
        end

        if DF.pendingPetPositionUpdate then
            DF.pendingPetPositionUpdate = nil
            if DF.UpdateAllPetFramePositions then DF:UpdateAllPetFramePositions() end
        end


        if DF.testModeInterruptedByCombat then
            DF.testModeInterruptedByCombat = false

            DF:ClearTestModeStateDrivers()

            if DF.UpdateHeaderVisibility then
                DF:UpdateHeaderVisibility()
            end

            if DF.UpdateAllDispelOverlays then
                C_Timer.After(0.2, function()
                    DF:UpdateAllDispelOverlays()
                end)
            end
            if DF.UpdateAllMissingBuffIcons then
                C_Timer.After(0.1, function() DF:UpdateAllMissingBuffIcons() end)
            end
            if DF.UpdateAllPetFrames then
                C_Timer.After(0.1, function()
                    DF:UpdateAllPetFrames()
                end)
            end
            if DF.UpdateAllRaidPetFrames then
                C_Timer.After(0.1, function()
                    DF:UpdateAllRaidPetFrames()
                end)
            end
        end
        
        DF:Debug("ROLE", "PLAYER_REGEN_ENABLED (leaving combat)")
        

        if DF.ProcessPendingUnitWatch then
            DF:ProcessPendingUnitWatch()
        end
        







        if DF.needsUpdate then
            DF.needsUpdate = false
            DF:UpdateAll()
        end
        
        

        if DF.UpdateAllMissingBuffIcons then
            DF:UpdateAllMissingBuffIcons()
        end

        if DF.UpdateAllAuras then
            DF:UpdateAllAuras()
        end





        if DF.UpdateAllCombatGatedIcons then
            DF:UpdateAllCombatGatedIcons()
        elseif DF.UpdateAllRoleIcons then
            DF:UpdateAllRoleIcons()
        end


        if DF.UpdatePermanentMoverCombatState then
            C_Timer.After(0.05, function() DF:UpdatePermanentMoverCombatState() end)
        end

    elseif event == "PLAYER_REGEN_DISABLED" then

        DF.playerInCombat = true
        



        if DF.testMode or DF.raidTestMode then
            DF.testModeInterruptedByCombat = true
            

            if DF.testMode then
                DF.testMode = false







                if DF.ClearTestModeOwners then DF:ClearTestModeOwners("party") end
                DF:StopTestAnimation()
                for i = 0, 4 do
                    local frame = DF.testPartyFrames and DF.testPartyFrames[i]
                    if frame then
                        frame:Hide()
                        if frame.absorbAttachedTexture then frame.absorbAttachedTexture:Hide() end
                        if frame.healAbsorbAttachedTexture then frame.healAbsorbAttachedTexture:Hide() end
                        if frame.absorbOverflowBar then frame.absorbOverflowBar:Hide() end
                    end
                end
                if DF.testPartyContainer then
                    DF.testPartyContainer:Hide()
                end
                if DF.HideTestPersonalTargetedSpells then
                    DF:HideTestPersonalTargetedSpells()
                end
            end
            

            if DF.raidTestMode then
                DF.raidTestMode = false

                if DF.ClearTestModeOwners then DF:ClearTestModeOwners("raid") end
                DF:StopTestAnimation()
                for i = 1, 40 do
                    local frame = DF.testRaidFrames and DF.testRaidFrames[i]
                    if frame then
                        frame:Hide()
                        if frame.absorbAttachedTexture then frame.absorbAttachedTexture:Hide() end
                        if frame.healAbsorbAttachedTexture then frame.healAbsorbAttachedTexture:Hide() end
                        if frame.absorbOverflowBar then frame.absorbOverflowBar:Hide() end
                    end
                end
                if DF.testRaidContainer then
                    DF.testRaidContainer:Hide()
                end
                if DF.HideTestPersonalTargetedSpells then
                    DF:HideTestPersonalTargetedSpells()
                end

                if DF.raidGroupLabels then
                    for g = 1, 8 do
                        if DF.raidGroupLabels[g] then
                            DF.raidGroupLabels[g]:Hide()
                            if DF.raidGroupLabels[g].shadow then
                                DF.raidGroupLabels[g].shadow:Hide()
                            end
                        end
                    end
                end
            end
            





            DF:TeardownTestModeEngines()





            DF:TeardownTestFrameVisuals()

            DF:Say(L["Test mode ended — entering combat."])




            DF:SetGroupTransitionStateDrivers()
            

            if DF.GUI then
                if DF.GUI.UpdateTestButtonState then DF.GUI.UpdateTestButtonState() end
                if DF.GUI.UpdateLockButtonState then DF.GUI.UpdateLockButtonState() end
            end
        end
        





        if DF.UpdateAllCombatGatedIcons then
            DF:UpdateAllCombatGatedIcons()
        elseif DF.UpdateAllRoleIcons then
            DF:UpdateAllRoleIcons()
        end


        if DF.UpdatePermanentMoverCombatState then
            C_Timer.After(0.05, function() DF:UpdatePermanentMoverCombatState() end)
        end

    elseif event == "PLAYER_UPDATE_RESTING" then

        if DF.UpdateRestedIndicator then
            DF:UpdateRestedIndicator()
        end
    end
end

eventFrame:SetScript("OnEvent", function(self, event, arg1)
    return DF._MainEventDispatcher(self, event, arg1)
end)







function DF:UpdateAll_Now()
    if InCombatLockdown() then
        DF.needsUpdate = true
        return
    end

    DF:SyncLinkedSections()


    DF:InvalidateAuraLayout()
    
    DF:Debug("GUI", ">>> UpdateAll() <<<")
    

    if DF.UpdateColorCurve then
        DF:UpdateColorCurve()
    end
    

    local editingRaid = DF.GUI and DF.GUI.SelectedMode == "raid"
    

    if DF.raidTestMode then

        if DF.UpdateRaidTestFrames then
            DF:UpdateRaidTestFrames()
        end

        if DF.UpdateAllTestTargetedSpell then
            DF:UpdateAllTestTargetedSpell()
        end
    elseif DF.testMode then




        if DF.UpdateAllFrames_Now then
            DF:UpdateAllFrames_Now()
        end
        if DF.RefreshTestFrames then
            DF:RefreshTestFrames()
        end

        if DF.UpdateAllTestTargetedSpell then
            DF:UpdateAllTestTargetedSpell()
        end
    elseif editingRaid then


        if DF.UpdateRaidLayout_Now then
            DF:UpdateRaidLayout_Now()
        end
    elseif IsInRaid() and not (DF.IsInArena and DF:IsInArena()) then



        if DF.UpdateRaidLayout_Now then
            DF:UpdateRaidLayout_Now()
        end
        if DF.UpdateHeaderVisibility then
            DF:UpdateHeaderVisibility()
        end
    else

        if DF.UpdateAllFrames_Now then
            DF:UpdateAllFrames_Now()
        end

        if DF.UpdateRestedIndicator then
            DF:UpdateRestedIndicator()
        end
    end
    
end







function DF:FullProfileRefresh()

    DF:SyncSettingsFont()
    if InCombatLockdown() then
        DF.needsUpdate = true
        return
    end
    

    local partyDB = DF.db and DF.db.party or DF:GetDB()
    local raidDB = DF.db and DF.db.raid or DF:GetRaidDB()



    if partyDB and partyDB.resourceBarHealerOnly ~= nil then
        if partyDB.resourceBarHealerOnly then
            partyDB.resourceBarShowHealer = true
            partyDB.resourceBarShowTank = false
            partyDB.resourceBarShowDPS = false
        else
            partyDB.resourceBarShowHealer = true
            partyDB.resourceBarShowTank = true
            partyDB.resourceBarShowDPS = true
        end
        partyDB.resourceBarHealerOnly = nil
    end
    if raidDB and raidDB.resourceBarHealerOnly ~= nil then
        if raidDB.resourceBarHealerOnly then
            raidDB.resourceBarShowHealer = true
            raidDB.resourceBarShowTank = false
            raidDB.resourceBarShowDPS = false
        else
            raidDB.resourceBarShowHealer = true
            raidDB.resourceBarShowTank = true
            raidDB.resourceBarShowDPS = true
        end
        raidDB.resourceBarHealerOnly = nil
    end



    DF:InvalidateAuraLayout()


    if DF.RebuildDirectFilterStrings then
        DF:RebuildDirectFilterStrings()
    end


    if DF.UpdateColorCurve then
        DF:UpdateColorCurve()
    end




    

    if DF.container then
        local scale = partyDB.frameScale or 1.0
        DF.container:SetScale(scale)
        DF.container:ClearAllPoints()
        DF.container:SetPoint("CENTER", UIParent, "CENTER", (partyDB.anchorX or 0) / scale, (partyDB.anchorY or 0) / scale)



        local fw = partyDB.frameWidth or 120
        local fh = partyDB.frameHeight or 50
        local sp = partyDB.frameSpacing or 2
        local maxCount = 5
        if partyDB.growDirection == "HORIZONTAL" then
            DF.container:SetSize(maxCount * (fw + sp) - sp, fh)
        else
            DF.container:SetSize(fw, maxCount * (fh + sp) - sp)
        end
    end





    if DF.raidContainer then
        local scale = raidDB.frameScale or 1.0
        if DF:DebugActive("RAIDPOS") then
            DF:Debug("RAIDPOS", "FullProfileRefresh: applying raid container pos (%.1f,%.1f) scale=%.3f autoActive=%s",
                raidDB.raidAnchorX or 0, raidDB.raidAnchorY or 0, scale,
                tostring(DF.AutoProfilesUI and DF.AutoProfilesUI.activeRuntimeProfile and DF.AutoProfilesUI.activeRuntimeProfile.name or "none"))
        end
        if DF.UpdateRaidContainerPosition and not InCombatLockdown() then
            DF:UpdateRaidContainerPosition()
        else


            DF.raidContainer:SetScale(scale)
            DF.raidContainer:ClearAllPoints()
            DF.raidContainer:SetPoint("CENTER", UIParent, "CENTER", (raidDB.raidAnchorX or 0) / scale, (raidDB.raidAnchorY or 0) / scale)
        end
    end
    

    if DF.ApplyFrameStyle then

        if DF.IteratePartyFrames then
            DF:IteratePartyFrames(function(frame)
                DF:ApplyFrameStyle(frame)
            end)
        end
        

        if DF.IterateRaidFrames then
            DF:IterateRaidFrames(function(frame)
                DF:ApplyFrameStyle(frame)
            end)
        end
        

        if DF.PinnedFrames and DF.PinnedFrames.initialized and DF.PinnedFrames.headers then
            for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
                local header = DF.PinnedFrames.headers[setIndex]
                if header then
                    for i = 1, 40 do
                        local child = header:GetAttribute("child" .. i)
                        if child then
                            DF:ApplyFrameStyle(child)
                        end
                    end
                end
            end
        end
    end
    










    if DF.ApplyHeaderSettings_Now then
        DF:ApplyHeaderSettings_Now()
    end






    DF._profileSweepPending = GetTime()

    if DF.UpdateAllFrames_Now then
        DF:UpdateAllFrames_Now()
    end


    if DF.UpdateRaidLayout_Now then
        DF:UpdateRaidLayout_Now()
    end




    if DF.AuraDesigner and DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
        DF.AuraDesigner.Engine:ForceRefreshAllFrames()
    end


    if DF.FlatRaidFrames then
        if DF.FlatRaidFrames.initialized then
            local raidDb = DF:GetRaidDB()
            if not raidDb.raidUseGroups then
                DF.FlatRaidFrames:ApplyLayoutSettings()
                DF.FlatRaidFrames:ResizeInnerContainer()
            end
        end
    end
    

    if DF.PinnedFrames and DF.PinnedFrames.initialized then





        if DF.PinnedFrames.PruneOrphanedSets then
            DF.PinnedFrames:PruneOrphanedSets()
        end



        if DF.PinnedFrames.RefreshEnabledState then
            DF.PinnedFrames:RefreshEnabledState()
        end
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            if DF.PinnedFrames.headers[setIndex] then
                DF.PinnedFrames:ApplyLayoutSettings(setIndex)
                DF.PinnedFrames:ResizeContainer(setIndex)
                DF.PinnedFrames:UpdateLabel(setIndex)
            end
        end
    end
    





    if DF.UpdateHeaderVisibility then
        DF:UpdateHeaderVisibility()
    end







    local raidDbSettle = DF:GetRaidDB()
    if IsInRaid() or DF.raidTestMode then
        if raidDbSettle and raidDbSettle.raidUseGroups then
            if DF.ApplyRaidGroupSorting then
                DF:ApplyRaidGroupSorting()
            end
            C_Timer.After(0, function()
                if not InCombatLockdown() and DF.TriggerRaidPosition then
                    DF:TriggerRaidPosition()
                end
            end)
        elseif DF.FlatRaidFrames and DF.FlatRaidFrames.initialized then
            C_Timer.After(0, function()
                if not InCombatLockdown() then
                    DF.FlatRaidFrames:UpdateNameList()
                end
            end)
        end
    end




    if (DF.testMode or DF.raidTestMode) and DF.RefreshTestFramesWithLayout then
        DF:RefreshTestFramesWithLayout()
    elseif DF.testMode and DF.RefreshTestFrames then
        DF:RefreshTestFrames()
    elseif DF.raidTestMode and DF.UpdateRaidTestFrames then
        DF:UpdateRaidTestFrames()
    end
    

    if DF.UpdateAllPetFrames then
        DF:UpdateAllPetFrames(true)
    end
    if DF.UpdateAllRaidPetFrames then
        DF:UpdateAllRaidPetFrames(true)
    end
    

    if DF.UpdateAllFrameAppearances then
        DF:UpdateAllFrameAppearances()
    end
    





    

    if DF.UpdateRestedIndicator then
        DF:UpdateRestedIndicator()
    end
    




    DF._profileSweepPending = nil
    if DF.RefreshAllVisibleFrames_Now then
        DF:RefreshAllVisibleFrames_Now()
    end


    if DF.UpdateMinimapButton then
        DF:UpdateMinimapButton()
    end




    DF.GlobalFontTemp = nil




    if DF.GUI and DF.GUI.InvalidateAllPages then
        DF.GUI:InvalidateAllPages()
    end
    if DF.GUIFrame and DF.GUIFrame:IsShown() then



        if DF.GUI and DF.GUI.RefreshCategoryStates then
            DF.GUI:RefreshCategoryStates()
        end
        if DF.GUI and DF.GUI.RefreshCurrentPage then
            DF.GUI:RefreshCurrentPage()
        end
    end
end





local LibDBIcon = LibStub("LibDBIcon-1.0", true)
local minimapButtonRegistered = false


local LDB = LibStub("LibDataBroker-1.1"):NewDataObject("DandersFrames", {
    type = "launcher",
    text = "DandersFrames",
    icon = "Interface\\AddOns\\DandersFrames\\Media\\DF_Icon",
    OnClick = function(self, button)
        if button == "LeftButton" then
            DF:ToggleGUI()
        elseif button == "RightButton" then

            local db = DF:GetDB()
            if db.soloMode ~= nil then
                db.soloMode = not db.soloMode
                DF:UpdateAllFrames()
                DF:Say(format(L["Solo mode %s"], db.soloMode and L["enabled"] or L["disabled"]))
            end
        end
    end,
    OnTooltipShow = function(tooltip)
        tooltip:AddLine("DandersFrames")




        tooltip:AddLine("|cffffffff" .. L["Left-Click:"] .. "|r " .. L["Open Settings"], 0.8, 0.8, 0.8)
        tooltip:AddLine("|cffffffff" .. L["Right-Click:"] .. "|r " .. L["Toggle Solo Mode"], 0.8, 0.8, 0.8)
    end,
})






local addonCompartmentRegistered = false

function DF:CreateAddonCompartment()
    if addonCompartmentRegistered then return end
    if not AddonCompartmentFrame then return end

    AddonCompartmentFrame:RegisterAddon({
        text = "DandersFrames",
        icon = "Interface\\AddOns\\DandersFrames\\Media\\DF_Icon",
        registerForAnyClick = true,
        notCheckable = true,
        func = function(button, menuInputData, menu)
            if menuInputData.buttonName == "LeftButton" then
                DF:ToggleGUI()
            elseif menuInputData.buttonName == "RightButton" then
                local db = DF:GetDB()
                if db.soloMode ~= nil then
                    db.soloMode = not db.soloMode
                    DF:UpdateAllFrames()
                    DF:Say(format(L["Solo mode %s"], db.soloMode and L["enabled"] or L["disabled"]))
                end
            end
        end,
        funcOnEnter = function(button)











            local fill = function(tooltip)
                tooltip:AddLine("DandersFrames")
                tooltip:AddLine("|cffffffff" .. L["Left-Click:"] .. "|r " .. L["Open Settings"], 0.8, 0.8, 0.8)
                tooltip:AddLine("|cffffffff" .. L["Right-Click:"] .. "|r " .. L["Toggle Solo Mode"], 0.8, 0.8, 0.8)
            end
            if MenuUtil.ShowTooltipEx then
                MenuUtil.ShowTooltipEx(button, GetAppropriateTooltip(), fill)
            else
                MenuUtil.ShowTooltip(button, fill)
            end
        end,
        funcOnLeave = function(button)
            if MenuUtil.HideTooltipEx then
                MenuUtil.HideTooltipEx(button, GetAppropriateTooltip())
            else
                MenuUtil.HideTooltip(button)
            end
        end,
    })

    addonCompartmentRegistered = true
end

function DF:CreateMinimapButton()
    if minimapButtonRegistered then return end
    if not LibDBIcon then return end
    
    local db = DF:GetDB()
    

    if not db.minimapIcon then
        db.minimapIcon = {
            hide = false,
            minimapPos = 220,
        }
    end
    
    LibDBIcon:Register("DandersFrames", LDB, db.minimapIcon)
    minimapButtonRegistered = true
end

function DF:UpdateMinimapButton()
    local db = DF:GetDB()
    
    if not LibDBIcon then return end
    

    if not minimapButtonRegistered then
        DF:CreateMinimapButton()
    end
    
    if db.showMinimapButton then
        if db.minimapIcon then
            db.minimapIcon.hide = false
        end
        LibDBIcon:Show("DandersFrames")
    else
        if db.minimapIcon then
            db.minimapIcon.hide = true
        end
        LibDBIcon:Hide("DandersFrames")
    end
end







function DF:ShouldHideDefaultPlayerFrame()
    local db = DF:GetDB()
    if not (db and db.hideDefaultPlayerFrame) then return false end
    if db.hideDefaultPlayerFrameRaidOnly then return IsInRaid() and true or false end
    return true
end





local blizzardFrameClaims = {}

function DF:ClaimBlizzardFrame(frameName, owner)
    if type(frameName) ~= "string" or frameName == "" then return false end
    blizzardFrameClaims[frameName] = owner or true
    DF:Debug("BLIZZARD", "%s claimed by %s", frameName, tostring(owner))
    return true
end


function DF:ReleaseBlizzardFrame(frameName, owner)
    local cur = blizzardFrameClaims[frameName]
    if cur == nil or (owner ~= nil and cur ~= owner) then return false end
    blizzardFrameClaims[frameName] = nil
    return true
end


function DF:IsBlizzardFrameClaimed(frameName)
    local cur = frameName and blizzardFrameClaims[frameName]
    if cur == nil then return false end
    return true, cur
end

function DF:UpdateDefaultPlayerFrame()
    if not DF:GetDB() then return end

    if DF:IsBlizzardFrameClaimed("PlayerFrame") then
        DF.pendingPlayerFrameUpdate = nil
        return
    end


    if InCombatLockdown() then
        DF.pendingPlayerFrameUpdate = true
        return
    end

    local shouldHide = DF:ShouldHideDefaultPlayerFrame()

    if shouldHide then

        if PlayerFrame and not InCombatLockdown() then
            PlayerFrame:Hide()
            DF.playerFrameHiddenByUs = true

            if not DF.playerFrameHooked then
                hooksecurefunc(PlayerFrame, "Show", function(self)
                    if DF:ShouldHideDefaultPlayerFrame() and not DF:IsBlizzardFrameClaimed("PlayerFrame") then
                        if not InCombatLockdown() then
                            self:Hide()
                        end
                    end
                end)
                DF.playerFrameHooked = true
            end
        end
    else



        if DF.playerFrameHiddenByUs and PlayerFrame and not InCombatLockdown() then
            PlayerFrame:Show()
            DF.playerFrameHiddenByUs = false
        end
    end
end


C_Timer.After(1, function()
    local db = DF:GetDB()
    if db and db.showMinimapButton then
        DF:CreateMinimapButton()
    end
    DF:CreateAddonCompartment()
end)





DandersFrames.Api = DandersFrames.Api or {}






function DandersFrames.Api.GetFrameForUnit(unit, kind)
    if not unit then return nil end
    
    local foundFrame = nil
    
    if kind == "party" then

        if DF.IteratePartyFrames then
            DF:IteratePartyFrames(function(frame)
                if frame.unit == unit then
                    foundFrame = frame
                end
            end)
        end
    elseif kind == "raid" then

        if DF.IterateRaidFrames then
            DF:IterateRaidFrames(function(frame)
                if frame.unit == unit then
                    foundFrame = frame
                end
            end)
        end
    end
    
    return foundFrame
end
