

local DF = DandersFrames
local GUI = DF and DF.GUI
if not GUI then return end
local L = DF.L

local ipairs, pairs, type, tostring = ipairs, pairs, type, tostring
local format, tsort, concat = string.format, table.sort, table.concat
local CreateFrame = CreateFrame




























local UFO = {}
GUI.UnitFrameOptions = UFO

UFO.ADDON = "DandersFrames_UnitFrames"
UFO.MODULE = "units"

UFO.UNITS = { "player", "target", "targettarget", "focus", "focustarget", "pet", "boss" }








UFO.TABS = { "player", "target", "targettarget", "focus", "pet", "boss" }

UFO.TAB_OF = { focustarget = "focus" }
UFO.TAB_WIDTH = 58
UFO.MIN_WINDOW_WIDTH = 700
UFO.unit = "player"
UFO.pageMeta = {}
UFO.pagesByUnit = {}
UFO.pageByKind = {}
UFO.prefixes = {}

local ICONS = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"
local SEP = " \194\183 "

local function Never() return true end




function UFO.UnitLabel(unit)
    if unit == "player" then return L["Player"] end
    if unit == "target" then return L["Target"] end
    if unit == "targettarget" then return L["Target of Target"] end
    if unit == "focus" then return L["Focus"] end
    if unit == "focustarget" then return L["Focus Target"] end
    if unit == "pet" then return L["Pet"] end
    if unit == "boss" then return L["Boss"] end
    return tostring(unit)
end

function UFO.UnitShortLabel(unit)
    if unit == "targettarget" then return L["ToT"] end
    return UFO.UnitLabel(unit)
end

function UFO.UnitDeckLabel(unit)
    if unit == "player" then return L["PLAYER"] end
    if unit == "target" then return L["TARGET"] end
    if unit == "targettarget" then return L["TOT"] end
    if unit == "focus" then return L["FOCUS"] end
    if unit == "pet" then return L["PET"] end
    if unit == "boss" then return L["BOSS"] end
    return tostring(unit)
end

function UFO.IsUnit(unit)
    for _, u in ipairs(UFO.UNITS) do if u == unit then return true end end
    return false
end

function UFO.IsTab(id)
    for _, u in ipairs(UFO.TABS) do if u == id then return true end end
    return false
end


function UFO.TabOf(unit) return UFO.TAB_OF[unit] or unit end


local function MetaTab(m) return m and (m.tab or m.unit) or nil end


function UFO.EditedUnit()
    local m = UFO.pageMeta[GUI.CurrentPageName or ""]
    return (m and m.unit) or UFO.unit
end




local function AddOns() return C_AddOns or {} end

function UFO.IsInstalled()
    local A = AddOns()
    if A.DoesAddOnExist then return A.DoesAddOnExist(UFO.ADDON) and true or false end
    if A.GetAddOnInfo then
        local _, _, _, _, reason = A.GetAddOnInfo(UFO.ADDON)
        return reason ~= "MISSING"
    end
    return false
end

function UFO.IsLoaded()
    local A = AddOns()
    return A.IsAddOnLoaded and A.IsAddOnLoaded(UFO.ADDON) and true or false
end







function UFO.CharacterKey()
    local guid = UnitGUID and UnitGUID("player")
    if guid then return guid end
    return (UnitNameUnmodified and UnitNameUnmodified("player")) or (UnitName and UnitName("player"))
end



function UFO.IsEnabled()
    local A = AddOns()
    if A.GetAddOnEnableState then
        return (A.GetAddOnEnableState(UFO.ADDON, UFO.CharacterKey()) or 0) > 0
    end
    return UFO.IsLoaded()
end


function UFO.EnabledElsewhere()
    local A = AddOns()
    if UFO.IsEnabled() or not A.GetAddOnEnableState then return false end
    return (A.GetAddOnEnableState(UFO.ADDON, nil) or 0) > 0
end


UFO.LOADS_ANYWAY = { DEMAND_LOADED = true, DEP_DEMAND_LOADED = true }




function UFO.LoadFailure()
    if UFO.IsLoaded() or not UFO.IsEnabled() then return nil end
    local A = AddOns()
    if not A.IsAddOnLoadable then return nil end
    local loadable, reason = A.IsAddOnLoadable(UFO.ADDON, UFO.CharacterKey())
    if loadable or not reason or reason == "" or UFO.LOADS_ANYWAY[reason] then return nil end

    local text = _G["ADDON_" .. reason]
    if type(text) ~= "string" or text == "" then
        text = reason:gsub("_", " "):lower()
    end
    return text
end



function UFO.NotLoadedReason()
    if UFO.IsLoaded() then return nil end
    if not UFO.IsEnabled() then
        if UFO.EnabledElsewhere() then
            return L["Unit Frames is turned off for this character in the AddOns list."]
        end
        return nil
    end
    local failure = UFO.LoadFailure()
    if failure then return format(L["Unit Frames couldn't load: %s."], failure) end
    return L["Reload to finish turning on Unit Frames."]
end

function UFO.PromptReload(message)
    if not DF.ShowPopupAlert then return end
    DF:ShowPopupAlert({
        title = L["Reload Required"],
        message = message,
        buttons = {
            { label = L["Reload Now"], onClick = function() ReloadUI() end },
            { label = L["Later"] },
        },
    })
end




function UFO.SetEnabled(on, _, onDone)
    local A = AddOns()
    if on then
        if A.EnableAddOn then A.EnableAddOn(UFO.ADDON) end
    else
        if A.DisableAddOn then A.DisableAddOn(UFO.ADDON) end
    end
    if onDone then onDone() end
    if (on and true or false) ~= UFO.IsLoaded() then
        local warning = on and DF.UnitFramesInvite and DF.UnitFramesInvite.OtherUnitFramesWarning() or ""
        UFO.PromptReload(L["Turning Unit Frames on or off requires a UI reload to take effect.\n\nReload now?"] .. warning)
    end
end


