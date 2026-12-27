-- Cull: Bulldoze
-- Ports Bulldoze's curated CVar defaults into a /cull bulldoze subcommand.
-- Manual and repeatable (not forced every event like the CVARS table in main.lua) -
-- these are settings the player can freely change afterward.

local function Print(msg)
    CullPrint(msg)
end

local function ToStr(v)
    if v == nil then return "nil" end
    if type(v) == "boolean" then return v and "true" or "false" end
    return tostring(v)
end

local CHAT_RELOAD_HINT = "  /reload to finish the chat tabs"

-- ============
-- CVar data (keyed by cvar name, same shape as main.lua's CVARS table:
-- force = value bulldoze applies; default = WoW's out-of-box value, for
-- docs/reference only; desc = human description; possible_values = the
-- legal value domain, not validated at runtime)
-- ============
local BULLDOZE_CVARS = {
    comboPointLocation = {
        force   = "0",
        desc    = "Location of combo point display (0=hidden, 1=target frame, 2=player frame)",
        possible_values = { "0", "1", "2" },
    },
    enableMouseoverCast = {
        force   = "1",
        default = "0",
        desc    = "Cast action bar spells on the unit under the cursor while the Mouseover Cast key is held",
        possible_values = { "0", "1" },
    },
    UnitNameFriendlyPetName = {
        force   = "0",
        default = "1",
        desc    = "Show persistent friendly pet names (hunter pets, warlock demons, DK ghoul); no UI checkbox",
        possible_values = { "0", "1" },
    },
    UnitNameFriendlyGuardianName = {
        force   = "0",
        default = "0",
        desc    = "Show temporary guardian names (short-lived summons); no UI checkbox",
        possible_values = { "0", "1" },
    },
    UnitNameFriendlyTotemName = {
        force   = "0",
        default = "0",
        desc    = "Show friendly totem and ground object names; no UI checkbox",
        possible_values = { "0", "1" },
    },
    UnitNameFriendlyMinionName = {
        force   = "0",
        default = "0",
        desc    = "Show bulk minion names (Army of the Dead ghouls, demonology wild imps)",
        possible_values = { "0", "1" },
    },
    UnitNamePlayerGuild = {
        force   = "0",
        desc    = "Show guild name under player nameplates",
        possible_values = { "0", "1" },
    },
    UnitNamePlayerPVPTitle = {
        force   = "0",
        desc    = "Show PvP title under player nameplates",
        possible_values = { "0", "1" },
    },
    UnitNameGuildTitle = {
        force   = "0",
        desc    = "Show guild title under player nameplates",
        possible_values = { "0", "1" },
    },
    deselectOnClick = {
        force   = "1",
        default = "0",
        desc    = "Sticky Targeting; UI checkbox is inverted from this CVar (checked = sticky on = \"0\")",
        possible_values = { "0", "1" },
    },
    cameraSmoothStyle = {
        force   = "0",
        default = "1",
        desc    = "Camera Following Style (0=never adjust, 1=smart, 2=always, 4=smarter)",
        possible_values = { "0", "1", "2", "4" },
    },
    cameraDistanceMaxZoomFactor = {
        force   = "2",
        default = "1",
        desc    = "Max Camera Distance factor; no UI checkbox today, engine CVar only",
        possible_values = { "1", "2" },
    },
    autoLootDefault = {
        force   = "1",
        default = "0",
        desc    = "Auto Loot",
        possible_values = { "0", "1" },
    },
    cooldownViewerEnabled = {
        force   = "1",
        default = "0",
        desc    = "Enable Cooldown Manager",
        possible_values = { "0", "1" },
    },
    ReplaceOtherPlayerPortraits = {
        force   = "1",
        default = "0",
        desc    = "Replace Player Frame Portraits (party/raid/target frames use a class icon instead of a 3D portrait)",
        possible_values = { "0", "1" },
    },
    ReplaceMyPlayerPortrait = {
        force   = "1",
        default = "0",
        desc    = "Replace My Frame Portrait (player frame uses a class icon instead of a 3D portrait)",
        possible_values = { "0", "1" },
    },
    SoftTargetInteract = {
        force   = "3",
        default = "0",
        desc    = "Enable Interact Key (soft-target interact key behavior)",
        possible_values = { "0", "1", "3" },
    },
    raidFramesDisplayPowerBars = {
        force   = "1",
        default = "0",
        desc    = "Display Power Bars (Raid)",
        possible_values = { "0", "1" },
    },
    raidFramesDisplayOnlyHealerPowerBars = {
        force   = "1",
        default = "0",
        desc    = "Display Only Healer Power Bars (Raid)",
        possible_values = { "0", "1" },
    },
    raidFramesDisplayClassColor = {
        force   = "1",
        default = "0",
        desc    = "Display Class Colors (Raid)",
        possible_values = { "0", "1" },
    },
    raidOptionDisplayMainTankAndAssist = {
        force   = "1",
        default = "0",
        desc    = "Display Main Tank and Assist",
        possible_values = { "0", "1" },
    },
    pvpFramesDisplayPowerBars = {
        force   = "1",
        default = "0",
        desc    = "Display Power Bars (Arena)",
        possible_values = { "0", "1" },
    },
    pvpFramesDisplayOnlyHealerPowerBars = {
        force   = "1",
        default = "0",
        desc    = "Display Only Healer Power Bars (Arena)",
        possible_values = { "0", "1" },
    },
    pvpFramesDisplayClassColor = {
        force   = "1",
        default = "0",
        desc    = "Display Class Colors (Arena)",
        possible_values = { "0", "1" },
    },
    showTargetOfTarget = {
        force   = "1",
        default = "0",
        desc    = "Target of Target",
        possible_values = { "0", "1" },
    },
    showToastBroadcast = {
        force   = "1",
        default = "1",
        desc    = "Broadcast Updates",
        possible_values = { "0", "1" },
    },
    guildMemberNotify = {
        force   = "0",
        default = "1",
        desc    = "Guild Member Alert",
        possible_values = { "0", "1" },
    },
    showToastOnline = {
        force   = "0",
        default = "1",
        desc    = "Online Friends",
        possible_values = { "0", "1" },
    },
    showToastOffline = {
        force   = "0",
        default = "1",
        desc    = "Offline Friends",
        possible_values = { "0", "1" },
    },
    showTimestamps = {
        force   = "%H:%M:%S ",
        default = "none",
        desc    = "Chat Timestamps (24h HH:MM:SS)",
        possible_values = { "none", "%H:%M ", "%H:%M:%S ", "%I:%M ", "%I:%M:%S " },
    },
    movieSubtitle = {
        force   = "1",
        default = "0",
        desc    = "Cinematic Subtitles",
        possible_values = { "0", "1" },
    },
    maxFPSBk = {
        force   = "30",
        default = "8",
        desc    = "Max Background FPS",
        possible_values = { "any non-negative number" },
    },
    Sound_MasterVolume = {
        force   = "0.6",
        default = "1.0",
        desc    = "Master Volume",
        possible_values = { "0.0-1.0" },
    },
    Sound_MusicVolume = {
        force   = "0.6",
        default = "0.4",
        desc    = "Music Volume",
        possible_values = { "0.0-1.0" },
    },
    Sound_SFXVolume = {
        force   = "0.6",
        default = "1.0",
        desc    = "Effects Volume",
        possible_values = { "0.0-1.0" },
    },
    Sound_AmbienceVolume = {
        force   = "0.6",
        default = "0.6",
        desc    = "Ambience Volume",
        possible_values = { "0.0-1.0" },
    },
    Sound_DialogVolume = {
        force   = "0.6",
        default = "1.0",
        desc    = "Dialog Volume",
        possible_values = { "0.0-1.0" },
    },
    Sound_EnableErrorSpeech = {
        force   = "0",
        default = "1",
        desc    = "Error Speech (the spoken \"ability isn't ready yet\" lines)",
        possible_values = { "0", "1" },
    },
    Sound_ZoneMusicNoDelay = {
        force   = "1",
        default = "0",
        desc    = "Music Looping (the Loop Music checkbox; zone music repeats without the silent gap)",
        possible_values = { "0", "1" },
    },
    alwaysCompareItems = {
        force   = "0",
        default = "0",
        desc    = "Always Compare Items",
        possible_values = { "0", "1" },
    },
    profanityFilter = {
        force   = "0",
        desc    = "Mature Language Filter",
        possible_values = { "0", "1" },
    },
    lootUnderMouse = {
        force   = "0",
        desc    = "Loot Window At Mouse",
        possible_values = { "0", "1" },
    },
    enablePings = {
        force   = "1",
        desc    = "Ping System",
        possible_values = { "0", "1" },
    },
}

