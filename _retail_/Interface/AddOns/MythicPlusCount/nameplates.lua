-- MythicPlusCount - Nameplates: provider detection + shared overlay rendering.
local ADDON_NAME, NS = ...
local MPC = NS.MPC

local Nameplates = {}
MPC.Nameplates = Nameplates

local activeAdapter = nil

Nameplates.ANCHOR_MAP = {
    ["TOP"]         = { point = "BOTTOM",      relPoint = "TOP",         xMul = 0,  yMul = 1  },
    ["BOTTOM"]      = { point = "TOP",         relPoint = "BOTTOM",      xMul = 0,  yMul = -1 },
    ["LEFT"]        = { point = "RIGHT",       relPoint = "LEFT",        xMul = -1, yMul = 0  },
    ["RIGHT"]       = { point = "LEFT",        relPoint = "RIGHT",       xMul = 1,  yMul = 0  },
    ["TOPLEFT"]     = { point = "BOTTOMRIGHT", relPoint = "TOPLEFT",     xMul = -1, yMul = 1  },
    ["TOPRIGHT"]    = { point = "BOTTOMLEFT",  relPoint = "TOPRIGHT",    xMul = 1,  yMul = 1  },
    ["BOTTOMLEFT"]  = { point = "TOPRIGHT",    relPoint = "BOTTOMLEFT",  xMul = -1, yMul = -1 },
    ["BOTTOMRIGHT"] = { point = "TOPLEFT",     relPoint = "BOTTOMRIGHT", xMul = 1,  yMul = -1 },
    ["CENTER"]      = { point = "CENTER",      relPoint = "CENTER",      xMul = 0,  yMul = 0  },
}

local DEFAULT_FONT_NAME = "Friz Quadrata TT"

local BUILTIN_FONTS = {
    ["Friz Quadrata TT"] = "Fonts\\FRIZQT__.TTF",
    ["Friz Quadrata"]    = "Fonts\\FRIZQT__.TTF",
    ["Arial Narrow"]     = "Fonts\\ARIALN.TTF",
    ["Morpheus"]         = "Fonts\\MORPHEUS.TTF",
    ["Skurri"]           = "Fonts\\skurri.TTF",
    ["2002"]             = "Fonts\\2002.TTF",
    ["2002 Bold"]        = "Fonts\\2002B.TTF",
    ["Expressway"]       = "Fonts\\expressway.TTF",
}

local LSM
local function GetLSM()
    if LSM == nil then
        LSM = LibStub and LibStub("LibSharedMedia-3.0", true) or false
    end
    return LSM
end