function UFO.Status()
    if not UFO.IsEnabled() then return L["Off"] end
    local UF = DF.UnitFrames
    if not (UFO.IsLoaded() and UF) then
        if UFO.LoadFailure() then return L["Failed"] end
        return L["Reload Required"]
    end
    local names = {}
    for _, unit in ipairs(UF.SPAWNED_UNITS or {}) do
        local db = UF:GetUnitDB(unit)
        if not db or db.source == nil or db.source == "DF" then
            names[#names + 1] = UFO.UnitShortLabel(unit)
        end
    end
    if #names == 0 then return L["Off"] end
    return concat(names, SEP)
end



function UFO.PlayerFrameOwnerNote()
    if not UFO.IsLoaded() then return nil end
    local UF = DF.UnitFrames
    local db = UF and UF:GetUnitDB("player")
    if db and db.source ~= "Blizzard" then
        return L["Unit Frames handles the Blizzard player frame."]
    end
    return nil
end




function UFO.PageName(unit, kind) return "uf_" .. unit .. "_" .. kind end




function UFO.PageForTab(unit, from)
    local m = from and UFO.pageMeta[from]
    if m and m.unit == nil then return from end
    local pages = UFO.pagesByUnit[unit]
    if not pages then return nil end
    if m and pages[m.kind] then return pages[m.kind] end
    return pages.frame or UFO.FirstPageOf(unit)
end

function UFO.FirstPageOf(unit)
    local pages = UFO.pagesByUnit[unit]
    if not pages then return nil end
    for _, rec in ipairs(UFO.data and UFO.data.pages or {}) do
        if pages[rec.kind] then return pages[rec.kind] end
    end
end













local function DeepEqual(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do if not DeepEqual(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

local function Copy(v)
    if type(v) == "table" and DF.DeepCopy then return DF:DeepCopy(v) end
    return v
end


local NEVER_COPIED = { source = true, position = true,
                       castbarPosition = true, classPowerPositionRecord = true }

function UFO.Prefixes(kind)
    if UFO.prefixes[kind] then return UFO.prefixes[kind] end
    local rec = UFO.pageByKind[kind]
    local src = rec and rec.source
    if src then
        return (DF.SECTION_PREFIXES and DF.SECTION_PREFIXES[src])
            or (DF.SectionRegistry and DF.SectionRegistry[src]) or {}
    end
    if kind == "text" then return { "textDesignerPreset", "ringTextDesignerPreset" } end
    if kind == "auradesigner" then return { "auraDesignerEnabled", "auraDesignerPreset" } end
    if kind == "visibility" then return { "vis" } end
    if kind == "castbar" then return { "castbar" } end
    if kind == "classpower" then return { "classPower" } end
    if kind == "portrait" then return { "portrait" } end

    if kind == "rings" then
        return { "frameStyle", "ringSize", "rings", "ringShow", "ringPortrait3D", "textDesignerPreset", "ringTextDesignerPreset" }
    end
    if kind == "unitIcons" then
        return { "restingIcon", "pvpIcon", "classification", "classDragon", "classBorder", "happinessIcon", "happinessColor" }
    end
    if kind == "bosslayout" then return { "boss" } end
    return {}
end

local function Owns(prefixes, key)
    if type(key) ~= "string" or NEVER_COPIED[key] then return false end
    if DF.SectionOwnsKey then return DF:SectionOwnsKey(prefixes, key) end
    for _, p in ipairs(prefixes) do
        if key:sub(1, #p) == p then return true end
    end
    return false
end


local function KeysFor(UF, prefixes, a, b)
    local seen, keys = {}, {}
    local function take(t)
        if type(t) ~= "table" then return end
        for k in pairs(t) do
            if not seen[k] and Owns(prefixes, k) then seen[k] = true; keys[#keys + 1] = k end
        end
    end
    take(DF.PartyDefaults)
    take(UF.UnitDefaults and UF.UnitDefaults[a])
    take(UF.UnitDefaults and UF.UnitDefaults[b])
    take(UF:GetStoredUnit(a))
    take(UF:GetStoredUnit(b))
    return keys
end

local function EffectiveValue(UF, unit, key)
    local stored = UF:GetStoredUnit(unit)
    local v = stored and stored[key]
    if v == nil then v = UF:GetUnitDefault(unit, key) end
    return v
end




function UFO.CopyPage(kind, src, dst)
    local UF = DF.UnitFrames
    if not UF or src == dst then return nil end
    local prefixes = UFO.Prefixes(kind)
    local dstStored = UF:GetStoredUnit(dst)
    if not dstStored or #prefixes == 0 then return nil end
    local n = 0
    for _, key in ipairs(KeysFor(UF, prefixes, src, dst)) do
        local v = EffectiveValue(UF, src, key)
        if v == nil or DeepEqual(v, UF:GetUnitDefault(dst, key)) then
            dstStored[key] = nil
        else
            dstStored[key] = Copy(v)
            n = n + 1
        end
    end
    UFO.PushLinks(dst)
    return n
end






function UFO.ResetPage(kind, unit)
    local UF = DF.UnitFrames
    local stored = UF and UF:GetStoredUnit(unit)
    if not stored then return 0 end
    if kind == "text" and UF.ResetTextTemplates then
        local n = UF:ResetTextTemplates(unit)
        UFO.PushLinks(unit)
        return n
    end
    local prefixes = UFO.Prefixes(kind)
    local keys = {}
    for k in pairs(stored) do
        if Owns(prefixes, k) then keys[#keys + 1] = k end
    end
    for _, k in ipairs(keys) do stored[k] = nil end
    UFO.PushLinks(unit)
    return #keys
end



























UFO.GROUP_SOURCES = { party = true, raid = true }


UFO.SIZE_SUFFIXES = { "Width", "Height", "Size", "Scale", "Spacing", "Padding",
                      "PaddingX", "PaddingY", "Gap", "Max", "Wrap", "MatchWidth" }

UFO.SIZE_LOOK = { "BorderSize", "ShadowSize", "TileSize", "FontSize", "BadgeSize", "GradientSize",
                  "CasterScale", "DurationScale", "StackScale", "SymbolScale", "ImportantScale",
                  "AnimationScale" }
UFO.GROUP_NEVER_PREFIXES = { "permanentMover" }

local HOSTILE = { target = true, targettarget = true, focus = true, focustarget = true, boss = true }
local ENEMY_AURAS = { target = true, focus = true, boss = true }
local AURA_FILTERS = { "debuffFilter", "debuffHide", "directDebuff", "directBuff",
                       "buffFilterSelection", "defensiveFilterSelection" }

UFO.GROUP_MEANING = { aggroHighlightMode = HOSTILE }
for _, p in ipairs(AURA_FILTERS) do UFO.GROUP_MEANING[p] = ENEMY_AURAS end

local function EndsWithAny(key, list)
    for _, s in ipairs(list) do
        if #key >= #s and key:sub(-#s) == s then return true end
    end
    return false
end

local function StartsWith(key, p) return key:sub(1, #p) == p end

function UFO.IsSizeKey(key)
    if type(key) ~= "string" then return false end
    if EndsWithAny(key, UFO.SIZE_LOOK) then return false end
    return EndsWithAny(key, UFO.SIZE_SUFFIXES)
end


local function HiddenCardKeys(rec, unit)
    local out = {}
    for card, keys in pairs(rec.cardKeys or {}) do
        if not UFO.CardShown(rec, unit, card) then
            for _, k in ipairs(keys) do out[k] = true end
        end
    end
    return out
end


function UFO.GroupCopySkip(rec, unit, key, hiddenCards)
    if type(key) ~= "string" or NEVER_COPIED[key] then return "never" end
    for _, p in ipairs(UFO.GROUP_NEVER_PREFIXES) do
        if StartsWith(key, p) then return "never" end
    end
    local Lk = UFO.Links()
    if Lk and Lk.Aspect and Lk.Aspect(key) == "layout" then return "layout" end
    if UFO.IsSizeKey(key) then return "size" end
    local h = rec and rec.hide and rec.hide[key]
    if h and h[unit] then return "hidden" end
    hiddenCards = hiddenCards or (rec and HiddenCardKeys(rec, unit)) or {}
    if hiddenCards[key] then return "hidden" end
    for p, units in pairs(UFO.GROUP_MEANING) do
        if units[unit] and StartsWith(key, p) then return "meaning" end
    end
    return nil
end


function UFO.CanCopyFromGroup(kind)
    local rec = UFO.pageByKind[kind]
    return (rec and rec.source) and true or false
end


function UFO.GroupCopyKeys(kind, unit, mode)
    local UF = DF.UnitFrames
    local rec = UFO.pageByKind[kind]
    if not (UF and rec and rec.source and UFO.GROUP_SOURCES[mode]) then return {} end
    local src = DF.GetDB and DF:GetDB(mode)
    if type(src) ~= "table" then return {} end
    local hiddenCards = HiddenCardKeys(rec, unit)
    local out = {}
    for _, key in ipairs(KeysFor(UF, UFO.Prefixes(kind), unit, unit)) do
        if src[key] ~= nil and not UFO.GroupCopySkip(rec, unit, key, hiddenCards) then
            out[#out + 1] = key
        end
    end
    tsort(out)
    return out
end




function UFO.CopyFromGroup(kind, mode, unit)
    local UF = DF.UnitFrames
    local stored = UF and UF:GetStoredUnit(unit)
    if not stored or not UFO.GROUP_SOURCES[mode] then return nil end
    local src = DF:GetDB(mode)
    local keys = UFO.GroupCopyKeys(kind, unit, mode)
    if #keys == 0 then return nil end
    local n = 0
    for _, key in ipairs(keys) do
        local v = src[key]
        if DeepEqual(v, UF:GetUnitDefault(unit, key)) then
            stored[key] = nil
        else
            stored[key] = Copy(v)
            n = n + 1
        end
    end
    UFO.PushLinks(unit)
    return n
end





local function UnionKeys(UF, prefixes, units)
    local seen, out = {}, {}
    for _, u in ipairs(units) do
        for _, k in ipairs(KeysFor(UF, prefixes, u, u)) do
            if not seen[k] then seen[k] = true; out[#out + 1] = k end
        end
    end
    return out
end

local function Snapshot(stored, keys)
    local s = {}
    for _, k in ipairs(keys) do s[k] = Copy(stored[k]) end
    return s
end

local function Restore(stored, keys, snap)
    for _, k in ipairs(keys) do stored[k] = Copy(snap[k]) end
end

function UFO.UndoStack()
    local SU = DF.SettingsUndo
    return SU and SU.GetStack and SU:GetStack() or nil
end

function UFO.SourceLabel(from)
    if from == "party" then return L["Party Frames"] end
    if from == "raid" then return L["Raid Frames"] end
    return UFO.UnitLabel(from)
end



function UFO.CopyFrom(kind, from, unit)
    local UF = DF.UnitFrames
    local stored = UF and UF:GetStoredUnit(unit)
    if not stored or from == unit then return nil end
    local group = UFO.GROUP_SOURCES[from] and true or false
    if not group and not UFO.IsUnit(from) then return nil end
    local partner = UFO.Partner(unit)
    local pStored = partner and UF:GetStoredUnit(partner) or nil
    local keys = UnionKeys(UF, UFO.Prefixes(kind), { unit, partner or unit, group and unit or from })
    local before = Snapshot(stored, keys)
    local pBefore = pStored and Snapshot(pStored, keys)

    local n
    if group then n = UFO.CopyFromGroup(kind, from, unit) else n = UFO.CopyPage(kind, from, unit) end
    if n == nil then return nil end

    local after = Snapshot(stored, keys)
    local pAfter = pStored and Snapshot(pStored, keys)
    local stack = UFO.UndoStack()
    if stack then
        local function apply(s, ps)
            Restore(stored, keys, s)
            if pStored then Restore(pStored, keys, ps) end
            if partner then UFO.InvalidateUnitPages(partner) end
            UFO.AfterChange(unit)
        end
        stack:Push({
            label = format(L["Copied settings from %s to %s."], UFO.SourceLabel(from), UFO.UnitLabel(unit)),
            undo = function() apply(before, pBefore) end,
            redo = function() apply(after, pAfter) end,
        })
    end
    return n
end






function UFO.Links()
    local UF = DF.UnitFrames
    return UF and UF.Links or nil
end

function UFO.Root()
    local Lk = UFO.Links()
    return Lk and Lk.LiveRoot() or nil
end


function UFO.Partner(unit)
    local Lk, root = UFO.Links(), UFO.Root()
    if not (Lk and root and unit) then return nil end
    return Lk:Partner(root, unit)
end



function UFO.PageLinks(kind, unit)
    local out = {}
    local Lk, root = UFO.Links(), UFO.Root()
    if not (Lk and root and unit) then return out end
    for _, e in ipairs(Lk.ElementsForKind(kind)) do
        local layout, look = Lk:Aspects(root, unit, e.id)
        if layout ~= "own" or look ~= "own" then
            out[#out + 1] = { elem = e, layout = layout, look = look }
        end
    end
    return out
end

function UFO.PageLinked(kind, unit) return #UFO.PageLinks(kind, unit) > 0 end



function UFO.PushLinks(unit)
    local Lk, root = UFO.Links(), UFO.Root()
    if not (Lk and root and unit) then return 0, nil end
    local n, partner = Lk:ApplyFrom(root, unit)
    n = n or 0
    if n > 0 and partner then UFO.InvalidateUnitPages(partner) end
    return n, partner
end


function UFO.ApplyLinks()
    if GUI.ModuleView ~= UFO.MODULE then return 0 end
    return (UFO.PushLinks(UFO.EditedUnit()))
end



UFO.LINK_ICON = ICONS .. "link.png"
UFO.TAB_MARK = { texture = UFO.LINK_ICON, size = 12, grow = true }
UFO.ROW_MARK = { texture = UFO.LINK_ICON, size = 12, grow = false }

function UFO.TabMark(unit)
    return UFO.Partner(unit) and UFO.TAB_MARK or nil
end

function UFO.PageMark(name)
    local m = UFO.pageMeta[name]

    if m and m.kind == "links" then
        local root = UFO.Root()
        local t = root and root.global and root.global.unitLinks
        if type(t) == "table" then
            for u, link in pairs(t) do
                if type(link) == "table" and UFO.IsUnit(u) and UFO.IsUnit(link.to) then return UFO.ROW_MARK end
            end
        end
        return nil
    end
    if not (m and m.unit) then return nil end
    return UFO.PageLinked(m.kind, m.unit) and UFO.ROW_MARK or nil
end

function UFO.RefreshLinkMarks()
    if GUI.RefreshPageMarks then GUI:RefreshPageMarks() end
    if GUI.RefreshModuleShell then GUI:RefreshModuleShell(true) end
end


function UFO.AspectPhrase(layout, look)
    if layout == "mirror" and look == "same" then return L["position mirrored, size and style shared"] end
    if layout == "same" and look == "same" then return L["position, size and style shared"] end
    if layout == "mirror" then return L["position mirrored"] end
    if layout == "same" then return L["position shared"] end
    if look == "same" then return L["size and style shared"] end
    return nil
end



function UFO.LinkBannerText(kind, unit)
    local partner = UFO.Partner(unit)
    local list = UFO.PageLinks(kind, unit)
    if not partner or #list == 0 then return nil end
    local how
    if #list == 1 and #(UFO.Links().ElementsForKind(kind)) == 1 then
        how = UFO.AspectPhrase(list[1].layout, list[1].look)
    else
        local parts = {}
        for _, x in ipairs(list) do
            parts[#parts + 1] = format("%s: %s", L[x.elem.title], UFO.AspectPhrase(x.layout, x.look))
        end
        how = concat(parts, "; ")
    end
    local who = UFO.UnitLabel(partner)
    return format(L["Linked to %s — %s. Linked settings changed here also change %s."], who, how, who)
end


function UFO.InvalidateUnitPages(unit)
    local pages = UFO.pagesByUnit[unit]
    if not pages then return end
    for _, name in pairs(pages) do
        local page = GUI.Pages and GUI.Pages[name]
        if page and page.Invalidate then page:Invalidate() end
    end
end



local function AfterChange(dst)
    if dst then UFO.InvalidateUnitPages(dst) end
    local UF = DF.UnitFrames
    if UF and UF.RequestRefresh then UF:RequestRefresh() end
    local name = GUI.CurrentPageName
    local page = name and GUI.Pages and GUI.Pages[name]
    if page and page.Refresh then page:Refresh() end
    UFO.RefreshLinkMarks()
end
UFO.AfterChange = AfterChange








local function OtherUnitOptions(page, unit, extra)
    local opts = { _order = {} }
    for _, u in ipairs(UFO.UNITS) do
        local rec = UFO.pageByKind[page.kind]
        if u ~= unit and rec and rec.units[u] then
            opts[u] = UFO.UnitLabel(u)
            opts._order[#opts._order + 1] = u
        end
    end
    if extra then
        for _, e in ipairs(extra) do
            opts[e.key] = e.text
            opts._order[#opts._order + 1] = e.key
        end
    end
    return opts
end

function UFO.CreatePageRow(pg, rec, unit)
    local section = L[rec.title]
    local parent = pg.child

    local copy = GUI:CreateDropdown(parent, L["Copy to..."], OtherUnitOptions(rec, unit), nil, nil, nil,
        function() return nil end,
        function(dst)
            if not UFO.IsUnit(dst) then return end
            DF:ShowPopupAlert({
                title = format(L["Copy %s Settings"], section),
                message = format(L["Copy %s settings to %s?"], section, UFO.UnitLabel(dst)),
                buttons = {
                    { label = L["Copy"], onClick = function()
                        local n = UFO.CopyPage(rec.kind, unit, dst) or 0
                        if DF.Say then
                            DF:Say(format(L["Copied %d settings from %s to %s."], n,
                                UFO.UnitLabel(unit), UFO.UnitLabel(dst)))
                        end
                        AfterChange(dst)
                    end },
                    { label = L["Cancel"] },
                },
            })
        end,
        { inline = true })
    copy:SetSize(110, 26)
    copy.rightAlign = true
    if copy.SetDisplayOverride then copy:SetDisplayOverride(L["Copy to..."]) end




    local from
    local fromOpts = UFO.CopyFromOptions(rec, unit)
    if #fromOpts._order > 0 then
        from = GUI:CreateDropdown(copy, L["Copy from..."], fromOpts, nil, nil, nil,
            function() return nil end,
            function(src) UFO.RunCopyFrom(rec, unit, src, section) end,
            { inline = true })
        from:SetSize(120, 26)
        if from.SetDisplayOverride then from:SetDisplayOverride(L["Copy from..."]) end
        from:SetPoint("RIGHT", copy, "LEFT", GUI.SnapLen and GUI.SnapLen(from, -4) or -4, 0)
    end

    local reset = CreateFrame("Button", nil, copy, "BackdropTemplate")
    GUI:StyleButton(reset, {
        tone = "danger",
        icon = { texture = ICONS .. "refresh.png", size = 18 },
        text = L["Reset Page"],
    })
    reset:SetSize(115, 26)
    if reset.Text and GUI.SnapLenUp then
        reset:SetWidth(GUI.SnapLenUp(reset, math.ceil(reset.Text:GetStringWidth()) + 36))
    end
    reset:SetPoint("RIGHT", from or copy, "LEFT", GUI.SnapLen and GUI.SnapLen(reset, -4) or -4, 0)
    reset:HookScript("OnEnter", function(self)
        GUI:ShowTooltip(self, {
            title = format(L["Reset: %s"], section),
            lines = { format(L["Reset %s settings to defaults. This cannot be undone."], section) },
        })
    end)
    reset:HookScript("OnLeave", function() GUI:HideTooltip() end)
    reset:SetScript("OnClick", function()
        DF:ShowPopupAlert({
            title = format(L["Reset: %s"], section),
            message = UFO.ResetMessage(rec.kind, unit, section),
            buttons = {
                { label = L["Reset"], onClick = function()
                    UFO.ResetPage(rec.kind, unit)
                    AfterChange(UFO.Partner(unit))
                end },
                { label = L["Cancel"] },
            },
        })
    end)

    copy.dfUnitRow = { copy = copy, from = from, reset = reset }
    return copy
end



function UFO.CopyFromOptions(rec, unit)
    local opts = { _order = {} }
    if UFO.CanCopyFromGroup(rec.kind) then
        for _, m in ipairs({ "party", "raid" }) do
            opts[m] = UFO.SourceLabel(m)
            opts._order[#opts._order + 1] = m
        end
    end
    local others = OtherUnitOptions(rec, unit)
    for _, u in ipairs(others._order) do
        opts[u] = others[u]
        opts._order[#opts._order + 1] = u
    end
    return opts
end




function UFO.RunCopyFrom(rec, unit, src, section)
    if not (UFO.GROUP_SOURCES[src] or UFO.IsUnit(src)) or src == unit then return end
    local function run()
        local n = UFO.CopyFrom(rec.kind, src, unit) or 0
        if DF.Say then
            DF:Say(format(L["Copied %d settings from %s to %s."], n, UFO.SourceLabel(src), UFO.UnitLabel(unit)))
            if UFO.GROUP_SOURCES[src] then DF:Say(L["Sizes and positions are not copied from group frames."]) end
        end
        AfterChange(unit)
    end
    if UFO.UndoStack() then return run() end
    DF:ShowPopupAlert({
        title = format(L["Copy %s Settings"], section),
        message = format(L["Copy %s settings from %s to %s?"], section, UFO.SourceLabel(src), UFO.UnitLabel(unit)),
        buttons = {
            { label = L["Copy"], onClick = run },
            { label = L["Cancel"] },
        },
    })
end



function UFO.ResetMessage(kind, unit, section)
    local partner = UFO.Partner(unit)
    local UF = DF.UnitFrames
    if kind == "text" and UF and UF.ResetTextTemplates then

        local _, detach = UF:ResetTextTemplates(unit, true)
        if detach and partner then
            return format(L["Reset %s settings to defaults?\n\n%s keeps its text: this frame gets its own template, and its text look is no longer linked.\n\nThis cannot be undone."],
                section, UFO.UnitLabel(partner))
        end
        return format(L["Reset %s settings to defaults?\n\nThis cannot be undone."], section)
    end
    if partner and UFO.PageLinked(kind, unit) then
        return format(L["Reset %s settings to defaults?\n\nThe linked settings on %s are reset too.\n\nThis cannot be undone."],
            section, UFO.UnitLabel(partner))
    end
    return format(L["Reset %s settings to defaults?\n\nThis cannot be undone."], section)
end






local function EditLinkMarkup()

    return "|cffffffff|HufEditLink|h" .. L["Edit link"] .. "|h|r"
end


function UFO.OpenLinkCard(unit)
    if GUI.SelectTab then GUI.SelectTab(UFO.LINKS_PAGE or "uf_links") end
end

function UFO.CreateLinkBanner(pg, rec, unit)
    local banner = GUI:CreateInfoBanner(pg.child, { tone = "info", notice = true })
    if banner.SetIconTexture then banner:SetIconTexture(UFO.LINK_ICON) end
    local function onLink(data)
        if data == "ufEditLink" then UFO.OpenLinkCard(unit) end
    end
    banner.refreshContent = function(b)
        local text = UFO.LinkBannerText(rec.kind, unit)
        if text then b:SetHTML(text .. " " .. EditLinkMarkup(), onLink) end
    end
    banner.hideOn = function() return UFO.LinkBannerText(rec.kind, unit) == nil end
    banner.dfLinkBanner = true
    return banner
end



function UFO.AddPageHead(pg, rec, unit, Add, height, col)
    Add(UFO.CreateLinkBanner(pg, rec, unit), 32, "both")
    return Add(UFO.CreatePageRow(pg, rec, unit), height or 25, col or 2)
end




local function Dispose(w)
    if w.Hide then w:Hide() end
    if w.ClearAllPoints then w:ClearAllPoints() end
    if GUI._trashFrame and w.SetParent then w:SetParent(GUI._trashFrame) end
end


local function MapLinks(links, unit)
    local out = {}
    local pages = UFO.pagesByUnit[unit] or {}
    for _, link in ipairs(links or {}) do
        for kind, name in pairs(pages) do
            local rec = UFO.pageByKind[kind]
            if rec and rec.source == link.pageId then
                out[#out + 1] = { pageId = name, label = link.label }
            end
        end
    end
    return out
end





UFO.LINK_KIND = { auras_auradesigner = "auradesigner" }

function UFO.MapPageLink(unit, id)
    local kind = UFO.LINK_KIND[id]
    if not kind then
        for k, rec in pairs(UFO.pageByKind) do
            if rec.source == id then kind = k break end
        end
    end
    if not kind then return nil end
    local pages = UFO.pagesByUnit[unit]
    return (pages and pages[kind]) or false
end


function UFO.HideFilteredControls(list)
    for _, w in ipairs(list or {}) do
        local entry = type(w) == "table" and rawget(w, "searchEntry")
        if type(entry) == "table" and entry.dfFilteredOut then
            w.hideOn = Never
            w.dfFilteredOut = true
        end
        local kids = type(w) == "table" and rawget(w, "groupChildren")
        if type(kids) == "table" then
            local ws = {}
            for i, e in ipairs(kids) do ws[i] = e.widget end
            UFO.HideFilteredControls(ws)
        end
    end
    UFO.HideOrphanHeaders(list)
end







local function SameCol(a, b)
    return a == b or a == "both" or b == "both"
end
function UFO.HideOrphanHeaders(list)
    if type(list) ~= "table" then return end
    for i, h in ipairs(list) do
        if type(h) == "table" and rawget(h, "isSectionHeader") and not rawget(h, "dfFilteredOut") then
            local col = rawget(h, "layoutCol") or 1
            local filtered, content = 0, 0
            for j = i + 1, #list do
                local w = list[j]
                local wcol = type(w) == "table" and (rawget(w, "layoutCol") or 1)



                if wcol == "both" and col ~= "both" and not (rawget(w, "isSpacer") or rawget(w, "isSyncPoint")) then
                    break
                end
                if type(w) == "table" and SameCol(wcol, col) then
                    if rawget(w, "isSectionHeader") then break end
                    if rawget(w, "dfFilteredOut") then
                        filtered = filtered + 1
                    elseif not (rawget(w, "isSpacer") or rawget(w, "isSyncPoint")) then
                        content = content + 1
                    end
                end
            end
            if filtered > 0 and content == 0 then
                h.hideOn = Never
                h.dfFilteredOut = true
            end
        end
    end
end

function UFO.CardAllowed(rec, unit, key)
    local u = rec.cards and rec.cards[key]
    return (u and u[unit]) and true or false
end

function UFO.ControlAllowed(rec, unit, dbKey)
    local h = dbKey and rec.hide and rec.hide[dbKey]
    return not (h and h[unit])
end

function UFO.BuildFromDF(self, db, Add, AddSpace, AddSyncPoint, rec, unit)
    local src = GUI.Pages and GUI.Pages[rec.source]
    local builder = src and src.dfBuilder
    if type(builder) ~= "function" then
        DF:DebugError("UF", "no builder for %s", tostring(rec.source))
        return
    end
    self.sectionFilter = function(key) return UFO.CardAllowed(rec, unit, key) end

    if rec.kind == "icons" then self.dfIconCardExtras = UFO.IconCardExtras(self) end
    if rec.kind == "fading" then
        self.dfOORExtras = UFO.OORExtras(unit)
        self.dfRangeFade = UFO.RangeFadeSwitch(unit)
    end

    self.dfExtraCards = UFO.ExtraCards(self, rec, unit)


    self.dfUFUnit = unit

    local function PageAdd(widget, height, col)
        local row = type(widget) == "table" and rawget(widget, "dfCopyRow")
        if row then
            if type(row.prefixes) == "table" then UFO.prefixes[rec.kind] = row.prefixes end
            Dispose(widget)
            return UFO.AddPageHead(self, rec, unit, Add, height, col)
        end
        local links = type(widget) == "table" and rawget(widget, "dfLinks")
        if links then
            Dispose(widget)
            local mapped = MapLinks(links, unit)
            if #mapped == 0 then
                local empty = CreateFrame("Frame", nil, self.child)
                empty:SetSize(1, 1)
                return Add(empty, 0, col)
            end
            return Add(GUI:CreateSeeAlso(self.child, mapped), height, col)
        end
        return Add(widget, height, col)
    end

    local Search = DF.Search
    local heldFilter = Search and Search.EntryFilter
    local heldSuppress = Search and Search.SuppressRegistration
    if Search then
        Search.EntryFilter = function(entry) return UFO.ControlAllowed(rec, unit, entry.dbKey) end
    end


    local heldMode = GUI.SelectedMode
    GUI.SelectedMode = "party"
    local ok, err = pcall(builder, self, db, PageAdd, AddSpace, AddSyncPoint)
    GUI.SelectedMode = heldMode
    if Search then
        Search.EntryFilter = heldFilter
        Search.SuppressRegistration = heldSuppress
    end
    if not ok then error(err, 0) end
    UFO.HideFilteredControls(self.children)
end








UFO.gateReasons = setmetatable({}, { __mode = "k" })




function UFO.Gate(label, test, parent, verb)
    local function gate(d)
        if parent and parent(d) then return true end
        return test(d) and true or false
    end
    UFO.gateReasons[gate] = function(d)
        if parent and parent(d) then
            local r = UFO.gateReasons[parent]
            return r and r(d) or nil
        end
        if not test(d) then return nil end
        if verb == "off" then return format(L["Turn off %s to change this"], label) end
        return format(L["Turn on %s to change this"], label)
    end
    return gate
end


function UFO.Explain(test, reason)
    local function gate(d) return test(d) and true or false end
    UFO.gateReasons[gate] = function(d) return gate(d) and reason(d) or nil end
    return gate
end

function UFO.ApplyDisableReasons(list)
    for _, w in ipairs(list or {}) do
        if type(w) == "table" then
            local on = rawget(w, "disableOn")
            local why = on and UFO.gateReasons[on]
            if why and rawget(w, "disableReason") == nil then w.disableReason = why end
            local kids = rawget(w, "groupChildren")
            if type(kids) == "table" then
                local ws = {}
                for i, e in ipairs(kids) do ws[i] = e.widget end
                UFO.ApplyDisableReasons(ws)
            end
        end
    end
end






local function Tools(self, Add)
    local tools = GUI:CreatePopoutPageTools(self)
    local function Open(label, key, col, summary, kind, toggle, dimFn, hideFn)
        return tools.OpenSection(Add, label, key, col, summary, dimFn, hideFn, nil, toggle,
            { twoTrack = true, quietLabels = true, kind = kind })
    end
    local function Close(band) tools.CloseSection(Add, band) end
    return Open, Close
end

local function RefreshFrames()
    local UF = DF.UnitFrames
    if UF and UF.RequestRefresh then UF:RequestRefresh() end
end



function UFO.OORExtras(unit)
    local UF = DF.UnitFrames
    local PO, CB = UF and UF.Portrait, UF and UF.CastBar
    local hasPortrait = PO and PO.UNITS and PO.UNITS[unit]
    local hasCast = CB and CB.UNITS and CB.UNITS[unit]
    if not (hasPortrait or hasCast) then return nil end
    return function(group, parent, db, off)
        local function Slider(label, key)
            local w = group:AddWidget(GUI:CreateSlider(parent, label, 0.0, 1.0, 0.05, db, key,
                nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            w.disableOn = off
        end
        if hasPortrait then Slider(L["Portrait Alpha"], "oorPortraitAlpha") end
        if hasCast then Slider(L["Cast Bar Alpha"], "oorCastBarAlpha") end
    end
end






function UFO.RangeFadeSwitch(unit)
    local UF = DF.UnitFrames
    local ranged = UF and UF.Units and UF.Units.RANGED
    if not (ranged and ranged[unit]) then return nil end
    local label = L["Fade When Out of Range"]
    local gate = UFO.Gate(label, function(d) return d and d.rangeFadeEnabled == false end)
    local elementGate = UFO.Gate(L["Enable Element-Specific Alpha"],
        function(d) return not (d and d.oorEnabled) end, gate)
    return {
        gate = gate,
        elementGate = elementGate,
        build = function(page, db, Add)
            local cb = GUI:CreateCheckbox(page.child, label, db, "rangeFadeEnabled", function()
                page:RefreshStates()
                RefreshFrames()
            end)
            cb.tooltip = L["Turn off to keep this frame fully visible when the unit is out of range."]
            Add(cb, 30, 1)
        end,
    }
end








function UFO.ExtraCards(page, rec, unit)
    local function changed() page:RefreshStates(); RefreshFrames() end
    local cards = {}
    if rec.kind == "resource" then
        cards.resource_detached = function(ctx) UFO.BuildResourceDetachedCard(page, ctx, changed) end
    elseif rec.kind == "buffs" then
        cards.buffs_purgeable = function(ctx) UFO.BuildPurgeableCard(page, ctx) end
    end
    return cards
end





function UFO.BuildPurgeableCard(page, ctx)
    local db = ctx.db
    local function changed()
        page:RefreshStates()

        if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
        RefreshFrames()
    end
    local band = ctx.OpenSection(L["Purgeable"], "buffs_purgeable", ctx.col or 1, function(d)
        if not (d and d.buffPurgeableEnabled) then return "" end
        return L["Border"]
    end, ctx.offRow, nil, nil, {
        db = db, key = "buffPurgeableEnabled", label = L["Enable"],
        disableOn = ctx.offRow, onChanged = changed,
    })
    local off = UFO.Gate(L["Purgeable"], function(d) return not (d and d.buffPurgeableEnabled) end,
        UFO.Gate(L["Show Buffs"], function(d) return ctx.offRow(d) end))
    local w = band:AddWidget(GUI:CreateLabel(page.child,
        L["Rings the buffs you can purge or steal from an enemy and shows them first."], 250), 44)
    w.disableOn = off
    GUI:CreateBorderControls(band, db, "buffPurgeable", {
        parent = page.child,
        noShowToggle = true,
        include = { inset = true },
        fullUpdate = changed,
        refreshStates = function() page:RefreshStates() end,
        disableWhen = off,
    })
    ctx.CloseSection(band)
end




function UFO.BuildResourceDetachedCard(page, ctx, changed)
    local db = ctx.db
    local pageOff = UFO.Gate(L["Enable Resource Bar"], function(d) return ctx.offRow(d) end)
    local off = UFO.Gate(L["Detach"], function(d) return not (d and d.resourceBarDetached) end, pageOff)
    local band = ctx.OpenSection(L["Detach"], "resource_detached", ctx.col or 1, function(d)
        if not (d and d.resourceBarDetached) then return L["Off"] end
        return UFO.PointOptions()[d.resourceBarDetachedAnchor or "BOTTOM"] or ""
    end, ctx.offRow, nil, nil, {
        db = db, key = "resourceBarDetached", label = L["Detach"],
        disableOn = ctx.offRow, onChanged = changed,
        tooltip = L["Moves the power bar out of the frame with its own size, onto the point of the frame's edge you pick below."],
    })
    local w = band:AddWidget(GUI:CreateCheckbox(page.child, L["Match Frame Width"], db,
        "resourceBarDetachedMatchWidth", changed), 30)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateSlider(page.child, L["Width"], 10, 600, 1, db, "resourceBarDetachedWidth", changed), 55)
    w.disableOn = UFO.Gate(L["Match Frame Width"], function(d) return d and d.resourceBarDetachedMatchWidth ~= false end,
        off, "off")
    w = band:AddWidget(GUI:CreateSlider(page.child, L["Height"], 1, 40, 1, db, "resourceBarDetachedHeight", changed), 55)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateDropdown(page.child, L["Anchor"], UFO.PointOptions(), db, "resourceBarDetachedAnchor", changed), 55)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateSlider(page.child, L["Offset X"], -200, 200, 1, db, "resourceBarDetachedX", changed), 55)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateSlider(page.child, L["Offset Y"], -200, 200, 1, db, "resourceBarDetachedY", changed), 55)
    w.disableOn = off
    ctx.CloseSection(band)
end












UFO.FOLLOW_PARTY = "@party"



local function DesignerChanged(kind)
    if kind == "aura" and DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
    RefreshFrames()
end

function UFO.GetTemplate(db, kind)
    if kind == "aura" then return (db and db.auraDesignerPreset) or UFO.FOLLOW_PARTY end
    return db and db[DF.UnitFrames.TextTemplateKey(db)]
end

function UFO.SetTemplate(db, kind, name)
    if not db then return end
    if kind == "aura" then
        db.auraDesignerPreset = (name ~= UFO.FOLLOW_PARTY) and name or nil
    else
        db[DF.UnitFrames.TextTemplateKey(db)] = name
    end
end







function UFO.TemplateDetached(unit, kind, partner)
    if not partner then return end
    UFO.InvalidateUnitPages(partner)
    UFO.RefreshLinkMarks()
    local page = UFO.LinksPage and UFO.LinksPage()
    if page and GUI.CurrentPageName == UFO.LINKS_PAGE and page.RefreshStates then page:RefreshStates() end
    local parent = DF.GUIFrame
    if parent and parent:IsShown() and GUI.ShowToast then
        GUI:ShowToast({ parent = parent, text = format(L["%s on %s is no longer linked to %s."],
            (kind == "aura") and L["Aura Designer"] or L["Text"], UFO.UnitLabel(unit), UFO.UnitLabel(partner)) })
    end
end




function UFO.PickTemplate(unit, kind, name)
    local UF = DF.UnitFrames
    local db = UF and UF:GetUnitDB(unit)
    if not db then return end
    local key, value
    if kind == "aura" then
        key, value = "auraDesignerPreset", (name ~= UFO.FOLLOW_PARTY) and name or nil
    else
        key, value = UF.TextTemplateKey(db), name
    end
    local partner = UF.DetachTemplateLook and UF:DetachTemplateLook(unit, kind, key, value) or nil
    UFO.SetTemplate(db, kind, name)
    UFO.TemplateDetached(unit, kind, partner)
end


function UFO.MakeOwnTemplate(unit, kind)
    local UF = DF.UnitFrames
    if not (UF and UF.MakeOwnTemplate) then return nil end
    local name, partner = UF:MakeOwnTemplate(unit, kind)
    UFO.TemplateDetached(unit, kind, partner)
    return name
end










function UFO.DesignerTarget(unit, kind)
    local UF = DF.UnitFrames
    local db = UF and UF:GetUnitDB(unit)
    local function live() return UF and UF:GetUnitDB(unit) end
    local function name() return UF and UF:UnitTemplate(unit, kind) or nil end
    local bar = {
        registryKey = "unit:" .. tostring(unit) .. ":" .. kind,
        getRef = name,
        setRef = function(n) UFO.PickTemplate(unit, kind, n) end,
        tailItems = {
            { label = L["Make Own Template"], onClick = function() UFO.MakeOwnTemplate(unit, kind) end },
        },
        listUsers = function(n)
            local all = (DF.ListDesignerPresetUsers and DF:ListDesignerPresetUsers(kind, n)) or {}
            local me = UF and UF.CarrierLabel and UF:CarrierLabel(unit)
            local out = {}
            for _, label in ipairs(all) do
                if label ~= me then out[#out + 1] = label end
            end
            return out
        end,
    }
    if kind == "aura" then
        bar.getLabel = function()
            if UFO.GetTemplate(live(), "aura") == UFO.FOLLOW_PARTY then return L["Same as Party Frames"] end
            return nil
        end
        bar.leadItems = {
            { label = L["Same as Party Frames"], onClick = function() UFO.PickTemplate(unit, "aura", UFO.FOLLOW_PARTY) end },
        }
    end
    local target = {
        getName = name,
        db = db,
        sizeDB = db,
        bar = bar,
        onChange = function()
            if kind == "text" then UFO.ApplyTemplateRequests(unit) end
            UFO.PushLinks(unit)
            DesignerChanged(kind)
            UFO.RefreshLinkMarks()
            if kind == "text" then UFO.RefreshTextStyleNote(unit) end
        end,
    }
    if kind == "text" then UFO.AddTextPreviewFrame(target, unit) end
    return target
end






function UFO.ApplyTemplateRequests(unit, name)
    local UF = DF.UnitFrames
    local db = UF and UF:GetUnitDB(unit)
    local lib = DF.GetTextDesignerPresets and DF:GetTextDesignerPresets()
    name = name or (db and UF:UnitTemplate(unit, "text"))
    local cfg = lib and name and lib[name]
    if type(cfg) == "table" and cfg.dimPortraitOnHover and not db.portraitDimHover then
        db.portraitDimHover = true
    end
end








function UFO.AddTextPreviewFrame(target, unit)
    local UF = DF.UnitFrames
    if not UF then return end


    target.ringAnchors = true


    target.petTokens = (unit == "pet" and DF.IS_FOREVER) and true or nil
    target.getSizeDB = function() return UF.FrameDB and UF:FrameDB(unit) or UF:GetUnitDB(unit) end
    target.decorateMock = function(mock, chrome)
        local R = UF.Rings
        if R and R.DecorateMock then
            R.DecorateMock(mock, UF.FrameDB and UF:FrameDB(unit) or UF:GetUnitDB(unit), chrome)
        end
    end
end


UFO.DESIGNER_MIN_H = 420








function UFO.AddDesignerSlot(self, db, Add, unit, kind)
    local slot = CreateFrame("Frame", nil, self.child)
    slot.child = CreateFrame("Frame", nil, slot)
    slot.child:SetAllPoints()
    slot.layoutFill = true
    slot.dfDesignerSlot = kind
    local built = false
    local opts
    local function Show()
        if not slot:IsVisible() then return end
        if built then


            if kind == "text" and DF.BuildTextDesignerPage then
                DF.BuildTextDesignerPage(GUI, slot, db, nil, nil, opts)
            end
            if slot.RefreshStates then slot:RefreshStates() end
            return
        end
        built = true
        opts = { target = UFO.DesignerTarget(unit, kind) }
        if kind == "aura" then
            if DF.BuildAuraDesignerPage then DF.BuildAuraDesignerPage(GUI, slot, db, nil, nil, opts) end
        elseif DF.BuildTextDesignerPage then
            DF.BuildTextDesignerPage(GUI, slot, db, nil, nil, opts)
        end
    end
    slot:SetScript("OnShow", Show)
    slot:SetScript("OnSizeChanged", function()
        if built and slot.RefreshStates and slot:IsVisible() then slot:RefreshStates() end
    end)
    slot.dfShowDesigner = Show
    Add(slot, UFO.DESIGNER_MIN_H, "both")
    if C_Timer and C_Timer.After then C_Timer.After(0, Show) end
    return slot
end


function UFO.TextStyleLine(unit)
    local UF = DF.UnitFrames
    local db = UF and UF:GetUnitDB(unit)
    local style = (db and db.frameStyle == "RING") and L["Ring"] or L["Bars"]
    return format(L["%s style: %s"], style, (UF and UF:UnitTemplate(unit, "text")) or DF.DEFAULT_PRESET or "")
end

UFO.textStyleNotes = {}
function UFO.RefreshTextStyleNote(unit)
    local note = UFO.textStyleNotes[unit]
    if note and note.SetText then note:SetText(UFO.TextStyleLine(unit)) end
end

function UFO.BuildTextPage(self, db, Add, rec, unit)
    UFO.AddPageHead(self, rec, unit, Add)
    local note = GUI:CreateLabel(self.child, UFO.TextStyleLine(unit), 400)
    UFO.textStyleNotes[unit] = note
    note:SetScript("OnShow", function() UFO.RefreshTextStyleNote(unit) end)
    Add(note, 22, "both")
    UFO.AddDesignerSlot(self, db, Add, unit, "text")
end



function UFO.BuildAuraDesignerPage(self, db, Add, rec, unit)
    UFO.AddPageHead(self, rec, unit, Add)
    UFO.AddDesignerSlot(self, db, Add, unit, "aura")
end


function UFO.DesignerPageMinWidth()
    return 850 + (GUI.RailWidth or 0)
end






UFO.VIS_SHOW = {
    { key = "visCombat",         label = function() return L["In Combat"] end },
    { key = "visNoCombat",       label = function() return L["Out of Combat"] end },
    { key = "visGroup",          label = function() return L["In a Group"] end },
    { key = "visParty",          label = function() return L["Party"] end },
    { key = "visRaid",           label = function() return L["Raid"] end },
    { key = "visSolo",           label = function() return L["Solo"] end },
    { key = "visInstance",       label = function() return L["In an Instance"] end },
    { key = "visResting",        label = function() return L["Resting"] end },
    { key = "visHasTarget",      label = function() return L["Have a Target"] end },
    { key = "visHasEnemyTarget", label = function() return L["Have a Hostile Target"] end },
}
UFO.VIS_HIDE = {
    { key = "visHidePetBattle", label = function() return L["In a Pet Battle"] end },
    { key = "visHideVehicle",   label = function() return L["In a Vehicle"] end },
    { key = "visHideMounted",   label = function() return L["Mounted"] end },
    { key = "visHideSkyriding", label = function() return L["Skyriding"] end },
    { key = "visHideResting",   label = function() return L["Resting"] end },
}

function UFO.VisControlShown(rec, unit, key)
    local hide = rec and rec.hide and rec.hide[key]
    return not (hide and hide[unit])
end

local function AlwaysOnTest(d) return d and d.visAlways ~= false end

function UFO.BuildVisibilityPage(self, db, Add, rec, unit)
    UFO.AddPageHead(self, rec, unit, Add)
    local Open, Close = Tools(self, Add)
    local function changed() self:RefreshStates(); RefreshFrames() end

    local AlwaysOn = UFO.Gate(L["Always"], AlwaysOnTest, nil, "off")

    local band = Open(L["Show When"], "uf_vis_show", 1,
        function(d) return AlwaysOnTest(d) and L["Always"] or L["Custom"] end, "visibility")
    band:AddWidget(GUI:CreateCheckbox(self.child, L["Always"], db, "visAlways", changed), 30)
    for _, c in ipairs(UFO.VIS_SHOW) do
        if UFO.VisControlShown(rec, unit, c.key) then
            local w = GUI:CreateCheckbox(self.child, c.label(), db, c.key, changed)
            w.disableOn = AlwaysOn
            band:AddWidget(w, 30)
        end
    end
    band:AddWidget(GUI:CreateLabel(self.child,
        L["Untick Always to choose conditions. Any ticked condition shows the frame."], 250), 30)
    Close(band)

    band = Open(L["Hide When"], "uf_vis_hide", 1, nil, "visibility")
    for _, c in ipairs(UFO.VIS_HIDE) do
        if UFO.VisControlShown(rec, unit, c.key) then
            band:AddWidget(GUI:CreateCheckbox(self.child, c.label(), db, c.key, changed), 30)
        end
    end
    Close(band)
end

















function UFO.CardShown(rec, unit, key)
    local c = rec and rec.cards and rec.cards[key]
    if not c then return true end
    return c[unit] and true or false
end

local function PointOptions()
    return { TOPLEFT = L["Top Left"], TOP = L["Top"], TOPRIGHT = L["Top Right"],
             LEFT = L["Left"], CENTER = L["Center"], RIGHT = L["Right"],
             BOTTOMLEFT = L["Bottom Left"], BOTTOM = L["Bottom"], BOTTOMRIGHT = L["Bottom Right"],
             _order = { "TOPLEFT", "TOP", "TOPRIGHT", "LEFT", "CENTER", "RIGHT",
                        "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT" } }
end
UFO.PointOptions = PointOptions


function UFO.EditChildInMover(unit, kind)
    local UF = DF.UnitFrames
    local M = UF and UF.Mover
    local key = unit .. "." .. kind
    if M and M.lib and M.children and M.children[key] then
        M.lib:Unlock({ addon = M.ADDON_KEY, keys = { key } })
        return true
    end
    if DF.Say then DF:Say(L["DandersMover is disabled"]) end
    return false
end



function UFO.ChildFollowing(unit, kind)
    local M = DF.UnitFrames and DF.UnitFrames.Mover
    return M and M.IsChildFollowing and M:IsChildFollowing(unit, kind) or false
end

function UFO.SetChildFollowing(unit, kind, v)
    local M = DF.UnitFrames and DF.UnitFrames.Mover
    if M and M.SetChildFollowing then return M:SetChildFollowing(unit, kind, v) end
    return false
end



local function BorderControls(self, band, db, prefix, changed, featureOff)
    local off = UFO.Gate(L["Show Border"], function(d) return d and d[prefix .. "BorderEnabled"] == false end, featureOff)
    local w = band:AddWidget(GUI:CreateSlider(self.child, L["Border Thickness"], 1, 8, 1, db, prefix .. "BorderSize", changed), 55)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateColorPicker(self.child, L["Border Color"], db, prefix .. "BorderColor", true, changed), 30)
    w.disableOn = off
end

local function BorderToggle(db, prefix, changed)
    return { db = db, key = prefix .. "BorderEnabled", label = L["Show Border"], onChanged = changed }
end

local function OnOff(d, key) return (d and d[key]) and L["On"] or L["Off"] end


local function DetachedControls(self, band, unit, kind, changed, off, attached)
    local w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Follow the Frame"], nil, nil, nil,
        function() return UFO.ChildFollowing(unit, kind) end,
        function(v) UFO.SetChildFollowing(unit, kind, v); changed() end), 30)
    w.disableOn, w.hideOn = off, attached
    w.tooltip = L["Keeps the detached bar pinned to its frame's edge, so it moves when the frame moves. Off leaves it where you put it on screen."]
    w = band:AddWidget(GUI:CreateButtonRow(self.child, {
        { label = L["Edit in Mover"], width = 120, icon = "open_with",
          onClick = function() UFO.EditChildInMover(unit, kind) end },
    }, { width = 250 }), 30)
    w.disableOn, w.hideOn = off, attached
end

function UFO.BuildCastBarPage(self, db, Add, rec, unit)
    UFO.AddPageHead(self, rec, unit, Add)
    local Open, Close = Tools(self, Add)
    local function changed() self:RefreshStates(); RefreshFrames() end
    local function shown(key) return UFO.VisControlShown(rec, unit, key) end
    local off = UFO.Gate(L["Cast Bar"], function(d) return not (d and d.castbarEnabled) end)
    local function detached(d) return d and d.castbarDetached end
    local function attached(d) return not detached(d) end
    local w

    local band = Open(L["Settings"], "uf_cb_settings", 1, function(d) return OnOff(d, "castbarEnabled") end,
        "settings", { db = db, key = "castbarEnabled", label = L["Enable Cast Bar"], onChanged = changed })
    for _, c in ipairs({
        { "castbarHideIdle", L["Hide When Not Casting"] },
        { "castbarLatency", L["Show Latency"],
          L["Shades the end of the bar by your current network delay. You can queue your next spell once the fill reaches the shaded part."] },
        { "castbarEmpower", L["Show Empower Stages"] },
        { "castbarKickTick", L["Show Kick-Ready Mark"],
          L["While your interrupt is on cooldown, a mark shows where in the enemy's cast it comes back. If the mark is before the end, you can still interrupt in time."] },
        { "castbarPriorityHighlight", L["Glow Important Spells"],
          L["Puts a glow round the bar when the game marks the spell as important, usually one worth interrupting or avoiding."] },
    }) do
        if shown(c[1]) then
            w = band:AddWidget(GUI:CreateCheckbox(self.child, c[2], db, c[1], changed), 30)
            w.disableOn = off
            if c[3] then w.tooltip = c[3] end
        end
    end
    Close(band)

    band = Open(L["Size"], "uf_cb_size", 1, function(d)
        local wtxt = (d and d.castbarMatchWidth ~= false) and L["Frame"] or tostring(d and d.castbarWidth or "")
        return format("%s x %s", wtxt, tostring(d and d.castbarHeight or ""))
    end, "size")
    w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Match Frame Width"], db, "castbarMatchWidth", changed), 30)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Width"], 40, 600, 1, db, "castbarWidth", changed), 55)
    w.disableOn = off
    w.hideOn = function(d) return d and d.castbarMatchWidth ~= false end
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Height"], 6, 60, 1, db, "castbarHeight", changed), 55)
    w.disableOn = off
    Close(band)

    band = Open(L["Position"], "uf_cb_position", 1,
        function(d) return detached(d) and L["Detached"] or L["Attached"] end, "position")

    if shown("castbarDetached") then
        w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Detach"], db, "castbarDetached", changed), 30)
        w.disableOn = off
        w.tooltip = L["Frees the cast bar from the frame so you can place it anywhere with the mover. Off keeps it just above or below the frame."]
    end
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Anchor"],
        { BOTTOM = L["Bottom"], TOP = L["Top"], _order = { "BOTTOM", "TOP" } }, db, "castbarSide", changed), 55)
    w.disableOn, w.hideOn = off, detached
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Gap"], 0, 30, 1, db, "castbarGap", changed), 55)
    w.disableOn, w.hideOn = off, detached
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset X"], -100, 100, 1, db, "castbarX", changed), 55)
    w.disableOn, w.hideOn = off, detached
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset Y"], -100, 100, 1, db, "castbarY", changed), 55)
    w.disableOn, w.hideOn = off, detached
    DetachedControls(self, band, unit, "castbar", changed, off, attached)
    Close(band)

    band = Open(L["Bar Style"], "uf_cb_style", 2, nil, "appearance")
    w = band:AddWidget(GUI:CreateTextureDropdown(self.child, L["Texture"], db, "castbarTexture", changed), 55)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateTextureDropdown(self.child, L["Background Texture"], db, "castbarBgTexture", changed), 55)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateColorPicker(self.child, L["Background Color"], db, "castbarBgColor", true, changed), 30)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Reverse Fill"], db, "castbarReverse", changed), 30)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Show Spark"], db, "castbarSpark", changed), 30)
    w.disableOn = off
    Close(band)

    band = Open(L["Colors"], "uf_cb_colors", 2, nil, "colours")
    for _, c in ipairs({
        { "castbarColor", L["Interruptible"] },
        { "castbarNonInterruptibleColor", L["Not Interruptible"] },
        { "castbarChannelColor", L["Channel"] },
        { "castbarFailedColor", L["Interrupted / Failed"] },
        { "castbarKickNotReadyColor", L["Kick Not Ready"],
          L["Fill colour used while your interrupt is still on cooldown. Needs Show Kick-Ready Mark on."] },
        { "castbarPriorityHighlightColor", L["Important Glow"] },
    }) do
        if shown(c[1]) then
            w = band:AddWidget(GUI:CreateColorPicker(self.child, c[2], db, c[1], false, changed), 30)
            w.disableOn = off
            if c[3] then w.tooltip = c[3] end
        end
    end
    if shown("castbarClassColor") then
        w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Use Class Color"], db, "castbarClassColor", changed), 30)
        w.disableOn = off
    end
    Close(band)

    band = Open(L["Icon"], "uf_cb_icon", 2, nil, "appearance",
        { db = db, key = "castbarShowIcon", label = L["Show Icon"], onChanged = changed })
    local iconOff = UFO.Gate(L["Show Icon"], function(d) return d and d.castbarShowIcon == false end, off)
    if shown("castbarIconSide") then
        w = band:AddWidget(GUI:CreateDropdown(self.child, L["Anchor"],
            { LEFT = L["Left"], RIGHT = L["Right"], _order = { "LEFT", "RIGHT" } }, db, "castbarIconSide", changed), 55)
        w.disableOn = iconOff
    end
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Size (0 = bar height)"], 0, 60, 1, db, "castbarIconSize", changed), 55)
    w.disableOn = iconOff
    Close(band)

    band = Open(L["Border"], "uf_cb_border", 2, nil, "border", BorderToggle(db, "castbar", changed))
    BorderControls(self, band, db, "castbar", changed, off)
    Close(band)

    band = Open(L["Spell Name"], "uf_cb_spell", 1, nil, "text",
        { db = db, key = "castbarShowSpell", label = L["Show Spell Name"], onChanged = changed })
    local spellOff = UFO.Gate(L["Show Spell Name"], function(d) return d and d.castbarShowSpell == false end, off)
    w = band:AddWidget(GUI:CreateFontDropdown(self.child, L["Font"], db, "castbarSpellFont", changed), 55)
    w.disableOn = spellOff
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Font Size"], 6, 32, 1, db, "castbarSpellFontSize", changed), 55)
    w.disableOn = spellOff
    w = band:AddWidget(GUI:CreateOutlineDropdown(self.child, L["Outline"], db, "castbarSpellOutline", changed), 55)
    w.disableOn = spellOff
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Anchor"], PointOptions(), db, "castbarSpellAnchor", changed), 55)
    w.disableOn = spellOff
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset X"], -100, 100, 1, db, "castbarSpellX", changed), 55)
    w.disableOn = spellOff
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset Y"], -100, 100, 1, db, "castbarSpellY", changed), 55)
    w.disableOn = spellOff
    w = band:AddWidget(GUI:CreateColorPicker(self.child, L["Color"], db, "castbarSpellColor", false, changed), 30)
    w.disableOn = spellOff
    if UFO.CardShown(rec, unit, "spell_target") then
        w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Show Spell Target"], db, "castbarShowTarget", changed), 30)
        w.disableOn = spellOff
    end
    Close(band)

    band = Open(L["Timer"], "uf_cb_timer", 1, nil, "timer",
        { db = db, key = "castbarShowTimer", label = L["Show Timer"], onChanged = changed })
    local timerOff = UFO.Gate(L["Show Timer"], function(d) return d and d.castbarShowTimer == false end, off)
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Format"], {
        REMAINING = L["Remaining"], REMAINING_TOTAL = L["Remaining / Total"], ELAPSED = L["Elapsed"],
        _order = { "REMAINING", "REMAINING_TOTAL", "ELAPSED" } }, db, "castbarTimerFormat", changed), 55)
    w.disableOn = timerOff
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Decimals"], 0, 2, 1, db, "castbarTimerDecimals", changed), 55)
    w.disableOn = timerOff
    w = band:AddWidget(GUI:CreateFontDropdown(self.child, L["Font"], db, "castbarTimerFont", changed), 55)
    w.disableOn = timerOff
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Font Size"], 6, 32, 1, db, "castbarTimerFontSize", changed), 55)
    w.disableOn = timerOff
    w = band:AddWidget(GUI:CreateOutlineDropdown(self.child, L["Outline"], db, "castbarTimerOutline", changed), 55)
    w.disableOn = timerOff
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Anchor"], PointOptions(), db, "castbarTimerAnchor", changed), 55)
    w.disableOn = timerOff
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset X"], -100, 100, 1, db, "castbarTimerX", changed), 55)
    w.disableOn = timerOff
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset Y"], -100, 100, 1, db, "castbarTimerY", changed), 55)
    w.disableOn = timerOff
    w = band:AddWidget(GUI:CreateColorPicker(self.child, L["Color"], db, "castbarTimerColor", false, changed), 30)
    w.disableOn = timerOff
    Close(band)