-- ============
-- Keybind data (keyed by the key being bound; desc is the action alone,
-- the key itself is shown separately in the report)
-- ============
local BULLDOZE_KEYBINDS = {
    ["MOUSEWHEELUP"] = { command = "INTERACTTARGET", desc = "Interact With Target" },
    ["`"] = { command = "TOGGLEAUTORUN", desc = "Toggle Autorun" },
    ["SHIFT-`"] = { command = "SITORSTAND", desc = "Sit/Move Down" },
    ["SHIFT-MOUSEWHEELUP"] = { command = "CAMERAZOOMIN", desc = "Camera Zoom In" },
    ["SHIFT-MOUSEWHEELDOWN"] = { command = "CAMERAZOOMOUT", desc = "Camera Zoom Out" },
    ["H"] = { command = "TOGGLEBACKPACK", desc = "Toggle Backpack" },
    ["INSERT"] = { command = "TOGGLERUN", desc = "Toggle Run" },
    ["CTRL-R"] = { command = "EXTRAACTIONBUTTON1", desc = "Extra Action Button" },
    ["CTRL-SHIFT-C"] = { command = "TOGGLECHARACTER0", desc = "Toggle Character Panel" },
    ["CTRL-SHIFT-Z"] = { command = "TOGGLESHEATH", desc = "Toggle Sheath" },
    ["CTRL-SHIFT-V"] = { command = "NAMEPLATES", desc = "Toggle Enemy Nameplates" },
    ["ALT-CTRL-SHIFT-["] = { command = "FRIENDNAMEPLATES", desc = "Toggle Friendly Nameplates" },
    ["ALT-CTRL-SHIFT-]"] = { command = "ALLNAMEPLATES", desc = "Toggle All Nameplates" },
    ["ALT-CTRL-SHIFT-Z"] = { command = "TOGGLEUI", desc = "Toggle UI" },
    ["SHIFT-F12"] = { command = "TOGGLEPINGLISTENER", desc = "Ping" },
}

