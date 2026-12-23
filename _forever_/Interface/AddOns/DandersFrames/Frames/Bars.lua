local addonName, DF = ...







local InCombatLockdown = InCombatLockdown
local UnitIsAFK = UnitIsAFK
local UnitGroupRolesAssigned = UnitGroupRolesAssigned
local UnitIsGroupLeader = UnitIsGroupLeader
local UnitIsGroupAssistant = UnitIsGroupAssistant
local GetRaidTargetIndex = GetRaidTargetIndex
local GetReadyCheckStatus = GetReadyCheckStatus
local SetRaidTargetIconTexture = SetRaidTargetIconTexture
local UnitClass = UnitClass
local issecretvalue = issecretvalue or function() return false end
local pcall = pcall

local ResolveBarTextureForFill = function(...) return DF:ResolveBarTextureForFill(...) end

























function DF:ShouldShowResourceBar(unit, db, roleOverride, classOverride, selfOverride, frame)
    if not db.resourceBarEnabled then return false end






    local soloScoped = selfOverride
    if soloScoped == nil then
        if frame and frame.isPinnedFrame then
            soloScoped = true
        else
            local isSelf = unit and DF.UnitIsUnit(unit, "player")
            if issecretvalue(isSelf) then isSelf = false end
            soloScoped = isSelf and true or false
        end
    end



    local roleAllowed = false
    local hasAnyRoleFilter = db.resourceBarShowHealer or db.resourceBarShowTank or db.resourceBarShowDPS

    if frame and frame.dfStandalone then
        roleAllowed = true
    elseif hasAnyRoleFilter then








        local role = roleOverride or DF:GetUnitRole(unit)
        local inSoloMode = not IsInGroup() and not IsInRaid()

        if inSoloMode and soloScoped and db.resourceBarShowInSoloMode then
            roleAllowed = true
        elseif role == "HEALER" then
            roleAllowed = db.resourceBarShowHealer == true
        elseif role == "TANK" then
            roleAllowed = db.resourceBarShowTank == true
        elseif role == "DAMAGER" then
            roleAllowed = db.resourceBarShowDPS == true
        elseif not role or role == "NONE" then

            roleAllowed = db.resourceBarShowDPS == true
        end
    else
        local inSoloMode = not IsInGroup() and not IsInRaid()
        roleAllowed = inSoloMode and soloScoped and db.resourceBarShowInSoloMode == true
    end

    if not roleAllowed then return false end


    local classFilter = db.resourceBarClassFilter
    if classFilter then



        local classToken = classOverride





        if not classToken and unit then
            local _
            _, classToken = UnitClass(unit)




            if issecretvalue(classToken) then classToken = nil end
        end
        if classToken and classFilter[classToken] == false then
            return false
        end
    end

    return true
end

















DF.DETACHED_BAR_POINT = {
    TOP = "BOTTOM", BOTTOM = "TOP", LEFT = "RIGHT", RIGHT = "LEFT", CENTER = "CENTER",
    TOPLEFT = "BOTTOMLEFT", TOPRIGHT = "BOTTOMRIGHT",
    BOTTOMLEFT = "TOPLEFT", BOTTOMRIGHT = "TOPRIGHT",
}

function DF:IsResourceBarDetached(frame, db)
    return (frame and frame.dfStandalone and db and db.resourceBarDetached) and true or false
end










DF.RESOURCE_BAR_ROOM_LEVEL = 12
function DF:ResolveResourceBarLevelOffset(frame, db)
    if DF:GetResourceBarRoomEdge(db, frame) then
        return tonumber(db.resourceBarStripFrameLevel) or DF.RESOURCE_BAR_ROOM_LEVEL
    end
    return (db and db.resourceBarFrameLevel) or 20
end

function DF:LayoutResourceBar(frame, db)
    local bar = frame and frame.dfPowerBar
    if not bar then return end

    bar:Show()
    bar:ClearAllPoints()


    DF:SafeSetStatusBarTexture(bar, db.resourceBarTexture or "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist")


    local resourceOrient = db.resourceBarOrientation or "HORIZONTAL"
    bar:SetOrientation(resourceOrient)
    bar:SetReverseFill(db.resourceBarReverseFill)


    DF:ApplyBarFillOrientation(bar, resourceOrient == "VERTICAL")

    if DF:BarTextureLayersWanted(bar, db, "resourceBar") then
        DF:ApplyBarTextureLayers(bar, "resourceBar", db, { span = bar, isVertical = resourceOrient == "VERTICAL" })
    end

    local isVertical = (db.resourceBarOrientation == "VERTICAL")
    local length = db.resourceBarWidth or 50
    local thickness = db.resourceBarHeight or 4
    local ppLength = db.pixelPerfect and DF:PixelPerfect(length) or length
    local ppThickness = db.pixelPerfect and DF:PixelPerfect(thickness) or thickness






    local padding = db.framePadding or 0
    local frameWidth = frame.dfPinnedWidth or db.frameWidth or 120
    local frameHeight = frame.dfPinnedHeight or db.frameHeight or 50
    if db.pixelPerfect and DF.PixelPerfect then
        frameWidth = DF:PixelPerfect(frameWidth)
        frameHeight = DF:PixelPerfect(frameHeight)
        padding = DF:PixelPerfect(padding)
    end
    local healthBarWidth = frameWidth - (2 * padding)
    local healthBarHeight = frameHeight - (2 * padding)


    local borderInset = 0
    if db.frameShowBorder ~= false then
        borderInset = db.frameBorderSize or 1
    end



    local bInset = db.pixelPerfect and DF:PixelPerfect(borderInset) or borderInset

    local anchor = db.resourceBarAnchor or "CENTER"
    local offX = db.resourceBarX or 0
    local offY = db.resourceBarY or 0






































    local edgeInset = padding
    if (db.resourceBarMatchAdjustFrameBorder or DF:BarsInsideFrameBorder(db)) and db.frameShowBorder ~= false then
        edgeInset = math.max(padding, bInset)
    end

    local roomEdge = DF:GetResourceBarRoomEdge(db, frame)

    if DF:IsResourceBarDetached(frame, db) then



        local w = db.resourceBarDetachedMatchWidth ~= false and frameWidth
            or (tonumber(db.resourceBarDetachedWidth) or frameWidth)
        local h = tonumber(db.resourceBarDetachedHeight) or 8
        if db.pixelPerfect then w, h = DF:PixelPerfect(w), DF:PixelPerfect(h) end
        if w < 1 then w = 1 end
        if h < 1 then h = 1 end
        bar:SetSize(w, h)
        local point = db.resourceBarDetachedAnchor or "BOTTOM"
        if not DF.DETACHED_BAR_POINT[point] then point = "BOTTOM" end
        bar:SetPoint(DF.DETACHED_BAR_POINT[point], frame, point,
            tonumber(db.resourceBarDetachedX) or 0, tonumber(db.resourceBarDetachedY) or 0)
    elseif roomEdge then










        local p = DF:GetResourceBarStripInset(db)
        local sx = tonumber(db.resourceBarStripX) or 0
        local sy = tonumber(db.resourceBarStripY) or 0
        local across = roomEdge == "BOTTOM" or roomEdge == "TOP"
        local function seat(point)
            local x = point:find("LEFT") and p or (point:find("RIGHT") and -p or 0)
            local y = point:find("BOTTOM") and p or (point:find("TOP") and -p or 0)
            bar:SetPoint(point, frame, point, x + sx, y + sy)
        end
        if across then bar:SetHeight(ppThickness) else bar:SetWidth(ppThickness) end
        if db.resourceBarMatchWidth then
            if across then
                seat(roomEdge .. "LEFT"); seat(roomEdge .. "RIGHT")
            else
                seat("TOP" .. roomEdge); seat("BOTTOM" .. roomEdge)
            end
        elseif across then
            bar:SetWidth(ppLength)
            seat(roomEdge .. (anchor:find("LEFT") and "LEFT" or (anchor:find("RIGHT") and "RIGHT" or "")))
        else
            bar:SetHeight(ppLength)
            seat((anchor:find("TOP") and "TOP" or (anchor:find("BOTTOM") and "BOTTOM" or "")) .. roomEdge)
        end
    elseif isVertical then

        bar:SetWidth(ppThickness)
        if db.resourceBarMatchWidth and healthBarHeight > 1 then
            local topPoint, bottomPoint
            if anchor:find("LEFT") then topPoint, bottomPoint = "TOPLEFT", "BOTTOMLEFT"
            elseif anchor:find("RIGHT") then topPoint, bottomPoint = "TOPRIGHT", "BOTTOMRIGHT"
            else topPoint, bottomPoint = "TOP", "BOTTOM" end
            bar:SetPoint(topPoint, frame, topPoint, offX, -edgeInset + offY)
            bar:SetPoint(bottomPoint, frame, bottomPoint, offX, edgeInset + offY)
        else
            bar:SetHeight(ppLength)
            bar:SetPoint(anchor, frame, anchor, offX, offY)
        end
    else
        bar:SetHeight(ppThickness)
        if db.resourceBarMatchWidth and healthBarWidth > 1 then
            local leftPoint, rightPoint
            if anchor:find("TOP") then leftPoint, rightPoint = "TOPLEFT", "TOPRIGHT"
            elseif anchor:find("BOTTOM") then leftPoint, rightPoint = "BOTTOMLEFT", "BOTTOMRIGHT"
            else leftPoint, rightPoint = "LEFT", "RIGHT" end
            bar:SetPoint(leftPoint, frame, leftPoint, edgeInset + offX, offY)
            bar:SetPoint(rightPoint, frame, rightPoint, -edgeInset + offX, offY)
        else
            bar:SetWidth(ppLength)
            bar:SetPoint(anchor, frame, anchor, offX, offY)
        end
    end

    bar:SetFrameLevel(frame:GetFrameLevel() + DF:ResolveResourceBarLevelOffset(frame, db))
    if bar.border then
        bar.border:SetFrameLevel(bar:GetFrameLevel() + 1)
    end


    if bar.bg then
        if db.resourceBarBackgroundEnabled ~= false then
            bar.bg:Show()
            local bgC = db.resourceBarBackgroundColor or {r = 0.1, g = 0.1, b = 0.1, a = 0.8}
            bar.bg:SetColorTexture(bgC.r, bgC.g, bgC.b, bgC.a or 0.8)
        else
            bar.bg:Hide()
        end
    end




    if bar.border then
        DF.Border:Apply(bar.border, DF.Border:BuildSpec(db, "resourceBar", {
            unit  = frame.unit,
            frame = frame,
        }))
    end


    if bar.dfManaStrip then
        DF:LayoutManaStrip(frame, db)
    end




    if DF.SyncHealthBarRect then
        DF:SyncHealthBarRect(frame, db)
    end
end

function DF:ApplyResourceBarLayout(frame)
    if not frame then return end


    local db = DF:GetFrameDB(frame)


    if not frame.dfPowerBar then return end
    local bar = frame.dfPowerBar



    if not db.resourceBarEnabled then
        DF:NoteResourceBarWanted(frame, false)
        DF:SyncHealthBarRect(frame, db)
        bar:Hide() return
    end
    if not frame.unit then bar:Hide() return end

    local wanted = DF:ShouldShowResourceBar(frame.unit, db, nil, nil, nil, frame)
    DF:NoteResourceBarWanted(frame, wanted)
    DF:SyncHealthBarRect(frame, db)
    if not wanted then bar:Hide() return end


    DF:LayoutResourceBar(frame, db)


    local unit = frame.unit
    if unit and UnitExists(unit) then
        local pt = DF:GetBarPowerType(unit, db)
        local power = UnitPower(unit, pt)
        local maxPower = UnitPowerMax(unit, pt)
        bar:SetMinMaxValues(0, maxPower)
        DF.SetBarValue(bar, power, frame, db.resourceBarSmooth)
        local cr, cg, cb = DF:GetResourceBarColor(unit, db)
        bar:SetStatusBarColor(cr, cg, cb, 1)
    end


    DF:UpdateManaStrip(frame, db)
end









DF.MANA_STRIP_TEST_VALUE = 0.6



function DF:LayoutManaStrip(frame, db)
    local bar = frame and frame.dfPowerBar
    local strip = bar and bar.dfManaStrip
    if not strip or not db then return end

    local size = tonumber(db.resourceBarManaStripHeight) or 2
    if size < 1 then size = 1 end
    if db.pixelPerfect then size = DF:PixelPerfect(size) end



    local vertical
    if DF:IsResourceBarDetached(frame, db) then
        vertical = false
    else
        local roomEdge = DF:GetResourceBarRoomEdge(db, frame)
        if roomEdge then
            vertical = roomEdge == "LEFT" or roomEdge == "RIGHT"
        else
            vertical = db.resourceBarOrientation == "VERTICAL"
        end
    end



    local spec = DF.Border:BuildSpec(db, "resourceBar", { unit = frame.unit, frame = frame })
    local overlap = 0
    if spec.enabled then
        overlap = tonumber(spec.size) or 1
        if db.pixelPerfect then overlap = DF:PixelPerfect(overlap) end
    end

    local above = db.resourceBarManaStripPosition == "ABOVE"
    strip:ClearAllPoints()
    if vertical then

        strip:SetWidth(size)
        if above then
            strip:SetPoint("TOPRIGHT", bar, "TOPLEFT", overlap, 0)
            strip:SetPoint("BOTTOMRIGHT", bar, "BOTTOMLEFT", overlap, 0)
        else
            strip:SetPoint("TOPLEFT", bar, "TOPRIGHT", -overlap, 0)
            strip:SetPoint("BOTTOMLEFT", bar, "BOTTOMRIGHT", -overlap, 0)
        end
    else
        strip:SetHeight(size)
        if above then
            strip:SetPoint("BOTTOMLEFT", bar, "TOPLEFT", 0, -overlap)
            strip:SetPoint("BOTTOMRIGHT", bar, "TOPRIGHT", 0, -overlap)
        else
            strip:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, overlap)
            strip:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, overlap)
        end
    end

    DF:SafeSetStatusBarTexture(strip, db.resourceBarTexture or "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist")
    strip:SetOrientation(vertical and "VERTICAL" or "HORIZONTAL")
    strip:SetReverseFill(db.resourceBarReverseFill and true or false)
    DF:ApplyBarFillOrientation(strip, vertical)

    strip:SetFrameLevel(bar:GetFrameLevel())
    strip.border:SetFrameLevel(strip:GetFrameLevel() + 1)

    if db.resourceBarBackgroundEnabled ~= false then
        local c = db.resourceBarBackgroundColor
        if c then
            strip.bg:SetColorTexture(c.r or 0, c.g or 0, c.b or 0, c.a or 0.8)
        else
            strip.bg:SetColorTexture(0.1, 0.1, 0.1, 0.8)
        end
        strip.bg:Show()
    else
        strip.bg:Hide()
    end

    DF.Border:Apply(strip.border, spec)
end

function DF:CreateManaStrip(frame, db)
    local bar = frame and frame.dfPowerBar
    if not bar then return nil end
    if bar.dfManaStrip then return bar.dfManaStrip end
    local strip = CreateFrame("StatusBar", nil, bar)
    strip:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
    strip:SetMinMaxValues(0, 1)
    strip:SetValue(1)
    strip:Hide()
    local bg = strip:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    strip.bg = bg
    strip.border = DF.Border:New(strip)
    bar.dfManaStrip = strip
    DF:LayoutManaStrip(frame, db)
    return strip
end

local function PaintManaStripColor(strip)
    local mana = Enum and Enum.PowerType and Enum.PowerType.Mana or 0
    local c = DF:GetPowerColor("MANA", mana)
    if c then
        strip:SetStatusBarColor(c.r or 0, c.g or 0, c.b or 1, 1)
    else
        strip:SetStatusBarColor(0, 0, 1, 1)
    end
end




function DF:UpdateManaStrip(frame, db)
    local bar = frame and frame.dfPowerBar
    if not bar or frame.dfIsTestFrame then return end
    local strip = bar.dfManaStrip
    db = db or DF:GetFrameDB(frame)
    if not (db and db.resourceBarManaStripEnabled) or not DF:ShouldShowManaStrip(frame, db) then
        if strip then strip:Hide() end
        return
    end
    if not strip then strip = DF:CreateManaStrip(frame, db) end
    if not strip then return end
    local mana = Enum and Enum.PowerType and Enum.PowerType.Mana or 0

    strip:SetMinMaxValues(0, UnitPowerMax("player", mana))
    DF.SetBarValue(strip, UnitPower("player", mana), frame, db.resourceBarSmooth)
    PaintManaStripColor(strip)
    strip:Show()
