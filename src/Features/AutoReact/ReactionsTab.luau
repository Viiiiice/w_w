local LazyDropdown = require("Util/LazyDropdown")
local ConfirmButton = require("Util/ConfirmButton")
local Shorten = require("Util/Shorten")
local Logger = require("Features/AnimationLogger/Logger")
local Names = require("Features/AnimationLogger/Names")
local PreviewWindow = require("Features/AnimationLogger/PreviewWindow")
local Engine = require("Features/AutoReact/Engine")
local Motion = require("Features/AutoReact/Motion")
local Reactions = require("Features/AutoReact/Reactions")
local WeaponTiming = require("Features/AutoReact/WeaponTiming")

local MAX_LINE = 38

local ReactionsTab = {
	Title = "Reactions",
	Icon = "clock",
	IgnoreOptions = { "ReactSaved", "ReactSearch", "ReactShow" },
}

local function nameOf(id)
	local entry = Logger.get(id)
	if entry and entry.name ~= "Animation" then
		return entry.name
	end

	return Names.get(id) or "Unknown"
end

local function buildLearn(Tab, state)
	local settings = Engine.settings
	local Learn = Tab:AddGroupbox({ Name = "Learn from damage", Side = "Left" })

	Learn:AddToggle({
		Text = "Learn from damage",
		Flag = "ReactLearn",
		Default = false,
		Callback = function(value)
			settings.learn = value
		end,
	})

	Learn:AddToggle({
		Text = "Fix markers when a hit gets through",
		Description = "Moves the marker to when the hits really land, when one gets through or only hits your block. Even one you set by hand, which you can undo under Saved reactions.",
		Flag = "ReactFixMarkers",
		Default = settings.fixMarkers,
		Callback = function(value)
			settings.fixMarkers = value
		end,
	})

	Learn:AddDropdown({
		Text = "Learned animations use",
		Flag = "ReactLearnAction",
		Options = Reactions.ACTIONS,
		Default = settings.learnAction,
		Callback = function(value)
			settings.learnAction = table.find(Reactions.ACTIONS, value) and value or "Parry"
		end,
	})

	Learn:AddSlider({
		Text = "Max time to hit",
		Flag = "ReactLearnWindow",
		Suffix = "s",
		Default = settings.learnWindow,
		Min = 0.3,
		Max = 4,
		Step = 0.1,
		Callback = function(value)
			settings.learnWindow = value
		end,
	})

	Learn:AddSlider({
		Text = "Matching hits to react",
		Flag = "ReactHitsNeeded",
		Default = Reactions.hitsNeeded,
		Min = 1,
		Max = 5,
		Step = 1,
		Callback = function(value)
			Reactions.hitsNeeded = value
		end,
	})

	Learn:AddToggle({
		Text = "Notify when something is learned",
		Flag = "ReactNotifyLearn",
		Default = true,
		Callback = function(value)
			state.notifyLearn = value
		end,
	})
end

