local addonName, NS = ...






local R = { addons = {}, elements = {}, targets = {}, queue = {}, ready = false }
NS.Registry = R

local pairs, ipairs, type, error, tinsert, tsort, pcall = pairs, ipairs, type, error, table.insert, table.sort, pcall

function R.Id(addon, key) return addon .. ":" .. key end




local function validate(def, kind)
    if type(def) ~= "table" then error("DandersMover: definition must be a table", 3) end
    if not def.frame and type(def.getFrame) ~= "function" then
        error("DandersMover: definition needs frame or getFrame", 3)
    end
    if def.getRect ~= nil and type(def.getRect) ~= "function" then
        error("DandersMover: getRect must be a function", 3)
    end


    if def.isRelevant ~= nil and type(def.isRelevant) ~= "function" then
        error("DandersMover: isRelevant must be a function", 3)
    end
    if def.partOf ~= nil and type(def.partOf) ~= "string" then
        error("DandersMover: partOf must be an \"addon:key\" string", 3)
    end
    if kind == "element" then
        if type(def.getPos) ~= "function" then error("DandersMover: element needs getPos", 3) end
        if type(def.onChanged) ~= "function" then error("DandersMover: element needs onChanged", 3) end
        if def.openSettings ~= nil and type(def.openSettings) ~= "function" then
            error("DandersMover: openSettings must be a function", 3)
        end
        if def.twin ~= nil and type(def.twin) ~= "string" then
            error("DandersMover: twin must be an \"addon:key\" string", 3)
        end
        if def.visibleOffset ~= nil and type(def.visibleOffset) ~= "function" then
            error("DandersMover: visibleOffset must be a function", 3)
        end
    end
end




function R:RegisterAddon(name, info)
    info = info or {}

    self.addons[name] = { name = name, title = info.title or name, icon = info.icon, watch = info.watch }
end

local function insertTarget(self, addon, key, def, element)
    local id = R.Id(addon, key)
    self.targets[id] = {
        addon = addon, key = key, id = id, title = def.title or key,
        frame = def.frame, getFrame = def.getFrame, getSize = def.getSize,
        getRect = def.getRect, group = def.group, element = element,
        isRelevant = def.isRelevant,
        watch = def.watch,

        snappable = def.snappable ~= false,



        partOf = def.partOf,
    }
    return self.targets[id]
end

local function insertElement(self, addon, key, def)
    local id = R.Id(addon, key)
    if not self.addons[addon] then self:RegisterAddon(addon) end
    local el = {
        addon = addon, key = key, id = id, title = def.title or key,
        frame = def.frame, getFrame = def.getFrame,
        getPos = def.getPos, onChanged = def.onChanged, default = def.default,

        secure = def.secure, getSize = def.getSize,
        getRect = def.getRect, anchorable = def.anchorable ~= false, group = def.group,
        isRelevant = def.isRelevant,
        watch = def.watch,


        visibleOffset = def.visibleOffset,



        snappable = def.snappable ~= false,


        openSettings = def.openSettings,


        twin = def.twin,


        pointLocked = def.pointLocked and true or false,
    }
    self.elements[id] = el
    if el.anchorable then insertTarget(self, addon, key, def, el) else self.targets[id] = nil end
    return el
end

function R:Register(addon, key, def)
    validate(def, "element")
    if not self.ready then
        tinsert(self.queue, { kind = "element", addon = addon, key = key, def = def })
        return nil
    end
    return insertElement(self, addon, key, def)
end

function R:RegisterAnchorTarget(addon, key, def)
    validate(def, "target")
    if not self.ready then
        tinsert(self.queue, { kind = "target", addon = addon, key = key, def = def })
        return nil
    end
    if not self.addons[addon] then self:RegisterAddon(addon) end
    return insertTarget(self, addon, key, def, nil)
end




local function rewriteRecord(pos, oldId, newId)
    if type(pos) ~= "table" then return end
    local a = pos.anchor
    if not a then return end
    if a.target == oldId then a.target = newId end
    if a.fallback and a.fallback.target == oldId then a.fallback.target = newId end
end



