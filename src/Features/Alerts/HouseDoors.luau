local Config = require("Config")
local Path = require("Util/Path")
local Services = require("Util/Services")
local Storage = require("Util/Storage")

local Workspace = Services.Workspace
local LocalPlayer = Services.Players.LocalPlayer

local LOOK = 0.1
local AT_DOOR = 10
local AFTER = 3 -- how long after a door you can still be moved by it
local JUMP = 60 -- no dash covers this between two looks
local ARENA = 1500

local RIGHT = Color3.fromRGB(110, 230, 120)
local WRONG = Color3.fromRGB(235, 80, 80)
local UNKNOWN = Color3.fromRGB(230, 230, 230)

-- The four doors in Kyogai's house. One leads to him and the game doesn't tell which, so the ones
-- you take are remembered: where a door put you says if it was the right one. How often each was
-- right is kept over servers, which shows if it's the same door every time.
local HouseDoors = {}

local tally = {}
local found = {} -- true or false for the doors taken in this house
local doors = {}
local character, at
local door, doorAt = nil, -math.huge

local function record(name, right)
	found[name] = right

	local count = tally[name] or { right = 0, wrong = 0 }
	tally[name] = count
	local key = right and "right" or "wrong"
	count[key] += 1
	Storage.queue(Config.Alerts.DoorFile, 1, function()
		return tally
	end)
end

local function look()
	if not Workspace:GetAttribute("HasWorldEvent") then
		table.clear(found)
		door = nil
	end

	table.clear(doors)
	local house = Path.find(Config.Alerts.House)
	local pads = house and house:FindFirstChild("Pads")
	for _, pad in pads and pads:GetChildren() or {} do
		doors[pad.Name] = pad.Position
	end

	local me = LocalPlayer.Character
	local position = me and me:GetPivot().Position
	if me ~= character then
		-- a new character starts somewhere else by itself
		character, door = me, nil
	elseif position and at and door and (position - at).Magnitude > JUMP and os.clock() - doorAt <= AFTER then
		record(door, (position - Config.Alerts.Arenas[1]).Magnitude < ARENA)
		door = nil
	end
	at = position

	for name, place in position and doors or {} do
		if (place - position).Magnitude < AT_DOOR then
			door, doorAt = name, os.clock()
		end
	end
end

-- what to show at each door while you're in the house
function HouseDoors.list()
	local list = {}
	local answer
	for name in doors do
		if found[name] then
			answer = name
		end
	end

	for name, position in doors do
		local count = tally[name]
		local text, color = "Not tried", UNKNOWN
		if found[name] ~= nil then
			text, color = found[name] and "Right door" or "Wrong door", found[name] and RIGHT or WRONG
		elseif count then
			text = string.format("Right %d of %d times", count.right, count.right + count.wrong)
			color = count.right > 0 and RIGHT or UNKNOWN
		end
		if not answer or name == answer then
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
