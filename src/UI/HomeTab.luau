local Config = require("Config")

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
		Name = Config.Title .. " v" .. Config.Version, 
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

	return Tab
end

return HomeTab