local function rewriteRegistered(self, oldId, newId)
    for _, el in pairs(self.elements) do
        local ok, pos = pcall(el.getPos)
        if ok then rewriteRecord(pos, oldId, newId) end
        if el.twin == oldId then el.twin = newId end
    end
end

function R:Flush()
    self.ready = true
    local q = self.queue
    self.queue = {}
    for _, item in ipairs(q) do
        if item.kind == "element" then insertElement(self, item.addon, item.key, item.def)
        else
            if not self.addons[item.addon] then self:RegisterAddon(item.addon) end
            insertTarget(self, item.addon, item.key, item.def, nil)
        end
    end


    if self.pendingRenames then
        for oldId, newId in pairs(self.pendingRenames) do rewriteRegistered(self, oldId, newId) end
        self.pendingRenames = nil
    end
end

function R:Unregister(addon, key)
    local id = R.Id(addon, key)
    self.elements[id] = nil
    self.targets[id] = nil
end

function R:UnregisterAddon(addon)
    for id, el in pairs(self.elements) do if el.addon == addon then self.elements[id] = nil end end
    for id, t in pairs(self.targets) do if t.addon == addon then self.targets[id] = nil end end
    self.addons[addon] = nil
end









function R:RenameKey(addon, old, new)
    if old == new then return false end
    local oldId, newId = R.Id(addon, old), R.Id(addon, new)
    if self.elements[newId] or self.targets[newId] then return false end


    local db = NS.db
    local a = db and db.addons and db.addons[addon]
    if a and a.elements and a.elements[old] ~= nil then
        a.elements[new] = a.elements[old]
        a.elements[old] = nil
    end

    local el = self.elements[oldId]
    if el then
        self.elements[oldId] = nil
        el.key, el.id = new, newId
        self.elements[newId] = el
    end

    local target = self.targets[oldId]
    if target then
        self.targets[oldId] = nil
        target.key, target.id = new, newId
        self.targets[newId] = target
    end

    rewriteRegistered(self, oldId, newId)
    for _, item in ipairs(self.queue) do
        if item.kind == "element" then
            local ok, pos = pcall(item.def.getPos)
            if ok then rewriteRecord(pos, oldId, newId) end
            if item.def.twin == oldId then item.def.twin = newId end
        end
    end


    self.pendingRenames = self.pendingRenames or {}
    self.pendingRenames[oldId] = newId
    return true
end




function R:Get(id) return self.elements[id] end
function R:GetTarget(id) return self.targets[id] end
function R:GetAddon(name) return self.addons[name] end

function R:SortedElements()
    local list = {}
    for _, el in pairs(self.elements) do tinsert(list, el) end
    tsort(list, function(a, b) return a.id < b.id end)
    return list
end








function R:GroupedElements(addon)
    local out, buckets, ungrouped = {}, {}, nil
    for _, el in ipairs(self:SortedElements()) do
        if el.addon == addon then
            if el.group == nil then
                if not ungrouped then
                    ungrouped = { group = nil, elements = {} }
                    tinsert(out, 1, ungrouped)
                end
                tinsert(ungrouped.elements, el)
            else
                local bucket = buckets[el.group]
                if not bucket then
                    bucket = { group = el.group, elements = {} }
                    buckets[el.group] = bucket
                    tinsert(out, bucket)
                end
                tinsert(bucket.elements, el)
            end
        end
    end
    for _, bucket in ipairs(out) do
        tsort(bucket.elements, function(a, b)
            if a.title == b.title then return a.id < b.id end
            return a.title < b.title
        end)
    end
    return out
end

function R:SortedTargets()
    local list = {}
    for _, t in pairs(self.targets) do tinsert(list, t) end
    tsort(list, function(a, b) return a.id < b.id end)
    return list
end




function R:GetFrame(entry)
    if entry.getFrame then return entry.getFrame() end
    return entry.frame
end



function R:GetSize(entry)
    if entry.getRect then
        local r = entry.getRect()
        if r then return r.w, r.h end
    end

    if entry.getSize then return entry.getSize() end
    local f = self:GetFrame(entry)
    if not f then return nil end
    local w, h = f:GetSize()
    if not w then return nil end
    local ratio = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return w * ratio, h * ratio
