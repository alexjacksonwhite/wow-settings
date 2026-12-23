local addonName, DF = ...


local CC = DF.ClickCast









CC.ACCENT = { r = 0.2, g = 0.8, b = 0.4 }


CC.MOUSE_BUTTONS = {
    "LeftButton",
    "RightButton", 
    "MiddleButton",
    "Button4",
    "Button5",
    "Button6",
    "Button7",
    "Button8",
    "Button9",
    "Button10",
    "Button11",
    "Button12",
    "Button13",
    "Button14",
    "Button15",
    "Button16",
    "Button17",
    "Button18",
    "Button19",
    "Button20",
    "Button21",
    "Button22",
    "Button23",
    "Button24",
    "Button25",
    "Button26",
    "Button27",
    "Button28",
    "Button29",
    "Button30",
    "Button31",
}


CC.BUTTON_DISPLAY_NAMES = {
    LeftButton = "Left Click",
    RightButton = "Right Click",
    MiddleButton = "Middle Click",
    Button4 = "Mouse 4",
    Button5 = "Mouse 5",
    Button6 = "Mouse 6",
    Button7 = "Mouse 7",
    Button8 = "Mouse 8",
    Button9 = "Mouse 9",
    Button10 = "Mouse 10",
    Button11 = "Mouse 11",
    Button12 = "Mouse 12",
    Button13 = "Mouse 13",
    Button14 = "Mouse 14",
    Button15 = "Mouse 15",
    Button16 = "Mouse 16",
    Button17 = "Mouse 17",
    Button18 = "Mouse 18",
    Button19 = "Mouse 19",
    Button20 = "Mouse 20",
    Button21 = "Mouse 21",
    Button22 = "Mouse 22",
    Button23 = "Mouse 23",
    Button24 = "Mouse 24",
    Button25 = "Mouse 25",
    Button26 = "Mouse 26",
    Button27 = "Mouse 27",
    Button28 = "Mouse 28",
    Button29 = "Mouse 29",
    Button30 = "Mouse 30",
    Button31 = "Mouse 31",
}


CC.SCROLL_BUTTONS = {
    "SCROLLUP",
    "SCROLLDOWN",
}

CC.SCROLL_DISPLAY_NAMES = {
    SCROLLUP = "Scroll Up",
    SCROLLDOWN = "Scroll Down",
}


CC.KEYBOARD_KEYS = {

    "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
    "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",

    "1", "2", "3", "4", "5", "6", "7", "8", "9", "0",

    "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12",

    "BACKQUOTE", "MINUS", "EQUALS", "BACKSPACE", "TAB",
    "LEFTBRACKET", "RIGHTBRACKET", "BACKSLASH", "SEMICOLON", "QUOTE",
    "COMMA", "PERIOD", "SLASH", "SPACE", "INSERT", "DELETE", "HOME", "END",
    "PAGEUP", "PAGEDOWN", "NUMPAD0", "NUMPAD1", "NUMPAD2", "NUMPAD3",
    "NUMPAD4", "NUMPAD5", "NUMPAD6", "NUMPAD7", "NUMPAD8", "NUMPAD9",
    "NUMPADDECIMAL", "NUMPADDIVIDE", "NUMPADMULTIPLY", "NUMPADMINUS", "NUMPADPLUS",
}

CC.KEY_DISPLAY_NAMES = {
    BACKQUOTE = "`",
    MINUS = "-",
    EQUALS = "=",
    BACKSPACE = "Backspace",
    TAB = "Tab",
    LEFTBRACKET = "[",
    RIGHTBRACKET = "]",
    BACKSLASH = "\\",
    SEMICOLON = ";",
    QUOTE = "'",
    COMMA = ",",
    PERIOD = ".",
    SLASH = "/",
    SPACE = "Space",
    INSERT = "Insert",
    DELETE = "Delete",
    HOME = "Home",
    END = "End",
    PAGEUP = "Page Up",
    PAGEDOWN = "Page Down",
    NUMPAD0 = "Num 0",
    NUMPAD1 = "Num 1",
    NUMPAD2 = "Num 2",
    NUMPAD3 = "Num 3",
    NUMPAD4 = "Num 4",
    NUMPAD5 = "Num 5",
    NUMPAD6 = "Num 6",
    NUMPAD7 = "Num 7",
    NUMPAD8 = "Num 8",
    NUMPAD9 = "Num 9",
    NUMPADDECIMAL = "Num .",
    NUMPADDIVIDE = "Num /",
    NUMPADMULTIPLY = "Num *",
    NUMPADMINUS = "Num -",
    NUMPADPLUS = "Num +",
}