end


function DF:UpdateTestManaStrip(frame, db, isSelf)
    local bar = frame and frame.dfPowerBar
    if not bar then return end
    local strip = bar.dfManaStrip
    if not (isSelf and db and db.resourceBarManaStripEnabled) then
        if strip then strip:Hide() end
        return
    end
    if not strip then strip = DF:CreateManaStrip(frame, db) end
    if not strip then return end
    strip:SetMinMaxValues(0, 1)
    strip:SetValue(DF.MANA_STRIP_TEST_VALUE)
    PaintManaStripColor(strip)
    strip:Show()
end

function DF:UpdateResourceBar(frame)
    if not frame or not frame.unit then return end
    

    local db = DF:GetFrameDB(frame)
    if not db.resourceBarEnabled then return end
    if not frame.dfPowerBar or not frame.dfPowerBar:IsShown() then return end
    
    local bar = frame.dfPowerBar
    local unit = frame.unit
    





    if not frame.dfStandalone and unit ~= "player"
        and not unit:match("^party%d$") and not unit:match("^raid%d+$") then
        bar:Hide()
        return
    end
    

    if not UnitExists(unit) then 
        bar:Hide()
        return 
    end
    

    local pt = DF:GetBarPowerType(unit, db)
    local power = UnitPower(unit, pt)
    local maxPower = UnitPowerMax(unit, pt)
    
    if maxPower then
        bar:SetMinMaxValues(0, maxPower)
        DF.SetBarValue(bar, power, frame, db.resourceBarSmooth)


        local cr, cg, cb = DF:GetResourceBarColor(unit, db)
        bar:SetStatusBarColor(cr, cg, cb, 1)
    else
        bar:Hide()
    end
end




























local DEFAULT_ABSORB_COLOR = {r = 0, g = 0.835, b = 1, a = 0.7}
local DEFAULT_ABSORB_BG_COLOR = {r = 0, g = 0, b = 0, a = 0.5}






local function AbsorbLayoutStateChanged(frame, db)
    local s = frame.dfAbsorbState
    if not s then return true end


    if s.mode            ~= (db.absorbBarMode or "OVERLAY")               then return true end





    if s.testSession     ~= (DF.testSessionId or 0)                       then return true end












    if s.healthFillTex   ~= (frame.healthBar and frame.healthBar:GetStatusBarTexture()) then return true end

    if s.chainEnd        ~= DF.ChainEndKey(frame, db)                     then return true end











    if s.chainAnchorTex  ~= DF:ResolveAbsorbChainAnchor(frame, db)        then return true end
    if s.texture         ~= (db.absorbBarTexture or DF.STOCK_BAR_TEXTURE)  then return true end
    if s.blendMode       ~= (db.absorbBarBlendMode or "BLEND")            then return true end
    if s.pixelPerfect    ~= db.pixelPerfect                               then return true end
    if s.oorEnabled      ~= db.oorEnabled                                 then return true end
    if s.oorAlpha        ~= (db.oorAbsorbBarAlpha or 0.5)                 then return true end
    local col = db.absorbBarColor or DEFAULT_ABSORB_COLOR
    if s.colR ~= col.r or s.colG ~= col.g or s.colB ~= col.b or s.colA ~= (col.a or 0.7) then return true end




    if s.frameShowBorder ~= (db.frameShowBorder ~= false)                 then return true end
    if s.frameBorderSize ~= (db.frameBorderSize or 1)                     then return true end
    if s.frameBorderAlpha ~= ((db.frameBorderColor and (db.frameBorderColor.a or db.frameBorderColor[4])) or 1) then return true end
    if s.barsInsideBorder ~= DF:BarsInsideFrameBorder(db)                 then return true end


    if s.orientation     ~= (db.absorbBarOrientation or "HORIZONTAL")     then return true end
    if s.width           ~= (db.absorbBarWidth or 50)                     then return true end
    if s.height          ~= (db.absorbBarHeight or 6)                     then return true end
    if s.anchor          ~= (db.absorbBarAnchor or "CENTER")              then return true end
    if s.offsetX         ~= (db.absorbBarX or 0)                          then return true end
    if s.offsetY         ~= (db.absorbBarY or 0)                          then return true end
    if s.reverse         ~= db.absorbBarReverse                           then return true end
    if s.frameLevel      ~= (db.absorbBarFrameLevel or 11)                then return true end
    local bgC = db.absorbBarBackgroundColor or DEFAULT_ABSORB_BG_COLOR
    if s.bgR ~= bgC.r or s.bgG ~= bgC.g or s.bgB ~= bgC.b or s.bgA ~= bgC.a then return true end


    if s.healthOrient    ~= (db.healthOrientation or "HORIZONTAL")        then return true end
    if s.overlayReverse  ~= db.absorbBarOverlayReverse                    then return true end
    if s.clampMode       ~= (db.absorbBarAttachedClampMode or 1)          then return true end


    if frame.healthBar then
        if s.parentW ~= frame.healthBar:GetWidth()  then return true end
        if s.parentH ~= frame.healthBar:GetHeight() then return true end
    end


    if s.showOvershield    ~= db.absorbBarShowOvershield                  then return true end
    if s.overshieldStyle   ~= (db.absorbBarOvershieldStyle or "SPARK")    then return true end
    if s.overshieldAlpha   ~= (db.absorbBarOvershieldAlpha or 0.8)        then return true end
    if s.overshieldReverse ~= db.absorbBarOvershieldReverse               then return true end
    local osc = db.absorbBarOvershieldColor or db.absorbBarColor or DEFAULT_ABSORB_COLOR
    if s.overshieldR ~= osc.r or s.overshieldG ~= osc.g or s.overshieldB ~= osc.b then return true end


    if DF:BarTextureLayersChanged(s.textureLayers, db, "absorbBar") then return true end



    local breakout = db.absorbBarBreakout or 0
    if s.breakout        ~= breakout                                      then return true end
    if breakout > 0 and s.breakoutAnchor ~= DF.ResolveAbsorbBreakoutAnchor(frame, db) then return true end

    return false
end




local function CacheAbsorbLayoutState(frame, db)
    local s = frame.dfAbsorbState
    if not s then
        s = {}
        frame.dfAbsorbState = s
    end
    s.mode            = db.absorbBarMode or "OVERLAY"
    s.testSession     = DF.testSessionId or 0
    s.textureLayers   = s.textureLayers or {}
    DF:CacheBarTextureLayers(s.textureLayers, db, "absorbBar")

    s.healthFillTex   = frame.healthBar and frame.healthBar:GetStatusBarTexture()
    s.chainEnd        = DF.ChainEndKey(frame, db)


    s.chainAnchorTex  = DF:ResolveAbsorbChainAnchor(frame, db)
    s.texture         = db.absorbBarTexture or DF.STOCK_BAR_TEXTURE
    s.blendMode       = db.absorbBarBlendMode or "BLEND"
    s.pixelPerfect    = db.pixelPerfect
    s.oorEnabled      = db.oorEnabled
    s.oorAlpha        = db.oorAbsorbBarAlpha or 0.5
    local col = db.absorbBarColor or DEFAULT_ABSORB_COLOR
    s.colR, s.colG, s.colB, s.colA = col.r, col.g, col.b, col.a or 0.7
    s.frameShowBorder = db.frameShowBorder ~= false
    s.frameBorderSize = db.frameBorderSize or 1
    s.frameBorderAlpha = (db.frameBorderColor and (db.frameBorderColor.a or db.frameBorderColor[4])) or 1
    s.barsInsideBorder = DF:BarsInsideFrameBorder(db)
    s.orientation     = db.absorbBarOrientation or "HORIZONTAL"
    s.width           = db.absorbBarWidth or 50
    s.height          = db.absorbBarHeight or 6
    s.anchor          = db.absorbBarAnchor or "CENTER"
    s.offsetX         = db.absorbBarX or 0
    s.offsetY         = db.absorbBarY or 0
    s.reverse         = db.absorbBarReverse
    s.frameLevel      = db.absorbBarFrameLevel or 11
    local bgC = db.absorbBarBackgroundColor or DEFAULT_ABSORB_BG_COLOR
    s.bgR, s.bgG, s.bgB, s.bgA = bgC.r, bgC.g, bgC.b, bgC.a
    s.healthOrient    = db.healthOrientation or "HORIZONTAL"
    s.overlayReverse  = db.absorbBarOverlayReverse
    s.clampMode       = db.absorbBarAttachedClampMode or 1
    if frame.healthBar then
        s.parentW = frame.healthBar:GetWidth()
        s.parentH = frame.healthBar:GetHeight()
    end
    s.showOvershield    = db.absorbBarShowOvershield
    s.overshieldStyle   = db.absorbBarOvershieldStyle or "SPARK"
    s.overshieldAlpha   = db.absorbBarOvershieldAlpha or 0.8
    s.overshieldReverse = db.absorbBarOvershieldReverse
    local osc = db.absorbBarOvershieldColor or db.absorbBarColor or DEFAULT_ABSORB_COLOR
    s.overshieldR, s.overshieldG, s.overshieldB = osc.r, osc.g, osc.b
    s.breakout        = db.absorbBarBreakout or 0
    s.breakoutAnchor  = s.breakout > 0 and DF.ResolveAbsorbBreakoutAnchor(frame, db) or nil
end











function DF:GetAbsorbEdgeInset(frame, db)
    if not db or db.frameShowBorder == false then return 0 end
    local bc = db.frameBorderColor
    local alpha = (bc and (bc.a or bc[4])) or 1
    if alpha >= 1 then return 0 end
    return DF:GetHealthBarBorderOverlap(frame, db)
end






function DF:GetHealthBarBorderOverlap(frame, db)
    if not db or db.frameShowBorder == false then return 0 end
    if (frame and frame.dfReducedMaxHealthClipping) or DF:BarsInsideFrameBorder(db) then return 0 end
    local inset = db.frameBorderSize or 1
    if db.pixelPerfect and DF.PixelPerfect then inset = DF:PixelPerfect(inset) end
    return inset
end




















function DF:ResolveAbsorbBarLevel(frame, db)
    if not frame or not frame.GetFrameLevel then return nil end
    local mode = (db and db.absorbBarMode) or "ATTACHED_OVERFLOW"
    if mode == "FLOATING" then
        return frame:GetFrameLevel() + ((db and db.absorbBarFrameLevel) or 11)
    end











    return frame:GetFrameLevel() + 11
end





function DF:ResolveHealAbsorbBarLevel(frame, db)
    if not frame or not frame.GetFrameLevel then return nil end
    return frame:GetFrameLevel() + 8
end


function DF:ResolveHealPredictionBarLevel(frame, db)
    if not frame or not frame.GetFrameLevel then return nil end






    return frame:GetFrameLevel() + ((db and db.healPredictionFrameLevel) or 10)
end
























local function ChainEndKey(frame, db)
    if not frame then return "fill" end

    if db and (db.healPredictionMode or "OVERLAY") == "FLOATING" then return "fill" end
    local s2, s1 = frame.dfHealPredictionBar2, frame.dfHealPredictionBar
    if s2 and s2.IsShown and s2:IsShown() then return "seg2" end
    if s1 and s1.IsShown and s1:IsShown() then return "seg1" end
    return "fill"
end
DF.ChainEndKey = ChainEndKey






function DF:ResolveAbsorbChainAnchor(frame, db)
    local hb = frame and frame.healthBar
    local fill = hb and hb.GetStatusBarTexture and hb:GetStatusBarTexture() or nil
    local key = ChainEndKey(frame, db)
    frame.dfAbsorbChainPick = key
    local seg = (key == "seg2" and frame.dfHealPredictionBar2)
        or (key == "seg1" and frame.dfHealPredictionBar) or nil
    if seg and seg.GetStatusBarTexture then
        local t = seg:GetStatusBarTexture()
        if t then return t end
    end
    return fill
end









local function testFrameNeedsData(frame, testIndex)
    return DF:FrameInTestScope(frame, "any") and testIndex == nil
        and frame and frame.dfIsTestFrame
end










local function SetTextureMask(tex, mask)
    if tex.dfMask == mask then return end
    if tex.dfMask then tex:RemoveMaskTexture(tex.dfMask) end
    if mask then tex:AddMaskTexture(mask) end
    tex.dfMask = mask
end
DF.SetTextureMask = SetTextureMask













local RESOURCE_HOLE_TEX = "Interface\\AddOns\\DandersFrames\\Media\\DF_HoleMask"

local function SetTextureHole(tex, hole)
    if tex.dfHole == hole then return end
    if tex.dfHole then tex:RemoveMaskTexture(tex.dfHole) end
    if hole then tex:AddMaskTexture(hole) end
    tex.dfHole = hole
end
DF.SetTextureHole = SetTextureHole

local function HoleRegions(hole, ...)
    for i = 1, select("#", ...) do
        local r = select(i, ...)
        if r:GetObjectType() == "Texture" then SetTextureHole(r, hole) end
    end
end




function DF:HoleBarToResourceBar(frame, bar, force)
    if not bar then return end


    if not frame.dfResourceHoleOn and not bar.dfHoleMask then return end
    local hole = nil
    if frame.dfResourceHoleOn and frame.dfPowerBar then
        hole = bar.dfResourceHoleTex
        if not hole then
            hole = bar:CreateMaskTexture()

            hole:SetTexture(RESOURCE_HOLE_TEX, "CLAMPTOWHITE", "CLAMPTOWHITE", "NEAREST")
            hole:SetAllPoints(frame.dfPowerBar)
            bar.dfResourceHoleTex = hole
        end
    end
    local fill = bar.GetStatusBarTexture and bar:GetStatusBarTexture() or nil
    if not force and bar.dfHoleWalked and bar.dfHoleMask == hole and bar.dfHoleFill == fill then return end
    bar.dfHoleWalked, bar.dfHoleMask, bar.dfHoleFill = true, hole, fill
    HoleRegions(hole, bar:GetRegions())
    if fill then SetTextureHole(fill, hole) end
    local layers = bar.dfTextureLayers
    if layers then
        for _, tex in pairs(layers.textures) do SetTextureHole(tex, hole) end
    end
end



local HOLE_ROOTS = {
    "healthBar", "missingHealthBar", "dfAbsorbBar", "dfHealAbsorbBar", "absorbOverflowBar",
    "dfHealPredictionBar", "dfHealPredictionBar2", "dfReducedMaxHealthBar",
    "dfOvershieldHost", "dfOverhealHost",
}




function DF:SyncResourceBarHole(frame, db)
    local power = frame and frame.dfPowerBar
    if not (power and frame.healthBar) then return end
    db = db or DF:GetFrameDB(frame)
    frame.dfResourceHoleOn = (frame.dfResourceBarWanted and DF:GetResourceBarCutEdge(db, frame)) and true or false
    for i = 1, #HOLE_ROOTS do
        local bar = frame[HOLE_ROOTS[i]]
        if bar then DF:HoleBarToResourceBar(frame, bar) end
    end
end

function DF:MaskBarToHealthBar(frame, bar, on)
    if not (bar and frame.healthBar) then return end
    local mask
    if on then
        mask = bar.dfHealthMaskTex
        if not mask then
            mask = bar:CreateMaskTexture()


            mask:SetTexture("Interface\\Buttons\\WHITE8X8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE", "NEAREST")
            bar.dfHealthMaskTex = mask
        end
        if mask.dfAnchor ~= frame.healthBar then
            mask:ClearAllPoints()
            mask:SetAllPoints(frame.healthBar)
            mask.dfAnchor = frame.healthBar
        end
    end

    bar.dfHealthMask = mask
    local fill = bar:GetStatusBarTexture()
    if fill then SetTextureMask(fill, mask) end
    local layers = bar.dfTextureLayers
    if layers then
        for _, tex in pairs(layers.textures) do SetTextureMask(tex, mask) end

        layers.canvas:SetAlpha(bar.dfFillHeld and 0 or 1)
    end
    DF:HoleBarToResourceBar(frame, bar)
end












local FILL_HOLD_MAX_FRAMES = 5
local heldBars = {}
local fillHoldWatcher = CreateFrame("Frame")
fillHoldWatcher:Hide()



