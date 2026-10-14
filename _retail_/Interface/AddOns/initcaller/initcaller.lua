-- initcaller.lua
-- Requires mappings.lua to define INITCALLER_MAPPINGS = { interface=120000, options={...} }

local PREFIX = "|cff88ff88/init|r "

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

local function ResolveCallable(node)
	if not node or not node.path then return nil end
	local cur = _G
	for _, k in ipairs(node.path) do
		cur = cur and cur[k]
	end
	if type(cur) == "function" then return cur end
	return nil
end

local function SafeCall(fn, args)
	return pcall(function()
		fn(unpack(args or {}))
	end)
end

local function SnapshotOne(opt)
	if not opt.read then return nil, "no_read" end
	local fn = ResolveCallable(opt.read)
	if not fn then return nil, "read_unavailable" end
	local ok, res = pcall(function()
		return fn(unpack(opt.read.args or {}))
	end)
	if not ok then return nil, "read_failed" end
	return res, nil
end

local function DesiredArgs(opt)
	if not opt.write then return nil end
	return (opt.is_enabled and opt.write.on_args) or opt.write.off_args
end

local function ApplyPost(opt)
	local post = opt.post_write
	if not post then return true end
	local fn = ResolveCallable(post)
	if not fn then return false end
	local ok = SafeCall(fn, post.args or {})
	return ok
end

local function ApplyOne(opt)
	local r = {
		menu = opt.menu,
		label = opt.label,
		status = nil,
		reason = nil,
		before = nil,
		after = nil,
	}

	if not opt.write or not opt.write.path then
		r.status = "UNMAPPED"
		r.reason = "no_write_mapping"
		return r
	end

	local before, bcode = SnapshotOne(opt)
	r.before = before

	local wfn = ResolveCallable(opt.write)
	if not wfn then
		r.status = "UNAVAILABLE"
		r.reason = "write_unavailable"
		return r
	end

	local args = DesiredArgs(opt)
	if not args then
		r.status = "UNMAPPED"
		r.reason = "no_write_args"
		return r
	end

	-- Skip write + post_write if already at desired value (when we can read)
	-- Assumes the common shape { key, value, ... } where desired value is args[2].
	if bcode == nil and args[2] ~= nil and ToStr(before) == ToStr(args[2]) then
		r.status = "UNCHANGED"
		r.after = before
		return r
	end

	local ok, err = SafeCall(wfn, args)
	if not ok then
		r.status = "FAILED"
		r.reason = ToStr(err)
		return r
	end

	ApplyPost(opt)

	local after, acode = SnapshotOne(opt)
	r.after = after

	if bcode == "read_unavailable" or bcode == "read_failed" then
		r.status = "APPLIED"
		r.reason = bcode
		return r
	end

	if ToStr(r.before) ~= ToStr(r.after) then
		r.status = "CHANGED"
	else
		r.status = "UNCHANGED"
	end
	return r
end


local function PadRight(s, n)
	s = ToStr(s)
	if #s >= n then return s end
	return s .. string.rep(" ", n - #s)
end

local function PrintSummary(counts)
    pad = 0
	Print("Summary")
	Print("  " .. PadRight("Changed ", pad) .. counts.CHANGED)
	Print("  " .. PadRight("Unchanged ", pad) .. counts.UNCHANGED)
	Print("  " .. PadRight("Skipped ", pad) .. (counts.UNAVAILABLE + counts.UNMAPPED))
	Print("  " .. PadRight("Failed ", pad) .. counts.FAILED)
	Print("  " .. PadRight("Applied (no read) ", pad) .. counts.APPLIED)
end

local function GetMappings()
	if type(INITCALLER_MAPPINGS) ~= "table" then
		return nil, "INITCALLER_MAPPINGS missing (did mappings.lua load first?)"
	end
	if type(INITCALLER_MAPPINGS.options) ~= "table" then
		return nil, "INITCALLER_MAPPINGS.options missing/invalid"
	end
	return INITCALLER_MAPPINGS, nil
end


local function Quote(v)
	if v == nil then return "nil" end
	if type(v) == "string" then return '"' .. v .. '"' end
	if type(v) == "boolean" then return v and "true" or "false" end
	return tostring(v)
end

local function PrintSnapshot(title, options, values, codes)
	Print(title)
	for i, opt in ipairs(options) do
		local k = (opt.menu or "?") .. "->" .. (opt.label or "?")
		local v = values[i]
		local c = codes[i]
		if c then
			Print(string.format("  %s  %s | (%s)", k, Quote(v), c))
		else
			Print(string.format("  %s  %s", k, Quote(v)))
		end
	end
end


-- Replace your RunInit() with this version (keeps existing summary + lines, adds before/after snapshot)

local function RunInit()
	local m, err = GetMappings()
	if not m then
		Print("SKIPPED  mappings: " .. ToStr(err))
		return
	end

	local options = m.options

	-- Snapshot BEFORE
	local beforeVals, beforeCodes = {}, {}
	for i, opt in ipairs(options) do
		local v, code = SnapshotOne(opt)
		beforeVals[i], beforeCodes[i] = v, code
	end
	PrintSnapshot("Snapshot (before)", options, beforeVals, beforeCodes)

	-- Apply
	local results = {}
	local counts = { CHANGED=0, UNCHANGED=0, UNAVAILABLE=0, UNMAPPED=0, FAILED=0, APPLIED=0 }
	for _, opt in ipairs(options) do
		local r = ApplyOne(opt)
		results[#results + 1] = r
		counts[r.status] = (counts[r.status] or 0) + 1
	end

	-- Snapshot AFTER
	local afterVals, afterCodes = {}, {}
	for i, opt in ipairs(options) do
		local v, code = SnapshotOne(opt)
		afterVals[i], afterCodes[i] = v, code
	end
	PrintSnapshot("Snapshot (after)", options, afterVals, afterCodes)

	-- Existing reporting
	PrintSummary(counts)

	for _, r in ipairs(results) do
		if r.status == "CHANGED" then
			Print(string.format("CHANGED  %s->%s  %s -> %s", r.menu or "?", r.label or "?", ToStr(r.before), ToStr(r.after)))
		end
	end
	for _, r in ipairs(results) do
		if r.status == "UNAVAILABLE" or r.status == "UNMAPPED" then
			Print(string.format("SKIPPED  %s->%s  %s", r.menu or "?", r.label or "?", r.reason or "?"))
		end
	end
	for _, r in ipairs(results) do
		if r.status == "FAILED" then
			Print(string.format("FAILED   %s->%s  %s", r.menu or "?", r.label or "?", r.reason or "?"))
		end
	end
	for _, r in ipairs(results) do
		if r.status == "APPLIED" then
			Print(string.format("APPLIED  %s->%s  (no readable snapshot: %s)", r.menu or "?", r.label or "?", r.reason or "?"))
		end
	end
end


SLASH_INITCALLER1 = "/init"
SlashCmdList.INITCALLER = function(msg)
	msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local m = msg:lower()
	if m == "h" or m == "help" then
		Print("Runs your mappings.lua options and prints a summary plus CHANGED/SKIPPED/FAILED lines.")
		return
	end
	RunInit()
end
