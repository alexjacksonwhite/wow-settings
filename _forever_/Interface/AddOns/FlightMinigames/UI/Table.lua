local _, ns = ...

-- The games' table: the wood both games are set into (Peg'gul's first, GemWaves's since), and
-- the cuts made in it for the pieces that sit in the wood. The wood lies on the window's own
-- ground, under its metal border: a plate along the top under the title band, a rail down
-- either side of the playfield and a tray along the foot. Every piece is the client's own art
-- or drawn; no texture files.

local Arcade, Media = ns.Arcade, ns.Media

local Table = {}
ns.Table = Table

-- A game that wants the rails asks the window for `sidePad` either side of its field; the
-- ground then runs Table.RAIL past the field (its own 7 and the pad), WOOD_TOP above the field
-- (under the title band) and WOOD_FOOT below it; with the sidebar open the wood stops
-- WOOD_SIDEBAR short of the ground's right edge, at the field's edge: the sidebar's own wood
-- takes the room from there, the sidebar centred in it (a RAIL either side).
Table.SIDE_PAD = 10
Table.RAIL = 7 + Table.SIDE_PAD
Table.WOOD_TOP, Table.WOOD_FOOT, Table.WOOD_SIDEBAR = 29, 8, ns.Window.SIDEBAR_W + 2 * Table.RAIL
if Media.RETAIL then Table.WOOD_TOP, Table.WOOD_FOOT = 26, 13 end      -- (its ground runs 3 less up and 5 more down)
Table.MENU_DIM = 0.12      -- how much of the wood's light is left under a menu

local HasAtlas = Media.HasAtlas