local function SetFillColor(bar, r, g, b, a)
    bar.dfFillR, bar.dfFillG, bar.dfFillB, bar.dfFillA = r, g, b, a
    bar:SetStatusBarColor(r, g, b, bar.dfFillHeld and 0 or a)
end


local function ReapplyFillColor(bar)
    if bar.dfFillA then SetFillColor(bar, bar.dfFillR, bar.dfFillG, bar.dfFillB, bar.dfFillA) end
    if bar.dfTextureLayers then bar.dfTextureLayers.canvas:SetAlpha(bar.dfFillHeld and 0 or 1) end
end

fillHoldWatcher:SetScript("OnUpdate", function(self)
    local any = false
    for bar, frames in pairs(heldBars) do
        local fill = bar:GetStatusBarTexture()

        local okN, n = true, nil
        if fill then okN, n = pcall(fill.GetNumPoints, fill) end
        local placed = not fill or (okN and not (issecretvalue and issecretvalue(n)) and n ~= 2)
        if placed or frames >= FILL_HOLD_MAX_FRAMES then
            heldBars[bar] = nil
            bar.dfFillHeld = nil
            ReapplyFillColor(bar)
        else
            heldBars[bar] = frames + 1
            any = true
        end
    end
    if not any then self:Hide() end
end)

local function HoldFillUntilPlaced(bar)
    if not (bar and bar:GetStatusBarTexture()) then return end
    bar.dfFillHeld = true
    ReapplyFillColor(bar)
    heldBars[bar] = 0
    fillHoldWatcher:Show()
end




local function AnchorHealPredSegment(seg, prevTex, orient, w, h, cross)
    cross = cross or 0
    seg:ClearAllPoints()
    if orient == "HORIZONTAL_INV" then
        seg:SetOrientation("HORIZONTAL"); seg:SetReverseFill(true); seg:SetWidth(w)
        seg:SetPoint("TOPRIGHT", prevTex, "TOPLEFT", 0, -cross)
        seg:SetPoint("BOTTOMRIGHT", prevTex, "BOTTOMLEFT", 0, cross)
    elseif orient == "VERTICAL" then
        seg:SetOrientation("VERTICAL"); seg:SetReverseFill(false); seg:SetHeight(h)
        seg:SetPoint("BOTTOMLEFT", prevTex, "TOPLEFT", cross, 0)
        seg:SetPoint("BOTTOMRIGHT", prevTex, "TOPRIGHT", -cross, 0)
    elseif orient == "VERTICAL_INV" then
        seg:SetOrientation("VERTICAL"); seg:SetReverseFill(true); seg:SetHeight(h)
        seg:SetPoint("TOPLEFT", prevTex, "BOTTOMLEFT", cross, 0)
        seg:SetPoint("TOPRIGHT", prevTex, "BOTTOMRIGHT", -cross, 0)
    else
        seg:SetOrientation("HORIZONTAL"); seg:SetReverseFill(false); seg:SetWidth(w)
        seg:SetPoint("TOPLEFT", prevTex, "TOPRIGHT", 0, -cross)
        seg:SetPoint("BOTTOMLEFT", prevTex, "BOTTOMRIGHT", 0, cross)
    end
end

local SHIELD_OVERLAY_TEX = "Interface\\RaidFrame\\Shield-Overlay"



local function ApplyAbsorbFillTexture(bar, tex)
    if bar.currentTexture == tex then return end
    bar.currentTexture = tex
    if tex == SHIELD_OVERLAY_TEX then
        bar:SetStatusBarTexture(tex)
        local barTex = bar:GetStatusBarTexture()
        if barTex then




            barTex:SetTexture(tex, "REPEAT", "REPEAT")
            barTex:SetHorizTile(true)
            barTex:SetVertTile(true)
            barTex:SetTexCoord(0, 2, 0, 1)
            barTex:SetDesaturated(true)
            barTex:SetDrawLayer("ARTWORK", 2)
        end
    else



        local applied = DF:SafeSetStatusBarTexture(bar, tex)
        DF:ApplyBarTextureTiling(bar, applied == false and DF.STOCK_BAR_TEXTURE or tex)
        local barTex = bar:GetStatusBarTexture()
        if barTex then
            barTex:SetDesaturated(false)
            barTex:SetDrawLayer("ARTWORK", 1)
        end
    end
    HoldFillUntilPlaced(bar)
end





















local BREAKOUT_SIDE = { HORIZONTAL = "RIGHT", HORIZONTAL_INV = "LEFT", VERTICAL = "TOP", VERTICAL_INV = "BOTTOM" }


local BREAKOUT_NONE = 0.001







local function MaskBarToBreakoutStrip(frame, bar, orient, pct, db)
    local hb = frame.healthBar
    local mask = bar.dfHealthMaskTex
    if not mask then
        mask = bar:CreateMaskTexture()
        mask:SetTexture("Interface\\Buttons\\WHITE8X8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE", "NEAREST")
        bar.dfHealthMaskTex = mask
    end
    local w, h = hb:GetWidth(), hb:GetHeight()
    local skip = DF:GetResourceStripReachPast(frame, db, BREAKOUT_SIDE[orient] or "RIGHT")
    if mask.dfAnchor ~= hb or mask.dfOrient ~= orient or mask.dfPct ~= pct
        or mask.dfW ~= w or mask.dfH ~= h or mask.dfSkip ~= skip then
        mask.dfAnchor, mask.dfOrient, mask.dfPct, mask.dfW, mask.dfH, mask.dfSkip = hb, orient, pct, w, h, skip
        mask:ClearAllPoints()
        if orient == "HORIZONTAL_INV" then
            mask:SetPoint("TOPRIGHT", hb, "TOPLEFT", -skip, 0)
            mask:SetPoint("BOTTOMRIGHT", hb, "BOTTOMLEFT", -skip, 0)
            mask:SetWidth(math.max(w * pct / 100 - skip, BREAKOUT_NONE))
        elseif orient == "VERTICAL" then
            mask:SetPoint("BOTTOMLEFT", hb, "TOPLEFT", 0, skip)
            mask:SetPoint("BOTTOMRIGHT", hb, "TOPRIGHT", 0, skip)
            mask:SetHeight(math.max(h * pct / 100 - skip, BREAKOUT_NONE))
        elseif orient == "VERTICAL_INV" then
            mask:SetPoint("TOPLEFT", hb, "BOTTOMLEFT", 0, -skip)
            mask:SetPoint("TOPRIGHT", hb, "BOTTOMRIGHT", 0, -skip)
            mask:SetHeight(math.max(h * pct / 100 - skip, BREAKOUT_NONE))
        else
            mask:SetPoint("TOPLEFT", hb, "TOPRIGHT", skip, 0)
            mask:SetPoint("BOTTOMLEFT", hb, "BOTTOMRIGHT", skip, 0)
            mask:SetWidth(math.max(w * pct / 100 - skip, BREAKOUT_NONE))
        end
    end

    bar.dfHealthMask = mask
    local fill = bar:GetStatusBarTexture()
    if fill then SetTextureMask(fill, mask) end
    local layers = bar.dfTextureLayers
    if layers then
        for _, tex in pairs(layers.textures) do SetTextureMask(tex, mask) end
        layers.canvas:SetAlpha(bar.dfFillHeld and 0 or 1)
    end
end



local function PopulateAbsorbBreakoutCalc(frame, unit)
    local calc = frame.dfAbsorbBreakoutCalc
    if not calc then
        calc = CreateUnitHealPredictionCalculator()
        if calc.SetDamageAbsorbClampMode then calc:SetDamageAbsorbClampMode(2) end
        if calc.SetHealAbsorbMode then calc:SetHealAbsorbMode(0) end
        frame.dfAbsorbBreakoutCalc = calc
    end
    UnitGetDetailedHealPrediction(unit, nil, calc)
    return calc
end



local function ResolveAbsorbBreakoutAnchor(frame, db)
    local hbo, pred = frame.dfHealBreakout, frame.dfHealPredictionBar
    if hbo and hbo:IsShown() and pred and pred:IsShown() then
        local t = hbo:GetStatusBarTexture()
        if t then return t end
    end
    return DF:ResolveAbsorbChainAnchor(frame, db)
end
DF.ResolveAbsorbBreakoutAnchor = ResolveAbsorbBreakoutAnchor

local function HideBreakout(bar)
    if bar then bar:Hide() end
end



local function UpdateAbsorbBreakout(frame, db, unit, isTestRender, absorbs, maxHealth, layout)
    local pct = db.absorbBarBreakout or 0
    local bo = frame.dfAbsorbBreakout
    local main = frame.dfAbsorbBar
    if pct <= 0 or not main then return HideBreakout(bo) end
    if not isTestRender and not (unit and CreateUnitHealPredictionCalculator) then return HideBreakout(bo) end
    if not bo then
        bo = CreateFrame("StatusBar", nil, main)
        bo:SetMinMaxValues(0, 1)
        bo:EnableMouse(false)
        frame.dfAbsorbBreakout = bo
        layout = true
    end
    if layout then
        if bo:GetParent() ~= main then bo:SetParent(main) end
        bo:SetFrameLevel(main:GetFrameLevel())
        local tex = main.currentTexture or DF.STOCK_BAR_TEXTURE
        ApplyAbsorbFillTexture(bo, tex)
        DF:ApplyBarTextureTiling(bo, tex)
        local blendMode = db.absorbBarBlendMode or "BLEND"
        local fill = bo:GetStatusBarTexture()
        if fill then fill:SetBlendMode(blendMode) end
        SetFillColor(bo, main.dfFillR or 1, main.dfFillG or 1, main.dfFillB or 1, main.dfFillA or 1)
        if DF:BarTextureLayersWanted(bo, db, "absorbBar") then
            DF:ApplyBarTextureLayers(bo, "absorbBar", db, DF:BarLayerOpts(frame.healthBar, main.dfIsVerticalFill,
                { r = main.dfFillR or 1, g = main.dfFillG or 1, b = main.dfFillB or 1, a = main.dfFillA or 1 },
                blendMode, tex == SHIELD_OVERLAY_TEX))
        end
        local orient = db.healthOrientation or "HORIZONTAL"
        local edgeInset = DF:GetAbsorbEdgeInset(frame, db)
        local inset = DF:GetHealthBarBorderOverlap(frame, db)
        local anchorTex = ResolveAbsorbBreakoutAnchor(frame, db)
        if not anchorTex then return HideBreakout(bo) end
        AnchorHealPredSegment(bo, anchorTex, orient,
            frame.healthBar:GetWidth() - inset * 2, frame.healthBar:GetHeight() - inset * 2, edgeInset)
        MaskBarToBreakoutStrip(frame, bo, orient, pct, db)
    end
    if isTestRender then
        bo:SetMinMaxValues(0, maxHealth)
        DF.SetBarValue(bo, math.min(absorbs, maxHealth), frame)
    else
        local calc = PopulateAbsorbBreakoutCalc(frame, unit)

        if calc.GetMaximumHealth then
            bo:SetMinMaxValues(0, calc:GetMaximumHealth())
        else
            bo:SetMinMaxValues(0, UnitHealthMax(unit))
        end
        local amount = calc:GetDamageAbsorbs()
        DF.SetBarValue(bo, amount, frame)
    end
    bo:Show()
end

