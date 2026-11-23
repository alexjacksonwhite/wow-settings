local addonName, NS = ...






local S = {}
NS.Solver = S

local floor, abs, max, min, sqrt, huge = math.floor, math.abs, math.max, math.min, math.sqrt, math.huge
local ipairs, tinsert = ipairs, table.insert

S.SPACING = 2




local H = { LEFT = -1, RIGHT = 1, TOPLEFT = -1, BOTTOMLEFT = -1, TOPRIGHT = 1, BOTTOMRIGHT = 1 }
local V = { TOP = 1, BOTTOM = -1, TOPLEFT = 1, TOPRIGHT = 1, BOTTOMLEFT = -1, BOTTOMRIGHT = -1 }

function S.PointToCenter(point, x, y, w, h)
    return x - (H[point] or 0) * w / 2, y - (V[point] or 0) * h / 2
end

function S.CenterToPoint(point, cx, cy, w, h)
    return cx + (H[point] or 0) * w / 2, cy + (V[point] or 0) * h / 2
end




function S.DragDelta(startPos, startCx, startCy, cx, cy)
    return (startPos.x or 0) + (cx - startCx), (startPos.y or 0) + (cy - startCy)
end









function S.Readout(pos)
    local a = pos.anchor
    if a then
        local x = a.mirrorX and (a.mirrorPosX or 0) or (a.offsetX or 0)
        local y = a.mirrorY and (a.mirrorPosY or 0) or (a.offsetY or 0)
        return floor(x + 0.5), floor(y + 0.5)
    end
    return floor((pos.x or 0) + 0.5), floor((pos.y or 0) + 0.5)
end



function S.NudgeStep(shift, ctrl)
    if ctrl then return 100 end
    if shift then return 10 end
    return 1
end




function S.SnapToGrid(x, y, gridSize)
    if not gridSize or gridSize <= 0 then return x, y end
    return floor(x / gridSize + 0.5) * gridSize, floor(y / gridSize + 0.5) * gridSize
end











function S.SnapRectToGrid(cx, cy, w, h, gridSize)
    if not gridSize or gridSize <= 0 then return cx, cy, nil, nil end
    local function best(center, half)
        local candidates = { center, center - half, center + half }
        local bestShift, bestAbs, bestLine = 0, math.huge, nil
        for _, v in ipairs(candidates) do
            local snapped = floor(v / gridSize + 0.5) * gridSize
            local shift = snapped - v
            if abs(shift) < bestAbs then bestAbs, bestShift, bestLine = abs(shift), shift, snapped end
        end
        return center + bestShift, bestLine
    end
    local nx, lineX = best(cx, w / 2)
    local ny, lineY = best(cy, h / 2)
    return nx, ny, lineX, lineY
end





function S.SnapToScreen(rect, screenW, screenH, threshold)
    local cx, cy = rect.x, rect.y
    local hw, hh = rect.w / 2, rect.h / 2
    local halfW, halfH = screenW / 2, screenH / 2
    local sx, sy = false, false
    local lineX, lineY
    local candX = { { cx, 0 }, { cx - hw, -halfW }, { cx + hw, halfW } }
    local candY = { { cy, 0 }, { cy - hh, -halfH }, { cy + hh, halfH } }
    local bestD = threshold
    for _, c in ipairs(candX) do
        local d = abs(c[1] - c[2])
        if d <= bestD then bestD = d; cx = rect.x + (c[2] - c[1]); sx = true; lineX = c[2] end
    end
    bestD = threshold
    for _, c in ipairs(candY) do
        local d = abs(c[1] - c[2])
        if d <= bestD then bestD = d; cy = rect.y + (c[2] - c[1]); sy = true; lineY = c[2] end
    end
    return cx, cy, sx, sy, lineX, lineY
end



function S.ClampToScreen(cx, cy, w, h, screenW, screenH)
    local hw, hh, halfW, halfH = w / 2, h / 2, screenW / 2, screenH / 2
    if cx + hw > halfW then cx = halfW - hw end
    if cx - hw < -halfW then cx = -halfW + hw end
    if cy + hh > halfH then cy = halfH - hh end
    if cy - hh < -halfH then cy = -halfH + hh end
    return cx, cy