-- Action bar buttons: key -> button number, expanded into BULLDOZE_KEYBINDS below.
local BULLDOZE_BAR_BINDS = {
    { prefix = "ACTIONBUTTON", label = "Action Bar 1", keys = {
        Q = 6, E = 7, R = 8, F = 9, T = 10, C = 11, V = 12,
    } },
    { prefix = "MULTIACTIONBAR1BUTTON", label = "Action Bar 2", keys = {
        ["SHIFT-1"] = 1, ["SHIFT-2"] = 2, ["SHIFT-3"] = 3, ["SHIFT-4"] = 4, ["SHIFT-5"] = 5,
        ["SHIFT-Q"] = 6, ["SHIFT-E"] = 7, ["SHIFT-R"] = 8, ["SHIFT-F"] = 9, ["SHIFT-T"] = 10,
        ["SHIFT-C"] = 11, ["SHIFT-V"] = 12,
    } },
    { prefix = "MULTIACTIONBAR2BUTTON", label = "Action Bar 3", keys = {
        F1 = 1, F2 = 2, F3 = 3, F4 = 4, F5 = 5, F6 = 6, F7 = 7, F8 = 8, F9 = 9, F10 = 10, F11 = 11, F12 = 12,
        BUTTON5 = 12,
    } },
    { prefix = "MULTIACTIONBAR3BUTTON", label = "Action Bar 4", keys = {
        ["SHIFT-SPACE"] = 1, X = 2, Z = 3, B = 4, ["SHIFT-B"] = 5, MOUSEWHEELDOWN = 6, ["7"] = 7,
        ["ALT-6"] = 8, ["SHIFT-6"] = 9, ["6"] = 10, ["ALT-Q"] = 11, ["SHIFT-N"] = 12,
    } },
    { prefix = "MULTIACTIONBAR4BUTTON", label = "Action Bar 5", keys = {
        ["SHIFT-M"] = 1, ["CTRL-E"] = 2, G = 3, ["CTRL-SHIFT-F"] = 4, ["ALT-Z"] = 5,
        ["ALT-A"] = 6, ["ALT-D"] = 7, ["ALT-W"] = 8, ["ALT-S"] = 9, ["ALT-SHIFT-S"] = 10,
    } },
    { prefix = "MULTIACTIONBAR5BUTTON", label = "Action Bar 6", keys = {
        ["CTRL-SPACE"] = 1, ["CTRL-1"] = 2,
    } },
}

