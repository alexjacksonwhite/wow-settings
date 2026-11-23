

local DF = DandersFrames
local GUI = DF and DF.GUI
if not GUI then return end
local UFO = GUI.UnitFrameOptions
local TL = DF.TestLabels
if not (UFO and TL) then return end
local L = DF.L

local ipairs, pairs, type, next = ipairs, pairs, type, next






















local SOURCE_ID = "units"


local C_BARS  = { 0.45, 0.80, 0.74 }
local C_ICONS = { 0.93, 0.85, 0.45 }









local function icon(field, title)
    return { kind = "icons", sections = { [title] = "icons_" .. field } }
end

UFO.LABEL_KINDS = {

    buff = { kind = "buffs" },
    debuff = { kind = "debuffs" },
    defensive = { kind = "defensive" },
    ad = { kind = "auradesigner" },
    role = icon("roleIcon", "Role Icon"),
    leader = icon("leaderIcon", "Leader Icon"),
    raidTarget = icon("raidTargetIcon", "Target Marker Icon"),
    readyCheck = icon("readyCheckIcon", "Ready Check Icon"),
    ping = icon("pingIcon", "Ping Icon"),
    summon = icon("summonIcon", "Summon Icon"),
    resurrection = icon("resurrectionIcon", "Resurrection Icon"),
    phased = icon("phasedIcon", "Phased Icon"),
    afk = icon("afkIcon", "AFK Icon"),
    vehicle = icon("vehicleIcon", "Vehicle Icon"),
    raidRole = icon("raidRoleIcon", "Raid Role Icon (MT/MA)"),
    bgCarrier = icon("bgCarrierIcon", "BG Carrier Icon"),
    combat = icon("combatIcon", "Combat Icon"),
    text = { kind = "text" },
    absorb = { kind = "absorbs", sections = { ["Absorb Shield"] = "absorbs_shield" } },
    healabsorb = { kind = "absorbs", sections = { ["Heal Absorb"] = "absorbs_healabsorb" } },
    healpred = { kind = "healpred" },
    missinghealth = { kind = "health", sections = { ["Missing Health"] = "health_missing" } },
    power = { kind = "resource" },
    health = { kind = "health" },
    dispel = { kind = "dispel", sections = { ["Dispel Symbol"] = "dispel_symbol" } },
    frame = { kind = "frame" },

    ufPortrait = { kind = "portrait" },
    ufCastBar = { kind = "castbar" },
    ufClassPower = { kind = "classpower" },
    ufResting = { kind = "unitIcons", sections = { ["Resting Icon"] = "resting_icon" } },
    ufPvP = { kind = "unitIcons", sections = { ["PvP Icon"] = "pvp_icon" } },
    ufClassification = { kind = "unitIcons", sections = { ["Elite / Rare"] = "elite_rare" } },
    ufDragon = { kind = "unitIcons", sections = { ["Elite Dragon"] = "class_decorations" } },
    ufClassBorder = { kind = "unitIcons", sections = { ["Classification Border"] = "class_decorations" } },
}





local function Data() return UFO.data or DF.UnitFramePageData end

local function PageRec(kind)
    local rec = UFO.pageByKind and UFO.pageByKind[kind]
    if rec then return rec end
    for _, r in ipairs(Data() and Data().pages or {}) do
        if r.kind == kind then return r end
    end
end

local function PageId(unit, kind)
    local pages = UFO.pagesByUnit and UFO.pagesByUnit[unit]
    if pages and next(pages) ~= nil then return pages[kind] end
    local rec = PageRec(kind)
    if rec and not rec.later and rec.units and rec.units[unit] then return UFO.PageName(unit, kind) end
end




function UFO.LabelTarget(unit, key, section)
    local e = UFO.LABEL_KINDS[key]
    if not (e and unit) then return nil end
    local page = PageId(unit, e.kind)
    if not page then return nil end
    local out
    if section and e.sections then
        local rec = PageRec(e.kind)
        for lkey, card in pairs(e.sections) do
            if L[lkey] == section and rec and UFO.CardAllowed(rec, unit, card) then out = section end
        end
    end
    return page, out
end



function UFO.LabelCrumb(unit, key)
    local e = UFO.LABEL_KINDS[key]
    local rec = e and PageRec(e.kind)
    if not (rec and unit) then return nil end
    return UFO.UnitLabel(unit) .. " > " .. L[rec.title]
end








local function text(key) return function() return L[key] end end

local function crumbOf(kind)
    return function()
        local rec = PageRec(kind)
        if not rec then return "" end
        for _, cat in ipairs(Data() and Data().categories or {}) do
            if cat.id == rec.category then return L[cat.label] .. " > " .. L[rec.title] end
        end
        return L[rec.title]
    end
end

local function icons(f) return type(f.dfUFIcons) == "table" and f.dfUFIcons or nil end

