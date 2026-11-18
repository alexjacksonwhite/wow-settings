-- Cull: Dungeon cheatsheet
-- Shows the trash and boss gotchas for the dungeon you are standing in.
--
-- Keyed on the instance map ID from select(8, GetInstanceInfo()), which is what
-- Blizzard_Commentator.lua uses. It is difficulty-independent, so one key covers
-- normal, heroic, mythic, M+ and follower runs. The challenge mode ID would not:
-- C_ChallengeMode.GetActiveChallengeMapID() is nil outside a keystone.
--
-- Data is hardcoded so nothing is parsed or fetched at runtime. No dungeon ships with the
-- addon; personal dungeons are registered at the bottom of this file.

local FRAME_WIDTH = 420
local WHITE_R, WHITE_G, WHITE_B = unpack(CullColors.white)
local FRAME_HEIGHT = 540
local CONTENT_WIDTH = FRAME_WIDTH - 66
-- Fills only, never frame:SetAlpha, which would take the text and icons with it.
local BACKGROUND_OPACITY = 0.5
local BACKGROUND_KEYS = { "Bg", "InsetBg", "TitleBg", "TopTileStreaks" }
local TITLE_BAR_HEIGHT = 24
local TOGGLE_SIZE = 18
-- A padlock reads as "the panel is inert" far better than an eye does.
local CLICK_THROUGH_ICON = "lock"
local CLICK_THROUGH_SUFFIX = " " .. ColorCode(CullColors.highlight) .. "(click-through)|r"
local DIMMED_ALPHA = 0.45
-- Ties in frame level make hit testing undefined, so the title bar is pinned above the
-- frame (to keep dragging) and below the buttons (so they get their own clicks).
local TITLE_BAR_LEVEL = 1
local BUTTON_LEVEL = 5
local ROLE_ICON_SIZE = 14
local SPELL_ICON_SIZE = 18
-- A role list covering all three draws nothing, so at most two icons are ever drawn. The
-- gutter keeps its width regardless, which is what holds the text edge straight down the panel.
local ROLE_GUTTER = 2 * ROLE_ICON_SIZE + 4
local ICON_GAP = 2
local ROW_PADDING = 7
local SECTION_HEADER_HEIGHT = 20
local SECTION_SPACING = 8

-- Every icon this file draws is named in icons.lua, which owns the art, the
-- fallbacks and the sizes. Two families, one per column: headers are raid target markers,
-- row interiors are journal art. A header always renders its marker and its title, because
-- an anonymous header is indistinguishable from the section kinds either side of it.
local SECTION_ICONS = { trash = "trash", boss = "boss", note = "section-note" }

local WOWHEAD_SPELL_URL = "https://www.wowhead.com/spell=%d"
local WOWHEAD_NPC_URL = "https://www.wowhead.com/npc=%d"
local SOURCE_ROW_HEIGHT = 18
local SOURCE_ICON_SIZE = 16
local ABILITY_INDENT = 16
local LINK_COLOR = CullColors.sheetLink
local ABILITY_COLOR = CullColors.sheetAbility
local ENCOUNTER_COLOR = CullColors.gold
local HOVER_COLOR = CullColors.white

local HIGHLIGHT_COLOR = ColorCode(CullColors.highlight)
-- Verbs worth spotting mid-fight. Suffixes are matched too, so "interrupt" also
-- covers interrupts, interrupted and interrupting. Add a word and it takes effect.
local HIGHLIGHT_WORDS = {
  "interrupt", "kick", "soak", "dispel", "knockback", "knockup", "dodge", "stun",
  "active mitigation", "mitigation", "defensive", "cooldown", "externals",
}

CullCheatsheet = {
  dungeons = {},
  ALL = { "tank", "healer", "dps" },
}

function CullCheatsheet.Register(mapID, dungeon)
  CullCheatsheet.dungeons[mapID] = dungeon
end

-- Extension point for one-offs. Appends to an existing section by title, or
-- creates the section at the end when the title does not match.
function CullCheatsheet.AddEntry(mapID, sectionTitle, entry)
  local dungeon = CullCheatsheet.dungeons[mapID]
  if not dungeon then return end

  for _, section in ipairs(dungeon.sections) do
    if section.title == sectionTitle then
      table.insert(section.entries, entry)
      return
    end
  end

  table.insert(dungeon.sections, { title = sectionTitle, entries = { entry } })
end

-- ============
-- Text and roles
-- ============
local highlightPatterns = {}
for _, word in ipairs(HIGHLIGHT_WORDS) do
  -- Case-insensitive without string.lower, so the original casing survives. %f[%a]
  -- is the frontier that keeps "soak" from matching inside a longer word.
  local body = word:gsub("%a", function(c) return "[" .. c:upper() .. c:lower() .. "]" end)
  table.insert(highlightPatterns, "%f[%a]" .. body .. "%a*")
end

