local _, ns = ...
local L = ns.L

-- The list of options. The window's own Options view and the Esc > Options >
-- AddOns page are both built from it, so they always agree. Each game adds its
-- own entries through game:Options().
--
-- kinds: "section", "check", "choice" (choices() -> { {value, label}, ... }),
--        "range" (min, max, step, format), "button" (onClick).

local OptionList = {}
ns.Settings = OptionList

local VARIABLE_PREFIX = "FlightMinigames_"

local function confirm(popup) return function() ns.Popup(popup) end end

function OptionList.Definitions()
    local db, Window = ns.db, ns.Window
    local defs = {
        { kind = "section", label = "OPT_GENERAL" },
        { kind = "range", tbl = db, key = "scale", label = "OPT_SCALE", tip = "OPT_SCALE_TIP", default = 1.1,
            min = 0.4, max = 1.6, step = 0.1, onChange = function() Window:ApplyScale() end,
            -- the 1.1 stop reads as "100%"
            format = function(value) return ("%d%%"):format(value * 100 - 10 + 0.5) end },
        { kind = "choice", tbl = db, key = "slashGame", label = "OPT_SLASH_GAME", tip = "OPT_SLASH_GAME_TIP",
            default = "pegcraft",
            choices = function()
                local list = { { "last", L.SLASH_LAST }, { "hub", L.FLIGHT_HUB } }
                for _, id in ipairs(ns.Arcade.order) do
                    list[#list + 1] = { id, L[ns.Arcade.games[id].nameKey] }
                end
                return list
            end },
        { kind = "check", tbl = db, key = "playInCombat", label = "OPT_PLAY_IN_COMBAT", tip = "OPT_PLAY_IN_COMBAT_TIP", default = false },
        { kind = "check", tbl = db, key = "startupMessage", label = "OPT_STARTUP", tip = "OPT_STARTUP_TIP", default = true },
        { kind = "check", tbl = db, key = "minimapButton", label = "OPT_MINIMAP", tip = "OPT_MINIMAP_TIP", default = true,
            onChange = function() ns.UpdateMinimapButton() end },

        { kind = "section", label = "OPT_SECTION_SOUND" },
        { kind = "check", tbl = db, key = "mute", label = "OPT_MUTE", tip = "OPT_MUTE_TIP", default = false },

        { kind = "section", label = "OPT_SECTION_FLIGHTS" },
        { kind = "choice", tbl = db, key = "flightGame", label = "OPT_FLIGHT_GAME", tip = "OPT_FLIGHT_GAME_TIP",
            default = "pegcraft", onChange = function() Window:RefreshHub() end,
            choices = function()
                local list = { { "off", L.FLIGHT_OFF }, { "hub", L.FLIGHT_HUB } }
                for _, id in ipairs(ns.Arcade.order) do
                    list[#list + 1] = { id, L[ns.Arcade.games[id].nameKey] }
                end
                return list
            end },
        { kind = "check", tbl = db, key = "flightTime", label = "OPT_FLIGHT_TIME", tip = "OPT_FLIGHT_TIME_TIP", default = true },

        { kind = "section", label = "OPT_SECTION_GUILD" },
        { kind = "check", tbl = db, key = "guildShare", label = "OPT_GUILD_SHARE", tip = "OPT_GUILD_SHARE_TIP", default = true,
            onChange = function(on)
                if on and ns.Guild.Init then ns.Guild.Init() end
                Window:UpdateSidebar()
            end },

        { kind = "section", label = "OPT_SECTION_HISTORY" },
        { kind = "button", label = "OPT_CLEAR_HISTORY", button = "OPT_CLEAR_HISTORY_BUTTON", tip = "OPT_CLEAR_HISTORY_TIP",
            onClick = confirm("FRUGAL_FLIGHT_CLEAR_HISTORY") },
        { kind = "button", label = "OPT_CLEAR_PROGRESS", button = "OPT_CLEAR_PROGRESS_BUTTON", tip = "OPT_CLEAR_PROGRESS_TIP",
            onClick = confirm("FRUGAL_FLIGHT_CLEAR_PROGRESS") },
        { kind = "button", label = "OPT_CLEAR_COGS", button = "OPT_CLEAR_COGS_BUTTON", tip = "OPT_CLEAR_COGS_TIP",
            onClick = confirm("FRUGAL_FLIGHT_CLEAR_COGS") },
        { kind = "button", label = "OPT_CLEAR_UNLOCKS", button = "OPT_CLEAR_UNLOCKS_BUTTON", tip = "OPT_CLEAR_UNLOCKS_TIP",
            onClick = confirm("FRUGAL_FLIGHT_CLEAR_UNLOCKS") },
    }
    for _, id in ipairs(ns.Arcade.order) do
        local game = ns.Arcade.games[id]
        if game.Options then
            defs[#defs + 1] = { kind = "section", label = game.nameKey }
            for _, def in ipairs(game:Options()) do defs[#defs + 1] = def end
        end
    end
    return defs
end

-- Adds the options to the client's settings window (Esc > Options > AddOns).
function OptionList:Register()
    if not (Settings and Settings.RegisterVerticalLayoutCategory) then return end
    local category, layout = Settings.RegisterVerticalLayoutCategory(L.TITLE)
    local VarType = Settings.VarType
    local varTypes = { check = VarType.Boolean, choice = VarType.String, range = VarType.Number }

    for _, def in ipairs(OptionList.Definitions()) do
        if def.kind == "section" then
            layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L[def.label]))
        elseif def.kind == "button" then
            if CreateSettingsButtonInitializer then
                layout:AddInitializer(CreateSettingsButtonInitializer(L[def.label], L[def.button],
                    function() def.onClick() end, L[def.tip], true))
            end
        else
            local variable = VARIABLE_PREFIX .. def.key
            local setting = Settings.RegisterAddOnSetting(category, variable, def.key, def.tbl,
                varTypes[def.kind], L[def.label], def.default)
            if def.kind == "check" then
                Settings.CreateCheckbox(category, setting, L[def.tip])
            elseif def.kind == "choice" then
                Settings.CreateDropdown(category, setting, function()
                    local container = Settings.CreateControlTextContainer()
                    for _, choice in ipairs(def.choices()) do container:Add(choice[1], choice[2]) end
                    return container:GetData()
                end, L[def.tip])
            else
                local options = Settings.CreateSliderOptions(def.min, def.max, def.step)
                options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, def.format)
                Settings.CreateSlider(category, setting, options, L[def.tip])
            end
            if def.onChange then
                Settings.SetOnValueChangedCallback(variable, function(_, _, value) def.onChange(value) end)
            end
        end
    end

    Settings.RegisterAddOnCategory(category)
    self.category = category
end