UFO.LABEL_TARGETS = {
    { key = "ufPortrait", color = C_BARS, kind = "portrait", label = text("Portrait"),
      find = function(f, add) add(f.dfUFPortrait) end },
    { key = "ufCastBar", color = C_BARS, kind = "castbar", label = text("Cast Bar"),
      find = function(f, add) add(f.dfUFCastBar) end },
    { key = "ufClassPower", color = C_BARS, kind = "classpower", label = text("Class Power"),
      find = function(f, add) add(f.dfUFClassPower) end },
    { key = "ufResting", color = C_ICONS, kind = "unitIcons", label = text("Resting Icon"),
      section = text("Resting Icon"),
      find = function(f, add) local i = icons(f); if i then add(i.resting) end end },
    { key = "ufPvP", color = C_ICONS, kind = "unitIcons", label = text("PvP Icon"),
      section = text("PvP Icon"),
      find = function(f, add) local i = icons(f); if i then add(i.pvp) end end },
    { key = "ufClassification", color = C_ICONS, kind = "unitIcons", label = text("Elite / Rare"),
      section = text("Elite / Rare"),
      find = function(f, add) local i = icons(f); if i then add(i.classification) end end },


    { key = "ufDragon", color = C_ICONS, kind = "unitIcons", label = text("Elite Dragon"),
      section = text("Elite Dragon"),
      find = function(f, add)
          local d = icons(f) and icons(f).dragon
          if type(d) ~= "table" or type(d.tex) ~= "table" then return end
          for _, side in ipairs({ "RIGHT", "LEFT" }) do
              local pieces = d.tex[side]
              if type(pieces) == "table" then
                  for _, piece in ipairs({ "TOP", "BOTTOM" }) do add(pieces[piece]) end
              end
          end
      end },


    { key = "ufClassBorder", color = C_ICONS, kind = "unitIcons", label = text("Classification Border"),
      section = text("Classification Border"),
      find = function(f, add)
          local b = icons(f) and icons(f).classBorder
          if type(b) ~= "table" or type(b.edges) ~= "table" then return end
          for _, side in ipairs({ "top", "bottom", "left", "right" }) do add(b.edges[side]) end
      end },
}

for _, t in ipairs(UFO.LABEL_TARGETS) do
    t.page = UFO.PageName("player", t.kind)
    t.crumb = crumbOf(t.kind)
    TL:RegisterTarget(t)
end




local function UF() return DF.UnitFrames end

local function Preview()
    local uf = UF()
    return uf and uf.Preview or nil
end


local function EachPreview(fn)
    local uf = UF()
    local P = uf and uf.Preview
    if P and type(P.frames) == "table" then
        for _, unit in ipairs(uf.SPAWNED_UNITS or {}) do
            local f = P.frames[unit]
            if f then fn(f) end
        end
    end
    local B = uf and uf.Boss
    if B and type(B.preview) == "table" then
        for i = 1, (uf.BOSS_COUNT or 8) do
            local f = B.preview[i]
            if f then fn(f) end
        end
    end
end

local function Wants()
    local P = Preview()
    if not (P and P.shown and P.IsTestMode and P:IsTestMode()) then return false end
    return P:TestOn("testShowLabels")
end

local function UnitOf(frame) return frame and frame.dfUFUnit end




local function Open(frame, target, section)
    local page, sec = UFO.LabelTarget(UnitOf(frame), target.key, section)
    if not page then return end
    if not (DF.GUIFrame and DF.GUIFrame:IsShown()) then
        if DF.ToggleGUI then DF:ToggleGUI() end
    end
    if not (DF.GUIFrame and DF.GUIFrame:IsShown()) then return end
    if GUI.LinkToSetting then
        GUI:LinkToSetting({
            page = page,
            section = sec,
            flash = sec and { fill = false, border = true } or false,
        })
    elseif GUI.SelectTab then
        GUI.SelectTab(page)
    end
end

TL:RegisterFrameSource({
    id = SOURCE_ID,
    each = EachPreview,
    wants = Wants,
    open = Open,
    accepts = function(frame, target)
        return UFO.LabelTarget(UnitOf(frame), target.key) ~= nil
    end,
    crumb = function(frame, target)
        return UFO.LabelCrumb(UnitOf(frame), target.key)
    end,
})









local pending = false
local function Relabel()
    if pending or not DF.UpdateTestLabels then return end
    pending = true
    C_Timer.After(0, function()
        pending = false
        if DF.UpdateTestLabels then DF:UpdateTestLabels() end
    end)
end

local function Hook()
    local uf = UF()
    local P = uf and uf.Preview
    if not P or UFO._labelsHooked or not hooksecurefunc then return end
    UFO._labelsHooked = true
    for _, name in ipairs({ "Show", "Hide", "Refresh" }) do
        if type(P[name]) == "function" then hooksecurefunc(P, name, Relabel) end
    end
    local B = uf.Boss
    if B and type(B.PreviewRefresh) == "function" then hooksecurefunc(B, "PreviewRefresh", Relabel) end
end
Hook()
