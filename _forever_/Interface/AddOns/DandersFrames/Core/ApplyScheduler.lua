local addonName, DF = ...





























































local type = type

local CreateFrame = CreateFrame


local TARGET = {
    headers    = "ApplyHeaderSettings_Now",
    raidLayout = "UpdateRaidLayout_Now",
    frames     = "UpdateAllFrames_Now",
    visible    = "RefreshAllVisibleFrames_Now",
    all        = "UpdateAll_Now",
}


local ORDER = { "headers", "raidLayout", "frames", "visible", "all" }






local COMBAT_UNSAFE = {
    headers = true, raidLayout = true, frames = true, all = true,
}

local pending = {}
local batch = {}
local postDrain = {}

local DF_Apply = {}
DF.Apply = DF_Apply






local function InCombat()
    if InCombatLockdown then return InCombatLockdown() and true or false end
    return false
end

local function Debug(fmt, ...)
    if DF.Debug then DF:Debug("APPLY", fmt, ...) end
end

local function DebugError(fmt, ...)
    if DF.DebugError then DF:DebugError("APPLY", fmt, ...) end
end

local function HasPending()
    for i = 1, #ORDER do
        if pending[ORDER[i]] then return true end
    end
    return false
end

local drainFrame
local regenArmed = false

local function Disarm()
    if drainFrame then drainFrame:Hide() end
end

local function ArmRegen()
    if regenArmed or not drainFrame then return end
    regenArmed = true
    drainFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    Debug("held by combat, replaying at PLAYER_REGEN_ENABLED")
end









local function DrainNow()
    Disarm()

    local combat = InCombat()
    local heldByCombat = false
    local n = 0
    for i = 1, #ORDER do
        local kind = ORDER[i]
        if pending[kind] then
            if combat and COMBAT_UNSAFE[kind] then
                heldByCombat = true
            else
                pending[kind] = nil
                n = n + 1
                batch[n] = kind
            end
        end
    end
    for i = n + 1, #batch do batch[i] = nil end

    if heldByCombat then ArmRegen() end
    if n == 0 then return end

    Debug("drain: %d kind(s)", n)
    for i = 1, n do
        local kind = batch[i]
        local fn = DF[TARGET[kind]]
        if type(fn) == "function" then
            fn(DF)
        else


            DebugError("no %s on DF for kind '%s'", TARGET[kind], kind)
        end
    end






    for i = 1, #postDrain do
        local ok, err = pcall(postDrain[i])
        if not ok then DebugError("post-drain listener %d failed: %s", i, tostring(err)) end
    end
end

if CreateFrame then
    drainFrame = CreateFrame("Frame")
    drainFrame:Hide()


    drainFrame:SetScript("OnUpdate", function(self)
        self:Hide()
        DrainNow()
    end)
    drainFrame:SetScript("OnEvent", function(self, event)
        if event ~= "PLAYER_REGEN_ENABLED" then return end
        self:UnregisterEvent("PLAYER_REGEN_ENABLED")
        regenArmed = false
        DrainNow()
    end)
end







function DF_Apply:Request(kind)
    if not TARGET[kind] then
        DebugError("Request: unknown kind '%s'", tostring(kind))
        return
    end
    if not pending[kind] then
        pending[kind] = true
        Debug("request: %s", kind)
    end
    if drainFrame then drainFrame:Show() end
end




function DF_Apply:Flush()
    if not HasPending() then return end
    DrainNow()
end



function DF_Apply:IsPending(kind)
    return pending[kind] and true or false
end



function DF_Apply:Drain()
    DrainNow()
end














function DF_Apply:AddPostDrain(fn)
    if type(fn) ~= "function" then
        DebugError("AddPostDrain: expected a function, got %s", type(fn))
        return
    end
    postDrain[#postDrain + 1] = fn
end















function DF:UpdateAll()
    DF_Apply:Request("all")
end

function DF:UpdateAllFrames()
    DF_Apply:Request("frames")
end

function DF:RefreshAllVisibleFrames()
    DF_Apply:Request("visible")
end

function DF:ApplyHeaderSettings()
    DF_Apply:Request("headers")
end

function DF:UpdateRaidLayout()
    DF_Apply:Request("raidLayout")
end
