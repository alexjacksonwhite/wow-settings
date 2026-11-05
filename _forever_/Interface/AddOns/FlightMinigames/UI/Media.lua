local ADDON, ns = ...

-- Art, sound and font helpers shared by the window and both games.

local Media = {}
ns.Media = Media

local ROOT = "Interface\\AddOns\\FlightMinigames\\media\\"
local FONT = "Fonts\\FRIZQT__.TTF"

Media.ICON = "Interface\\Icons\\INV_Misc_Dice_02"

local function filePath(name, extension)
    return ROOT .. name:gsub("/", "\\") .. extension
end

-- Effects ask for the same art many times a second, so each texture path is
-- built once and remembered.
-- Art named here ships as DXT5 BLP rather than TGA (Media.BLP[name] = true, set as it loads).
Media.BLP = {}
local texturePaths = setmetatable({}, { __index = function(cache, name)
    local path = filePath(name, Media.BLP[name] and ".blp" or ".tga")
    cache[name] = path
    return path
end })

function Media.Tex(name)
    return texturePaths[name]
end

-- Big soft art ships as compressed BLP: the GemWaves maps (DXT1, a fifth of a TGA's size) and
-- the gilded barrel's gleam sheet (DXT5, a third).
function Media.Blp(name)
    return filePath(name, ".blp")
end

-- Everything placed this way has only its centre anchored, so setting it again simply moves it:
-- no clearing first, and the parent asked for once. Called for every piece in play, every frame.
-- NaN or infinity (x - x is then not 0) never reaches the client.
function Media.Place(region, x, y)
    if x - x ~= 0 or y - y ~= 0 then return end
    local parent = region.placeParent
    if not parent then
        parent = region:GetParent()
        region.placeParent = parent
    end
    region:SetPoint("CENTER", parent, "TOPLEFT", x, -y)
end

-- The first of `list` (paths of the game's own files) this client has, as its file id, else `own`.
-- The flavors don't all ship the same art (the Classic clients lack some spell art and icons), and a
-- missing file draws as a green square. The check is trusted only if it finds the question mark icon:
-- a client where it can't gets the first path as it is.
local canCheck
function Media.GameFile(list, own)
    if canCheck == nil then
        canCheck = GetFileIDFromPath and GetFileIDFromPath("Interface\\Icons\\INV_Misc_QuestionMark") and true or false
    end
    if not canCheck then return list[1] end
    for _, path in ipairs(list) do
        local id = GetFileIDFromPath(path)
        if id then return id end
    end
    return own
end

-- Whether the client has an atlas, asked once a name (the client's atlases never change in a session).
local atlasKnown = {}
function Media.HasAtlas(name)
    local known = atlasKnown[name]
    if known == nil then
        known = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name) and true or false
        atlasKnown[name] = known
    end
    return known
end

-- Forever reskins much of the modern client's art in Classic bronze (its "-c60" atlases: the
-- action button frame, tooltip border, cannon ring, group finder wood). Retail has the same
-- atlas names in Dragonflight silver, and lacks the Forever-only ones: there, silver frames are
-- tinted BRONZE and the missing pieces are swapped for the nearest retail art.
Media.CLASSIC_ART = Media.HasAtlas("heavybronze-frame-basic")
Media.BRONZE = Media.CLASSIC_ART and { 1, 1, 1 } or { 0.95, 0.78, 0.55 }
Media.RETAIL = select(4, GetBuildInfo()) >= 120000 and not Media.CLASSIC_ART
function Media.Bronze(tex)
    local c = Media.BRONZE
    tex:SetVertexColor(c[1], c[2], c[3])
    return tex
end

-- Drawn art: flat colour and gradients stand in for texture files. A gradient
-- runs from its first colour (left or bottom) to its second; a client without
-- SetGradient gets the average as one flat colour.
function Media.Gradient(tex, orientation, from, to)
    tex:SetColorTexture(1, 1, 1, 1)
    if CreateColor and tex.SetGradient
        and pcall(tex.SetGradient, tex, orientation, CreateColor(from[1], from[2], from[3], from[4]), CreateColor(to[1], to[2], to[3], to[4])) then
        return tex
    end
    tex:SetColorTexture((from[1] + to[1]) / 2, (from[2] + to[2]) / 2, (from[3] + to[3]) / 2, (from[4] + to[4]) / 2)
    return tex
end

-- A rim of the given thickness just inside a frame; `fade` makes it a soft
-- glow that thins to nothing inward instead of a hard line.
function Media.Rim(parent, layer, sub, thickness, color, fade, blend)
    local clear = { color[1], color[2], color[3], 0 }
    local function Edge(a, b, orientation, from, to, w, h)
        local t = parent:CreateTexture(nil, layer, nil, sub)
        t:SetPoint(a)
        t:SetPoint(b)
        if w then t:SetWidth(w) else t:SetHeight(h) end
        if fade then Media.Gradient(t, orientation, from, to) else t:SetColorTexture(color[1], color[2], color[3], color[4]) end
        if blend then t:SetBlendMode(blend) end
    end
    Edge("TOPLEFT", "TOPRIGHT", "VERTICAL", clear, color, nil, thickness)
    Edge("BOTTOMLEFT", "BOTTOMRIGHT", "VERTICAL", color, clear, nil, thickness)
    Edge("TOPLEFT", "BOTTOMLEFT", "HORIZONTAL", color, clear, thickness)
    Edge("TOPRIGHT", "BOTTOMRIGHT", "HORIZONTAL", clear, color, thickness)
end

function Media.Play(name)
    if ns.db and ns.db.mute then return end
    PlaySoundFile(filePath(name, ".ogg"), "SFX")
end

-- Fonts -------------------------------------------------------------------

local COLORS = {
    gold = { 1, 0.82, 0 },
    white = { 1, 1, 1 },
    gray = { 0.62, 0.62, 0.62 },
    blue = { 0.75, 0.92, 1 },
}

function Media.FontFile()
    return FONT
end

-- One shared font object per size, colour and outline, so text that uses the
-- same look shares a single object.
local fonts = {}
function Media.Font(size, color, flags)
    color, flags = color or "white", flags or "OUTLINE"
    local key = size .. color .. flags
    local font = fonts[key]
    if not font then
        local rgb = COLORS[color]
        font = CreateFont("FlightMinigamesFont" .. key:gsub("%W", ""))
        font:SetFont(FONT, size, flags)
        font:SetTextColor(rgb[1], rgb[2], rgb[3])
        fonts[key] = font
    end
    return font
end

-- A small object pool: Acquire() reuses a released object or makes a new one.
-- Spare() is how many are ready; Stock() makes one ahead of need, so a busy
-- moment can be met from the shelf rather than by building in one frame.
function Media.Pool(create, reset)
    local spare = {}
    return {
        Acquire = function() return table.remove(spare) or create() end,
        Release = function(object)
            if reset then reset(object) end
            spare[#spare + 1] = object
        end,
        Spare = function() return #spare end,
        Stock = function()
            local object = create()
            if reset then reset(object) end
            spare[#spare + 1] = object
        end,
    }
end