end



function S.RectOverlapArea(a, b)
    local w = min(a.x + a.w / 2, b.x + b.w / 2) - max(a.x - a.w / 2, b.x - b.w / 2)
    local h = min(a.y + a.h / 2, b.y + b.h / 2) - max(a.y - a.h / 2, b.y - b.h / 2)
    if w > 0 and h > 0 then return w * h end
    return 0
end









function S.KeepOnScreen(cx, cy, w, h, screenW, screenH)
    local halfW, halfH = screenW / 2, screenH / 2
    local ow = min(cx + w / 2, halfW) - max(cx - w / 2, -halfW)
    local oh = min(cy + h / 2, halfH) - max(cy - h / 2, -halfH)
    if ow > 0 and oh > 0 then return cx, cy end
    return S.ClampToScreen(cx, cy, w, h, screenW, screenH)
end







function S.DockCandidates(proxy, panelW, panelH, gap)
    local top = proxy.y + proxy.h / 2
    return {
        { side = "right", x = proxy.x + proxy.w / 2 + gap + panelW / 2, y = top - panelH / 2 },
        { side = "left",  x = proxy.x - proxy.w / 2 - gap - panelW / 2, y = top - panelH / 2 },
        { side = "below", x = proxy.x, y = proxy.y - proxy.h / 2 - gap - panelH / 2 },
        { side = "above", x = proxy.x, y = proxy.y + proxy.h / 2 + gap + panelH / 2 },
    }
end





function S.BestDockSide(proxy, panelW, panelH, gap, obstacles, screenW, screenH)
    local halfW, halfH = screenW / 2, screenH / 2
    local best, bestOverlap
    for _, c in ipairs(S.DockCandidates(proxy, panelW, panelH, gap)) do
        if c.x - panelW / 2 >= -halfW and c.x + panelW / 2 <= halfW
        and c.y - panelH / 2 >= -halfH and c.y + panelH / 2 <= halfH then
            local rect = { x = c.x, y = c.y, w = panelW, h = panelH }
            local overlap = 0
            for _, o in ipairs(obstacles) do overlap = overlap + S.RectOverlapArea(rect, o) end
            if overlap == 0 then return c.side end
            if not bestOverlap or overlap < bestOverlap then best, bestOverlap = c.side, overlap end
        end
    end
    return best
end






local function seat(anchor, childW, childH, parent, spacing)

    if anchor.mode == "point" then
        local pt, rel = anchor.point or "CENTER", anchor.relPoint or "CENTER"
        local tx = parent.x + (H[rel] or 0) * parent.w / 2
        local ty = parent.y + (V[rel] or 0) * parent.h / 2
        return tx - (H[pt] or 0) * childW / 2, ty - (V[pt] or 0) * childH / 2
    end
    spacing = spacing or S.SPACING
    local hpw, hph = parent.w / 2, parent.h / 2
    local hcw, hch = childW / 2, childH / 2
    local edge, align = anchor.edge or "right", anchor.align or "center"
    local x, y = parent.x, parent.y
    if edge == "right" then x = parent.x + hpw + spacing + hcw
    elseif edge == "left" then x = parent.x - hpw - spacing - hcw
    elseif edge == "top" then y = parent.y + hph + spacing + hch
    elseif edge == "bottom" then y = parent.y - hph - spacing - hch end
    if edge == "right" or edge == "left" then
        if align == "start" then y = parent.y + hph - hch
        elseif align == "end" then y = parent.y - hph + hch end
    else
        if align == "start" then x = parent.x - hpw + hcw
        elseif align == "end" then x = parent.x + hpw - hcw end
    end
    return x, y
end

local function validParent(parent)
    return parent and parent.w and parent.h and parent.w > 0 and parent.h > 0
end




