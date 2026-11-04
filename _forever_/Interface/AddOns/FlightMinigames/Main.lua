local ADDON, ns = ...

-- Frugal's Flight Minigames: starting the games.
--
-- Settings, high scores and progress live in one saved table
-- (FrugalFlightMinigamesDB).

local L, Window, Flight, Media = ns.L, ns.Window, ns.Flight, ns.Media

local TITLE = "Frugal's Flight Minigames"
function ns.Print(msg)
    print("|cffffd100" .. TITLE .. ":|r " .. msg)
end

local function copy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = copy(x) end
    return t
end
ns.Copy = copy

local DEFAULTS = {
    enabled    = true,
    mute       = false,            -- silence every game and window sound
    flightGame = "pegcraft",       -- opened on a flight: a game id, "hub", or "off"
    slashGame  = "pegcraft",       -- opened by /games and the minimap button: a game id, "hub", or "last" (as it was left)
    flightTime = true,             -- the time-left plate under the window during a flight
    guildShare = true,             -- best scores to and from guildmates (hidden addon messages)
    startupMessage = true,         -- a line in chat at login: type /games
    playInCombat = false,          -- the window stays open, and opens, in combat
    minimapButton = true,        -- a minimap button that opens the games
    minimapAngle  = 215,           -- where it sits around the minimap, in degrees
    scale      = 1.1,
    language   = "auto",
    scores     = {},               -- [game][bucket] = { { score, time, ... } }, best first
    games      = {},               -- each game's own settings and progress
    flights    = {},               -- measured flight times, by route
    flightRate = {},
    guild      = {},               -- guildmates' bests: [game][bucket][name] = { score, time }
    cosmetics  = {},               -- the Wardrobe: Cogs, looks owned and worn (Core/Cosmetics.lua)
    pegPlayerModel = true,         -- Peg'gul: your own character under the cannon's dome (a Wardrobe toggle)
}

local DATA = { "scores", "games", "flights", "flightRate", "guild", "cosmetics" }

local function fill(dst, defaults)
    for k, v in pairs(defaults) do
        if dst[k] == nil then dst[k] = copy(v) end
    end
end

local function InitDB()
    if type(FrugalFlightMinigamesDB) ~= "table" then FrugalFlightMinigamesDB = {} end
    local db = FrugalFlightMinigamesDB
    fill(db, DEFAULTS)
    -- the minimap button is on for everyone once, whatever an older save says
    if not db.minimapOnDefault then db.minimapOnDefault = true; db.minimapButton = true end
    for _, k in ipairs(DATA) do
        if type(db[k]) ~= "table" then db[k] = {} end
    end
    ns.db = db
    return db
end

local events = CreateFrame("Frame")
local onTaxi = false

local function active() return ns.db and ns.db.enabled end

local function CheckTaxi()
    if not active() then return end
    local nowOnTaxi = UnitOnTaxi("player")
    if nowOnTaxi and not onTaxi then
        onTaxi = true
        Flight:Start()
        if not InCombatLockdown() or ns.db.playInCombat then Window:OpenForFlight() end
    elseif not nowOnTaxi and onTaxi then
        onTaxi = false
        Flight:Finish()
        Window:OnLanded()
    end
end

events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON then
        events:UnregisterEvent("ADDON_LOADED")
        InitDB()
        ns.SetLanguage(ns.db.language)
        -- the window waits until it is first opened (Window:Ensure)
        ns.SafeCall("Flight", Flight.Init, Flight)
    elseif event == "PLAYER_LOGIN" then
        ns.PlayerName()      -- read in the open, for later in combat
        if ns.db.startupMessage then ns.Print(L.STARTUP_MSG) end
        if ns.Settings then ns.SafeCall("Settings", ns.Settings.Register, ns.Settings) end
        if ns.db.enabled then ns.SafeCall("Guild", ns.Guild.Init) end
        ns.SafeCall("Cosmetics", ns.Cosmetics.Verify)
        ns.SafeCall("Cosmetics", ns.Cosmetics.RefundHeld)
        if ns.db.enabled then ns.SafeCall("Version", ns.Version.Init) end
        -- Peg'gul duels: listening for challenges
        if ns.db.enabled and ns.PegCraft.Duel then ns.SafeCall("Duel", ns.PegCraft.Duel.Init) end
        CheckTaxi()
    elseif event == "PLAYER_LOGOUT" then
        ns.SafeCall("Cosmetics", ns.Cosmetics.Reseal)
    elseif event == "PLAYER_REGEN_DISABLED" then
        if not ns.db.playInCombat and Window.frame and Window.frame:IsShown() then Window.frame:Hide() end
    elseif event == "PLAYER_REGEN_ENABLED" then
        Window.FlushMouseSetup()
    elseif event == "PLAYER_CONTROL_LOST" or event == "PLAYER_CONTROL_GAINED" then
        -- UnitOnTaxi flips slightly after the control events fire.
        C_Timer.After(0.5, CheckTaxi)
    end
