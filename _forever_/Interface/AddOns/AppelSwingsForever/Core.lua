local addon_name, addon_data = ...

local core = {}
addon_data.core = core

local frame = CreateFrame("Frame", "AppelSwingsForeverCoreFrame", UIParent)
core.frame = frame

-- core.handlers[EVENT] = { fn, ... }
core.handlers = {}

-- OnUpdate subscribers: core.tickers[name] = fn(elapsed); nil removes one.
-- Jobs that only matter now and then (a slow running out, a press settling)
-- add themselves while they have something to do and remove themselves
-- after, instead of returning at once every frame. Kept as a list, rebuilt
-- only when one is added or removed, in the order each name first came.
local tickerFns, tickerOrder, tickerList, tickerNames, tickersDirty = {}, {}, {}, {}, false
-- Tickers that errored: off until /reload, so one bad frame cannot spam an
-- error every frame (a client change at Forever's launch, say).
local brokenTickers = {}
core.tickers = setmetatable({}, {
    __index = tickerFns,
    __newindex = function(_, name, fn)
        if brokenTickers[name] then return end
        if tickerFns[name] == fn then return end
        if tickerFns[name] == nil and fn ~= nil then
            local known = false
            for i = 1, #tickerOrder do if tickerOrder[i] == name then known = true break end end
            if not known then tickerOrder[#tickerOrder + 1] = name end
        end
        tickerFns[name] = fn
        tickersDirty = true
    end,
})

-- A list per event: several modules want the same event (PLAYER_LOGIN), and a
-- single-handler table would silently drop all but the last.
local function AddHandler(event, fn)
    local list = core.handlers[event]
    if not list then
        list = {}
        core.handlers[event] = list
    end
    list[#list + 1] = fn
end

-- An event this client lacks throws: skip it, the handler stays listed.
function core.RegisterEvent(event, fn)
    AddHandler(event, fn)
    pcall(frame.RegisterEvent, frame, event)
end

function core.RegisterPlayerEvent(event, fn)
    AddHandler(event, fn)
    if frame.RegisterUnitEvent then
        pcall(frame.RegisterUnitEvent, frame, event, "player")
    else
        pcall(frame.RegisterEvent, frame, event)
    end
end

-- Each handler and ticker runs on its own: one that errors is still reported
-- (the game's error handler), but the rest of the list runs, so the range
-- strip cannot take the swing fill down with it.
local function Report(err)
    -- /asf watch keeps the moment an error came (SwingBars.lua).
    if core.onError then pcall(core.onError, err) end
    local h = geterrorhandler and geterrorhandler()
    if h then h(err) end
end

-- /asf perf: how long each ticker takes per frame, and each event's handlers
-- in all, while it is on. nil when off, so it costs nothing then.
local perf, perfEvents, perfFrames

-- A handler failing every time it runs (HANDLER_FAILS in a row) is switched
-- off until /reload, as a broken ticker is: otherwise a fast event
-- (UNIT_POWER_FREQUENT) floods the error window. One that only fails now and
-- then keeps running.
local HANDLER_FAILS = 10
local handlerFails = {}
frame:SetScript("OnEvent", function(_, event, ...)
    local list = core.handlers[event]
    if not list then return end
    -- /asf trace's raw event record (SwingBars.lua), nil when off.
    if core.rawRec then pcall(core.rawRec, event, ...) end
    local t0 = perfEvents and debugprofilestop and debugprofilestop()
    for i = 1, #list do
        local fn = list[i]
        local n = handlerFails[fn] or 0
        if n < HANDLER_FAILS then
            if xpcall(fn, Report, ...) then
                if n > 0 then handlerFails[fn] = nil end
            else
                n = n + 1
                handlerFails[fn] = n
                if n == HANDLER_FAILS then
                    print("|cffff8800AppelSwingsForever:|r a " .. tostring(event)
                        .. " handler keeps hitting errors and is off until /reload.")
                end
            end
        end
    end
    if t0 and perfEvents then
        local p = perfEvents[event] or { 0, 0 }
        perfEvents[event] = p
        p[1], p[2] = p[1] + debugprofilestop() - t0, p[2] + 1
    end
end)

-- /asf perf (state declared above the event handler, which records into it).
function core.TogglePerf()
    if not perf then
        perf, perfEvents, perfFrames = {}, {}, 0
        print("|cFF33D94DASF|r perf on: play a bit (a fight), then /asf perf again")
        return
    end
    local rows = {}
    for name, ms in pairs(perf) do rows[#rows + 1] = { name, ms / math.max(perfFrames, 1) } end
    table.sort(rows, function(a, b) return a[2] > b[2] end)
    print(string.format("|cFF33D94DASF|r perf over %d frames (ms per frame):", perfFrames))
    for _, r in ipairs(rows) do print(string.format("   %-14s %.4f", tostring(r[1]), r[2])) end
    local ev = {}
    for name, p in pairs(perfEvents) do ev[#ev + 1] = { name, p[1], p[2] } end
    table.sort(ev, function(a, b) return a[2] > b[2] end)
    for i = 1, math.min(#ev, 8) do
        print(string.format("   %-28s %.3f ms in %d events", ev[i][1], ev[i][2], ev[i][3]))
    end
    perf, perfEvents, perfFrames = nil, nil, nil
end

-- This frame's drawing time (core.DrawTime), read afresh each frame.
local drawNow
-- Counts drawn frames: a value worked out once a frame (swing.Windup) keys on it.
core.frameNo = 0
frame:SetScript("OnUpdate", function(_, elapsed)
    drawNow = nil
    core.frameNo = core.frameNo + 1
    if tickersDirty then
        tickersDirty = false
        wipe(tickerList)
        wipe(tickerNames)
        for i = 1, #tickerOrder do
            local fn = tickerFns[tickerOrder[i]]
            if fn then
                tickerList[#tickerList + 1] = fn
                tickerNames[#tickerList] = tickerOrder[i]
            end
        end
    end
    -- One removed by another this frame still runs once; each returns at
    -- once with nothing to do.
    if perf then perfFrames = perfFrames + 1 end
    -- True while the tickers run: answers kept for "this frame" (Bands.lua's
    -- range answers) are only used here, never by an event between frames.
    core.inUpdate = true
    for i = 1, #tickerList do
        local t0 = perf and debugprofilestop and debugprofilestop()
        local ok = xpcall(tickerList[i], Report, elapsed)
        if t0 and perf then
            local name = tickerNames[i]
            perf[name] = (perf[name] or 0) + debugprofilestop() - t0
        end
        if not ok then
            local name = tickerNames[i]
            if not brokenTickers[name] then
                core.tickers[name] = nil
                brokenTickers[name] = true
                print("|cffff8800AppelSwingsForever:|r " .. tostring(name)
                    .. " hit an error and is off until /reload.")
            end
        end
    end
    core.inUpdate = false
end)

-- One physical screen pixel in UI units. Everything the addon draws snaps to
-- this single grid so fills, pips, borders and frame positions all agree.
-- Cached; invalidated when the UI scale or resolution changes.
local pxSize
function core.InvalidatePixelSize()
    pxSize = nil
end

function core.PixelSize()
    if pxSize then return pxSize end
    local uiW = UIParent and UIParent:GetWidth() or 0
    local scrW = GetPhysicalScreenSize and GetPhysicalScreenSize() or 0
    -- Asked too early these APIs answer nonsense; the fallback is not cached.
    if not scrW or scrW <= 0 or uiW <= 0 then return 0.15 end
    local px = uiW / scrW
    if px < 0.05 or px > 4 then return 0.15 end
    pxSize = px
    return pxSize
end

-- Snap a length onto the grid. Things that must line up (a fill edge and the
-- pip on it) must both use the returned value, not the raw one.
function core.QuantizePx(v, step)
    step = step or core.PixelSize()
    if step <= 0 then step = 0.15 end
    return math.floor(v / step + 0.5) * step
end

-- The clock bars are drawn by: GetTime() to the microsecond. GetTime (and
-- OnUpdate's elapsed) is whole milliseconds: at 400 fps the frames read 2,
-- 3, 2, 3 ms apart for a steady 2.5, and a bar moved short, long, short, a
-- wobble. GetTimePreciseSec is steady but on its own base: kept on GetTime's
-- by an offset eased toward it (its rounding averages out), snapped back on
-- a jump. Read once a frame, so every bar and pip in it shares one moment.
-- Without it (an older client), or one that fails or answers a secret value
-- (Forever hides some), GetTime from then on.
local drawOff
local precise = true
function core.DrawTime()
    if drawNow then return drawNow end
    local g = GetTime()
    local ok, q = false, nil
    if precise and GetTimePreciseSec then ok, q = pcall(GetTimePreciseSec) end
    if not ok or type(q) ~= "number" or (issecretvalue and issecretvalue(q)) then
        precise = false
        drawNow = g
        return g
    end
    local d = g - q
    if not drawOff or math.abs(d - drawOff) > 0.05 then drawOff = d
    else drawOff = drawOff + (d - drawOff) * 0.01 end
    drawNow = q + drawOff
    return drawNow
end

-- Only drops the cached size. Config re-applies the frames on the same events
-- (once, after login); registered here first, so the cache is already clear.
core.RegisterEvent("UI_SCALE_CHANGED", core.InvalidatePixelSize)
core.RegisterEvent("DISPLAY_SIZE_CHANGED", core.InvalidatePixelSize)
-- A scale set without those events (a /console uiScale below the slider's
-- range, an addon calling UIParent:SetScale) sends nothing at all, so the
-- scale is also compared every frame. core.OnPixelGridChanged (ConfigPanel.lua)
-- then redraws the frames on the new grid.
local lastScale
core.tickers.pixelgrid = function()
    local s = UIParent:GetEffectiveScale()
    if s == lastScale then return end
    local first = lastScale == nil
    lastScale = s
    core.InvalidatePixelSize()
    if not first and core.OnPixelGridChanged then core.OnPixelGridChanged() end
end

core.RegisterEvent("ADDON_LOADED", function(name)
    if name ~= addon_name then return end
    -- Said once, on a character's first load, not on every login.
    local first = AppelSwingsForeverDB == nil
    AppelSwingsForeverDB = AppelSwingsForeverDB or {}
    -- Left over from when the windup extra was learned, then fixed by hand
    -- (now Latency compensation on the Ranged page).
    local db = AppelSwingsForeverDB
    db.windup_extra, db.windup_extra_stop, db.windup_extra_on, db.windup_lag = nil, nil, nil, nil
    if first then print("|cFF33D94DAppelSwingsForever|r loaded. /asf for options.") end
end)

SLASH_APPELSWINGSFOREVER1 = "/asf"
SlashCmdList.APPELSWINGSFOREVER = function(msg)
    if msg and msg:lower():match("^%s*perf%s*$") then
        core.TogglePerf()
        return
    end
    if msg and msg:lower():match("^%s*log%s*$") and addon_data.swing then
        addon_data.swing.ToggleLog()
        return
    end
    if msg and msg:lower():match("^%s*trace%s*$") and addon_data.swing then
        addon_data.swing.ToggleTrace()
        return
    end
    -- /asf watch: keep only the bad moments of a long session; /asf watch clear deletes it.
    local watchArg = msg and msg:lower():match("^%s*watch%s*(%a*)%s*$")
    if watchArg and addon_data.swing and addon_data.swing.ToggleWatch then
        addon_data.swing.ToggleWatch(watchArg)
        return
    end
    -- /asf windup: what the bar uses; /asf windup 0.55 sets the bar's
    -- windup, /asf windup reset goes back to 0.5.
    local wu = msg and msg:lower():match("^%s*windup%s*(.-)%s*$")
    if wu and addon_data.swing then
        local v = tonumber(wu)
        if wu == "reset" then
            AppelSwingsForeverDB.windup = nil
            print("|cFF33D94DASF|r windup back to 0.5")
        elseif v and v > 0 and v < 2 then
            AppelSwingsForeverDB.windup = v
            print(string.format("|cFF33D94DASF|r windup set to %.3f", v))
        else
            addon_data.swing.WindupReport()
        end
        return
    end
    -- /asf lag 0-100: milliseconds on top of Latency compensation (the
    -- ranged bar's latency_offset_ms; the Ranged page's tooltip says so).
    -- /asf lag alone shows it.
    local lag = msg and msg:lower():match("^%s*lag%s*(.-)%s*$")
    if lag and addon_data.swing then
        local rb = addon_data.swing.bars and addon_data.swing.bars.ranged
        local cfg = rb and rb.cfg
        local v = tonumber(lag)
        if not cfg then
            print("|cFF33D94DASF|r no ranged bar")
        elseif v and v >= 0 and v <= 100 then
            cfg.latency_offset_ms = math.floor(v + 0.5)
            if cfg.latency_offset_ms == 0 then cfg.latency_offset_ms = nil end
            print(string.format("|cFF33D94DASF|r latency offset %d ms", cfg.latency_offset_ms or 0))
        else
            print(string.format("|cFF33D94DASF|r latency offset %d ms (/asf lag 0-100 to change it)",
                tonumber(cfg.latency_offset_ms) or 0))
        end
        return
    end
    local yd = msg and msg:lower():match("^%s*yards%s*(.-)%s*$")
    if yd and addon_data.yards then
        addon_data.yards.Slash(yd)
        return
    end
    if msg and msg:lower():match("^%s*mob%s*$") and addon_data.swing then
        addon_data.swing.ToggleMobBar()
        return
    end
    if msg and msg:lower():match("^%s*edit%s*$") and addon_data.config.ShowPanel then
        addon_data.config.SetEditMode(true)
        addon_data.config.ShowPanel()
        return
    end
    if addon_data.config and addon_data.config.Toggle then
        addon_data.config.Toggle()
    else
        print("|cFF33D94DAppelSwingsForever|r: config module not loaded.")
    end
end