local function buildGuess(Tab, notify)
	local Guess = Tab:AddGroupbox({ Name = "Guess from motion", Side = "Left" })

	local count = Guess:AddLabel({ Text = "0 motion guesses saved" })
	local weapons = Guess:AddLabel({ Text = "Weapons timed from real hits: 0" })
	Guess:AddLabel({
		Text = "Reads the swing of every combat swing and logged attack that has no markers yet.",
		Wrap = true
	})

	Guess:AddButton({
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

	ConfirmButton(Guess, "Remove motion guesses", function()
		notify("Motion guesses", string.format("Removed %d", Reactions.clearSuggested()))
	end)

	return count, weapons
end

function ReactionsTab.build(Tab, ctx)
	local trove, notify = ctx.trove, ctx.notify
	local state = {
		search = "",
		show = "All",
		labels = {},
		labelToId = {},
		selectedId = nil,
		notifyLearn = true,
		dirty = true,
	}

	buildLearn(Tab, state)
	local guessCount, weaponCount = buildGuess(Tab, notify)

	local Saved = Tab:AddGroupbox({ Name = "Saved reactions", Side = "Right" })
	local summary = Saved:AddLabel({ Text = "0 saved for this game" })

	local list
	local function filtered()
		state.dirty = true
		if list then
			list.markDirty()
		end
	end

	Saved:AddTextbox({
		Text = "Search",
		Flag = "ReactSearch",
		Placeholder = "name or id",
		Callback = function(text)
			state.search = text:lower()
			filtered()
		end,
	})

	local kinds = { "All" }
	table.move(Reactions.KINDS, 1, #Reactions.KINDS, 2, kinds)

	Saved:AddDropdown({
		Text = "Show",
		Flag = "ReactShow",
		Options = kinds,
		Default = state.show,
		Callback = function(value)
			state.show = value or "All"
			filtered()
		end,
	})

	local function shown(id, r, name)
		local kind = Reactions.kind(r)
		if not kind then
			return false
		end
		if id == state.selectedId then
			return true
		end
		if state.show ~= "All" and kind ~= state.show then
			return false
		end

		return state.search == "" or (name .. " " .. id):lower():find(state.search, 1, true) ~= nil
	end

	local dropdown = Saved:AddDropdown({
		Text = "Reactions",
		Flag = "ReactSaved",
		Options = {},
		Callback = function(value)
			state.selectedId = value and state.labelToId[value] or nil
			state.dirty = true
		end,
	})

	list = LazyDropdown.wrap(dropdown, function()
		local rows = {}
		for id, r in pairs(Reactions.data) do
			local name = nameOf(id)
			if shown(id, r, name) then
				table.insert(rows, { id = id, name = name })
			end
		end
		table.sort(rows, function(a, b)
			if a.name ~= b.name then
				return a.name < b.name
			end

			return a.id < b.id
		end)

		local values, labels, labelToId = {}, {}, {}
		for _, row in ipairs(rows) do
			local text = row.name .. " - " .. Reactions.describe(row.id)
			if labelToId[text] then
				text ..= " [" .. row.id .. "]"
			end
			table.insert(values, text)
			labels[row.id] = text
			labelToId[text] = row.id
		end
		state.labels, state.labelToId = labels, labelToId

		return values
	end, function()
		return state.selectedId and state.labels[state.selectedId]
	end)

	local details = {
		Saved:AddLabel({ Text = "Nothing selected." }),
		Saved:AddLabel({ Text = "" }),
		Saved:AddLabel({ Text = "" }),
		Saved:AddLabel({ Text = "" }),
	}

	local function detailLines()
		local id = state.selectedId
		local r = id and Reactions.get(id)
		if not r then
			return { "Nothing selected.", "", "", "" }
		end

		return {
			Shorten(nameOf(id), MAX_LINE),
			"ID: " .. id,
			Shorten(Reactions.describe(id), MAX_LINE),
			string.format("Hits recorded: %d", #r.samples)
		}
	end

	local function withSelected(fn)
		return function()
			if not state.selectedId then
				notify("Nothing selected", "Pick a reaction first.")
				return
			end

			fn(state.selectedId)
		end
	end

	Saved:AddButton({
		Text = "Open in preview",
		Callback = withSelected(function(id)
			if not Logger.get(id) then
				Logger.seed({ [id] = Names.get(id) or true })
			end
			PreviewWindow.show(Logger.get(id))
		end),
	})

	Saved:AddButton({
		Text = "Ignore / unignore",
		Callback = withSelected(function(id)
			Reactions.setIgnored(id, not Reactions.isIgnored(id))
		end),
	})

	Saved:AddButton({
		Text = "Undo marker fix",
		Callback = withSelected(function(id)
			if Reactions.undoMoves(id) then
				notify("Marker put back", Reactions.describe(id) .. ". It won't move by itself again.")
			else
				notify("Nothing to undo", "This marker hasn't been moved.")
			end
		end),
	})

	local function unselect()
		state.selectedId = nil
		state.dirty = true
		dropdown:Set(nil, true)
	end

	ConfirmButton(Saved, "Delete", withSelected(function(id)
		unselect()
		Reactions.clear(id)
	end))

	ConfirmButton(Saved, "Delete all", function()
		unselect()
		Reactions.clearAll()
	end)

	trove:Connect(Reactions.Changed, function()
		filtered()

		local id = state.selectedId
		if not id then
			return
		end

		local r = Reactions.get(id)
		if r and Reactions.kind(r) then
			list.rebuild()
		else
			unselect()
		end
	end)
	trove:Connect(Logger.Loaded, filtered)
	trove:Connect(Logger.Added, function(entry)
		if Reactions.get(entry.id) then
			filtered()
		end
	end)
	trove:Connect(Engine.Learned, function(id, r)
		if state.notifyLearn and r then
			notify("Learned " .. nameOf(id), Reactions.describe(id))
		end
	end)

	local function refresh()
		summary:Set(string.format("%d saved for this game", Reactions.savedCount()))
		guessCount:Set(string.format("%d motion guesses saved", Reactions.suggestedCount()))
		weaponCount:Set(string.format("Weapons timed from real hits: %d", WeaponTiming.count))
		for i, line in ipairs(detailLines()) do
			details[i]:Set(line)
		end
	end

	trove:Spawn(function()
		while true do
			if state.dirty then
				state.dirty = false
				pcall(refresh)
			end
			task.wait(0.25)
		end
	end)

	Logger.load()

	local ids = {}
	for id in pairs(Reactions.data) do
		ids[id] = true
	end
	Logger.seed(ids)
end

function ReactionsTab.status()
	return {
		string.format("Reactions: %d saved", Reactions.savedCount()),
		"Learn from damage: " .. (Engine.settings.learn and "on" or "off")
	}
end

return ReactionsTab
