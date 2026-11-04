local _, ns = ...

-- Text for the window, the options and the sidebar. English only for now; the
-- games add their own strings through ns.AddStrings, and any key that is
-- missing shows as itself.

local english = {}

function ns.AddStrings(language, values)
    if language ~= "enUS" then return end
    for key, text in pairs(values) do english[key] = text end
end

ns.language = "enUS"
ns.L = setmetatable({}, { __index = function(_, key) return english[key] or key end })

function ns.SetLanguage() ns.language = "enUS" end

ns.AddStrings("enUS", {
    TITLE = "Frugal's Flight Minigames",
    VERSION = "Version %s",
    VERSION_NEWER = "Version %s  |cff40ff40(%s is out)|r",
    DATE_FORMAT = "%m/%d/%y",

    -- window and hub
    MAIN_MENU = "Main Menu",
    MENU_TITLE = "Flight Minigames",
    TIP_LINE = "|cffffd100Tip:|r %s",
    OPTIONS = "Options",
    PAUSE = "Pause",
    FAST_FORWARD = "Fast-forward",
    FAST_FORWARD_TIP = "Hold to speed up moving pegs",
    SCALE = "Scale",
    SCALE_TIP = "Window size: %d%%",
    SCALE_HINT = "Click for bigger, right-click for smaller.",
    SCALE_HINT_MENU = "Click to pick a size.",
    SIDEBAR_HIDE = "Hide the sidebar",
    SIDEBAR_SHOW = "Show the sidebar",
    HUB_FLIGHT_TAG = "Opens on flights",

    -- game screens
    GAME_OVER = "Game Over",
    BACK = "Back",
    MENU = "Menu",
    NEW_GAME = "New Game",
    RESUME = "Resume",
    AGAIN = "Play Again",
    PAUSED = "Paused",
    LANDED = "You have landed!",
    NEW_RECORD = "New record!",
    HOW_TO_PLAY = "How to play",
    CONTROLS = "Controls",
    DIFFICULTY = "Difficulty",
    NORMAL = "Normal",

    -- sidebar and scores
    SCORE = "Score",
    BEST = "Best %s",
    HIGHSCORES = "High scores",
    NO_SCORES = "No scores yet. Go set one!",
    GUILD_SCORES = "Guild records",

    -- the Wardrobe's tiers (item quality) and name colours (Core/Cosmetics.lua)
    QUALITY_POOR = "Poor",
    QUALITY_COMMON = "Common",
    QUALITY_UNCOMMON = "Uncommon",
    QUALITY_RARE = "Rare",
    QUALITY_EPIC = "Epic",
    QUALITY_LEGENDARY = "Legendary",
    QUALITY_SHINY = "Shining",
    NAME_POOR = "Poor",
    NAME_COMMON = "Common",
    NAME_UNCOMMON = "Uncommon",
    NAME_RARE = "Rare",
    NAME_EPIC = "Epic",
    NAME_LEGENDARY = "Legendary",
    NAME_SHINY = "Golden",
    GUILD_TOP3 = "Top 3",
    NO_GUILD = "Join a guild to compare records.",
    NO_GUILD_SCORES = "No guild records yet.",
    GUILD_SHARE_OFF = "Guild sharing is off (see Options).",

    -- flights
    FLIGHT_TO = "Flying to %s",
    IN_FLIGHT = "In flight",
    FLIGHT_LEFT = "%s left",
    FLIGHT_MEASURING = "measuring...",
    FLIGHT_OFF = "Nothing",
    FLIGHT_HUB = "Game selection",

    -- options
    OPT_GENERAL = "General",
    OPT_SCALE = "Window size",
    OPT_SCALE_TIP = "How big the window is.",
    OPT_SECTION_SOUND = "Sound",
    OPT_MUTE = "Mute games",
    OPT_MUTE_TIP = "Silences all game and window sounds.",
    STARTUP_MSG = "type /games to play.",
    OPT_PLAY_IN_COMBAT = "Keep playing in combat",
    OPT_PLAY_IN_COMBAT_TIP = "The window stays open when combat starts and can be opened during it, and the game keeps running. Left clicks on the window don't reach what's behind it, so keep it clear of anything you click in a fight. Duels and Group Rolls still can't start in combat.",
    COMBAT_NOT_NOW = "Not during combat.",
    OPT_STARTUP = "Startup message",
    OPT_STARTUP_TIP = "Shows a line in chat when you log in, reminding you to type /games.",
    OPT_MINIMAP = "Minimap button",
    OPT_MINIMAP_TIP = "A button at the minimap that opens the games.",
    OPT_SECTION_FLIGHTS = "Flights",
    OPT_FLIGHT_GAME = "Open on flights",
    OPT_SLASH_GAME = "Open on /games",
    OPT_SLASH_GAME_TIP = "What /games (and the minimap button) opens.",
    SLASH_LAST = "Where you left off",
    OPT_FLIGHT_GAME_TIP = "What opens when you board a flight path.",
    OPT_FLIGHT_TIME = "Show flight time",
    OPT_FLIGHT_TIME_TIP = "Your destination and the time left, under the window. It gets closer to the truth with every flight you take.",
    OPT_SECTION_GUILD = "Guild",
    OPT_GUILD_SHARE = "Share scores with my guild",
    OPT_GUILD_SHARE_TIP = "Your best scores go to guildmates who run this addon, and theirs come to you, as hidden addon messages. Nothing is ever posted in chat.",
    OPT_SECTION_HISTORY = "Starting over",
    OPT_CLEAR_HISTORY = "Clear history",
    OPT_CLEAR_HISTORY_BUTTON = "Clear history",
    OPT_CLEAR_HISTORY_TIP = "Erases your Peg'gul and GemWaves high scores (guild list too) and GemWaves medals. Unlocked towers and maps stay. You will be asked first.",
    OPT_CLEAR_PROGRESS = "Clear progress",
    OPT_CLEAR_PROGRESS_BUTTON = "Clear progress",
    OPT_CLEAR_COGS = "Clear Peg'gul cogs",
    OPT_CLEAR_COGS_BUTTON = "Clear cogs",
    OPT_CLEAR_COGS_TIP = "This will wipe your Peg'gul cog amount.",
    OPT_CLEAR_UNLOCKS = "Clear Peg'gul unlocks",
    OPT_CLEAR_UNLOCKS_BUTTON = "Clear Peg'gul unlocks",
    OPT_CLEAR_UNLOCKS_TIP = "This will wipe your Peg'gul wardrobe unlocks.",
    OPT_CLEAR_PROGRESS_TIP ="Erases your GemWaves experience, unlocked towers and maps. High scores and medals stay. You will be asked first.",
})