-- One left-to-right pass taking the earliest match, longest first at a tie, so a
-- phrase wins over its own words and nothing gets wrapped in a colour code twice.
local function Highlight(text)
  local out, pos = {}, 1

  while pos <= #text do
    local bestStart, bestStop
    for _, pattern in ipairs(highlightPatterns) do
      local start, stop = text:find(pattern, pos)
      if start and (not bestStart or start < bestStart or (start == bestStart and stop > bestStop)) then
        bestStart, bestStop = start, stop
      end
    end
    if not bestStart then break end

    table.insert(out, text:sub(pos, bestStart - 1))
    table.insert(out, HIGHLIGHT_COLOR .. text:sub(bestStart, bestStop) .. "|r")
    pos = bestStop + 1
  end

  table.insert(out, text:sub(pos))
  return table.concat(out)
end

-- One skull per boss in the encounter, so a council reads as a council at a glance.
local function BossIcons(count)
  return string.rep(CullIcons.Markup("boss") or "", count)
end

-- Journal-flag icons an entry opted into, as an inline prefix. `debuff` is the dispel
-- school ("magic", or "Magic" straight off aura data); `flags` is anything else in the
-- journal vocabulary, such as "interrupt" or "deadly". Unknown names render nothing.
local function FlagPrefix(entry)
  local parts = {}
  local school = CullIcons.ForDispelType(entry.debuff)
  if school then table.insert(parts, CullIcons.Markup(school)) end
  for _, flag in ipairs(entry.flags or {}) do
    local markup = CullIcons.Markup(flag)
    if markup then table.insert(parts, markup) end
  end

  return #parts > 0 and (table.concat(parts, " ") .. " ") or ""
end

-- What a section is. `boss = true` stays the wire format, so nothing already written has to
-- change; a section with neither field is a pull, which is what AddEntry creates.
local function SectionKind(section)
  if section.kind then return section.kind end
  return section.boss and "boss" or "trash"
end

-- Notes are pinned last however the data orders them, so an aside can never split two pulls
-- and the panel never ends on a trash pack. Everything else keeps data order, which is pull
-- order. Deliberately not used by the Sources tab: BossNPCs and the section lookup in
-- BuildSources both index the raw array, and they have to agree with each other.
local function OrderedSections(dungeon)
  local pulls, notes = {}, {}
  for _, section in ipairs(dungeon.sections) do
    table.insert(SectionKind(section) == "note" and notes or pulls, section)
  end
  for _, section in ipairs(notes) do table.insert(pulls, section) end
  return pulls
end

-- How many bosses this encounter is. A section may name its roster explicitly, which is
-- what makes a council a council: three skulls for a trinity, two for a duo, and so on.
-- Without a roster it is a single boss.
local function BossCount(section)
  local count = section.bosses and #section.bosses or 1
  -- An empty roster means the members are not known yet, not that the fight has no
  -- boss, so it still gets its skull.
  return count > 0 and count or 1
end

-- Icon names for a role list. All three draws nothing at all: that is three rows in four,
-- and a glyph meaning "everyone" is the default restated, which buries the tank and healer
-- rows that are the only reason the gutter exists.
local function RoleIcons(roles)
  local seen = {}
  for _, role in ipairs(roles) do seen[role] = true end
  if seen.tank and seen.healer and seen.dps then
    return {}
  end

  local names = {}
  for _, role in ipairs(roles) do
    local name = CullIcons.ROLES[role]
    if name then table.insert(names, name) end
  end
  return names
end

-- Role-specific rows sort to the end of their section, however the data orders them. Read
-- what the whole group has to do, then what your role adds. Interleaving the two is what made
-- the gutter look like it was switching on and off down the section, and it put a note for
-- everyone below a line only the healer had to act on. Stable, so data order survives inside
-- each group; keyed on RoleIcons so a row sorts down exactly when it draws a glyph.
local function OrderedEntries(section)
  local general, specific = {}, {}
  for _, entry in ipairs(section.entries) do
    local target = #RoleIcons(entry.roles or CullCheatsheet.ALL) > 0 and specific or general
    table.insert(target, entry)
  end
  for _, entry in ipairs(specific) do table.insert(general, entry) end
  return general
end

-- ============
-- Frame
-- ============
local frame
local scroll
local content
local headers = {}
local rows = {}
local sourcesScroll
local sourcesContent
local sourceHeaders = {}
local sourceRows = {}
local builtMapID
local builtSourcesMapID
local currentMapID
local dismissedMapID
-- A dungeon opened with /cs rather than by walking into it. It outlives zone changes,
-- because asking for it is a stronger signal than where the player happens to be.
local previewMapID
local clickThrough

-- The dungeon journal is keyed on its own journalInstanceID, not on the map ID we
-- register under. GetInstanceForGameMap converts one to the other, and takes a game
-- map ID rather than a uiMapID, which is exactly what GetInstanceInfo hands us.
-- A dungeon may still carry journalInstanceID to override the lookup.
local pendingJournalMapID

local function OpenJournalNow(mapID)
  local dungeon = mapID and CullCheatsheet.dungeons[mapID]
  if not dungeon then return end

  local journalInstanceID = dungeon.journalInstanceID
    or (C_EncounterJournal and C_EncounterJournal.GetInstanceForGameMap(mapID))
  if not journalInstanceID then
    CullPrint(("no dungeon journal entry for %s (mapID %s)")
      :format(dungeon.name, tostring(mapID)))
    return
  end

  if not EncounterJournal then
    EncounterJournal_LoadUI()
  end
  EncounterJournal_OpenJournal(nil, journalInstanceID)

  -- Only after the instance is selected does the difficulty check mean anything.
  -- Follower and other off-list difficulties fail it and leave the journal default.
  local difficultyID = select(3, GetInstanceInfo())
  if difficultyID and EJ_IsValidInstanceDifficulty(difficultyID) then
    EJ_SetDifficulty(difficultyID)
  end