function DF:UpdateAbsorb(frame, testIndex)
    if not frame then return end
    if not frame.healthBar then return end
    if testFrameNeedsData(frame, testIndex) then return end


    if frame.dfNoShieldBar then
        if frame.dfAbsorbBar then frame.dfAbsorbBar:Hide() end
        if frame.absorbOvershieldGlow then frame.absorbOvershieldGlow:Hide() end
        if frame.absorbOverflowBar then frame.absorbOverflowBar:Hide() end
        return
    end


    if DF:MemTestDisabled("enableAbsorbs") and not DF:FrameInTestScope(frame, "any") then
        if frame.absorbBar then frame.absorbBar:Hide() end
        if frame.absorbOvershieldGlow then frame.absorbOvershieldGlow:Hide() end
        if frame.absorbOverflowBar then frame.absorbOverflowBar:Hide() end
        frame.dfAbsorbState = nil
        return
    end

    local unit = frame.unit
    local db = DF:GetFrameDB(frame)
    local mode = db.absorbBarMode or "OVERLAY"


    local maxHealth, absorbs




    local isTestRender, testHealthPercent, testIncomingPercent, testReducedPct, testHealAbsorbPct =
        false, nil, nil, nil, nil



    local testScope = testIndex ~= nil and DF:FrameInTestScope(frame, "any")
    if testScope and (DF.testMode or not DF.raidTestMode) then


        local testData = type(testIndex) == "table" and testIndex or DF:GetTestUnitData(testIndex)
        if testData then
            maxHealth = testData.maxHealth
            absorbs = testData.absorbPercent * maxHealth
            isTestRender = true
            testHealthPercent = testData.healthPercent or 1
            testIncomingPercent = testData.healPredictionPercent or 0
            testReducedPct = testData.reducedMaxPct or 0
            testHealAbsorbPct = testData.healAbsorbPercent or 0
        else
            maxHealth = 100000
            absorbs = 0
        end
    elseif testScope then
        local testData = type(testIndex) == "table" and testIndex or DF:GetTestUnitData(testIndex, true)
        if testData then
            maxHealth = testData.maxHealth
            absorbs = testData.absorbPercent * maxHealth
            isTestRender = true
            testHealthPercent = testData.healthPercent or 1
            testIncomingPercent = testData.healPredictionPercent or 0
            testReducedPct = testData.reducedMaxPct or 0
            testHealAbsorbPct = testData.healAbsorbPercent or 0
        else
            maxHealth = 100000
            absorbs = 0
        end
    else


        if not unit or (not frame.dfStandalone and unit ~= "player" and not unit:match("^party%d$") and not unit:match("^raid%d+$")) then
            return
        end


        if not UnitExists(unit) then
            return
        end


        maxHealth = UnitHealthMax(unit)
        absorbs = UnitGetTotalAbsorbs(unit)
    end







    local customBar = frame.dfAbsorbBar

    frame.dfAbsorbFastPath = false
    if customBar and customBar:IsShown() and not AbsorbLayoutStateChanged(frame, db) then
        frame.dfAbsorbFastPath = true
        if mode == "ATTACHED" or mode == "ATTACHED_OVERFLOW" then


            local attachedAbsorbs = absorbs
            local isClamped = false
            if isTestRender then








                if (db.absorbBarAttachedClampMode or 1) == 1 then


                    local rmb = frame.dfReducedMaxHealthBar
                    local reducedShare = (rmb and rmb:IsShown()
                        and not frame.dfReducedMaxHealthClipping) and (testReducedPct or 0) or 0
                    local usable = maxHealth * (1 - reducedShare)
                    local curHealth = testHealthPercent * maxHealth
                    local incoming = (DF.ChainEndKey(frame, db) ~= "fill")
                        and math.max(0, (testIncomingPercent or 0) - (testHealAbsorbPct or 0)) * maxHealth or 0
                    local available = usable - curHealth - incoming
                    if absorbs > available then
                        attachedAbsorbs = math.max(0, available)
                        isClamped = true
                    end
                end
            elseif frame.absorbCalculator and unit and CreateUnitHealPredictionCalculator then
                UnitGetDetailedHealPrediction(unit, nil, frame.absorbCalculator)

                if frame.absorbCalculator.GetMaximumHealth then
                    maxHealth = frame.absorbCalculator:GetMaximumHealth()
                end
                if frame.absorbCalculator.GetDamageAbsorbs then
                    local r1, r2 = frame.absorbCalculator:GetDamageAbsorbs()
                    if r1 then
                        attachedAbsorbs = r1
                        isClamped = r2
                    end
                end
            end

            customBar:SetMinMaxValues(0, maxHealth)
            DF.SetBarValue(customBar, attachedAbsorbs, frame)

            if mode == "ATTACHED_OVERFLOW" and frame.absorbOverflowBar then

                frame.absorbOverflowBar:SetMinMaxValues(0, maxHealth)
                DF.SetBarValue(frame.absorbOverflowBar, absorbs, frame)


                local visAlpha = 1
                if db.oorEnabled then
                    local inRange = frame.dfInRange
                    if not (issecretvalue and issecretvalue(inRange)) and inRange == false then
                        visAlpha = db.oorAbsorbBarAlpha or 0.5
                    end
                end




                if customBar.visibilityHelper then
                    customBar.visibilityHelper:SetAlphaFromBoolean(isClamped, 0, visAlpha)
                    customBar:SetAlpha(customBar.visibilityHelper:GetAlpha())
                end
                if frame.absorbOverflowBar.visibilityHelper then
                    frame.absorbOverflowBar.visibilityHelper:SetAlphaFromBoolean(isClamped, visAlpha, 0)
                    frame.absorbOverflowBar:SetAlpha(frame.absorbOverflowBar.visibilityHelper:GetAlpha())
                end
            elseif mode == "ATTACHED" then

                if frame.absorbOvershieldGlow and db.absorbBarShowOvershield then
                    frame.absorbOvershieldGlow:SetAlphaFromBoolean(isClamped, db.absorbBarOvershieldAlpha or 0.8, 0)
                end
                UpdateAbsorbBreakout(frame, db, unit, isTestRender, absorbs, maxHealth, false)
            end
        else

            customBar:SetMinMaxValues(0, maxHealth)
            DF.SetBarValue(customBar, absorbs, frame)
        end





        if db.oorEnabled and customBar.SetAlphaFromBoolean then
            local inRange = frame.dfInRange
            if not (issecretvalue and issecretvalue(inRange)) and inRange == nil then inRange = true end


            if mode ~= "ATTACHED_OVERFLOW" then
                customBar:SetAlphaFromBoolean(inRange, 1, db.oorAbsorbBarAlpha or 0.5)
            end
        end

        return
    end







    if frame.absorbOvershieldGlow then
        frame.absorbOvershieldGlow:Hide()
    end
    if frame.absorbOverflowBar then
        frame.absorbOverflowBar:Hide()
    end

    HideBreakout(frame.dfAbsorbBreakout)


    if not frame.dfAbsorbBar then
        frame.dfAbsorbBar = CreateFrame("StatusBar", nil, frame)
        frame.dfAbsorbBar:SetMinMaxValues(0, 1)
        frame.dfAbsorbBar:EnableMouse(false)
        

        local bg = frame.dfAbsorbBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(true)
        bg:SetColorTexture(0, 0, 0, 0.5)
        frame.dfAbsorbBar.bg = bg
    end
    
    local customBar = frame.dfAbsorbBar
    








    local healthLevel = frame.healthBar:GetFrameLevel()
    local absorbLevel = DF:ResolveAbsorbBarLevel(frame, db) or (healthLevel + 15)

    customBar:SetParent(frame)
    customBar:SetFrameStrata(frame:GetFrameStrata())
    customBar:SetFrameLevel(absorbLevel)
    

    local tex = db.absorbBarTexture or DF.STOCK_BAR_TEXTURE
    local isVerticalFill
    tex, isVerticalFill = ResolveBarTextureForFill(db, tex, mode, "absorbBarOrientation")
    local col = db.absorbBarColor or {r = 0, g = 0.835, b = 1, a = 0.7}
    local blendMode = db.absorbBarBlendMode or "BLEND"
    

    ApplyAbsorbFillTexture(customBar, tex)
    customBar.dfIsVerticalFill = isVerticalFill


    local barTex = customBar:GetStatusBarTexture()
    if barTex then
        barTex:SetBlendMode(blendMode)
    end
    

    local absorbBaseColor
    if tex == "Interface\\RaidFrame\\Shield-Overlay" and blendMode == "ADD" then
        SetFillColor(customBar, col.r * 2, col.g * 2, col.b * 2, 1)
        absorbBaseColor = { r = col.r * 2, g = col.g * 2, b = col.b * 2, a = 1 }
    else
        SetFillColor(customBar, col.r, col.g, col.b, col.a or 0.7)
        absorbBaseColor = col
    end



    if DF:BarTextureLayersWanted(customBar, db, "absorbBar") then
        DF:ApplyBarTextureLayers(customBar, "absorbBar", db, DF:BarLayerOpts(
            (mode == "FLOATING") and customBar or frame.healthBar, isVerticalFill,
            absorbBaseColor, blendMode, tex == "Interface\\RaidFrame\\Shield-Overlay"))
    end
    DF:MaskBarToHealthBar(frame, customBar, mode ~= "FLOATING")
    
    customBar:Show()
    customBar:ClearAllPoints()


    if db.oorEnabled and customBar.SetAlphaFromBoolean then
        local inRange = frame.dfInRange
        if not (issecretvalue and issecretvalue(inRange)) and inRange == nil then inRange = true end
        customBar:SetAlphaFromBoolean(inRange, 1, db.oorAbsorbBarAlpha or 0.5)
    else
        customBar:SetAlpha(1)
    end
    



    if mode == "FLOATING" then

        customBar:ClearAllPoints()
        

        customBar:SetParent(frame)
        


        local wasShown = customBar:IsShown()
        if wasShown then customBar:Hide() end










        customBar:SetFrameStrata("MEDIUM")


        customBar:SetFrameLevel(frame:GetFrameLevel() + (db.absorbBarFrameLevel or 11))
        
        if wasShown then customBar:Show() end
        

        local orientation = db.absorbBarOrientation or "HORIZONTAL"
        customBar:SetOrientation(orientation)
        customBar:SetReverseFill(db.absorbBarReverse or false)
        
        local w = db.absorbBarWidth or 50
        local h = db.absorbBarHeight or 6
        

        if db.pixelPerfect then
            w = DF:PixelPerfect(w)
            h = DF:PixelPerfect(h)
        end
        
        if orientation == "VERTICAL" then
            customBar:SetWidth(h)
            customBar:SetHeight(w)
        else
            customBar:SetWidth(w)
            customBar:SetHeight(h)
        end
        
        local anchor = db.absorbBarAnchor or "CENTER"
        local x = db.absorbBarX or 0
        local y = db.absorbBarY or 0
        customBar:SetPoint(anchor, frame, anchor, x, y)
        
        customBar:SetMinMaxValues(0, maxHealth)
        
        if customBar.bg then
            customBar.bg:Show()
            local bgC = db.absorbBarBackgroundColor or {r = 0, g = 0, b = 0, a = 0.5}
            customBar.bg:SetColorTexture(bgC.r, bgC.g, bgC.b, bgC.a)
        end
        

        if customBar.border then customBar.border:Hide() end
        customBar:SetScript("OnUpdate", nil)
        

        DF.SetBarValue(customBar, absorbs, frame)
        




    elseif mode == "ATTACHED" then
        customBar:ClearAllPoints()
        customBar:SetParent(frame.healthBar)
        customBar:SetFrameStrata(frame:GetFrameStrata())


        customBar:SetFrameLevel(absorbLevel)
        




        DF:ApplyBarTextureTiling(customBar, tex)
        
        if customBar.bg then customBar.bg:Hide() end
        
        local healthFillTexture = frame.healthBar:GetStatusBarTexture()
        if not healthFillTexture then
            customBar:Hide()
            return
        end
        

        local attachedAbsorbs = absorbs
        local isClamped = false
        


        if isTestRender then
















            if (db.absorbBarAttachedClampMode or 1) == 1 then




                local rmb = frame.dfReducedMaxHealthBar
                local reducedShare = (rmb and rmb:IsShown()
                    and not frame.dfReducedMaxHealthClipping) and (testReducedPct or 0) or 0
                local usable = maxHealth * (1 - reducedShare)
                local curHealth = testHealthPercent * maxHealth
                local incoming = (DF.ChainEndKey(frame, db) ~= "fill")
                        and math.max(0, (testIncomingPercent or 0) - (testHealAbsorbPct or 0)) * maxHealth or 0
                local available = usable - curHealth - incoming
                if absorbs > available then
                    attachedAbsorbs = math.max(0, available)
                    isClamped = true
                end
            end
        elseif CreateUnitHealPredictionCalculator and unit then
            if not frame.absorbCalculator then
                frame.absorbCalculator = CreateUnitHealPredictionCalculator()
            end
            local calc = frame.absorbCalculator
            







            local clampMode = db.absorbBarAttachedClampMode or 1
            if clampMode == 1 and DF.ChainEndKey(frame, db) ~= "fill" then clampMode = 0 end
            if calc.SetDamageAbsorbClampMode then calc:SetDamageAbsorbClampMode(clampMode) end






            if calc.SetHealAbsorbMode then calc:SetHealAbsorbMode(0) end


            UnitGetDetailedHealPrediction(unit, nil, calc)




            if calc.GetMaximumHealth then maxHealth = calc:GetMaximumHealth() end


            if calc.GetDamageAbsorbs then
                local result1, result2 = calc:GetDamageAbsorbs()
                if result1 then
                    attachedAbsorbs = result1
                    isClamped = result2
                end
            end
        end


        if db.absorbBarShowOvershield then






            if not frame.dfOvershieldHost then
                frame.dfOvershieldHost = CreateFrame("Frame", nil, frame)
                frame.dfOvershieldHost:SetAllPoints(frame.healthBar)
            end
            frame.dfOvershieldHost:SetFrameLevel(frame:GetFrameLevel() + 13)
            frame.dfOvershieldHost:Show()
            if not frame.absorbOvershieldGlow then
                frame.absorbOvershieldGlow = frame.dfOvershieldHost:CreateTexture(nil, "OVERLAY", nil, 7)
                DF:HoleBarToResourceBar(frame, frame.dfOvershieldHost, true)
            end
            
            local glow = frame.absorbOvershieldGlow
            local glowStyle = db.absorbBarOvershieldStyle or "SPARK"

            local glowColor = db.absorbBarOvershieldColor or db.absorbBarColor or {r = 1, g = 1, b = 1}
            local glowAlpha = db.absorbBarOvershieldAlpha or 0.8
            local reversePos = db.absorbBarOvershieldReverse or false
            
            local healthOrient = db.healthOrientation or "HORIZONTAL"
            local isHorizontal = (healthOrient == "HORIZONTAL" or healthOrient == "HORIZONTAL_INV")
            local isReversed = (healthOrient == "HORIZONTAL_INV" or healthOrient == "VERTICAL_INV")
            

            local atMaxHP = not reversePos

            local atEnd = (atMaxHP ~= isReversed)
            
            glow:ClearAllPoints()
            glow:SetRotation(0)
            glow:SetTexCoord(0, 1, 0, 1)
            
            if glowStyle == "LINE" then
                glow:SetTexture("Interface\\Buttons\\WHITE8x8")
                glow:SetBlendMode("ADD")
                if isHorizontal then
                    if atEnd then
                        glow:SetPoint("TOPRIGHT", frame.healthBar, "TOPRIGHT", 0, 0)
                        glow:SetPoint("BOTTOMRIGHT", frame.healthBar, "BOTTOMRIGHT", 0, 0)
                    else
                        glow:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", 0, 0)
                        glow:SetPoint("BOTTOMLEFT", frame.healthBar, "BOTTOMLEFT", 0, 0)
                    end
                    glow:SetWidth(db.pixelPerfect and DF:PixelPerfect(2) or 2)
                else
                    if atEnd then
                        glow:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", 0, 0)
                        glow:SetPoint("TOPRIGHT", frame.healthBar, "TOPRIGHT", 0, 0)
                    else
                        glow:SetPoint("BOTTOMLEFT", frame.healthBar, "BOTTOMLEFT", 0, 0)
                        glow:SetPoint("BOTTOMRIGHT", frame.healthBar, "BOTTOMRIGHT", 0, 0)
                    end
                    glow:SetHeight(db.pixelPerfect and DF:PixelPerfect(2) or 2)
                end
                
            elseif glowStyle == "GRADIENT" then
                glow:SetBlendMode("ADD")
                if isHorizontal then
                    glow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\" .. (atEnd and "DF_Gradient_H_Rev" or "DF_Gradient_H"))
                    if atEnd then
                        glow:SetPoint("TOPRIGHT", frame.healthBar, "TOPRIGHT", 0, 0)
                        glow:SetPoint("BOTTOMRIGHT", frame.healthBar, "BOTTOMRIGHT", 0, 0)
                    else
                        glow:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", 0, 0)
                        glow:SetPoint("BOTTOMLEFT", frame.healthBar, "BOTTOMLEFT", 0, 0)
                    end
                    glow:SetWidth(20)
                else
                    glow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\" .. (atEnd and "DF_Gradient_V_Rev" or "DF_Gradient_V"))
                    if atEnd then
                        glow:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", 0, 0)
                        glow:SetPoint("TOPRIGHT", frame.healthBar, "TOPRIGHT", 0, 0)
                    else
                        glow:SetPoint("BOTTOMLEFT", frame.healthBar, "BOTTOMLEFT", 0, 0)
                        glow:SetPoint("BOTTOMRIGHT", frame.healthBar, "BOTTOMRIGHT", 0, 0)
                    end
                    glow:SetHeight(20)
                end
                
            elseif glowStyle == "GLOW" then
                glow:SetBlendMode("ADD")
                if isHorizontal then
                    glow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\" .. (atEnd and "DF_Gradient_H_Rev" or "DF_Gradient_H"))
                    if atEnd then
                        glow:SetPoint("TOPRIGHT", frame.healthBar, "TOPRIGHT", 0, 0)
                        glow:SetPoint("BOTTOMRIGHT", frame.healthBar, "BOTTOMRIGHT", 0, 0)
                    else
                        glow:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", 0, 0)
                        glow:SetPoint("BOTTOMLEFT", frame.healthBar, "BOTTOMLEFT", 0, 0)
                    end
                    glow:SetWidth(10)
                else
                    glow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\" .. (atEnd and "DF_Gradient_V_Rev" or "DF_Gradient_V"))
                    if atEnd then
                        glow:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", 0, 0)
                        glow:SetPoint("TOPRIGHT", frame.healthBar, "TOPRIGHT", 0, 0)
                    else
                        glow:SetPoint("BOTTOMLEFT", frame.healthBar, "BOTTOMLEFT", 0, 0)
                        glow:SetPoint("BOTTOMRIGHT", frame.healthBar, "BOTTOMRIGHT", 0, 0)
                    end
                    glow:SetHeight(10)
                end
                
            elseif glowStyle == "SPARK" then
                glow:SetBlendMode("ADD")
                if isHorizontal then
                    glow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\" .. (atEnd and "DF_Gradient_H_Rev" or "DF_Gradient_H"))
                    if atEnd then
                        glow:SetPoint("TOPRIGHT", frame.healthBar, "TOPRIGHT", 0, 0)
                        glow:SetPoint("BOTTOMRIGHT", frame.healthBar, "BOTTOMRIGHT", 0, 0)
                    else
                        glow:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", 0, 0)
                        glow:SetPoint("BOTTOMLEFT", frame.healthBar, "BOTTOMLEFT", 0, 0)
                    end
                    glow:SetWidth(5)
                else
                    glow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\" .. (atEnd and "DF_Gradient_V_Rev" or "DF_Gradient_V"))
                    if atEnd then
                        glow:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", 0, 0)
                        glow:SetPoint("TOPRIGHT", frame.healthBar, "TOPRIGHT", 0, 0)
                    else
                        glow:SetPoint("BOTTOMLEFT", frame.healthBar, "BOTTOMLEFT", 0, 0)
                        glow:SetPoint("BOTTOMRIGHT", frame.healthBar, "BOTTOMRIGHT", 0, 0)
                    end
                    glow:SetHeight(5)
                end
            end
            
            glow:SetVertexColor(glowColor.r, glowColor.g, glowColor.b, 1)
            glow:Show()

            if testIndex then
                glow:SetAlpha(glowAlpha)
            else
                glow:SetAlphaFromBoolean(isClamped, glowAlpha, 0)
            end
        elseif frame.absorbOvershieldGlow then
            frame.absorbOvershieldGlow:Hide()
        end
        
        local healthOrient = db.healthOrientation or "HORIZONTAL"
        local inset = DF:GetHealthBarBorderOverlap(frame, db)
        
        local barWidth = frame.healthBar:GetWidth() - (inset * 2)
        local barHeight = frame.healthBar:GetHeight() - (inset * 2)
        





        local edgeInset = DF:GetAbsorbEdgeInset(frame, db)



        local chainTex = DF:ResolveAbsorbChainAnchor(frame, db) or healthFillTexture
        if healthOrient == "HORIZONTAL" then
            customBar:SetOrientation("HORIZONTAL")
            customBar:SetReverseFill(false)
            customBar:SetWidth(barWidth)
            customBar:SetPoint("TOPLEFT", chainTex, "TOPRIGHT", 0, -edgeInset)
            customBar:SetPoint("BOTTOMLEFT", chainTex, "BOTTOMRIGHT", 0, edgeInset)
        elseif healthOrient == "HORIZONTAL_INV" then
            customBar:SetOrientation("HORIZONTAL")
            customBar:SetReverseFill(true)
            customBar:SetWidth(barWidth)
            customBar:SetPoint("TOPRIGHT", chainTex, "TOPLEFT", 0, -edgeInset)
            customBar:SetPoint("BOTTOMRIGHT", chainTex, "BOTTOMLEFT", 0, edgeInset)
        elseif healthOrient == "VERTICAL" then
            customBar:SetOrientation("VERTICAL")
            customBar:SetReverseFill(false)
            customBar:SetHeight(barHeight)
            customBar:SetPoint("BOTTOMLEFT", chainTex, "TOPLEFT", edgeInset, 0)
            customBar:SetPoint("BOTTOMRIGHT", chainTex, "TOPRIGHT", -edgeInset, 0)
        elseif healthOrient == "VERTICAL_INV" then
            customBar:SetOrientation("VERTICAL")
            customBar:SetReverseFill(true)
            customBar:SetHeight(barHeight)
            customBar:SetPoint("TOPLEFT", chainTex, "BOTTOMLEFT", edgeInset, 0)
            customBar:SetPoint("TOPRIGHT", chainTex, "BOTTOMRIGHT", -edgeInset, 0)
        end
        

        customBar:SetMinMaxValues(0, maxHealth)
        DF.SetBarValue(customBar, attachedAbsorbs, frame)
        UpdateAbsorbBreakout(frame, db, unit, isTestRender, absorbs, maxHealth, true)

        if customBar.border then customBar.border:Hide() end
        customBar:SetScript("OnUpdate", nil)




    elseif mode == "ATTACHED_OVERFLOW" then
        customBar:ClearAllPoints()
        customBar:SetParent(frame.healthBar)
        customBar:SetFrameStrata(frame:GetFrameStrata())


        customBar:SetFrameLevel(absorbLevel)
        




        DF:ApplyBarTextureTiling(customBar, tex)
        
        if customBar.bg then customBar.bg:Hide() end
        
        local healthFillTexture = frame.healthBar:GetStatusBarTexture()
        if not healthFillTexture then
            customBar:Hide()
            if frame.absorbOverflowBar then frame.absorbOverflowBar:Hide() end
            return
        end
        

        local attachedAbsorbs = absorbs
        local isClamped = false
        


        if isTestRender then
















            if (db.absorbBarAttachedClampMode or 1) == 1 then




                local rmb = frame.dfReducedMaxHealthBar
                local reducedShare = (rmb and rmb:IsShown()
                    and not frame.dfReducedMaxHealthClipping) and (testReducedPct or 0) or 0
                local usable = maxHealth * (1 - reducedShare)
                local curHealth = testHealthPercent * maxHealth
                local incoming = (DF.ChainEndKey(frame, db) ~= "fill")
                        and math.max(0, (testIncomingPercent or 0) - (testHealAbsorbPct or 0)) * maxHealth or 0
                local available = usable - curHealth - incoming
                if absorbs > available then
                    attachedAbsorbs = math.max(0, available)
                    isClamped = true
                end
            end
        elseif CreateUnitHealPredictionCalculator and unit then
            if not frame.absorbCalculator then
                frame.absorbCalculator = CreateUnitHealPredictionCalculator()
            end
            local calc = frame.absorbCalculator
            







            local clampMode = db.absorbBarAttachedClampMode or 1
            if clampMode == 1 and DF.ChainEndKey(frame, db) ~= "fill" then clampMode = 0 end
            if calc.SetDamageAbsorbClampMode then calc:SetDamageAbsorbClampMode(clampMode) end






            if calc.SetHealAbsorbMode then calc:SetHealAbsorbMode(0) end


            UnitGetDetailedHealPrediction(unit, nil, calc)




            if calc.GetMaximumHealth then maxHealth = calc:GetMaximumHealth() end


            if calc.GetDamageAbsorbs then
                local result1, result2 = calc:GetDamageAbsorbs()
                if result1 then
                    attachedAbsorbs = result1
                    isClamped = result2
                end
            end
        end

        local healthOrient = db.healthOrientation or "HORIZONTAL"
        local inset = DF:GetHealthBarBorderOverlap(frame, db)
        
        local barWidth = frame.healthBar:GetWidth() - (inset * 2)
        local barHeight = frame.healthBar:GetHeight() - (inset * 2)
        




        local edgeInset = DF:GetAbsorbEdgeInset(frame, db)



        local chainTex = DF:ResolveAbsorbChainAnchor(frame, db) or healthFillTexture
        if healthOrient == "HORIZONTAL" then
            customBar:SetOrientation("HORIZONTAL")
            customBar:SetReverseFill(false)
            customBar:SetWidth(barWidth)
            customBar:SetPoint("TOPLEFT", chainTex, "TOPRIGHT", 0, -edgeInset)
            customBar:SetPoint("BOTTOMLEFT", chainTex, "BOTTOMRIGHT", 0, edgeInset)
        elseif healthOrient == "HORIZONTAL_INV" then
            customBar:SetOrientation("HORIZONTAL")
            customBar:SetReverseFill(true)
            customBar:SetWidth(barWidth)
            customBar:SetPoint("TOPRIGHT", chainTex, "TOPLEFT", 0, -edgeInset)
            customBar:SetPoint("BOTTOMRIGHT", chainTex, "BOTTOMLEFT", 0, edgeInset)
        elseif healthOrient == "VERTICAL" then
            customBar:SetOrientation("VERTICAL")
            customBar:SetReverseFill(false)
            customBar:SetHeight(barHeight)
            customBar:SetPoint("BOTTOMLEFT", chainTex, "TOPLEFT", edgeInset, 0)
            customBar:SetPoint("BOTTOMRIGHT", chainTex, "TOPRIGHT", -edgeInset, 0)
        elseif healthOrient == "VERTICAL_INV" then
            customBar:SetOrientation("VERTICAL")
            customBar:SetReverseFill(true)
            customBar:SetHeight(barHeight)
            customBar:SetPoint("TOPLEFT", chainTex, "BOTTOMLEFT", edgeInset, 0)
            customBar:SetPoint("TOPRIGHT", chainTex, "BOTTOMRIGHT", -edgeInset, 0)
        end
        

        customBar:SetMinMaxValues(0, maxHealth)
        DF.SetBarValue(customBar, attachedAbsorbs, frame)
        
        if customBar.border then customBar.border:Hide() end
        customBar:SetScript("OnUpdate", nil)
        

        if not customBar.visibilityHelper then
            customBar.visibilityHelper = customBar:CreateTexture(nil, "BACKGROUND")
            customBar.visibilityHelper:SetSize(1, 1)
            customBar.visibilityHelper:SetColorTexture(0, 0, 0, 0)
        end
        

        if not frame.absorbOverflowBar then
            frame.absorbOverflowBar = CreateFrame("StatusBar", nil, frame.healthBar)
            frame.absorbOverflowBar:SetMinMaxValues(0, 1)
            frame.absorbOverflowBar:EnableMouse(false)
        end
        

        if not frame.absorbOverflowBar.visibilityHelper then
            frame.absorbOverflowBar.visibilityHelper = frame.absorbOverflowBar:CreateTexture(nil, "BACKGROUND")
            frame.absorbOverflowBar.visibilityHelper:SetSize(1, 1)
            frame.absorbOverflowBar.visibilityHelper:SetColorTexture(0, 0, 0, 0)
        end
        
        local overflowBar = frame.absorbOverflowBar









        local overflowVisHelper = overflowBar.visibilityHelper
        local attachedVisHelper = customBar.visibilityHelper


        overflowBar:ClearAllPoints()




        overflowBar:SetFrameLevel(customBar:GetFrameLevel())
        

        local texture = db.absorbBarTexture or DF.STOCK_BAR_TEXTURE
        if type(texture) == "table" then
            texture = texture.path or DF.STOCK_BAR_TEXTURE
        end


        texture = DF:ResolveBarTexture(texture, isVerticalFill, db.absorbBarTileMirror)
        local overflowApplied = DF:SafeSetStatusBarTexture(overflowBar, texture)

        local color = db.absorbBarColor or {r = 1, g = 1, b = 1, a = 0.7}
        overflowBar:SetStatusBarColor(color.r, color.g, color.b, color.a or 0.7)




        DF:ApplyBarTextureTiling(overflowBar, overflowApplied == false and DF.STOCK_BAR_TEXTURE or texture)
        if DF:BarTextureLayersWanted(overflowBar, db, "absorbBar") then
            DF:ApplyBarTextureLayers(overflowBar, "absorbBar", db, DF:BarLayerOpts(
                frame.healthBar, isVerticalFill, color, db.absorbBarBlendMode or "BLEND"))
        end
        DF:MaskBarToHealthBar(frame, overflowBar, true)
        

        local overflowInset = DF:GetAbsorbEdgeInset(frame, db)
        overflowBar:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", overflowInset, -overflowInset)
        overflowBar:SetPoint("BOTTOMRIGHT", frame.healthBar, "BOTTOMRIGHT", -overflowInset, overflowInset)
        overflowBar:SetMinMaxValues(0, maxHealth)
        

        local overlayReverse = db.absorbBarOverlayReverse or false
        
        if healthOrient == "HORIZONTAL" then
            overflowBar:SetOrientation("HORIZONTAL")
            overflowBar:SetReverseFill(not overlayReverse)
        elseif healthOrient == "HORIZONTAL_INV" then
            overflowBar:SetOrientation("HORIZONTAL")
            overflowBar:SetReverseFill(overlayReverse)
        elseif healthOrient == "VERTICAL" then
            overflowBar:SetOrientation("VERTICAL")
            overflowBar:SetReverseFill(not overlayReverse)
        elseif healthOrient == "VERTICAL_INV" then
            overflowBar:SetOrientation("VERTICAL")
            overflowBar:SetReverseFill(overlayReverse)
        end
        

        DF.SetBarValue(overflowBar, absorbs, frame)
        






        local visAlpha = 1
        if db.oorEnabled then
            local inRange = frame.dfInRange
            if not (issecretvalue and issecretvalue(inRange)) then
                if inRange == false then
                    visAlpha = db.oorAbsorbBarAlpha or 0.5
                end
            end

        end
        overflowVisHelper:Show()
        overflowVisHelper:SetAlphaFromBoolean(isClamped, visAlpha, 0)
        overflowBar:SetAlpha(overflowVisHelper:GetAlpha())
        overflowBar:Show()

        attachedVisHelper:Show()
        attachedVisHelper:SetAlphaFromBoolean(isClamped, 0, visAlpha)
        customBar:SetAlpha(attachedVisHelper:GetAlpha())




    else

        customBar:ClearAllPoints()
        

        customBar:SetParent(frame.healthBar)
        customBar:SetFrameStrata(frame:GetFrameStrata())


        customBar:SetFrameLevel(absorbLevel)
        
        if customBar.bg then customBar.bg:Hide() end
        



        local overlayInset = DF:GetAbsorbEdgeInset(frame, db)
        customBar:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", overlayInset, -overlayInset)
        customBar:SetPoint("BOTTOMRIGHT", frame.healthBar, "BOTTOMRIGHT", -overlayInset, overlayInset)
        customBar:SetMinMaxValues(0, maxHealth)
        

        local healthOrient = db.healthOrientation or "HORIZONTAL"
        local overlayReverse = db.absorbBarOverlayReverse or false
        
        if healthOrient == "HORIZONTAL" then
            customBar:SetOrientation("HORIZONTAL")
            customBar:SetReverseFill(not overlayReverse)
        elseif healthOrient == "HORIZONTAL_INV" then
            customBar:SetOrientation("HORIZONTAL")
            customBar:SetReverseFill(overlayReverse)
        elseif healthOrient == "VERTICAL" then
            customBar:SetOrientation("VERTICAL")
            customBar:SetReverseFill(not overlayReverse)
        elseif healthOrient == "VERTICAL_INV" then
            customBar:SetOrientation("VERTICAL")
            customBar:SetReverseFill(overlayReverse)
        end
        

        if customBar.borderLines then
            for i = 1, 4 do
                customBar.borderLines[i]:Hide()
            end
        end
        if customBar.border then
            customBar.border:Hide()
        end
        customBar:SetScript("OnUpdate", nil)


        DF.SetBarValue(customBar, absorbs, frame)
    end





    CacheAbsorbLayoutState(frame, db)