for _, bar in ipairs(BULLDOZE_BAR_BINDS) do
    for key, button in pairs(bar.keys) do
        BULLDOZE_KEYBINDS[key] = {
            command = bar.prefix .. button,
            desc = bar.label .. " Button " .. button,
        }
    end
end

-- A command bound to several keys must not have its other keys cleared when one is applied.
local commandUses = {}
for _, entry in pairs(BULLDOZE_KEYBINDS) do
    commandUses[entry.command] = (commandUses[entry.command] or 0) + 1
end
for _, entry in pairs(BULLDOZE_KEYBINDS) do
    entry.keepOtherKeys = commandUses[entry.command] > 1
end

-- ============
-- Unbind data (keyed by the command being cleared)
-- ============
local BULLDOZE_UNBINDS = {
    ["PREVIOUSACTIONPAGE"] = { desc = "Unbind Previous Action Page" },
    ["NEXTACTIONPAGE"] = { desc = "Unbind Next Action Page" },
}

-- Keys cleared whatever they are bound to
local BULLDOZE_UNBOUND_KEYS = {
    "]", "-", "8", "9", "0", "NUMLOCK", "NUMPADDIVIDE", "BUTTON4", "CAPSLOCK", "HOME", "SHIFT-HOME",
    "CTRL-TAB", "CTRL-SHIFT-TAB", "CTRL-Q", "CTRL-V", "CTRL-Z", "SHIFT-G", "SHIFT-7", "SHIFT-8",
    "ALT-F1", "SHIFT-F1", "SHIFT-F2", "SHIFT-F3", "SHIFT-F4", "SHIFT-F5",
}

-- ============
-- Action bar visibility, forced both ways: Action Bars 2 to 6 on, 7 and 8 off. They go
-- through the Settings proxy variables, not SetActionBarToggles, because only a setting
-- change makes Blizzard's UI re-run MultiActionBar_Update and actually show or hide the bar.
-- ============
local BULLDOZE_ACTION_BARS = {
    [2] = true,
    [3] = true,
    [4] = true,
    [5] = true,
    [6] = true,
    [7] = false,
    [8] = false,
}