CC.MODIFIERS = {
    "",
    "shift-",
    "ctrl-",
    "alt-",
    "meta-",
    "shift-ctrl-",
    "shift-alt-",
    "shift-meta-",
    "ctrl-alt-",
    "ctrl-meta-",
    "alt-meta-",
    "shift-ctrl-alt-",
    "shift-ctrl-meta-",
    "shift-alt-meta-",
    "ctrl-alt-meta-",
    "shift-ctrl-alt-meta-",
}


CC.ACTION_TYPES = {
    SPELL = "spell",
    MACRO = "macro",
    ITEM = "item",
    TARGET = "target",
    MENU = "menu",
    FOCUS = "focus",
    ASSIST = "assist",
}


CC.BIND_TYPES = {
    MOUSE = "mouse",
    KEY = "key",
    SCROLL = "scroll",
}









CC.RESURRECTION_SPELLS = {
    ["DRUID"] = {
        normal = { name = "Revive", id = 50769 },
        mass = { name = "Revitalize", id = 212040 },
        combat = { name = "Rebirth", id = 20484 },
    },
    ["PALADIN"] = {
        normal = { name = "Redemption", id = 7328 },
        mass = { name = "Absolution", id = 212056 },
        combat = { name = "Intercession", id = 391054 },
    },
    ["PRIEST"] = {
        normal = { name = "Resurrection", id = 2006 },
        mass = { name = "Mass Resurrection", id = 212036 },
        combat = nil,
    },
    ["SHAMAN"] = {
        normal = { name = "Ancestral Spirit", id = 2008 },
        mass = { name = "Ancestral Vision", id = 212048 },
        combat = nil,
    },
    ["MONK"] = {
        normal = { name = "Resuscitate", id = 115178 },
        mass = { name = "Reawaken", id = 212051 },
        combat = nil,
    },
    ["EVOKER"] = {
        normal = { name = "Return", id = 361227 },
        mass = { name = "Mass Return", id = 361178 },
        combat = nil,
    },
    ["DEATHKNIGHT"] = {
        normal = nil,
        mass = nil,
        combat = { name = "Raise Ally", id = 61999 },
    },
    ["WARLOCK"] = {
        normal = nil,
        mass = nil,
        combat = { name = "Soulstone", id = 20707 },
    },
}




if DF.IS_FOREVER then
    CC.RESURRECTION_SPELLS = {
        ["DRUID"] = {
            normal = { name = "Revive", id = 437138, ids = { 437138, 1237948, 1237949, 1237950, 1237951 } },
            combat = { name = "Rebirth", id = 20484, ids = { 20484, 20739, 20742, 20747, 20748 } },
        },
        ["PALADIN"] = {
            normal = { name = "Redemption", id = 7328, ids = { 7328, 10322, 10324, 20772, 20773 } },
        },
        ["PRIEST"] = {
            normal = { name = "Resurrection", id = 2006, ids = { 2006, 2010, 10880, 10881, 20770 } },
        },
        ["SHAMAN"] = {
            normal = { name = "Ancestral Spirit", id = 2008, ids = { 2008, 20609, 20610, 20776, 20777 } },
        },
    }
end



CC.RESURRECTION_SPELL_IDS = {}
for _, classData in pairs(CC.RESURRECTION_SPELLS) do
    for _, spellData in pairs(classData) do
        if type(spellData) == "table" then
            if spellData.id then
                CC.RESURRECTION_SPELL_IDS[spellData.id] = true
            end
            if spellData.ids then
                for _, rankId in ipairs(spellData.ids) do
                    CC.RESURRECTION_SPELL_IDS[rankId] = true
                end
            end
        end
    end
end

CC.RESURRECTION_SPELL_IDS[8342] = true
CC.RESURRECTION_SPELL_IDS[22999] = true
CC.RESURRECTION_SPELL_IDS[54732] = true


CC.SMART_RES_MODES = {
    DISABLED = "disabled",
    NORMAL = "normal",
    NORMAL_COMBAT = "normal+combat",
}





