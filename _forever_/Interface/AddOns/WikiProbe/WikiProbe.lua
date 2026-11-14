-- WikiProbe: /wikiprobe dump writes the API surface of this client to WikiProbeDB.dump.
-- /wikiprobe log EVENT [EVENT ...] records event payloads to WikiProbeDB.events, /wikiprobe stop ends it.
-- A slash command can break the gamepad action bars on Forever (taint from clearing chat), so a dump can also be
-- requested by writing WikiProbeDB = { request = "dump" } to the SavedVariables file before login.
-- Type /reload afterward so the client writes WTF/Account/<name>/SavedVariables/WikiProbe.lua.
-- Only functions Blizzard defined are listed, engine and FrameXML alike. The ingest separates them using the UI source.
-- Ingested by wiki/automation/generators/wow_probe.py.

local SCHEMA = 1
local MAX_LOGGED_PER_EVENT = 50
local WIDGET_TYPES = {
  "Frame", "Button", "CheckButton", "StatusBar", "Slider", "EditBox", "ScrollFrame", "Cooldown", "GameTooltip",
  "Texture", "FontString", "Model", "MessageFrame", "ColorSelect",
}
local NAMESPACE_PATTERN = "^C_"
local SECRET_MARK = "<secret>"

local function Say(text)
  print("|cff33ccffWikiProbe|r " .. text)
end

local function IsSecret(value)
  return issecretvalue ~= nil and issecretvalue(value)
end

local function SortedJoin(names)
  table.sort(names)
  return table.concat(names, "\n")
end

local function Safe(fn, ...)
  local ok, result = pcall(fn, ...)
  if ok then return result end
  return nil
end

-- issecurevariable is true for names Blizzard code wrote and false for names an addon wrote, so addon globals are left out.
local function IsBlizzardFunction(holder, name, value)
  return type(value) == "function" and issecurevariable(holder, name)
end

local function Meta()
  local version, build, date, interface = GetBuildInfo()
  return {
    schema = SCHEMA,
    version = version,
    build = build,
    buildDate = date,
    interface = interface,
    projectId = WOW_PROJECT_ID,
    locale = GetLocale(),
    takenAt = time(),
  }
end