end

-- EncounterJournal_OpenJournal calls ShowUIPanel, which is protected in combat and
-- blocks the whole addon. Hold the request and run it when the lockdown lifts.
local function OpenJournal(mapID)
  if InCombatLockdown() then
    pendingJournalMapID = mapID
    CullPrint("dungeon journal opens when you leave combat")
    return
  end
  OpenJournalNow(mapID)
end

-- Click-through only covers the body. The title bar, the toggle and the close button
-- are separate children with their own mouse flags, so the panel can always be
-- dragged, closed, and switched back out of click-through.
local function UpdateTitle()
  if not (frame and frame.TitleText and frame.dungeonName) then return end
  frame.TitleText:SetText(frame.dungeonName .. (clickThrough and CLICK_THROUGH_SUFFIX or ""))
end

local function SetClickThrough(on, announce)
  clickThrough = on and true or false
  CullCheatsheetDB = CullCheatsheetDB or {}
  CullCheatsheetDB.clickThrough = clickThrough

  if not frame then return end

  frame:EnableMouse(not clickThrough)
  for _, target in ipairs({ scroll, sourcesScroll }) do
    target:EnableMouse(not clickThrough)
    target:EnableMouseWheel(not clickThrough)
    if target.ScrollBar then target.ScrollBar:EnableMouse(not clickThrough) end
  end
  for _, row in ipairs(rows) do
    for _, button in ipairs(row.spellIcons) do
      button:EnableMouse(not clickThrough)
    end
  end
  for _, row in ipairs(sourceRows) do
    row:EnableMouse(not clickThrough)
  end

  -- Three separate tells, because one subtle one is the same as none: the lock goes
  -- solid, the title says so, and toggling prints.
  local toggle = frame.clickThroughButton
  if toggle then
    toggle:SetAlpha(clickThrough and 1 or DIMMED_ALPHA)
    if toggle.texture then
      toggle.texture:SetDesaturated(not clickThrough)
    end
  end
  UpdateTitle()

  if announce then
    CullPrint(clickThrough
      and "cheatsheet click-through " .. ColorCode(CullColors.highlight) .. "on|r, clicks pass to the world"
      or "cheatsheet click-through off")
  end
end

local function SavePosition(self)
  CullCheatsheetDB = CullCheatsheetDB or {}
  local point, _, relPoint, x, y = self:GetPoint()
  CullCheatsheetDB.point, CullCheatsheetDB.relPoint = point, relPoint
  CullCheatsheetDB.x, CullCheatsheetDB.y = x, y
end

local function RestorePosition(self)
  local db = CullCheatsheetDB
  self:ClearAllPoints()
  if db and db.point then
    self:SetPoint(db.point, UIParent, db.relPoint, db.x, db.y)
  else
    self:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -40, -140)
  end
end

