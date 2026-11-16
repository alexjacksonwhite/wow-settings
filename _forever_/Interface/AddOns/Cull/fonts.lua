-- Cull/fonts.lua
-- Replaces Blizzard font objects with PT Sans Narrow for general UI
-- and Space Mono for chat. Covers player/target/focus/tot frames,
-- action bars, map, buffs/debuffs, tooltips, chat bubbles, and floating combat text.
--
-- Both fonts are licensed under the SIL Open Font License (OFL) and
-- bundled directly in Cull/fonts/.

local DEBUG = false

local function dbg(msg)
  if DEBUG then CullPrint("Fonts: " .. msg) end
end

local FONTS = {
  roboto    = { ui = CullAddonPath .. "fonts\\Roboto-Medium.ttf",  chat = CullAddonPath .. "fonts\\SpaceMono-Regular.ttf" },
  ptsans    = { ui = CullAddonPath .. "fonts\\PTSansNarrow.ttf",   chat = CullAddonPath .. "fonts\\SpaceMono-Regular.ttf" },
  --hp        = { ui = CullAddonPath .. "fonts\\HARRYP__.TTF",       chat = CullAddonPath .. "fonts\\HARRYP__.TTF" },
}

local ACTIVE = FONTS.roboto

dbg("file loaded, CullAddonPath=" .. tostring(CullAddonPath))

-- Verify a font file loads correctly by checking the path round-trips
local function FontExists(path, uniqueName)
  local f = CreateFont(uniqueName)
  f:SetFont(path, 12, "")
  local loaded = f:GetFont()
  return loaded == path
end

local uiFont   = FontExists(ACTIVE.ui,   "__CullFontTestUI")   and ACTIVE.ui   or nil
local chatFont = FontExists(ACTIVE.chat, "__CullFontTestChat") and ACTIVE.chat or nil

dbg("uiFont=" .. tostring(uiFont) .. " chatFont=" .. tostring(chatFont))

local function ApplyFont(obj, path, size, flags)
  if not path then return end
  if not obj then return end
  local _, currentSize, currentFlags = obj:GetFont()
  obj:SetFont(path, size or currentSize or 12, flags or currentFlags or "")
end

-- Create event frame early so ApplyFonts can reference it
local ev = CreateFrame("Frame")

