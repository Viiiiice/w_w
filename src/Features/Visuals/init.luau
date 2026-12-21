local Esp = require("Features/Visuals/Esp")

local Visuals = {
	Title = "Visuals",
	Icon = "user",
}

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
		end,
	}):AddKeybind({
		Flag = "VisualsEspKey",
		Mode = "Toggle"
	})

	Main:AddToggle({
		Text = "Players",
		Flag = "VisualsPlayers",
		Default = settings.players,
		Callback = function(value)
			settings.players = value
			Esp.refresh()
		end,
	}):AddColorPicker({
		Flag = "VisualsPlayerColor",
		Default = colors.player,
		Callback = function(color)
			colors.player = color
			Esp.refresh()
		end,
	})

	Main:AddToggle({
		Text = "NPCs",
		Flag = "VisualsNpcs",
		Default = settings.npcs,
		Callback = function(value)
			settings.npcs = value
			Esp.refresh()
		end,
	}):AddColorPicker({
		Flag = "VisualsNpcColor",
		Default = colors.npc,
		Callback = function(color)
			colors.npc = color
			Esp.refresh()
		end,
	})

	Main:AddToggle({
		Text = "Demons in their own color",
		Flag = "VisualsDemonColor",
		Default = settings.demonColor,
		Callback = function(value)
			settings.demonColor = value
			Esp.refresh()
		end,
	}):AddColorPicker({
		Flag = "VisualsDemonColorPick",
		Default = colors.demon,
		Callback = function(color)
			colors.demon = color
			Esp.refresh()
		end,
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
			Esp.refresh()
		end,
	})

	local Info = Tab:AddGroupbox({
		Name = "Info",
		Side = "Right"
	})

	for _, def in {
		{ "Names", "VisualsNames", "names" },
		{ "Distance", "VisualsDistance", "distance" },
		{ "Weapon / breathing", "VisualsWeapon", "weapon" },
	} do
		Info:AddToggle({
			Text = def[1],
			Flag = def[2],
			Default = settings[def[3]],
			Callback = function(value)
				settings[def[3]] = value
				Esp.refresh()
			end,
		})
	end

	Info:AddToggle({
		Text = "Health bar",
		Flag = "VisualsHealth",
		Default = settings.health,
		Callback = function(value)
			settings.health = value
			Esp.refresh()
		end,
	}):AddColorPicker({
		Flag = "VisualsHealthColor",
		Default = colors.health,
		Callback = function(color)
			colors.health = color
			Esp.refresh()
		end,
	})

	Info:AddToggle({
		Text = "Posture bar",
		Flag = "VisualsPosture",
		Default = settings.posture,
		Callback = function(value)
			settings.posture = value
			Esp.refresh()
		end,
	}):AddColorPicker({
		Flag = "VisualsPostureColor",
		Default = colors.posture,
		Callback = function(color)
			colors.posture = color
			Esp.refresh()
		end,
	})

	Info:AddSlider({
		Text = "Text size",
		Flag = "VisualsTextSize",
		Default = settings.textSize,
		Min = 10,
		Max = 20,
		Step = 1,
		Callback = function(value)
			settings.textSize = value
			Esp.refresh()
		end,
	})

	local Outline = Tab:AddGroupbox({
		Name = "Outline",
		Side = "Right"
	})

	Outline:AddToggle({
		Text = "Outline characters",
		Flag = "VisualsChams",
		Default = settings.chams,
		Callback = function(value)
			settings.chams = value
			Esp.refresh()
		end,
	})

	Outline:AddSlider({
		Text = "Max outlines",
		Flag = "VisualsMaxOutlines",
		Default = settings.maxChams,
		Min = 1,
		Max = 25,
		Step = 1,
		Callback = function(value)
			settings.maxChams = value
			Esp.refresh()
		end,
	})

	Outline:AddSlider({
		Text = "Fill transparency",
		Flag = "VisualsFill",
		Suffix = "%",
		Default = math.floor(settings.fill * 100 + 0.5),
		Min = 0,
		Max = 100,
		Step = 5,
		Callback = function(value)
			settings.fill = value / 100
			Esp.refresh()
		end,
	})

	Outline:AddLabel({
		Text = "Roblox draws at most 31 outlines."
	})

	Esp.start(ctx.trove)
end

return Visuals
