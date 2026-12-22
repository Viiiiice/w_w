local Services = require("Util/Services")
local Allies = require("Util/Allies")
local Clipboard = require("Util/Clipboard")
local ConfirmButton = require("Util/ConfirmButton")
local LazyDropdown = require("Util/LazyDropdown")
local Esp = require("Features/Visuals/Esp")
local Draw = require("Features/Visuals/Draw")

local Players = Services.Players
local LocalPlayer = Players.LocalPlayer

local REFRESH = 0.5

local PlayersTab = {
	Title = "Players",
	Icon = "user",
}

local function labelOf(player)
	local text = player.Name
	if player.DisplayName ~= player.Name then
		text ..= " (" .. player.DisplayName .. ")"
	end
	if Allies.isAlly(player) then
		text ..= " [ally]"
	end

	return text
end

local function sortedPlayers()
	local list = {}
	for _, player in Players:GetPlayers() do
		if player ~= LocalPlayer then
			table.insert(list, player)
		end
	end

	table.sort(list, function(a, b)
		local x, y = Allies.isAlly(a), Allies.isAlly(b)
		if x ~= y then
			return x
		end

		return a.Name:lower() < b.Name:lower()
	end)

	return list
end

local function distanceTo(player)
	local mine = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local theirs = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not (mine and theirs) then
		return nil
	end

	return (mine.Position - theirs.Position).Magnitude
end

local function refreshVisuals()
	Esp.refresh()
	Draw.refresh()
end

local function buildList(Tab, ctx)
	local Box = Tab:AddGroupbox({
		Name = "Player list",
		Side = "Left",
	})

	local selected = nil
	local byLabel = {}
	local names, infoRows, allyToggle
	local silent = false

	local function selectedOk()
		-- Not `== Players`: Services hands out a cloneref'd Players, which never equals the real parent.
		return selected ~= nil and selected.Parent ~= nil
	end

	local function values()
		table.clear(byLabel)
		local out = {}
		for _, player in sortedPlayers() do
			local label = labelOf(player)
			byLabel[label] = player
			table.insert(out, label)
		end

		return out
	end

	local picker = Box:AddDropdown({
		Text = "Player",
		Options = {},
		Callback = function(label)
			selected = label and byLabel[label] or nil
			PlayersTab.refreshInfo()
		end,
	})

	names = LazyDropdown.wrap(picker, values, function()
		return selectedOk() and labelOf(selected) or nil
	end)

	Box:AddButton({
		Text = "Refresh list",
		Callback = function()
			names.rebuild()
		end,
	})

	Box:AddDivider()

	infoRows = {
		name = Box:AddLabel({ Text = "Name: -" }),
		display = Box:AddLabel({ Text = "Display name: -" }),
		id = Box:AddLabel({ Text = "User ID: -" }),
		distance = Box:AddLabel({ Text = "Distance: -" }),
		status = Box:AddLabel({ Text = "Status: -" }),
	}

	Box:AddDivider()

	allyToggle = Box:AddToggle({
		Text = "Ally",
		Description = "Allies get their own ESP color and can be skipped by Auto react.",
		Callback = function(value)
			if silent or not selectedOk() then
				return
			end

			if value then
				Allies.add(selected.UserId, selected.Name)
			else
				Allies.remove(selected.UserId)
			end
		end,
	})

	Box:AddButton({
		Text = "Copy name",
		Callback = function()
			if selectedOk() then
				ctx.notify("Copied", Clipboard.copy(selected.Name) and selected.Name or "Clipboard is not available.")
			end
		end,
	})

	Box:AddButton({
		Text = "Copy user ID",
		Callback = function()
			if selectedOk() then
				local id = tostring(selected.UserId)
				ctx.notify("Copied", Clipboard.copy(id) and id or "Clipboard is not available.")
			end
		end,
	})

	function PlayersTab.refreshInfo()
		local ok = selectedOk()
		infoRows.name:Set(ok and "Name: " .. selected.Name or "Name: -")
		infoRows.display:Set(ok and "Display name: " .. selected.DisplayName or "Display name: -")
		infoRows.id:Set(ok and "User ID: " .. selected.UserId or "User ID: -")

		local distance = ok and distanceTo(selected)
		infoRows.distance:Set(distance and string.format("Distance: %d studs", math.floor(distance)) or "Distance: -")

		local ally = ok and Allies.isAlly(selected)
		infoRows.status:Set(not ok and "Status: -" or ally and "Status: ally" or "Status: none")

		silent = true
		allyToggle:Set(ally == true, true)
		silent = false
	end

	local queued = false
	local function rebuildSoon()
		if queued then
			return
		end

		queued = true
		task.defer(function()
			queued = false
			if not selectedOk() then
				selected = nil
			end
			names.rebuild()
			PlayersTab.refreshInfo()
		end)
	end

	ctx.trove:Connect(Players.PlayerAdded, rebuildSoon)
	ctx.trove:Connect(Players.PlayerRemoving, function()
		task.defer(rebuildSoon)
	end)
	ctx.trove:Connect(Allies.Changed, rebuildSoon)

	ctx.trove:Spawn(function()
		while true do
			if Tab.Selected and ctx.Window.Visible and selectedOk() then
				PlayersTab.refreshInfo()
			end
			task.wait(REFRESH)
		end
	end)

	rebuildSoon()
