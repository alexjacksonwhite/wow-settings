-- bulldoze.lua
-- Engine: applies BULLDOZE_CVARS and BULLDOZE_CUSTOM, prints report.

local PREFIX = "|cff88ff88/bulldoze|r "

local function Print(msg)
	if DEFAULT_CHAT_FRAME then
		DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. msg)
	end
end

local function ToStr(v)
	if v == nil then return "nil" end
	if type(v) == "boolean" then return v and "true" or "false" end
	return tostring(v)
end

local function ApplyCVars()
	local results = {}
	local counts = { CHANGED = 0, UNCHANGED = 0, FAILED = 0 }
	local gxChanged = false

	for _, entry in ipairs(BULLDOZE_CVARS) do
		local cvar, value, label, category = entry.cvar, entry.value, entry.label, entry.category
		local r = { label = label, category = category, cvar = cvar, status = nil, before = nil, after = nil }

		local ok, before = pcall(C_CVar.GetCVar, cvar)
		r.before = ok and before or nil

		if ok and before == value then
			r.status = "UNCHANGED"
			r.after = before
		else
			local wok, ret = pcall(C_CVar.SetCVar, cvar, value)
			if wok and ret ~= false then
				local aok, after = pcall(C_CVar.GetCVar, cvar)
				r.after = aok and after or nil
				r.status = "CHANGED"
				if cvar == "gxApi" then gxChanged = true end
			else
				r.status = "FAILED"
				r.reason = not wok and ToStr(ret) or "SetCVar returned false"
			end
		end

		counts[r.status] = counts[r.status] + 1
		results[#results + 1] = r
	end

	if gxChanged then
		pcall(RestartGx)
	end

	return results, counts
end

local function ApplyCustom()
	local results = {}
	for _, entry in ipairs(BULLDOZE_CUSTOM) do
		local r = { label = entry.label, category = entry.category, status = nil }
		local ok, err = pcall(entry.apply)
		if ok then
			r.status = "CHANGED"
		else
			r.status = "FAILED"
			r.reason = ToStr(err)
		end
		results[#results + 1] = r
	end
	return results
end

local function PrintReport(cvarResults, cvarCounts, customResults)
	Print("Summary")
	Print("  Changed   " .. cvarCounts.CHANGED)
	Print("  Unchanged " .. cvarCounts.UNCHANGED)
	Print("  Failed    " .. cvarCounts.FAILED)

	for _, r in ipairs(cvarResults) do
		if r.status == "CHANGED" then
			Print(string.format("  CHANGED  %s: %s -> %s", r.label, ToStr(r.before), ToStr(r.after)))
		end
	end
	for _, r in ipairs(cvarResults) do
		if r.status == "FAILED" then
			Print(string.format("  FAILED   %s: %s", r.label, r.reason or "?"))
		end
	end
	for _, r in ipairs(customResults) do
		if r.status == "CHANGED" then
			Print(string.format("  CHANGED  %s (custom)", r.label))
		elseif r.status == "FAILED" then
			Print(string.format("  FAILED   %s (custom): %s", r.label, r.reason or "?"))
		end
	end
end

-- Feature registry for settings panel
BulldozeFeatures = {}
local function RegisterFeatures()
	for _, entry in ipairs(BULLDOZE_CVARS) do
		table.insert(BulldozeFeatures, {
			module = entry.category,
			label = entry.label,
			description = entry.cvar .. " = " .. entry.value,
		})
	end
	for _, entry in ipairs(BULLDOZE_CUSTOM) do
		table.insert(BulldozeFeatures, {
			module = entry.category,
			label = entry.label,
		})
	end
end

local function RunBulldoze()
	local cvarResults, cvarCounts = ApplyCVars()
	local customResults = ApplyCustom()
	PrintReport(cvarResults, cvarCounts, customResults)
end

SLASH_BULLDOZE1 = "/bulldoze"
SlashCmdList.BULLDOZE = function(msg)
	msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
	if msg == "h" or msg == "help" then
		Print("Usage: /bulldoze — apply all settings")
		Print("       /bulldoze help — show this message")
		return
	end
	RunBulldoze()
end

RegisterFeatures()