local function ApplyFonts()
  if not uiFont and not chatFont then
    dbg("no fonts available, skipping")
    return
  end

  -- Reset ticker flag so it re-hooks with current font on reload
  _G.__CULL_FCTTicker = nil

  -- General UI (player/target/focus/tot frames, buffs, debuffs, tooltips)
  local general = {
    "GameFontNormal", "GameFontNormalSmall", "GameFontNormalLarge",
    "GameFontNormalHuge", "GameFontHighlight", "GameFontHighlightSmall",
    "GameFontHighlightLarge", "GameFontDisable", "GameFontDisableSmall",
    "GameFontGreen", "GameFontGreenSmall", "GameFontRed", "GameFontRedSmall",
    "GameFontWhite", "GameFontWhiteSmall", "GameFontDarkGraySmall",
    "SystemFont_Shadow_Med1", "SystemFont_Shadow_Med2", "SystemFont_Shadow_Large",
    "SystemFont_Shadow_Small", "SystemFont_Tiny",
  }
  for _, name in ipairs(general) do
    ApplyFont(_G[name], uiFont)
  end

  -- Tooltip
  ApplyFont(_G["GameTooltipText"],        uiFont)
  ApplyFont(_G["GameTooltipHeader"],      uiFont)
  ApplyFont(_G["GameTooltipTextSmall"],   uiFont)

  -- Action bars (stack counts); NumberFontNormalSmall is left alone, the hotkey range dot is U+25CF, which Roboto lacks
  ApplyFont(_G["GameNormalNumberFont"],   uiFont)
  ApplyFont(_G["NumberFontNormal"],       uiFont)
  ApplyFont(_G["NumberFontNormalRight"],  uiFont)
  ApplyFont(_G["NumberFontNormalYellow"], uiFont)

  -- Map (zone/subzone text) -- may silently no-op if protected
  ApplyFont(_G["ZoneTextFont"],           uiFont, 32)
  ApplyFont(_G["SubZoneTextFont"],        uiFont, 24)
  ApplyFont(_G["PVPInfoTextFont"],        uiFont)
  ApplyFont(_G["CombatLogFont"],          uiFont)

  -- Chat bubbles (all bubble FontStrings inherit ChatBubbleFont)
  ApplyFont(_G["ChatBubbleFont"],         uiFont)

  -- Floating combat text
  ApplyFont(_G["CombatTextFont"],         uiFont, 24)

  -- Chat (monospace) -- ChatFrame re-applies font on UPDATE_CHAT_WINDOWS, so hook it
  ApplyFont(_G["ChatFontNormal"], chatFont)
  local function ApplyChatFonts()
    for i = 1, NUM_CHAT_WINDOWS do
      local frame = _G["ChatFrame" .. i]
      if frame and frame.SetFont then
        local _, size, flags = frame:GetFont()
        frame:SetFont(chatFont, size or 12, flags or "")
      end
    end
  end
  ApplyChatFonts()
  if not _G.__CULL_ChatFontHooked then
    hooksecurefunc("FCF_SetChatWindowFontSize", function() ApplyChatFonts() end)
    _G.__CULL_ChatFontHooked = true
  end

  -- Floating combat text -- override engine globals and all known font objects
  _G.DAMAGE_TEXT_FONT = uiFont
  _G.COMBAT_TEXT_FONT = uiFont
  local fctObjects = {
    -- Root world-font families that CombatTextFont inherits from
    "SystemFont_World", "SystemFont_World_ThickOutline",
    -- Direct FCT font objects
    "CombatTextFont", "CombatTextFontOutline", "CombatTextFontNormal", "CombatTextFontSmall",
    "DamageFont", "DamageFontOutline", "DamageTextFont", "DamageTextFontOutline",
    "DamageNumberFont", "CombatDamageFont", "WorldFont",
    "CombatHealingAbsorbGlowFont",
    -- Mission-related combat text (appears to be the actual damage text font!)
    "MissionCombatTextFontOutline",
  }
  for _, name in ipairs(fctObjects) do
    local obj = _G[name]
    if obj and obj.SetFont then
      local ok, err = pcall(obj.SetFont, obj, uiFont, 25, "")
      if DEBUG then
        local current = obj.GetFont and obj:GetFont() or "?"
        dbg("FCT " .. name .. " ok=" .. tostring(ok) .. " path=" .. tostring(current))
      end
    else
      dbg("FCT " .. name .. " = nil or no SetFont")
    end
  end

  -- Walk all live FontStrings under FCT frame roots
  local function ApplyCombatTextFontStrings(rootName)
    local root = _G[rootName]
    if not root then
      dbg("FCT walk " .. rootName .. " = nil")
      return
    end
    dbg("FCT walk " .. rootName .. " found, scanning...")
    local seen = {}
    local function visit(f, depth)
      if not f or depth > 5 or seen[f] then return end
      seen[f] = true
      if f.GetRegions then
        for _, r in ipairs({ f:GetRegions() }) do
          if r and r.GetObjectType then
            local ok, typ = pcall(r.GetObjectType, r)
            if ok and typ == "FontString" and r.GetFont and r.SetFont then
              local ok2, path, size, flags = pcall(r.GetFont, r)
              if ok2 then
                if path ~= uiFont then
                  dbg("FCT walk fix FontString: " .. tostring(path) .. " -> " .. uiFont)
                end
                pcall(r.SetFont, r, uiFont, size or 25, flags or "")
              end
            end
          end
        end
      end
      if f.GetChildren then
        for _, child in ipairs({ f:GetChildren() }) do visit(child, depth + 1) end
      end
    end
    visit(root, 0)
  end
  for _, frameName in ipairs({ "CombatText", "CombatTextFrame", "FloatingCombatTextFrame" }) do
    ApplyCombatTextFontStrings(frameName)
  end

  -- Scan live FontStrings on FCT frames every 0.1s and force font directly.
  -- Font objects alone don't propagate in Midnight; must hit each live FontString.
  if not _G.__CULL_FCTTickerFrame then
    local tickerCount = 0
    local function FixFCTFonts()
      tickerCount = tickerCount + 1
      if tickerCount % 50 == 0 then
        dbg("FCT ticker pulse (every 5s)")
      end
      for _, frameName in ipairs({ "CombatText", "CombatTextFrame", "FloatingCombatTextFrame" }) do
        local f = _G[frameName]
        if f then
          dbg("FCT ticker scanning: " .. frameName)
          local seen = {}
          local function visit(frame, depth)
            if not frame or depth > 5 or seen[frame] then return end
            seen[frame] = true
            if frame.GetRegions then
              for _, r in ipairs({ frame:GetRegions() }) do
                if r and r.GetObjectType then
                  local ok, typ = pcall(r.GetObjectType, r)
                  if ok and typ == "FontString" and r.GetFont and r.SetFont then
                    local ok2, path = pcall(r.GetFont, r)
                    if ok2 and path and path ~= uiFont then
                      dbg("FCT ticker fix: " .. tostring(path) .. " -> " .. uiFont)
                      pcall(r.SetFont, r, uiFont, 25, "")
                    end
                  end
                end
              end
            end
            if frame.GetChildren then
              for _, child in ipairs({ frame:GetChildren() }) do visit(child, depth + 1) end
            end
          end
          visit(f, 0)
        end
      end
    end

    -- Hook ticker to the event frame which always exists
    local elapsed = 0
    ev:HookScript("OnUpdate", function(_, dt)
      elapsed = elapsed + dt
      if elapsed < 0.1 then return end
      elapsed = 0
      FixFCTFonts()
    end)
    _G.__CULL_FCTTickerFrame = true
    dbg("FCT OnUpdate ticker registered on event frame")
  end

  -- Hook MissionCombatTextFontOutline to catch resets
  if _G.MissionCombatTextFontOutline and _G.MissionCombatTextFontOutline.SetFont then
    hooksecurefunc(_G.MissionCombatTextFontOutline, "SetFont", function(self, path, size, flags)
      if DEBUG and path and not path:find("Roboto") then
        dbg("ALERT: MissionCombatTextFontOutline.SetFont called with non-Roboto: " .. tostring(path))
        CullFontDebug = CullFontDebug or {}
        CullFontDebug.alerts = CullFontDebug.alerts or {}
        table.insert(CullFontDebug.alerts, "SetFont non-Roboto: " .. tostring(path))
      end
    end)
    dbg("Hooked MissionCombatTextFontOutline.SetFont")
  end

  dbg("applied")

  if DEBUG then
    CullFontDebug = CullFontDebug or {}
    CullFontDebug.timestamp = date("%H:%M:%S")
    CullFontDebug.uiFont = uiFont
    CullFontDebug.chatFont = chatFont
    CullFontDebug.DAMAGE_TEXT_FONT = _G.DAMAGE_TEXT_FONT
    CullFontDebug.COMBAT_TEXT_FONT = _G.COMBAT_TEXT_FONT
    if _G.MissionCombatTextFontOutline then
      local ok, path = pcall(_G.MissionCombatTextFontOutline.GetFont, _G.MissionCombatTextFontOutline)
      if ok then CullFontDebug.MissionCombatTextFontOutlineFont = path end
    end
  end
