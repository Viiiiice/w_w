local Config = require("Config")
local Version = require("Util/Version")
local Changelog = require("Changelog")

local HomeTab = {}

local function executorName()
	if not identifyexecutor then
		return "unknown"
	end

	local ok, name, version = pcall(identifyexecutor)
	if not ok or not name then
		return "unknown"
	end

	return tostring(name) .. (version and (" " .. tostring(version)) or "")
end

function HomeTab.build(Window, features)
	local Tab = Window:AddTab({
		Name = "Home",
		Icon = "list"
	})

	local Info = Tab:AddGroupbox({
		Name = Version.Label,
		Side = "Left"
	})

	Info:AddLabel({
		Text = "Executor: " .. executorName()
	})

	Info:AddLabel({
		Text = "Game: " .. game.GameId
	})

	Info:AddLabel({
		Text = "Place: " .. game.PlaceId
	})

	Info:AddLabel({
		Text = "Toggle UI: " .. Config.ToggleKey.Name
	})

	local List = Tab:AddGroupbox({
		Name = "Features", 
		Side = "Right"
	})

	for _, feature in ipairs(features) do
		List:AddLabel({
			Text = feature.Title
		})
	end

	local Log = Tab:AddGroupbox({
		Name = "Changelog",
		Side = "Left"
	})

	for i, release in ipairs(Changelog) do
		if i > 1 then
			Log:AddDivider()
		end

		Log:AddLabel({
			Text = string.format("v%s  %s", release.Version, release.Date)
		})

		for _, change in ipairs(release.Changes) do
			Log:AddLabel({
				Text = "- " .. change,
				Wrap = true
			})
		end
	end

	return Tab
end

return HomeTab