Nameplates.FONTS = {}
do
    local lsm = GetLSM()
    if lsm then
        local mediaFonts = lsm:HashTable("font")
        if mediaFonts then
            for name in pairs(mediaFonts) do
                Nameplates.FONTS[#Nameplates.FONTS + 1] = { label = name }
            end
        end
    end
    if #Nameplates.FONTS == 0 then
        Nameplates.FONTS[1] = { label = DEFAULT_FONT_NAME }
    end
    table.sort(Nameplates.FONTS, function(a, b) return a.label:lower() < b.label:lower() end)
end

local function FetchFont(name)
    if not name or name == "" then return NS.DEFAULT_FONT end
    local lsm = GetLSM()
    if lsm then
        local path = lsm:Fetch("font", name)
        if path then return path end
    end
    if BUILTIN_FONTS[name] then return BUILTIN_FONTS[name] end
    if name:find("\\") or name:find("/") then return name end
    return NS.DEFAULT_FONT
end

function Nameplates:GetFont()         return FetchFont(MPC.db.nameplates.font) end
function Nameplates:GetBarFont()      return FetchFont(MPC.db.progressBar.font) end
function Nameplates:GetFontPath(name) return FetchFont(name) end

function Nameplates:GetAnchorInfo()
    local db = MPC.db.nameplates
    local placement = MPC.db.nameplates_placement or "outside"

    if placement == "inside" then
        return "CENTER", "CENTER", db.offsetX or 0, db.offsetY or 0
    end

    local key = db.anchor or "BOTTOM"
    local a = self.ANCHOR_MAP[key] or self.ANCHOR_MAP["BOTTOM"]
    return a.point, a.relPoint,
           (db.offsetX or 0) + a.xMul * 2,
           (db.offsetY or 2) + a.yMul * 2
end

-- Render forces onto a FontString. String concat with a SecretValue taints;
-- SetFormattedText forwards tainted args through Blizzard-owned formatter.
function Nameplates:ApplyOverlayText(fs, info)
    if not fs or not info then return end
    local db = MPC.db and MPC.db.nameplates or {}
    local showCount   = db.showCount
    local showPercent = db.showPercent

    if not showCount and not showPercent then fs:SetText("") return end

    if showCount and showPercent and info.value ~= nil and info.pctStr ~= nil then
        if pcall(fs.SetFormattedText, fs, "%s | %s%%", info.value, info.pctStr) then return end
    end
    if showPercent and info.pctStr ~= nil then
        if pcall(fs.SetFormattedText, fs, "%s%%", info.pctStr) then return end
        if pcall(fs.SetText, fs, info.pctStr) then return end
    end
    if showCount and info.value ~= nil then
        if pcall(fs.SetText, fs, info.value) then return end
    end
    fs:SetText("")
end

function Nameplates:FormatOverlayText(info)
    return info and info.pctStr or ""
end

function Nameplates:ApplyOverlayStyle(fs, anchor)
    local db = MPC.db.nameplates
    if not pcall(fs.SetFont, fs, self:GetFont(), db.fontSize or 9, "OUTLINE") then
        fs:SetFont(NS.DEFAULT_FONT, db.fontSize or 9, "OUTLINE")
    end
    local c = db.fontColor or { r = 0.2, g = 1.0, b = 0.6, a = 1.0 }
    fs:SetTextColor(c.r, c.g, c.b, c.a)
    fs:ClearAllPoints()
    local pt, relPt, ox, oy = self:GetAnchorInfo()
    fs:SetPoint(pt, anchor or fs:GetParent(), relPt, ox, oy)
end

-- Build a nameplate adapter. `spec` provides:
--   name        : display label for debug output
--   isAvailable : optional fn() -> bool (defaults to true)
--   getAnchor   : fn(nameplate) -> Frame (where the overlay FontString anchors)
--   getParent   : optional fn(nameplate) -> Frame (where FontString is created; defaults to nameplate)
function Nameplates:MakeAdapter(spec)
    local adapter  = { _name = spec.name }
    local overlays = {}

    adapter.IsAvailable = spec.isAvailable or function() return true end
    function adapter:Init() MPC:Debug(self._name .. " adapter initialized") end

    function adapter:OnNameplateAdded(unitToken)
        if not self:IsAvailable() then return end
        local nameplate = C_NamePlate.GetNamePlateForUnit(unitToken)
        if not nameplate then return end
        local info = MPC.Util:GetUnitForcesInfo(unitToken)
        if not info then return end
        self:ShowOverlay(nameplate, info)
    end

    function adapter:OnNameplateRemoved(unitToken)
        local nameplate = C_NamePlate.GetNamePlateForUnit(unitToken)
        if nameplate and overlays[nameplate] then overlays[nameplate]:Hide() end
    end

    function adapter:ShowOverlay(nameplate, info)
        local parent = (spec.getParent and spec.getParent(nameplate)) or nameplate
        local fs = overlays[nameplate]
        if fs and fs:GetParent() ~= parent then
            fs:Hide(); fs = nil
        end
        if not fs then
            fs = parent:CreateFontString(nil, "OVERLAY")
            overlays[nameplate] = fs
        end

        local anchor = spec.getAnchor and spec.getAnchor(nameplate) or nameplate
        MPC.Nameplates:ApplyOverlayStyle(fs, anchor)
        MPC.Nameplates:ApplyOverlayText(fs, info)
        fs:Show()
    end

    function adapter:HideOverlay(nameplate)
        local fs = overlays[nameplate]
        if fs then fs:Hide() end
    end

    return adapter
end

function Nameplates:Init()
    C_Timer.After(2, function() self:DetectAdapter() end)
end

function Nameplates:DetectAdapter()
    if not MPC.db then return end
    local provider = MPC.db.nameplates.provider
    local A = MPC.Adapters

    local function pick(name, adapter)
        activeAdapter = adapter
        MPC:Debug("Nameplate adapter: " .. name)
    end

    if provider == "plater"       or (provider == "auto" and A.Plater       and A.Plater:IsAvailable())       then pick("Plater",       A.Plater)
    elseif provider == "elvui"    or (provider == "auto" and A.ElvUI        and A.ElvUI:IsAvailable())        then pick("ElvUI",        A.ElvUI)
    elseif provider == "platynator" or (provider == "auto" and A.Platynator and A.Platynator:IsAvailable())   then pick("Platynator",   A.Platynator)
    elseif provider == "ryoui"    or (provider == "auto" and A.RyoUI        and A.RyoUI:IsAvailable())        then pick("RyoUI",        A.RyoUI)
    elseif provider == "threatplates" or (provider == "auto" and A.ThreatPlates and A.ThreatPlates:IsAvailable()) then pick("ThreatPlates", A.ThreatPlates)
    else pick("Blizzard (default)", A.Blizzard)
    end

    if activeAdapter and activeAdapter.Init then activeAdapter:Init() end
    self:RefreshAll()
end

function Nameplates:OnNameplateAdded(unitToken)
    local db = MPC.db and MPC.db.nameplates
    local show = true

    if not db or not db.enabled then
        show = false
    elseif MPC.db.developerMode then
        show = true
    elseif db.onlyInMythicPlus and not MPC.Util:IsInMythicPlus() then
        show = false
    elseif not MPC.Util:IsInMythicPlus() and not MPC.db.showOutsideMPlus and not MPC.Util:GetCurrentMapID() then
        show = false
    end

    if not show then
        if activeAdapter and activeAdapter.OnNameplateRemoved then
            activeAdapter:OnNameplateRemoved(unitToken)
        end
        return
    end

    if activeAdapter and activeAdapter.OnNameplateAdded then
        activeAdapter:OnNameplateAdded(unitToken)
    end
end

function Nameplates:OnNameplateRemoved(unitToken)
    if activeAdapter and activeAdapter.OnNameplateRemoved then
        activeAdapter:OnNameplateRemoved(unitToken)
    end
end

function Nameplates:RefreshAll()
    if not MPC.db then return end
    -- Prefer C_NamePlate.GetNamePlates() — only returns real plates.
    if C_NamePlate and C_NamePlate.GetNamePlates then
        for _, plate in ipairs(C_NamePlate.GetNamePlates()) do
            local unit = plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit)
            if unit then self:OnNameplateAdded(unit) end
        end
        return
    end
    for i = 1, 40 do
        local unitToken = "nameplate" .. i
        if UnitExists(unitToken) then self:OnNameplateAdded(unitToken) end
    end