end)
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_LOGOUT")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("PLAYER_CONTROL_LOST")
events:RegisterEvent("PLAYER_CONTROL_GAINED")

-- Two clean slates, each behind a confirmation:
--   history  -- high scores, medals and records, play counters
--   progress -- what has been earned and unlocked:
--               GemWaves's experience and maps, and any saved run
-- Each game clears its own part (game:ClearHistory / game:ClearProgress).
-- Choices (difficulty, master, options) survive both. Guildmates keep the
-- bests they were sent; those live on their side.
local function backToMenus(what)
    -- every game drops what it was playing and goes back to its menu, so
    -- nothing carries on with what was just cleared
    for _, game in pairs(ns.Arcade.games) do
        if game.overlay then
            ns.SafeCall(what, function()
                if game.ShowMenuBoard then game:ShowMenuBoard()
                elseif game.ShowMenu then game:ShowMenu()
                elseif game.ResetRun then game:ResetRun(); game.overlay:Show("menu") end
            end)
        end
    end
    if Window.RefreshHub then ns.SafeCall(what, Window.RefreshHub, Window) end
    if Window.UpdateSidebar then ns.SafeCall(what, Window.UpdateSidebar, Window) end
end

function ns.ClearHistory()
    if not ns.db then return end
    wipe(ns.db.scores)
    for _, game in pairs(ns.Arcade.games) do
        if game.ClearHistory then ns.SafeCall("ClearHistory", function() game:ClearHistory() end) end
    end
    backToMenus("ClearHistory")
    ns.Print("history cleared: high scores and medals. Your unlocks are kept.")
end

function ns.ClearProgress()
    if not ns.db then return end
    for _, game in pairs(ns.Arcade.games) do
        if game.ClearProgress then ns.SafeCall("ClearProgress", function() game:ClearProgress() end) end
    end
    backToMenus("ClearProgress")
    ns.Print("progress cleared: experience and unlocks. Your high scores are kept.")
end

function ns.ClearCogs()
    if not ns.db then return end
    ns.Cosmetics.ClearCogs()
    backToMenus("ClearCogs")
    ns.Print("Peg'gul cogs cleared.")
end

function ns.ClearUnlocks()
    if not ns.db then return end
    ns.Cosmetics.ClearUnlocks()
    backToMenus("ClearUnlocks")
    ns.Print("Peg'gul wardrobe unlocks cleared.")
end

-- In combat with the window allowed to stay open.
function ns.PlayingInCombat()
    return ns.db and ns.db.playInCombat and InCombatLockdown() or false
end

-- A line in the middle of the screen, for a thing refused.
function ns.Alert(text)
    if UIErrorsFrame and UIErrorsFrame.AddMessage then
        UIErrorsFrame:AddMessage(text, 1, 0.3, 0.2, 1)
    else
        ns.Print(text)
    end
end

-- Every popup of ours goes through here. None opens while playing in combat: Blizzard's popups
-- also ask about releasing, resurrecting and the like, and ours are not to share them mid-fight.
function ns.Popup(name, ...)
    if ns.PlayingInCombat() then ns.Alert(L.COMBAT_NOT_NOW); return end
    return StaticPopup_Show(name, ...)
end

-- The confirmations, shared by the games' Options view and the settings page.
local function Confirm(name, text, fn)
    StaticPopupDialogs[name] = {
        text = text,
        button1 = YES,
        button2 = NO,
        OnAccept = fn,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        showAlert = true,
        preferredIndex = 3,
    }