local function EnsureFrame()
  if frame then return end

  frame = CreateFrame("Frame", "CullCheatsheetFrame", UIParent, "BasicFrameTemplateWithInset")
  frame:SetSize(FRAME_WIDTH, FRAME_HEIGHT)
  frame:SetFrameStrata("MEDIUM")
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:Hide()
  RestorePosition(frame)
  -- Deliberately NOT in UISpecialFrames. Membership means any CloseSpecialWindows call
  -- hides the panel, and the game makes those while closing its own windows, so the
  -- cheatsheet vanished on entering combat. The close button and /cs are the ways out.

  for _, key in ipairs(BACKGROUND_KEYS) do
    if frame[key] then frame[key]:SetAlpha(BACKGROUND_OPACITY) end
  end

  -- Dragging lives here rather than on the frame, so the body can stop taking mouse
  -- input without taking the drag handle with it.
  local baseLevel = frame:GetFrameLevel()

  local titleBar = CreateFrame("Frame", nil, frame)
  titleBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
  titleBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
  titleBar:SetHeight(TITLE_BAR_HEIGHT)
  titleBar:SetFrameLevel(baseLevel + TITLE_BAR_LEVEL)
  titleBar:EnableMouse(true)
  titleBar:RegisterForDrag("LeftButton")
  titleBar:SetScript("OnDragStart", function() frame:StartMoving() end)
  titleBar:SetScript("OnDragStop", function()
    frame:StopMovingOrSizing()
    SavePosition(frame)
  end)

  local toggle = CreateFrame("Button", nil, frame)
  toggle:SetSize(TOGGLE_SIZE, TOGGLE_SIZE)
  if frame.CloseButton then
    frame.CloseButton:SetScript("OnClick", function()
      dismissedMapID = currentMapID
      previewMapID = nil
      frame:Hide()
    end)
  end

  toggle:SetPoint("RIGHT", frame.CloseButton, "LEFT", 0, 0)
  toggle:SetFrameLevel(baseLevel + BUTTON_LEVEL)
  toggle.texture = toggle:CreateTexture(nil, "ARTWORK")
  toggle.texture:SetAllPoints()
  if not CullIcons.SetTexture(toggle.texture, CLICK_THROUGH_ICON) then
    toggle.texture:Hide()
    toggle:SetNormalFontObject(GameFontNormalSmall)
    toggle:SetText(CullIcons.Markup(CLICK_THROUGH_ICON) or "")
  end
  -- Without a highlight the button does not read as clickable at all.
  toggle:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
  toggle:SetScript("OnClick", function() SetClickThrough(not clickThrough, true) end)
  toggle:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    ---@diagnostic disable-next-line: missing-parameter
    GameTooltip:SetText(clickThrough and "Click-through: on" or "Click-through: off")
    GameTooltip:AddLine(clickThrough
      and "Clicks pass through the list to the world. Click to take it back."
      or "Click to let clicks pass through the list to the world.", WHITE_R, WHITE_G, WHITE_B, true)
    GameTooltip:Show()
  end)
  toggle:SetScript("OnLeave", GameTooltip_Hide)
  frame.clickThroughButton = toggle

  if frame.CloseButton then
    frame.CloseButton:SetFrameLevel(baseLevel + BUTTON_LEVEL)
  end

  if frame.TitleText then
    local title = CreateFrame("Button", nil, frame)
    title:SetAllPoints(frame.TitleText)
    title:SetFrameLevel(baseLevel + BUTTON_LEVEL)
    title:SetScript("OnClick", function() OpenJournal(builtMapID) end)
    title:SetScript("OnEnter", function(self)
      frame.TitleText:SetTextColor(unpack(CullColors.white))
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
      ---@diagnostic disable-next-line: missing-parameter
      GameTooltip:SetText(InCombatLockdown()
        and "Open the dungeon journal after combat"
        or "Open the dungeon journal")
      GameTooltip:Show()
    end)
    title:SetScript("OnLeave", function()
      frame.TitleText:SetTextColor(unpack(CullColors.gold))
      GameTooltip_Hide()
    end)
    -- The title covers part of the drag bar, so hand dragging back to the frame.
    title:RegisterForDrag("LeftButton")
    title:SetScript("OnDragStart", function() frame:StartMoving() end)
    title:SetScript("OnDragStop", function()
      frame:StopMovingOrSizing()
      SavePosition(frame)
    end)
  end

  scroll = CreateFrame("ScrollFrame", "CullCheatsheetScroll", frame, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", frame.InsetBg or frame.Inset, "TOPLEFT", 6, -6)
  scroll:SetPoint("BOTTOMRIGHT", frame.InsetBg or frame.Inset, "BOTTOMRIGHT", -26, 6)

  content = CreateFrame("Frame", nil, scroll)
  content:SetSize(CONTENT_WIDTH, 1)
  scroll:SetScrollChild(content)

  sourcesScroll = CreateFrame("ScrollFrame", "CullCheatsheetSourcesScroll", frame, "UIPanelScrollFrameTemplate")
  sourcesScroll:SetAllPoints(scroll)
  sourcesScroll:Hide()

  sourcesContent = CreateFrame("Frame", nil, sourcesScroll)
  sourcesContent:SetSize(CONTENT_WIDTH, 1)
  sourcesScroll:SetScrollChild(sourcesContent)

  -- GetTabByIndex reads frame.Tabs, so populate it directly rather than relying on
  -- the template's parentArray.
  frame.Tabs = {}
  for id, label in ipairs({ "Cheatsheet", "Sources" }) do
    local tab = CreateFrame("Button", "CullCheatsheetTab" .. id, frame, "PanelTabButtonTemplate", id)
    tab:SetText(label)
    tab:SetScript("OnClick", function(self)
      PanelTemplates_SetTab(frame, self:GetID())
      scroll:SetShown(self:GetID() == 1)
      sourcesScroll:SetShown(self:GetID() == 2)
    end)
    if id == 1 then
      tab:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 11, 2)
    end
    frame.Tabs[id] = tab
    PanelTemplates_TabResize(tab, 0)
  end
  PanelTemplates_SetNumTabs(frame, #frame.Tabs)
  PanelTemplates_SetTab(frame, 1)

  SetClickThrough(CullCheatsheetDB and CullCheatsheetDB.clickThrough)
end

-- ============
-- Row widgets
-- ============
local function AcquireHeader(index)
  local header = headers[index]
  if not header then
    header = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    header:SetJustifyH("LEFT")
    header:SetTextColor(unpack(CullColors.gold))
    headers[index] = header
  end
  header:Show()
  return header
end

local function SpellIconOnEnter(self)
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  if not GameTooltip:SetSpellByID(self.spellID) then
    -- Guide data can carry a PTR-era ID the live client does not know.
    ---@diagnostic disable-next-line: missing-parameter
    GameTooltip:SetText(self.spellName or ("Spell " .. self.spellID))
  end
  GameTooltip:Show()
end

local function AcquireRow(index)
  local row = rows[index]
  if not row then
    row = CreateFrame("Frame", nil, content)
    row:SetWidth(CONTENT_WIDTH)
    row.roleIcons = {}
    row.spellIcons = {}

    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetJustifyH("LEFT")
    row.text:SetJustifyV("TOP")
    row.text:SetWordWrap(true)

    rows[index] = row
  end
  row:Show()
  return row
end

local function AcquireRoleIcon(row, index)
  local icon = row.roleIcons[index]
  if not icon then
    icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(ROLE_ICON_SIZE, ROLE_ICON_SIZE)
    row.roleIcons[index] = icon
  end
  icon:Show()
  return icon
end

local function AcquireSpellIcon(row, index)
  local button = row.spellIcons[index]
  if not button then
    button = CreateFrame("Button", nil, row)
    button:SetSize(SPELL_ICON_SIZE, SPELL_ICON_SIZE)
    button.texture = button:CreateTexture(nil, "ARTWORK")
    button.texture:SetAllPoints()
    button.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    button:SetScript("OnEnter", SpellIconOnEnter)
    button:SetScript("OnLeave", GameTooltip_Hide)
    row.spellIcons[index] = button
  end
  -- Pooled buttons are created lazily, so a fresh one has to inherit the current
  -- state or scrolling would resurrect clickable icons.
  button:EnableMouse(not clickThrough)
  button:Show()
  return button
end

-- ============
-- Layout
-- ============
local function LayoutRow(row, entry, spells, y)
  local roleIcons = RoleIcons(entry.roles or CullCheatsheet.ALL)
  local x = 0
  for i, name in ipairs(roleIcons) do
    local icon = AcquireRoleIcon(row, i)
    CullIcons.SetTexture(icon, name)
    icon:SetPoint("TOPLEFT", row, "TOPLEFT", x, -2)
    x = x + ROLE_ICON_SIZE
  end
  for i = #roleIcons + 1, #row.roleIcons do
    row.roleIcons[i]:Hide()
  end

  x = ROLE_GUTTER
  local count = 0
  for i, spellID in ipairs(entry.spells or {}) do
    local spell = spells and spells[spellID]
    local button = AcquireSpellIcon(row, i)
    button.spellID = spellID
    button.spellName = spell and spell.name
    button.texture:SetTexture(C_Spell.GetSpellTexture(spellID)
      or ("Interface\\Icons\\" .. ((spell and spell.icon) or "inv_misc_questionmark")))
    button:SetPoint("TOPLEFT", row, "TOPLEFT", x, 0)
    x = x + SPELL_ICON_SIZE + ICON_GAP
    count = i
  end
  for i = count + 1, #row.spellIcons do
    row.spellIcons[i]:Hide()
  end

  row.text:ClearAllPoints()
  row.text:SetPoint("TOPLEFT", row, "TOPLEFT", x, -1)
  row.text:SetWidth(CONTENT_WIDTH - x)
  row.text:SetText(FlagPrefix(entry) .. Highlight(entry.text))
  if entry.important then
    row.text:SetTextColor(unpack(CullColors.sheetImportant))
  else
    row.text:SetTextColor(unpack(CullColors.sheetBody))
  end

  local height = math.max(SPELL_ICON_SIZE, row.text:GetStringHeight())
  row:SetHeight(height)
  row:ClearAllPoints()
  row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)

  return height + ROW_PADDING