end

















function DF:RefreshAbsorbBarVisibility(frame)
    if not frame or not frame.dfAbsorbBar or not frame.absorbOverflowBar then return end
    if not frame.dfAbsorbBar:IsShown() then return end
    if DF:FrameInTestScope(frame, "any") then return end

    local db = DF:GetFrameDB(frame)
    if not db then return end
    if (db.absorbBarMode or "OVERLAY") ~= "ATTACHED_OVERFLOW" then return end




    local isClamped = false
    local unit = frame.unit
    if frame.absorbCalculator and unit and CreateUnitHealPredictionCalculator then
        UnitGetDetailedHealPrediction(unit, nil, frame.absorbCalculator)
        if frame.absorbCalculator.GetDamageAbsorbs then
            local r1, r2 = frame.absorbCalculator:GetDamageAbsorbs()
            if r1 then
                isClamped = r2
            end
        end
    end






    local visAlpha = 1
    if db.oorEnabled then
        local inRange = frame.dfInRange
        if not (issecretvalue and issecretvalue(inRange)) and inRange == false then
            visAlpha = db.oorAbsorbBarAlpha or 0.5
        end
    end



    local attachedHelper = frame.dfAbsorbBar.visibilityHelper
    local overflowHelper = frame.absorbOverflowBar.visibilityHelper
    if attachedHelper then
        attachedHelper:SetAlphaFromBoolean(isClamped, 0, visAlpha)
        frame.dfAbsorbBar:SetAlpha(attachedHelper:GetAlpha())
    end
    if overflowHelper then
        overflowHelper:SetAlphaFromBoolean(isClamped, visAlpha, 0)
        frame.absorbOverflowBar:SetAlpha(overflowHelper:GetAlpha())
    end
end










