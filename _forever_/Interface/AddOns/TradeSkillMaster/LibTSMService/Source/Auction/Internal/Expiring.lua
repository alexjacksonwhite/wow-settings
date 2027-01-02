-- ------------------------------------------------------------------------------ --
--                                TradeSkillMaster                                --
--                          https://tradeskillmaster.com                          --
--    All Rights Reserved - Detailed license information included with addon.     --
-- ------------------------------------------------------------------------------ --

local LibTSMService = select(2, ...).LibTSMService
local Expiring = LibTSMService:InitInternal("Auction.Expiring")
local Scanner = LibTSMService:Include("Auction.Scanner")
local Table = LibTSMService:From("LibTSMUtil"):Include("Lua.Table")
local CallbackRegistry = LibTSMService:From("LibTSMUtil"):IncludeClassType("CallbackRegistry")
local AuctionHouse = LibTSMService:From("LibTSMWoW"):Include("API.AuctionHouse")
local SessionInfo = LibTSMService:From("LibTSMWoW"):Include("Util.SessionInfo")
local private = {
	storage = nil,
	callbacks = CallbackRegistry.NewList(),
}
local SECONDS_PER_HOUR = 60 * 60
local EXPIRE_TIME_PRECISION = 60



-- ============================================================================
-- Module Functions
-- ============================================================================

---Loads and sets the stored data table.
---@param expiresData table<string,table<number,true>> Auction expire times by character
function Expiring.Load(expiresData)
	private.storage = expiresData
end

---Starts auction expiring tracking.
function Expiring.Start()
	Scanner.RegisterThrottledIndexCallback(private.HandleThrottledAuctionsUpdate)
	AuctionHouse.SecureHookPost(private.PostAuctionHookHandler)
end

---Registers a callback for when the expires data changes.
---@param callback fun() The callback function
function Expiring.RegisterCallback(callback)
	private.callbacks:Add(callback)
end

---Handles expired auction mail being in the inbox.
function Expiring.HandleExpiredMail()
	local expireTimes = private.CopyExpireTimes()
	local currentTime = LibTSMService.GetTime()
	if private.HasExpireTimeBetween(expireTimes, 0, currentTime) then
		return
	end
	expireTimes[currentTime] = true
	private.SetExpireTimes(expireTimes)
end

---Handles there being no expired auction mail left in the inbox.
---@param maxExpireTime number The latest expire time to clear
function Expiring.HandleNoExpiredMail(maxExpireTime)
	local expireTimes = private.CopyExpireTimes()
	for expireTime in pairs(expireTimes) do
		if expireTime <= maxExpireTime then
			expireTimes[expireTime] = nil
		end
	end
	private.SetExpireTimes(expireTimes)
end



-- ============================================================================
-- Private Helper Functions
-- ============================================================================

function private.HandleThrottledAuctionsUpdate()
	local expireTimes = private.CopyExpireTimes()
	local currentTime = LibTSMService.GetTime()
	local isClassicAuctionHouse = LibTSMService.IsVanillaClassic() or LibTSMService.IsBCClassic()
	local hasAllExpireTimes = Scanner.IsIndexComplete()
	if isClassicAuctionHouse then
		hasAllExpireTimes = AuctionHouse.GetNumOwned() == 0
	end
	if hasAllExpireTimes then
		for expireTime in pairs(expireTimes) do
			if expireTime > currentTime + EXPIRE_TIME_PRECISION then
				expireTimes[expireTime] = nil
			end
		end
	end
	if not isClassicAuctionHouse then
		local query = Scanner.NewIndexQuery()
			:AutoRelease()
			:Equal("isSold", false)
			:GreaterThan("duration", currentTime)
			:OrderBy("duration", true)
		local prevExpireTime = 0
		for _, expireTime in query:Iterator("duration") do
			if expireTime > prevExpireTime + EXPIRE_TIME_PRECISION then
				expireTimes[expireTime] = true
				prevExpireTime = expireTime
			end
		end
	end
	private.SetExpireTimes(expireTimes)
end

function private.PostAuctionHookHandler(duration)
	local hours = AuctionHouse.DURATION_HOURS[duration]
	if not hours then
		error("Invalid duration: "..tostring(duration))
	end
	local expireTimes = private.CopyExpireTimes()
	local expireTime = floor(LibTSMService.GetTime() + hours * SECONDS_PER_HOUR)
	if private.HasExpireTimeBetween(expireTimes, expireTime - EXPIRE_TIME_PRECISION, expireTime) then
		return
	end
	expireTimes[expireTime] = true
	private.SetExpireTimes(expireTimes)
end

function private.HasExpireTimeBetween(expireTimes, minTime, maxTime)
	for expireTime in pairs(expireTimes) do
		if expireTime > minTime and expireTime <= maxTime then
			return true
		end
	end
	return false
end

function private.CopyExpireTimes()
	local expireTimes = {}
	Table.CopyFrom(expireTimes, private.storage[SessionInfo.GetCharacterName()] or {})
	return expireTimes
end

function private.SetExpireTimes(expireTimes)
	local characterName = SessionInfo.GetCharacterName()
	if Table.Equal(private.storage[characterName] or {}, expireTimes) then
		return
	end
	private.storage[characterName] = next(expireTimes) and expireTimes or nil
	private.callbacks:CallAll()
end