end

local function Build(dungeon)
  local y = 0
  local headerIndex, rowIndex = 0, 0

  for _, section in ipairs(OrderedSections(dungeon)) do
    headerIndex = headerIndex + 1
    local header = AcquireHeader(headerIndex)
    local kind = SectionKind(section)
    -- One skull per boss, so a council reads as a council; every other kind is a single
    -- marker. An unknown kind falls back to the pull marker rather than rendering nothing.
    local marker = kind == "boss"
      and BossIcons(BossCount(section))
      or (CullIcons.Markup(SECTION_ICONS[kind] or "trash") or "")
    header:SetText(marker .. " " .. section.title)
    header:ClearAllPoints()
    header:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
    y = y + SECTION_HEADER_HEIGHT

    for _, entry in ipairs(OrderedEntries(section)) do
      rowIndex = rowIndex + 1
      y = y + LayoutRow(AcquireRow(rowIndex), entry, dungeon.spells, y)
    end

    y = y + SECTION_SPACING
  end

  for i = headerIndex + 1, #headers do headers[i]:Hide() end
  for i = rowIndex + 1, #rows do rows[i]:Hide() end

  content:SetHeight(y)
end

-- ============
-- Sources
-- ============
local function CopyURL(url)
  if CullChat and CullChat.ShowCopyBox then
    CullChat.ShowCopyBox(url)
  else
    CullPrint(url)
  end
end

local function SourceRowOnClick(self)
  -- An encounter heading carries no link; it is a label that groups the rows below it.
  if not self.url then return end
  if IsShiftKeyDown() and self.spellID then
    -- ChatEdit_InsertLink only lands when a chat edit box already has focus.
    local link = C_Spell.GetSpellLink(self.spellID)
    if link then
      if not ChatEdit_InsertLink(link) then
        ChatFrame_OpenChat(link)
      end
      return
    end
  end
  CopyURL(self.url)