end

-- Apply fonts with optional timer-based re-apply (FCT resets after login)
local function ApplyFontsWithRetry()
  dbg("ApplyFonts firing")
  ApplyFonts()
  -- FCT can re-initialize after PLAYER_LOGIN; re-apply after short delays
  if C_Timer and C_Timer.After then
    C_Timer.After(0.5, function() dbg("retry 0.5s") ApplyFonts() end)
    C_Timer.After(2.0, function() dbg("retry 2.0s") ApplyFonts() end)
  end
end

ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function(_, event, addonName)
  if event == "ADDON_LOADED" then
    if addonName == "Cull" then
      -- Apply as early as possible so FCT picks up our font on first init
      dbg("Cull loaded, early apply")
      ApplyFonts()
    elseif addonName == "Blizzard_CombatText" then
      dbg("Blizzard_CombatText loaded, re-applying FCT fonts")
      ApplyFontsWithRetry()
    end
  elseif event == "PLAYER_ENTERING_WORLD" then
    ApplyFontsWithRetry()
    ev:UnregisterEvent("PLAYER_ENTERING_WORLD")
  end
end)

-- Feature registry
table.insert(CullFeatures, {
  module = "Fonts",
  label = "Font Replacement",
  description = "Replaces Blizzard font objects with Roboto Medium (UI) and Space Mono (chat)",
})
-- GENERATED, edit src/modules/fonts.lua
