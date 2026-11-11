local _, addon_data = ...

-- Edit mode: every frame on screen at once, each with an overlay to pick
-- it, drag it and nudge it with the arrow keys. The options window's Edit
-- mode button switches it; its right-click holds Undo and Revert all.
-- Blizzard's Edit Mode behaviour in this addon's colours. Frames are made
-- on first use.
local em = {}
addon_data.editmode = em

local config = addon_data.config
local S = addon_data.settings

-- One step for a burst of changes this close together: a colour dragged
-- in the picker, an arrow key held down.
local MERGE = 0.5
local MAX_STEPS = 50

em.active = false

--------------------------------------------------------------------------
-- Undo
--------------------------------------------------------------------------

-- A step is a copy of the settings before a change. base: the settings as
-- last seen; entry: as they were when edit mode opened.
local steps, base, entry = {}, nil, nil
local lastChange = 0
local restoring = false

-- The settings a layout is made of; per-character bookkeeping stays out.
local Snap = S.Snapshot

local function Same(a, b)
    if a == b then return true end
    if type(a) == "number" and type(b) == "number" then return math.abs(a - b) < 1e-9 end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do
        if not Same(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

local function Push(snap)
    steps[#steps + 1] = snap
    if #steps > MAX_STEPS then table.remove(steps, 1) end
end

-- The colour picker session the last recorded change came from
-- (ConfigWidgets.lua sets config.editToken on each pick), nil for any other
-- control.
local lastToken

-- An apply hook: a change since the last look becomes an undo step. One
-- colour picker session is one step however long it is dragged; other
-- changes in a quick burst (an arrow key held down) are one step too.
function em.Record(db)
    local token = config.editToken
    config.editToken = nil
    if not em.active or restoring or not base then return end
    local now = Snap(db)
    if Same(now, base) then return end
    -- Back to exactly how it was before the last step (a cancelled picker):
    -- that step undid itself.
    if #steps > 0 and Same(now, steps[#steps]) then
        table.remove(steps)
        base, lastToken, lastChange = now, nil, 0
        em.UpdateButton()
        return
    end
    local t = GetTime()
    local merge = #steps > 0 and ((token and token == lastToken)
        or (not token and not lastToken and t - lastChange <= MERGE))
    if not merge then Push(base) end
    lastChange, lastToken = t, token
    base = now
    em.UpdateButton()
end
config.applyHooks[#config.applyHooks + 1] = em.Record

-- After the frames are placed: bars moved to keep their seams belong to
-- the step of the change that moved them, not a step of their own.
function em.Rebase(db)
    if not em.active or restoring or not base then return end
    base = Snap(db)
end
config.afterApplyHooks[#config.afterApplyHooks + 1] = em.Rebase

-- After every apply the brackets are placed again: a new border or size
-- moves the frame's edge, and the brackets sit just outside it.
config.afterApplyHooks[#config.afterApplyHooks + 1] = function()
    if em.active and em.Repaint then em.Repaint() end
end

-- LoadSnapshot runs the snapshot hooks, applies and refreshes the window.
local function Restore(snap)
    restoring = true
    config.LoadSnapshot(snap)
    restoring = false
    base = Snap(config.DB())
    lastChange, lastToken = 0, nil
    em.UpdateButton()
end

function em.StepCount() return #steps end
function em.CanUndo() return #steps > 0 end
function em.HasChanges() return entry ~= nil and not Same(base, entry) end

function em.Undo()
    local snap = table.remove(steps)
    if snap then Restore(snap) end
end

-- Back to how everything was when edit mode opened; itself one undo step.
function em.RevertAll()
    if not em.HasChanges() then return end
    Push(base)
    Restore(entry)
end

function em.BeginSession()
    entry = Snap(config.DB())
    base, steps, lastChange = entry, {}, 0
end

-- keep false puts everything back as it was when edit mode opened.
function em.EndSession(keep)
    if not keep and em.HasChanges() then Restore(entry) end
    entry, base, steps = nil, nil, {}
end

--------------------------------------------------------------------------
-- The screen
--------------------------------------------------------------------------

local core = addon_data.core
local schema = addon_data.schema

local GOLD = { 1, 0.82, 0 }
-- The picked bar's corner brackets: arm length (UI units).
local CORNER = 8

em.selected = nil
em.overlays = {}
local keys
-- The window menu's Edit mode button (ConfigPanel.lua).
local editButton

local function Say(msg)
    print("|cFF33D94DAppelSwingsForever|r: " .. msg)
end

-- Switched off in its own options: shown anyway, tagged.
local function IsOff(key)
    local db = config.DB()
    if key == "castbar" then return db.use_blizzard_castbar end
    if key == "bands" then return db.bands.enabled == false end
    return db.bars[key].hidden
end

-- Nothing is drawn over or around a bar at rest, so it shows exactly as in
-- play. The picked bar gets gold corner brackets just outside its border.
local function Paint(o)
    local rx, ry = addon_data.swing.BorderReach(o.frame)
    local px = core.PixelSize()
    local gap = 2 * px
    o:ClearAllPoints()
    o:SetPoint("TOPLEFT", o.frame, "TOPLEFT", -(rx + gap), ry + gap)
    o:SetPoint("BOTTOMRIGHT", o.frame, "BOTTOMRIGHT", rx + gap, -(ry + gap))
    local sel = em.selected == o.key
    local w = 2 * px
    for i, t in ipairs(o.corners) do
        t:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 1)
        if i % 2 == 1 then t:SetSize(CORNER, w) else t:SetSize(w, CORNER) end
        t:SetShown(sel)
    end
end

-- In the menu's order, so every pass paints alike.
function em.Repaint()
    for _, key in ipairs(schema.SECTIONS) do
        if em.overlays[key] then Paint(em.overlays[key]) end
    end
end

--------------------------------------------------------------------------
-- Grid and snapping: Blizzard's own settings, followed
--------------------------------------------------------------------------

-- Blizzard's grid spacing limits and default, and how close a side must
-- come to snap (UI units), as its Edit Mode uses them.
local GRID_DEFAULT, GRID_MIN, GRID_MAX = 100, 20, 300
local SNAP_RANGE = 8

-- One of Blizzard's Edit Mode account settings, nil if none can be read.
local function BlizzSetting(name)
    local ES = Enum and Enum.EditModeAccountSetting
    local id = ES and ES[name]
    if id == nil then return nil end
    local m = EditModeManagerFrame
    if m and m.GetAccountSettingValue then
        local ok, v = pcall(m.GetAccountSettingValue, m, id)
        if ok and v ~= nil then return v end
    end
    if C_EditMode and C_EditMode.GetAccountSettings then
        local ok, list = pcall(C_EditMode.GetAccountSettings)
        if ok and type(list) == "table" then
            for _, s in ipairs(list) do
                if s.setting == id then return s.value end
            end
        end
    end
end

-- Show Grid, grid spacing and Snap to Elements as Blizzard's Edit Mode has
-- them right now. Read every time and never stored, so ours always agrees.
function em.GridInfo()
    local raw = BlizzSetting("GridSpacing")
    local spacing = tonumber(raw) or GRID_DEFAULT
    spacing = math.min(GRID_MAX, math.max(GRID_MIN, spacing))
    return BlizzSetting("ShowGrid") == 1, spacing, BlizzSetting("EnableSnap") ~= 0
end

-- The grid on screen: ours is two thirds of Blizzard's spacing, so it is
-- finer and every second Blizzard line falls on one of ours. Inside
-- Blizzard's Edit Mode its own grid is the one shown, so its spacing counts.
function em.GridSpacing()
    local _, spacing = em.GridInfo()
    return em.withBlizzard and spacing or spacing * 2 / 3
end

-- What the toolbar shows, so the link to Blizzard's settings can be seen.
function em.GridText()
    local shown, spacing, snap = em.GridInfo()
    return "Blizzard's Edit Mode: grid " .. (shown and tostring(spacing) or "off")
        .. ", snap " .. (snap and "on" or "off")
end

local function Nearest(sources, targets, range)
    local best, line
    for _, s in ipairs(sources) do
        for _, t in ipairs(targets) do
            local d = t - s
            if math.abs(d) <= range and (not best or math.abs(d) < math.abs(best)) then
                best, line = d, t
            end
        end
    end
    return best or 0, line
end

-- The nearer of two moves within range (the bottoms or the tops lining
-- up), and the line it lands on.
local function Corner(d1, l1, d2, l2, range)
    local a, b = math.abs(d1) <= range, math.abs(d2) <= range
    if a and (not b or math.abs(d1) <= math.abs(d2)) then return { d = d1, line = l1 } end
    if b then return { d = d2, line = l2 } end
end

-- How far to move a rectangle { left, bottom, right, top } (UIParent units)
-- when dropped, picked the way Blizzard's Edit Mode picks it:
--   * screen lines (edges, centre lines) and grid lines, per axis;
--   * a neighbouring frame: one beside it (sharing some height) or above or
--     below it (sharing some width), side to side; its corner lines up too
--     when that is within range;
--   * a neighbour's corner wins; screen and grid lines on both axes snap
--     both; otherwise only the single closest snap happens.
-- Returns dx, dy and the lines it lands on (nil for an axis left alone).
function em.Magnet(r, others, w, h, spacing, range)
    local tx, ty = { 0, w, w / 2 }, { 0, h, h / 2 }
    if spacing then
        for i = 1, math.floor(w / spacing / 2) do
            tx[#tx + 1] = w / 2 + i * spacing
            tx[#tx + 1] = w / 2 - i * spacing
        end
        for i = 1, math.floor(h / spacing / 2) do
            ty[#ty + 1] = h / 2 + i * spacing
            ty[#ty + 1] = h / 2 - i * spacing
        end
    end
    local px, plx = Nearest({ r[1], r[3], (r[1] + r[3]) / 2 }, tx, range)
    local py, ply = Nearest({ r[2], r[4], (r[2] + r[4]) / 2 }, ty, range)

    local fx, flx, fxc, fy, fly, fyc
    for _, o in ipairs(others) do
        if r[2] < o[4] and r[4] > o[2] then
            -- Beside it: our left to its right, or our right to its left.
            local right = r[1] + r[3] >= o[1] + o[3]
            local d = right and (o[3] - r[1]) or (o[1] - r[3])
            if math.abs(d) <= range and (not fx or math.abs(d) < math.abs(fx)) then
                fx, flx = d, right and o[3] or o[1]
                fxc = Corner(o[2] - r[2], o[2], o[4] - r[4], o[4], range)
            end
        end
        if r[1] < o[3] and r[3] > o[1] then
            -- Above or below it: our bottom to its top, or our top to its bottom.
            local above = r[2] + r[4] >= o[2] + o[4]
            local d = above and (o[4] - r[2]) or (o[2] - r[4])
            if math.abs(d) <= range and (not fy or math.abs(d) < math.abs(fy)) then
                fy, fly = d, above and o[4] or o[2]
                fyc = Corner(o[1] - r[1], o[1], o[3] - r[3], o[3], range)
            end
        end
    end

    -- Each axis: the screen or grid line, or the neighbour when nearer.
    local bx, blx, xFrame = px, plx, false
    if flx and (not plx or math.abs(fx) < math.abs(px)) then bx, blx, xFrame = fx, flx, true end
    local by, bly, yFrame = py, ply, false
    if fly and (not ply or math.abs(fy) < math.abs(py)) then by, bly, yFrame = fy, fly, true end

    -- A neighbour's corner, except that a screen or grid line in reach on
    -- the other axis wins over lining up with the neighbour: a bar stacked
    -- under another still finds the screen's middle (and shows it).
    local cornerX = xFrame and fxc
    local cornerY = yFrame and fyc
    if cornerX and (not cornerY or math.abs(bx) <= math.abs(by)) then
        if ply then return bx, py, blx, ply end
        return bx, cornerX.d, blx, cornerX.line
    elseif cornerY then
        if plx then return px, by, plx, bly end
        return cornerY.d, by, cornerY.line, bly
    end
    if blx and bly and not xFrame and not yFrame then return bx, by, blx, bly end
    -- A neighbour on one axis, a screen or grid line on the other: both.
    if xFrame and ply then return bx, py, blx, ply end
    if yFrame and plx then return px, by, plx, bly end
    if blx and (not bly or math.abs(bx) <= math.abs(by)) then return bx, 0, blx, nil end
    if bly then return 0, by, nil, bly end
    return 0, 0
end

-- A frame's rectangle in UIParent units.
local function Rect(f)
    local l, b, w, h = f:GetRect()
    if not l then return nil end
    local k = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return { l * k, b * k, (l + w) * k, (b + h) * k }
end

-- Everything f can snap to: this addon's other frames, and every frame
-- Blizzard's Edit Mode moves (action bars, unit frames, minimap...) that is
-- on screen, by its selection box as Blizzard's own snapping uses it. Only
-- read, never touched, so Blizzard's frames stay untainted.
-- Not the unplaced bars that follow f (S.Followers): they move with it.
function em.SnapRects(f)
    local out = {}
    local frames, follows = S.Frames(), {}
    for key, o in pairs(frames) do
        if o == f then follows = S.Followers(key) end
    end
    for _, o in pairs(frames) do
        if o ~= f and not follows[o] and o:IsVisible() then out[#out + 1] = Rect(o) end
    end
    local m = EditModeManagerFrame
    local list = type(m) == "table" and m.registeredSystemFrames
    if type(list) == "table" then
        for _, sys in ipairs(list) do
            local box = type(sys) == "table" and (sys.Selection or sys)
            local ok, shown = pcall(function() return sys:IsVisible() end)
            if ok and shown and box then
                local okR, r = pcall(Rect, box)
                if okR and r then out[#out + 1] = r end
            end
        end
    end
    return out
end

-- Where the frame would snap now. spacing: the grid's, when it is shown.
-- While dragging, the other frames' rectangles are the ones read when the
-- drag began (f.asfRects): nothing else moves meanwhile.
local function SnapFor(f, spacing)
    local r = Rect(f)
    if not r then return 0, 0 end
    return em.Magnet(r, f.asfRects or em.SnapRects(f), UIParent:GetWidth(), UIParent:GetHeight(), spacing, SNAP_RANGE)
end

-- Thickness of a line in whole screen pixels, as Blizzard sizes its lines.
local function LineThickness(frame, width)
    if type(PixelUtil) == "table" and PixelUtil.GetNearestPixelSize then
        return PixelUtil.GetNearestPixelSize(width, frame:GetEffectiveScale(), width)
    end
    return width
end

-- While dragging, Blizzard's snap preview: red lines across the screen,
-- 1.5 pixels, laid over the edge or grid line the frame will land on.
local guides
local function ShowGuides(lx, ly)
    if not guides then
        guides = CreateFrame("Frame", nil, UIParent)
        guides:SetAllPoints(UIParent)
        guides:SetFrameStrata("HIGH")
        guides.v = guides:CreateLine(nil, "OVERLAY")
        guides.h = guides:CreateLine(nil, "OVERLAY")
        for _, l in ipairs({ guides.v, guides.h }) do
            l:SetColorTexture(1, 0, 0, 1)
            l:SetThickness(LineThickness(guides, 1.5))
        end
    end
    guides.v:SetShown(lx ~= nil)
    guides.h:SetShown(ly ~= nil)
    if lx then
        guides.v:SetStartPoint("TOPLEFT", UIParent, lx, 0)
        guides.v:SetEndPoint("BOTTOMLEFT", UIParent, lx, 0)
    end
    if ly then
        guides.h:SetStartPoint("BOTTOMLEFT", UIParent, 0, ly)
        guides.h:SetEndPoint("BOTTOMRIGHT", UIParent, 0, ly)
    end
    guides:SetShown(lx ~= nil or ly ~= nil)
end

-- Our own drawing of Blizzard's grid, line for line as theirs (UIParent's
-- centre out, every spacing, their colours and thickness), for edit mode
-- opened on its own. Inside Blizzard's Edit Mode theirs is the one shown.
local grid
local function DrawGrid(on)
    if not on then
        if grid then grid:Hide() end
        return
    end
    if not grid then
        grid = CreateFrame("Frame", nil, UIParent)
        grid:SetAllPoints(UIParent)
        grid:SetFrameStrata("BACKGROUND")
        grid.lines = {}
    end
    local spacing = em.GridSpacing()
    local n = 0
    local function Line(center, vertical, off)
        n = n + 1
        local l = grid.lines[n] or grid:CreateLine()
        grid.lines[n] = l
        -- Blizzard's line colour; the centre lines in orange.
        local c = EDIT_MODE_GRID_LINE_COLOR
        if center then
            l:SetColorTexture(1, 0.5, 0.05, 0.85)
        elseif c and c.GetRGBA then
            l:SetColorTexture(c:GetRGBA())
        else
            l:SetColorTexture(1, 1, 1, 0.25)
        end
        local x, y = vertical and off or 0, vertical and 0 or off
        l:SetStartPoint(vertical and "TOP" or "LEFT", grid, x, y)
        l:SetEndPoint(vertical and "BOTTOM" or "RIGHT", grid, x, y)
        l:SetThickness(LineThickness(grid, 1.2))
        l:Show()
    end
    Line(true, true, 0)
    Line(true, false, 0)
    for i = 1, math.floor(UIParent:GetWidth() / spacing / 2) do
        Line(false, true, i * spacing)
        Line(false, true, -i * spacing)
    end
    for i = 1, math.floor(UIParent:GetHeight() / spacing / 2) do
        Line(false, false, i * spacing)
        Line(false, false, -i * spacing)
    end
    for i = n + 1, #grid.lines do grid.lines[i]:Hide() end
    grid:Show()
end

-- Ends a drag: snaps it (Blizzard's Snap to Elements decides), then the
-- frame's own drop saves it and joins touching borders into one seam,
-- which wins over the snap. Applies so the move is an undo step.
local function Drop(f)
    if not f.asfDragging then return end
    f:StopMovingOrSizing()
    if f.asfSnap then
        local dx, dy = SnapFor(f, f.asfGrid)
        if dx ~= 0 or dy ~= 0 then
            local p, rel, rp, x, y = f:GetPoint()
            if p then
                local k = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
                f:ClearAllPoints()
                f:SetPoint(p, rel or UIParent, rp, x + dx / k, y + dy / k)
            end
        end
    end
    ShowGuides(nil, nil)
    f.asfRects = nil
    local stop = f:GetScript("OnDragStop")
    if stop then stop(f) end
    f.asfDragging = false
    config.ApplySettings()
end

local CORNERS = { "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }

local function NewOverlay(key, frame)
    local o = CreateFrame("Button", nil, UIParent)
    o.key, o.frame = key, frame
    o:SetFrameStrata("HIGH")
    o:RegisterForDrag("LeftButton")
    -- Two arms per corner: across, then down.
    o.corners = {}
    for _, pt in ipairs(CORNERS) do
        for _ = 1, 2 do
            local t = o:CreateTexture(nil, "OVERLAY")
            t:SetPoint(pt)
            t:Hide()
            o.corners[#o.corners + 1] = t
        end
    end



    -- Picked on press, as Blizzard's does, so press-and-drag moves it at once.
    o:SetScript("OnMouseDown", function(self)
        em.Select(self.key)
    end)
    o:SetScript("OnDragStart", function(self)
        local f = self.frame
        if em.selected ~= self.key or not f:IsMovable() then return end
        -- Only this frame moves; the bars under it stay (and can be snapped to).
        config.PinFollowers(self.key)
        -- Blizzard's settings as they are now, for this drag.
        local shown, spacing, snap = em.GridInfo()
        f.asfSnap, f.asfGrid = snap, shown and em.GridSpacing() or nil
        f.asfRects = em.SnapRects(f)
        f.asfDragging = true
        f:StartMoving()
        if snap then
            self:SetScript("OnUpdate", function(s)
                local _, _, lx, ly = SnapFor(s.frame, s.frame.asfGrid)
                ShowGuides(lx, ly)
            end)
        end
    end)
    o:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        Drop(self.frame)
    end)
    return o
end

-- Lights a bar up without touching the window: the open page's bar, or
-- none for a page that is not a bar (Profiles).
function em.Highlight(key)
    em.selected = schema.NAMES[key] and key or nil
    em.Repaint()
end

-- A bar clicked on screen: lit, and the window shows its page.
function em.Select(key)
    em.Highlight(key)
    if em.selected and config.SelectSection then config.SelectSection(em.selected) end
end

-- Moves the picked frame by whole screen pixels (Shift: 10).
function em.Nudge(dx, dy)
    local key = em.selected
    if not key then return end
    local px = core.PixelSize()
    local x, y = config.FrameOffset(key)
    config.PinFollowers(key)
    config.DB().positions[key] = { point = "CENTER", relPoint = "CENTER", x = x + dx * px, y = y + dy * px }
    config.ApplySettings()
    config.RefreshPanel()
end

local function KeyFrame()
    keys = CreateFrame("Frame", nil, UIParent)
    em.keys = keys
    keys:EnableKeyboard(true)
    keys:SetPropagateKeyboardInput(true)
    keys:SetScript("OnKeyDown", function(self, key)
        local handled = true
        -- Escape with a bar lit unlights it; otherwise it goes on to the
        -- game, which closes the window.
        if key == "ESCAPE" and em.selected then
            em.Highlight(nil)
        elseif (key == "UP" or key == "DOWN" or key == "LEFT" or key == "RIGHT") and em.selected then
            local n = IsShiftKeyDown() and 10 or 1
            em.Nudge((key == "LEFT" and -n) or (key == "RIGHT" and n) or 0,
                (key == "UP" and n) or (key == "DOWN" and -n) or 0)
        elseif key == "Z" and IsControlKeyDown() then
            em.Undo()
        else
            handled = false
        end
        -- Blocked in combat; edit mode closes before combat, this is a guard.
        if not InCombatLockdown() then self:SetPropagateKeyboardInput(not handled) end
    end)
end

-- The window's menu hands over its Edit mode button (ConfigPanel.lua).
function em.SetMenu(button)
    editButton = button
    em.UpdateButton()
end

-- The Edit mode button: lit and glowing while edit mode is switched on.
function em.UpdateButton()
    local b = editButton
    if not b then return end
    local on = not config.DB().edit_off
    b:SetLit(on)
    b:SetText(on and "Edit mode: On" or "Edit mode: Off")
    if b.glow then b.glow:SetShown(on) end
end

-- The Edit mode button's right-click: what grid and snapping follow, then
-- Undo and Revert all (greyed when there is nothing to take back).
function em.EditMenu(owner)
    if not (MenuUtil and MenuUtil.CreateContextMenu) then return end
    MenuUtil.CreateContextMenu(owner, function(_, root)
        root:CreateTitle(em.GridText())
        local u = root:CreateButton("Undo", function() em.Undo() end)
        if u.SetEnabled then u:SetEnabled(em.active and em.CanUndo()) end
        local r = root:CreateButton("Revert all", function() em.RevertAll() end)
        if r.SetEnabled then r:SetEnabled(em.active and em.HasChanges()) end
    end)
end

-- Frames switched off in their own options show dimmed while editing. Set
-- again every frame: the castbar and readout make themselves whole on each
-- cast or band change.
local DIM = 0.4
local dimmed = {}
-- The frames are made once at load; looked up once, not every frame.
local dimFrames
local DIM_KEYS = { "castbar", "bands" }
local function Dim()
    dimFrames = dimFrames or S.Frames()
    for _, key in ipairs(DIM_KEYS) do
        local f = dimFrames[key]
        if f then
            if IsOff(key) then
                f:SetAlpha(DIM)
                dimmed[f] = true
            elseif dimmed[f] then
                f:SetAlpha(1)
                dimmed[f] = nil
            end
        end
    end
end

-- An outline only exists while its frame is on screen: a frame switched
-- off and gone (the range check unticked) leaves nothing to click, and is
-- no longer the picked one.
local function SyncOverlays()
    for key, o in pairs(em.overlays) do
        local on = o.frame:IsVisible()
        if o:IsShown() ~= on then o:SetShown(on) end
        if not on and em.selected == key then em.Highlight(nil) end
    end
end

-- Every frame while editing.
local function Tick()
    Dim()
    SyncOverlays()
end

local function Undim()
    core.tickers.editmode = nil
    for f in pairs(dimmed) do f:SetAlpha(1) end
    dimmed = {}
    -- The readout sets its alpha only when it changes: make it set it again.
    if addon_data.bands then addon_data.bands.shownAlpha = nil end
end

local function ShowScreen(on)
    if on then
        if not keys then KeyFrame() end
        local frames = S.Frames()
        for _, key in ipairs(schema.SECTIONS) do
            local f = frames[key]
            if f then
                em.overlays[key] = em.overlays[key] or NewOverlay(key, f)
                em.overlays[key]:SetShown(f:IsVisible())
            end
        end
        em.Repaint()
        DrawGrid(not em.withBlizzard and (em.GridInfo()))
        keys:Show()
    else
        for _, o in pairs(em.overlays) do
            o:SetScript("OnUpdate", nil)
            Drop(o.frame)
            o:Hide()
        end
        DrawGrid(false)
    end
end

-- With the window (ConfigPanel.lua).
function em.Enter()
    if em.active then return end
    if InCombatLockdown() or UnitAffectingCombat("player") then
        Say("edit mode opens out of combat.")
        return
    end
    em.active = true
    em.BeginSession()
    addon_data.swing.SetPreview(true)
    -- A switched-off castbar and range check stay on screen while editing
    -- (dimmed), so they can be found, moved and switched back on.
    if addon_data.castbar and addon_data.castbar.SetEditPreview then
        addon_data.castbar.SetEditPreview(true)
    end
    if addon_data.bands then
        addon_data.bands.editPreview = true
        addon_data.bands.dirty = true
    end
    core.tickers.editmode = Tick
    ShowScreen(true)
    -- The open page's bar starts lit.
    em.Highlight(config.DB().last_section)
    em.UpdateButton()
end

-- keep false puts everything back as it was when edit mode opened.
function em.Exit(keep)
    if not em.active then return end
    -- First, so nothing below that fails can leave it catching keys in combat.
    if keys then keys:Hide() end
    em.selected = nil

    ShowScreen(false)
    Undim()
    addon_data.swing.SetPreview(false)
    if addon_data.castbar and addon_data.castbar.SetEditPreview then
        addon_data.castbar.SetEditPreview(false)
    end
    if addon_data.bands then
        addon_data.bands.editPreview = false
        addon_data.bands.dirty = true
    end
    em.EndSession(keep)
    em.active = false
    em.UpdateButton()
end

-- Combat ends edit mode at once, keeping what was changed: the real timers
-- must never hide behind the stand-ins. It comes back after the fight if
-- the window is still open.
core.RegisterEvent("PLAYER_REGEN_DISABLED", function()
    if em.active then em.Exit(true) end
end)
core.RegisterEvent("PLAYER_REGEN_ENABLED", function()
    if config.PanelShown and config.PanelShown() and not config.DB().edit_off then em.Enter() end
end)

-- Blizzard's Edit Mode opening and closing: while it is open its grid is
-- the one shown, so there are never two.
function em.OnBlizzardEnter()
    em.withBlizzard = true
    if em.active then DrawGrid(false) end
end

function em.OnBlizzardExit()
    em.withBlizzard = false
    if em.active then DrawGrid(em.GridInfo()) end
end

core.RegisterEvent("PLAYER_LOGIN", function()
    if not (EventRegistry and EventRegistry.RegisterCallback) then return end
    EventRegistry:RegisterCallback("EditMode.Enter", em.OnBlizzardEnter, em)
    EventRegistry:RegisterCallback("EditMode.Exit", em.OnBlizzardExit, em)
end)

--------------------------------------------------------------------------
-- Copy, paste, share (the buttons on each bar's page)
--------------------------------------------------------------------------

-- Account-wide, so a look copied on one character pastes on another. Kept
-- as a bar string, so whatever is in the saved file is checked on paste
-- exactly like a string from another player.
function em.Clip()
    if type(AppelSwingsForeverClipboard) ~= "table" then AppelSwingsForeverClipboard = {} end
    local c = AppelSwingsForeverClipboard
    if type(c.groups) ~= "table" then
        c.groups = {}
        for g, on in pairs(schema.DEFAULT_GROUPS) do c.groups[g] = on end
    end
    return c
end

local function Taken(key)
    return schema.Take(schema.Cfg(config.DB(), key), key, schema.ALL_GROUPS)
end

function em.Copy(key)
    em.Clip().string = schema.BarString(Taken(key))
    Say("copied " .. schema.NAMES[key] .. ".")
end

function em.Paste(key)
    local taken = schema.ParseBarString(em.Clip().string)
    if not taken then
        Say("nothing copied yet.")
        return
    end
    schema.Put(taken, schema.Cfg(config.DB(), key), key, em.Clip().groups)
    config.ApplySettings()
    config.RefreshPanel()
end

function em.Share(key)
    StaticPopup_Show("APPELSWINGSFOREVER_EXPORT", nil, nil, { string = schema.BarString(Taken(key)) })
end

-- A pasted bar string goes onto the clipboard, ready for Paste.
function em.LoadString(str)
    local taken, err = schema.ParseBarString(str)
    if not taken then
        Say(err)
        return false
    end
    em.Clip().string = schema.BarString(taken)
    Say(schema.NAMES[taken.section] .. "'s look is on the clipboard: Paste puts it on a bar.")
    return true
end

-- Paste's right-click: what a paste brings over, and pasting a string.
function em.PasteMenu(owner, key)
    if not (MenuUtil and MenuUtil.CreateContextMenu) then return end
    MenuUtil.CreateContextMenu(owner, function(_, root)
        root:CreateTitle("Paste only...")
        for _, g in ipairs(schema.GROUPS) do
            root:CreateCheckbox(schema.GROUP_NAMES[g] .. "  (" .. schema.GROUP_HINTS[g] .. ")",
                function() return em.Clip().groups[g] == true end,
                function() em.Clip().groups[g] = not em.Clip().groups[g] end)
        end
        root:CreateDivider()
        root:CreateButton("Paste", function() em.Paste(key) end)
        root:CreateButton("Paste a shared string...", function()
            StaticPopup_Show("APPELSWINGSFOREVER_IMPORT_BAR")
        end)
    end)
end

if StaticPopupDialogs then
    StaticPopupDialogs.APPELSWINGSFOREVER_IMPORT_BAR = {
        text = "Paste a bar's look here (Ctrl+V).",
        button1 = ACCEPT or "Accept",
        button2 = CANCEL or "Cancel",
        hasEditBox = true, editBoxWidth = 350, maxLetters = 0, maxBytes = 0,
        OnShow = function(self)
            local box = self.editBox or self.EditBox
            if box then box:SetText(""); box:SetFocus() end
        end,
        OnAccept = function(self)
            local box = self.editBox or self.EditBox
            em.LoadString(box and box:GetText() or "")
        end,
        EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
        timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }
end