-- ============
-- Apply / dry-run
-- ============
-- Sorted so report output has a stable order; pairs() over a keyed table
-- (like BULLDOZE_CVARS) makes no ordering guarantee.
local function SortedKeys(t)
    local keys = {}
    for k in pairs(t) do
        keys[#keys + 1] = k
    end
    table.sort(keys)
    return keys
end

local function EvaluateCVars(dryRun)
    local results = {}
    local counts = { CHANGED = 0, UNCHANGED = 0, FAILED = 0 }

    for _, cvar in ipairs(SortedKeys(BULLDOZE_CVARS)) do
        local entry = BULLDOZE_CVARS[cvar]
        local value, label = entry.force, entry.desc
        local r = { label = label, cvar = cvar }

        local ok, before = pcall(C_CVar.GetCVar, cvar)
        r.before = ok and before or nil

        if ok and before == value then
            r.status = "UNCHANGED"
            r.after = before
        elseif dryRun then
            r.status = "CHANGED"
            r.after = value
        else
            local wok, ret = pcall(C_CVar.SetCVar, cvar, value)
            if wok and ret ~= false then
                local aok, after = pcall(C_CVar.GetCVar, cvar)
                r.after = aok and after or nil
                r.status = "CHANGED"
            else
                r.status = "FAILED"
                r.reason = not wok and ToStr(ret) or "SetCVar returned false"
            end
        end

        counts[r.status] = counts[r.status] + 1
        results[#results + 1] = r
    end

    return results, counts
end

-- Clears whatever key(s) a command currently has, so rebinding a key to it
-- doesn't leave a stale duplicate binding on some other key.
local function ClearCommandBinding(command)
    local key1, key2 = GetBindingKey(command)
    if key1 then SetBinding(key1) end
    if key2 then SetBinding(key2) end
end

local function KnownBindingCommands()
    if not (GetNumBindings and GetBinding) then return nil end
    local known = {}
    for i = 1, GetNumBindings() do
        local command = GetBinding(i)
        if command then known[command] = true end
    end
    return known
end

local function EvaluateKeybinds(dryRun)
    local results = {}
    local counts = { CHANGED = 0, UNCHANGED = 0, FAILED = 0 }
    local changed = false

    local known = KnownBindingCommands()
    local keys = {}
    for _, key in ipairs(SortedKeys(BULLDOZE_KEYBINDS)) do
        local command = BULLDOZE_KEYBINDS[key].command
        if known and not known[command] then
            CullLog("bulldoze", "skipping %s: client has no %s binding", key, command)
        else
            keys[#keys + 1] = key
        end
    end

    for _, key in ipairs(keys) do
        local entry = BULLDOZE_KEYBINDS[key]
        local command, label = entry.command, entry.desc
        local r = { label = label, key = key }

        local ok, action = pcall(GetBindingAction, key)
        if ok and action == command then
            r.status = "UNCHANGED"
        elseif dryRun then
            r.status = "CHANGED"
        else
            local sok = pcall(function()
                SetBinding(key)
                if not entry.keepOtherKeys then ClearCommandBinding(command) end
                SetBinding(key, command)
            end)
            if sok then
                r.status = "CHANGED"
                changed = true
            else
                r.status = "FAILED"
                r.reason = "SetBinding failed"
            end
        end

        counts[r.status] = counts[r.status] + 1
        results[#results + 1] = r
    end

    if changed then
        local bindingSet = GetCurrentBindingSet and GetCurrentBindingSet()
        if bindingSet == 1 or bindingSet == 2 then
            SaveBindings(bindingSet)
        end
    end

    return results, counts
end

local function EvaluateUnbinds(dryRun)
    local results = {}
    local counts = { CHANGED = 0, UNCHANGED = 0, FAILED = 0 }
    local changed = false

    for _, command in ipairs(SortedKeys(BULLDOZE_UNBINDS)) do
        local entry = BULLDOZE_UNBINDS[command]
        local label = entry.desc
        local r = { label = label }

        local ok, key1, key2 = pcall(GetBindingKey, command)
        if ok and not key1 and not key2 then
            r.status = "UNCHANGED"
        elseif dryRun then
            r.status = "CHANGED"
        else
            local sok = pcall(ClearCommandBinding, command)
            if sok then
                r.status = "CHANGED"
                changed = true
            else
                r.status = "FAILED"
                r.reason = "SetBinding failed"
            end
        end

        counts[r.status] = counts[r.status] + 1
        results[#results + 1] = r
    end

    for _, key in ipairs(BULLDOZE_UNBOUND_KEYS) do
        local r = { label = "Unbind " .. key }

        local ok, action = pcall(GetBindingAction, key)
        if ok and (action == nil or action == "") then
            r.status = "UNCHANGED"
        elseif dryRun then
            r.status = "CHANGED"
        else
            local sok = pcall(SetBinding, key)
            if sok then
                r.status = "CHANGED"
                changed = true
            else
                r.status = "FAILED"
                r.reason = "SetBinding failed"
            end
        end

        counts[r.status] = counts[r.status] + 1
        results[#results + 1] = r
    end

    if changed then
        local bindingSet = GetCurrentBindingSet and GetCurrentBindingSet()
        if bindingSet == 1 or bindingSet == 2 then
            SaveBindings(bindingSet)
        end
    end

    return results, counts
end

local function EvaluateActionBars(dryRun)
    local results = {}
    local counts = { CHANGED = 0, UNCHANGED = 0, FAILED = 0 }
    if not (Settings and Settings.GetValue and Settings.SetValue) then
        return results, counts
    end

    for _, bar in ipairs(SortedKeys(BULLDOZE_ACTION_BARS)) do
        local want = BULLDOZE_ACTION_BARS[bar]
        local variable = "PROXY_SHOW_ACTIONBAR_" .. bar
        local r = { label = (want and "Show" or "Hide") .. " Action Bar " .. bar }
        local ok, shown = pcall(Settings.GetValue, variable)
        if not ok then
            r.status = "FAILED"
            r.reason = "setting not registered"
        elseif (shown and true or false) == want then
            r.status = "UNCHANGED"
        elseif dryRun then
            r.status = "CHANGED"
        else
            local sok = pcall(Settings.SetValue, variable, want)
            r.status = sok and "CHANGED" or "FAILED"
            if not sok then r.reason = "Settings.SetValue failed" end
        end

        counts[r.status] = counts[r.status] + 1
        results[#results + 1] = r
    end
    return results, counts
end

local function GroupExists(group)
    return not ChatTypeGroup or ChatTypeGroup[group] ~= nil
end

local function ConfigureTab(tab)
    if FCF_SetUninteractable then FCF_SetUninteractable(tab, false) end
    local _, fontSize, r, g, b, alpha = GetChatWindowInfo(1)
    if fontSize and FCF_SetChatWindowFontSize then FCF_SetChatWindowFontSize(nil, tab, fontSize) end
    if r and FCF_SetWindowColor then FCF_SetWindowColor(tab, r, g, b) end
    if alpha and FCF_SetWindowAlpha then FCF_SetWindowAlpha(tab, alpha) end
end

-- Loot, Whispers and Trade tabs. Chat frame writes happen only here, from /cull bulldoze --force.
local function EvaluateChatTabs(dryRun)
    local results = {}
    local counts = { CHANGED = 0, UNCHANGED = 0, FAILED = 0 }
    local chat = CullChat
    if not (chat and chat.SplitTabs and chat.FindChatWindow and chat.ChatRestricted and GetChatWindowInfo
        and FCF_OpenNewWindow and ChatFrame_RemoveAllMessageGroups and ChatFrame_AddMessageGroup and ChatFrame_RemoveMessageGroup) then
        return results, counts
    end

    local restricted = chat.ChatRestricted()
    local created = false
    for _, tabInfo in ipairs(chat.SplitTabs) do
        local r = { label = "Chat tab " .. tabInfo.name }
        local tab, index = chat.FindChatWindow(tabInfo.name)
        if tab then
            r.status = "UNCHANGED"
        elseif tabInfo.channels and not (AddChatWindowChannel and ChatFrame_RemoveAllChannels) then
            r.status = "FAILED"
            r.reason = "client lacks channel API"
        elseif restricted then
            r.status = "FAILED"
            r.reason = "in an instance or chat lockdown"
        elseif dryRun then
            r.status = "CHANGED"
        else
            FCF_OpenNewWindow(tabInfo.name)
            tab, index = chat.FindChatWindow(tabInfo.name)
            if not tab then
                r.status = "FAILED"
                r.reason = "window not created"
            else
                ChatFrame_RemoveAllMessageGroups(tab)
                if tabInfo.channels then ChatFrame_RemoveAllChannels(tab) end
                for _, group in ipairs(tabInfo.groups or {}) do
                    if GroupExists(group) then ChatFrame_AddMessageGroup(tab, group) end
                end
                ConfigureTab(tab)
                if ChatFrame1 then
                    for _, group in ipairs(tabInfo.groups or {}) do
                        if GroupExists(group) then ChatFrame_RemoveMessageGroup(ChatFrame1, group) end
                    end
                end
                if tabInfo.channels and index then AddChatWindowChannel(index, tabInfo.channels[1]) end
                created = true
                r.status = "CHANGED"
            end
        end
        counts[r.status] = counts[r.status] + 1
        results[#results + 1] = r
    end

    if created and ChatFrame1 and FCF_SelectDockFrame then FCF_SelectDockFrame(ChatFrame1) end
    return results, counts
end

local function PrintReport(cvarResults, cvarCounts, keybindResults, keybindCounts, unbindResults, unbindCounts, barResults, barCounts, chatResults, chatCounts, dryRun)
    local counts = {
        CHANGED = cvarCounts.CHANGED + keybindCounts.CHANGED + unbindCounts.CHANGED + barCounts.CHANGED + chatCounts.CHANGED,
        UNCHANGED = cvarCounts.UNCHANGED + keybindCounts.UNCHANGED + unbindCounts.UNCHANGED + barCounts.UNCHANGED + chatCounts.UNCHANGED,
        FAILED = cvarCounts.FAILED + keybindCounts.FAILED + unbindCounts.FAILED + barCounts.FAILED + chatCounts.FAILED,
    }

    Print(dryRun and "bulldoze (dry run)" or "bulldoze")
    Print("  Changed   " .. counts.CHANGED)
    Print("  Unchanged " .. counts.UNCHANGED)
    Print("  Failed    " .. counts.FAILED)

    for _, r in ipairs(cvarResults) do
        if r.status == "CHANGED" then
            local afterVal = r.after
        if r.label == "Chat Timestamps (24h HH:MM:SS)" and afterVal:sub(-1) == " " then
            afterVal = afterVal .. "[SPACE]"
        end
        Print(string.format("  CHANGED  %s: %s -> %s", r.label, ToStr(r.before), ToStr(afterVal)))
        end
    end
    for _, r in ipairs(keybindResults) do
        if r.status == "CHANGED" then
            Print(string.format("  CHANGED  %s: bound to %s", r.label, r.key))
        end
    end
    for _, r in ipairs(unbindResults) do
        if r.status == "CHANGED" then
            Print(string.format("  CHANGED  %s", r.label))
        end
    end
    for _, r in ipairs(barResults) do
        if r.status == "CHANGED" then
            Print(string.format("  CHANGED  %s", r.label))
        end
    end
    for _, r in ipairs(chatResults) do
        if r.status == "CHANGED" then
            Print(string.format("  CHANGED  %s", r.label))
        end
    end
    for _, r in ipairs(cvarResults) do
        if r.status == "FAILED" then
            Print(string.format("  FAILED   %s: %s", r.label, r.reason or "?"))
        end
    end
    for _, r in ipairs(barResults) do
        if r.status == "FAILED" then
            Print(string.format("  FAILED   %s: %s", r.label, r.reason or "?"))
        end
    end
    for _, r in ipairs(keybindResults) do
        if r.status == "FAILED" then
            Print(string.format("  FAILED   %s: %s", r.label, r.reason or "?"))
        end
    end
    for _, r in ipairs(unbindResults) do
        if r.status == "FAILED" then
            Print(string.format("  FAILED   %s: %s", r.label, r.reason or "?"))
        end
    end
    for _, r in ipairs(chatResults) do
        if r.status == "FAILED" then
            Print(string.format("  FAILED   %s: %s", r.label, r.reason or "?"))
        end
    end
    if not dryRun then
        for _, r in ipairs(chatResults) do
            if r.status == "CHANGED" then
                Print(CHAT_RELOAD_HINT)
                break
            end
        end
    end
end

local function RunBulldoze(dryRun)
    local cvarResults, cvarCounts = EvaluateCVars(dryRun)
    local keybindResults, keybindCounts = EvaluateKeybinds(dryRun)
    local unbindResults, unbindCounts = EvaluateUnbinds(dryRun)
    local barResults, barCounts = EvaluateActionBars(dryRun)
    local chatResults, chatCounts = EvaluateChatTabs(dryRun)
    PrintReport(cvarResults, cvarCounts, keybindResults, keybindCounts, unbindResults, unbindCounts, barResults, barCounts, chatResults, chatCounts, dryRun)
end

-- ============
-- /cull bulldoze subcommand
-- ============
local function PrintBulldozeHelp()
    Print("Usage: /cull bulldoze --dry - preview changes without applying")
    Print("       /cull bulldoze --force - apply all settings")
end

local function HandleBulldoze(args)
    if args["--force"] then
        RunBulldoze(false)
    elseif args["--dry"] then
        RunBulldoze(true)
    else
        PrintBulldozeHelp()
    end
end

-- ============
-- /cull command dispatcher (new; other subcommands register into CullCommands)
-- ============
CullCommands = CullCommands or {}
CullCommands["bulldoze"] = HandleBulldoze
CullCommandUsage = CullCommandUsage or {}
CullCommandUsage["bulldoze"] = "--dry to preview, --force to apply a curated set of CVar defaults"

SLASH_CULL1 = "/cull"
SlashCmdList["CULL"] = function(msg)
    local words = {}
    for word in tostring(msg or ""):gmatch("%S+") do
        table.insert(words, word)
    end

    local handler = words[1] and CullCommands[words[1]:lower()]
    if not handler then
        Print("Usage: /cull <command> [options]")
        local names = {}
        for name in pairs(CullCommandUsage) do names[#names + 1] = name end
        table.sort(names)
        for _, name in ipairs(names) do
            Print("  " .. name .. " " .. CullCommandUsage[name])
        end
        return
    end

    local args = {}
    for i = 2, #words do
        args[words[i]:lower()] = true
    end
    handler(args, words, tostring(msg or ""))
end

-- ============
-- Feature Registry
-- ============
table.insert(CullFeatures, { module = "Bulldoze", label = "/cull bulldoze", description = "Applies a curated set of CVar and keybind defaults (combo points, names, camera, targeting, loot, cooldown manager, portraits, raid/arena frames, audio, chat, item comparison, mature language filter, interact/autorun/zoom/utility/action bar keybinds, key and action page unbinds, and the Loot, Whispers and Trade chat tabs) on demand via --dry or --force" })
-- GENERATED, edit src/modules/bulldoze.lua
