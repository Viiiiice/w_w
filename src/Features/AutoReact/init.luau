local Config = require("Config")
local Logger = require("Features/AnimationLogger/Logger")
local LazyDropdown = require("Util/LazyDropdown")
local ConfirmButton = require("Util/ConfirmButton")
local PreviewWindow = require("Features/AnimationLogger/PreviewWindow")
local Reactions = require("Features/AutoReact/Reactions")
local Engine = require("Features/AutoReact/Engine")
local Hitboxes = require("Features/AutoReact/Hitboxes")
local HitboxView = require("Features/AutoReact/HitboxView")
local GameMoves = require("Features/AutoReact/GameMoves")
local CombatEvents = require("Features/AutoReact/CombatEvents")
local Clipboard = require("Util/Clipboard")

local AutoReact = {
	Title = "Auto react",
	Icon = "bolt",
	IgnoreOptions = { "ReactSaved", "ReactEventLog" },
}

local function labelFor(id)
	local entry = Logger.get(id)
	local name = entry and entry.name or "Unknown"
	return string.format("%s [%s] - %s", name, id, Reactions.describe(id))
end

function AutoReact.build(Tab, ctx)
	local trove, notify = ctx.trove, ctx.notify
	local settings = Engine.settings
	local state = {
		labelToId = {},
		selectedId = nil,
		summaryDirty = true,
		eventsDirty = true,
		notifyLearn = true,
	}

	local Main = Tab:AddGroupbox({ Name = "Auto react", Side = "Left" })

	Main:AddToggle({
		Text = "Enabled",
		Flag = "ReactEnabled",
		Default = false,
		Callback = function(value)
			settings.enabled = value
		end,
	}):AddKeybind({ Flag = "ReactEnabledKey", Mode = "Toggle" })

	Main:AddToggle({
		Text = "React to learned animations",
		Flag = "ReactUseLearned",
		Default = settings.useLearned,
		Callback = function(value)
			settings.useLearned = value
		end,
	})

	Main:AddToggle({
		Text = "Use game move data",
		Flag = "ReactGameMoves",
		Default = settings.useGameMoves,
		Callback = function(value)
			settings.useGameMoves = value
		end,
	})

	Main:AddToggle({
		Text = "Only when they face me",
		Flag = "ReactFacing",
		Default = settings.facingOnly,
		Callback = function(value)
			settings.facingOnly = value
		end,
	})

	Main:AddToggle({
		Text = "Cancel on feint",
		Flag = "ReactFeint",
		Default = settings.cancelOnFeint,
		Callback = function(value)
			settings.cancelOnFeint = value
		end,
	})

	Main:AddSlider({
		Text = "Facing angle",
		Flag = "ReactFacingAngle",
		Suffix = "°",
		Default = settings.facingAngle,
		Min = 20,
		Max = 180,
		Step = 1,
		Callback = function(value)
			settings.facingAngle = value
		end,
	})

	Main:AddSlider({
		Text = "Range",
		Flag = "ReactRange",
		Suffix = " studs",
		Default = settings.range,
		Min = 4,
		Max = 80,
		Step = 1,
		Callback = function(value)
			settings.range = value
		end,
	})

	Main:AddSlider({
		Text = "Press early",
		Flag = "ReactLead",
		Suffix = " ms",
		Default = math.floor(settings.lead * 1000),
		Min = 0,
		Max = 400,
		Step = 1,
		Callback = function(value)
			settings.lead = value / 1000
		end,
	})

	local Ping = Tab:AddGroupbox({ Name = "Ping", Side = "Left" })

	local pingInfo = Ping:AddLabel({ Text = "Ping: ..." })
	local earlyInfo = Ping:AddLabel({ Text = "Pressing early: ..." })

	Ping:AddDropdown({
		Text = "Ping adjustment",
		Flag = "ReactPingMode",
		Options = { "Auto", "Manual", "Off" },
		Default = settings.pingMode,
		Callback = function(value)
			settings.pingMode = value or "Auto"
		end,
	})

	Ping:AddSlider({
		Text = "Auto amount",
		Flag = "ReactPingScale",
		Suffix = "%",
		Default = math.floor(settings.pingScale * 100),
		Min = 0,
		Max = 150,
		Step = 1,
		Callback = function(value)
			settings.pingScale = value / 100
		end,
	})

	Ping:AddSlider({
		Text = "Manual adjustment",
		Flag = "ReactPingManual",
		Suffix = " ms",
		Default = settings.pingManual,
		Min = 0,
		Max = 500,
		Step = 1,
		Callback = function(value)
			settings.pingManual = value
		end,
	})

	local Boxes = Tab:AddGroupbox({ Name = "Hitboxes", Side = "Left" })

	local hitboxInfo = Boxes:AddLabel({ Text = "0 moves with a hitbox" })
	local gameInfo = Boxes:AddLabel({ Text = "Game moves: loading" })
	local hookMode = "Auto"

	Boxes:AddToggle({
		Text = "Use hitboxes for range",
		Flag = "ReactUseHitboxes",
		Default = settings.useHitboxes,
		Callback = function(value)
			settings.useHitboxes = value
		end,
	})

	Boxes:AddSlider({
		Text = "Hitbox padding",
		Flag = "ReactHitboxPadding",
		Suffix = " studs",
		Default = settings.hitboxPadding,
		Min = 0,
		Max = 10,
		Step = 0.1,
		Callback = function(value)
			settings.hitboxPadding = value
		end,
	})

	Boxes:AddSlider({
		Text = "Game hitbox forward",
		Flag = "ReactGameForward",
		Suffix = "%",
		Default = math.floor(GameMoves.forward * 100 + 0.5),
		Min = 0,
		Max = 100,
		Step = 5,
		Callback = function(value)
			GameMoves.setForward(value / 100)
		end,
	})

	Boxes:AddToggle({
		Text = "Record my hitboxes",
		Flag = "ReactRecordHitboxes",
		Default = false,
		Callback = function(value)
			if value and not Hitboxes.install(hookMode) then
				notify("Hitboxes", "Couldn't hook the hitbox function in this game. Make them in the preview window instead.")
			end
			Hitboxes.enabled = value
		end,
	})

	Boxes:AddDropdown({
		Text = "Record hook",
		Flag = "ReactHitboxHook",
		Options = { "Auto", "Namecall" },
		Default = "Auto",
		Callback = function(value)
			hookMode = value or "Auto"
			if Hitboxes.mode() then
				Hitboxes.uninstall()
				Hitboxes.install(hookMode)
			end
		end,
	})

	local View = Tab:AddGroupbox({ Name = "Hitbox view", Side = "Right" })

	View:AddToggle({
		Text = "Show hitboxes",
		Flag = "ReactShowHitboxes",
		Default = false,
		Callback = function(value)
			HitboxView.enabled = value
			if not value then
				HitboxView.clear()
			end
		end,
	})

	View:AddSlider({
		Text = "Draw range",
		Flag = "ReactViewRange",
		Suffix = " studs",
		Default = HitboxView.range,
		Min = 25,
		Max = 500,
		Step = 5,
		Callback = function(value)
			HitboxView.range = value
		end,
	})

	View:AddSlider({
		Text = "Transparency",
		Flag = "ReactViewTransparency",
		Suffix = "%",
		Default = math.floor(HitboxView.transparency * 100 + 0.5),
		Min = 0,
		Max = 90,
		Step = 5,
		Callback = function(value)
			HitboxView.setTransparency(value / 100)
		end,
	})

	View:AddColorPicker({
		Text = "In range color",
		Flag = "ReactViewInside",
		Default = HitboxView.colors.inside,
		Callback = function(color)
			HitboxView.colors.inside = color
		end,
	})

	View:AddColorPicker({
		Text = "Out of range color",
		Flag = "ReactViewOutside",
		Default = HitboxView.colors.outside,
		Callback = function(color)
			HitboxView.colors.outside = color
		end,
	})

	local Events = Tab:AddGroupbox({ Name = "Combat events", Side = "Left" })
	local events = CombatEvents.settings
	local eventStatus = Events:AddLabel({ Text = "Off" })
	local eventRows = {}
	for i = 1, 6 do
		eventRows[i] = Events:AddLabel({ Text = "" })
	end

	Events:AddToggle({
		Text = "Log combat events",
		Flag = "ReactEventLog",
		Default = false,
		Callback = function(value)
			events.logging = value
			if value and not CombatEvents.ensure() then
				notify("Combat events", "Couldn't find " .. Config.AutoReact.EffectRemote .. " in this game.")
			end
			state.eventsDirty = true
		end,
	})

	Events:AddToggle({
		Text = "Only combat events",
		Flag = "ReactEventCombatOnly",
		Default = events.combatOnly,
		Callback = function(value)
			events.combatOnly = value
		end,
	})

	Events:AddToggle({
		Text = "Include animations",
		Flag = "ReactEventAnims",
		Default = events.animations,
		Callback = function(value)
			events.animations = value
		end,
	})

	Events:AddSlider({
		Text = "Log range",
		Flag = "ReactEventRange",
		Suffix = " studs",
		Default = events.range,
		Min = 10,
		Max = 500,
		Step = 5,
		Callback = function(value)
			events.range = value
		end,
	})

	local function eventHeader()
		return string.format(
			"w_w combat events | game %d | ping %d ms | %s",
			game.GameId ~= 0 and game.GameId or game.PlaceId,
			math.floor(Engine.ping() * 1000 + 0.5),
			os.date("%Y-%m-%d %H:%M:%S")
		)
	end

	Events:AddButton({
		Text = "Copy log",
		Callback = function()
			if #CombatEvents.lines == 0 then
				notify("Combat events", "Nothing logged yet.")
			elseif Clipboard.copy(CombatEvents.text(eventHeader())) then
				notify("Combat events", string.format("Copied %d lines.", #CombatEvents.lines))
			else
				notify("Combat events", "This executor can't copy to the clipboard. Use Save to file.")
			end
		end,
	})

	Events:AddButton({
		Text = "Save to file",
		Callback = function()
			local file = CombatEvents.save(eventHeader())
			notify("Combat events", file and ("Saved to " .. file) or "Couldn't save the log.")
		end,
	})

	ConfirmButton(Events, "Clear log", CombatEvents.clear)

	local Keys = Tab:AddGroupbox({ Name = "Keys", Side = "Right" })

	for _, action in ipairs(Reactions.ACTIONS) do
		Keys:AddTextbox({
			Text = action .. " key",
			Flag = "ReactKey" .. action,
			Default = settings.keys[action],
			Placeholder = "F",
			Callback = function(value)
				local ok = pcall(function()
					return Enum.KeyCode[value]
				end)
				if ok and value ~= "" then
					settings.keys[action] = value
				end
			end,
		})
	end

	Keys:AddDropdown({
		Text = "Input method",
		Flag = "ReactInputMethod",
		Options = { "Auto", "VirtualInputManager" },
		Default = "Auto",
		Callback = function(value)
			settings.inputMethod = value or "Auto"
		end,
	})

	for _, action in ipairs(Reactions.ACTIONS) do
		Keys:AddButton({
			Text = "Test " .. action,
			Callback = function()
				Engine.send(action)
			end,
		})
	end

	local Learn = Tab:AddGroupbox({ Name = "Learn from damage", Side = "Right" })

	Learn:AddToggle({
		Text = "Learn from damage",
		Flag = "ReactLearn",
		Default = false,
		Callback = function(value)
			settings.learn = value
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

	Learn:AddToggle({
		Text = "Notify when something is learned",
		Flag = "ReactNotifyLearn",
		Default = true,
		Callback = function(value)
			state.notifyLearn = value
		end,
	})

	local Saved = Tab:AddGroupbox({ Name = "Saved reactions", Side = "Right" })

	local summary = Saved:AddLabel({ Text = "0 saved for this game" })

	local function savedIds()
		local ids = {}
		for id, r in pairs(Reactions.data) do
			if #r.markers > 0 or r.ignored or (r.hits and #r.hits > 0) then
				table.insert(ids, id)
			end
		end
		table.sort(ids)
		return ids
	end

	local dropdown = Saved:AddDropdown({
		Text = "Reactions",
		Flag = "ReactSaved",
		Options = {},
		Callback = function(value)
			state.selectedId = value and state.labelToId[value] or nil
		end,
	})

	local list = LazyDropdown.wrap(dropdown, function()
		local values, labelToId = {}, {}
		for _, id in ipairs(savedIds()) do
			local l = labelFor(id)
			table.insert(values, l)
			labelToId[l] = id
		end
		state.labelToId = labelToId
		return values
	end)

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
			local entry = Logger.get(id)
			if entry then
				PreviewWindow.show(entry)
			else
				notify("Not logged yet", "That animation hasn't played this session.")
			end
		end),
	})

	Saved:AddButton({
		Text = "Ignore / unignore",
		Callback = withSelected(function(id)
			Reactions.setIgnored(id, not Reactions.isIgnored(id))
		end),
	})

	local function unselect()
		state.selectedId = nil
		dropdown:Set(nil, true)
	end

	ConfirmButton(Saved, "Delete", function()
		local id = state.selectedId
		if id then
			unselect()
			Reactions.clear(id)
		end
	end)

	ConfirmButton(Saved, "Delete all", function()
		unselect()
		Reactions.clearAll()
	end)

	trove:Connect(Reactions.Changed, function()
		state.summaryDirty = true
		list.markDirty()

		local id = state.selectedId
		if not id then
			return
		end
		if table.find(savedIds(), id) then
			list.rebuild()
			dropdown:Set(labelFor(id), true)
		else
			unselect()
		end
	end)
	trove:Connect(Logger.Loaded, function()
		list.markDirty()
	end)
	trove:Connect(Logger.Added, function(entry)
		if Reactions.get(entry.id) then
			list.markDirty()
		end
	end)
	trove:Connect(CombatEvents.Logged, function()
		state.eventsDirty = true
	end)
	trove:Connect(Engine.Fired, function(action)
		CombatEvents.note("pressed " .. action)
	end)

	trove:Connect(Engine.Learned, function(id, r, source)
		if state.notifyLearn and r then
			notify(source == "hitbox" and "Hitbox recorded" or "Learned", labelFor(id))
		end
	end)

	local function refreshEvents()
		state.eventsDirty = false
		local short = CombatEvents.short
		local status
		if not events.logging then
			status = "Off"
		elseif not CombatEvents.connected then
			status = "Effect remote not found"
		else
			status = string.format("Logging, %d lines", #CombatEvents.lines)
		end
		eventStatus:Set(status)
		for i, row in ipairs(eventRows) do
			local line = short[#short - #eventRows + i] or ""
			if #line > 44 then
				line = string.sub(line, 1, 42) .. ".."
			end
			row:Set(line)
		end
	end

	local lastPing
	trove:Spawn(function()
		while true do
			if state.eventsDirty then
				pcall(refreshEvents)
			end
			if state.summaryDirty then
				state.summaryDirty = false
				pcall(function()
					summary:Set(string.format("%d saved for this game", #savedIds()))
					hitboxInfo:Set(string.format("%d move(s) with a hitbox", Reactions.hitboxCount()))
				end)
			end
			pcall(function()
				local offset = Engine.pingOffset()
				local ping = string.format("Ping: %d ms", math.floor(Engine.ping() * 1000 + 0.5))
				local early = string.format(
					"Pressing %d ms early (%d + %d)",
					math.floor((offset + settings.lead) * 1000 + 0.5),
					math.floor(offset * 1000 + 0.5),
					math.floor(settings.lead * 1000 + 0.5)
				)
				local text = ping .. early
				if text ~= lastPing then
					lastPing = text
					pingInfo:Set(ping)
					earlyInfo:Set(early)
				end
			end)
			task.wait(0.5)
		end
	end)

	Engine.start(trove)
	CombatEvents.start(trove)

	if GameMoves.count > 0 then
		gameInfo:Set(string.format("Game moves: %d (%d anims)", GameMoves.count, GameMoves.animations))
	else
		gameInfo:Set("Game moves: none in this game")
	end

	local ids = {}
	for id in pairs(Reactions.data) do
		ids[id] = true
	end
	Logger.seed(ids)
end

return AutoReact
