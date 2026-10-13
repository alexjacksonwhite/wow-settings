
PLATYNATOR_CONFIG = {
["Version"] = 1,
["CharacterSpecific"] = {
},
["Profiles"] = {
["DEFAULT"] = {
["stack_region_scale_y"] = 2.66,
["design_all"] = {
},
["simplified_assigned_fallback"] = "_name-only",
["not_in_combat_alpha"] = 1,
["simplified_nameplates"] = {
["minor"] = true,
["minion"] = true,
["instancesNormal"] = true,
},
["stacking_nameplates"] = {
["friend"] = false,
["enemy"] = true,
},
["obscured_combat_alpha"] = 0.4,
["aura_deduplicate"] = {
["DEATHKNIGHT"] = {
55078,
},
},
["blizzard_widget_scale"] = 1.2,
["show_friendly_in_instances_1"] = "name_only",
["not_target_alpha"] = 0.35,
["style"] = "_custom",
["click_region_scale_x"] = 2.83,
["simplified_scale"] = 0.54,
["stack_region_scale_x"] = 1,
["design_assignments"] = {
{
["scale"] = 1,
["simplified"] = false,
["criteria"] = {
"cannot-attack",
},
["style"] = "_name-only",
},
{
["scale"] = 1,
["simplified"] = true,
["criteria"] = {
"can-attack",
"class-minor",
},
["style"] = "_name-only",
},
{
["scale"] = 1,
["simplified"] = true,
["criteria"] = {
"can-attack",
"minion",
},
["style"] = "_name-only",
},
{
["scale"] = 1,
["simplified"] = true,
["criteria"] = {
"can-attack",
"loc-dungeon",
"class-normal",
},
["style"] = "_name-only",
},
{
["scale"] = 1,
["simplified"] = false,
["criteria"] = {
"can-attack",
},
["style"] = "_custom",
},
},
["mouseover_alpha"] = 1,
["closer_to_screen_edges"] = true,
["cast_scale"] = 1.4,
["instances_name_only_size"] = 2,
["nameplate_position"] = "top",
["designs_assigned"] = {
["enemySimplifiedCombat"] = "_hare_simplified",
["enemyPvPPlayer"] = "_deer",
["enemy"] = "_custom",
["friendCombat"] = "_deer",
["friendPvPPlayer"] = "_name-only",
["friend"] = "_name-only",
["enemySimplified"] = "_name-only",
["enemyCombat"] = "_deer",
},
["vertical_offset"] = 0,
["migration"] = 9,
["out_of_range_alpha"] = 1,
["designs_enabled"] = {
["pvpInstance"] = false,
["combat"] = false,
["pvpWorld"] = false,
},
["cast_interrupted_timeout"] = 0.3,
["target_scale"] = 1.6,
["apply_cvars"] = true,
["current_skin"] = "blizzard",
["show_nameplates_only_needed"] = false,
["global_scale"] = 1,
["designs"] = {
["_custom"] = {
["highlights"] = {
{
["scale"] = 1,
["layer"] = 0,
["asset"] = "Platy: Arrow Double",
["width"] = 1.33,
["kind"] = "target",
["height"] = 1.61,
["sliced"] = true,
["color"] = {
["a"] = 1,
["b"] = 0.7058823704719543,
["g"] = 0.874509871006012,
["r"] = 1,
},
["anchor"] = {
},
},
{
["color"] = {
["a"] = 1,
["r"] = 0.6941176652908325,
["g"] = 0.3725490272045136,
["b"] = 0.9215686917304992,
},
["layer"] = 0,
["asset"] = "Platy: 7px",
["width"] = 1.03,
["scale"] = 1,
["kind"] = "mouseover",
["anchor"] = {
},
["sliced"] = true,
["height"] = 1.2,
["includeTarget"] = true,
},
{
["color"] = {
["a"] = 1,
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["layer"] = 3,
["asset"] = "Platy: 7px",
["width"] = 1.01,
["autoColors"] = {
{
["colors"] = {
["cast"] = {
["a"] = 1,
["b"] = 0.1529411764705883,
["g"] = 0.09411764705882351,
["r"] = 1,
},
["channel"] = {
["a"] = 1,
["b"] = 1,
["g"] = 0.2627450980392157,
["r"] = 0.0392156862745098,
},
},
["kind"] = "importantCast",
},
},
["kind"] = "automatic",
["height"] = 1.05,
["sliced"] = true,
["scale"] = 1,
["anchor"] = {
"TOP",
0,
-8.5,
},
},
{
["color"] = {
["a"] = 1,
["b"] = 0,
["g"] = 0.5490196347236633,
["r"] = 0.6666666865348816,
},
["layer"] = 6,
["asset"] = "Platy: Glow",
["width"] = 0.78,
["scale"] = 1,
["anchor"] = {
},
["height"] = 0.74,
["kind"] = "mouseover",
["sliced"] = false,
["includeTarget"] = true,
},
},
["specialBars"] = {
},
["scale"] = 1,
["auras"] = {
{
["direction"] = "RIGHT",
["scale"] = 1,
["showSwipe"] = true,
["textScale"] = 1,
["limit"] = 6,
["anchor"] = {
"BOTTOMLEFT",
-63,
25,
},
["filters"] = {
["fromYou"] = true,
["important"] = true,
},
["showType"] = false,
["layer"] = 1,
["showCountdown"] = true,
["showTooltips"] = true,
["texts"] = {
["countdown"] = {
["visible"] = true,
["anchor"] = {
},
["color"] = {
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["scale"] = 1.17,
["showFractions"] = false,
},
["stacks"] = {
["scale"] = 0.92,
["anchor"] = {
"TOPRIGHT",
12,
-1,
},
["color"] = {
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["visible"] = true,
},
},
["showPandemic"] = true,
["height"] = 1,
["kind"] = "debuffs",
["padding"] = 0.1,
["sorting"] = {
["kind"] = "duration",
["reversed"] = false,
},
},
{
["direction"] = "LEFT",
["scale"] = 1,
["showSwipe"] = true,
["textScale"] = 1,
["limit"] = 30,
["anchor"] = {
"BOTTOMRIGHT",
61.5,
22,
},
["showStealable"] = false,
["filters"] = {
["enrage"] = false,
["dispellable"] = true,
["important"] = true,
["defensive"] = true,
["friendlyFromYou"] = true,
},
["showType"] = true,
["layer"] = 1,
["showCountdown"] = true,
["showTooltips"] = true,
["texts"] = {
["countdown"] = {
["visible"] = true,
["anchor"] = {
},
["color"] = {
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["scale"] = 1.17,
["showFractions"] = false,
},
["stacks"] = {
["scale"] = 0.92,
["anchor"] = {
"TOPRIGHT",
12,
-1,
},
["color"] = {
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["visible"] = true,
},
},
["height"] = 1,
["padding"] = 0.1,
["kind"] = "buffs",
["sorting"] = {
["kind"] = "duration",
["reversed"] = false,
},
},
{
["texts"] = {
["countdown"] = {
["visible"] = true,
["anchor"] = {
},
["color"] = {
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["scale"] = 1.17,
["showFractions"] = false,
},
["stacks"] = {
["scale"] = 0.92,
["anchor"] = {
"TOPRIGHT",
12,
-1,
},
["color"] = {
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["visible"] = true,
},
},
["direction"] = "RIGHT",
["scale"] = 1.5,
["kind"] = "crowdControl",
["showType"] = false,
["layer"] = 1,
["showCountdown"] = true,
["height"] = 1,
["showTooltips"] = true,
["textScale"] = 1,
["limit"] = 30,
["showSwipe"] = true,
["anchor"] = {
"RIGHT",
114,
0,
},
["padding"] = 0.1,
["sorting"] = {
["kind"] = "duration",
["reversed"] = false,
},
["filters"] = {
["fromYou"] = false,
},
},
},
["regions"] = {
["click"] = {
["width"] = 1,
["height"] = 2.73,
["kind"] = "click",
["anchor"] = {
"TOP",
0,
18.1,
},
["autoSized"] = true,
},
["stack"] = {
["width"] = 1.1,
["height"] = 3.28,
["kind"] = "stack",
["anchor"] = {
"TOP",
0,
22.37,
},
["autoSized"] = true,
},
},
["font"] = {
["outline"] = true,
["shadow"] = true,
["asset"] = "Roboto Condensed Bold",
["slug"] = true,
},
["version"] = 21,
["bars"] = {
{
["absorb"] = {
["color"] = {
["a"] = 1,
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["asset"] = "Platy: Absorb Wide",
},
["animate"] = true,
["scale"] = 1,
["layer"] = 1,
["border"] = {
["height"] = 1,
["color"] = {
["a"] = 1,
["r"] = 0.1607843190431595,
["g"] = 0.2431372702121735,
["b"] = 0.2274509966373444,
},
["asset"] = "Platy: 4px",
["width"] = 1,
},
["autoColors"] = {
{
["colors"] = {
["tapped"] = {
["r"] = 0.4313725490196079,
["g"] = 0.4313725490196079,
["b"] = 0.4313725490196079,
},
},
["kind"] = "tapped",
},
{
["tanksOnly"] = false,
["colors"] = {
["offtank"] = {
["r"] = 0.05882352941176471,
["g"] = 0.6666666666666666,
["b"] = 0.7843137254901961,
},
["transition"] = {
["r"] = 1,
["g"] = 0.6274509803921569,
["b"] = 0,
},
["safe"] = {
["r"] = 0.05882352941176471,
["g"] = 0.5882352941176471,
["b"] = 0.9019607843137256,
},
["warning"] = {
["b"] = 0,
["g"] = 0,
["r"] = 0.8,
},
},
["instancesOnly"] = false,
["useOffTankColor"] = true,
["kind"] = "threat",
["combatOnly"] = true,
["useSafeColor"] = false,
},
{
["colors"] = {
["neutral"] = {
["b"] = 0.2901960784313726,
["g"] = 0.9254901960784314,
["r"] = 1,
},
["hostile"] = {
["b"] = 0.3725490272045136,
["g"] = 0.4823529720306397,
["r"] = 1,
},
["friendly"] = {
["r"] = 0.8784313725490196,
["g"] = 1,
["b"] = 0,
},
},
["kind"] = "quest",
},
{
["enabled"] = {
["boss"] = true,
["melee"] = true,
["caster"] = true,
["trivial"] = true,
["miniboss"] = true,
},
["colors"] = {
["boss"] = {
["b"] = 0.9764706492424012,
["g"] = 1,
["r"] = 0,
},
["melee"] = {
["r"] = 0.9882352941176472,
["g"] = 0.9882352941176472,
["b"] = 0.9882352941176472,
},
["caster"] = {
["r"] = 0,
["g"] = 0.4549019607843137,
["b"] = 0.7372549019607844,
},
["trivial"] = {
["r"] = 0.6980392156862745,
["g"] = 0.5568627450980392,
["b"] = 0.3333333333333333,
},
["miniboss"] = {
["b"] = 0.615686297416687,
["g"] = 0,
["r"] = 0.4745098352432251,
},
},
["kind"] = "eliteType",
["applyCasterAlways"] = false,
["instancesOnly"] = true,
},
{
["colors"] = {
},
["kind"] = "classColors",
},
{
["colors"] = {
["neutral"] = {
["r"] = 1,
["g"] = 1,
["b"] = 0,
},
["friendly"] = {
["r"] = 0,
["g"] = 1,
["b"] = 0,
},
["hostile"] = {
["r"] = 1,
["g"] = 0,
["b"] = 0,
},
["unfriendly"] = {
["b"] = 0,
["g"] = 0.5058823529411764,
["r"] = 1,
},
},
["kind"] = "reaction",
},
},
["marker"] = {
["asset"] = "wide/glow",
},
["background"] = {
["color"] = {
["a"] = 1,
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["applyColor"] = true,
["asset"] = "Platy: Solid Grey",
},
["foreground"] = {
["asset"] = "Platy: Fade Bottom",
},
["kind"] = "health",
["anchor"] = {
},
["relativeTo"] = 0,
},
{
["scale"] = 1,
["layer"] = 2,
["border"] = {
["height"] = 1,
["color"] = {
["a"] = 1,
["r"] = 0.1607843190431595,
["g"] = 0.2431372702121735,
["b"] = 0.2274509966373444,
},
["asset"] = "Platy: 4px",
["width"] = 1,
},
["autoColors"] = {
{
["colors"] = {
["notReady"] = {
["r"] = 1,
["g"] = 0,
["b"] = 0,
},
["ready"] = {
["r"] = 0,
["g"] = 1,
["b"] = 0,
},
},
["kind"] = "interruptReady",
},
{
["colors"] = {
["uninterruptable"] = {
["r"] = 0.5137254901960784,
["g"] = 0.7529411764705882,
["b"] = 0.7647058823529411,
},
},
["kind"] = "uninterruptableCast",
},
{
["colors"] = {
["empowered"] = {
["b"] = 0.4,
["g"] = 0.7764705882352941,
["r"] = 0.0196078431372549,
},
["cast"] = {
["r"] = 0.9882352941176472,
["g"] = 0.5490196078431373,
["b"] = 0,
},
["interrupted"] = {
["r"] = 0.9882352941176472,
["g"] = 0.211764705882353,
["b"] = 0.8784313725490196,
},
["channel"] = {
["b"] = 0.3607843220233917,
["g"] = 0.7764706611633301,
["r"] = 0.5686274766921997,
},
},
["kind"] = "cast",
},
},
["marker"] = {
["asset"] = "wide/glow",
},
["background"] = {
["color"] = {
["a"] = 1,
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["applyColor"] = true,
["asset"] = "Platy: Solid Grey",
},
["anchor"] = {
"TOP",
0,
-9,
},
["kind"] = "cast",
["foreground"] = {
["asset"] = "Platy: Fade Bottom",
},
["interruptMarker"] = {
["color"] = {
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["asset"] = "wide/glow",
},
},
},
["markers"] = {
{
["scale"] = 0.5,
["anchor"] = {
"TOPLEFT",
-60,
-11.5,
},
["color"] = {
["r"] = 0.3921568627450981,
["g"] = 0.4823529411764706,
["b"] = 0.4980392156862745,
},
["layer"] = 3,
["asset"] = "normal/shield-soft",
["kind"] = "cannotInterrupt",
},
{
["openWorldOnly"] = true,
["scale"] = 0.8,
["layer"] = 3,
["color"] = {
["r"] = 1,
["g"] = 1,
["b"] = 1,
},
["kind"] = "elite",
["asset"] = "special/blizzard-elite-midnight",
["anchor"] = {
"LEFT",
-61,
0,
},
},
{
["scale"] = 1.5,
["anchor"] = {
"LEFT",
-109,
0,
},
["color"] = {
["r"] = 1,
["g"] = 1,
["b"] = 1,
},
["layer"] = 3,
["asset"] = "normal/blizzard-raid",
["kind"] = "raid",
},
{
["square"] = false,
["color"] = {
["r"] = 1,
["g"] = 1,
["b"] = 1,
},
["layer"] = 3,
["anchor"] = {
"TOPLEFT",
-74.5,
-9.5,
},
["kind"] = "castIcon",
["asset"] = "normal/cast-icon",
["scale"] = 1,
},
{
["scale"] = 0.84,
["layer"] = 3,
["includeElites"] = true,
["color"] = {
["r"] = 1,
["g"] = 1,
["b"] = 1,
},
["kind"] = "rare",
["asset"] = "normal/blizzard-rare-midnight",
["anchor"] = {
"BOTTOMRIGHT",
70.5,
0,
},
},
},
["texts"] = {
{
["showWhenWowDoes"] = false,
["truncate"] = false,
["align"] = "CENTER",
["layer"] = 2,
["maxWidth"] = 0.99,
["autoColors"] = {
},
["anchor"] = {
"BOTTOM",
0,
6,
},
["kind"] = "creatureName",
["color"] = {
["r"] = 1,
["g"] = 1,
["b"] = 1,
},
["scale"] = 1.1,
},
{
["truncate"] = false,
["scale"] = 1.15,
["layer"] = 2,
["formatMultiple"] = "%s (%s)",
["maxWidth"] = 0,
["showPercentSymbol"] = true,
["color"] = {
["r"] = 1,
["g"] = 1,
["b"] = 1,
},
["significantFigures"] = 0,
["anchor"] = {
},
["kind"] = "health",
["displayTypes"] = {
"absolute",
},
["align"] = "CENTER",
},
{
["showInterrupted"] = true,
["truncate"] = true,
["color"] = {
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["layer"] = 2,
["maxWidth"] = 0.5,
["colors"] = {
["npc"] = {
["neutral"] = {
["r"] = 1,
["g"] = 1,
["b"] = 0,
},
["tapped"] = {
["r"] = 0.4313725490196079,
["g"] = 0.4313725490196079,
["b"] = 0.4313725490196079,
},
["hostile"] = {
["r"] = 1,
["g"] = 0,
["b"] = 0,
},
["friendly"] = {
["r"] = 0,
["g"] = 1,
["b"] = 0,
},
},
},
["anchor"] = {
"TOPLEFT",
-49,
-12,
},
["kind"] = "castSpellName",
["align"] = "LEFT",
["scale"] = 0.93,
},
{
["truncate"] = true,
["color"] = {
["r"] = 1,
["g"] = 1,
["b"] = 1,
},
["layer"] = 2,
["maxWidth"] = 0.36,
["align"] = "RIGHT",
["anchor"] = {
"TOPRIGHT",
60,
-13,
},
["kind"] = "castInterrupter",
["scale"] = 0.89,
["applyClassColors"] = true,
},
{
["truncate"] = true,
["color"] = {
["b"] = 1,
["g"] = 1,
["r"] = 1,
},
["layer"] = 2,
["maxWidth"] = 0.4,
["align"] = "RIGHT",
["anchor"] = {
"TOPRIGHT",
60,
-13,
},
["kind"] = "castTarget",
["scale"] = 0.89,
["applyClassColors"] = true,
},
},
},
},
["obscured_alpha"] = 0.4,
["click_region_scale_y"] = 1,
["aura_filters"] = {
[0] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
["crowdControl"] = {
["include"] = {
},
["exclude"] = {
},
},
[1453] = {
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[252] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[105] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[270] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[267] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[250] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[254] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[260] = {
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[268] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[73] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[104] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[261] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[269] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[251] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
[71] = {
["debuffs"] = {
["include"] = {
},
["exclude"] = {
},
},
["buffs"] = {
["include"] = {
},
["exclude"] = {
},
},
},
},
["clickable_nameplates"] = {
["friend"] = true,
["enemy"] = true,
},
["cast_alpha"] = 1,
["show_nameplates"] = {
["friendlyMinion"] = false,
["friendlyMinionTotem"] = true,
["enemyMinionGuardian"] = true,
["friendlyNPC"] = true,
["enemy"] = true,
["friendlyMinionPet"] = true,
["enemyMinionPet"] = true,
["friendlyMinionGuardian"] = true,
["friendlyPlayer"] = true,
["enemyMinor"] = true,
["enemyMinion"] = true,
["enemyMinionTotem"] = true,
},
},
},
}
