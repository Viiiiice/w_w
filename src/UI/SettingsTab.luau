local Config = require("Config")
local Version = require("Util/Version")
local Configs = require("Util/Configs")
local LazyDropdown = require("Util/LazyDropdown")
local ConfirmButton = require("Util/ConfirmButton")

local SettingsTab = {}

function SettingsTab.build(Window, ctx, features)
	local Sense, notify = ctx.Sense, ctx.notify
	local Tab = Window:AddTab({
		Name = "Settings",
		Icon = "gear"
	})

	local Menu = Tab:AddGroupbox({
		Name = "Menu",
		Side = "Left"
	})

	Menu:AddKeybind({
		Text = "Menu key",
		Flag = "MenuKey",
		Default = Config.ToggleKey
	}):OnChanged(function(key)
		Window:SetToggleKey(key)
	end)

	Menu:AddColorPicker({
		Text = "Accent color",
		Flag = "Accent",
		Default = Sense.Theme.Accent,
		Callback = function(color)
			Sense:SetAccent(color)
		end,
	})

	Menu:AddToggle({
		Text = "Watermark",
		Flag = "Watermark",
		Default = true,

		Callback = function(enabled)
			Sense:SetWatermark(enabled and {
				Title = Version.Label
			} or false)
		end,
	})

	Menu:AddDivider()
	ConfirmButton(Menu, "Unload", function()
		Sense:Unload()
	end)

	local Box = Tab:AddGroupbox({
		Name = "Configs",
		Side = "Right"
	})

	local nameBox = Box:AddTextbox({
		Text = "Config name",
		Flag = "ConfigName",
		Placeholder = "name"
	})

	local dropdown = Box:AddDropdown({
		Text = "Saved configs",
		Flag = "ConfigList",
		Options = {},
		Callback = function(value)
			if value then
				nameBox:Set(value, true)
			end
		end,
	})
	local list = LazyDropdown.wrap(dropdown, Configs.list)

	local autoloadLabel = Box:AddLabel({
		Text = "Autoload: none"
	})

	local function refreshAutoload()
		autoloadLabel:Set("Autoload: " .. (Configs.getAutoload() or "none"))
	end

	local function current()
		return Sense.Flags.ConfigName
	end

	Box:AddButton({
		Text = "Save",
		Callback = function()
			local ok, result = Configs.save(Sense, current())
			notify(ok and "Config saved" or "Save failed", result)
			list.markDirty()
		end,
	})

	Box:AddButton({
		Text = "Load",

		Callback = function()
			local ok, result = Configs.load(Sense, current())
			notify(ok and "Config loaded" or "Load failed", result)
		end,
	})

	ConfirmButton(Box, "Delete", function()
		local ok, result = Configs.delete(current())
		notify(ok and "Config deleted" or "Delete failed", result)
		list.markDirty()
		refreshAutoload()
	end)

	Box:AddButton({
		Text = "Set as autoload",
		Callback = function()
			local name = current()
			if not name or name == "" then
				notify("Autoload", "Type or pick a config name first.")
				return
			end

			Configs.setAutoload(name)
			refreshAutoload()
		end,
	})

	Box:AddButton({
		Text = "Clear autoload",
		Callback = function()
			Configs.setAutoload(nil)
			refreshAutoload()
		end,
	})

	local ignore = {
		"ConfigName", 
		"ConfigList"
	}

	for _, feature in ipairs(features) do
		for _, flag in ipairs(feature.IgnoreOptions or {}) do
			table.insert(ignore, flag)
		end
	end

	Configs.ignore(ignore)
	refreshAutoload()

	return Tab
end

function SettingsTab.autoload(ctx)
	local name = Configs.getAutoload()
	if not name then
		return
	end

	local ok, result = Configs.load(ctx.Sense, name)
	ctx.notify(ok and "Autoloaded config" or "Autoload failed", result)
end

return SettingsTab
