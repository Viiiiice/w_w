local Config = require("Config")
local Version = require("Util/Version")
local Configs = require("Util/Configs")
local LazyDropdown = require("Util/LazyDropdown")
local ConfirmButton = require("Util/ConfirmButton")
local Alerts = require("Features/Alerts")

local SettingsTab = {}

local function buildMenu(Tab, ctx)
	local Sense, Window, notify = ctx.Sense, ctx.Window, ctx.notify
	local Menu = Tab:AddGroupbox({
		Name = "Menu",
		Side = "Left"
	})

	local menuKey = Menu:AddKeybind({
		Text = "Menu key",
		Flag = "MenuKey",
		Default = Config.ToggleKey,
		Modes = false
	})

	menuKey:OnChanged(function(key)
		if key == Enum.KeyCode.Unknown then
			menuKey:Set(Window.ToggleKey, true)
			notify("Menu key", "The menu needs a key to open again, so it stays on " .. Window.ToggleKey.Name .. ".")
			return
		end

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

	local activeOnly = false
	local showList = true

	local function refreshList()
		Sense:SetKeybindList(showList and {
			ActiveOnly = activeOnly
		} or false)
	end

	Menu:AddToggle({
		Text = "Keybind list",
		Flag = "KeybindList",
		Default = showList,

		Callback = function(enabled)
			showList = enabled
			refreshList()
		end,
	})

	Menu:AddToggle({
		Text = "Only list active keybinds",
		Flag = "KeybindListActiveOnly",
		Default = activeOnly,

		Callback = function(enabled)
			activeOnly = enabled
			refreshList()
		end,
	})

	refreshList()

	Menu:AddDivider()
	ConfirmButton(Menu, "Unload", function()
		Sense:Unload()
	end)
end

local function buildConfigs(Tab, ctx)
	local Sense, notify = ctx.Sense, ctx.notify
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

	local function current()
		return nameBox.Value
	end

	local list = LazyDropdown.wrap(dropdown, Configs.list, current)

	nameBox:OnChanged(function()
		list.rebuild()
	end)

	Box:AddButton({
		Text = "Save",
		Callback = function()
			local ok, result = Configs.save(Sense, current())
			if ok then
				nameBox:Set(result, true)
				list.rebuild()
			end
			notify(ok and "Config saved" or "Save failed", result)
		end,
	})

	Box:AddButton({
		Text = "Load",

		Callback = function()
			local ok, result = Configs.load(Sense, current())
			notify(ok and "Config loaded" or "Load failed", result)
		end,
	})

	Box:AddDivider()

	local autoloadLabel = Box:AddLabel({
		Text = "Autoload: none"
	})

	local function refreshAutoload()
		autoloadLabel:Set("Autoload: " .. (Configs.getAutoload() or "none"))
	end

	Box:AddButton({
		Text = "Set as autoload",
		Callback = function()
			local ok, result = Configs.setAutoload(current())
			if not ok then
				notify("Autoload not set", result)
			end
			refreshAutoload()
		end,
	})

	Box:AddButton({
		Text = "Clear autoload",
		Callback = function()
			Configs.clearAutoload()
			refreshAutoload()
		end,
	})

	Box:AddDivider()

	ConfirmButton(Box, "Delete", function()
		local ok, result = Configs.delete(current())
		if ok then
			nameBox:Set("", true)
			list.rebuild()
			refreshAutoload()
		end
		notify(ok and "Config deleted" or "Delete failed", result)
	end)

	refreshAutoload()
end

function SettingsTab.build(ctx, features)
	local Tab = ctx.Window:AddTab({
		Name = "Settings",
		Icon = "gear"
	})

	buildMenu(Tab, ctx)
	Alerts.build(Tab, ctx)
	buildConfigs(Tab, ctx)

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

	return Tab
end

return SettingsTab
