local Services = require("Util/Services")
local Version = require("Util/Version")
local Shorten = require("Util/Shorten")
local Changelog = require("Changelog")

local MarketplaceService = Services.MarketplaceService

local MAX_LINE = 38
local REFRESH = 0.5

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

local function buildInfo(Tab, trove)
	local Info = Tab:AddGroupbox({
		Name = Version.Label,
		Side = "Left"
	})

	local gameLabel = Info:AddLabel({
		Text = "Game: ..."
	})

	Info:AddLabel({
		Text = "Game ID: " .. game.GameId
	})

	Info:AddLabel({
		Text = "Place ID: " .. game.PlaceId
	})

	Info:AddLabel({
		Text = Shorten("Executor: " .. executorName(), MAX_LINE)
	})

	trove:Spawn(function()
		local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
		local name = ok and type(info) == "table" and info.Name or "unknown"
		gameLabel:Set(Shorten("Game: " .. name, MAX_LINE))
	end)
end

local function buildStatus(Tab, ctx, features)
	local Status = Tab:AddGroupbox({
		Name = "Status",
		Side = "Left"
	})

	local rows = {}

	local function addRow(getText)
		local text = getText()
		table.insert(rows, {
			label = Status:AddLabel({ Text = text }),
			text = text,
			getText = getText
		})
	end

	addRow(function()
		return "Menu key: " .. ctx.Window.ToggleKey.Name
	end)

	for _, feature in ipairs(features) do
		if feature.status then
			for i in feature.status() do
				addRow(function()
					return feature.status()[i]
				end)
			end
		end
	end

	local function refresh()
		for _, row in rows do
			local ok, text = pcall(row.getText)
			if ok and text ~= row.text then
				row.text = text
				row.label:Set(text)
			end
		end
	end

	ctx.trove:Spawn(function()
		while true do
			if Tab.Selected and ctx.Window.Visible then
				refresh()
			end
			task.wait(REFRESH)
		end
	end)
end

local function buildChangelog(Tab)
	local Log = Tab:AddGroupbox({
		Name = "Changelog",
		Side = "Right"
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
end

function HomeTab.build(ctx, features)
	local Tab = ctx.Window:AddTab({
		Name = "Home",
		Icon = "house"
	})

	buildInfo(Tab, ctx.trove)
	buildStatus(Tab, ctx, features)
	buildChangelog(Tab)

	return Tab
end

return HomeTab
