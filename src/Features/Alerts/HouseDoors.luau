local Config = require("Config")
local Path = require("Util/Path")
local Services = require("Util/Services")
local Storage = require("Util/Storage")

local Workspace = Services.Workspace
local Players = Services.Players
local LocalPlayer = Players.LocalPlayer

local LOOK = 0.1
local AT_DOOR = 10
local AFTER = 3 -- how long after a door you can still be moved by it
local JUMP = 60 -- no dash covers this between two looks
local ARENA = 1500
local FLOOR = 100 -- how far above or below a door still counts as in the house
local KNOWN_FOR = 1800 -- seconds a house is remembered for when you come back to its server
local HOUSES = 100

local RIGHT = Color3.fromRGB(110, 230, 120)
local WRONG = Color3.fromRGB(235, 80, 80)
local UNKNOWN = Color3.fromRGB(230, 230, 230)

-- The four doors in Kyogai's house. One leads to him and the game doesn't tell which, so the ones that
-- you or players around you take are remembered: where it put them says if it was right. How often each was
-- right is kept over servers, and so is what happened in each house, to find what gives it away.
local HouseDoors = {}

local tally = {}
local houses = {}
local house
local found = {} -- true or false for the doors taken in this house
local doors = {}
local order -- the doors as the game lists them
local visitors = {} -- where each player is, and the door they were at last

local function record(name, right, to)
	-- each door counts once for a house
	if found[name] == right then
		return
	end
	found[name] = right

	local count = tally[name] or { right = 0, wrong = 0 }
	tally[name] = count
	local key = right and "right" or "wrong"
	count[key] += 1
	Storage.queue(Config.Alerts.DoorFile, 1, function()
		return tally
	end)

	if not house then
		house = { job = game.JobId, order = order, taken = {} }
		table.insert(houses, house)
		if #houses > HOUSES then
			table.remove(houses, 1)
		end
	end
	house.at = os.time()
	table.insert(house.taken, { door = name, right = right, to = to })
	Storage.queue(Config.Alerts.HouseFile, 1, function()
		return houses
	end)
end

-- what you already did in this server's house, before you left and came back
local function recall()
	for _, saved in Storage.readJson(Config.Alerts.HouseFile) or {} do
		if type(saved) == "table" and type(saved.taken) == "table" and type(saved.at) == "number" then
			table.insert(houses, saved)
		end
	end

	for _, saved in houses do
		if saved.job == game.JobId and os.time() - saved.at < KNOWN_FOR then
			house = saved
		end
	end
	for _, take in house and house.taken or {} do
		if type(take) == "table" and type(take.door) == "string" and type(take.right) == "boolean" then
			found[take.door] = take.right
		end
	end
end

-- the door that leads to him, once it was taken or the others all turned out wrong
local function answer()
	local left, count = nil, 0
	for name in doors do
		if found[name] then
			return name
		elseif found[name] == nil then
			left = name
		else
			count += 1
		end
	end

	return count == 3 and left or nil
end

-- whether a door that put somebody here was the right one, or nil when that can't be told
local function verdict(player, place, position)
	if (position - Config.Alerts.Arenas[1]).Magnitude < ARENA then
		return true
	elseif player == LocalPlayer or math.abs(position.Y - place.Y) < FLOOR then
		return false
	end

	return nil
end

local function follow(player, visitor)
	local character = player.Character
	local position
	if player == LocalPlayer then
		position = character and character:GetPivot().Position
	else
		-- without it the game has put them out of your sight, and where they seem to be is wrong
		local root = character and character:FindFirstChild("HumanoidRootPart")
		position = root and root.Position
	end

	local at, door = visitor.at, visitor.door
	if character ~= visitor.character then
		-- a new character starts somewhere else by itself
		visitor.character, visitor.door = character, nil
	elseif position and at and door and (position - at).Magnitude > JUMP and os.clock() - visitor.doorAt <= AFTER then
		local right = verdict(player, visitor.place, position)
		if right ~= nil then
			record(door, right, { math.round(position.X), math.round(position.Y), math.round(position.Z) })
		end
		visitor.door = nil
	end
	visitor.at = position

	for name, place in position and doors or {} do
		if (place - position).Magnitude < AT_DOOR then
			visitor.door, visitor.place, visitor.doorAt = name, place, os.clock()
		end
	end
end

local function look()
	if not Workspace:GetAttribute("HasWorldEvent") then
		table.clear(found)
		house = nil
		for _, visitor in visitors do
			visitor.door = nil
		end
	end

	table.clear(doors)
	local interior = Path.find(Config.Alerts.House)
	local pads = interior and interior:FindFirstChild("Pads")
	local names = {}
	for _, pad in pads and pads:GetChildren() or {} do
		doors[pad.Name] = pad.Position
		table.insert(names, pad.Name)
	end
	if #names > 0 then
		order = names
	end

	local here = {}
	for _, player in Players:GetPlayers() do
		here[player] = visitors[player] or {}
		follow(player, here[player])
	end
	visitors = here
end

-- what to show at each door while you're in the house
function HouseDoors.list()
	local list = {}
	local right = answer()
	for name, position in doors do
		local count = tally[name]
		local text, color = "Not tried", UNKNOWN
		if name == right then
			text, color = "Right door", RIGHT
		elseif found[name] == false then
			text, color = "Wrong door", WRONG
		elseif count then
			text = string.format("Right %d of %d times", count.right, count.right + count.wrong)
			color = count.right > 0 and RIGHT or UNKNOWN
		end
		if not right or name == right then
			table.insert(list, { door = name, position = position, text = text, color = color })
		end
	end

	return list
end

function HouseDoors.start(trove)
	for name, count in Storage.readJson(Config.Alerts.DoorFile) or {} do
		if type(count) == "table" then
			tally[name] = { right = tonumber(count.right) or 0, wrong = tonumber(count.wrong) or 0 }
		end
	end

	recall()

	trove:Spawn(function()
		while true do
			local ok, err = pcall(look)
			if not ok then
				warn("[w_w] house doors:", err)
			end
			task.wait(LOOK)
		end
	end)
end

return HouseDoors