-- The desk: the wood band across the top of the client's own group finder
-- (groupfinder-roles-background, Forever only), else retail's hunter stable topper (wood-topper,
-- the same dark planks over an ember glow), cropped to a strip through its middle so the grain
-- keeps its proportions on a long thin plate; else a flat walnut. w, h: the plate's size.
-- `skip`: how much of the band's top (its pale, lit edge) to leave off, 0-1.
-- `side`: "LEFT" or "RIGHT" for a rail down the board's side: the grain turned to run down it,
-- through the band's dark middle only (no lit edges), the right rail turned the other way round.
-- Returns the wood and the lift over it (to show and hide together).
-- Each desk: its atlas, how much of the band's left end to leave off (the topper's round
-- notch), and the lift added over it (the group finder's band is dark for a plate this thin).
Table.DESKS = {
    { atlas = "groupfinder-roles-background", cropLeft = 0, lift = 0.35 },
    { atlas = "wood-topper", cropLeft = 0.06, lift = 0 },
}
function Table.Desk(tex, w, h, skip, side)
    local desk
    for _, d in ipairs(Table.DESKS) do
        if HasAtlas(d.atlas) then desk = d; break end
    end
    local info = desk and C_Texture.GetAtlasInfo(desk.atlas)
    local file = info and (info.file or info.filename)
    local lift
    if file and w and h and h > 0 then
        local l, r, t, b = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
        l = l + (r - l) * desk.cropLeft
        local frac = side and 0.5 or 1      -- the whole band, squashed: its grain runs along it, and its edges are the light
        t = t + (b - t) * (skip or 0)
        local mid, half = (t + b) / 2, (b - t) * frac / 2
        local function Lay(t2)
            t2:SetTexture(file)
            if side == "LEFT" then          -- down the rail is along the grain
                t2:SetTexCoord(l, mid - half, r, mid - half, l, mid + half, r, mid + half)
            elseif side == "RIGHT" then
                t2:SetTexCoord(r, mid + half, l, mid + half, r, mid - half, l, mid - half)
            else
                t2:SetTexCoord(l, r, mid - half, mid + half)
            end
        end
        Lay(tex)
        tex:SetVertexColor(1, 1, 1)
        -- a dark band: the same grain added over itself lifts it
        local _, sub = tex:GetDrawLayer()
        lift = tex:GetParent():CreateTexture(nil, "BACKGROUND", nil, math.min(7, (sub or 0) + 1))
        Lay(lift)
        lift:SetBlendMode("ADD")
        lift:SetAlpha(desk.lift)
        lift:SetAllPoints(tex)
    elseif info then
        tex:SetAtlas(desk.atlas)
    else
        tex:SetColorTexture(0.16, 0.11, 0.07, 1)
    end
    tex:SetAlpha(1)
    return tex, lift
end

-- A game's wood, every piece of it, so a menu can dim it with the board: the menu's own dim
-- lies over the field alone, so the wood round it is darkened by as much.
-- woods:Add(tex, ...); woods:Dim(on, keepTray) (`keepTray`: the tray's wood stays lit).
local Woods = {}
Woods.__index = Woods
function Table.Woods() return setmetatable({}, Woods) end
function Woods:Add(...)
    for i = 1, select("#", ...) do
        local t = select(i, ...)
        if t then self[#self + 1] = t end
    end
end
function Woods:Dim(on, keepTray)
    for _, t in ipairs(self) do
        local k = (on and not (keepTray and t.tray)) and Table.MENU_DIM or 1
        t:SetVertexColor(k, k, k)
    end
end

-- Window art that belongs to a game: shown and hidden with `with` (`fit` lays it out again first).
function Table.ShowWith(with, a, b, fit)
    local function Set(shown)
        if shown and fit then fit() end
        a:SetShown(shown)
        if b then b:SetShown(shown) end
    end
    with:HookScript("OnShow", function() Set(true) end)
    with:HookScript("OnHide", function() Set(false) end)
    Set(with:IsVisible())
end

-- Wood laid on the window's own ground, under its metal border, pinned to the ground's `edge`
-- ("TOP" or "BOTTOM") and `height` deep, so it fills the frame to the border and never past it.
-- It runs the ground's full width with the sidebar folded away, and stops at the right rail's
-- outer edge with the sidebar open. It shows and hides with `with` (the game's own frame).
function Table.ChromeWood(woods, with, edge, height, skip)
    local win = ns.Window
    local ground = win.ground
    local wood = win.chrome:CreateTexture(nil, "BACKGROUND", nil, 2)
    local _, lift = Table.Desk(wood, Arcade.FIELD_W + 2 * Table.RAIL, height, skip)
    woods:Add(wood, lift)
    wood.tray = edge == "BOTTOM"
    if lift then lift.tray = wood.tray end
    wood:SetHeight(height)
    local function Fit()
        wood:ClearAllPoints()
        wood:SetPoint(edge .. "LEFT", ground, edge .. "LEFT")
        wood:SetPoint(edge .. "RIGHT", ground, edge .. "RIGHT", win.sidebar:IsShown() and -Table.WOOD_SIDEBAR or 0, 0)
    end
    Table.ShowWith(with, wood, lift, Fit)
    hooksecurefunc(win, "ApplyFold", Fit)
    return wood
end

-- The side rails, down either side of the field from `top` below its top to `bottom` above its
-- foot (between the plate's wood and the tray's): wood on the window's ground, its grain turned
-- to run down them, filling the room the window leaves either side of the field (Table.RAIL)
-- out to the metal border. Each end butts against the plate or the tray in a dark seam.
function Table.ChromeRails(woods, with, top, bottom)
    local win = ns.Window
    local field = win.field
    for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local rail = win.chrome:CreateTexture(nil, "BACKGROUND", nil, 2)
        local _, lift = Table.Desk(rail, Table.RAIL, Arcade.FIELD_H - top, nil, side)
        woods:Add(rail, lift)
        local out = side == "LEFT" and -Table.RAIL or Table.RAIL
        local inner = side == "LEFT" and "LEFT" or "RIGHT"
        rail:SetPoint("TOP" .. inner, field, "TOP" .. inner, out, -top)
        rail:SetPoint("BOTTOM" .. inner, field, "BOTTOM" .. inner, out, bottom or 0)
        rail:SetWidth(Table.RAIL)
        Table.ShowWith(with, rail, lift)
        for _, e in ipairs({ "TOP", "BOTTOM" }) do
            local seam = win.chrome:CreateTexture(nil, "BACKGROUND", nil, 4)
            seam:SetColorTexture(0, 0, 0, 0.45)
            seam:SetPoint(e .. "LEFT", rail, e .. "LEFT")
            seam:SetPoint(e .. "RIGHT", rail, e .. "RIGHT")
            seam:SetHeight(1)
            Table.ShowWith(with, seam)
        end
    end
end

-- A recess cut into the wood for `region` to sit in, `pad` wider all round (`padY`, else `pad`,
-- above and below). Light falls from above: a dark floor, its upper wall in deep shadow and its
-- side walls in a lighter one, its lower wall catching the light; outside the cut the wood's edge
-- is shaded along the top and lit along the bottom. Even left to right, so whatever sits in it
-- reads as centred. Drawn on `owner` in `layer` from sublevel `sub` (to sub + 1). Returns its
-- textures, to show and hide with what sits in it. `floorColor`: the floor's colour, else a deep brown.
local FLOOR = { 0.13, 0.07, 0.03 }
function Table.Recess(owner, region, layer, sub, pad, floorAlpha, padY, floorColor)
    padY = padY or pad
    local parts = {}
    local function tex(s2, a, b, c, d)
        local t = owner:CreateTexture(nil, layer, nil, s2)
        if d then t:SetColorTexture(a, b, c, d) end
        parts[#parts + 1] = t
        return t
    end
    -- a deep brown floor, the same wood in shadow rather than a hole through it
    local fc = floorColor or FLOOR
    local floor = tex(sub, fc[1], fc[2], fc[3], floorAlpha or 0.7)
    floor:SetPoint("TOPLEFT", region, "TOPLEFT", -pad, padY)
    floor:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", pad, -padY)
    -- the cut's walls, inside the floor
    local upper = tex(sub + 1)
    Media.Gradient(upper, "VERTICAL", { 0, 0, 0, 0 }, { 0, 0, 0, 0.7 })
    upper:SetPoint("TOPLEFT", floor, "TOPLEFT")
    upper:SetPoint("TOPRIGHT", floor, "TOPRIGHT")
    upper:SetHeight(5)
    for _, e in ipairs({ "LEFT", "RIGHT" }) do
        local wall = tex(sub + 1)
        local dark, clear = { 0, 0, 0, 0.4 }, { 0, 0, 0, 0 }
        Media.Gradient(wall, "HORIZONTAL", e == "LEFT" and dark or clear, e == "LEFT" and clear or dark)
        wall:SetPoint("TOP" .. e, floor, "TOP" .. e)
        wall:SetPoint("BOTTOM" .. e, floor, "BOTTOM" .. e)
        wall:SetWidth(3)
    end
    local lower = tex(sub + 1, 1, 0.84, 0.58, 0.16)      -- the lower wall, lit
    lower:SetPoint("BOTTOMLEFT", floor, "BOTTOMLEFT", 1, 0)
    lower:SetPoint("BOTTOMRIGHT", floor, "BOTTOMRIGHT", -1, 0)
    lower:SetHeight(1)
    -- the wood's edge round the cut: a dark seam along the top, a bright one along the foot
    local brow = tex(sub, 0, 0, 0, 0.45)
    brow:SetPoint("BOTTOMLEFT", floor, "TOPLEFT", -1, 0)
    brow:SetPoint("BOTTOMRIGHT", floor, "TOPRIGHT", 1, 0)
    brow:SetHeight(1)
    for _, e in ipairs({ "LEFT", "RIGHT" }) do
        local side = tex(sub, 0, 0, 0, 0.25)
        local o = e == "LEFT" and "RIGHT" or "LEFT"
        side:SetPoint("TOP" .. o, floor, "TOP" .. e, 0, 1)
        side:SetPoint("BOTTOM" .. o, floor, "BOTTOM" .. e)
        side:SetWidth(1)
    end
    local lip = tex(sub, 1, 0.84, 0.58, 0.3)
    lip:SetPoint("TOPLEFT", floor, "BOTTOMLEFT", -1, 0)
    lip:SetPoint("TOPRIGHT", floor, "BOTTOMRIGHT", 1, 0)
    lip:SetHeight(1)
    return parts
end

-- The shadow the recess's upper wall throws down over the top of what sits in it: on `frame`
-- (above that thing's own art) over `region` grown by `grow` (`growY`, else `grow`, above).
-- Returns its textures.
function Table.Lid(frame, region, grow, depth, growY)
    growY = growY or grow
    local shade = frame:CreateTexture(nil, "OVERLAY", nil, 6)
    Media.Gradient(shade, "VERTICAL", { 0, 0, 0, 0 }, { 0, 0, 0, 0.55 })
    shade:SetPoint("TOPLEFT", region, "TOPLEFT", -grow, growY)
    shade:SetPoint("TOPRIGHT", region, "TOPRIGHT", grow, growY)
    shade:SetHeight(depth or 5)
    return shade
end

-- A bar's divider as the client's own experience bar draws its dividers: the live bar's divider
-- art where there is one, else a thin pale line the bar's height. `h` is the bar's height.
function Table.XPDivider(t, h)
    for _, atlas in ipairs({ "UI-HUD-ExperienceBar-Divider", "UI-HUD-ExperienceBar-Frame-Divider" }) do
        if HasAtlas(atlas) then
            t:SetAtlas(atlas)
            t:SetSize(3, h + 2)
            return t
        end
    end
    t:SetColorTexture(0.8, 0.78, 0.72, 1)
    t:SetSize(1, h)
    return t
end

-- The board's frame: the group finder's own inner border (common-insideframe), the thin bronze trim
-- with the curled corners that sets its body off from the band above. `cropTop`: how much of its
-- dark outer lip to leave off along the top, in pixels of the `h` it is drawn at, so its trim
-- meets whatever sits on it instead of standing a dark band off it.
function Table.InsideFrame(owner, l, t, r, b, cropTop, h)
    if not HasAtlas("common-insideframe") then return end
    local border = owner:CreateTexture(nil, "OVERLAY", nil, 7)
    border:SetAtlas("common-insideframe")
    border:SetPoint("TOPLEFT", l, t)
    border:SetPoint("BOTTOMRIGHT", r, b)
    if cropTop and h and h > cropTop then
        local ulx, uly, llx, lly, urx = border:GetTexCoord()
        if ulx and lly and urx and ulx == llx then      -- not turned: plain left, right, top, bottom
            border:SetTexCoord(ulx, urx, uly + (lly - uly) * cropTop / h, lly)
        end
    end
    return border
end

-- The bronze trim along a plate's lower edge, bright in the middle and fading to either end:
-- two 2-pixel strips on `owner` under `region`, from (`y` above) its foot.
function Table.Trim(owner, region, layer, sub, y)
    for i, pair in ipairs({ { "BOTTOMLEFT", "BOTTOM" }, { "BOTTOM", "BOTTOMRIGHT" } }) do
        local t = owner:CreateTexture(nil, layer, nil, sub)
        local dim, bright = { 0.62, 0.47, 0.25, 0.35 }, { 0.86, 0.66, 0.3, 0.95 }
        Media.Gradient(t, "HORIZONTAL", i == 1 and dim or bright, i == 1 and bright or dim)
        t:SetPoint("TOPLEFT", region, pair[1], 0, y or 1)
        t:SetPoint("TOPRIGHT", region, pair[2], 0, y or 1)
        t:SetHeight(2)
    end
end