function DF:UpdateHealAbsorb(frame, testIndex)
    if not frame then return end
    if not frame.healthBar then return end


    if frame.dfNoHealAbsorbBar then
        if frame.dfHealAbsorbBar then frame.dfHealAbsorbBar:Hide() end
        return
    end


    if DF:FrameInTestScope(frame, "any") and testIndex == nil and frame.dfIsTestFrame then return end
    
    local unit = frame.unit
    local db = DF:GetFrameDB(frame)
    local mode = db.healAbsorbBarMode or "OVERLAY"
    

    local maxHealth, healAbsorb
    local isTestRender = false
    


    local testScope = testIndex ~= nil and DF:FrameInTestScope(frame, "any")
    if testScope and (DF.testMode or not DF.raidTestMode) then


        local testData = type(testIndex) == "table" and testIndex or DF:GetTestUnitData(testIndex)
        if testData then
            maxHealth = testData.maxHealth




            healAbsorb = (testData.healAbsorbPercent or 0) * maxHealth
            isTestRender = true
        else
            maxHealth = 100000
            healAbsorb = 0
        end
    elseif testScope then
        local testData = type(testIndex) == "table" and testIndex or DF:GetTestUnitData(testIndex, true)
        if testData then
            maxHealth = testData.maxHealth




            healAbsorb = (testData.healAbsorbPercent or 0) * maxHealth
            isTestRender = true
        else
            maxHealth = 100000
            healAbsorb = 0
        end
    else


        if not unit or (not frame.dfStandalone and unit ~= "player" and not unit:match("^party%d$") and not unit:match("^raid%d+$")) then
            return
        end
        

        if not UnitExists(unit) then
            if frame.dfHealAbsorbBar then frame.dfHealAbsorbBar:Hide() end
            return
        end
        

        maxHealth = UnitHealthMax(unit)
        healAbsorb = UnitGetTotalHealAbsorbs(unit)
    end
    

    if frame.myHealAbsorb then frame.myHealAbsorb:Hide() end
    if frame.myHealAbsorbLeftShadow then frame.myHealAbsorbLeftShadow:Hide() end
    if frame.myHealAbsorbRightShadow then frame.myHealAbsorbRightShadow:Hide() end
    if frame.myHealAbsorbOverlay then frame.myHealAbsorbOverlay:Hide() end
    

    if not frame.dfHealAbsorbBar then
        frame.dfHealAbsorbBar = CreateFrame("StatusBar", nil, frame)
        frame.dfHealAbsorbBar:SetMinMaxValues(0, 1)
        frame.dfHealAbsorbBar:EnableMouse(false)
        

        local bg = frame.dfHealAbsorbBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(true)
        bg:SetColorTexture(0, 0, 0, 0.5)
        frame.dfHealAbsorbBar.bg = bg
    end
    
    local bar = frame.dfHealAbsorbBar
    local healthLevel = frame.healthBar:GetFrameLevel()
    local healAbsorbLevel = DF:ResolveHealAbsorbBarLevel(frame, db) or (healthLevel + 5)
    
    bar:SetParent(frame)
    bar:SetFrameStrata(frame:GetFrameStrata())
    bar:SetFrameLevel(healAbsorbLevel)
    

    local tex, healAbsorbVertical = ResolveBarTextureForFill(db, db.healAbsorbBarTexture or DF.STOCK_BAR_TEXTURE,
        mode, "healAbsorbBarOrientation")
    local col = db.healAbsorbBarColor or {r = 0.4, g = 0.1, b = 0.1, a = 0.7}
    local blendMode = db.healAbsorbBarBlendMode or "BLEND"
    

    if bar.currentTexture ~= tex then
        bar.currentTexture = tex


        DF:SafeSetStatusBarTexture(bar, tex)
        local barTex = bar:GetStatusBarTexture()
        if barTex then
            barTex:SetDesaturated(false)
            barTex:SetDrawLayer("ARTWORK", 1)
        end
        HoldFillUntilPlaced(bar)
    end
    

    local barTex = bar:GetStatusBarTexture()
    if barTex then
        barTex:SetBlendMode(blendMode)
    end
    
    SetFillColor(bar, col.r, col.g, col.b, col.a or 0.7)
    if DF:BarTextureLayersWanted(bar, db, "healAbsorbBar") then
        DF:ApplyBarTextureLayers(bar, "healAbsorbBar", db, DF:BarLayerOpts(
            (mode == "FLOATING") and bar or frame.healthBar, healAbsorbVertical, col, blendMode))
    end
    DF:MaskBarToHealthBar(frame, bar, mode ~= "FLOATING")
    
    bar:ClearAllPoints()
    



    if mode == "FLOATING" then
        bar:SetParent(frame)
        bar:SetFrameLevel(healAbsorbLevel)
        
        if bar.bg then
            bar.bg:Show()
            local bgC = db.healAbsorbBarBackgroundColor or {r = 0, g = 0, b = 0, a = 0.5}
            bar.bg:SetColorTexture(bgC.r, bgC.g, bgC.b, bgC.a)
        end
        

        if bar.border then bar.border:Hide() end
        bar:SetScript("OnUpdate", nil)
        

        local orientation = db.healAbsorbBarOrientation or "HORIZONTAL"
        bar:SetOrientation(orientation)
        bar:SetReverseFill(db.healAbsorbBarReverse or false)
        
        local w = db.healAbsorbBarWidth or 50
        local h = db.healAbsorbBarHeight or 6
        

        if db.pixelPerfect then
            w = DF:PixelPerfect(w)
            h = DF:PixelPerfect(h)
        end
        
        if orientation == "VERTICAL" then
            bar:SetWidth(h)
            bar:SetHeight(w)
        else
            bar:SetWidth(w)
            bar:SetHeight(h)
        end
        
        local anchor = db.healAbsorbBarAnchor or "CENTER"
        local x = db.healAbsorbBarX or 0
        local y = db.healAbsorbBarY or 0
        bar:SetPoint(anchor, frame, anchor, x, y)
        




    elseif mode == "ATTACHED" then
        bar:ClearAllPoints()
        bar:SetParent(frame.healthBar)

        bar:SetFrameLevel(healAbsorbLevel)
        



        DF:ApplyBarTextureTiling(bar, bar.dfAppliedTexture)
        
        if bar.bg then bar.bg:Hide() end
        
        local healthFillTexture = frame.healthBar:GetStatusBarTexture()
        if not healthFillTexture then
            bar:Hide()
            return
        end
        







        local attachedHealAbsorb = healAbsorb

        if not isTestRender and CreateUnitHealPredictionCalculator and unit then
            if not frame.healAbsorbCalculator then
                frame.healAbsorbCalculator = CreateUnitHealPredictionCalculator()
            end
            local calc = frame.healAbsorbCalculator
            

            if calc.SetHealAbsorbClampMode then calc:SetHealAbsorbClampMode(0) end







            if calc.SetHealAbsorbMode then calc:SetHealAbsorbMode(1) end
            

            UnitGetDetailedHealPrediction(unit, nil, calc)

            if calc.GetMaximumHealth then maxHealth = calc:GetMaximumHealth() end
            

            if calc.GetHealAbsorbs then
                local result = calc:GetHealAbsorbs()
                if result then
                    attachedHealAbsorb = result
                end
            end
        end
        

        if frame.healAbsorbOvershieldGlow then
            frame.healAbsorbOvershieldGlow:Hide()
        end
        
        local healthOrient = db.healthOrientation or "HORIZONTAL"
        local inset = DF:GetHealthBarBorderOverlap(frame, db)
        
        local barWidth = frame.healthBar:GetWidth() - (inset * 2)
        local barHeight = frame.healthBar:GetHeight() - (inset * 2)
        





        local edgeInset = DF:GetAbsorbEdgeInset(frame, db)
        if healthOrient == "HORIZONTAL" then
            bar:SetOrientation("HORIZONTAL")
            bar:SetReverseFill(true)
            bar:SetWidth(barWidth)
            bar:SetPoint("TOPRIGHT", healthFillTexture, "TOPRIGHT", 0, -edgeInset)
            bar:SetPoint("BOTTOMRIGHT", healthFillTexture, "BOTTOMRIGHT", 0, edgeInset)
        elseif healthOrient == "HORIZONTAL_INV" then
            bar:SetOrientation("HORIZONTAL")
            bar:SetReverseFill(false)
            bar:SetWidth(barWidth)
            bar:SetPoint("TOPLEFT", healthFillTexture, "TOPLEFT", 0, -edgeInset)
            bar:SetPoint("BOTTOMLEFT", healthFillTexture, "BOTTOMLEFT", 0, edgeInset)
        elseif healthOrient == "VERTICAL" then
            bar:SetOrientation("VERTICAL")
            bar:SetReverseFill(true)
            bar:SetHeight(barHeight)
            bar:SetPoint("TOPLEFT", healthFillTexture, "TOPLEFT", edgeInset, 0)
            bar:SetPoint("TOPRIGHT", healthFillTexture, "TOPRIGHT", -edgeInset, 0)
        elseif healthOrient == "VERTICAL_INV" then
            bar:SetOrientation("VERTICAL")
            bar:SetReverseFill(false)
            bar:SetHeight(barHeight)
            bar:SetPoint("BOTTOMLEFT", healthFillTexture, "BOTTOMLEFT", edgeInset, 0)
            bar:SetPoint("BOTTOMRIGHT", healthFillTexture, "BOTTOMRIGHT", -edgeInset, 0)
        end
        

        bar:SetMinMaxValues(0, maxHealth)
        DF.SetBarValue(bar, attachedHealAbsorb, frame)
        
        if bar.border then bar.border:Hide() end
        bar:SetScript("OnUpdate", nil)
        bar:Show()
        return
        



    else
        bar:SetParent(frame.healthBar)

        bar:SetFrameLevel(healAbsorbLevel)
        
        if bar.bg then bar.bg:Hide() end
        


        local overlayInset = DF:GetAbsorbEdgeInset(frame, db)
        bar:ClearAllPoints()
        bar:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", overlayInset, -overlayInset)
        bar:SetPoint("BOTTOMRIGHT", frame.healthBar, "BOTTOMRIGHT", -overlayInset, overlayInset)
        


        local healthOrient = db.healthOrientation or "HORIZONTAL"
        local overlayReverse = db.healAbsorbBarOverlayReverse or false
        
        if healthOrient == "HORIZONTAL" then
            bar:SetOrientation("HORIZONTAL")
            bar:SetReverseFill(overlayReverse)
        elseif healthOrient == "HORIZONTAL_INV" then
            bar:SetOrientation("HORIZONTAL")
            bar:SetReverseFill(not overlayReverse)
        elseif healthOrient == "VERTICAL" then
            bar:SetOrientation("VERTICAL")
            bar:SetReverseFill(overlayReverse)
        elseif healthOrient == "VERTICAL_INV" then
            bar:SetOrientation("VERTICAL")
            bar:SetReverseFill(not overlayReverse)
        end
        

        if bar.borderLines then
            for i = 1, 4 do
                bar.borderLines[i]:Hide()
            end
        end
        if bar.border then
            bar.border:Hide()
        end
        bar:SetScript("OnUpdate", nil)
    end
    


    bar:SetMinMaxValues(0, maxHealth)
    DF.SetBarValue(bar, healAbsorb, frame)
    bar:Show()
end















local function GetOrCreateHealPredSegment2(frame)
    if not frame.dfHealPredictionBar2 then
        local seg = CreateFrame("StatusBar", nil, frame)
        seg:SetMinMaxValues(0, 1)
        seg:EnableMouse(false)
        frame.dfHealPredictionBar2 = seg
    end
    return frame.dfHealPredictionBar2
end


local function StyleHealPredSegment(seg, tex, blendMode, color, db, layerOpts)
    if seg.currentTexture ~= tex then
        seg.currentTexture = tex
        DF:SafeSetStatusBarTexture(seg, tex)
        local t = seg:GetStatusBarTexture()
        if t then t:SetDrawLayer("ARTWORK", 1) end
        HoldFillUntilPlaced(seg)
    end
    local t = seg:GetStatusBarTexture()
    if t then t:SetBlendMode(blendMode) end
    SetFillColor(seg, color.r, color.g, color.b, color.a or 0.7)
    if db and layerOpts and DF:BarTextureLayersWanted(seg, db, "healPrediction") then
        DF:ApplyBarTextureLayers(seg, "healPrediction", db, DF:BarLayerOpts(
            layerOpts.span, layerOpts.isVertical, color, blendMode))
    end
end






local OVERHEAL_SPARK_ALPHA = 0.8
local OVERHEAL_SPARK_SIZE = 5
local SPARK_MEDIA = "Interface\\AddOns\\DandersFrames\\Media\\"


local function UpdateOverhealSpark(frame, db, color, overhealing, known)
    local spark = frame.dfOverhealSpark
    if not (db.healPredictionShowOverheal and known) then
        if spark then spark:Hide() end
        return
    end
    local host = frame.dfOverhealHost
    if not host then
        host = CreateFrame("Frame", nil, frame)
        host:SetAllPoints(frame.healthBar)
        frame.dfOverhealHost = host
    end
    host:SetFrameLevel(frame:GetFrameLevel() + 13)
    if not spark then
        spark = host:CreateTexture(nil, "OVERLAY", nil, 6)
        spark:SetBlendMode("ADD")
        frame.dfOverhealSpark = spark
        DF:HoleBarToResourceBar(frame, host, true)
    end

    local orient = db.healthOrientation or "HORIZONTAL"
    if spark.dfOrient ~= orient then
        spark.dfOrient = orient
        local hb = frame.healthBar
        spark:ClearAllPoints()
        if orient == "HORIZONTAL_INV" then
            spark:SetTexture(SPARK_MEDIA .. "DF_Gradient_H")
            spark:SetPoint("TOPLEFT", hb, "TOPLEFT", 0, 0)
            spark:SetPoint("BOTTOMLEFT", hb, "BOTTOMLEFT", 0, 0)
            spark:SetWidth(OVERHEAL_SPARK_SIZE)
        elseif orient == "VERTICAL" then
            spark:SetTexture(SPARK_MEDIA .. "DF_Gradient_V_Rev")
            spark:SetPoint("TOPLEFT", hb, "TOPLEFT", 0, 0)
            spark:SetPoint("TOPRIGHT", hb, "TOPRIGHT", 0, 0)
            spark:SetHeight(OVERHEAL_SPARK_SIZE)
        elseif orient == "VERTICAL_INV" then
            spark:SetTexture(SPARK_MEDIA .. "DF_Gradient_V")
            spark:SetPoint("BOTTOMLEFT", hb, "BOTTOMLEFT", 0, 0)
            spark:SetPoint("BOTTOMRIGHT", hb, "BOTTOMRIGHT", 0, 0)
            spark:SetHeight(OVERHEAL_SPARK_SIZE)
        else
            spark:SetTexture(SPARK_MEDIA .. "DF_Gradient_H_Rev")
            spark:SetPoint("TOPRIGHT", hb, "TOPRIGHT", 0, 0)
            spark:SetPoint("BOTTOMRIGHT", hb, "BOTTOMRIGHT", 0, 0)
            spark:SetWidth(OVERHEAL_SPARK_SIZE)
        end
    end
    spark:SetVertexColor(color.r, color.g, color.b, 1)
    spark:SetAlphaFromBoolean(overhealing, OVERHEAL_SPARK_ALPHA, 0)
    spark:Show()
end





local function UpdateHealBreakout(frame, db, unit, showMode, testAmount, maxHealth, style)
    local pct = db.healPredictionBreakout or 0
    local bo = frame.dfHealBreakout
    local main = frame.dfHealPredictionBar
    if pct <= 0 or not main then return HideBreakout(bo) end
    if testAmount == nil and not (unit and CreateUnitHealPredictionCalculator) then return HideBreakout(bo) end
    if not bo then
        bo = CreateFrame("StatusBar", nil, main)
        bo:SetMinMaxValues(0, 1)
        bo:EnableMouse(false)
        frame.dfHealBreakout = bo
    end
    if bo:GetParent() ~= main then bo:SetParent(main) end
    bo:SetFrameLevel(style.level)
    StyleHealPredSegment(bo, style.tex, style.blendMode, style.color, db, style.layerOpts)
    local orient = db.healthOrientation or "HORIZONTAL"
    AnchorHealPredSegment(bo, style.anchorTex, orient, style.w, style.h)
    MaskBarToBreakoutStrip(frame, bo, orient, pct, db)
    if testAmount ~= nil then
        bo:SetMinMaxValues(0, maxHealth)
        DF.SetBarValue(bo, testAmount, frame)
    else
        local calc = frame.dfHealBreakoutCalc
        if not calc then
            calc = CreateUnitHealPredictionCalculator()
            calc:SetIncomingHealClampMode(0)
            if calc.SetHealAbsorbMode then calc:SetHealAbsorbMode(0) end
            frame.dfHealBreakoutCalc = calc
        end
        calc:SetIncomingHealOverflowPercent(1 + pct / 100)
        local healerUnit = (showMode == "MINE" or showMode == "OTHERS" or showMode == "SPLIT") and "player" or nil
        UnitGetDetailedHealPrediction(unit, healerUnit, calc)
        if calc.GetMaximumHealth then
            bo:SetMinMaxValues(0, calc:GetMaximumHealth())
        else
            bo:SetMinMaxValues(0, UnitHealthMax(unit))
        end
        local amount, fromHealer, fromOthers = calc:GetIncomingHeals()
        if showMode == "MINE" then
            DF.SetBarValue(bo, fromHealer, frame)
        elseif showMode == "OTHERS" then
            DF.SetBarValue(bo, fromOthers, frame)
        else
            DF.SetBarValue(bo, amount, frame)
        end
    end
    bo:Show()
end



local function testHealValues(frame, db, showMode, testData)
    local maxHealth = (testData and testData.maxHealth) or 100000
    local healthPct = (testData and testData.healthPercent) or 0.75
    local healPct = (testData and testData.healPredictionPercent) or 0









    local haPct = (db.testShowAbsorbs and testData and testData.healAbsorbPercent) or 0
    local total = math.max(0, healPct - haPct) * maxHealth


    local missing = math.max(0, maxHealth - healthPct * maxHealth)
    local overhealing = total > missing

    local breakoutTotal = math.min(total, missing + (db.healPredictionBreakout or 0) / 100 * maxHealth)
    total = math.min(total, missing)


    local myHeals, othersHeals = total * 0.5, total * 0.5
    frame.dfTotalHeals, frame.dfMyHeals, frame.dfOthersHeals = total, myHeals, othersHeals
    local incomingHeals
    if showMode == "MINE" or showMode == "SPLIT" then
        incomingHeals = myHeals
    elseif showMode == "OTHERS" then
        incomingHeals = othersHeals
    else
        incomingHeals = total
    end

    if showMode == "MINE" or showMode == "OTHERS" then breakoutTotal = breakoutTotal * 0.5 end
    return maxHealth, incomingHeals, myHeals, othersHeals, overhealing, breakoutTotal
