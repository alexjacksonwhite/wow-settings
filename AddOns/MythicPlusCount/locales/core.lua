-- MythicPlusCount - Localization Core
-- Auto-detects client language. English keys are used as fallback.
-- All locale data stored in NS.LOCALE_DATA for runtime switching (dev mode).
local ADDON_NAME, NS = ...

local L = setmetatable({}, {
    __index = function(t, key)
        return key
    end
})
NS.L = L

-- Registry for all locale translations (populated by locale files)
NS.LOCALE_DATA = {}

-- Locale-aware default font for CJK/Cyrillic support
-- FRIZQT__.TTF lacks CJK glyphs; use the correct font per locale
local LOCALE_FONTS = {
    zhCN = "Fonts\\ARKai_T.TTF",
    zhTW = "Fonts\\bLEI00D.TTF",
    koKR = "Fonts\\2002.TTF",
    ruRU = "Fonts\\FRIZQT___CYR.TTF",
}
NS.DEFAULT_FONT = LOCALE_FONTS[GetLocale()] or "Fonts\\FRIZQT__.TTF"

-- Apply a locale's translations to L
-- Called once at init (from core.lua), can be called again for dev locale override
function NS.ApplyLocale(locale)
    locale = locale or GetLocale()
    -- Clear all existing translations (revert to English fallback via metatable)
    for k in pairs(L) do
        rawset(L, k, nil)
    end
    -- Apply the requested locale's data
    local data = NS.LOCALE_DATA[locale]
    if data then
        for k, v in pairs(data) do
            rawset(L, k, v)
        end
    end
    -- Update font for the locale
    NS.DEFAULT_FONT = LOCALE_FONTS[locale] or "Fonts\\FRIZQT__.TTF"
    NS.activeLocale = locale
end

-- Get list of available locales (for dev dropdown)
function NS.GetAvailableLocales()
    local list = { "enUS" }
    for locale in pairs(NS.LOCALE_DATA) do
        list[#list + 1] = locale
    end
    table.sort(list)
    return list
end
