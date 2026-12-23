-- ExplorersMap: where some pins really go. A pin sits at the middle of the piece of map its area
-- reveals, and for a few areas that is not where exploring counts it (a cave, a camp at one end).
-- Players' reports, by the zone's map (uiMapID) and the area's English name: { x, y } as the
-- game's coordinates show them (0-100). Add a line here to move a pin.

local _, ns = ...

ns.Data.spots = {
	[1412] = { ["The Venture Co. Mine"] = { 58, 53 } },       -- Mulgore
	[1440] = { ["The Howling Vale"] = { 53, 37.5 } },        -- Ashenvale: the cave
	[1447] = { ["Valormok"] = { 20, 52 } },                  -- Azshara
	[1434] = { ["Rebel Camp"] = { 38, 3 } },                 -- Stranglethorn Vale
}
