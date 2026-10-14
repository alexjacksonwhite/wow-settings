-- Cull: Delve NPC Chat & Bubble Suppression
-- Suppresses chat text and hides chat bubbles from delve companions and nemesis NPCs
--
-- Chat text suppression uses ChatFrame_AddMessageEventFilter, which works for
-- normal NPC dialogue. During boss encounters, Blizzard marks NPC messages with
-- ForceTaint_Strong, bypassing chat filters entirely. In that case, only bubble
-- suppression works (via the raw event handler fallback below).

local companionNames = {
  ["Brann Bronzebeard"] = true,
  ["Magni"] = true,
  ["Valeera Sanguinar"] = true,
}

local nemesisNames = {
  ["Nexus-Princess Ky'veza"] = true,
  ["Nullaeus"] = true,
}

local hiddenBubbles = {}

local function HideBubbleForMsg(msg)
  C_Timer.After(0.025, function()
    for _, bubble in ipairs(C_ChatBubbles.GetAllChatBubbles()) do
      ---@type table?
      local child = bubble:GetChildren()
      if child and child.String and child.String:GetText() == msg then
        child:SetAlpha(0)
        if not hiddenBubbles[child] then
          hiddenBubbles[child] = true
          child:HookScript("OnShow", function(self)
            self:SetAlpha(1)
          end)
        end
        break
      end
    end
  end)
end

local function IsInDelve()
  return C_PartyInfo.IsDelveInProgress()
end

-- Primary: ChatFrame_AddMessageEventFilter suppresses chat text + hides bubbles.
-- Works for normal NPC dialogue; bypassed by ForceTaint_Strong during boss encounters.
local function BlockChatBubble(_, event, msg, npc)
  if not IsInDelve() then return end
  if companionNames[npc] or nemesisNames[npc] then
    HideBubbleForMsg(msg)
    return true
  end
end

local filterEvents = {
  "CHAT_MSG_MONSTER_SAY",
  "CHAT_MSG_MONSTER_YELL",
  "CHAT_MSG_MONSTER_EMOTE",
  "CHAT_MSG_MONSTER_WHISPER",
  "CHAT_MSG_RAID_BOSS_EMOTE",
  "CHAT_MSG_RAID_BOSS_WHISPER",
}

for _, event in ipairs(filterEvents) do
  ChatFrame_AddMessageEventFilter(event, BlockChatBubble)
end

-- Fallback: raw event handler catches ForceTaint_Strong messages that bypass
-- chat filters during boss encounters. Can only hide bubbles, not chat text.
-- When args are tainted (secret), we can't check NPC name, so hide all bubbles
-- in delves — the only NPCs speaking during boss fights are companions/nemesis.
local function HideAllBubbles()
  C_Timer.After(0.025, function()
    for _, bubble in ipairs(C_ChatBubbles.GetAllChatBubbles()) do
      local child = bubble:GetChildren()
      if child then
        child:SetAlpha(0)
        if not hiddenBubbles[child] then
          hiddenBubbles[child] = true
          child:HookScript("OnShow", function(self)
            self:SetAlpha(1)
          end)
        end
      end
    end
  end)
end

local fallback = CreateFrame("Frame")
for _, event in ipairs(filterEvents) do
  fallback:RegisterEvent(event)
end
fallback:SetScript("OnEvent", function(_, event, msg, npc)
  if not IsInDelve() then return end
  if issecretvalue(npc) then
    HideAllBubbles()
  elseif companionNames[npc] or nemesisNames[npc] then
    HideBubbleForMsg(msg)
  end
end)

table.insert(CullFeatures, { module = "Delves", label = "Chat & Bubble Suppression", description = "Suppresses companion and nemesis chat text and bubbles in delves" })
-- GENERATED, edit src/modules/delves.lua
