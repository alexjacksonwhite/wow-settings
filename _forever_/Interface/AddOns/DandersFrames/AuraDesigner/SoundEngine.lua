local addonName, DF = ...











local pairs = pairs
local GetCVar, SetCVar = GetCVar, SetCVar
local PlaySoundFile = PlaySoundFile
local StopSound = StopSound
local tonumber = tonumber

DF.AuraDesigner = DF.AuraDesigner or {}

local SoundEngine = {}
DF.AuraDesigner.SoundEngine = SoundEngine





local STATE_IDLE    = 0
local STATE_PLAYING = 2


local soundStates = {}
















local SOUND_CHANNEL_CVARS = {
    Master   = "Sound_MasterVolume",
    SFX      = "Sound_SFXVolume",
    Music    = "Sound_MusicVolume",
    Ambience = "Sound_AmbienceVolume",
    Dialog   = "Sound_DialogVolume",
}

local function GetSoundChannel()
    local mode = DF.GetCurrentMode and DF:GetCurrentMode() or "party"
    local adCfg = (DF.GetModeAuraDesigner and DF:GetModeAuraDesigner(mode))
        or (DF.GetDB and DF:GetDB(mode) and DF:GetDB(mode).auraDesigner)
    local channel = adCfg and adCfg.soundChannel
    if not channel or not SOUND_CHANNEL_CVARS[channel] then
        channel = "Master"
    end
    return channel, SOUND_CHANNEL_CVARS[channel]
end

function SoundEngine:PlayWithVolume(soundFile, volume)
    if not soundFile or volume <= 0 then return nil, nil end

    local channel, volCVar = GetSoundChannel()
    local originalVol = tonumber(GetCVar(volCVar)) or 1.0
    local targetVol = originalVol * volume
    if targetVol > 1.0 then targetVol = 1.0 end

    SetCVar(volCVar, targetVol)
    local willPlay, handle = PlaySoundFile(soundFile, channel)
    SetCVar(volCVar, originalVol)

    if not willPlay then
        if DF:DebugActive("AD") then
            DF:DebugWarn("AD", "SoundEngine: PlaySoundFile failed for: %s", tostring(soundFile))
        end
        return nil, nil
    end

    return willPlay, handle
end





local function StopTicker(state)
    if state.ticker then
        state.ticker:Cancel()
        state.ticker = nil
    end
end

local function StopLastSound(state)
    if state.lastHandle then
        StopSound(state.lastHandle)
        state.lastHandle = nil
    end
end

function SoundEngine:TransitionTo(auraName, newState)
    local s = soundStates[auraName]
    if not s then
        s = { state = STATE_IDLE }
        soundStates[auraName] = s
    end


    if s.state == STATE_PLAYING then
        StopTicker(s)
        StopLastSound(s)
    end

    s.state = newState
    if newState == STATE_IDLE then
        s.delayStart = nil
    end
end






function SoundEngine:StopAll()
    for auraName, s in pairs(soundStates) do
        if s.state ~= STATE_IDLE then
            self:TransitionTo(auraName, STATE_IDLE)
        end
    end
end

function SoundEngine:StopAura(auraName)
    if soundStates[auraName] and soundStates[auraName].state ~= STATE_IDLE then
        self:TransitionTo(auraName, STATE_IDLE)
    end
    local expireKey = auraName .. "|expire"
    if soundStates[expireKey] and soundStates[expireKey].state ~= STATE_IDLE then
        self:TransitionTo(expireKey, STATE_IDLE)
    end
end

