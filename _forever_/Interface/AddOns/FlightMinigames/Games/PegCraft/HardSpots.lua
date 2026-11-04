-- Generated: on each run board, the pieces
-- (x, y at the board's own size; moving ones where they start) that fewer than 6% of aims light
-- once most of the board is gone. Game.Buried keeps them from being legendary. Regenerate after
-- redrawing a board; a spot no piece sits on any more is ignored.
local _, ns = ...
ns.PegCraft.Game.HARD_SPOTS = {
    durotar = {},
    elwynn = { 238, 370 },
    barrens = {},
    westfall = {},
    stranglethorn = {},
    needles = {},
    tanaris = {},
    searing = {},
    ungoro = { 219, 475, 259, 475 },
    felwood = { 370, 474, 481, 119, 60, 123 },
    winterspring = {},
    steppes = { 80, 208, 447, 458, 331, 440 },
    silithus = { 430, 428 },
    plaguelands = { 385, 371, 315, 352 },
    naxxramas = { 46, 151, 51, 132, 472, 145, 114, 460 },
}