end

function Nameplates:GetActiveAdapterName()
    local A = MPC.Adapters
    if     activeAdapter == A.Plater       then return "Plater"
    elseif activeAdapter == A.ElvUI        then return "ElvUI"
    elseif activeAdapter == A.Platynator   then return "Platynator"
    elseif activeAdapter == A.RyoUI        then return "RyoUI"
    elseif activeAdapter == A.ThreatPlates then return "ThreatPlates"
    else return "Blizzard"
    end
end

local bootFrame = CreateFrame("Frame")
bootFrame:RegisterEvent("PLAYER_LOGIN")
bootFrame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    local ef = CreateFrame("Frame")
    ef:RegisterEvent("NAME_PLATE_UNIT_ADDED")
    ef:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
    ef:RegisterEvent("PLAYER_ENTERING_WORLD")
    ef:SetScript("OnEvent", function(_, event, ...)
        if event == "NAME_PLATE_UNIT_ADDED" then
            Nameplates:OnNameplateAdded(...)
        elseif event == "NAME_PLATE_UNIT_REMOVED" then
            Nameplates:OnNameplateRemoved(...)
        elseif event == "PLAYER_ENTERING_WORLD" then
            C_Timer.After(1, function() Nameplates:DetectAdapter() end)
        end
    end)

    C_Timer.NewTicker(3.0, function()
        if not MPC.db then return end
        if MPC.Util:IsInMythicPlus() or MPC.db.showOutsideMPlus then
            Nameplates:RefreshAll()
        end
    end)
end)
