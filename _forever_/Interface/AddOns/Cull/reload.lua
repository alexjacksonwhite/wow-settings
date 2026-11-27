-- Cull/reload.lua
-- /rl: Blizzard's own ReloadUI is the handler, as ElvUI does it. A Cull wrapper that calls ReloadUI is blocked on forever.

SLASH_RL1 = "/rl"
SlashCmdList["RL"] = ReloadUI

table.insert(CullFeatures, { module = "Chat", label = "/rl", description = "Reload UI shortcut" })
-- GENERATED, edit src/modules/reload.lua