end



function R:GetRect(entry)
    if entry.getRect then
        local r = entry.getRect()
        if not r then return nil end
        return { x = r.x, y = r.y, w = r.w, h = r.h }
    end
    local f = self:GetFrame(entry)
    if not f then return nil end
    local cx, cy = f:GetCenter()
    if not cx then return nil end
    local ratio = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local ux, uy = UIParent:GetCenter()
    local w, h = self:GetSize(entry)
    if not w then return nil end
    return { x = cx * ratio - ux, y = cy * ratio - uy, w = w, h = h }
end







function R.IsFrameVisible(f)
    if not f then return false end
    if f.IsVisible then return f:IsVisible() and true or false end
    return f.IsShown and f:IsShown() and true or false
end







function R:IsTargetAvailable(entry)
    if not entry then return false end


    if entry.watchFailed then return false end



    if not self:IsRelevant(entry) then return false end
    if entry.getRect then return entry.getRect() ~= nil end
    return R.IsFrameVisible(self:GetFrame(entry))
end








function R:GetPos(el)
    local ok, pos = pcall(el.getPos)
    if ok and type(pos) == "table" then
        el.recordBroken = nil
        return pos
    end
    if not el.recordBroken then
        el.recordBroken = true
        geterrorhandler()(ok and ("DandersMover: getPos for " .. el.id .. " must return a table") or pos)
    end
    if not el.standInPos then
        local d = el.default or {}
        el.standInPos = { point = d.point or "CENTER", x = d.x or 0, y = d.y or 0 }
    end
    return el.standInPos
end















function R:BeginCanonMemo()
    self._canonDepth = (self._canonDepth or 0) + 1
    if self._canonDepth == 1 then self._canonMemo = {} end
end

function R:EndCanonMemo()
    local depth = (self._canonDepth or 0) - 1
    if depth < 0 then depth = 0 end
    self._canonDepth = depth
    if depth == 0 then self._canonMemo = nil end
end




local function aliasFrame(entry)
    if not entry.getFrame then return entry.frame end
    local ok, f = pcall(entry.getFrame)
    return ok and f or nil
end

function R:CanonicalId(targetId)
    local m = self._canonMemo; if m and m[targetId] ~= nil then return m[targetId] end
    local target = self.targets[targetId]
    if not target then if m then m[targetId] = targetId end return targetId end
    if target.element then
        local id = target.element.id
        if m then m[targetId] = id end
        return id
    end
    local f = aliasFrame(target)
    if not f then if m then m[targetId] = targetId end return targetId end
    for id, el in pairs(self.elements) do
        if aliasFrame(el) == f then
            if m then m[targetId] = id end
            return id
        end
    end
    if m then m[targetId] = targetId end
    return targetId
end





function R:ActiveAnchor(el)
    local pos = self:GetPos(el)
    local a = pos.anchor
    if not a then return nil end
    if self:IsTargetAvailable(self.targets[a.target]) then return a end
    if a.fallback and self:IsTargetAvailable(self.targets[a.fallback.target]) then return a.fallback end
    return nil
end



function R:ParentIds(elId)
    local el = self.elements[elId]
    if not el then return nil end
    local pos = self:GetPos(el)
    local a = pos.anchor
    if not a then return nil end
    local primary = self:CanonicalId(a.target)
    if a.fallback then return primary, self:CanonicalId(a.fallback.target) end
    return primary
end


function R:ParentId(elId)
    local el = self.elements[elId]
    if not el then return nil end
    local a = self:ActiveAnchor(el)
    return a and self:CanonicalId(a.target) or nil
end




function R:HasChildren(targetId)
    local canon = self:CanonicalId(targetId)
    for _, el in pairs(self.elements) do
        local primary, backup = self:ParentIds(el.id)
        if primary == canon or backup == canon then return true end
    end
    return false
end

function R:Children(targetId)
    local canon = self:CanonicalId(targetId)
    local out = {}
    for _, el in pairs(self.elements) do
        local primary, backup = self:ParentIds(el.id)
        if primary == canon or backup == canon then tinsert(out, el) end
    end
    return out
end















