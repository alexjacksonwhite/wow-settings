-- ------------------------------------------------------------------------------ --
--                                TradeSkillMaster                                --
--                          https://tradeskillmaster.com                          --
--    All Rights Reserved - Detailed license information included with addon.     --
-- ------------------------------------------------------------------------------ --

local App = select(2, ...).App
local L = App.Locale.GetTable()
local CustomSources = App:Init("MainUI.Settings.CustomSources")
local Reactive = App:From("LibTSMReactive"):Include("Reactive")
local UIManager = App:From("LibTSMReactive"):IncludeClassType("UIManager")
local Database = App:From("LibTSMDatabase"):Include("Database")
local CustomString = App:From("LibTSMTypes"):Include("CustomString")
local Theme = App:From("LibTSMService"):Include("UI.Theme")
local UIElements = App:From("LibTSMUI"):Include("UIElements")
local UIUtils = App:From("LibTSMUI"):Include("Util.UIUtils")
local CustomPrice = App:From("LibTSMApp"):Include("Price.CustomPrice")
local AddonSettings = App:From("LibTSMApp"):Include("Service.AddonSettings")
local private = {
	settings = nil,
	manager = nil,
	db = nil,
}
local FORMAT_TEXT = {
	gold = L["Gold"],
	number = L["Number"],
	pct = L["Percent"],
}
local STATE_SCHEMA = Reactive.CreateStateSchema("CustomSourcesSettingsUIState")
	:AddDeferredUIElementField("frame", "BaseFrame")
	:AddStringField("searchFilter", "")
	:AddNumberField("numSources", 0)
	:Commit()



-- ============================================================================
-- Module Loading
-- ============================================================================

CustomSources:OnModuleLoad(function()
	private.db = Database.NewSchema("CUSTOM_SOURCES_SETTINGS")
		:AddUniqueStringField("name")
		:AddStringField("formatText")
		:AddStringField("value")
		:Commit()
end)

AddonSettings.RegisterOnLoad(CustomSources, function(db)
	private.settings = db:NewView("CustomSourcesSettings")
		:AddKey("global", "userData", "customPriceSources")
		:AddKey("global", "userData", "customPriceSourceFormat")
		:AddKey("global", "tooltipOptions", "customPriceTooltips")
		:AddKey("global", "mainUIContext", "customSourcesScrollingTable")
		:Commit()

	-- Create the state / manager
	local state = STATE_SCHEMA:CreateState()
	private.manager = UIManager.Create("CUSTOM_SOURCES_SETTINGS_UI", state, private.ActionHandler)
		:AddFrameBuilder(private.GetCustomSourcesSettingsFrame)
end)

---@event CustomSourcesSettingsAction
---| "ACTION_EDIT" -> name: string
---| "ACTION_HANDLE_EDIT" -> oldName: string, newName: string, formatKey?: string, value: string
---| "ACTION_DELETE" -> name: string
---| "ACTION_ADD"



-- ============================================================================
-- Module Functions
-- ============================================================================

---Gets the custom sources settings frame.
---@return BaseFrame
function CustomSources.GetFrame()
	return private.manager:BuildFrame()
end



-- ============================================================================
-- Custom Sources Settings UI
-- ============================================================================