function S.Resolve(anchor, childW, childH, parent, spacing)
    if not validParent(parent) then return nil end
    local x, y = seat(anchor, childW, childH, parent, spacing)
    x, y = x + (anchor.offsetX or 0), y + (anchor.offsetY or 0)
    if anchor.mirrorX then x = S.Reflect(parent.x, anchor.mirrorPosX or 0) end
    if anchor.mirrorY then y = S.Reflect(parent.y, anchor.mirrorPosY or 0) end
    return x, y
end




function S.OffsetsFor(anchor, childW, childH, parent, spacing, cx, cy)
    if not validParent(parent) then return nil end
    local x, y = seat(anchor, childW, childH, parent, spacing)
    return cx - x, cy - y
end


















function S.Reflect(c, line) return 2 * line - c end



function S.MirrorLine(c1, c2) return (c1 + c2) / 2 end







function S.MirrorClampAxis(c, half, partnerHalf, line, screenHalf)
    local lo = max(-screenHalf + half, 2 * line - screenHalf + partnerHalf)
    local hi = min(screenHalf - half, 2 * line + screenHalf - partnerHalf)
    if lo > hi then return c end
    if c < lo then return lo end
    if c > hi then return hi end
    return c
end


















local IN_PLACE_ALIGNS = { "start", "center", "end" }

function S.AnchorInPlace(child, target, spacing)
    spacing = spacing or S.SPACING
    local function asPoint()
        return {
            mode = "point", point = "CENTER", relPoint = "CENTER",
            offsetX = child.x - target.x, offsetY = child.y - target.y,
        }
    end
    if target.w <= 0 or target.h <= 0 then return asPoint() end

    local gapR = (child.x - target.x) - (target.w + child.w) / 2
    local gapL = (target.x - child.x) - (target.w + child.w) / 2
    local gapT = (child.y - target.y) - (target.h + child.h) / 2
    local gapB = (target.y - child.y) - (target.h + child.h) / 2
    local edge, gap = "right", gapR
    if gapL > gap then edge, gap = "left", gapL end
    if gapT > gap then edge, gap = "top", gapT end
    if gapB > gap then edge, gap = "bottom", gapB end
    if gap < 0 then return asPoint() end

    local sideways = (edge == "right" or edge == "left")
    local bestAlign, bestCost, bestX, bestY
    for _, align in ipairs(IN_PLACE_ALIGNS) do
        local rx, ry = S.Resolve({ edge = edge, align = align }, child.w, child.h, target, spacing)
        local cost = sideways and abs(child.y - ry) or abs(child.x - rx)
        if not bestCost or cost < bestCost then
            bestAlign, bestCost, bestX, bestY = align, cost, rx, ry
        end
    end


    local span = sideways and (target.h + child.h) / 2 or (target.w + child.w) / 2
    if bestCost > span then return asPoint() end

    return { edge = edge, align = bestAlign, offsetX = child.x - bestX, offsetY = child.y - bestY }
end





local EDGES = { "right", "left", "top", "bottom" }
local ALIGNS = { "start", "center", "end" }

function S.SnapZones(targetId, target, dragW, dragH, spacing, isOccupied)
    local zones = {}
    if not target or target.w <= 0 or target.h <= 0 then return zones end
    for _, edge in ipairs(EDGES) do
        for _, align in ipairs(ALIGNS) do
            local x, y = S.Resolve({ edge = edge, align = align }, dragW, dragH, target, spacing)
            tinsert(zones, {
                target = targetId, edge = edge, align = align, x = x, y = y,
                occupied = (isOccupied and isOccupied(edge, align)) or false,
            })
        end
    end
    return zones
end



function S.BestZone(cx, cy, w, h, zones, minFraction)
    local hw, hh = w / 2, h / 2
    local dl, dr, dt, db = cx - hw, cx + hw, cy + hh, cy - hh
    local best, bestArea = nil, 0
    for _, z in ipairs(zones) do
        if not z.occupied then
            local ol, orr = max(dl, z.x - hw), min(dr, z.x + hw)
            local ob, ot = max(db, z.y - hh), min(dt, z.y + hh)
            if orr > ol and ot > ob then
                local area = (orr - ol) * (ot - ob)
                if area > bestArea then best, bestArea = z, area end
            end
        end
    end
    if best and bestArea >= w * h * (minFraction or 0.1) then return best, bestArea end
    return nil, 0