end

function DF:UpdateHealPrediction(frame, testIndex)
    if not frame or not frame.healthBar then return end

    if DF:FrameInTestScope(frame, "any") and testIndex == nil and frame.dfIsTestFrame then return end

    if frame.dfOverhealSpark then frame.dfOverhealSpark:Hide() end
    

    if DF:MemTestDisabled("enableHealPrediction") and not DF:FrameInTestScope(frame, "any") then
        if frame.dfHealPredictionBar then frame.dfHealPredictionBar:Hide() end
        return
    end
    
    local unit = frame.unit
    local db = DF:GetFrameDB(frame)
    

    if not db.healPredictionEnabled then
        if frame.dfHealPredictionBar then
            frame.dfHealPredictionBar:Hide()
        end
        if frame.dfHealPredictionBar2 then
            frame.dfHealPredictionBar2:Hide()
        end
        return
    end
    
    local mode = db.healPredictionMode or "OVERLAY"
    local showMode = db.healPredictionShowMode or "ALL"


    local isSplit = (showMode == "SPLIT")


    local maxHealth, incomingHeals
    local myHeals, othersHeals
    local overhealing
    local haveOverheal = false
    local testBreakout















    local testScope = testIndex ~= nil and DF:FrameInTestScope(frame, "any")
    if testScope and (DF.testMode or not DF.raidTestMode) then


        maxHealth, incomingHeals, myHeals, othersHeals, overhealing, testBreakout = testHealValues(frame, db, showMode,
            type(testIndex) == "table" and testIndex or DF:GetTestUnitData(testIndex))
        haveOverheal = true
    elseif testScope then
        maxHealth, incomingHeals, myHeals, othersHeals, overhealing, testBreakout = testHealValues(frame, db, showMode,
            type(testIndex) == "table" and testIndex or DF:GetTestUnitData(testIndex, true))
        haveOverheal = true
    else


        if not unit or (not frame.dfStandalone and unit ~= "player" and not unit:match("^party%d$") and not unit:match("^raid%d+$")) then
            return
        end
        

        if not UnitExists(unit) then
            if frame.dfHealPredictionBar then frame.dfHealPredictionBar:Hide() end
            if frame.dfHealPredictionBar2 then frame.dfHealPredictionBar2:Hide() end
            return
        end




        if (UnitIsPlayer(unit) and not UnitIsConnected(unit)) or UnitIsDead(unit) or UnitIsGhost(unit) then
            if frame.dfHealPredictionBar then frame.dfHealPredictionBar:Hide() end
            if frame.dfHealPredictionBar2 then frame.dfHealPredictionBar2:Hide() end
            return
        end


        maxHealth = UnitHealthMax(unit)
        


        if CreateUnitHealPredictionCalculator then
            if not frame.healPredictionCalculator then
                frame.healPredictionCalculator = CreateUnitHealPredictionCalculator()
            end
            
            local calc = frame.healPredictionCalculator
            




            calc:SetIncomingHealClampMode(0)




            calc:SetIncomingHealOverflowPercent(1.0)





            if calc.SetHealAbsorbMode then calc:SetHealAbsorbMode(0) end
            


            local healerUnit = nil
            if showMode == "MINE" or showMode == "OTHERS" or showMode == "SPLIT" then
                healerUnit = "player"
            end

            UnitGetDetailedHealPrediction(unit, healerUnit, calc)

            if calc.GetMaximumHealth then maxHealth = calc:GetMaximumHealth() end

            local amount, amountFromHealer, amountFromOthers, clamped = calc:GetIncomingHeals()
            myHeals, othersHeals = amountFromHealer, amountFromOthers
            overhealing = clamped

            haveOverheal = (issecretvalue and issecretvalue(clamped)) or clamped ~= nil











            frame.dfTotalHeals = amount
            frame.dfMyHeals = amountFromHealer
            frame.dfOthersHeals = amountFromOthers

            if showMode == "MINE" then
                incomingHeals = amountFromHealer
            elseif showMode == "OTHERS" then
                incomingHeals = amountFromOthers
            elseif showMode == "SPLIT" then

                incomingHeals = amountFromHealer
            else
                incomingHeals = amount
            end
        else


            if showMode == "MINE" then
                incomingHeals = UnitGetIncomingHeals(unit, "player")
            else
                incomingHeals = UnitGetIncomingHeals(unit)
            end
        end
        

        if not incomingHeals then
            if frame.dfHealPredictionBar then
                frame.dfHealPredictionBar:Hide()
            end
            return
        end
    end
    



    local color
    local othersColor = db.healPredictionOthersColor or {r = 0.0, g = 0.5, b = 0.8, a = 0.7}
    if showMode == "MINE" or isSplit then
        color = db.healPredictionMyColor or {r = 0.0, g = 0.8, b = 0.2, a = 0.7}
    elseif showMode == "OTHERS" then
        color = othersColor
    else
        color = db.healPredictionAllColor or {r = 0.0, g = 0.7, b = 0.4, a = 0.7}
    end
    

    if not frame.dfHealPredictionBar then
        frame.dfHealPredictionBar = CreateFrame("StatusBar", nil, frame)
        frame.dfHealPredictionBar:SetMinMaxValues(0, 1)
        frame.dfHealPredictionBar:EnableMouse(false)
        

        local bg = frame.dfHealPredictionBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(true)
        bg:SetColorTexture(0, 0, 0, 0.5)
        frame.dfHealPredictionBar.bg = bg
    end
    
    local bar = frame.dfHealPredictionBar


    if not isSplit and frame.dfHealPredictionBar2 then
        frame.dfHealPredictionBar2:Hide()
    end





    local healthLevel = frame.healthBar:GetFrameLevel()



    local predictionLevel = DF:ResolveHealPredictionBarLevel(frame, db) or (healthLevel + 1)


    local tex, healPredVertical = ResolveBarTextureForFill(db, db.healPredictionTexture or DF.STOCK_BAR_TEXTURE,
        mode, "healPredictionOrientation")
    local blendMode = db.healPredictionBlendMode or "BLEND"
    

    if bar.currentTexture ~= tex then
        bar.currentTexture = tex
        DF:SafeSetStatusBarTexture(bar, tex)
        local barTex = bar:GetStatusBarTexture()
        if barTex then
            barTex:SetDrawLayer("ARTWORK", 1)
        end
        HoldFillUntilPlaced(bar)
    end
    
    local barTex = bar:GetStatusBarTexture()
    if barTex then
        barTex:SetBlendMode(blendMode)
    end
    
    SetFillColor(bar, color.r, color.g, color.b, color.a or 0.7)



    local healPredLayerOpts = bar.dfLayerOpts
    if not healPredLayerOpts then
        healPredLayerOpts = {}
        bar.dfLayerOpts = healPredLayerOpts
    end
    healPredLayerOpts.span = (mode == "FLOATING") and bar or frame.healthBar
    healPredLayerOpts.isVertical = healPredVertical
    healPredLayerOpts.baseColor, healPredLayerOpts.baseBlend = color, blendMode
    if DF:BarTextureLayersWanted(bar, db, "healPrediction") then
        DF:ApplyBarTextureLayers(bar, "healPrediction", db, healPredLayerOpts)
    end
    DF:MaskBarToHealthBar(frame, bar, mode ~= "FLOATING")
    bar:ClearAllPoints()
    



    if mode == "FLOATING" then
        HideBreakout(frame.dfHealBreakout)
        bar:SetParent(frame)
        
        bar:SetFrameStrata(frame:GetFrameStrata())

        bar:SetFrameLevel(frame:GetFrameLevel() + (db.healPredictionFrameLevel or 10))
        

        local orientation = db.healPredictionOrientation or "HORIZONTAL"
        bar:SetOrientation(orientation)
        bar:SetReverseFill(db.healPredictionReverse or false)
        
        local w = db.healPredictionWidth or 50
        local h = db.healPredictionHeight or 6
        
        if db.pixelPerfect then
            w = DF:PixelPerfect(w)
            h = DF:PixelPerfect(h)
        end
        
        if orientation == "VERTICAL" then
            bar:SetWidth(h)
            bar:SetHeight(w)
        else
            bar:SetWidth(w)
            bar:SetHeight(h)
        end
        
        local anchor = db.healPredictionAnchor or "CENTER"
        local x = db.healPredictionX or 0
        local y = db.healPredictionY or 0
        bar:SetPoint(anchor, frame, anchor, x, y)
        
        bar:SetMinMaxValues(0, maxHealth)
        
        if bar.bg then
            bar.bg:Show()
            local bgC = db.healPredictionBackgroundColor or {r = 0, g = 0, b = 0, a = 0.5}
            bar.bg:SetColorTexture(bgC.r, bgC.g, bgC.b, bgC.a)
        end




        DF.SetBarValue(bar, incomingHeals, frame)
        bar:Show()


        if isSplit and othersHeals then
            local seg2 = GetOrCreateHealPredSegment2(frame)
            StyleHealPredSegment(seg2, tex, blendMode, othersColor, db, healPredLayerOpts)
            DF:MaskBarToHealthBar(frame, seg2, false)
            seg2:SetParent(frame)
            seg2:SetFrameStrata(bar:GetFrameStrata())
            seg2:SetFrameLevel(bar:GetFrameLevel() + 1)
            if seg2.bg then seg2.bg:Hide() end

            local segOrient
            if orientation == "VERTICAL" then
                segOrient = db.healPredictionReverse and "VERTICAL_INV" or "VERTICAL"
            else
                segOrient = db.healPredictionReverse and "HORIZONTAL_INV" or "HORIZONTAL"
            end


            AnchorHealPredSegment(seg2, bar:GetStatusBarTexture(), segOrient, w, w)
            seg2:SetMinMaxValues(0, maxHealth)
            DF.SetBarValue(seg2, othersHeals, frame)
            seg2:Show()
        elseif frame.dfHealPredictionBar2 then
            frame.dfHealPredictionBar2:Hide()
        end





    else

        bar:SetParent(frame)
        bar:SetFrameStrata(frame:GetFrameStrata())
        bar:SetFrameLevel(predictionLevel)
        
        if bar.bg then bar.bg:Hide() end
        

        local healthFillTexture = frame.healthBar:GetStatusBarTexture()
        if not healthFillTexture then
            bar:Hide()
            return
        end
        
        local healthOrient = db.healthOrientation or "HORIZONTAL"
        local inset = DF:GetHealthBarBorderOverlap(frame, db)
        






        local barWidth = frame.healthBar:GetWidth() - (inset * 2)
        local barHeight = frame.healthBar:GetHeight() - (inset * 2)



        if healthOrient == "HORIZONTAL" then
            bar:SetOrientation("HORIZONTAL")
            bar:SetReverseFill(false)
            bar:SetWidth(barWidth)

            bar:SetPoint("TOPLEFT", healthFillTexture, "TOPRIGHT", 0, 0)
            bar:SetPoint("BOTTOMLEFT", healthFillTexture, "BOTTOMRIGHT", 0, 0)
        elseif healthOrient == "HORIZONTAL_INV" then
            bar:SetOrientation("HORIZONTAL")
            bar:SetReverseFill(true)
            bar:SetWidth(barWidth)
            bar:SetPoint("TOPRIGHT", healthFillTexture, "TOPLEFT", 0, 0)
            bar:SetPoint("BOTTOMRIGHT", healthFillTexture, "BOTTOMLEFT", 0, 0)
        elseif healthOrient == "VERTICAL" then
            bar:SetOrientation("VERTICAL")
            bar:SetReverseFill(false)
            bar:SetHeight(barHeight)
            bar:SetPoint("BOTTOMLEFT", healthFillTexture, "TOPLEFT", 0, 0)
            bar:SetPoint("BOTTOMRIGHT", healthFillTexture, "TOPRIGHT", 0, 0)
        elseif healthOrient == "VERTICAL_INV" then
            bar:SetOrientation("VERTICAL")
            bar:SetReverseFill(true)
            bar:SetHeight(barHeight)
            bar:SetPoint("TOPLEFT", healthFillTexture, "BOTTOMLEFT", 0, 0)
            bar:SetPoint("TOPRIGHT", healthFillTexture, "BOTTOMRIGHT", 0, 0)
        end


        bar:SetMinMaxValues(0, maxHealth)
        DF.SetBarValue(bar, incomingHeals, frame)

        bar:Show()
        UpdateOverhealSpark(frame, db, color, overhealing, haveOverheal)


        if (db.healPredictionBreakout or 0) > 0 then
            local style = bar.dfBreakoutStyle
            if not style then
                style = {}
                bar.dfBreakoutStyle = style
            end
            style.level, style.tex, style.blendMode = predictionLevel, tex, blendMode
            style.color = isSplit and othersColor or color
            style.layerOpts, style.anchorTex = healPredLayerOpts, healthFillTexture
            style.w, style.h = barWidth, barHeight
            UpdateHealBreakout(frame, db, unit, showMode, testBreakout, maxHealth, style)
        else
            HideBreakout(frame.dfHealBreakout)
        end








        if isSplit and othersHeals then
            local seg2 = GetOrCreateHealPredSegment2(frame)
            StyleHealPredSegment(seg2, tex, blendMode, othersColor, db, healPredLayerOpts)
            DF:MaskBarToHealthBar(frame, seg2, true)
            seg2:SetParent(frame)
            seg2:SetFrameStrata(frame:GetFrameStrata())
            seg2:SetFrameLevel(predictionLevel)
            local prevTex = bar:GetStatusBarTexture()
            local barWidth = frame.healthBar:GetWidth() - (inset * 2)
            local barHeight = frame.healthBar:GetHeight() - (inset * 2)



            AnchorHealPredSegment(seg2, prevTex, healthOrient, barWidth, barHeight)
            seg2:SetMinMaxValues(0, maxHealth)
            DF.SetBarValue(seg2, othersHeals, frame)
            seg2:Show()
        elseif frame.dfHealPredictionBar2 then
            frame.dfHealPredictionBar2:Hide()
        end
    end










    local chainEnd = DF.ChainEndKey and DF.ChainEndKey(frame, db) or "fill"

    local hbo = frame.dfHealBreakout
    local breakoutOn = (hbo and hbo:IsShown()) and true or false
    if frame.dfHealPredChainEnd ~= chainEnd or frame.dfHealPredBreakoutOn ~= breakoutOn then
        frame.dfHealPredChainEnd = chainEnd
        frame.dfHealPredBreakoutOn = breakoutOn
        if DF.UpdateAbsorb then DF:UpdateAbsorb(frame, testIndex) end
    end
end






function DF:UpdateName(frame, testName)
    if not frame or not frame.unit then return end



    if DF:IsLegacyTextHidden(frame) then
        if frame.nameText then frame.nameText:Hide() end
        if frame.healthText then frame.healthText:Hide() end
        return
    elseif frame.nameText and not frame.nameText:IsShown() then
        frame.nameText:Show()
    end


    local db = DF:GetFrameDB(frame)
    local name = testName or DF:GetFrameName(frame.unit)


    if name then
        local maxLen = db.nameTextLength or 0
        local truncMode = db.nameTextTruncateMode or "ELLIPSIS"
        
        if maxLen > 0 and DF:UTF8Len(name) > maxLen then
            if truncMode == "CUT" then
                name = DF:UTF8Sub(name, 1, maxLen)
            else
                name = DF:UTF8Sub(name, 1, maxLen) .. "..."
            end
        end
    end
    
    frame.nameText:SetText(name)
    


    if DF.UpdateNameTextAppearance then
        DF:UpdateNameTextAppearance(frame)
    else

        local nameAlpha = 1
        if db.fadeDeadFrames and frame.dfDeadFadeApplied then
            nameAlpha = db.fadeDeadName or 1.0
        end
        if db.nameTextUseClassColor then
            local _, class = UnitClass(frame.unit)
            local classColor = class and DF:GetClassColor(class)
            if classColor then
                frame.nameText:SetTextColor(classColor.r, classColor.g, classColor.b, nameAlpha)
            else
                frame.nameText:SetTextColor(1, 1, 1, nameAlpha)
            end
        else
            local c = db.nameTextColor
            frame.nameText:SetTextColor(c.r, c.g, c.b, nameAlpha)
        end
    end
    

    if db.healthTextUseClassColor and frame.healthText then
        if DF.UpdateHealthTextAppearance then
            DF:UpdateHealthTextAppearance(frame)
        else
            local _, class = UnitClass(frame.unit)
            local classColor = class and DF:GetClassColor(class)
            if classColor then
                frame.healthText:SetTextColor(classColor.r, classColor.g, classColor.b, 1)
            end
        end
    end