---@param state CustomSourcesSettingsUIState
function private.GetCustomSourcesSettingsFrame(state)
	UIUtils.AnalyticsRecordPathChange("main", "settings", "custom_sources")
	state.numSources = private.UpdateDB()
	return UIElements.New("BaseFrame", "content")
		:SetLayout("VERTICAL")
		:SetPadding(0, 0, 4, 0)
		:BindElement(state, "frame")
		:SetManager(private.manager)
		:AddChild(UIElements.New("Text", "title")
			:SetHeight(34)
			:SetFont("body/medium/h5")
			:SetText(L["Custom Sources"])
		)
		:AddChild(UIElements.New("Text", "description")
			:SetHeight(20)
			:SetMargin(0, 0, 2, 0)
			:SetFont("body/regular/small")
			:SetTextColor("on/surface/low")
			:SetText(L["Reusable price formulas you can use anywhere TSM accepts a price source."])
		)
		:AddChild(UIElements.New("BaseFrame", "controls")
			:SetLayout("HORIZONTAL")
			:SetHeight(24)
			:SetMargin(0, 0, 8, 12)
			:SetSpacing(8)
			:AddChild(UIElements.New("Input", "search")
				:SetLeadIconTexture("iconPack.18x18/Search")
				:SetClearButtonEnabled(true)
				:SetHintText(L["Search by name or string"])
				:MirrorValueState(state, "searchFilter")
			)
			:AddChild(UIElements.New("SmallPrimaryActionButton", "addBtn")
				:SetWidth("AUTO")
				:SetPadding(16, 16, 0, 0)
				:SetText(L["Add custom source"])
				:SetAction("OnClick", "ACTION_ADD")
			)
		)
		:AddChild(UIElements.New("ListContainer", "table")
			:AddChild(UIElements.New("CustomSourcesScrollTable", "scrollTable")
				:SetSettings(private.settings, "customSourcesScrollingTable")
				:SetQuery(private.db:NewOwnedQuery())
				:SetFilter(state:Publisher("searchFilter"))
				:SetAction("OnEdit", "ACTION_EDIT")
				:SetAction("OnDelete", "ACTION_DELETE")
			)
		)
		:AddChild(UIElements.New("BaseFrame", "footer")
			:SetLayout("HORIZONTAL")
			:SetHeight(30)
			:SetMargin(0, 0, 8, 0)
			:SetRoundedBackgroundColor("container/low")
			:SetBorderColor("outline/variant")
			:AddChild(UIElements.New("Spacer", "leftSpacer"))
			:AddChild(UIElements.New("Text", "count")
				:SetWidth("AUTO")
				:SetFont("body/medium/small")
				:SetText(state:PublisherForFunctionWithKeys(private.GetCountText, "numSources"))
			)
			:AddChild(UIElements.New("Spacer", "rightSpacer"))
		)
end



-- ============================================================================
-- Action Handler
-- ============================================================================

---@param manager UIManager<CustomSourcesSettingsUIState>
---@param state CustomSourcesSettingsUIState
---@param action CustomSourcesSettingsAction
---@param ... params<CustomSourcesSettingsAction>
function private.ActionHandler(manager, state, action, ...)
	if action == "ACTION_EDIT" then
		local name = ...
		local value = private.settings.customPriceSources[name]
		local formatKey = private.settings.customPriceSourceFormat[name]
		state.frame:GetBaseElement():ShowDialogFrame(UIElements.New("CustomSourceEditDialog", "dialog")
			:Configure(name, CustomPrice.ValidateCustomSourceName, formatKey, value, CustomPrice.Validate)
			:SetManager(manager)
			:SetAction("OnDoneEditing", "ACTION_HANDLE_EDIT")
		)
	elseif action == "ACTION_HANDLE_EDIT" then
		local oldName, newName, formatKey, value = ...
		private.settings.customPriceSourceFormat[oldName] = formatKey
		CustomString.UpdateCustomSource(oldName, value)
		if oldName ~= newName then
			CustomString.RenameCustomSource(oldName, newName)
			private.settings.customPriceSourceFormat[newName] = private.settings.customPriceSourceFormat[oldName]
			private.settings.customPriceSourceFormat[oldName] = nil
			private.settings.customPriceTooltips[newName] = private.settings.customPriceTooltips[oldName]
			private.settings.customPriceTooltips[oldName] = nil
		end
		state.numSources = private.UpdateDB()
	elseif action == "ACTION_DELETE" then
		local name = ...
		CustomString.RemoveCustomSource(name)
		private.settings.customPriceSourceFormat[name] = nil
		private.settings.customPriceTooltips[name] = nil
		state.numSources = private.UpdateDB()
	elseif action == "ACTION_ADD" then
		local newName = private.GetNewCustomSourceName()
		CustomString.AddCustomSource(newName, "")
		private.settings.customPriceSourceFormat[newName] = "gold"
		state.numSources = private.UpdateDB()
		return manager:ProcessAction("ACTION_EDIT", newName)
	else
		error("Unknown action: "..tostring(action))
	end
end




-- ============================================================================
-- Private Helper Functions
-- ============================================================================

---@return number
function private.UpdateDB()
	local numSources = 0
	private.db:TruncateAndBulkInsertStart()
	for name, value in pairs(private.settings.customPriceSources) do
		private.db:BulkInsertNewRow(name, FORMAT_TEXT[private.settings.customPriceSourceFormat[name]] or "", value)
		numSources = numSources + 1
	end
	private.db:BulkInsertEnd()
	return numSources
end

function private.GetCountText(numSources)
	return format(L["%s custom sources"], Theme.GetColor("accent/main"):ColorText(numSources))
end

function private.GetNewCustomSourceName()
	local suffix = ""
	while true do
		for i = strbyte("a"), strbyte("z") do
			local newName = "customprice"..suffix..strchar(i)
			if not private.settings.customPriceSources[newName] then
				return newName
			end
		end
		suffix = suffix..strchar(random(strbyte("a"), strbyte("z")))
	end
end
