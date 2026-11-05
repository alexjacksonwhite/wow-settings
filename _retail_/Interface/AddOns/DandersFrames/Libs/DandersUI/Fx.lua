local addonName, NS = ...
local UI = NS.__DandersUI
if not UI then return end
















local Fx = {}
UI.Fx = Fx












function Fx.FadeIn(target, dur, ox, oy)
    if not target then return end
    if target.fxOut and target.fxOut:IsPlaying() then target.fxOut:Stop() end
    if target.fxPopOut and target.fxPopOut:IsPlaying() then target.fxPopOut:Stop() end
    target:Show()
    target:SetAlpha(1)
    local slide = (ox and ox ~= 0) or (oy and oy ~= 0)
    local key = slide and "fxIn" or "fxInFade"

    local other = rawget(target, slide and "fxInFade" or "fxIn")
    if other and other:IsPlaying() then other:Stop() end
    local g = rawget(target, key)
    if not g then
        g = target:CreateAnimationGroup()
        if not g then return end
        g.alpha = g:CreateAnimation("Alpha")
        if slide then g.move = g:CreateAnimation("Translation") end
        target[key] = g
    end
    if g:IsPlaying() then g:Stop() end
    g.alpha:SetFromAlpha(1); g.alpha:SetToAlpha(0); g.alpha:SetDuration(dur or 0.12)
    local move = rawget(g, "move")
    if move then move:SetOffset(ox or 0, oy or 0); move:SetDuration(dur or 0.12) end
    g:Play(true)
end









function Fx.PopIn(target, dur, ox, oy, fromScale, origin)
    if not target then return end
    if target.fxOut and target.fxOut:IsPlaying() then target.fxOut:Stop() end
    if target.fxPopOut and target.fxPopOut:IsPlaying() then target.fxPopOut:Stop() end
    if target.fxIn and target.fxIn:IsPlaying() then target.fxIn:Stop() end
    local fade = rawget(target, "fxInFade")
    if fade and fade:IsPlaying() then fade:Stop() end
    target:Show()
    target:SetAlpha(1)
    local g = target.fxPop
    if not g then
        g = target:CreateAnimationGroup()
        if not g then return end
        g.alpha = g:CreateAnimation("Alpha")
        g.move  = g:CreateAnimation("Translation")
        g.scale = g:CreateAnimation("Scale")
        target.fxPop = g
    end
    if g:IsPlaying() then g:Stop() end
    dur = dur or 0.12
    g.alpha:SetFromAlpha(1); g.alpha:SetToAlpha(0); g.alpha:SetDuration(dur)
    g.alpha:SetSmoothing("IN")
    g.move:SetOffset(ox or 0, oy or 0); g.move:SetDuration(dur)
    g.move:SetSmoothing("IN")
    local s = fromScale or 0.92


    if g.scale.SetScaleFrom then g.scale:SetScaleFrom(1, 1); g.scale:SetScaleTo(s, s) end
    if g.scale.SetOrigin then g.scale:SetOrigin(origin or "CENTER", 0, 0) end
    g.scale:SetDuration(dur)
    g.scale:SetSmoothing("IN")
    g:Play(true)
end











function Fx.PopOut(target, dur, ox, oy, toScale, origin, onDone)
    if not target or not target:IsShown() then
        if onDone then onDone() end
        return
    end
    if target.fxIn and target.fxIn:IsPlaying() then target.fxIn:Stop() end
    local fade = rawget(target, "fxInFade")
    if fade and fade:IsPlaying() then fade:Stop() end
    if target.fxPop and target.fxPop:IsPlaying() then target.fxPop:Stop() end
    if target.fxOut and target.fxOut:IsPlaying() then target.fxOut:Stop() end
    local g = target.fxPopOut
    if not g then
        g = target:CreateAnimationGroup()
        if not g then if onDone then onDone() end return end
        g.alpha = g:CreateAnimation("Alpha")
        g.move  = g:CreateAnimation("Translation")
        g.scale = g:CreateAnimation("Scale")
        g.owner = target
        g:SetScript("OnFinished", function(s)
            s.owner:SetAlpha(1)
            local cb = s.onDone
            s.onDone = nil
            if cb then cb() end
        end)
        g:SetScript("OnStop", function(s)
            s.onDone = nil
            s.owner:SetAlpha(1)
        end)
        target.fxPopOut = g
    end
    if g:IsPlaying() then g:Stop() end
    dur = dur or 0.18
    g.onDone = onDone
    g.alpha:SetFromAlpha(1); g.alpha:SetToAlpha(0); g.alpha:SetDuration(dur)
    g.alpha:SetSmoothing("OUT")
    g.move:SetOffset(ox or 0, oy or 0); g.move:SetDuration(dur)
    g.move:SetSmoothing("OUT")
    local s = toScale or 0.92

    if g.scale.SetScaleFrom then g.scale:SetScaleFrom(1, 1); g.scale:SetScaleTo(s, s) end
    if g.scale.SetOrigin then g.scale:SetOrigin(origin or "CENTER", 0, 0) end
    g.scale:SetDuration(dur)
    g.scale:SetSmoothing("OUT")
    g:Play()
