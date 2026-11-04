local addonName, NS = ...


if not NS.Lib then return end








local Pk = {}
NS.Picker = Pk

local Registry, UI, L = NS.Registry, NS.UI, NS.L
local ipairs, tinsert = ipairs, table.insert


Pk.NONE = "NONE"




function Pk:Options(el, kind)
    local order = {}
    local options = { _order = order }
    if not el then return options, order end

    local pos = Registry:GetPos(el)
    local primaryId = pos.anchor and pos.anchor.target or nil



    local descendant = {}
    for _, child in ipairs(Registry:Descendants(el.id)) do descendant[child.id] = true end

    if kind == "fallback" then
        tinsert(order, Pk.NONE)
        options[Pk.NONE] = { value = Pk.NONE, text = L["None"] }
    end






    local buckets, seen = {}, {}
    for _, t in ipairs(Registry:SortedTargets()) do
        local canon = Registry:CanonicalId(t.id)
        if canon ~= el.id
            and not descendant[canon]

            and Registry:IsEnabled(t.addon, t.key)

            and not (kind == "fallback" and t.id == primaryId)
            and not Registry:WouldCreateCycle(el.id, t.id)
        then
            local addon = Registry:GetAddon(t.addon)
            local addonTitle = addon and addon.title or t.addon
            local key = "__hdr_" .. t.addon .. "\30" .. (t.group or "")
            local bucket = seen[key]
            if not bucket then
                bucket = {
                    key = key,
                    text = t.group and (addonTitle .. " — " .. t.group) or addonTitle,
                    targets = {},
                }
                seen[key] = bucket
                tinsert(buckets, bucket)
            end
            tinsert(bucket.targets, t)
        end
    end

    for _, bucket in ipairs(buckets) do
        tinsert(order, bucket.key)
        options[bucket.key] = { header = true, text = bucket.text }
        for _, t in ipairs(bucket.targets) do



            local text, color = t.title, nil
            if not Registry:IsTargetAvailable(t) then
                text = t.title .. " " .. L["(hidden)"]
                color = UI.Colors.textDim
            end
            tinsert(order, t.id)
            options[t.id] = { value = t.id, text = text, color = color }
        end
    end

    return options, order
end