-- A string of digits with separators: 1234567 -> 1,234,567.
local function Separated(digits)
    local head = #digits % 3
    local text = head > 0 and digits:sub(1, head) or ""
    for i = head + 1, #digits, 3 do
        text = text .. (text ~= "" and "," or "") .. digits:sub(i, i + 2)
    end
    return text
end

-- A number on screen. Exact below a million (or `shortFrom`), and past that three figures at most,
-- cut down and never rounded up: 1.23m, 12.3m, 123m, 1.65b, 4t, 103q, then powers of ten: 1.23e18.
-- ns.FullNumber gives the whole figure, for a hover. Doubles of any size are safe here: integer
-- format codes and tostring both break on big ones.
local SHORT = { { 1e15, "q" }, { 1e12, "t" }, { 1e9, "b" }, { 1e6, "m" }, { 1e3, "k" } }
local POWERS_FROM = 1e18
local function Figures(v, unit)
    local scale = v >= 100 and 1 or v >= 10 and 10 or 100
    local kept = math.floor(v * scale + 1e-6)       -- (1.23 * 100 falls a hair under 123)
    if kept % scale == 0 then return ("%.0f%s"):format(kept / scale, unit) end
    if scale == 10 or kept % 10 == 0 then return ("%.1f%s"):format(kept / scale, unit) end
    return ("%.2f%s"):format(kept / scale, unit)
end
function ns.FormatNumber(n, shortFrom)
    if n ~= n then return "0" end
    if n < 0 then return "-" .. ns.FormatNumber(-n, shortFrom) end
    if n == math.huge then return "inf" end
    if n >= POWERS_FROM then
        local power = math.floor(math.log10(n) + 1e-9)
        local v = n / 10 ^ power
        if v < 1 then v, power = v * 10, power - 1 elseif v >= 10 then v, power = v / 10, power + 1 end
        return Figures(v, ("e%.0f"):format(power))
    end
    if n >= (shortFrom or 1e6) then
        for _, unit in ipairs(SHORT) do
            if n >= unit[1] then return Figures(n / unit[1], unit[2]) end
        end
    end
    n = math.floor(n)
    if n < 1000 then return ("%.0f"):format(n) end
    if n < 1e6 then return ("%.0f,%03.0f"):format(math.floor(n / 1000), n % 1000) end
    return Separated(("%.0f"):format(n))
end

-- The whole figure, for a hover: 1,234,567,890. Past 2^53 a double no longer holds every digit, so
-- it shows the fifteen it can vouch for, then zeros, marked as near (~1,234,567,890,123,450,000);
-- past that it would only be a wall of zeros, so powers of ten (~1.23456e30).
local WHOLE_TO, ZEROS_TO = 2 ^ 53, 1e24
function ns.FullNumber(n)
    if n ~= n then return "0" end
    if n < 0 then return "-" .. ns.FullNumber(-n) end
    if n == math.huge then return "inf" end
    if n < WHOLE_TO then return Separated(("%.0f"):format(math.floor(n))) end
    local mantissa, tail, power = ("%.14e"):format(n):match("^(%d)%.(%d+)e%+?(%d+)$")
    power = tonumber(power)
    if not (mantissa and power) then return "~" .. ns.FormatNumber(n) end
    if n >= ZEROS_TO then return ("~%s.%se%.0f"):format(mantissa, tail:sub(1, 5), power) end
    local digits = mantissa .. tail
    return "~" .. Separated(digits .. ("0"):rep(power + 1 - #digits))
end

-- The full figure when `n` reads shortened (ns.FormatNumber with `shortFrom`), else nil.
function ns.FullIfShort(n, shortFrom)
    if type(n) ~= "number" or n ~= n or n == math.huge then return nil end
    if math.abs(n) < (shortFrom or 1e6) then return nil end
    return ns.FullNumber(n)
end

-- Seconds as m:ss.
function ns.FormatTime(seconds)
    seconds = math.max(0, math.floor(seconds + 0.5))
    return ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60)
end