end

-- Indexed rather than unpack(), which is a Lua 5.1 global and not portable. Declared
-- above every caller: a local referenced before its declaration reads as nil.
local function Colorize(fontString, color)
  fontString:SetTextColor(unpack(color))
end

local function SourceRowOnEnter(self)
  if not self.url then return end
  Colorize(self.text, HOVER_COLOR)
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  -- The real in-game tooltip when the client knows the spell. SetSpellByID returns a
  -- boolean, so a PTR-era ID falls back to the URL rather than an empty tooltip.
  if not (self.spellID and GameTooltip:SetSpellByID(self.spellID)) then
    GameTooltip:SetText(self.url, WHITE_R, WHITE_G, WHITE_B, 1, true)
  end
  GameTooltip:AddLine(self.spellID and "Click to copy, shift-click to link in chat"
    or "Click to copy", unpack(CullColors.gray))
  GameTooltip:Show()
end

local function SourceRowOnLeave(self)
  Colorize(self.text, self.baseColor or LINK_COLOR)
  GameTooltip_Hide()
end

local function AcquireSourceHeader(index)
  local header = sourceHeaders[index]
  if not header then
    header = sourcesContent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    header:SetJustifyH("LEFT")
    header:SetTextColor(unpack(CullColors.gold))
    sourceHeaders[index] = header
  end
  header:Show()
  return header
end

local function AcquireSourceRow(index)
  local row = sourceRows[index]
  if not row then
    row = CreateFrame("Button", nil, sourcesContent)
    row:SetSize(CONTENT_WIDTH, SOURCE_ROW_HEIGHT)
    row:RegisterForClicks("LeftButtonUp")

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(SOURCE_ICON_SIZE, SOURCE_ICON_SIZE)
    row.icon:SetPoint("LEFT", row, "LEFT", 0, 0)
    row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetJustifyH("LEFT")
    row.text:SetPoint("LEFT", row.icon, "RIGHT", ICON_GAP + 2, 0)
    row.text:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    Colorize(row.text, LINK_COLOR)

    row:SetScript("OnClick", SourceRowOnClick)
    row:SetScript("OnEnter", SourceRowOnEnter)
    row:SetScript("OnLeave", SourceRowOnLeave)
    sourceRows[index] = row
  end
  row:EnableMouse(not clickThrough)
  row:Show()
  return row
end

-- Hostile trash first, then friendly NPCs, then bosses in pull order so the last boss
-- of the dungeon lands at the bottom. rank comes from BossNPCs; a zone boss that no
-- section claims still sorts into the boss group, after every section.
local TRASH_GROUP, FRIENDLY_GROUP, BOSS_GROUP = 1, 2, 3
local UNRANKED_BOSS = math.huge

local function SortedNPCs(npcs, ranks)
  local list = {}
  for id, npc in pairs(npcs or {}) do
    local table_form = type(npc) == "table"
    local rank = ranks[id] or (table_form and npc.boss and UNRANKED_BOSS or nil)
    local group = TRASH_GROUP
    if rank then
      group = BOSS_GROUP
    elseif table_form and npc.friendly then
      group = FRIENDLY_GROUP
    end

    table.insert(list, {
      id = id,
      label = table_form and npc.name or npc,
      abilities = table_form and npc.abilities or nil,
      friendly = table_form and npc.friendly or nil,
      rank = rank,
      group = group,
    })
  end

  table.sort(list, function(a, b)
    if a.group ~= b.group then return a.group < b.group end
    if a.rank and b.rank and a.rank ~= b.rank then return a.rank < b.rank end
    if a.label ~= b.label then return a.label < b.label end
    return a.id < b.id
  end)
  return list
end

-- A boss is whatever a boss section points at. Deriving it beats keeping a second list
-- in the data, and it catches council members like Kezkitt, whose name is not the
-- section title and so would be missed by matching names against it.
--
-- The value is the section's position, so bosses can be listed in pull order and the
-- last boss of the dungeon ends up last.
local function BossNPCs(dungeon)
  local bosses = {}
  for index, section in ipairs(dungeon.sections) do
    if section.boss then
      -- The explicit roster first: council members the guide text never names would
      -- otherwise be missing, since nothing points at them from an entry.
      for _, npcID in ipairs(section.bosses or {}) do
        bosses[npcID] = bosses[npcID] or index
      end
      for _, entry in ipairs(section.entries) do
        for _, npcID in ipairs(entry.npcs or {}) do
          bosses[npcID] = bosses[npcID] or index
        end
      end
    end
  end
  return bosses
end