end

function UFO.BuildClassPowerPage(self, db, Add, rec, unit)
    UFO.AddPageHead(self, rec, unit, Add)
    local Open, Close = Tools(self, Add)
    local function changed() self:RefreshStates(); RefreshFrames() end
    local off = UFO.Gate(L["Class Power"], function(d) return not (d and d.classPowerEnabled) end)
    local function detached(d) return d and d.classPowerDetached end
    local function attached(d) return not detached(d) end
    local w

    local band = Open(L["Settings"], "uf_cp_settings", 1, function(d) return OnOff(d, "classPowerEnabled") end,
        "settings", { db = db, key = "classPowerEnabled", label = L["Enable Class Power"], onChanged = changed })
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Display Mode"],
        { PIPS = L["Pips"], BAR = L["Single Bar"], _order = { "PIPS", "BAR" } }, db, "classPowerMode", changed), 55)
    w.disableOn = off
    w.tooltip = L["Pips shows one block per point. Single Bar shows one bar that fills up."]
    w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Hide When Empty"], db, "classPowerHideEmpty", changed), 30)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Hide Out of Combat"], db, "classPowerHideOOC", changed), 30)
    w.disableOn = off
    Close(band)

    band = Open(L["Class Options"], "uf_cp_class", 1, nil, "settings")
    w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Death Knight Runes"], db, "classPowerRunes", changed), 30)
    w.disableOn = off
    w.tooltip = L["Shows a Death Knight's six runes, each refilling on its own. Off shows nothing on a Death Knight."]
    w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Brewmaster Stagger"], db, "classPowerStagger", changed), 30)
    w.disableOn = off
    w.tooltip = L["Shows a Brewmaster's staggered damage as a bar that turns from green to yellow to red as it grows. Off shows nothing on a Brewmaster."]
    Close(band)

    band = Open(L["Size"], "uf_cp_size", 1, nil, "size")
    w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Match Frame Width"], db, "classPowerMatchWidth", changed), 30)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Width"], 40, 600, 1, db, "classPowerWidth", changed), 55)
    w.disableOn = off
    w.hideOn = function(d) return d and d.classPowerMatchWidth ~= false end
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Height"], 2, 30, 1, db, "classPowerHeight", changed), 55)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Pip Gap"], 0, 10, 1, db, "classPowerGap", changed), 55)
    w.disableOn = off
    Close(band)

    band = Open(L["Position"], "uf_cp_position", 1,
        function(d) return detached(d) and L["Detached"] or L["Attached"] end, "position")
    w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Detach"], db, "classPowerDetached", changed), 30)
    w.disableOn = off
    w.tooltip = L["Frees the class power from the frame so you can place it anywhere with the mover. Off keeps it just above or below the frame."]
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Anchor"],
        { TOP = L["Top"], BOTTOM = L["Bottom"], _order = { "TOP", "BOTTOM" } }, db, "classPowerPosition", changed), 55)
    w.disableOn, w.hideOn = off, detached
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset X"], -100, 100, 1, db, "classPowerX", changed), 55)
    w.disableOn, w.hideOn = off, detached
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset Y"], -100, 100, 1, db, "classPowerY", changed), 55)
    w.disableOn, w.hideOn = off, detached
    DetachedControls(self, band, unit, "classpower", changed, off, attached)
    Close(band)

    band = Open(L["Bar Style"], "uf_cp_style", 2, nil, "appearance")
    w = band:AddWidget(GUI:CreateTextureDropdown(self.child, L["Texture"], db, "classPowerTexture", changed), 55)
    w.disableOn = off
    Close(band)

    band = Open(L["Colors"], "uf_cp_colors", 2, nil, "colours")
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Color Mode"],
        { CLASS = L["Class"], POWER = L["Power Type"], CUSTOM = L["Custom"], _order = { "CLASS", "POWER", "CUSTOM" } },
        db, "classPowerColorMode", changed), 55)
    w.disableOn = off
    w.tooltip = L["Class uses your class colour, Power Type uses the game's own colour for that resource, and Custom uses one colour you pick."]
    w = band:AddWidget(GUI:CreateColorPicker(self.child, L["Custom Color"], db, "classPowerColor", false, changed), 30)
    w.disableOn = off
    w.hideOn = function(d) return not (d and d.classPowerColorMode == "CUSTOM") end
    w = band:AddWidget(GUI:CreateColorPicker(self.child, L["Empty Pip"], db, "classPowerEmptyColor", true, changed), 30)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateColorPicker(self.child, L["Charged Pip"], db, "classPowerChargedColor", false, changed), 30)
    w.disableOn = off
    w.tooltip = L["Colour for charged combo points, which some Rogue talents create."]
    Close(band)

    band = Open(L["Border"], "uf_cp_border", 2, nil, "border", BorderToggle(db, "classPower", changed))
    BorderControls(self, band, db, "classPower", changed, off)
    Close(band)
