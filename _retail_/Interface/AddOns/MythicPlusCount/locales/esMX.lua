-- MythicPlusCount - Spanish / Latin America (esMX)
-- Inherits most strings from esES with regional preferences
local ADDON_NAME, NS = ...

-- Start with esES as base, then override regional differences
NS.LOCALE_DATA["esMX"] = {}
local base = NS.LOCALE_DATA["esES"]
if base then
    for k, v in pairs(base) do
        NS.LOCALE_DATA["esMX"][k] = v
    end
end

-- Regional overrides (Latin American preferences)
local L = NS.LOCALE_DATA["esMX"]
L["Open settings panel"] = "Abrir panel de configuración"
L["Tooltip Settings"] = "Configuración de descripción emergente"
L["Add"] = "Agregar"
L["Settings Export / Import"] = "Exportar / Importar configuración"
L["Export your settings to share with friends, or import a settings string to apply someone else's setup."] = "Exporta tu configuración para compartir con amigos, o importa una cadena de configuración para aplicar la de otro jugador."
L["Export Settings"] = "Exportar configuración"
L["Import Settings"] = "Importar configuración"
L["Left-click: Settings"] = "Clic izquierdo: Configuración"
L["Not in M+. Left-click to open settings."] = "No estás en M+. Clic izquierdo para abrir configuración."
L["open settings panel"] = "abrir panel de configuración"
L["To add a custom mob: |cFFFFFFFF/mpc teach Mob Name COUNT|r"] = "Para agregar un mob: |cFFFFFFFF/mpc teach Nombre del Mob CANTIDAD|r"
L["Custom mob added: %s with %d forces"] = "Mob agregado: %s con %d fuerzas"
L["No settings string provided."] = "No se proporcionó cadena de configuración."
L["|cFFFF4444Invalid settings string.|r Must start with MPC1:"] = "|cFFFF4444Cadena de configuración inválida.|r Debe comenzar con MPC1:"
L["Settings imported successfully! Reload UI to apply."] = "¡Configuración importada con éxito! Recarga la interfaz para aplicar."