end


















function DF:GetRoleIconRole(unit)
    if not unit then return nil end
    if IsInGroup() or IsInRaid() then
        return DF:GetUnitRole(unit)
    end



    local role = UnitGroupRolesAssigned(unit)
    if issecretvalue(role) then return nil end
    return role
end









function DF:UpdateRoleIcon(frame, source, roleOverride)
    if DF.RosterDebugCount then 
        DF:RosterDebugCount("UpdateRoleIcon")
        if source then
            DF:RosterDebugCount("UpdateRoleIcon:" .. source)
        end
    end
    if not frame or not frame.unit or not frame.roleIcon then return end



    if DF:MemTestDisabled("enableRoleLeaderIcons") then
        frame.roleIcon:Hide()
        return
    end


    local db = DF:GetFrameDB(frame)
    
    local role = roleOverride or DF:GetRoleIconRole(frame.unit)


    local inCombat = DF.playerInCombat or false

    if not role or role == "NONE" then
        frame.roleIcon:Hide()






        if frame.dfLastRoleShown ~= false or frame.dfLastRole ~= role then
            if DF:DebugActive("ROLE") then
                DF:Debug("ROLE", "%s: role=%s show=false (no role assigned)",
                    tostring(frame.unit), tostring(role))
            end
            frame.dfLastRoleShown = false
            frame.dfLastRole = role
        end
        return
    end
    

    local shouldShow = false
    if role == "TANK" then
        shouldShow = db.roleIconShowTank ~= false
    elseif role == "HEALER" then
        shouldShow = db.roleIconShowHealer ~= false
    elseif role == "DAMAGER" then
        shouldShow = db.roleIconShowDPS ~= false
    end




    if db.roleIconHideInCombat and inCombat then
        shouldShow = false
    end




    if frame.dfLastRoleShown ~= shouldShow or frame.dfLastRole ~= role then
        if DF:DebugActive("ROLE") then
            DF:Debug("ROLE", "%s: role=%s show=%s (hideInCombat=%s inCombat=%s)",
                tostring(frame.unit), tostring(role), tostring(shouldShow),
                tostring(db.roleIconHideInCombat), tostring(inCombat))
        end
        frame.dfLastRoleShown = shouldShow
        frame.dfLastRole = role
    end

    if not shouldShow then
        frame.roleIcon:Hide()
        return
    end
    
    DF:SetIconTextureOrAtlas(frame.roleIcon.texture, DF:GetRoleIconTexture(db, role))
    
    frame.roleIcon:Show()
    

    local scale = db.roleIconScale or 1.0
    local anchor = db.roleIconAnchor or "TOPLEFT"
    local x = db.roleIconX or 2
    local y = db.roleIconY or -2
    
    frame.roleIcon:SetScale(scale)
    frame.roleIcon:ClearAllPoints()
    frame.roleIcon:SetPoint(anchor, frame, anchor, x, y)

    DF:UpdateRoleIconAppearance(frame)


    frame.roleIcon:SetFrameLevel(frame:GetFrameLevel() + (db.roleIconFrameLevel or 30))
end

function DF:UpdateAllRoleIcons()
    if DF.RosterDebugCount then DF:RosterDebugCount("UpdateAllRoleIcons") end
    

    local inCombat = DF.playerInCombat or false
    
    if DF:DebugActive("ROLE") then
        DF:Debug("ROLE", "UpdateAllRoleIcons: inCombat=%s", tostring(inCombat))
    end
    
    local function updateFrame(frame)
        if frame and frame:IsShown() then
            DF:UpdateRoleIcon(frame, "UpdateAllRoleIcons")
            DF:UpdateLeaderIcon(frame)
        end
    end
    

    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(updateFrame)
    end
    

    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(updateFrame)
    end




    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(updateFrame)
    end
end

function DF:UpdateLeaderIcon(frame)
    if not frame or not frame.unit or not frame.leaderIcon then return end


    if DF:MemTestDisabled("enableRoleLeaderIcons") then
        frame.leaderIcon:Hide()
        return
    end


    local db = DF:GetFrameDB(frame)
    

    if not db.leaderIconEnabled then
        frame.leaderIcon:Hide()
        return
    end
    






    if db.leaderIconHideInCombat and DF.playerInCombat then
        frame.leaderIcon:Hide()
        return
    end
    
    local unit = frame.unit
    local isLeader = UnitIsGroupLeader(unit)
    local isAssist = UnitIsGroupAssistant(unit) and not isLeader
    
    if isLeader then
        DF:SetUpgradedStatusIcon(frame.leaderIcon.texture, "Interface\\GroupFrame\\UI-Group-LeaderIcon")
        frame.leaderIcon:Show()
    elseif isAssist then
        DF:SetUpgradedStatusIcon(frame.leaderIcon.texture, "Interface\\GroupFrame\\UI-Group-AssistantIcon")
        frame.leaderIcon:Show()
    else
        frame.leaderIcon:Hide()
        return
    end
    

    local scale = db.leaderIconScale or 1.0
    local anchor = db.leaderIconAnchor or "TOPLEFT"
    local x = db.leaderIconX or -2
    local y = db.leaderIconY or 2
    
    frame.leaderIcon:SetScale(scale)
    frame.leaderIcon:ClearAllPoints()
    frame.leaderIcon:SetPoint(anchor, frame, anchor, x, y)



    DF:UpdateLeaderIconAppearance(frame)


    frame.leaderIcon:SetFrameLevel(frame:GetFrameLevel() + (db.leaderIconFrameLevel or 30))
end

function DF:UpdateRaidTargetIcon(frame)
    if not frame or not frame.unit or not frame.raidTargetIcon then return end
    

    local db = DF:GetFrameDB(frame)
    

    if not db.raidTargetIconEnabled then
        frame.raidTargetIcon:Hide()
        return
    end
    

    if db.raidTargetIconHideInCombat and DF.playerInCombat then
        frame.raidTargetIcon:Hide()
        return
    end
    

    local index = nil
    local isSecret = false
    pcall(function()
        index = GetRaidTargetIndex(frame.unit)
    end)
    

    if issecretvalue and issecretvalue(index) then
        isSecret = true
    end
    
    if isSecret then

        frame.raidTargetIcon.texture:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
        if frame.raidTargetIcon.texture.SetSpriteSheetCell then
            pcall(function()
                frame.raidTargetIcon.texture:SetSpriteSheetCell(index, 4, 4, 64, 64)
            end)
        end
        frame.raidTargetIcon:Show()
    elseif index then

        frame.raidTargetIcon.texture:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
        SetRaidTargetIconTexture(frame.raidTargetIcon.texture, index)
        frame.raidTargetIcon:Show()
    else
        frame.raidTargetIcon:Hide()
        return
    end
    

    local scale = db.raidTargetIconScale or 1.5
    local anchor = db.raidTargetIconAnchor or "TOP"
    local x = db.raidTargetIconX or 0
    local y = db.raidTargetIconY or 2
    
    frame.raidTargetIcon:SetScale(scale)
    frame.raidTargetIcon:ClearAllPoints()
    frame.raidTargetIcon:SetPoint(anchor, frame, anchor, x, y)




    DF:UpdateRaidTargetIconAppearance(frame)


    frame.raidTargetIcon:SetFrameLevel(frame:GetFrameLevel() + (db.raidTargetIconFrameLevel or 30))
end

function DF:UpdateReadyCheckIcon(frame)
    if not frame or not frame.unit or not frame.readyCheckIcon then return end
    

    local db = DF:GetFrameDB(frame)
    

    if not db.readyCheckIconEnabled then
        frame.readyCheckIcon:Hide()
        return
    end
    

    if db.readyCheckIconHideInCombat and DF.playerInCombat then
        frame.readyCheckIcon:Hide()
        return
    end
    
    local readyCheckStatus = GetReadyCheckStatus(frame.unit)
    
    if readyCheckStatus == "ready" then
        DF:SetUpgradedStatusIcon(frame.readyCheckIcon.texture, "Interface\\RaidFrame\\ReadyCheck-Ready")
        frame.readyCheckIcon:Show()
    elseif readyCheckStatus == "notready" then
        DF:SetUpgradedStatusIcon(frame.readyCheckIcon.texture, "Interface\\RaidFrame\\ReadyCheck-NotReady")
        frame.readyCheckIcon:Show()
    elseif readyCheckStatus == "waiting" then

        local isAFK = nil
        pcall(function()
            isAFK = UnitIsAFK(frame.unit)
        end)
        

        local afkAccessible = isAFK ~= nil and not (issecretvalue and issecretvalue(isAFK))
        
        if afkAccessible and isAFK then

            DF:SetUpgradedStatusIcon(frame.readyCheckIcon.texture, "Interface\\RaidFrame\\ReadyCheck-NotReady")
        else
            DF:SetUpgradedStatusIcon(frame.readyCheckIcon.texture, "Interface\\RaidFrame\\ReadyCheck-Waiting")
        end
        frame.readyCheckIcon:Show()
    else
        frame.readyCheckIcon:Hide()
        return
    end
    

    local scale = db.readyCheckIconScale or 1.0
    local anchor = db.readyCheckIconAnchor or "CENTER"
    local x = db.readyCheckIconX or 0
    local y = db.readyCheckIconY or 0
    
    frame.readyCheckIcon:SetScale(scale)
    frame.readyCheckIcon:ClearAllPoints()
    frame.readyCheckIcon:SetPoint(anchor, frame, anchor, x, y)

    DF:UpdateReadyCheckIconAppearance(frame)


    frame.readyCheckIcon:SetFrameLevel(frame:GetFrameLevel() + (db.readyCheckIconFrameLevel or 30))
end


function DF:ScheduleReadyCheckHide(frame)
    if not frame or not frame.readyCheckIcon then return end
    

    local db = DF:GetFrameDB(frame)
    local delay = db.readyCheckIconPersist or 6
    

    if frame.readyCheckHideTimer then
        frame.readyCheckHideTimer:Cancel()
        frame.readyCheckHideTimer = nil
    end
    

    frame.readyCheckHideTimer = C_Timer.NewTimer(delay, function()
        if frame.readyCheckIcon then
            frame.readyCheckIcon:Hide()
        end
        frame.readyCheckHideTimer = nil
    end)
end

function DF:UpdateCenterStatusIcon(frame)
    if not frame or not frame.unit then return end
    

    local db = DF:GetFrameDB(frame)
    

    if DF.UpdateSummonIcon then DF:UpdateSummonIcon(frame) end
    if DF.UpdateResurrectionIcon then DF:UpdateResurrectionIcon(frame) end
    if DF.UpdatePhasedIcon then DF:UpdatePhasedIcon(frame) end
    if DF.UpdateAFKIcon then DF:UpdateAFKIcon(frame) end
    if DF.UpdateVehicleIcon then DF:UpdateVehicleIcon(frame) end
    if DF.UpdateRaidRoleIcon then DF:UpdateRaidRoleIcon(frame) end
end





function DF:UpdateRestedIndicator()

    local playerFrame = DF:GetPlayerFrame()
    if not playerFrame then return end
    if not playerFrame.restedIndicator then return end
    
    local db = DF:GetDB()
    if not db then return end
    

    local inGroup = IsInGroup() or IsInRaid()
    local soloModeEnabled = db.soloMode == true
    local restedEnabled = db.restedIndicator ~= false
    local showIndicator = restedEnabled and soloModeEnabled and not inGroup
    

    local showIcon = db.restedIndicatorIcon ~= false
    local showGlow = db.restedIndicatorGlow ~= false
    
    if not showIndicator then
        playerFrame.restedIndicator:Hide()
        if playerFrame.restedGlow then
            playerFrame.restedGlow:Hide()
        end
        return
    end
    

    if IsResting() and playerFrame:IsShown() then

        if showIcon then
            playerFrame.restedIndicator:Show()
        else
            playerFrame.restedIndicator:Hide()
        end
        

        if playerFrame.restedGlow then
            if showGlow then
                playerFrame.restedGlow:Show()
            else
                playerFrame.restedGlow:Hide()
            end
        end
    else
        playerFrame.restedIndicator:Hide()
        if playerFrame.restedGlow then
            playerFrame.restedGlow:Hide()
        end
    end
end


function DF:DebugRestedIndicator()
    local o = DF:Out("Rested Indicator")
    local playerFrame = DF:GetPlayerFrame()
    o:Section("Widgets")

    o:Field("playerFrame", playerFrame and "exists" or "missing", playerFrame and "good" or "bad")
    if playerFrame then
        o:Field("playerFrame shown", playerFrame:IsShown() and "yes" or "no",
            playerFrame:IsShown() and "good" or "neutral")
        o:Field("restedIndicator", playerFrame.restedIndicator and "exists" or "missing",
            playerFrame.restedIndicator and "good" or "neutral")
        if playerFrame.restedIndicator then
            o:Field("restedIndicator shown", playerFrame.restedIndicator:IsShown() and "yes" or "no",
                playerFrame.restedIndicator:IsShown() and "good" or "neutral")
        end
        o:Field("restedGlow", playerFrame.restedGlow and "exists" or "missing",
            playerFrame.restedGlow and "good" or "neutral")
        if playerFrame.restedGlow then
            o:Field("restedGlow shown", playerFrame.restedGlow:IsShown() and "yes" or "no",
                playerFrame.restedGlow:IsShown() and "good" or "neutral")
        end
    end
    local db = DF:GetDB()
    if db then
        o:Section("Settings")

        local function opt(label, v)
            o:Field(label, v and "on" or "off", v and "good" or "neutral")
        end
        opt("soloMode", db.soloMode)
        opt("restedIndicator", db.restedIndicator)
        opt("restedIndicatorIcon", db.restedIndicatorIcon)
        opt("restedIndicatorGlow", db.restedIndicatorGlow)
    end
    o:Section("Game state")
    o:Field("IsResting()", IsResting() and "yes" or "no", IsResting() and "good" or "neutral")
    o:Field("IsInGroup()", IsInGroup() and "yes" or "no", IsInGroup() and "good" or "neutral")
    o:Field("IsInRaid()", IsInRaid() and "yes" or "no", IsInRaid() and "good" or "neutral")
end




DF.RaidBuffs = {
    {{1459, 432778}, "missingBuffCheckIntellect", "Arcane Intellect", "MAGE"},
    {21562, "missingBuffCheckStamina", "Power Word: Fortitude", "PRIEST"},
    {6673, "missingBuffCheckAttackPower", "Battle Shout", "WARRIOR"},
    {{1126, 432661}, "missingBuffCheckVersatility", "Mark of the Wild", "DRUID"},
    {462854, "missingBuffCheckSkyfury", "Skyfury", "SHAMAN"},

    {{381732, 381741, 381746, 381748, 381749, 381750, 381751, 381752, 381753, 381754, 381756, 381757, 381758}, "missingBuffCheckBronze", "Blessing of the Bronze", "EVOKER"},
}


DF.ClassToRaidBuff = {
    ["MAGE"] = "missingBuffCheckIntellect",
    ["PRIEST"] = "missingBuffCheckStamina",
    ["WARRIOR"] = "missingBuffCheckAttackPower",
    ["DRUID"] = "missingBuffCheckVersatility",
    ["SHAMAN"] = "missingBuffCheckSkyfury",
    ["EVOKER"] = "missingBuffCheckBronze",
}



DF.NonSecretRaidBuffIDs = {}
do
    local WHITELISTED = {
        [1126]=true, [432661]=true, [1459]=true, [432778]=true,
        [21562]=true, [6673]=true, [462854]=true,
        [381732]=true, [381741]=true, [381746]=true, [381748]=true, [381749]=true,
        [381750]=true, [381751]=true, [381752]=true, [381753]=true, [381754]=true,
        [381756]=true, [381757]=true, [381758]=true,
    }
    for _, buffInfo in ipairs(DF.RaidBuffs) do
        local ids = type(buffInfo[1]) == "table" and buffInfo[1] or {buffInfo[1]}
        for _, id in ipairs(ids) do
            if WHITELISTED[id] then DF.NonSecretRaidBuffIDs[id] = true end
        end
    end
end