end


function UFO.PortraitShapes()
    return { SQUARE = L["Square"], CIRCLE = L["Circle"], ROUNDED = L["Rounded Corners"],
             _order = { "SQUARE", "CIRCLE", "ROUNDED" } }
end

function UFO.PortraitModes()
    return { ["3D"] = L["3D Model"], ["2D"] = L["2D Portrait"], CLASS = L["Class Icon"], SPEC = L["Spec Icon"],
             _order = { "3D", "2D", "CLASS", "SPEC" } }
end

function UFO.BuildPortraitPage(self, db, Add, rec, unit)
    UFO.AddPageHead(self, rec, unit, Add)
    local Open, Close = Tools(self, Add)
    local function changed() self:RefreshStates(); RefreshFrames() end
    local function shown(key) return UFO.VisControlShown(rec, unit, key) end
    local off = UFO.Gate(L["Portrait"], function(d) return not (d and d.portraitEnabled) end)
    local w

    local band = Open(L["Settings"], "uf_po_settings", 1, function(d)
        if not (d and d.portraitEnabled) then return L["Off"] end
        return UFO.PortraitModes()[d.portraitMode or "3D"] or ""
    end, "settings", { db = db, key = "portraitEnabled", label = L["Show Portrait"], onChanged = changed })
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Style"], UFO.PortraitModes(), db, "portraitMode", changed), 55)
    w.disableOn = off
    if shown("portraitNpcMode") then
        w = band:AddWidget(GUI:CreateDropdown(self.child, L["For NPCs Use"],
            { ["3D"] = L["3D Model"], ["2D"] = L["2D Portrait"], _order = { "3D", "2D" } }, db, "portraitNpcMode", changed), 55)
        w.disableOn = off
        w.hideOn = function(d) return not (d and (d.portraitMode == "CLASS" or d.portraitMode == "SPEC")) end
        w.tooltip = L["Class and Spec Icons have nothing to show for an NPC, so choose what NPCs show instead."]
    end
    if shown("portraitDesatDead") then
        w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Desaturate When Dead"], db, "portraitDesatDead", changed), 30)
        w.disableOn = off
    end
    Close(band)

    band = Open(L["Size & Position"], "uf_po_position", 1, nil, "position")
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Anchor"], {
        LEFT = L["Left"], RIGHT = L["Right"], INSIDE_LEFT = L["Inside Left"], INSIDE_RIGHT = L["Inside Right"],
        _order = { "LEFT", "RIGHT", "INSIDE_LEFT", "INSIDE_RIGHT" } }, db, "portraitSide", changed), 55)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Size (0 = frame height)"], -60, 100, 1, db, "portraitSize", changed), 55)
    w.disableOn = off
    w.tooltip = L["Added to the frame's height. 0 makes the portrait as tall as the frame, negative values shrink it and positive values grow it."]
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset X"], -100, 100, 1, db, "portraitX", changed), 55)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset Y"], -100, 100, 1, db, "portraitY", changed), 55)
    w.disableOn = off
    Close(band)

    band = Open(L["Look"], "uf_po_look", 2, nil, "appearance")
    local function not3D(d) return not (d and (d.portraitMode or "3D") == "3D") end
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Shape"], UFO.PortraitShapes(), db, "portraitShape", changed), 55)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Alpha"], 0, 1, 0.05, db, "portraitAlpha", changed), 55)
    w.disableOn = off
    w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Dim on Hover"], db, "portraitDimHover", changed), 30)
    w.disableOn = off
    w.tooltip = L["Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."]
    w = band:AddWidget(GUI:CreateSlider(self.child, L["3D Zoom"], 0.5, 1.5, 0.05, db, "portrait3DZoom", changed), 55)
    w.disableOn, w.hideOn = off, not3D
    w = band:AddWidget(GUI:CreateSlider(self.child, L["3D Rotation"], -180, 180, 1, db, "portrait3DRotation", changed), 55)
    w.disableOn, w.hideOn = off, not3D
    w = band:AddWidget(GUI:CreateColorPicker(self.child, L["Background Color"], db, "portraitBgColor", true, changed), 30)
    w.disableOn = off
    if shown("portraitMirror") then
        w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Mirror"], db, "portraitMirror", changed), 30)
        w.disableOn = off
    end
    Close(band)

    band = Open(L["Border"], "uf_po_border", 2, nil, "border", BorderToggle(db, "portrait", changed))
    BorderControls(self, band, db, "portrait", changed, off)
    Close(band)
