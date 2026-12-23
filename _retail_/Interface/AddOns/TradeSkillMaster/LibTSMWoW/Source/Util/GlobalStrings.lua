-- ------------------------------------------------------------------------------ --
--                                TradeSkillMaster                                --
--                          https://tradeskillmaster.com                          --
--    All Rights Reserved - Detailed license information included with addon.     --
-- ------------------------------------------------------------------------------ --

local LibTSMWoW = select(2, ...).LibTSMWoW
local GlobalStrings = LibTSMWoW:Init("Util.GlobalStrings")
local MoneyFormatter = LibTSMWoW:From("LibTSMUtil"):IncludeClassType("MoneyFormatter")
local private = {
	strings = {}, ---@type table<GlobalStringKey,string>
}
local KEYS = { ---@type GlobalStringKey[]
	"AH_EXACT_MATCH",
	"ALL",
	"ALL_INVENTORY_SLOTS",
	"ALT_KEY",
	"ALT_KEY_TEXT",
	"AUCTIONS",
	"AUCTION_HOUSE_ALL_AUCTIONS",
	"AUCTION_HOUSE_BID_LABEL",
	"AUCTION_HOUSE_BUYOUT_LABEL",
	"AUCTION_HOUSE_CANCEL_AUCTION_BUTTON",
	"AUCTION_HOUSE_DURATION_LABEL",
	"AUCTION_HOUSE_FILTER_UNCOLLECTED_ONLY",
	"AUCTION_HOUSE_FILTER_UPGRADES_ONLY",
	"AUCTION_HOUSE_FILTER_USABLE_ONLY",
	"AUCTION_HOUSE_HEADER_ITEM",
	"AUCTION_HOUSE_HEADER_SELLER",
	"AUCTION_HOUSE_HEADER_UNIT_PRICE",
	"AUCTION_HOUSE_QUANTITY_LABEL",
	"AUCTION_HOUSE_TOTAL_PRICE_LABEL",
	"AUCTION_SOLD_MAIL_SUBJECT",
	"BANK",
	"BROWSE",
	"BUYBACK",
	"BUYOUT",
	"CANCEL",
	"CLEAR_ALL",
	"COD",
	"CRAFT_IS_MAKEABLE",
	"CTRL_KEY",
	"CTRL_KEY_TEXT",
	"DAYS",
	"DONE",
	"EDIT",
	"ENSCRIBE",
	"GARRISON_LOCATION_TOOLTIP",
	"GUILD",
	"GUILD_BANK",
	"INBOX",
	"ITEM_LEVEL_ABBR",
	"LOGOUT",
	"MACROS",
	"NO",
	"NO_ATTACHMENTS",
	"OKAY",
	"OPENING",
	"PLAYER_OFFLINE",
	"PURCHASE",
	"RAID_WARNING",
	"REMOVE",
	"REPLY_MESSAGE",
	"RESET",
	"SEARCH",
	"SEND_LABEL",
	"SHIFT_KEY_TEXT",
	"TOTAL",
	"TRADESKILL_RANK_HEADER",
	"YES",
}

---@alias GlobalStringKey
---|"AH_EXACT_MATCH"
---|"ALL"
---|"ALL_INVENTORY_SLOTS"
---|"ALT_KEY"
---|"ALT_KEY_TEXT"
---|"AUCTIONS"
---|"AUCTION_HOUSE_ALL_AUCTIONS"
---|"AUCTION_HOUSE_BID_LABEL"
---|"AUCTION_HOUSE_BUYOUT_LABEL"
---|"AUCTION_HOUSE_CANCEL_AUCTION_BUTTON"
---|"AUCTION_HOUSE_DURATION_LABEL"
---|"AUCTION_HOUSE_FILTER_UNCOLLECTED_ONLY"
---|"AUCTION_HOUSE_FILTER_UPGRADES_ONLY"
---|"AUCTION_HOUSE_FILTER_USABLE_ONLY"
---|"AUCTION_HOUSE_HEADER_ITEM"
---|"AUCTION_HOUSE_HEADER_SELLER"
---|"AUCTION_HOUSE_HEADER_UNIT_PRICE"
---|"AUCTION_HOUSE_QUANTITY_LABEL"
---|"AUCTION_HOUSE_TOTAL_PRICE_LABEL"
---|"AUCTION_SOLD_MAIL_SUBJECT"
---|"BANK"
---|"BROWSE"
---|"BUYBACK"
---|"BUYOUT"
---|"CANCEL"
---|"CLEAR_ALL"
---|"COD"
---|"CRAFT_IS_MAKEABLE"
---|"CTRL_KEY"
---|"CTRL_KEY_TEXT"
---|"DAYS"
---|"DONE"
---|"EDIT"
---|"ENSCRIBE"
---|"GARRISON_LOCATION_TOOLTIP"
---|"GUILD"
---|"GUILD_BANK"
---|"INBOX"
---|"ITEM_LEVEL_ABBR"
---|"LOGOUT"
---|"MACROS"
---|"NO"
---|"NO_ATTACHMENTS"
---|"OKAY"
---|"OPENING"
---|"PLAYER_OFFLINE"
---|"PURCHASE"
---|"RAID_WARNING"
---|"REMOVE"
---|"REPLY_MESSAGE"
---|"RESET"
---|"SEARCH"
---|"SEND_LABEL"
---|"SHIFT_KEY_TEXT"
---|"TOTAL"
---|"TRADESKILL_RANK_HEADER"
---|"YES"



-- ============================================================================
-- Module Loading
-- ============================================================================

GlobalStrings:OnModuleLoad(function()
	MoneyFormatter.SetLargeNumberSeparator(LARGE_NUMBER_SEPERATOR)
	for _, key in ipairs(KEYS) do
		local str = _G[key]
		assert(str)
		private.strings[key] = str
	end
end)



-- ============================================================================
-- Module Functions
-- ============================================================================

---Gets a global string which will be localized.
---@param key GlobalStringKey The global string key
---@return string
function GlobalStrings.Get(key)
	local str = private.strings[key]
	assert(str)
	return str
end
