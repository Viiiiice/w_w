local Services = require("Util/Services")
local Clipboard = require("Util/Clipboard")
local LazyDropdown = require("Util/LazyDropdown")
local ConfirmButton = require("Util/ConfirmButton")
local Config = require("Config")
local Logger = require("Features/AnimationLogger/Logger")
local Scanner = require("Features/AnimationLogger/Scanner")
local Preview = require("Features/AnimationLogger/Preview")
local Exporter = require("Features/AnimationLogger/Exporter")
local Tracker = require("Features/AnimationLogger/Tracker")
local PreviewWindow = require("Features/AnimationLogger/PreviewWindow")
local Motion = require("Features/AutoReact/Motion")
local Reactions = require("Features/AutoReact/Reactions")

local LocalPlayer = Services.Players.LocalPlayer

local AnimationLogger = {
	Title = "Animations",
	Icon = "eye",
	IgnoreOptions = { "Search", "AnimList" },
}

local function label(entry)
	return string.format("%s [%s]", entry.name, entry.id)
end

function AnimationLogger.build(Tab, ctx)
	local Sense, trove, notify = ctx.Sense, ctx.trove, ctx.notify
	PreviewWindow.setLibrary(Sense)

	local state = {
		search = "",
		onlyMe = false,
		notify = false,
		selectedId = nil,
		labelToId = {},
		summaryDirty = true,
		detailsDirty = true,
	}

	local function currentList()
		return Logger.list({
			text = state.search,
			onlyOwner = state.onlyMe and LocalPlayer.Name or nil,
		})
	end

	local function selected()
		return state.selectedId and Logger.get(state.selectedId)
	end

	local list
	local function changed()
		state.summaryDirty = true
		if list then
			list.markDirty()
		end
	end

	local Filters = Tab:AddGroupbox({ Name = "Filters", Side = "Left" })

	Filters:AddTextbox({
		Text = "Search",
		Flag = "Search",
		Placeholder = "name, id or player",
		Callback = function(text)
			state.search = text:lower()
			changed()
		end,
	})

	Filters:AddToggle({
		Text = "Only my animations",
		Flag = "OnlyMe",
		Default = false,
		Callback = function(value)
			state.onlyMe = value
			changed()
		end,
	})

	Filters:AddToggle({
		Text = "Skip looped animations",
		Flag = "SkipLooped",
		Default = Tracker.skipLooped,
		Callback = function(value)
			Tracker.skipLooped = value
		end,
	})

	Filters:AddToggle({
		Text = "Pause logging",
		Flag = "Paused",
		Default = false,
		Callback = function(value)
			Logger.paused = value
			state.summaryDirty = true
		end,
	})

	Filters:AddToggle({
		Text = "Notify on new animation",
		Flag = "NotifyNew",
		Default = false,
		Callback = function(value)
			state.notify = value
		end,
	})

	local Log = Tab:AddGroupbox({ Name = "Animations", Side = "Right" })

	local summary = Log:AddLabel({ Text = "0 logged" })
	local status = Log:AddLabel({ Text = "Listening for animations..." })

	local dropdown = Log:AddDropdown({
		Text = "Logged animations",
		Flag = "AnimList",
		Options = {},
		Callback = function(value)
			local previous = state.selectedId
			state.selectedId = value and state.labelToId[value] or state.selectedId
			state.detailsDirty = true

			local e = selected()
			if e and e.id ~= previous and PreviewWindow.isOpen() then
				PreviewWindow.show(e)
			end
		end,
	})

	list = LazyDropdown.wrap(dropdown, function()
		local values, labelToId = {}, {}
		for i, e in ipairs(currentList()) do
			if i > Config.AnimationLogger.MaxDropdownItems then
				break
			end
			local l = label(e)
			table.insert(values, l)
			labelToId[l] = e.id
		end
		state.labelToId = labelToId
		return values
	end)

	local details = {
		Log:AddLabel({ Text = "Nothing selected." }),
		Log:AddLabel({ Text = "" }),
		Log:AddLabel({ Text = "" }),
		Log:AddLabel({ Text = "" }),
	}

	local lastSummary, lastDetails
	local function updateSummary()
		local counts = string.format("%d logged, %d shown", Logger.count, #currentList())
		local text = Logger.paused and "Logging is paused." or "Listening for animations..."
		if counts .. text ~= lastSummary then
			lastSummary = counts .. text
			summary:Set(counts)
			status:Set(text)
		end
	end

	local function short(text, max)
		if #text > max then
			return text:sub(1, max - 3) .. "..."
		end
		return text
	end

	local function updateDetails()
		local e = selected()
		local lines = e
				and {
					short(e.name, 34),
					"ID: " .. e.id,
					#e.ownerList > 0 and short("Played by: " .. table.concat(e.ownerList, ", "), 34)
						or "Saved, not played yet",
					"Times played: " .. e.plays,
				}
			or { "Nothing selected.", "", "", "" }
		local text = table.concat(lines, "\n")
		if text ~= lastDetails then
			lastDetails = text
			for i, line in ipairs(lines) do
				details[i]:Set(line)
			end
		end
	end

	local function withSelected(fn)
		return function()
			local e = selected()
			if not e then
				notify("No animation selected", "Pick one from the list first.")
				return
			end
			fn(e)
		end
	end

	local Actions = Tab:AddGroupbox({ Name = "Selected", Side = "Right" })

	Actions:AddButton({
		Text = "Open preview window",
		Callback = function()
			local e = selected()
			if e then
				PreviewWindow.show(e)
			else
				PreviewWindow.open()
			end
		end,
	})

	Actions:AddButton({
		Text = "Copy ID",
		Callback = withSelected(function(e)
			local ok = Clipboard.copy("rbxassetid://" .. e.id)
			notify(ok and "Copied" or "Clipboard unavailable", e.id)
		end),
	})

	Actions:AddButton({
		Text = "Copy number only",
		Callback = withSelected(function(e)
			local ok = Clipboard.copy(e.id)
			notify(ok and "Copied" or "Clipboard unavailable", e.id)
		end),
	})

	Actions:AddButton({
		Text = "Play on me",
		Callback = withSelected(function(e)
			local ok, err = Preview.play(e.id)
			if not ok then
				notify("Couldn't play", err)
			end
		end),
	})

	Actions:AddButton({ Text = "Stop", Callback = Preview.stop })

	local Tools = Tab:AddGroupbox({ Name = "Tools", Side = "Left" })

	Tools:AddButton({
		Text = "Scan game",
		Callback = function()
			local found = Scanner.scan()
			notify("Scan finished", string.format("%d new animation(s) found", found))
		end,
	})

	Tools:AddButton({
		Text = "Copy all shown",
		Callback = function()
			local shown = currentList()
			local ok = Clipboard.copy(Exporter.toText(shown))
			notify(ok and "Copied" or "Clipboard unavailable", string.format("%d animation(s)", #shown))
		end,
	})

	Tools:AddButton({
		Text = "Save to file",
		Callback = function()
			local ok, result = Exporter.save(currentList())
			notify(ok and "Saved" or "Save failed", result)
		end,
	})

	Tools:AddButton({
		Text = "Guess markers from motion",
		Callback = function()
			if Motion.running then
				notify("Still guessing", "Wait for the current run to finish.")
				return
			end
			notify("Guessing markers", "Reading the motion of logged attacks...")
			task.spawn(function()
				local result = Motion.guessLogged()
				if not result then
					return
				end
				notify(
					"Motion guesses",
					string.format(
						"Added %d guesses (%d parry, %d dodge) out of %d attacks. %d skipped.",
						result.added,
						result.Parry,
						result.Dash,
						result.checked,
						result.failed
					)
				)
			end)
		end,
	})

	ConfirmButton(Tools, "Remove motion guesses", function()
		notify("Motion guesses", string.format("Removed %d", Reactions.clearSuggested()))
	end)

	ConfirmButton(Tools, "Clear log", Logger.clear)

	trove:Connect(Logger.Added, function(entry)
		changed()
		local now = os.clock()
		if state.notify and now - (state.lastNotify or 0) > 0.5 then
			state.lastNotify = now
			notify("New animation", label(entry))
		end
	end)
	trove:Connect(Logger.Updated, function(entry, didChange)
		if didChange then
			changed()
		end
		if entry.id == state.selectedId then
			state.detailsDirty = true
		end
	end)
	trove:Connect(Logger.Loaded, function()
		changed()
		state.detailsDirty = true
	end)
	trove:Connect(Logger.Cleared, function()
		state.selectedId = nil
		state.detailsDirty = true
		changed()
	end)

	trove:Spawn(function()
		while true do
			if state.summaryDirty then
				state.summaryDirty = false
				pcall(updateSummary)
			end
			if state.detailsDirty then
				state.detailsDirty = false
				pcall(updateDetails)
			end
			task.wait(Config.AnimationLogger.RefreshInterval)
		end
	end)

	Logger.load()
	Tracker.start(trove)
	trove:Add(PreviewWindow.destroy)
end

return AnimationLogger
