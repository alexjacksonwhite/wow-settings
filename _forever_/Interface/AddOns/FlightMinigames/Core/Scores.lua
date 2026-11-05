local _, ns = ...

-- Each game keeps a ranked list of results per bucket (a difficulty, a master):
-- ns.db.scores[game][bucket] = { { score = n, time = t, ... }, ... }, best first.

local Scores = {}
ns.Scores = Scores

Scores.MAX = 10

function Scores.List(gameId, bucket)
    local byGame = ns.db.scores[gameId]
    if not byGame then byGame = {}; ns.db.scores[gameId] = byGame end
    local list = byGame[bucket]
    if not list then list = {}; byGame[bucket] = list end
    return list
end

function Scores.Best(gameId, bucket)
    local top = Scores.List(gameId, bucket)[1]
    return top and top.score or 0
end

-- Files `entry` (a table with a score) into the ranking. Returns the place it
-- took, or nil if it did not make the list. A new first place goes to the guild,
-- unless `held` (the result may still be taken back; see Scores.Submit).
function Scores.Record(gameId, bucket, entry, held)
    if not (entry.score and entry.score > 0) then return nil end
    entry.time = entry.time or time()
    local list = Scores.List(gameId, bucket)
    local place = #list + 1
    for i, existing in ipairs(list) do
        if existing.score < entry.score then place = i; break end
    end
    if place > Scores.MAX then return nil end
    table.insert(list, place, entry)
    for i = #list, Scores.MAX + 1, -1 do list[i] = nil end
    if place == 1 and not held and ns.Guild then ns.Guild.Submit(gameId, bucket, entry.score) end
    return place
end

-- Sends a held first place to the guild once it stands.
function Scores.Submit(gameId, bucket, entry)
    if ns.Guild and Scores.List(gameId, bucket)[1] == entry then ns.Guild.Submit(gameId, bucket, entry.score) end
end