end











local EPSILON = 1e-9





function S.NearestZone(cx, cy, w, h, zones, snapDistance)
    snapDistance = snapDistance or 0
    local hw, hh = w / 2, h / 2
    local dl, dr, dt, db = cx - hw, cx + hw, cy + hh, cy - hh
    local best, bestDist, bestArea = nil, huge, -1
    for _, z in ipairs(zones) do
        if not z.occupied then
            local dx, dy = cx - z.x, cy - z.y
            local dist = sqrt(dx * dx + dy * dy)
            if dist <= snapDistance + EPSILON then
                local ol, orr = max(dl, z.x - hw), min(dr, z.x + hw)
                local ob, ot = max(db, z.y - hh), min(dt, z.y + hh)
                local area = (orr > ol and ot > ob) and (orr - ol) * (ot - ob) or 0
                if dist < bestDist - EPSILON or (dist <= bestDist + EPSILON and area > bestArea) then
                    best, bestDist, bestArea = z, dist, area
                end
            end
        end
    end
    if best then return best, bestDist, bestArea end
    return nil
end




function S.AnchorPointOnTarget(anchor, target)
    if not target then return nil end
    local hw, hh = target.w / 2, target.h / 2
    if anchor.mode == "point" then
        local rel = anchor.relPoint or "CENTER"
        return S.CenterToPoint(rel, target.x, target.y, target.w, target.h)
    end
    local edge, align = anchor.edge or "right", anchor.align or "center"
    local x, y = target.x, target.y
    if edge == "right" then x = target.x + hw
    elseif edge == "left" then x = target.x - hw
    elseif edge == "top" then y = target.y + hh
    elseif edge == "bottom" then y = target.y - hh end
    if edge == "right" or edge == "left" then
        if align == "start" then y = target.y + hh elseif align == "end" then y = target.y - hh end
    else
        if align == "start" then x = target.x - hw elseif align == "end" then x = target.x + hw end
    end
    return x, y
end




function S.WouldCreateCycle(parentOf, childId, targetId)
    local cur, seen = targetId, {}
    while cur do
        if cur == childId then return true end
        if seen[cur] then return false end
        seen[cur] = true
        cur = parentOf(cur)
    end
    return false
end


function S.ResolutionOrder(ids, parentOf)
    local set = {}
    for _, id in ipairs(ids) do set[id] = true end
    local order, state = {}, {}
    local function visit(id)
        if state[id] == 2 then return true end
        if state[id] == 1 or state[id] == 3 then return false end
        state[id] = 1
        local p = parentOf(id)
        local ok = true
        if p and set[p] then ok = visit(p) end
        if ok then state[id] = 2; tinsert(order, id) else state[id] = 3 end
        return ok
    end
    for _, id in ipairs(ids) do visit(id) end
    return order
end

function S.ProximityFactor(dist, maxDist)
    if dist >= maxDist then return 0 end
    return 1 - dist / maxDist
end










S.TETHER_HOLD = 2
S.TETHER_SNAP = 4




function S.TetherState(dist, snapDistance)
    if not snapDistance or snapDistance <= 0 then return "held" end
    if dist <= snapDistance * S.TETHER_HOLD then return "held" end
    if dist <= snapDistance * S.TETHER_SNAP then return "strained" end
    return "snapped"
end



function S.TetherStrain(dist, snapDistance)
    if not snapDistance or snapDistance <= 0 then return 0 end
    local a, b = snapDistance * S.TETHER_HOLD, snapDistance * S.TETHER_SNAP
    if dist <= a then return 0 end
    if dist >= b then return 1 end
    return (dist - a) / (b - a)
end
