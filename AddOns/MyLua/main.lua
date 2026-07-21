--mouse_tooltip
hooksecurefunc("GameTooltip_SetDefaultAnchor", function(s, p)
	s:SetOwner(p, "ANCHOR_CURSOR")
end)


--[[
-- these three lines define where to position the topright corner
-- negative x values go left, positive x values go right
-- negative y values go down, positive y values go up
local anchor = "TOPRIGHT"
local xOff = -200
local yOff = -200

local f = CreateFrame("Frame")
f:SetScript("OnEvent",function(self,event,addon)
  if IsAddOnLoaded("Blizzard_ObjectiveTracker") then
    local tracker = ObjectiveTrackerFrame
    tracker:ClearAllPoints()
    tracker:SetPoint(anchor,UIParent,xOff,yOff)
    hooksecurefunc(tracker,"SetPoint",function(self,anchorPoint,relativeTo,x,y)
      if anchorPoint~=anchor and x~=xOff and y~=yOff then
        self:SetPoint(anchor,UIParent,xOff,yOff)
      end
    end)
    self:UnregisterEvent("ADDON_LOADED")
  else
    self:RegisterEvent("ADDON_LOADED")
  end
end)
f:RegisterEvent("PLAYER_LOGIN")

hooksecurefunc(ObjectiveTrackerFrame,"SetPoint", 
function(self,anchorPoint,relativeTo,x,y) 
self:SetPoint("TOPRIGHT",UIParent,-1600,-5) end );
--]]


local frameHandler = CreateFrame("Frame")
frameHandler:SetScript("OnEvent", function(self, event)


if event == "PLAYER_ENTERING_WORLD" then

	--PlayerFrame
	PlayerFrame:Hide();
	
	--BuffFrame
	BuffFrame:ClearAllPoints();
	--BuffFrame:SetScale(1.2);
	BuffFrame:SetPoint("TOPRIGHT",UIParent,-5,-5);
	BuffFrame.SetPoint = function() end
	
	--Objectives
	--[[
	ObjectiveTrackerFrame:ClearAllPoints()
	ObjectiveTrackerFrame:SetPoint("TOPLEFT", 550, -50)
	ObjectiveTrackerFrame.SetPoint = function() end
	--]]
	
	
	end
end)
frameHandler:RegisterEvent("PLAYER_ENTERING_WORLD")