end





function Fx.FadeOut(target, dur, onDone)
    if not target or not target:IsShown() then
        if onDone then onDone() end
        return
    end
    if target.fxIn and target.fxIn:IsPlaying() then target.fxIn:Stop() end
    local fade = rawget(target, "fxInFade")
    if fade and fade:IsPlaying() then fade:Stop() end
    if target.fxPop and target.fxPop:IsPlaying() then target.fxPop:Stop() end
    if target.fxPopOut and target.fxPopOut:IsPlaying() then target.fxPopOut:Stop() end
    local g = target.fxOut
    if not g then
        g = target:CreateAnimationGroup()
        if not g then if onDone then onDone() end return end
        g.alpha = g:CreateAnimation("Alpha")
        g.owner = target
        g:SetScript("OnFinished", function(s)
            s.owner:SetAlpha(1)
            local cb = s.onDone
            s.onDone = nil
            if cb then cb() end
        end)
        g:SetScript("OnStop", function(s)
            s.onDone = nil
            s.owner:SetAlpha(1)
        end)
        target.fxOut = g
    end
    if g:IsPlaying() then g:Stop() end
    g.onDone = onDone
    g.alpha:SetFromAlpha(1); g.alpha:SetToAlpha(0); g.alpha:SetDuration(dur or 0.1)
    g:Play()
end






function Fx.FadeTo(target, alpha, dur)
    if not target then return end
    if target.fxIn and target.fxIn:IsPlaying() then target.fxIn:Stop() end
    local fade = rawget(target, "fxInFade")
    if fade and fade:IsPlaying() then fade:Stop() end
    if target.fxPop and target.fxPop:IsPlaying() then target.fxPop:Stop() end
    if target.fxOut and target.fxOut:IsPlaying() then target.fxOut:Stop() end
    if target.fxPopOut and target.fxPopOut:IsPlaying() then target.fxPopOut:Stop() end
    local from = target:GetAlpha() or 1
    target:SetAlpha(alpha)
    local g = target.fxTo
    if not g then
        g = target:CreateAnimationGroup()
        if not g then return end
        g.alpha = g:CreateAnimation("Alpha")
        target.fxTo = g
    end
    if g:IsPlaying() then g:Stop() end
    g.alpha:SetFromAlpha(from); g.alpha:SetToAlpha(alpha); g.alpha:SetDuration(dur or 0.1)
    g:Play()
end














function Fx.ScaleTo(target, scale, dur)
    if not target or not target.SetScale then return end
    local from = target:GetScale() or 1
    target:SetScale(scale)
    if from == scale then return end
    local g = target.fxScale
    if not g then
        g = target:CreateAnimationGroup()
        if not g then return end
        g.scale = g:CreateAnimation("Scale")
        target.fxScale = g
    end
    if g:IsPlaying() then g:Stop() end



    local ratio = from / scale
    if g.scale.SetScaleFrom then g.scale:SetScaleFrom(ratio, ratio); g.scale:SetScaleTo(1, 1) end
    if g.scale.SetOrigin then g.scale:SetOrigin("CENTER", 0, 0) end
    g.scale:SetDuration(dur or 0.08)
    g.scale:SetSmoothing("OUT")
    g:Play()
end
























function Fx.MoveTo(target, place, dur)
    if not target or not place then return end
    local fromX, fromY = target:GetLeft(), target:GetBottom()
    place(target)
    local g = target.fxMove
    if g and g:IsPlaying() then g:Stop() end
    if not (fromX and fromY) then return end
    local toX, toY = target:GetLeft(), target:GetBottom()
    if not (toX and toY) then return end
    local dx, dy = fromX - toX, fromY - toY
    if dx == 0 and dy == 0 then return end
    if not g then
        g = target:CreateAnimationGroup()
        if not g then return end
        g.move = g:CreateAnimation("Translation")
        target.fxMove = g
    end
    g.move:SetOffset(dx, dy)
    g.move:SetDuration(dur or 0.12)
    g.move:SetSmoothing("IN")
    g:Play(true)
end






function Fx.Cancel(target)
    if not target then return end
    if target.fxIn and target.fxIn:IsPlaying() then target.fxIn:Stop() end
    local fade = rawget(target, "fxInFade")
    if fade and fade:IsPlaying() then fade:Stop() end
    if target.fxPop and target.fxPop:IsPlaying() then target.fxPop:Stop() end
    if target.fxOut and target.fxOut:IsPlaying() then target.fxOut:Stop() end
    if target.fxPopOut and target.fxPopOut:IsPlaying() then target.fxPopOut:Stop() end
    if target.fxTo and target.fxTo:IsPlaying() then target.fxTo:Stop() end
    if target.fxScale and target.fxScale:IsPlaying() then target.fxScale:Stop() end
    if target.fxMove and target.fxMove:IsPlaying() then target.fxMove:Stop() end
    target:SetAlpha(1)
end