CC.EQUIPMENT_SLOTS = {
    { slot = 13, name = "Trinket 1", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Trinket" },
    { slot = 14, name = "Trinket 2", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Trinket" },
    { slot = 1,  name = "Head", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Head" },
    { slot = 2,  name = "Neck", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Neck" },
    { slot = 10, name = "Hands", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Hands" },
    { slot = 6,  name = "Waist", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Waist" },
    { slot = 15, name = "Back", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Chest" },
    { slot = 16, name = "Main Hand", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-MainHand" },
    { slot = 17, name = "Off Hand", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-SecondaryHand" },
}


CC.COMMON_CONSUMABLES = {
    { itemId = 5512, name = "Healthstone" },
}






local DEFAULT_BINDING = {
    enabled = true,
    bindType = "mouse",
    button = "LeftButton",
    key = nil,
    modifiers = "",
    actionType = "spell",
    spellId = nil,
    spellName = nil,
    macroText = nil,
    targetType = "all",

    fallback = {
        mouseover = false,
        target = false,
        selfCast = false,
        stopSpellTarget = false,
        alwaysCast = false,
    },


    loadCombat = nil,
}
CC.DEFAULT_BINDING = DEFAULT_BINDING


local DEFAULTS = {
    enabled = false,
    bindings = {},
    options = {
        castOnDown = true,
        viewLayout = "grid",
        viewSort = "sectioned",
        quickBindEnabled = true,
        smartResurrection = "disabled",
    },
}
CC.DEFAULTS = DEFAULTS


local DB_VERSION = 2
local DEFAULT_PROFILE_NAME = "Default"
CC.DB_VERSION = DB_VERSION
CC.DEFAULT_PROFILE_NAME = DEFAULT_PROFILE_NAME


local function GetDefaultProfileName()
    local _, className = UnitClass("player")
    if className then

        local displayName = className:sub(1,1):upper() .. className:sub(2):lower()
        return displayName .. " Default"
    end
    return "Default"
end
CC.GetDefaultProfileName = GetDefaultProfileName


local function IsDefaultProfile(profileName)
    if not profileName then return false end
    return profileName == GetDefaultProfileName() or profileName == "Default"
end
CC.IsDefaultProfile = IsDefaultProfile


local PROFILE_TEMPLATE = {


    _priorityHigherWinsV1 = true,
    bindings = {},
    customMacros = {},
    consumables = {},
    options = {
        enabled = true,
        castOnDown = true,
        viewLayout = "grid",
        viewSort = "sectioned",
        quickBindEnabled = true,
        smartResurrection = "disabled",
    },
}
CC.PROFILE_TEMPLATE = PROFILE_TEMPLATE


local GLOBAL_SETTINGS_TEMPLATE = {
    minimapIcon = { hide = false },
    autoCreateProfiles = true,
    disableWhileMounted = false,
    disableWhileFlying = false,
    targetOnCast = false,

}
CC.GLOBAL_SETTINGS_TEMPLATE = GLOBAL_SETTINGS_TEMPLATE


local DEFAULT_BINDING_SCOPE = "blizzard"
local DEFAULT_BINDING_COMBAT = "always"
local DEFAULT_TARGET_TYPE = "all"
CC.DEFAULT_BINDING_SCOPE = DEFAULT_BINDING_SCOPE
CC.DEFAULT_BINDING_COMBAT = DEFAULT_BINDING_COMBAT
CC.DEFAULT_TARGET_TYPE = DEFAULT_TARGET_TYPE


local TARGET_INFO = {
    all = {
        name = "Any Target",
        desc = "Works on both friendly and hostile targets",
    },
    friendly = {
        name = "Friendly Only",
        desc = "Only works on friendly targets (party, raid, NPCs)",
    },
    hostile = {
        name = "Hostile Only",
        desc = "Only works on hostile/enemy targets",
    },
}
CC.TARGET_INFO = TARGET_INFO


local SCOPE_INFO = {
    unitframes = {
        name = "Unit Frames Only",
        desc = "Works only on party/raid frames (not Target, Focus, etc.)",
    },
    blizzard = {
        name = "Unit Frames + Blizzard",
        desc = "Also works on Target, Focus, Pet, Boss, Arena frames",
    },
    onhover = {
        name = "On Hover",
        desc = "Keyboard: global @mouseover bind. Mouse: works on all frames with @mouseover.",
    },
    targetcast = {
        name = "Target Cast",
        desc = "Casts on your current target (ignores mouseover). Like a normal keybind.",
    },
}
CC.SCOPE_INFO = SCOPE_INFO


local FRAME_INFO = {
    dandersFrames = {
        name = "DandersFrames",
        desc = "Party and raid frames created by DandersFrames",
    },
    otherFrames = {
        name = "Other Frames",
        desc = "Blizzard's frames (player, target, focus, pet, boss, arena), other addons' unit frames, and nameplates",
    },
}
CC.FRAME_INFO = FRAME_INFO












local FRAME_SCOPE_FAMILIES = {
    { key = "group", members = { "party", "raid" } },
    { key = "unit",  members = { "player", "target", "targettarget", "focus", "focustarget", "pet", "boss" } },
}
CC.FRAME_SCOPE_FAMILIES = FRAME_SCOPE_FAMILIES


local FRAME_SCOPES = {}
for _, fam in ipairs(FRAME_SCOPE_FAMILIES) do
    for _, key in ipairs(fam.members) do FRAME_SCOPES[#FRAME_SCOPES + 1] = key end
end
CC.FRAME_SCOPES = FRAME_SCOPES


CC.FRAME_SCOPE_OTHER = "other"







local GLOBAL_CAPTURE_WARNING = " While enabled, the key is captured everywhere — it performs this binding instead of its normal action, even away from the frames."
local FALLBACK_INFO = {
    mouseover = {
        name = "Global",
        desc = "Cast on nameplates or characters in the world. Not needed for party/raid frames." .. GLOBAL_CAPTURE_WARNING,
    },
    target = {
        name = "Target",
        desc = "Cast on your current target if no frame or mouseover unit is found." .. GLOBAL_CAPTURE_WARNING,
    },
    selfCast = {
        name = "Self",
        desc = "Cast on yourself as a last resort if no other valid target is found." .. GLOBAL_CAPTURE_WARNING,
    },
    alwaysCast = {
        name = "Always Cast",
        desc = "If no rule above matches (hovering nothing, or an ineligible unit), cast anyway using the spell's normal targeting. Lets ground-targeted spells show their aiming circle when pressed in the open. If Self is also enabled, Self applies first." .. GLOBAL_CAPTURE_WARNING,
    },
    stopSpellTarget = {
        name = "Cancel Targeting",
        desc = "Adds /stopspelltarget to the macro which cancels the blue targeting hand after casting. Disable this for spells like Rescue that require a targeting phase to complete.",
    },
}
CC.FALLBACK_INFO = FALLBACK_INFO


local COMBAT_INFO = {
    always = {
        name = "Always",
        desc = "Active in and out of combat",
    },
    incombat = {
        name = "In Combat Only",
        desc = "Only works while in combat",
    },
    outofcombat = {
        name = "Out of Combat Only",
        desc = "Only works outside of combat",
    },
}
CC.COMBAT_INFO = COMBAT_INFO






local BLIZZARD_FRAMES = {
    "PlayerFrame",
    "TargetFrame",
    "TargetFrameToT",
    "FocusFrame",
    "FocusFrameToT",
    "PetFrame",
}
CC.BLIZZARD_FRAMES = BLIZZARD_FRAMES


local BLIZZARD_BOSS_FRAMES = {
    "Boss1TargetFrame",
    "Boss2TargetFrame",
    "Boss3TargetFrame",
    "Boss4TargetFrame",
    "Boss5TargetFrame",
}
CC.BLIZZARD_BOSS_FRAMES = BLIZZARD_BOSS_FRAMES


local BLIZZARD_ARENA_FRAMES = {
    "ArenaEnemyFrame1",
    "ArenaEnemyFrame2",
    "ArenaEnemyFrame3",
    "ArenaEnemyFrame4",
    "ArenaEnemyFrame5",
}
CC.BLIZZARD_ARENA_FRAMES = BLIZZARD_ARENA_FRAMES
















local BLIZZARD_SUPPRESSED_MODIFIERS = {
    "shift-", "ctrl-", "alt-",
    "shift-ctrl-", "shift-alt-", "ctrl-alt-", "shift-ctrl-alt-",
}
CC.BLIZZARD_SUPPRESSED_MODIFIERS = BLIZZARD_SUPPRESSED_MODIFIERS