function R:WouldCreateCycle(elId, targetId)
    local frontier, seen = { self:CanonicalId(targetId) }, {}
    while #frontier > 0 do
        local nxt = {}
        for _, id in ipairs(frontier) do
            if id == elId then return true end
            if not seen[id] then
                seen[id] = true
                local primary, backup = self:ParentIds(id)
                if primary then tinsert(nxt, primary) end
                if backup then tinsert(nxt, backup) end
                local t = self.targets[id]
                if t and t.partOf then tinsert(nxt, t.partOf) end
            end
        end
        frontier = nxt
    end
    return false
end

function R:Descendants(targetId)
    local out, seen, frontier = {}, {}, { targetId }
    while #frontier > 0 do
        local next = {}
        for _, id in ipairs(frontier) do
            for _, child in ipairs(self:Children(id)) do
                if not seen[child.id] then
                    seen[child.id] = true
                    tinsert(out, child)
                    tinsert(next, child.id)
                end
            end
        end
        frontier = next
    end
    return out
end

function R:IsOccupied(targetId, edge, align, excludeId)
    local canon = self:CanonicalId(targetId)
    for _, el in pairs(self.elements) do
        if el.id ~= excludeId then
            local a = self:GetPos(el).anchor
            if a and a.edge == edge and a.align == align and self:CanonicalId(a.target) == canon then return true end
        end
    end
    return false
end







NS.forcedRelevant = {}

function R:IsRelevant(entry)
    if not entry then return false end
    if NS.forcedRelevant[entry.id] then return true end
    if entry.isRelevant == nil then return true end
    local ok, res = pcall(entry.isRelevant)
    if not ok then

        if not entry.relevantErrorReported then
            entry.relevantErrorReported = true
            geterrorhandler()(res)
        end
        return true
    end
    return res and true or false
end





function R:NormalizeFilter(filter)
    if filter == nil then return nil end
    if type(filter) == "string" then return { addon = filter } end
    if type(filter) ~= "table" then error("DandersMover: Unlock filter must be nil, a string or a table", 3) end
    local out = { addon = filter.addon }
    if filter.keys ~= nil then
        if type(filter.keys) ~= "table" then error("DandersMover: Unlock filter.keys must be a table", 3) end
        if type(out.addon) ~= "string" then error("DandersMover: Unlock filter.keys needs filter.addon", 3) end
        out.keySet = {}
        for _, key in ipairs(filter.keys) do out.keySet[key] = true end
    end
    return out
end







function R:IsInSession(filter, el)
    if not self:IsEnabled(el.addon, el.key) then return false end
    self:GetPos(el)
    if el.recordBroken then return false end
    if filter and filter.addon == el.addon and filter.keySet then
        return filter.keySet[el.key] == true
    end
    return self:IsRelevant(el)
end




function R:WantsProxy(filter, el)
    if not self:IsInSession(filter, el) then return false end
    if filter and filter.addon and el.addon ~= filter.addon then
        return (NS.db and NS.db.showOtherAddons) and true or false
    end
    return true
end







function R:IsSecure(el)
    if el.secure ~= nil then return el.secure and true or false end
    local ok, f = pcall(self.GetFrame, self, el)
    if not ok or not f or not f.IsProtected then return false end
    local okP, protected = pcall(f.IsProtected, f)
    return okP and protected and true or false
end



function R:IsWatched(obj)
    if obj.watch ~= nil then return obj.watch and true or false end
    local addon = self.addons[obj.addon]
    return not addon or addon.watch ~= false
end




function R:IsEnabled(addon, key)
    local db = NS.db
    if not db or not db.addons then return true end
    local a = db.addons[addon]
    if not a then return true end
    if a.enabled == false then return false end
    if key and a.elements and a.elements[key] == false then return false end
    return true
end





function R:SetEnabled(addon, key, enabled)
    local db = NS.db
    if not db then return end
    db.addons = db.addons or {}
    local a = db.addons[addon]
    if not a then a = { enabled = true, elements = {} }; db.addons[addon] = a end
    a.elements = a.elements or {}
    if key then
        if enabled then a.elements[key] = nil else a.elements[key] = false end
    else
        a.enabled = enabled and true or false
    end
end
