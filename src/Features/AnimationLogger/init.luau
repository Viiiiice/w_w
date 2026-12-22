local Services = require("Util/Services")
local Clipboard = require("Util/Clipboard")
local LazyDropdown = require("Util/LazyDropdown")
local ConfirmButton = require("Util/ConfirmButton")
local Shorten = require("Util/Shorten")
local Config = require("Config")
local Logger = require("Features/AnimationLogger/Logger")
local Scanner = require("Features/AnimationLogger/Scanner")
local Preview = require("Features/AnimationLogger/Preview")
local Exporter = require("Features/AnimationLogger/Exporter")
local Tracker = require("Features/AnimationLogger/Tracker")
local PreviewWindow = require("Features/AnimationLogger/PreviewWindow")
local Sources = require("Features/AutoReact/Sources")

local LocalPlayer = Services.Players.LocalPlayer

local MAX_LINE = 38

local AnimationLogger = {
	Title = "Animations",
	Icon = "film",
	IgnoreOptions = { "Search", "AnimList", "AnimShow" },
}

local function label(entry)
	return string.format("%s [%s]", entry.name, entry.id)
end

local function buildLogging(Tab, state, notify)
	local Logging = Tab:AddGroupbox({ Name = "Logging", Side = "Right" })

	Logging:AddToggle({
		Text = "Pause logging",
		Flag = "Paused",
		Default = false,
		Callback = function(value)
			Logger.paused = value
			state.summaryDirty = true
		end,
	})

	Logging:AddToggle({
		Text = "Skip looped animations",
		Flag = "SkipLooped",
		Default = Tracker.skipLooped,
		Callback = function(value)
			Tracker.skipLooped = value
		end,
	})

	Logging:AddToggle({
		Text = "Notify on new animation",
		Flag = "NotifyNew",
		Default = false,
		Callback = function(value)
			state.notify = value
		end,
	})

	Logging:AddButton({
		Text = "Scan game",
		Callback = function()
			local found = Scanner.scan()
			notify("Scan finished", string.format("%d new animation(s) found", found))
		end,
	})

	ConfirmButton(Logging, "Clear log", Logger.clear)
end

local function buildExport(Tab, currentList, notify)
	local Export = Tab:AddGroupbox({ Name = "Export", Side = "Right" })

	Export:AddLabel({
		Text = "Uses the search and filter from the list.",
		Wrap = true
	})

	Export:AddButton({
		Text = "Copy all shown",
		Callback = function()
			local shown = currentList()
			local ok = Clipboard.copy(Exporter.toText(shown))
			notify(ok and "Copied" or "Clipboard unavailable", string.format("%d animation(s)", #shown))
		end,
	})

	Export:AddButton({
		Text = "Save to file",
		Callback = function()
			local ok, result = Exporter.save(currentList())
			notify(ok and "Saved" or "Save failed", result)
		end,
	})
end

function AnimationLogger.build(Tab, ctx)
	local Sense, trove, notify = ctx.Sense, ctx.trove, ctx.notify
	PreviewWindow.setLibrary(Sense)

	local state = {
		search = "",
		group = nil,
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
			group = state.group,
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

	local Log = Tab:AddGroupbox({ Name = "Logged animations", Side = "Left" })

	local summary = Log:AddLabel({ Text = "0 logged" })
	local status = Log:AddLabel({ Text = "Listening for animations..." })

	Log:AddTextbox({
		Text = "Search",
		Flag = "Search",
		Placeholder = "name, id or player",
		Callback = function(text)
			state.search = text:lower()
			changed()
		end,
	})

	local groups = { "All" }
	table.move(Sources.GROUPS, 1, #Sources.GROUPS, 2, groups)

	Log:AddDropdown({
		Text = "Show",
		Flag = "AnimShow",
		Options = groups,
		Default = "All",
		Callback = function(value)
			state.group = value ~= "All" and value or nil
			changed()
		end,
	})

	Log:AddToggle({
		Text = "Only my animations",
		Flag = "OnlyMe",
		Default = false,
		Callback = function(value)
			state.onlyMe = value
			changed()
		end,
	})

	local dropdown = Log:AddDropdown({
		Text = "Animation",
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
		local current = selected()

		local function add(e)
			local text = label(e)
			table.insert(values, text)
			labelToId[text] = e.id
		end

		for i, e in ipairs(currentList()) do
			if i > Config.AnimationLogger.MaxDropdownItems then
				break
			end
			add(e)
		end
		if current and not labelToId[label(current)] then
			add(current)
		end
		state.labelToId = labelToId

		return values
	end, function()
		local e = selected()

		return e and label(e)
	end)

	local details = {
		Log:AddLabel({ Text = "Nothing selected." }),
		Log:AddLabel({ Text = "" }),
		Log:AddLabel({ Text = "" }),
		Log:AddLabel({ Text = "" }),
	}

	local lastSummary, lastDetails
	local function updateSummary()
		local shown = #currentList()
		local max = Config.AnimationLogger.MaxDropdownItems
		local counts = string.format("%d logged, %d shown", Logger.count, shown)
		if shown > max then
			counts = string.format("%d logged, %d match, newest %d listed", Logger.count, shown, max)
		end

		local text = Logger.paused and "Logging is paused." or "Listening for animations..."
		if counts .. text ~= lastSummary then
			lastSummary = counts .. text
			summary:Set(counts)
			status:Set(text)
		end
	end

	local function detailLines()
		local e = selected()
		if not e then
			return { "Nothing selected.", "", "", "" }
		end

		local owners = #e.ownerList > 0 and "Played by: " .. table.concat(e.ownerList, ", ")

		return {
			Shorten(e.name, MAX_LINE),
			"ID: " .. e.id,
			owners and Shorten(owners, MAX_LINE) or (e.fromGame and "In the game files, not seen yet" or "Saved, not played yet"),
			"Times played: " .. e.plays
		}
	end

	local function updateDetails()
		local lines = detailLines()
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

	local Actions = Tab:AddGroupbox({ Name = "Selected animation", Side = "Left" })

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
		Text = "Play on me",
		Callback = withSelected(function(e)
			local ok, err = Preview.play(e.id)
			if not ok then
				notify("Couldn't play", err)
			end
		end),
	})

	Actions:AddButton({ Text = "Stop playing", Callback = Preview.stop })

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

	buildLogging(Tab, state, notify)
	buildExport(Tab, currentList, notify)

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
		list.rebuild()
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
	trove:Add(Preview.stop)
	trove:Add(PreviewWindow.destroy)
end

function AnimationLogger.status()
	return {
		string.format("Animations: %d logged%s", Logger.count, Logger.paused and " (paused)" or "")
	}
end

return AnimationLogger