end
Confirm("FRUGAL_FLIGHT_CLEAR_HISTORY",
    "Clear your Flight Minigames history?\n\nAll your Peg'gul and GemWaves high scores (and the guild list) and GemWaves medals will be wiped. "
        .. "Unlocked towers and maps are kept. This cannot be undone.",
    function() ns.ClearHistory() end)
Confirm("FRUGAL_FLIGHT_CLEAR_PROGRESS",
    "Clear your Flight Minigames progress?\n\nGemWaves' "
        .. "experience, unlocked towers and maps (and any saved run) will be wiped. High scores and medals "
        .. "are kept. This cannot be undone.",
    function() ns.ClearProgress() end)
Confirm("FRUGAL_FLIGHT_CLEAR_COGS",
    "Clear your Peg'gul Cogs?\n\nYour Cog amount will be wiped. This cannot be undone.",
    function() ns.ClearCogs() end)
Confirm("FRUGAL_FLIGHT_CLEAR_UNLOCKS",
    "Clear your Peg'gul unlocks?\n\nYour Wardrobe unlocks will be wiped. This cannot be undone.",
    function() ns.ClearUnlocks() end)

-- Starting a new game over a saved run throws that run away: ask first. `start` runs on Yes.
StaticPopupDialogs["FRUGAL_FLIGHT_NEW_GAME"] = {
    text = "Start a new game?\n\nYour %s run in progress will be lost.",
    button1 = YES,
    button2 = NO,
    OnAccept = function(_, start) if start then start() end end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    showAlert = true,
    preferredIndex = 3,
}
-- Choosing another master over a saved run throws that run away: ask first. `change` runs on Yes.
StaticPopupDialogs["FRUGAL_FLIGHT_CHANGE_MASTER"] = {
    text = "Change class?\n\nYour %s run in progress belongs to its class and will be wiped.",
    button1 = YES,
    button2 = NO,
    OnAccept = function(_, change) if change then change() end end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    showAlert = true,
    preferredIndex = 3,
}
function ns.ConfirmChangeMaster(gameName, wipes, change)
    if wipes then
        ns.Popup("FRUGAL_FLIGHT_CHANGE_MASTER", gameName, nil, change)
    else
        change()
    end
end
function ns.ConfirmNewGame(gameName, hasSave, start)
    if hasSave then
        ns.Popup("FRUGAL_FLIGHT_NEW_GAME", gameName, nil, start)
    else
        start()
    end
end

-- Open or close the arcade, from the slash command or the settings page.
function ns.Toggle(gameId)
    if active() and InCombatLockdown() and not ns.db.playInCombat then
        ns.Print("not during combat. The option Keep playing in combat allows it.")
        return
    end
    if not (active() and Window:Ensure()) then
        ns.Print("the games are switched off. Turn them on in Esc > Options > AddOns > " .. TITLE .. ".")
        return
    end
    if gameId and ns.Arcade.games[gameId] then
        Window.frame:Show()
        Window:OpenGame(gameId)
    elseif not gameId and not Window.frame:IsShown() and ns.db.slashGame ~= "last" then
        -- opening: what the "Open on /games" option picks
        local choice = ns.db.slashGame
        Window.frame:Show()
        if ns.Arcade.games[choice] then Window:OpenGame(choice) else Window:OpenHub() end
    else
        Window:Toggle()
    end
end

-- other words /games takes for a game's id (its old name keeps working too)
local GAME_WORDS = { peggul = "pegcraft", ["peg'gul"] = "pegcraft" }

SLASH_FLIGHTMINIGAMES1 = "/flightgames"
SLASH_FLIGHTMINIGAMES2 = "/games"
SlashCmdList.FLIGHTMINIGAMES = function(input)
    local cmd = strtrim(input or ""):lower()
    if cmd == "options" or cmd == "config" then
        if ns.Settings and ns.Settings.category and Settings and Settings.OpenToCategory then
            Settings.OpenToCategory(ns.Settings.category:GetID())
        elseif active() and (not InCombatLockdown() or ns.db.playInCombat) and Window:Ensure() then
            -- no settings panel on this client: the window's own Options view has every setting
            Window.frame:Show()
            Window:OpenOptions()
        end
    else
        ns.Toggle(cmd ~= "" and (GAME_WORDS[cmd] or cmd) or nil)
    end
end
