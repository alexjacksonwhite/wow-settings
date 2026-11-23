



local DF = DandersFrames

local type, ipairs, pcall = type, ipairs, pcall















local Router = {}
DF.ImportRouter = Router



Router.PREFIXES = {
    { prefix = "!DFP1!", kind = "profile" },
    { prefix = "!DFC1!", kind = "clickcast" },
    { prefix = "!DFF1!", kind = "filter" },
    { prefix = "!DFW1!", kind = "wizard" },


    { prefix = "!DF1!",  kind = "profile" },
    { prefix = "!DF2!",  kind = "profile" },
    { prefix = "!DF3!",  kind = "profile" },
    { prefix = "DF02:",  kind = "profile" },

    { prefix = "DF01:",  kind = "clickcast" },
}



function Router.Trim(str)
    if type(str) ~= "string" then return "" end
    return (str:match("^%s*(.-)%s*$")) or ""
end


function Router.Detect(str)
    local s = Router.Trim(str)
    if s == "" then return "empty", s end
    for _, p in ipairs(Router.PREFIXES) do
        if s:sub(1, #p.prefix) == p.prefix then return p.kind, s end
    end
    return "unknown", s
end















local function ParseProfile(out)
    if not DF.ValidateImportString then
        out.err = "unavailable"
        return out
    end
    local data, err = DF:ValidateImportString(out.str)
    if not data then
        out.err = err or "invalid"
        return out
    end
    out.ok, out.data = true, data
    local info = DF.GetImportInfo and DF:GetImportInfo(data)
    out.info = info
    out.name = info and info.profileName or nil
    return out
end

local function ParseClickCast(out)
    local CC = DF.ClickCast
    if not CC then
        out.err = "unavailable"
        return out
    end
    local s, data = out.str, nil
    if s:sub(1, 6) == "!DFC1!" and CC.DeserializeString then
        local ok, res = pcall(CC.DeserializeString, CC, s:sub(7))
        data = ok and res or nil
    elseif s:sub(1, 5) == "DF01:" and CC.DeserializeStringLegacy then
        local ok, res = pcall(CC.DeserializeStringLegacy, CC, s:sub(6))
        data = ok and res or nil
    end

    if type(data) ~= "table" or type(data.profile) ~= "table" then
        out.err = "corrupt"
        return out
    end
    out.ok, out.data = true, data
    out.name = type(data.profileName) == "string" and data.profileName or nil
    return out
end

local function ParseFilter(out)
    local R = DF.FilterRegistry
    if not (R and R.DecodeFilterString) then
        out.err = "unavailable"
        return out
    end
    local def, err = R:DecodeFilterString(out.str)
    if not def then
        out.err = err or "corrupt"
        return out
    end
    out.ok, out.data, out.name = true, def, def.name
    return out
end

function Router.Parse(str)
    local kind, s = Router.Detect(str)
    local out = { kind = kind, str = s, ok = false }
    if kind == "profile" then return ParseProfile(out) end
    if kind == "clickcast" then return ParseClickCast(out) end
    if kind == "filter" then return ParseFilter(out) end
    if kind == "wizard" then
        out.err = "wizard"
        return out
    end
    if kind == "unknown" then



        if DF.ValidateImportString then
            local data = DF:ValidateImportString(s)
            if data then
                out.kind = "profile"
                out.ok, out.data = true, data
                local info = DF.GetImportInfo and DF:GetImportInfo(data)
                out.info = info
                out.name = info and info.profileName or nil
                return out
            end
        end
        out.err = "unknown"
        return out
    end
    out.err = "empty"
    return out
end
