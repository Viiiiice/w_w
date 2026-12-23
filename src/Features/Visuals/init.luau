local Esp = require("Features/Visuals/Esp")
local Draw = require("Features/Visuals/Draw")
local EventMarker = require("Features/Visuals/EventMarker")
local Preview = require("Features/Visuals/Preview")
local LazyDropdown = require("Util/LazyDropdown")

local Visuals = {
	Title = "Visuals",
	Icon = "eye",
}

-- One per ESP group: keeps the pickers that follow a default showing that default.
local syncers = {}

local function refresh()
	for _, sync in syncers do
		sync()
	end

	Esp.refresh()
	Draw.refresh()
	EventMarker.refresh()
	Preview.update()
end

-- Config files store colors as hex, so compare with that much slack.
local function close(a, b)
	return math.abs(a.R - b.R) < 0.004 and math.abs(a.G - b.G) < 0.004 and math.abs(a.B - b.B) < 0.004
end

local function groupBox(Tab, side, title, prefix, colorFlag, opts, extra)
	local pickers = {}

	local function sync()
		for key, picker in pickers do
			local base = Esp.baseColor(opts, key)
			local custom = opts.colors[key]
			if custom and close(custom, base) then
				opts.colors[key] = nil
				custom = nil
			end
			if not custom then
				picker:Set(base, true)
			end
		end
	end

	table.insert(syncers, sync)

	-- Gives an option's toggle its own color swatch.
	local function withColor(toggle, key, flag)
		toggle:AddColorPicker({
			Flag = flag .. "Color",
			Default = Esp.baseColor(opts, key),
			Callback = function(color)
				opts.colors[key] = not close(color, Esp.baseColor(opts, key)) and color or nil
				refresh()
			end,
		})
		pickers[key] = toggle.Addons[#toggle.Addons]
	end

	local Box = Tab:AddGroupbox({
		Name = title,
		Side = side
	})

	Box:AddToggle({
		Text = "Show " .. title,
		Flag = prefix,
		Default = opts.enabled,
		Callback = function(value)
			opts.enabled = value
			refresh()
		end,
	}):AddColorPicker({
		Flag = colorFlag,
		Default = opts.color,
		Callback = function(color)
			opts.color = color
			refresh()
		end,
	})

	Box:AddToggle({
		Text = "Hide my own faction / race",
		Flag = prefix .. "HideOwn",
		Default = opts.hideOwn,
		Callback = function(value)
			opts.hideOwn = value
			refresh()
		end,
	})

	Box:AddDivider()

	if extra then
		extra(Box)
		Box:AddDivider()
	end

	for _, def in {
		{ "Names", "Names", "names" },
		{ "Distance", "Distance", "distance" },
		{ "Weapon / breathing", "Weapon", "weapon" },
		{ "Health bar", "Health", "health" },
		{ "Posture bar", "Posture", "posture" },
		{ "Limb health", "Limbs", "limbs" },
		{ "Outline", "Chams", "chams" },
	} do
		withColor(Box:AddToggle({
			Text = def[1],
			Flag = prefix .. def[2],
			Default = opts[def[3]],
			Callback = function(value)
				opts[def[3]] = value
				refresh()
			end,
		}), def[3], prefix .. def[2])
	end

	if not Draw.available then
		Box:AddLabel({
			Text = "Boxes and tracers need Volt's DrawingImmediate.",
			Wrap = true
		})

		return Box
	end

	Box:AddDivider()

	withColor(Box:AddToggle({
		Text = "Boxes",
		Flag = prefix .. "Boxes",
		Default = opts.boxes,
		Callback = function(value)
			opts.boxes = value
			refresh()
		end,
	}), "boxes", prefix .. "Boxes")

	Box:AddDropdown({
		Text = "Box style",
		Flag = prefix .. "BoxStyle",
		Options = { "Full", "Corners" },
		Default = opts.boxStyle,
		Callback = function(value)
			opts.boxStyle = value or "Full"
			refresh()
		end,
	})

	withColor(Box:AddToggle({
		Text = "Box fill",
		Flag = prefix .. "BoxFill",
		Default = opts.boxFill,
		Callback = function(value)
			opts.boxFill = value
			refresh()
		end,
	}), "boxFill", prefix .. "BoxFill")

	withColor(Box:AddToggle({
		Text = "Health bar on box",
		Flag = prefix .. "BoxHealth",
		Default = opts.boxHealth,
		Callback = function(value)
			opts.boxHealth = value
			refresh()
		end,
	}), "boxHealth", prefix .. "BoxHealth")

	withColor(Box:AddToggle({
		Text = "Tracers",
		Flag = prefix .. "Tracers",
		Default = opts.tracers,
		Callback = function(value)
			opts.tracers = value
			refresh()
		end,
	}), "tracers", prefix .. "Tracers")

	return Box
end

function Visuals.build(Tab, ctx)
	local settings = Esp.settings
	local colors = settings.colors

	local Main = Tab:AddGroupbox({
		Name = "ESP",
		Side = "Left"
	})

	Main:AddToggle({
		Text = "Enabled",
		Flag = "VisualsEsp",
		Default = false,
		Callback = function(value)
			Esp.setEnabled(value)
			Draw.refresh()
			EventMarker.refresh()
			Preview.update()
		end,
	}):AddKeybind({
		Text = "ESP",
		Flag = "VisualsEspKey",
		Mode = "Toggle"
	})

	Main:AddSlider({
		Text = "Draw range",
		Flag = "VisualsRange",
		Suffix = " studs",
		Default = settings.range,
		Min = 50,
		Max = 2000,
		Step = 50,
		Callback = function(value)
			settings.range = value
			refresh()
		end,
	})

	Main:AddSlider({
		Text = "Text size",
		Flag = "VisualsTextSize",
		Default = settings.textSize,
		Min = 10,
		Max = 20,
		Step = 1,
		Callback = function(value)
			settings.textSize = value
			refresh()
		end,
	})

	Main:AddToggle({
		Text = "World events",
		Description = "Points to the world event in your server from any distance, on the edge of the screen when it's behind you. Inside Kyogai's house it marks the doors you've tried.",
		Flag = "VisualsEvents",
		Default = settings.events.enabled,
		Callback = function(value)
			settings.events.enabled = value
			refresh()
		end,
	}):AddColorPicker({
		Flag = "VisualsEventsColor",
		Default = settings.events.color,
		Callback = function(color)
			settings.events.color = color
			refresh()
		end,
	})

	Main:AddToggle({
		Text = "Demons in their own color",
		Flag = "VisualsDemonColor",
		Default = settings.demonColor,
		Callback = function(value)
			settings.demonColor = value
			refresh()
		end,
	}):AddColorPicker({
		Flag = "VisualsDemonColorPick",
		Default = colors.demon,
		Callback = function(color)
			colors.demon = color
			refresh()
		end,
	})

	Main:AddLabel({
		Text = "Health color"
	}):AddColorPicker({
		Flag = "VisualsHealthColor",
		Default = colors.health,
		Callback = function(color)
			colors.health = color
			refresh()
		end,
	})

	Main:AddLabel({
		Text = "Posture color"
	}):AddColorPicker({
		Flag = "VisualsPostureColor",
		Default = colors.posture,
		Callback = function(color)
			colors.posture = color
			refresh()
		end,
	})

	Main:AddLabel({
		Text = "Low health color"
	}):AddColorPicker({
		Flag = "VisualsLowHealthColor",
		Default = colors.low,
		Callback = function(color)
			colors.low = color
			refresh()
		end,
	})

	if Draw.available then
		Main:AddDropdown({
			Text = "Tracers from",
			Flag = "VisualsTracerFrom",
			Options = { "Bottom", "Center", "Mouse" },
			Default = settings.tracerFrom,
			Callback = function(value)
				settings.tracerFrom = value or "Bottom"
				refresh()
			end,
		})
	end

	Main:AddDivider()

	Main:AddSlider({
		Text = "Max outlines",
		Flag = "VisualsMaxOutlines",
		Default = settings.maxChams,
		Min = 1,
		Max = 25,
		Step = 1,
		Callback = function(value)
			settings.maxChams = value
			refresh()
		end,
	})

	Main:AddSlider({
		Text = "Outline fill",
		Flag = "VisualsFill",
		Suffix = "%",
		Default = math.floor(settings.fill * 100 + 0.5),
		Min = 0,
		Max = 100,
		Step = 5,
		Callback = function(value)
			settings.fill = value / 100
			refresh()
		end,
	})

	Main:AddLabel({
		Text = "Roblox draws at most 31 outlines.",
		Wrap = true
	})

	local Look = Tab:AddGroupbox({
		Name = "Preview",
		Side = "Right"
	})
	Preview.build(Look, ctx.trove)

	groupBox(Tab, "Left", "Players", "VisualsPlayers", "VisualsPlayerColor", settings.players)
	groupBox(Tab, "Right", "NPCs", "VisualsNpcs", "VisualsNpcColor", settings.npcs, function(Box)
		local names
		local queued = false

		local function rebuildSoon()
			if queued or not names then
				return
			end

			queued = true
			task.defer(function()
				queued = false
				names.rebuild()
			end)
		end

		Box:AddDropdown({
			Text = "Which NPCs",
			Flag = "VisualsNpcFilter",
			Options = { "All", "Only picked", "Hide picked" },
			Default = settings.npcFilter,
			Callback = function(value)
				settings.npcFilter = value or "All"
				refresh()
			end,
		})

		local picker = Box:AddDropdown({
			Text = "Picked NPCs",
			Flag = "VisualsNpcPicked",
			Options = {},
			Multi = true,
			Default = {},
			Callback = function(value)
				settings.npcPicked = value or {}
				rebuildSoon()
				refresh()
			end,
		})

		names = LazyDropdown.wrap(picker, Esp.npcList)
		ctx.trove:Connect(Esp.NpcNamesChanged, rebuildSoon)
	end)

	Esp.start(ctx.trove)
	Draw.start(ctx.trove, ctx.Window)
	EventMarker.start(ctx.trove)
end

function Visuals.status()
	return {
		Esp.settings.enabled and string.format("ESP: on, %d tracked", Esp.count) or "ESP: off"
	}
end

return Visuals