local function BuildSources(dungeon)
  local y = 0
  local headerIndex, rowIndex = 0, 0

  local function AddHeader(title)
    headerIndex = headerIndex + 1
    local header = AcquireSourceHeader(headerIndex)
    header:SetText(title)
    header:ClearAllPoints()
    header:SetPoint("TOPLEFT", sourcesContent, "TOPLEFT", 0, -y)
    y = y + SECTION_HEADER_HEIGHT
  end

  -- Table argument: indent and colour vary independently once council members nest
  -- under an encounter, so inferring one from the other stopped working.
  local function AddRow(spec)
    rowIndex = rowIndex + 1
    local indent = spec.indent or 0
    local color = spec.color or LINK_COLOR
    local row = AcquireSourceRow(rowIndex)
    row.url = spec.url
    row.spellID = spec.spellID
    row.indent = indent
    row.text:SetText(spec.label)
    row.text:ClearAllPoints()
    if spec.texture then
      row.icon:ClearAllPoints()
      row.icon:SetPoint("LEFT", row, "LEFT", indent, 0)
      row.icon:SetTexture(spec.texture)
      row.icon:Show()
      row.text:SetPoint("LEFT", row.icon, "RIGHT", ICON_GAP + 2, 0)
    else
      row.icon:Hide()
      row.text:SetPoint("LEFT", row, "LEFT", indent, 0)
    end
    row.text:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    Colorize(row.text, color)
    row.baseColor = color
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", sourcesContent, "TOPLEFT", 0, -y)
    y = y + SOURCE_ROW_HEIGHT
  end

  if dungeon.guideURL then
    AddHeader("Guide")
    AddRow({ label = (dungeon.guideURL:gsub("^https?://", "")), url = dungeon.guideURL })
    y = y + SECTION_SPACING
  end

  -- No standalone spell list: every ability now hangs off the NPC that casts it.
  local npcs = SortedNPCs(dungeon.npcs, BossNPCs(dungeon))
  if #npcs > 0 then
    AddHeader(("NPCs (%d)"):format(#npcs))
    local openEncounter

    for _, npc in ipairs(npcs) do
      local section = npc.rank and dungeon.sections[npc.rank]
      local council = section and BossCount(section) > 1
      local indent = 0

      -- A council gets a heading naming the fight, since no member is called
      -- "Lightblossom Trinity", and its members nest under it.
      if council then
        if openEncounter ~= npc.rank then
          openEncounter = npc.rank
          AddRow({
            label = BossIcons(BossCount(section)) .. " " .. section.title,
            color = ENCOUNTER_COLOR,
          })
        end
        indent = ABILITY_INDENT
      else
        openEncounter = nil
      end

      -- Markup rather than the icon texture, so these match the section headers on the
      -- other tab and stay left-aligned with the spell icons above them. Friendlies get
      -- no marker: they are neither a pull nor a boss.
      local prefix = ""
      if npc.rank then
        prefix = CullIcons.Markup("boss") .. " "
      elseif not npc.friendly then
        prefix = CullIcons.Markup("trash") .. " "
      end

      AddRow({
        label = prefix .. npc.label,
        url = WOWHEAD_NPC_URL:format(npc.id),
        indent = indent,
      })
      for _, ability in ipairs(npc.abilities or {}) do
        local spellID, spellName = ability[1], ability[2]
        AddRow({
          label = spellName,
          url = WOWHEAD_SPELL_URL:format(spellID),
          texture = C_Spell.GetSpellTexture(spellID),
          spellID = spellID,
          indent = indent + ABILITY_INDENT,
          color = ABILITY_COLOR,
        })
      end
    end
  end

  for i = headerIndex + 1, #sourceHeaders do sourceHeaders[i]:Hide() end
  for i = rowIndex + 1, #sourceRows do sourceRows[i]:Hide() end

  sourcesContent:SetHeight(y)
end

local function ShowFor(mapID)
  local dungeon = mapID and CullCheatsheet.dungeons[mapID]
  if not dungeon then return false end

  EnsureFrame()
  if builtMapID ~= mapID then
    Build(dungeon)
    builtMapID = mapID
  end
  if builtSourcesMapID ~= mapID then
    BuildSources(dungeon)
    builtSourcesMapID = mapID
  end
  frame.dungeonName = dungeon.name
  UpdateTitle()
  frame:Show()
  return true
end

-- ============
-- Detection
-- ============
local watcher = CreateFrame("Frame")
watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
watcher:RegisterEvent("ZONE_CHANGED_NEW_AREA")
watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
watcher:RegisterEvent("PLAYER_REGEN_DISABLED")
watcher:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_REGEN_ENABLED" then
    if pendingJournalMapID then
      local mapID = pendingJournalMapID
      pendingJournalMapID = nil
      OpenJournalNow(mapID)
    end
    return
  end

  -- Entering combat is exactly when the panel is worth reading, and exactly when the game
  -- is closing its own windows. If something took ours down without the player asking,
  -- put it back.
  if event == "PLAYER_REGEN_DISABLED" then
    local mapID = previewMapID or currentMapID
    if mapID and dismissedMapID ~= mapID and frame and not frame:IsShown() then
      ShowFor(mapID)
    end
    return
  end

  local _, instanceType, _, _, _, _, _, instanceMapID = GetInstanceInfo()

  if instanceType ~= "party" or not CullCheatsheet.dungeons[instanceMapID] then
    currentMapID = nil
    if frame and not previewMapID then frame:Hide() end
    return
  end

  if instanceMapID ~= currentMapID then
    currentMapID = instanceMapID
    dismissedMapID = nil
    previewMapID = nil
  end

  if dismissedMapID ~= instanceMapID then
    ShowFor(instanceMapID)
  end
end)

-- ============
-- Slash command
-- ============
local KEY_COLOR = ColorCode(CullColors.gold)
local DIM_COLOR = ColorCode(CullColors.dim)

-- Registration order is pairs order over a map-ID keyed table, which is undefined. Sorting
-- by name is what makes "/cs 3" mean the same dungeon in the next session.
local function SortedDungeons()
  local list = {}
  for mapID, dungeon in pairs(CullCheatsheet.dungeons) do
    table.insert(list, { mapID = mapID, dungeon = dungeon })
  end
  table.sort(list, function(a, b) return a.dungeon.name < b.dungeon.name end)
  return list
end

local function PrintList()
  local list = SortedDungeons()
  CullPrint(("%d dungeons"):format(#list))
  for index, item in ipairs(list) do
    print(("  %s%d|r  %s  %s(map %d)|r"):format(KEY_COLOR, index, item.dungeon.name, DIM_COLOR, item.mapID))
  end
end

local function PrintHelp()
  CullPrint("cheatsheet commands")
  print(("  %s/cs|r         show the dungeon you are in, or hide the panel"):format(KEY_COLOR))
  print(("  %s/cs list|r    every dungeon with its number"):format(KEY_COLOR))
  print(("  %s/cs 3|r       open a dungeon by number, anywhere"):format(KEY_COLOR))
  print(("  %s/cs vale|r    open the first dungeon whose name contains this"):format(KEY_COLOR))
  print(("  %s/cs help|r    this list"):format(KEY_COLOR))
  print(("  %sA previewed dungeon closes on the next zone change.|r"):format(DIM_COLOR))
end

-- A number picks by position, anything else is a name substring.
local function FindDungeon(query)
  local list = SortedDungeons()
  local byIndex = list[tonumber(query) or 0]
  if byIndex then return byIndex end

  for _, item in ipairs(list) do
    if item.dungeon.name:lower():find(query, 1, true) then return item end
  end
end

SLASH_CULLCHEATSHEET1 = "/cheatsheet"
SLASH_CULLCHEATSHEET2 = "/cs"
SlashCmdList["CULLCHEATSHEET"] = function(msg)
  local query = (msg or ""):match("^%s*(.-)%s*$"):lower()

  if query == "help" then return PrintHelp() end
  if query == "list" then return PrintList() end

  -- Previewing is how the panel gets looked at without travelling to the dungeon, so it
  -- ignores where you are and does not touch the dismissed state of the real one.
  if query ~= "" then
    local item = FindDungeon(query)
    if not item then
      CullPrint(("no dungeon matches '%s'. Try %s/cs list|r"):format(query, KEY_COLOR))
      return
    end
    previewMapID = item.mapID
    ShowFor(item.mapID)
    CullPrint(("previewing %s %s(map %d)|r"):format(item.dungeon.name, DIM_COLOR, item.mapID))
    return
  end

  if frame and frame:IsShown() then
    dismissedMapID = currentMapID
    previewMapID = nil
    frame:Hide()
    return
  end

  local name, instanceType, _, _, _, _, _, instanceMapID = GetInstanceInfo()
  if ShowFor(instanceMapID) then
    dismissedMapID = nil
    return
  end

  CullPrint(("no cheatsheet for %s (instanceType %s, mapID %s). Try %s/cs list|r")
    :format(name or "unknown", instanceType or "none", tostring(instanceMapID), KEY_COLOR))
end

table.insert(CullFeatures, {
  module = "Cheatsheet",
  label = "In-dungeon cheatsheet",
  description = "Shows trash and boss gotchas on zone-in, keyed on instance map ID",
})
table.insert(CullFeatures, {
  module = "Cheatsheet",
  label = "Preview any dungeon",
  description = "/cs list numbers every dungeon, /cs 3 opens one without travelling to it",
})
table.insert(CullFeatures, {
  module = "Cheatsheet",
  label = "Journal link",
  description = "Clicking the panel title opens the dungeon journal for that dungeon",
})
table.insert(CullFeatures, {
  module = "Cheatsheet",
  label = "Click-through",
  description = "Toggle beside the close button lets clicks pass through the list",
})
table.insert(CullFeatures, {
  module = "Cheatsheet",
  label = "Sources tab",
  description = "Guide, spell and NPC links; click to copy, shift-click to link in chat",
})
table.insert(CullFeatures, {
  module = "Cheatsheet",
  label = "/cheatsheet, /cs",
  description = "Toggles the panel, or reports the current map ID when there is no data",
})

-- ============
-- Personal dungeons
-- ============
-- Register(mapID, dungeon) adds a dungeon. AddEntry(mapID, sectionTitle, entry) appends to a
-- section with that exact title, or creates the section at the end when nothing matches. A
-- created section is a pull, so it renders after the last boss but still above the dungeon's
-- notes. Pass kind = "note" in a section you want sorted down with those instead.
--
-- CullCheatsheet.Register(2859, { name = "Example", sections = {} })
-- CullCheatsheet.AddEntry(2859, "Trash to Ziekket", {
--   roles = { "healer" },
--   spells = { 1250937 },
--   text = "Pre-hot the group before the Potatoad pull",
-- })
-- GENERATED, edit src/modules/cheatsheet.lua