end
















function UFO.FrameStyleOptions()
    return { BARS = L["Bars"], RING = L["Ring"], _order = { "BARS", "RING" } }
end


function UFO.TextTemplateOptions()
    local opts, order = {}, {}
    for _, name in ipairs((DF.ListDesignerPresets and DF:ListDesignerPresets("text")) or {}) do
        opts[name] = name
        order[#order + 1] = name
    end
    opts._order = order
    return opts
end

function UFO.RingPortrait3DOptions()
    return { FIT = L["Fit Inside"], COVER = L["Fill and Cover Corners"], ["2D"] = L["2D Portrait"],
             _order = { "FIT", "COVER", "2D" } }
end

function UFO.RingBarOptions()
    return { HEALTH = L["Health"], POWER = L["Power"], CLASSPOWER = L["Class Power"],
             SHIELD = L["Absorb Shield"], HEALABSORB = L["Heal Absorb"], INCOMING = L["Heal Prediction"],
             _order = { "HEALTH", "POWER", "CLASSPOWER", "SHIELD", "HEALABSORB", "INCOMING" } }
end


function UFO.RingUnitHasAmount(unit, bar)
    local R = DF.UnitFrames and DF.UnitFrames.Rings
    return not R or R.UnitHasAmount(unit, bar)
end



function UFO.RingBarOptionsFor(unit)
    local o = UFO.RingBarOptions()
    local order = {}
    for _, bar in ipairs(o._order) do
        local amount = bar == "SHIELD" or bar == "HEALABSORB" or bar == "INCOMING"
        if not amount or UFO.RingUnitHasAmount(unit, bar) then order[#order + 1] = bar end
    end
    o._order = order
    return o
end


function UFO.RingPositionOptions(coverage)
    local o = { TOP = L["Top"], BOTTOM = L["Bottom"], LEFT = L["Left"], RIGHT = L["Right"],
                _order = { "TOP", "BOTTOM", "LEFT", "RIGHT" } }
    if coverage == "QUARTER" then
        o.TOPLEFT, o.TOPRIGHT, o.BOTTOMLEFT, o.BOTTOMRIGHT = L["Top Left"], L["Top Right"], L["Bottom Left"], L["Bottom Right"]
        o._order = { "TOP", "BOTTOM", "LEFT", "RIGHT", "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }
    end
    return o
end


function UFO.RingList(db)
    local t = db and db.rings
    if type(t) ~= "table" then
        t = {}
        if db then db.rings = t end
    end
    return t
end

UFO.RING_MAX = 8
UFO.RING_SECTION_MAX = 4


function UFO.RingMove(list, i, dir)
    local j = i + dir
    if not (list[i] and list[j]) then return false end
    list[i], list[j] = list[j], list[i]
    return true
end

function UFO.RingAdd(list)
    if #list >= UFO.RING_MAX then return false end
    list[#list + 1] = { thickness = 4, gap = 2, sections = { { bar = "POWER", coverage = "FULL", position = "TOP" } } }
    return true
end

function UFO.RingRemove(list, i)
    if #list <= 1 or not list[i] then return false end
    table.remove(list, i)
    return true
end

function UFO.RingSectionAdd(ring)
    if type(ring.sections) ~= "table" then ring.sections = {} end
    if #ring.sections >= UFO.RING_SECTION_MAX then return false end
    ring.sections[#ring.sections + 1] = { bar = "HEALTH", coverage = "HALF", position = "LEFT" }
    return true
end

function UFO.RingSectionRemove(ring, j)
    if type(ring.sections) ~= "table" or not ring.sections[j] then return false end
    table.remove(ring.sections, j)
    return true
end


function UFO.RingToggleOpen(open, ring)
    if open == ring then return nil end
    return ring
end


function UFO.RingSetCoverage(sec, coverage)
    sec.coverage = coverage
    if not UFO.RingPositionOptions(coverage)[sec.position or "TOP"] then sec.position = "TOP" end
end


function UFO.RingSectionText(sec)
    local name = UFO.RingBarOptions()[sec.bar or "HEALTH"] or L["Health"]
    local coverage = sec.coverage or "FULL"
    if coverage == "FULL" then return format(L["%s - Full ring"], name) end
    local where = UFO.RingPositionOptions("QUARTER")[sec.position or "TOP"] or L["Top"]
    return format(coverage == "HALF" and L["%s - %s half"] or L["%s - %s quarter"], name, where)
end


function UFO.RingSummary(ring)
    local parts = {}
    for _, sec in ipairs(type(ring.sections) == "table" and ring.sections or {}) do
        parts[#parts + 1] = UFO.RingSectionText(sec)
    end
    if #parts == 0 then return L["No bars"] end
    return concat(parts, " + ")
end



function UFO.RingShapeKey(list)
    local parts = { tostring(list) }
    for i, ring in ipairs(list) do
        parts[#parts + 1] = tostring(ring) .. ":" .. (type(ring.sections) == "table" and #ring.sections or 0)
    end
    return concat(parts, "|")
end










function UFO.CreateItemBar(parent, opts)
    local icons = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"
    local bar = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    bar:SetHeight(opts.height or 28)
    bar.fullRow = true
    local ce, cb = GUI.Colors.element, GUI.Colors.border
    GUI:CreateElementBackdrop(bar, { bgColor = { ce.r, ce.g, ce.b, 1 }, borderColor = { cb.r, cb.g, cb.b, 0.3 } })
    bar.dfOn = true

    if opts.onUp then
        bar.upBtn = GUI:CreateGlyphButton(bar, {
            width = 20, height = 13, iconSize = 12, texture = icons .. "expand_more.png", rotation = math.pi,
            tooltip = opts.moveTips and opts.moveTips.up, onClick = function() opts.onUp(bar) end,
        })
        bar.upBtn:SetPoint("TOPLEFT", 2, -1)
    end
    if opts.onDown then
        bar.downBtn = GUI:CreateGlyphButton(bar, {
            width = 20, height = 13, iconSize = 12, texture = icons .. "expand_more.png",
            tooltip = opts.moveTips and opts.moveTips.down, onClick = function() opts.onDown(bar) end,
        })
        bar.downBtn:SetPoint("BOTTOMLEFT", 2, 1)
    end
    bar.removeBtn = GUI:CreateCloseButton(bar, {
        size = 16, tone = "danger", tooltip = opts.removeTip, onClick = function() opts.onRemove(bar) end,
    })
    bar.removeBtn:SetPoint("RIGHT", bar, "RIGHT", -6, 0)
    local rightOf = bar.removeBtn
    if opts.onCustomise then
        bar.custBtn = CreateFrame("Button", nil, bar, "BackdropTemplate")
        bar.custBtn:SetPoint("RIGHT", bar.removeBtn, "LEFT", -6, 0)
        GUI:StyleButton(bar.custBtn, { width = 70, height = 18, text = L["Customise"], tinted = true })
        GUI:SetSettingsFont(bar.custBtn.Text, 9, "")
        bar.custBtn:SetScript("OnClick", function() opts.onCustomise(bar) end)
        rightOf = bar.custBtn
    end
    bar.text = bar:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(bar.text, 10, "")
    bar.text:SetPoint("LEFT", bar, "LEFT", opts.onUp and 26 or 8, 0)
    bar.text:SetPoint("RIGHT", rightOf, "LEFT", -6, 0)
    bar.text:SetJustifyH("LEFT")
    bar.text:SetWordWrap(false)
    local ct = GUI.Colors.text
    bar.text:SetTextColor(ct.r, ct.g, ct.b)

    local function Apply()
        local st, on = bar.dfState or {}, bar.dfOn
        bar.text:SetAlpha(on and 1 or 0.4)
        if bar.upBtn then
            bar.upBtn:SetShown(st.canUp and true or false)
            bar.upBtn:SetGlyphEnabled(on)
        end
        if bar.downBtn then
            bar.downBtn:SetShown(st.canDown and true or false)
            bar.downBtn:SetGlyphEnabled(on)
        end
        if bar.custBtn then bar.custBtn:SetEnabled(on) end
        bar.removeBtn:SetEnabled((on and st.canRemove ~= false) and true or false)
    end

    function bar:Paint(st)
        self.dfState = st
        self.text:SetText(st.text or "")
        if self.custBtn and self.custBtn.Text then
            self.custBtn.Text:SetText(st.open and L["Done"] or L["Customise"])
        end
        Apply()
    end


    function bar:SetEnabled(on)
        self.dfOn = on and true or false
        Apply()
    end


    bar:EnableMouse(true)
    bar:SetScript("OnEnter", function(self)
        local st = self.dfState or {}
        local lines
        local reason = GUI.ResolveDisableReason and GUI.ResolveDisableReason(GUI, self)
        if reason then lines = { reason } end
        if st.plain then GUI:ShowTooltip(self, { title = st.plain, lines = lines }) end
    end)
    bar:SetScript("OnLeave", function() GUI:HideTooltip() end)
    return bar
end




function UFO.CreateAddRow(parent, text, onClick)
    local row = CreateFrame("Frame", nil, parent)
    row:SetHeight(24)
    row.fullRow = true
    local btn = CreateFrame("Button", nil, row, "BackdropTemplate")
    GUI:StyleButton(btn, { width = 110, height = 22, primary = true, text = text,
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\add.png", size = 14 } })
    btn:SetPoint("LEFT", row, "LEFT", 0, 0)
    btn:SetScript("OnClick", function()
        if PlaySound and SOUNDKIT then PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON) end
        onClick()
    end)
    row.button = btn
    function row:SetEnabled(on) btn:SetEnabled(on and true or false) end
    return row
end


function UFO.CreateShapeRow(parent, get, set)
    local row = CreateFrame("Frame", nil, parent)
    row:SetHeight(44)
    local cap = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    cap:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
    cap:SetText(L["Shape"])
    local ct = GUI.Colors.text
    cap:SetTextColor(ct.r, ct.g, ct.b)
    row.label = cap
    local toggle = GUI:CreateSegmentToggle(row, {
        { value = "FULL", label = L["Full"] },
        { value = "HALF", label = L["Half"] },
        { value = "QUARTER", label = L["Quarter"] },
    }, nil, nil, nil, { segmentWidth = 56, height = 18, rounded = true, customGet = get, customSet = set })
    toggle:SetPoint("TOPLEFT", cap, "BOTTOMLEFT", 0, -4)
    row.toggle = toggle
    row.refreshValue = function() toggle:Refresh() end
    function row:SetEnabled(on)
        toggle:SetEnabled(on)
        cap:SetAlpha(on and 1 or 0.4)
    end
    return row
end

function UFO.BuildRingsPage(self, db, Add, rec, unit)
    UFO.AddPageHead(self, rec, unit, Add)
    local Open, Close = Tools(self, Add)
    local function isRing(d) return d and d.frameStyle == "RING" end
    local off = UFO.Explain(function(d) return not isRing(d) end,
        function() return L["Set Frame Style to Ring to change this."] end)
    local function changed()
        self:RefreshStates()
        UFO.PushLinks(unit)
        RefreshFrames()
        UFO.RefreshTextStyleNote(unit)
    end
    local w


    local band = Open(L["Style"], "uf_rings_style", "both", function(d)
        return UFO.FrameStyleOptions()[(d and d.frameStyle) or "BARS"] or ""
    end, "framemodes")
    band:AddWidget(GUI:CreateDropdown(self.child, L["Frame Style"], UFO.FrameStyleOptions(), db, "frameStyle", changed), 55)
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Ring Size"], 24, 256, 1, db, "ringSize", changed), 55)
    w.disableOn = off


    local function not3D(d)
        return not (d and d.portraitEnabled and (d.portraitMode or "3D") == "3D")
    end
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["3D Portrait"], UFO.RingPortrait3DOptions(), db,
        "ringPortrait3D", changed), 55)
    w.disableOn, w.hideOn = off, not3D
    w.tooltip = L["How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."]
    w = band:AddWidget(GUI:CreateLabel(self.child,
        L["Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."], 250), 44)
    w.hideOn = function(d)
        local R = DF.UnitFrames and DF.UnitFrames.Rings
        return not3D(d) or not (d and d.ringPortrait3D == "COVER") or (R and R.CoverAllowed(d))
    end



    local function textTemplate(label, key)
        local function set(v)
            local UF = DF.UnitFrames
            local partner = UF and UF.DetachTemplateLook and UF:DetachTemplateLook(unit, "text", key, v) or nil
            db[key] = v
            UFO.TemplateDetached(unit, "text", partner)
        end
        return band:AddWidget(GUI:CreateDropdown(self.child, label, UFO.TextTemplateOptions(), db, key, function()
            UFO.ApplyTemplateRequests(unit, db[key])
            changed()
        end, nil, set, { optionsFunc = UFO.TextTemplateOptions }), 55)
    end
    textTemplate(L["Bars Text Template"], "textDesignerPreset").tooltip =
        L["The Text Designer template this frame uses while its style is Bars. Each style keeps its own, so switching style also switches the text layout."]
    textTemplate(L["Ring Text Template"], "ringTextDesignerPreset").tooltip =
        L["The Text Designer template this frame uses while its style is Ring. Each style keeps its own, so switching style also switches the text layout."]
    band:AddWidget(GUI:CreateLabel(self.child,
        L["Ring draws health and power as rings round a round portrait, and the frame becomes a square of Ring Size. The cast bar stays a bar."], 250), 70)
    Close(band)

    band = Open(L["Rings"], "uf_rings_list", "both", function(d)
        return format(L["Rings: %d"], #UFO.RingList(d))
    end, "layout")
    UFO.BuildRingList(self, band, db, unit, off)
    Close(band)



    local onHealth = {}
    for _, row in ipairs({ { "SHIELD", L["Absorb Shield"], "ringShowShieldOnHealth" },
                           { "HEALABSORB", L["Heal Absorb"], "ringShowHealAbsorbOnHealth" },
                           { "INCOMING", L["Heal Prediction"], "ringShowIncomingOnHealth" } }) do
        if UFO.RingUnitHasAmount(unit, row[1]) then onHealth[#onHealth + 1] = row end
    end
    if #onHealth > 0 then
        band = Open(L["On the Health Ring"], "uf_rings_on_health", "both", nil, "layout")
        w = band:AddWidget(GUI:CreateLabel(self.child,
            L["A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."], 250), 58)
        w.fullRow = true
        for _, row in ipairs(onHealth) do
            w = band:AddWidget(GUI:CreateCheckbox(self.child, row[2], db, row[3], changed), 30)
            w.disableOn = off
        end
        Close(band)
    end
end




function UFO.BuildRingList(self, band, db, unit, off)
    local R = DF.UnitFrames and DF.UnitFrames.Rings
    local openRing
    local entries = {}
    local bars = {}
    local editor
    local head, addRing
    local lastKey
    local Rebuild

    local function Rings() return UFO.RingList(db) end


    local function Open()
        for i, ring in ipairs(Rings()) do
            if ring == openRing then return ring, i end
        end
        return nil
    end
    local function Sections(ring)
        if type(ring.sections) ~= "table" then ring.sections = {} end
        return ring.sections
    end
    local function Sec(j)
        local ring = Open()
        return ring and Sections(ring)[j] or nil
    end



    local function Track(w, height)
        w.disableOn = w.disableOn or off
        w.disableReason = UFO.gateReasons[w.disableOn]
        band:AddWidget(w, height)
        entries[w] = band.groupChildren[#band.groupChildren]
        return w
    end


    local PaintBars
    local function wrote()
        UFO.PushLinks(unit)
        RefreshFrames()
        PaintBars()
        self:RefreshStates()
    end

    local function reshaped()
        UFO.PushLinks(unit)
        RefreshFrames()
        Rebuild()
    end


    local function RingAt(bar) return Rings()[bar.dfIndex] end
    local function Bar(i)
        local bar = bars[i]
        if bar then return bar end
        bar = Track(UFO.CreateItemBar(self.child, {
            height = 28,
            moveTips = { up = L["Move this ring one step in."], down = L["Move this ring one step out."] },
            removeTip = L["Remove this ring."],
            onUp = function(b) if UFO.RingMove(Rings(), b.dfIndex, -1) then reshaped() end end,
            onDown = function(b) if UFO.RingMove(Rings(), b.dfIndex, 1) then reshaped() end end,
            onCustomise = function(b)
                openRing = UFO.RingToggleOpen(openRing, RingAt(b))
                Rebuild()
            end,
            onRemove = function(b)
                local ring = RingAt(b)
                if UFO.RingRemove(Rings(), b.dfIndex) then
                    if openRing == ring then openRing = nil end
                    reshaped()
                end
            end,
        }), 32)
        bars[i] = bar
        return bar
    end

    PaintBars = function()
        local rings = Rings()
        for i, bar in pairs(bars) do
            local ring = rings[i]
            if ring then
                bar.dfIndex = i
                local plain = UFO.RingSummary(ring)
                local text = format("%d  %s", i, plain)
                if R and R.RingOverlaps(ring) then
                    text = format("%s  |c%s(%s)|r", text, GUI:ToneHex("warning"), L["overlap"])
                end
                bar:Paint({ text = text, plain = plain, canUp = i > 1, canDown = i < #rings,
                            canRemove = #rings > 1, open = ring == openRing })
            end
        end
        local open = Open()
        if editor and open then
            for j, b in ipairs(editor.sections) do
                local sec = Sections(open)[j]
                if sec then
                    b.bar.dfIndex = j
                    local plain = UFO.RingSectionText(sec)
                    b.bar:Paint({ text = format("%d  %s", j, plain), plain = plain })
                end
            end
        end
    end


    local function SectionWidgets(j)
        local e = {}
        e.bar = Track(UFO.CreateItemBar(self.child, {
            height = 24, removeTip = L["Remove this bar."],
            onRemove = function(b)
                local ring = Open()
                if ring and UFO.RingSectionRemove(ring, b.dfIndex) then reshaped() end
            end,
        }), 28)
        e.drop = Track(GUI:CreateDropdown(self.child, L["Bar"], UFO.RingBarOptionsFor(unit), nil, nil, wrote,
            function() local s = Sec(j); return s and s.bar or "HEALTH" end,
            function(v) local s = Sec(j); if s then s.bar = v end end), 55)
        e.shape = Track(UFO.CreateShapeRow(self.child,
            function() local s = Sec(j); return s and s.coverage or "FULL" end,
            function(v)
                local s = Sec(j)
                if s then UFO.RingSetCoverage(s, v) end
                reshaped()
            end), 55)
        e.pos = Track(GUI:CreateDropdown(self.child, L["Position"], UFO.RingPositionOptions("QUARTER"), nil, nil, reshaped,
            function() local s = Sec(j); return s and s.position or "TOP" end,
            function(v) local s = Sec(j); if s then s.position = v end end), 55)
        e.rev = Track(GUI:CreateCheckbox(self.child, L["Reverse Fill"], nil, nil, wrote,
            function() local s = Sec(j); return (s and s.reverse) and true or false end,
            function(v) local s = Sec(j); if s then s.reverse = v and true or nil end end), 30)
        e.rev.tooltip = L["Fill counter-clockwise."]
        e.soft = Track(GUI:CreateSlider(self.child, L["Soft Edge"], 0, 1, 0.05, nil, nil, wrote,
            UFO.LiveSlider(unit, "rings", "rings"), nil,
            function() local s = Sec(j); return s and s.feather or 0 end,
            function(v) local s = Sec(j); if s then s.feather = (v > 0) and v or nil end end), 55)
        e.soft.tooltip = L["Softens the end of the fill."]
        return e
    end

    local function Editor()
        if editor then return editor end
        local ed = { sections = {} }
        local live = UFO.LiveSlider(unit, "rings", "rings")
        ed.thickness = Track(GUI:CreateSlider(self.child, L["Thickness"], 1, 40, 1, nil, nil, wrote, live, nil,
            function() local r = Open(); return r and r.thickness or 6 end,
            function(v) local r = Open(); if r then r.thickness = v end end), 55)
        ed.gap = Track(GUI:CreateSlider(self.child, L["Gap"], 0, 20, 1, nil, nil, wrote, live, nil,
            function() local r = Open(); return r and r.gap or 2 end,
            function(v) local r = Open(); if r then r.gap = v end end), 55)
        ed.gap.tooltip = L["Space inside this ring, between it and the ring or portrait within."]
        ed.heading = Track(GUI:CreateHeader(self.child, L["Bars in this ring"]))
        ed.heading.fullRow = true
        ed.overlap = Track(GUI:CreateNote(self.child, L["Some bars in this ring overlap and draw over each other."],
            { tone = "warning", width = 250 }))
        ed.overlap.fullRow = true
        ed.addBar = Track(UFO.CreateAddRow(self.child, L["Add Bar"], function()
            local ring = Open()
            if ring and UFO.RingSectionAdd(ring) then reshaped() end
        end), 28)

        ed.addBar.disableOn = UFO.Explain(function(d)
            local ring = Open()
            return off(d) or (ring ~= nil and #Sections(ring) >= UFO.RING_SECTION_MAX)
        end, function(d)
            if off(d) then return L["Set Frame Style to Ring to change this."] end
            return format(L["A ring holds at most %d bars."], UFO.RING_SECTION_MAX)
        end)
        ed.addBar.disableReason = UFO.gateReasons[ed.addBar.disableOn]
        editor = ed
        return ed
    end



    local function Rows()
        local rows = { head }
        local rings = Rings()
        local _, openIndex = Open()
        for i in ipairs(rings) do
            rows[#rows + 1] = Bar(i)
            if i == openIndex then
                local ed = Editor()
                local secs = Sections(rings[i])
                rows[#rows + 1] = ed.thickness
                rows[#rows + 1] = ed.gap
                rows[#rows + 1] = ed.heading
                if R and R.RingOverlaps(rings[i]) then rows[#rows + 1] = ed.overlap end
                for j, sec in ipairs(secs) do
                    local e = ed.sections[j]
                    if not e then
                        e = SectionWidgets(j)
                        ed.sections[j] = e
                    end
                    rows[#rows + 1] = e.bar
                    rows[#rows + 1] = e.drop
                    rows[#rows + 1] = e.shape
                    if (sec.coverage or "FULL") ~= "FULL" then


                        if e.posFor ~= sec.coverage then
                            e.posFor = sec.coverage
                            if e.pos.RebuildOptions then e.pos:RebuildOptions(UFO.RingPositionOptions(sec.coverage)) end
                        end
                        rows[#rows + 1] = e.pos
                    end
                    rows[#rows + 1] = e.rev
                    rows[#rows + 1] = e.soft
                end
                rows[#rows + 1] = ed.addBar
            end
        end
        rows[#rows + 1] = addRing
        return rows
    end



    local function Order()
        local rows = Rows()
        local on = {}
        local kids = band.groupChildren
        for i = #kids, 1, -1 do kids[i] = nil end
        for i, w in ipairs(rows) do
            on[w] = true
            kids[i] = entries[w]
        end
        for w in pairs(entries) do
            if not on[w] then w:Hide() end
        end
        for _, w in ipairs(rows) do
            local rv = rawget(w, "refreshValue")
            if rv then rv(w) end
        end
        lastKey = UFO.RingShapeKey(Rings())
        PaintBars()
    end

    Rebuild = function()
        Order()

        if band.dfTwoTrack and GUI.StampFullRows then GUI.StampFullRows(band) end
        if band.dfQuietLabels and GUI.QuietLabels then GUI.QuietLabels(band) end

        self:RefreshStates()
    end

    head = Track(GUI:CreateNote(self.child, L["The innermost ring is at the top."], { width = 250 }))
    head.fullRow = true
    addRing = Track(UFO.CreateAddRow(self.child, L["Add Ring"], function()
        if UFO.RingAdd(Rings()) then reshaped() end
    end), 28)
    addRing.disableOn = UFO.Explain(function(d)
        return off(d) or #Rings() >= UFO.RING_MAX
    end, function(d)
        if off(d) then return L["Set Frame Style to Ring to change this."] end
        return format(L["At most %d rings."], UFO.RING_MAX)
    end)
    addRing.disableReason = UFO.gateReasons[addRing.disableOn]


    addRing.refreshContent = function()
        if lastKey ~= UFO.RingShapeKey(Rings()) then
            lastKey = UFO.RingShapeKey(Rings())
            if C_Timer and C_Timer.After then C_Timer.After(0, Rebuild) end
        else
            PaintBars()
        end
    end
    Order()

    return {
        Rebuild = Rebuild,
        Bars = bars,
        Editor = function() return editor end,
        OpenRing = function() return (Open()) end,
        Rows = function()
            local out = {}
            for i, e in ipairs(band.groupChildren) do out[i] = e.widget end
            return out
        end,
    }
end


UFO.UNIT_ICON_CARDS = {
    { card = "resting_icon", prefix = "restingIcon", key = "uf_icon_resting", label = function() return L["Resting Icon"] end },
    { card = "pvp_icon", prefix = "pvpIcon", key = "uf_icon_pvp", label = function() return L["PvP Icon"] end },
    { card = "elite_rare", prefix = "classification", key = "uf_icon_classification", label = function() return L["Elite / Rare"] end },

    { card = "pet_happiness", prefix = "happinessIcon", key = "uf_icon_happiness", forever = true,
      label = function() return L["Pet Happiness"] end,
      tooltip = function() return L["Show whether your hunter pet is happy, content or unhappy, beside the pet frame."] end },
}



function UFO.AddForeverPetIcons(data)
    if not (DF.IS_FOREVER and data and data.pages) then return end
    for _, rec in ipairs(data.pages) do
        if rec.kind == "unitIcons" then
            rec.units = rec.units or {}
            rec.cards = rec.cards or {}
            rec.units.pet = true
            rec.cards.pet_happiness = { pet = true }
        end
    end
end
UFO.AddForeverPetIcons(DF.UnitFramePageData)



function UFO.HappinessPositionOptions()
    local opts = PointOptions()
    opts.OUTSIDE_RIGHT, opts.OUTSIDE_LEFT = L["Outside Right"], L["Outside Left"]
    opts.OUTSIDE_TOP, opts.OUTSIDE_BOTTOM = L["Outside Top"], L["Outside Bottom"]
    local order = { "OUTSIDE_RIGHT", "OUTSIDE_LEFT", "OUTSIDE_TOP", "OUTSIDE_BOTTOM" }
    for _, k in ipairs(opts._order) do order[#order + 1] = k end
    opts._order = order
    return opts
end








function UFO.HappinessColorsText(border, name, healthMode)
    local parts = {}
    if border then parts[#parts + 1] = L["Border"] end
    if name then parts[#parts + 1] = L["Name"] end
    if healthMode == "HAPPINESS" then parts[#parts + 1] = L["Health Bar"] end
    if #parts == 0 then return L["Off"] end
    return concat(parts, " \194\183 ")
end




function UFO.PetHappinessColorsLink(parent, width)
    if not (GUI.CreateLink and GUI.LinkToSetting) then return nil end
    local link = format("|cffffffff|HdfColors|h%s|h|r", L["Colors page"])
    return GUI:CreateLink(parent, format(L["Set the Pet Happiness colors on the %s."], link), {
        width = width,
        onLinkClick = function()
            GUI:LinkToSetting({
                page    = "display_classcolors",
                section = L["Pet Happiness"],
                flash   = { border = true, fill = false },
            })
        end,
    })
end



function UFO.AddHappinessColorControls(group, parent, db, keys, changed, gate)
    local function none(d)
        return not (d and (d[keys.border] or d[keys.name] or d[keys.mode] == "HAPPINESS"))
    end
    local off = UFO.Gate(L["Color by Pet Happiness"], none, gate)
    local w = group:AddWidget(GUI:CreateCheckbox(parent, L["Border"], db, keys.border, changed), 30)
    w.disableOn = gate
    w = group:AddWidget(GUI:CreateCheckbox(parent, L["Name"], db, keys.name, changed), 30)
    w.disableOn = gate
    w = group:AddWidget(GUI:CreateCheckbox(parent, L["Only When Not Happy"], db, keys.only, changed), 30)
    w.disableOn = off
    w.tooltip = L["A happy pet keeps its normal colors."]
    group:AddWidget(GUI:CreateLabel(parent, L["To color the health bar too, pick Pet Happiness as its color."], 260), 35)
    local note = UFO.PetHappinessColorsLink(parent, GUI:GroupInnerWidth(group))
    if note then group:AddWidget(note, (note.layoutHeight or 16) + 2) end
end

UFO.UF_HAPPINESS_COLOR_KEYS = { border = "happinessColorBorder", name = "happinessColorName",
                                only = "happinessColorOnlyUnhappy", mode = "healthColorMode" }

function UFO.BuildHappinessColorsCard(self, db, Open, Close, changed, col)
    local k = UFO.UF_HAPPINESS_COLOR_KEYS
    local band = Open(L["Color by Pet Happiness"], "uf_icon_happiness_colors", col, function(d)
        return d and UFO.HappinessColorsText(d[k.border], d[k.name], d[k.mode]) or ""
    end, "icons")
    UFO.AddHappinessColorControls(band, self.child, db, k, changed)
    Close(band)
end

function UFO.BuildUnitIconsPage(self, db, Add, rec, unit)
    UFO.AddPageHead(self, rec, unit, Add)
    local Open, Close = Tools(self, Add)
    local function changed() self:RefreshStates(); RefreshFrames() end
    local col = 0
    for _, c in ipairs(UFO.UNIT_ICON_CARDS) do
        if UFO.CardShown(rec, unit, c.card) and (DF.IS_FOREVER or not c.forever) then
            local pre = c.prefix
            local off = UFO.Gate(c.label(), function(d) return not (d and d[pre .. "Enabled"]) end)
            col = (col % 2) + 1
            local band = Open(c.label(), c.key, col, function(d) return OnOff(d, pre .. "Enabled") end, "icons",
                { db = db, key = pre .. "Enabled", label = L["Show"], onChanged = changed,
                  tooltip = c.tooltip and c.tooltip() or nil })
            local w
            if pre == "classification" then
                w = band:AddWidget(GUI:CreateDropdown(self.child, L["Style"],
                    { ICON = L["Icon"], TEXT = L["Text"], _order = { "ICON", "TEXT" } }, db, "classificationStyle", changed), 55)
                w.disableOn = off
            end
            w = band:AddWidget(GUI:CreateSlider(self.child, L["Size"], 8, 48, 1, db, pre .. "Size", changed), 55)
            w.disableOn = off
            if pre == "happinessIcon" then
                w = band:AddWidget(GUI:CreateDropdown(self.child, L["Position"], UFO.HappinessPositionOptions(), db,
                    pre .. "Anchor", changed), 55)
            else
                w = band:AddWidget(GUI:CreateDropdown(self.child, L["Anchor"], PointOptions(), db, pre .. "Anchor", changed), 55)
            end
            w.disableOn = off
            w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset X"], -100, 100, 1, db, pre .. "X", changed), 55)
            w.disableOn = off
            w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset Y"], -100, 100, 1, db, pre .. "Y", changed), 55)
            w.disableOn = off
            if pre == "restingIcon" then
                w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Animate"], db, "restingIconAnimate", changed), 30)
                w.disableOn = off
                w.tooltip = L["Fade the Zs in and out. Off shows them still."]
                w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Glow"], db, "restingIconGlow", changed), 30)
                w.disableOn = off
                w.tooltip = L["Show a soft gold glow around the outside of the frame."]

                local glowOff = UFO.Gate(L["Glow"], function(d) return not (d and d.restingIconGlow) end, off)
                w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Include Portrait"], db,
                    "restingIconGlowPortrait", changed), 30)
                w.disableOn = glowOff
                w.tooltip = L["Draw the glow around the portrait too when it sits beside the frame."]
            end
            if pre == "happinessIcon" then
                w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Show Tooltip"], db, "happinessIconTooltip", changed), 30)
                w.disableOn = off
                w.tooltip = L["Hover the face to see your pet's damage, loyalty, diet, training points and experience."]
                local PH = DF.PetHappiness
                if PH and PH.TrendOptions then
                    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Loyalty Arrow"], PH.TrendOptions(), db,
                        "happinessIconTrend", changed), 55)
                    w.disableOn = off
                    w.tooltip = L["A small arrow on the face's corner while your pet is losing (or gaining) loyalty."]
                end
                w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Hide While Happy"], db, "happinessIconHideHappy",
                    changed), 30)
                w.disableOn = off
                w.tooltip = L["Show the face only when your pet is content or unhappy. Test mode always shows it."]
            end
            Close(band)
        end
    end

    if DF.IS_FOREVER and UFO.CardShown(rec, unit, "pet_happiness") then
        col = (col % 2) + 1
        UFO.BuildHappinessColorsCard(self, db, Open, Close, changed, col)
    end


    if UFO.CardShown(rec, unit, "class_decorations") then
        UFO.BuildClassDecorationCards(self, db, Open, Close, changed, col)
    end
end




UFO.CLASS_TYPES = {
    { suffix = "Elite", label = function() return L["Elite"] end, color = function() return L["Elite Color"] end },
    { suffix = "Rare", label = function() return L["Rare"] end, color = function() return L["Rare Color"] end },
    { suffix = "RareElite", label = function() return L["Rare Elite"] end, color = function() return L["Rare Elite Color"] end },
    { suffix = "Boss", label = function() return L["Boss"] end, color = function() return L["Boss Color"] end },
}

function UFO.DragonSideOptions()
    return { OUTER = L["Outer"], RIGHT = L["Right"], LEFT = L["Left"], BOTH = L["Both"],
             _order = { "OUTER", "RIGHT", "LEFT", "BOTH" } }
end

function UFO.DragonAnchorOptions()
    return { PORTRAIT = L["Portrait"], FRAME = L["Frame"], _order = { "PORTRAIT", "FRAME" } }
end

function UFO.BuildClassDecorationCards(self, db, Open, Close, changed, col)
    local w

    local dragonOff = UFO.Gate(L["Elite Dragon"], function(d) return not (d and d.classDragonEnabled) end)
    col = (col % 2) + 1
    local band = Open(L["Elite Dragon"], "uf_icon_dragon", col, function(d) return OnOff(d, "classDragonEnabled") end,
        "icons", { db = db, key = "classDragonEnabled", label = L["Show"], onChanged = changed,
                   tooltip = L["Draw a dragon gripping the end of the frame on elite, rare and boss units."] })
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Anchor To"], UFO.DragonAnchorOptions(), db,
        "classDragonAnchor", changed), 55)
    w.disableOn = dragonOff
    w.tooltip = L["Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."]
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Size"], 50, 200, 5, db, "classDragonSize", changed), 55)
    w.disableOn = dragonOff
    w = band:AddWidget(GUI:CreateDropdown(self.child, L["Side"], UFO.DragonSideOptions(), db, "classDragonSide", changed), 55)
    w.disableOn = dragonOff
    w.tooltip = L["Outer: the portrait's side, on the edge away from the frame."]
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset X"], -50, 50, 1, db, "classDragonX", changed), 55)
    w.disableOn = dragonOff
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Offset Y"], -50, 50, 1, db, "classDragonY", changed), 55)
    w.disableOn = dragonOff
    w = band:AddWidget(GUI:CreateCheckbox(self.child, L["Show Tail"], db, "classDragonShowTail", changed), 30)
    w.disableOn = dragonOff
    w.tooltip = L["The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."]
    local tailOff = UFO.Gate(L["Show Tail"], function(d) return d and d.classDragonShowTail == false end, dragonOff)
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Tail Offset X"], -50, 50, 1, db, "classDragonTailX", changed), 55)
    w.disableOn = tailOff
    w.tooltip = L["Moves the lower piece (the tail) left or right on its own."]
    Close(band)


    local borderOff = UFO.Gate(L["Classification Border"], function(d) return not (d and d.classBorderEnabled) end)
    col = (col % 2) + 1
    band = Open(L["Classification Border"], "uf_icon_classborder", col, function(d) return OnOff(d, "classBorderEnabled") end,
        "border", { db = db, key = "classBorderEnabled", label = L["Show"], onChanged = changed,
                    tooltip = L["Color the frame's border by the unit's classification, using the Classification Colors."] })
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Border Thickness"], 1, 8, 1, db, "classBorderSize", changed), 55)
    w.disableOn = borderOff
    Close(band)


    local neither = UFO.Explain(function(d) return not (d and (d.classDragonEnabled or d.classBorderEnabled)) end,
        function() return format(L["Turn on %s to change this"], L["Elite Dragon"]) end)
    col = (col % 2) + 1
    band = Open(L["Classification Colors"], "uf_icon_classcolors", col, nil, "colours")
    for _, t in ipairs(UFO.CLASS_TYPES) do
        local key = "classDragon" .. t.suffix
        w = band:AddWidget(GUI:CreateCheckbox(self.child, t.label(), db, key, changed), 30)
        w.disableOn = neither
        w.tooltip = L["Show the dragon and the border on this classification."]
        local typeOff = UFO.Gate(t.label(), function(d) return d and d[key] == false end, neither)
        w = band:AddWidget(GUI:CreateColorPicker(self.child, t.color(), db, key .. "Color", false, changed), 30)
        w.disableOn = typeOff
    end
    Close(band)
end




function UFO.IconCardExtras(page)
    local function changed() page:RefreshStates(); RefreshFrames() end
    return {
        combatIcon = function(group, parent, db)
            local off = UFO.Gate(L["Show Border"], function(d) return not (d and d.combatIconBorderEnabled) end)
            group:AddWidget(GUI:CreateCheckbox(parent, L["Show Border"], db, "combatIconBorderEnabled", changed), 30)
            local w = group:AddWidget(GUI:CreateSlider(parent, L["Border Thickness"], 1, 8, 1, db, "combatIconBorderSize", changed), 55)
            w.disableOn = off
            w = group:AddWidget(GUI:CreateColorPicker(parent, L["Border Color"], db, "combatIconBorderColor", true, changed), 30)
            w.disableOn = off
        end,
    }
end








function UFO.BossGrowthOptions()
    return { DOWN = L["Down"], UP = L["Up"], LEFT = L["Left"], RIGHT = L["Right"],
             _order = { "DOWN", "UP", "LEFT", "RIGHT" } }
end

function UFO.BossCount()
    local UF = DF.UnitFrames
    return (UF and UF.BOSS_COUNT) or 5
end

function UFO.BuildBossLayoutPage(self, db, Add, rec, unit)
    UFO.AddPageHead(self, rec, unit, Add)
    local Open, Close = Tools(self, Add)
    local function changed() self:RefreshStates(); RefreshFrames() end
    local count = UFO.BossCount()
    local growth = UFO.BossGrowthOptions()
    local w

    local band = Open(L["Arrangement"], "uf_boss_arrangement", 1, function(d)
        local g = d and growth[d.bossGrowth] or growth.DOWN
        return format("%s%s%s", g, SEP, tostring(d and d.bossSpacing or ""))
    end, "layout")
    band:AddWidget(GUI:CreateDropdown(self.child, L["Growth Direction"], growth, db, "bossGrowth", changed), 55)
    band:AddWidget(GUI:CreateSlider(self.child, L["Frame Spacing"], 0, 150, 1, db, "bossSpacing", changed), 55)
    band:AddWidget(GUI:WithTooltip(GUI:CreateSlider(self.child, L["Units Per Row"], 1, count, 1, db, "bossUnitsPerRow", changed),
        L["How many boss frames sit in a line before the next one starts a new line. With Up or Down growth, each new line is a column beside the first."]), 55)
    w = band:AddWidget(GUI:CreateSlider(self.child, L["Row Spacing"], -5, 50, 1, db, "bossRowSpacing", changed), 55)

    w.disableOn = UFO.Explain(function(d) return not (d and tonumber(d.bossUnitsPerRow) and d.bossUnitsPerRow < count) end,
        function() return L["Only used when the frames wrap into more than one row"] end)
    band:AddWidget(GUI:CreateButtonRow(self.child, {
        { label = L["Edit in Mover"], width = 120, icon = "open_with",
          onClick = function() UFO.EditInMover("boss") end },
    }, { width = 250 }), 30)
    Close(band)

    band = Open(L["Behaviour"], "uf_boss_behaviour", 2, function(d)
        return (d and d.bossPreviewCount == false) and L["Off"] or tostring(d and d.bossPreviewNum or "")
    end, "settings")
    band:AddWidget(GUI:CreateCheckbox(self.child, L["Show Placeholder Frames in Test Mode"], db, "bossPreviewCount", changed), 30)
    band:AddWidget(GUI:CreateSlider(self.child, L["Preview Frames"], 1, count, 1, db, "bossPreviewNum", changed), 55)
    Close(band)
end


function UFO.EditInMover(unit)
    local UF = DF.UnitFrames
    local M = UF and UF.Mover
    if M and M.lib and M.registered and M.registered[unit] then
        M.lib:Unlock({ addon = M.ADDON_KEY, keys = { unit } })
        return true
    end
    if DF.Say then DF:Say(L["DandersMover is disabled"]) end
    return false
end




function UFO.MoverButtonOwned()
    return GUI.CurrentModuleId and GUI.CurrentModuleId() == UFO.MODULE or false
end

function UFO.MoverSessionActive()
    local UF = DF.UnitFrames
    local M = UF and UF.Mover
    return M and M.lib and M.lib:IsUnlocked() or false
end

function UFO.ToggleMoverSession()
    local UF = DF.UnitFrames
    local M = UF and UF.Mover
    if not (M and M.lib) then
        if DF.Say then DF:Say(L["DandersMover is disabled"]) end
        return
    end
    if M.lib:IsUnlocked() then
        M.lib:Lock()
    else
        M.lib:Unlock(M.ADDON_KEY)
    end
end

function UFO.ResetPosition(unit)
    local UF = DF.UnitFrames
    local stored = UF and UF:GetStoredUnit(unit)
    if not stored then return end
    stored.position = nil

    if unit == "boss" and UF.Boss and UF.Boss.ApplyPosition then
        UF:RunOutOfCombat("position:boss", function() UF.Boss:ApplyPosition() end)
        if UF.Boss.PreviewApplyPosition then UF.Boss:PreviewApplyPosition() end
    end
    local f = UF.frames and UF.frames[unit]
    if f and UF.Units and UF.Units.ApplyPosition then
        UF:RunOutOfCombat("position:" .. unit, function() UF.Units:ApplyPosition(f) end)
    end
    if UF.Mover and UF.Mover.ApplyAll then UF.Mover:ApplyAll() end
end




function UFO.IsTestModeOn()
    local UF = DF.UnitFrames
    local P = UF and UF.Preview
    return P and P.IsTestMode and P:IsTestMode() or false
end

function UFO.SetTestMode(on)
    local UF = DF.UnitFrames
    local P = UF and UF.Preview
    if P and P.SetTestMode then return P:SetTestMode(on) end
    return false
end

function UFO.ToggleTestMode()
    return UFO.SetTestMode(not UFO.IsTestModeOn())
end















function UFO.KeySet(...)
    local t = {}
    for i = 1, select("#", ...) do t[select(i, ...)] = true end
    return t
end

UFO.RING_DEAD = {
    frame = UFO.KeySet("frameWidth", "frameHeight", "frameShowBorder", "healthInsideFrameBorder"),
    fading = UFO.KeySet("oorMissingHealthAlpha", "oorBorderAlpha", "fadeDeadPowerBar",
        "fadeDeadUseCustomColor", "fadeDeadBackgroundColor"),
    portrait = UFO.KeySet("portraitSide", "portraitSize", "portraitX", "portraitY", "portraitShape"),
    health = UFO.KeySet("healthOrientation", "backgroundColorMode", "backgroundClassAlpha", "backgroundMode"),
    resource = UFO.KeySet("resourceBarEnabled", "resourceBarClassFilter", "resourceBarMatchWidth",
        "resourceBarMatchAdjustFrameBorder", "resourceBarPlacement", "resourceBarWidth", "resourceBarHeight", "resourceBarAnchor",
        "resourceBarX", "resourceBarY", "resourceBarStripX", "resourceBarStripY", "resourceBarFrameLevel", "resourceBarStripFrameLevel", "resourceBarOrientation",
        "resourceBarReverseFill", "resourceBarSmooth", "resourceBarBackgroundEnabled", "resourceBarShowBorder",
        "resourceBarManaStripEnabled", "resourceBarManaStripHeight", "resourceBarManaStripPosition",
        "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "SHAMAN", "MAGE", "WARLOCK",
        "MONK", "DRUID", "DEMONHUNTER", "EVOKER"),
    absorbs = UFO.KeySet("absorbBarMode", "absorbBarOverlayReverse", "absorbBarShowOvershield",
        "absorbBarOvershieldStyle", "absorbBarOvershieldColor", "absorbBarOvershieldAlpha",
        "absorbBarOvershieldReverse", "absorbBarOrientation", "absorbBarReverse", "absorbBarWidth",
        "absorbBarHeight", "absorbBarAnchor", "absorbBarX", "absorbBarY", "absorbBarFrameLevel",
        "healAbsorbBarMode", "healAbsorbBarOverlayReverse", "healAbsorbBarOrientation",
        "healAbsorbBarReverse", "healAbsorbBarWidth", "healAbsorbBarHeight", "healAbsorbBarAnchor",
        "healAbsorbBarX", "healAbsorbBarY"),
    healpred = UFO.KeySet("healPredictionEnabled", "healPredictionMode", "healPredictionShowOverheal",
        "healPredictionShowMode", "healPredictionMyColor", "healPredictionOthersColor",
        "healPredictionOrientation", "healPredictionReverse", "healPredictionWidth", "healPredictionHeight",
        "healPredictionAnchor", "healPredictionX", "healPredictionY", "healPredictionFrameLevel"),
    unitIcons = UFO.KeySet("restingIconGlowPortrait", "classDragonAnchor"),
}


UFO.RING_DEAD_PREFIX = {
    frame = { "frameBorder" },
    health = { "missingHealth", "reducedMaxHealth" },
    resource = { "resourceBarBorder", "resourceBarDetached" },
}



UFO.RING_DEAD_CLASSPOWER = UFO.KeySet("classPowerEnabled", "classPowerDetached", "classPowerMatchWidth",
    "classPowerWidth", "classPowerHeight", "classPowerGap", "classPowerPosition", "classPowerX", "classPowerY",
    "classPowerBorderEnabled", "classPowerBorderSize", "classPowerBorderColor", "classPowerEmptyColor")
UFO.RING_DEAD_2D = UFO.KeySet("portrait3DZoom", "portrait3DRotation")

function UFO.IsRingDB(d) return d and d.frameStyle == "RING" and true or false end

function UFO.RingHasClassPower(d)
    local R = DF.UnitFrames and DF.UnitFrames.Rings
    return R and R.HasBar(d, "CLASSPOWER") and true or false
end


function UFO.RingDead(kind, key)
    if type(key) ~= "string" then return nil end
    local keys = UFO.RING_DEAD[kind]
    if keys and keys[key] then
        return UFO.IsRingDB, function() return L["Set Frame Style to Bars to change this."] end
    end
    for _, prefix in ipairs(UFO.RING_DEAD_PREFIX[kind] or {}) do
        if key:sub(1, #prefix) == prefix then
            return UFO.IsRingDB, function() return L["Set Frame Style to Bars to change this."] end
        end
    end
    if kind == "classpower" and UFO.RING_DEAD_CLASSPOWER[key] then
        return function(d) return UFO.IsRingDB(d) and UFO.RingHasClassPower(d) end,
            function() return L["Take Class Power off the rings to change this."] end
    end
    if kind == "portrait" and UFO.RING_DEAD_2D[key] then
        return function(d) return UFO.IsRingDB(d) and d.ringPortrait3D == "2D" end,
            function() return L["Set 3D Portrait to 3D Model to change this."] end
    end
    return nil
end

UFO.RING_VIEW = {
    resourceBarEnabled = true, resourceBarBackgroundEnabled = true, healPredictionEnabled = true,
    backgroundColorMode = "CUSTOM", healPredictionShowMode = "ALL",
    absorbBarMode = "FLOATING", healAbsorbBarMode = "FLOATING", healPredictionMode = "FLOATING",
}

UFO.ringViews = setmetatable({}, { __mode = "k" })
function UFO.RingView(d)
    if not UFO.IsRingDB(d) then return d end
    local view = UFO.ringViews[d]
    if not view then
        view = setmetatable({}, { __index = function(_, k)
            local forced = UFO.RING_VIEW[k]
            if forced ~= nil then return forced end
            if k == "classPowerEnabled" and UFO.RingHasClassPower(d) then return true end
            if k == "classPowerDetached" and UFO.RingHasClassPower(d) then return false end
            return d[k]
        end })
        UFO.ringViews[d] = view
    end
    return view
end

function UFO.RingGate(kind, key, old, oldWhy)
    local test, reason = UFO.RingDead(kind, key)
    local function gate(d)
        if test and test(d) then return true end
        if old then return old(UFO.RingView(d)) and true or false end
        return false
    end
    local function why(d)
        if test and test(d) then return reason(d) end
        if type(oldWhy) == "function" then return oldWhy(UFO.RingView(d)) end
        return oldWhy
    end
    return gate, why
end

function UFO.ApplyRingGates(list, kind)
    for _, w in ipairs(list or {}) do
        if type(w) == "table" then
            local key = rawget(w, "dfDbKey")
            local old = rawget(w, "disableOn")
            if old or UFO.RingDead(kind, key) then
                local oldWhy = rawget(w, "disableReason") or (old and UFO.gateReasons[old]) or nil
                local gate, why = UFO.RingGate(kind, key, old, oldWhy)
                w.disableOn = gate
                w.disableReason = why
                UFO.gateReasons[gate] = why
            end
            local hide = rawget(w, "hideOn")
            if hide then
                w.hideOn = function(d) return hide(UFO.RingView(d)) end
            end
            local children = rawget(w, "disableChildrenOn")
            if children then
                w.disableChildrenOn = function(d) return children(UFO.RingView(d)) end
            end
            local kids = rawget(w, "groupChildren")
            if type(kids) == "table" then
                local ws = {}
                for i, e in ipairs(kids) do ws[i] = e.widget end
                UFO.ApplyRingGates(ws, kind)
            end
        end
    end
end


UFO.KEYED_FACTORIES = {
    CreateCheckbox = 4, CreateShadowCheckbox = 4, CreateDropdown = 5, CreateTextureDropdown = 4,
    CreateFontDropdown = 4, CreateOutlineDropdown = 4, CreateGrowthControl = 3,
}













function UFO.LiveSlider(unit, key, kind)
    return function()
        local UF = DF.UnitFrames
        if UF and UF.LiveApply then UF:LiveApply(unit, key, kind) end
    end
end

function UFO.WithLiveSliders(rec, unit, build, ...)
    local orig, origColor = GUI.CreateSlider, GUI.CreateColorPicker
    local origSection = GUI.CreateCollapsibleSection
    local function Stamped(w, key)
        if type(w) == "table" and key then rawset(w, "dfDbKey", key) end
        return w
    end
    GUI.CreateSlider = function(g, parent, label, lo, hi, step, dbTable, dbKey, callback, _, ...)
        local key = (type(dbKey) == "string") and dbKey or nil
        return Stamped(orig(g, parent, label, lo, hi, step, dbTable, dbKey, callback,
            UFO.LiveSlider(unit, key, rec.kind), ...), key)
    end
    GUI.CreateColorPicker = function(g, parent, label, dbTable, dbKey, hasAlpha, callback)
        local key = (type(dbKey) == "string") and dbKey or nil
        return Stamped(origColor(g, parent, label, dbTable, dbKey, hasAlpha, callback,
            UFO.LiveSlider(unit, key, rec.kind), true), key)
    end

    local held = {}
    for name, keyAt in pairs(UFO.KEYED_FACTORIES) do
        local factory = GUI[name]
        if factory then
            held[name] = rawget(GUI, name) or false
            GUI[name] = function(g, ...)
                local key = select(keyAt, ...)
                return Stamped(factory(g, ...), (type(key) == "string") and key or nil)
            end
        end
    end

    if origSection then
        GUI.CreateCollapsibleSection = function(g, parent, text, expanded, width, opts)
            local toggle = opts and opts.toggle
            if type(toggle) == "table" and type(toggle.key) == "string" then
                toggle.disableOn = UFO.RingGate(rec.kind, toggle.key, toggle.disableOn)
            end
            return origSection(g, parent, text, expanded, width, opts)
        end
    end
    local ok, err = pcall(build, ...)
    GUI.CreateSlider, GUI.CreateColorPicker = orig, origColor
    if origSection then GUI.CreateCollapsibleSection = origSection end
    for name, factory in pairs(held) do GUI[name] = factory or nil end
    if not ok then error(err, 0) end
end

function UFO.PageBuilder(rec, unit)
    return function(self, db, Add, AddSpace, AddSyncPoint)
        UFO.WithLiveSliders(rec, unit, UFO.BuildPageBody, self, db, Add, AddSpace, AddSyncPoint, rec, unit)
        UFO.ApplyRingGates(self.children, rec.kind)

        UFO.ApplyDisableReasons(self.children)
    end
end

function UFO.BuildPageBody(self, db, Add, AddSpace, AddSyncPoint, rec, unit)
    if rec.source then
        UFO.BuildFromDF(self, db, Add, AddSpace, AddSyncPoint, rec, unit)
    elseif rec.kind == "text" then
        UFO.BuildTextPage(self, db, Add, rec, unit)
    elseif rec.kind == "auradesigner" then
        UFO.BuildAuraDesignerPage(self, db, Add, rec, unit)
    elseif rec.kind == "visibility" then
        UFO.BuildVisibilityPage(self, db, Add, rec, unit)
    elseif rec.kind == "castbar" then
        UFO.BuildCastBarPage(self, db, Add, rec, unit)
    elseif rec.kind == "classpower" then
        UFO.BuildClassPowerPage(self, db, Add, rec, unit)
    elseif rec.kind == "portrait" then
        UFO.BuildPortraitPage(self, db, Add, rec, unit)
    elseif rec.kind == "rings" then
        UFO.BuildRingsPage(self, db, Add, rec, unit)
    elseif rec.kind == "unitIcons" then
        UFO.BuildUnitIconsPage(self, db, Add, rec, unit)
    elseif rec.kind == "bosslayout" then
        UFO.BuildBossLayoutPage(self, db, Add, rec, unit)
    end
end








UFO.INSIDE = { targettarget = "target", focustarget = "focus" }

function UFO.SourceOptions(unit)
    local opts = { DF = "DandersFrames", Blizzard = L["Blizzard"], Hidden = L["Hidden"],
                   _order = { "DF", "Blizzard", "Hidden" } }


    local inside = UFO.INSIDE[unit]
    if inside and UFO.GetSource(inside) ~= "Blizzard" then
        opts.Blizzard = nil
        opts._order = { "DF", "Hidden" }
    end
    return opts
end

function UFO.GetSource(unit)
    local UF = DF.UnitFrames
    local db = UF and UF:GetUnitDB(unit)
    if not UF then



        local root = DF.db and DF.db.unitframes
        local units = type(root) == "table" and root.units
        db = type(units) == "table" and units[unit] or nil
        if type(db) ~= "table" then db = nil end
    end
    return (db and db.source) or "DF"
end


function UFO.SetSource(unit, value)
    local UF = DF.UnitFrames
    local stored = UF and UF:GetStoredUnit(unit)
    if not stored then return false end
    if value ~= "DF" and value ~= "Blizzard" and value ~= "Hidden" then return false end
    local inside = UFO.INSIDE[unit]
    if inside and value == "Blizzard" and UFO.GetSource(inside) ~= "Blizzard" then
        return false
    end
    local before = UFO.GetSource(unit)
    stored.source = value


    if value ~= "Blizzard" then
        for child, parent in pairs(UFO.INSIDE) do
            if parent == unit and UFO.GetSource(child) == "Blizzard" then
                UF:GetStoredUnit(child).source = "DF"
            end
        end
    end
    if before ~= value then
        UFO.PromptReload(L["Changing who draws a unit frame requires a UI reload to take effect.\n\nReload now?"])
    end
    return true
end











function UFO.OffSource(unit)
    local inside = UFO.INSIDE[unit]
    if inside and UFO.GetSource(inside) ~= "Blizzard" then return "Hidden" end
    return "Blizzard"
end

function UFO.SubSwitchesDisabled()

    if not UFO.IsEnabled() then
        return true, UFO.NotLoadedReason() or L["Turn on Unit Frames first."]
    end

    if not (UFO.IsLoaded() and DF.UnitFrames) then
        return true, UFO.NotLoadedReason() or L["Reload to finish turning on Unit Frames."]
    end
    return false
end

function UFO.SubSwitches()
    local out = {}
    for _, unit in ipairs(UFO.UNITS) do
        local u = unit
        out[#out + 1] = {
            key = u,
            label = UFO.UnitLabel(u),
            isOn = function() return UFO.GetSource(u) == "DF" end,
            setOn = function(on) UFO.SetSource(u, on and "DF" or UFO.OffSource(u)) end,
            offStatus = function()
                return (UFO.GetSource(u) == "Hidden") and L["Hidden"] or L["Blizzard"]
            end,
            disabled = UFO.SubSwitchesDisabled,
            openModule = UFO.MODULE, openTab = UFO.TabOf(u),
        }
    end
    return out
end


function UFO.HidesBlizzardCastBar()
    local UF = DF.UnitFrames
    local BH = UF and UF.BlizzardHide
    if BH and BH.ShouldHideCastBar then return BH:ShouldHideCastBar() and true or false end
    local g = UF and UF:GetGlobalDB()
    return (g and g.hideBlizzardCastbar) and true or false
end

function UFO.BuildSettingsPage(self, db, Add)
    local UF = DF.UnitFrames
    local Open, Close = Tools(self, Add)

    local band = Open(L["Unit Frames"], "uf_module", 1,
        function() return UFO.IsEnabled() and L["On"] or L["Off"] end, "settings")
    band:AddWidget(GUI:CreateCheckbox(self.child, L["Enabled"], nil, nil, nil,
        function() return UFO.IsEnabled() end,
        function(v) UFO.SetEnabled(v) end), 30)
    Close(band)





    band = Open(L["Position"], "uf_movers", 1, nil, "position")
    for _, unit in ipairs(UF and UF.SPAWNED_UNITS or {}) do
        local u = unit
        band:AddWidget(GUI:CreateLabel(self.child, UFO.UnitLabel(u), 250), 18)
        band:AddWidget(GUI:CreateButtonRow(self.child, {
            { label = L["Edit in Mover"], width = 120, icon = "open_with",
              onClick = function() UFO.EditInMover(u) end },
            { label = L["Reset Position"], width = 120,
              onClick = function() UFO.ResetPosition(u) end },
        }, { width = 250 }), 30)
    end
    Close(band)

    band = Open(L["Frame Source"], "uf_source", 2, function()
        local parts = {}
        for _, unit in ipairs(UF and UF.SPAWNED_UNITS or {}) do
            local src = UFO.GetSource(unit)
            local word = (src == "Blizzard" and L["Blizzard"]) or (src == "Hidden" and L["Hidden"]) or "DandersFrames"
            parts[#parts + 1] = format("%s %s", UFO.UnitShortLabel(unit), word)
        end
        return concat(parts, SEP)
    end, "framemodes")
    for _, unit in ipairs(UF and UF.SPAWNED_UNITS or {}) do
        local u = unit
        band:AddWidget(GUI:WithTooltip(GUI:CreateDropdown(self.child, UFO.UnitLabel(u), UFO.SourceOptions(u), nil, nil,
            function() self:RefreshStates() end,
            function() return UFO.GetSource(u) end,
            function(v) UFO.SetSource(u, v) end,
            { optionsFunc = function() return UFO.SourceOptions(u) end }),
            L["Who draws this frame. DandersFrames draws its own, Blizzard keeps the game's frame, and Hidden shows neither. Takes a reload."]), 55)
    end
    band:AddWidget(GUI:CreateLabel(self.child, L["Target of Target can only be Blizzard when Target is."], 250), 30)
    band:AddWidget(GUI:CreateLabel(self.child, L["Focus Target can only be Blizzard when Focus is."], 250), 30)
    Close(band)



    band = Open(L["Blizzard Frames"], "uf_blizzard", 2,
        function() return UFO.HidesBlizzardCastBar() and format(L["%s hidden"], L["Cast Bar"]) or L["Shown"] end,
        "visibility")
    band:AddWidget(GUI:WithTooltip(GUI:CreateCheckbox(self.child, L["Hide Blizzard Player Cast Bar"], db, "hideBlizzardCastbar",
        function()
            UFO.PromptReload(L["Changing who draws a unit frame requires a UI reload to take effect.\n\nReload now?"])
        end,
        function() return UFO.HidesBlizzardCastBar() end,
        function(v) if db then db.hideBlizzardCastbar = v and true or false end end),
        L["Hides the game's own cast bar for your character. Until you change it, this follows your DandersFrames player cast bar and hides while that is on."]), 30)
    Close(band)
end






function UFO.UnitHasElement(unit, elem)
    local rec = elem and UFO.pageByKind[elem.kind]
    return (rec and not rec.later and rec.units and rec.units[unit]) and true or false
end


function UFO.SharedElements(a, b)
    local out = {}
    local Lk = UFO.Links()
    if not (Lk and a and b) then return out end
    for _, e in ipairs(Lk.ELEMENTS) do
        if UFO.UnitHasElement(a, e) and UFO.UnitHasElement(b, e) then out[#out + 1] = e end
    end
    return out
end




function UFO.UnitTabs()
    local tabs = {}
    for _, unit in ipairs(UFO.TABS) do
        local u = unit
        tabs[#tabs + 1] = {
            id = u,
            label = function() return UFO.UnitLabel(u) end,
            deckLabel = function() return UFO.UnitDeckLabel(u) end,
            accent = function() return GUI.UnitsAccent end,

            mark = function() return UFO.TabMark(u) end,
        }
    end
    return tabs
end








UFO.Reset = {
    available = function()
        local UF = DF.UnitFrames
        return UFO.IsLoaded() and UF and UF.ResetProfile and true or false
    end,

    covers = function()
        return {
            L["All unit frame settings and positions, including the Unit Frames Settings page"],
            L["Linked frames, back to just the default Player and Target link"],
            L["The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"],
        }
    end,
    keeps = function()
        return { L["whether Unit Frames is on, and text templates under other names"] }
    end,
    run = function()
        local UF = DF.UnitFrames
        if not (UF and UF.ResetProfile) then return false end
        local ok, needsReload = UF:ResetProfile()
        if not ok then return false end

        if GUI.InvalidateAllPages then GUI:InvalidateAllPages() end
        if GUI.RefreshPageMarks then GUI:RefreshPageMarks() end
        if needsReload then


            C_Timer.After(0, function()
                UFO.PromptReload(L["Changing who draws a unit frame requires a UI reload to take effect.\n\nReload now?"])
            end)
        end
        return true
    end,
}

function UFO.RegisterModule()
    return GUI:SidebarModule({
        id = UFO.MODULE,
        label = function() return L["Unit Frames"] end,
        railLabel = function() return L["Units"] end,
        icon = ICONS .. "person.png",
        order = 15,
        slot = "top",
        accent = function() return GUI.UnitsAccent end,
        tabs = UFO.UnitTabs(),

        pageMark = function(name) return UFO.PageMark(name) end,
        tabWidth = UFO.TAB_WIDTH,
        minWindowWidth = UFO.MIN_WINDOW_WIDTH,
        activeTab = function() return UFO.unit end,
        defaultTab = function() return UFO.unit end,
        onTab = function(tabId) if UFO.IsTab(tabId) then UFO.unit = tabId end end,
        pageInView = function(name)
            local m = UFO.pageMeta[name]
            return not m or m.unit == nil or MetaTab(m) == UFO.unit
        end,
        tabForPage = function(name)
            return MetaTab(UFO.pageMeta[name])
        end,
        pageForTab = function(tabId, from) return UFO.PageForTab(tabId, from) end,
        isEnabled = UFO.IsEnabled,
        setEnabled = UFO.SetEnabled,
        subSwitches = UFO.SubSwitches,
        status = UFO.Status,
        description = function() return L["Player, target, target of target, focus, pet and boss frames."] end,
        reset = UFO.Reset,



        testModeId = "units",
    })
end

function UFO.BuildPages(CreateCategory, CreateSubTab, BuildPage)
    local data = DF.UnitFramePageData
    UFO.data = data
    if not data then return end
    local UF = DF.UnitFrames


    CreateCategory("uf_module", L["Unit Frames"])
    local settings = CreateSubTab("uf_module", "uf_settings", L["Settings"])
    if settings then
        settings.buildKey = function() return "uf:module" end
        settings.buildDb = function() return UF and UF:GetGlobalDB() end
        settings.searchTabLabel = format("%s%s%s", L["Unit Frames"], SEP, L["Settings"])
        GUI:SetPageModule("uf_settings", UFO.MODULE)
        UFO.pageMeta.uf_settings = { kind = "settings" }
        BuildPage(settings, function(self, db, Add) UFO.BuildSettingsPage(self, db, Add) end)
    end

    if UFO.RegisterLinksPage then UFO.RegisterLinksPage(CreateSubTab, BuildPage) end

    for _, cat in ipairs(data.categories) do
        CreateCategory("uf_" .. cat.id, L[cat.label])
    end


    for _, unit in ipairs(UFO.UNITS) do
        if UFO.TAB_OF[unit] then CreateCategory("uf_" .. unit, UFO.UnitLabel(unit)) end
    end
    for _, rec in ipairs(data.pages) do
        UFO.pageByKind[rec.kind] = rec
        if not rec.later then
            for _, unit in ipairs(UFO.UNITS) do
                if rec.units[unit] then
                    local u = unit
                    local name = UFO.PageName(u, rec.kind)
                    local cat = UFO.TAB_OF[u] and ("uf_" .. u) or ("uf_" .. rec.category)
                    local pg = CreateSubTab(cat, name, L[rec.title])
                    if pg then
                        pg.buildKey = function() return "uf:" .. u end
                        pg.buildDb = function() return UF and UF:GetUnitDB(u) end
                        pg.searchTabLabel = format("%s%s%s", UFO.UnitLabel(u), SEP, L[rec.title])
                        pg.ufUnit, pg.ufKind = u, rec.kind
                        pg.mapPageLink = function(id) return UFO.MapPageLink(u, id) end



                        pg.deferIndex = true

                        if rec.kind == "text" or rec.kind == "auradesigner" then
                            GUI.PageMinWidths = GUI.PageMinWidths or {}
                            GUI.PageMinWidths[name] = UFO.DesignerPageMinWidth
                        end
                        if rec.kind == "health" then
                            pg.extraHealthColorModes = { REACTION = L["Reaction"], CLASS_REACTION = L["Class / Reaction"] }


                            if u == "pet" and DF.IS_FOREVER then
                                pg.extraHealthColorModes.HAPPINESS = L["Pet Happiness"]
                            end
                        end
                        GUI:SetPageModule(name, UFO.MODULE)
                        UFO.pageMeta[name] = { unit = u, tab = UFO.TabOf(u), kind = rec.kind }
                        UFO.pagesByUnit[u] = UFO.pagesByUnit[u] or {}
                        UFO.pagesByUnit[u][rec.kind] = name
                        BuildPage(pg, UFO.PageBuilder(rec, u))
                    end
                end
            end
        end
    end
end

function UFO.Provider(G, CreateCategory, CreateSubTab, BuildPage)
    UFO.BuildPages(CreateCategory, CreateSubTab, BuildPage)
    UFO.RegisterModule()
end




function UFO.ApplyInstallState()
    local def = GUI.GetModule and GUI:GetModule(UFO.MODULE)
    if not def or not UFO.IsInstalled() then return false end
    def.comingSoon = nil
    def.isEnabled = UFO.IsEnabled
    def.setEnabled = UFO.SetEnabled
    def.subSwitches = UFO.SubSwitches
    def.status = UFO.Status

    def.placeholderNote = UFO.PlaceholderNote
    def.placeholderAction = UFO.PlaceholderAction
    GUI:RegisterModule(def)
    return true
end



function UFO.WaitingForReload()
    return UFO.IsEnabled() and not UFO.IsLoaded() and not UFO.LoadFailure()
end

function UFO.PlaceholderNote()
    return UFO.NotLoadedReason()
end



function UFO.EnableAndReload()
    local A = AddOns()
    if A.EnableAddOn then A.EnableAddOn(UFO.ADDON) end
    ReloadUI()
end

function UFO.PlaceholderAction()
    if UFO.EnabledElsewhere() then
        return { label = L["Turn On and Reload"], onClick = UFO.EnableAndReload }
    end
    if not UFO.WaitingForReload() then return nil end
    return { label = L["Reload Now"], onClick = function() ReloadUI() end }
end







function UFO.OnApplyDrain()
    if UFO.ApplyLinks() > 0 then RefreshFrames() end
end








function UFO.ChangedPageOrder()
    local order = { "uf_settings" }
    for _, unit in ipairs(UFO.UNITS) do
        local pages = UFO.pagesByUnit[unit]
        if pages then
            for _, rec in ipairs(UFO.data and UFO.data.pages or {}) do
                if pages[rec.kind] then order[#order + 1] = pages[rec.kind] end
            end
        end
    end
    return order
end

function UFO.ChangedScope()
    return {
        label = function() return L["Unit Frames"] end,
        owns = function(tab) return UFO.pageMeta[tab] ~= nil end,
        dbFor = function(tab)
            local UF = DF.UnitFrames
            local m = UFO.pageMeta[tab]
            if not (UF and m) then return nil end
            if m.unit then return UF:GetUnitDB(m.unit) end
            return UF:GetGlobalDB()
        end,
        pageOrder = UFO.ChangedPageOrder,
        rowKey = function(e)
            local m = UFO.pageMeta[e.tab]
            return tostring(m and m.unit or "module") .. ":" .. tostring(e.dbKey)
        end,
        prepare = function()
            if DF.Search and DF.Search.IncludeDeferredPages then DF.Search:IncludeDeferredPages() end
        end,
        available = UFO.IsLoaded,
    }
end

function UFO.Init()
    UFO.ApplyInstallState()
    if not UFO.IsLoaded() then return false end
    local CS = DF.ChangedSettings
    if CS and CS.RegisterScope then CS:RegisterScope(UFO.MODULE, UFO.ChangedScope()) end
    DF.GUIPageProviders = DF.GUIPageProviders or {}
    DF.GUIPageProviders[#DF.GUIPageProviders + 1] = UFO.Provider
    GUI.PlayerFrameOwnerNote = UFO.PlayerFrameOwnerNote
    if DF.Apply and DF.Apply.AddPostDrain then DF.Apply:AddPostDrain(UFO.OnApplyDrain) end
    return true
end

UFO.Init()
