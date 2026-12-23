local Config = require("Config")
local Path = require("Util/Path")
local Services = require("Util/Services")

local Workspace = Services.Workspace
local LocalPlayer = Services.Players.LocalPlayer

local LOOK = 1
local ARENAS = 2000 -- arenas float far above the map, so anything higher than this is in one
local STEP = 450 -- a requested spot loads at least 325 studs around it
local EDGE = 350 -- events turn up a little past the outermost map marker
local MAX_SPOTS = 90
local SETTLE = 0.35
local SWEEPS = 2
local SWEEP_GAP = 600
local NEAR = 150

-- part of the model's name and what the game's guide calls the event
local MODELS = {
	{ "House", "Kyogai's house" },
	{ "Enmu", "Dream Realm" },
	{ "Portal", "Swamp Demon portal" },
	{ "Swamp", "Swamp Demon portal" },
}

local BOSSES = {
	{ "Lone Warrior", "Lone Warrior" },
	{ "Kyogai", "Kyogai's house" },
	{ "Drum Demon", "Kyogai's house" },
	{ "Enmu", "Dream Realm" },
	{ "Swamp Demon", "Swamp Demon portal" },
}

-- The world event in this server: a boss that turned up at random, out in the open or in an arena
-- with a way in on the map. The game only loads what's near you, so to find it the rest of the map
-- is loaded for a moment, one spot after another.
local WorldEvent = {
	settings = {
		search = true,
	},
	-- what shows the event, by name. The map isn't searched for nobody
	wanted = {},
}

local events = {}
local sweeps = 0
local sweptAt = -math.huge
local progress -- how much of the map the search has seen, while there is one

local function match(kinds, text)
	for _, kind in kinds do
		if text:find(kind[1], 1, true) then
			return kind[2]
		end
	end

	return nil
end

local function myPosition()
	local character = LocalPlayer.Character

	return character and character:GetPivot().Position
end

local function children(path)
	local folder = Path.find(path)

	return folder and folder:GetChildren() or {}
end

local function isOn()
	return Workspace:GetAttribute("HasWorldEvent") == true
end

local function fighting()
	local tags = LocalPlayer:FindFirstChild("CombatTags")

	return tags ~= nil and #tags:GetChildren() > 0
end

local function note(name, model)
	local event = events[name] or { name = name }
	events[name] = event

	local position = model:GetPivot().Position
	if position.Y < ARENAS then
		event.position = position
		event.target = model
	end
end

function WorldEvent.look()
	if not isOn() then
		table.clear(events)
		sweeps = 0
		sweptAt = -math.huge
		return
	end

	for _, character in children(Config.Alerts.Characters) do
		local boss = character:IsA("Model") and character:GetAttribute("IsNPC") and match(BOSSES, tostring(character:GetAttribute("NPCName")))
		if boss then
			note(boss, character)
		end
	end
	-- after the bosses, as the way in is the better place to point at
	for _, model in Workspace:GetChildren() do
		local place = model:IsA("Model") and model.Name:find("_Active$") and match(MODELS, model.Name)
		if place then
			note(place, model)
		end
	end

	-- you're standing where it was and it isn't there
	local me = myPosition()
	for name, event in table.clone(events) do
		if me and event.position and not event.target.Parent and (event.position - me).Magnitude < NEAR then
			events[name] = nil
		end
	end
end

-- every event known, the closest first, then those whose place isn't known
function WorldEvent.list()
	local me = myPosition()
	local list = {}
	for _, event in events do
		if event.position and event.target.Parent then
			event.position = event.target:GetPivot().Position
		end
		event.distance = me and event.position and (event.position - me).Magnitude or math.huge
		table.insert(list, event)
	end
	table.sort(list, function(a, b)
		if a.distance ~= b.distance then
			return a.distance < b.distance
		end

		return a.name < b.name
	end)

	return list
end

function WorldEvent.inArena()
	local me = myPosition()

	return me ~= nil and me.Y >= ARENAS
end

-- "Kyogai's house: 1640m away", or nil when there is none. The game only says that there is one, so
-- one that can't be found has no name
function WorldEvent.text()
	if not isOn() then
		return nil
	end

	local closest = WorldEvent.list()[1]
	if not closest then
		if progress then
			return "World event on, " .. (fighting() and "search paused by combat" or string.format("searching %d%%", progress * 100))
		end

		return "World event on" .. (sweeps > 0 and ", not found" or "")
	elseif not closest.position or WorldEvent.inArena() then
		return closest.name .. " on"
	end

	return string.format("%s: %dm away", closest.name, math.floor(closest.distance + 0.5))
end

-- where to load so that the whole map has been seen, the closest first
function WorldEvent.spots()
	local me = myPosition() or Vector3.zero
	local low, high
	for _, marker in children(Config.Alerts.Markers) do
		local at = marker:GetPivot().Position
		if at.Y < ARENAS then
			low = low and Vector3.new(math.min(low.X, at.X), 0, math.min(low.Z, at.Z)) or at
			high = high and Vector3.new(math.max(high.X, at.X), 0, math.max(high.Z, at.Z)) or at
		end
	end
	if not low then
		return {}
	end

	local width, depth = high.X - low.X + EDGE * 2, high.Z - low.Z + EDGE * 2
	local step = STEP
	while math.ceil(width / step) * math.ceil(depth / step) > MAX_SPOTS do
		step += 50
	end

	local columns, rows = math.ceil(width / step), math.ceil(depth / step)
	local spots = {}
	for column = 1, columns do
		for row = 1, rows do
			table.insert(spots, Vector3.new(
				low.X - EDGE + width * (column - 0.5) / columns,
				15,
				low.Z - EDGE + depth * (row - 0.5) / rows
			))
		end
	end
	table.sort(spots, function(a, b)
		return (a - me).Magnitude < (b - me).Magnitude
	end)

	return spots
end

local function searching()
	if not WorldEvent.settings.search or not isOn() or WorldEvent.inArena() then
		return false
	end
	for _, event in events do
		if event.position then
			return false
		end
	end
	for _, wanted in WorldEvent.wanted do
		if wanted then
			return true
		end
	end

	return false
end

local function sweep()
	local spots = WorldEvent.spots()
	-- an arena says which event it is, long before the way in is found
	if next(events) == nil then
		for i, arena in Config.Alerts.Arenas do
			table.insert(spots, i, arena)
		end
	end

	for i, spot in spots do
		progress = (i - 1) / #spots
		-- loading can stutter a little. The fight can be with the very boss
		while fighting() and searching() do
			task.wait(LOOK)
			WorldEvent.look()
		end
		if not searching() then
			return
		end

		pcall(function()
			LocalPlayer:RequestStreamAroundAsync(spot, 2)
		end)
		task.wait(SETTLE)
		WorldEvent.look()
	end

	sweeps += 1
	sweptAt = os.clock()
end

function WorldEvent.start(trove)
	trove:Spawn(function()
		while true do
			local ok, err = pcall(function()
				WorldEvent.look()
				if searching() and not fighting() and sweeps < SWEEPS and os.clock() - sweptAt >= SWEEP_GAP then
					sweep()
				end
			end)
			progress = nil
			if not ok then
				warn("[w_w] world event:", err)
			end
			task.wait(LOOK)
		end
	end)
end

return WorldEvent