end

local function lookup(text)
	local name = text:gsub("^@", ""):gsub("%s+", "")
	if name == "" then
		return nil, "Type a username first."
	end

	for _, player in Players:GetPlayers() do
		if player.Name:lower() == name:lower() then
			return player.UserId, player.Name
		end
	end

	local ok, id = pcall(Players.GetUserIdFromNameAsync, Players, name)
	if not ok or type(id) ~= "number" then
		return nil, "No user named " .. name .. "."
	end

	return id, name
end

local function buildSaved(Tab, ctx)
	local Box = Tab:AddGroupbox({
		Name = "Allies",
		Side = "Right",
	})

	local byName = {}
	local countLabel = Box:AddLabel({ Text = "Allies: 0" })
	local picked

	local function values()
		table.clear(byName)
		local out = {}
		for _, entry in Allies.list() do
			byName[entry.name] = entry.id
			table.insert(out, entry.name)
		end

		return out
	end

	local dropdown = Box:AddDropdown({
		Text = "Saved allies",
		Options = {},
		Callback = function(value)
			picked = value
		end,
	})

	local list = LazyDropdown.wrap(dropdown, values, function()
		return byName[picked] and picked or nil
	end)

	local function refresh()
		countLabel:Set("Allies: " .. Allies.count())
		list.rebuild()
	end

	Box:AddButton({
		Text = "Remove selected",
		Callback = function()
			local id = picked and byName[picked]
			if id then
				Allies.remove(id)
			end
		end,
	})

	ConfirmButton(Box, "Remove all allies", function()
		Allies.clear()
	end)

	Box:AddDivider()

	local nameBox = Box:AddTextbox({
		Text = "Add by username",
		Placeholder = "username",
	})

	Box:AddButton({
		Text = "Add ally",
		Callback = function()
			local text = nameBox.Value
			task.spawn(function()
				local id, name = lookup(text)
				if not id then
					ctx.notify("Ally not added", name)
					return
				end
				if id == LocalPlayer.UserId then
					ctx.notify("Ally not added", "That is you.")
					return
				end

				if Allies.add(id, name) then
					nameBox:Set("", true)
					ctx.notify("Ally added", name)
				else
					ctx.notify("Already an ally", name)
				end
			end)
		end,
	})

	ctx.trove:Connect(Allies.Changed, refresh)
	refresh()
end

local function buildOptions(Tab, ctx)
	local settings = Allies.settings
	local Box = Tab:AddGroupbox({
		Name = "Ally options",
		Side = "Right",
	})

	Box:AddToggle({
		Text = "Ally color in ESP",
		Flag = "AlliesColor",
		Default = settings.color,
		Callback = function(value)
			settings.color = value
			refreshVisuals()
		end,
	}):AddColorPicker({
		Flag = "AlliesColorPick",
		Default = settings.allyColor,
		Callback = function(color)
			settings.allyColor = color
			refreshVisuals()
		end,
	})

	Box:AddToggle({
		Text = "Hide allies from ESP",
		Flag = "AlliesHide",
		Default = settings.hide,
		Callback = function(value)
			settings.hide = value
			refreshVisuals()
		end,
	})

	Box:AddToggle({
		Text = "Auto react skips allies",
		Description = "No parry or dash for attacks coming from an ally.",
		Flag = "AlliesSkipReact",
		Default = settings.skipReact,
		Callback = function(value)
			settings.skipReact = value
		end,
	})

	Box:AddToggle({
		Text = "Notify when an ally joins or leaves",
		Flag = "AlliesNotify",
		Default = settings.notify,
		Callback = function(value)
			settings.notify = value
		end,
	})

	ctx.trove:Connect(Players.PlayerAdded, function(player)
		if settings.notify and Allies.isAlly(player) then
			ctx.notify("Ally joined", player.Name)
		end
	end)

	ctx.trove:Connect(Players.PlayerRemoving, function(player)
		if settings.notify and Allies.isAlly(player) then
			ctx.notify("Ally left", player.Name)
		end
	end)
end

function PlayersTab.build(Tab, ctx)
	buildList(Tab, ctx)
	buildSaved(Tab, ctx)
	buildOptions(Tab, ctx)

end

function PlayersTab.status()
	return {
		string.format("Allies: %d", Allies.count()),
	}
end

return PlayersTab