local function CollectGlobals()
  local functions, frames = {}, {}
  local namespaces, enums = {}, {}
  for name, value in pairs(_G) do
    if type(name) == "string" then
      local kind = type(value)
      if kind == "function" then
        if IsBlizzardFunction(_G, name, value) then functions[#functions + 1] = name end
      elseif kind == "table" then
        if name:match(NAMESPACE_PATTERN) then
          local members = {}
          for member, memberValue in pairs(value) do
            if type(member) == "string" and IsBlizzardFunction(value, member, memberValue) then
              members[#members + 1] = member
            end
          end
          namespaces[name] = SortedJoin(members)
        elseif name == "Enum" then
          for enumName, enumTable in pairs(value) do
            if type(enumTable) == "table" then
              local keys = {}
              for key, number in pairs(enumTable) do
                if type(key) == "string" then keys[#keys + 1] = key .. "=" .. tostring(number) end
              end
              enums[enumName] = SortedJoin(keys)
            end
          end
        elseif Safe(function() return type(value.GetObjectType) == "function" end) then
          frames[#frames + 1] = name
        end
      end
    end
  end
  return SortedJoin(functions), namespaces, enums, SortedJoin(frames)
end

local function CollectWidgets()
  local widgets = {}
  for _, widgetType in ipairs(WIDGET_TYPES) do
    local object
    if widgetType == "Texture" or widgetType == "FontString" then
      local host = Safe(CreateFrame, "Frame")
      if host then
        object = Safe(widgetType == "Texture" and host.CreateTexture or host.CreateFontString, host)
      end
    else
      object = Safe(CreateFrame, widgetType)
    end
    local meta = object and getmetatable(object)
    local index = meta and meta.__index
    if type(index) == "table" then
      local methods = {}
      for method, value in pairs(index) do
        if type(method) == "string" and IsBlizzardFunction(index, method, value) then methods[#methods + 1] = method end
      end
      widgets[widgetType] = SortedJoin(methods)
    end
  end
  return widgets
end

local EVENTS_ENUMERATED = "enumerated"
local EVENTS_VALIDATED = "validated"

-- Forever has C_EventUtils.IsEventValid but no GetAllEvents, so it tests the documented names in EventNames.lua instead.
local function CollectEvents()
  local utils = C_EventUtils
  local names = {}
  if utils and utils.GetAllEvents then
    local events = Safe(utils.GetAllEvents)
    if type(events) ~= "table" then return nil end
    for _, name in ipairs(events) do names[#names + 1] = name end
    return SortedJoin(names), EVENTS_ENUMERATED
  end
  if not (utils and utils.IsEventValid and type(WikiProbeEventNames) == "table") then return nil end
  for _, name in ipairs(WikiProbeEventNames) do
    if Safe(utils.IsEventValid, name) then names[#names + 1] = name end
  end
  return SortedJoin(names), EVENTS_VALIDATED
end

-- Forever has the global ConsoleGetAllCommands but not C_Console.GetAllCommands.
local function CollectCVars()
  local getAll = (C_Console and C_Console.GetAllCommands) or ConsoleGetAllCommands
  local commands = getAll and Safe(getAll)
  if type(commands) ~= "table" then return nil end
  local names = {}
  for _, command in ipairs(commands) do
    if type(command) == "table" and command.command then names[#names + 1] = command.command end
  end
  return SortedJoin(names)
end

local function Stage(dump, name, fn)
  local ok, result = pcall(fn)
  if ok then return result end
  dump.errors = dump.errors or {}
  dump.errors[name] = tostring(result)
  Say("stage " .. name .. " failed: " .. tostring(result))
  return nil
end

local function Dump()
  WikiProbeDB = WikiProbeDB or {}
  local dump = { meta = Meta() }
  WikiProbeDB.dump = dump
  Stage(dump, "globals", function()
    local functions, namespaces, enums, frames = CollectGlobals()
    dump.globals, dump.namespaces, dump.enums, dump.frames = functions, namespaces, enums, frames
  end)
  dump.widgets = Stage(dump, "widgets", CollectWidgets)
  Stage(dump, "events", function()
    dump.events, dump.eventsSource = CollectEvents()
  end)
  dump.cvars = Stage(dump, "cvars", CollectCVars)
  Say("dump stored for build " .. tostring(dump.meta.build) .. ". Type /reload, or log out, to write it to disk.")
end

local logFrame = CreateFrame("Frame")
local logging = {}

local function Render(value)
  if IsSecret(value) then return SECRET_MARK end
  local ok, text = pcall(tostring, value)
  return ok and text or SECRET_MARK
end

logFrame:SetScript("OnEvent", function(_, event, ...)
  WikiProbeDB = WikiProbeDB or {}
  WikiProbeDB.events = WikiProbeDB.events or {}
  local bucket = WikiProbeDB.events[event] or { meta = Meta(), entries = {} }
  WikiProbeDB.events[event] = bucket
  if #bucket.entries >= MAX_LOGGED_PER_EVENT then return end
  local args = {}
  for index = 1, select("#", ...) do args[index] = Render((select(index, ...))) end
  bucket.entries[#bucket.entries + 1] = { t = GetTime(), args = args }
end)

local function StartLog(names)
  for _, event in ipairs(names) do
    if not logging[event] then
      if pcall(logFrame.RegisterEvent, logFrame, event) then
        logging[event] = true
        Say("logging " .. event)
      else
        Say("unknown event " .. event)
      end
    end
  end
end

local function StopLog()
  logFrame:UnregisterAllEvents()
  logging = {}
  Say("stopped. Type /reload to write the log to disk.")
end

local ACTIONBAR_EVENTS = {
  "UPDATE_BONUS_ACTIONBAR", "ACTIONBAR_PAGE_CHANGED", "UPDATE_SHAPESHIFT_FORM", "UPDATE_SHAPESHIFT_FORMS",
  "UPDATE_OVERRIDE_ACTIONBAR", "UPDATE_EXTRA_ACTIONBAR", "UPDATE_STEALTH", "UPDATE_POSSESS_BAR",
  "UPDATE_VEHICLE_ACTIONBAR",
  "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UNIT_ENTERED_VEHICLE", "UNIT_EXITED_VEHICLE",
}
local ACTIONBAR_UNIT_EVENTS = { UNIT_ENTERED_VEHICLE = true, UNIT_EXITED_VEHICLE = true }
local ACTIONBAR_GETTERS = {
  { "form", function() return GetShapeshiftForm() end },
  { "formID", function() return GetShapeshiftFormID() end },
  { "numForms", function() return GetNumShapeshiftForms() end },
  { "bonusOffset", function() return GetBonusBarOffset() end },
  { "bonusIndex", function() return GetBonusBarIndex() end },
  { "page", function() return C_ActionBar.GetActionBarPage() end },
  { "hasBonus", function() return C_ActionBar.HasBonusActionBar() end },
  { "hasOverride", function() return C_ActionBar.HasOverrideActionBar() end },
  { "hasVehicle", function() return C_ActionBar.HasVehicleActionBar() end },
  { "hasTemp", function() return C_ActionBar.HasTempShapeshiftActionBar() end },
  { "hasExtra", function() return C_ActionBar.HasExtraActionBar() end },
  { "possess", function() return C_ActionBar.IsPossessBarVisible() end },
  { "overrideIndex", function() return C_ActionBar.GetOverrideBarIndex() end },
  { "stealth", function() return IsStealthed() end },
  { "combat", function() return InCombatLockdown() end },
  { "button1Action", function() return ActionButton1.action end },
  { "button1Slot", function() return ActionButton1:GetAttribute("action") end },
  { "button1Page", function() return ActionButton1:GetAttribute("actionpage") end },
  { "mainPage", function() return MainActionBar:GetAttribute("actionpage") end },
  { "button1Texture", function() return C_ActionBar.GetActionTexture(ActionButton1.action) end },
  { "stanceBarShown", function() return StanceBar:IsShown() end },
  { "overrideBarShown", function() return OverrideActionBar:IsShown() end },
}

local function ActionBarState()
  local state = {}
  for _, getter in ipairs(ACTIONBAR_GETTERS) do
    local ok, value = pcall(getter[2])
    state[getter[1]] = ok and Render(value) or "<error>"
  end
  return state
end

local function ActionBarRecord(label, args)
  WikiProbeDB = WikiProbeDB or {}
  WikiProbeDB.actionbar = WikiProbeDB.actionbar or { meta = Meta(), entries = {} }
  local entries = WikiProbeDB.actionbar.entries
  local state = ActionBarState()
  entries[#entries + 1] = { t = GetTime(), event = label, args = args, state = state }
  Say(string.format("%s form=%s bonus=%s page=%s btn1=%s stealth=%s combat=%s", label, state.form, state.bonusOffset,
    state.page, state.button1Action, state.stealth, state.combat))
end

local actionbarFrame = CreateFrame("Frame")
actionbarFrame:SetScript("OnEvent", function(_, event, ...)
  local args = {}
  for index = 1, select("#", ...) do args[index] = Render((select(index, ...))) end
  ActionBarRecord(event, args)
end)

local function StartActionBar()
  for _, event in ipairs(ACTIONBAR_EVENTS) do
    local ok
    if ACTIONBAR_UNIT_EVENTS[event] then
      ok = pcall(actionbarFrame.RegisterUnitEvent, actionbarFrame, event, "player")
    else
      ok = pcall(actionbarFrame.RegisterEvent, actionbarFrame, event)
    end
    if not ok then Say("unknown event " .. event) end
  end
  Say("actionbar logging on. Change state, use /wikiprobe mark LABEL, then /wikiprobe stop and /reload.")
end

SLASH_WIKIPROBE1 = "/wikiprobe"
SlashCmdList["WIKIPROBE"] = function(message)
  local words = {}
  for word in message:gmatch("%S+") do words[#words + 1] = word end
  local command = table.remove(words, 1)
  if command == "dump" then
    Dump()
  elseif command == "log" and #words > 0 then
    StartLog(words)
  elseif command == "stop" then
    StopLog()
    actionbarFrame:UnregisterAllEvents()
  elseif command == "clear" then
    WikiProbeDB = nil
    Say("cleared. Type /reload to write it.")
  elseif command == "actionbar" then
    StartActionBar()
  elseif command == "mark" then
    ActionBarRecord("MARK " .. table.concat(words, " "), {})
  else
    Say("/wikiprobe dump | log EVENT [EVENT ...] | actionbar | mark LABEL | stop | clear, then /reload")
  end
end

local REQUEST_DELAY_S = 5
local requestFrame = CreateFrame("Frame")
requestFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
requestFrame:SetScript("OnEvent", function(self)
  self:UnregisterEvent("PLAYER_ENTERING_WORLD")
  if WikiProbeDB and WikiProbeDB.request == "dump" then
    WikiProbeDB.request = nil
    C_Timer.After(REQUEST_DELAY_S, Dump)
  end
end)
