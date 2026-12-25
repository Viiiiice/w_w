-- w_w v2 build 23c02ee, bundled by build.py. Edit src/ instead.
local __load, __modules, __cache = require, {}, {}
local function require(name)
	if typeof(name) ~= "string" then
		return __load(name)
	end
	local cached = __cache[name]
	if cached ~= nil then
		return cached
	end
	local loader = __modules[name]
	if not loader then
		error("module not found: " .. name, 2)
	end
	local result = loader()
	if result == nil then
		result = true
	end
	__cache[name] = result
	return result
end

__modules["Changelog"] = function()
return {
	{
		Version = "2.8.29",
		Date = "2026-12-25",
		Changes = {
			"The wait after a parry that hits nothing now comes from your own missed parries, so it's right with and without Unrelenting",
			"Without Unrelenting, auto react no longer parries again too early and gets ignored by the game"
		}
	}
}
end

__modules["Config"] = function()
return {
	Title = "w_w",
	ToggleKey = Enum.KeyCode.RightControl,
	WindowSize = Vector2.new(720, 840),

	RootFolder = "w_w",

	Allies = {
		File = "w_w/allies.json",
	},
	ConfigFolder = "w_w/v2/configs",

	AnimationLogger = {
		SaveFolder = "w_w/animations",
		ScanFolder = "Auto",
		SkipLooped = true,
		MaxDropdownItems = 60,
		RefreshInterval = 0.5,
	},

	Visuals = {
		Characters = "Workspace.Live",
		NpcFolder = "w_w/npcs",
		Range = 500,
		MaxOutlines = 20,
	},

	AutoFarm = {
		Minigames = "HUD_Stay_IgnoreInset.Interactions.Minigames",
		Questions = "HUD_Stay_Inset.Notifications.Questions",
		MoneyMenu = "HUD_Stay_IgnoreInset.Menus.Skilltree",
		Stations = "Thrown",
		Gourd = "BreathTraining",
		-- the game's luck for each rod, which is all that sets one above another
		RodLuck = { ["Old Rod"] = 0, ["Basic Rod"] = 0.25, ["Super Rod"] = 0.6, ["Wisteria Rod"] = 1 },
	},

	AutoReact = {
		Folder = "w_w/reactions",
		Range = 18,
		-- how far a normal swing lands from, measured in fights: nearly all within 9 studs, the rest within 12
		SwingReach = 12,
		SwingReachMax = 18,
		Lead = 0.08,
		LearnWindow = 1.5,
		Cooldown = 0.08,
		MaxSamples = 8,
		SampleSpread = 0.06,
		HitsNeeded = 2,
		HoldTime = 0.35,
		Motion = {
			MinSpeed = 30,
			MaxLength = 2.5,
			Offset = 0.03,
			PeakLead = 0.08,
			Floor = 0.35,
			Strong = 0.6,
			MaxRise = 0.15,
			IgnoreEdges = 0.05,
			JointRadius = 2,
			Attack = {
				"swing",
				"slash",
				"strike",
				"sweep",
				"cut",
				"thrust",
				"kick",
				"attack",
				"smash",
				"scratch",
				"punch",
				"bash",
				"slam",
				"cleave",
				"stab",
				"claw",
				"lunge",
				"chop",
				"smack",
				"stomp",
				"hit",
			},
			Skip = {
				"idle",
				"walk",
				"run",
				"dash",
				"dodge",
				"parry",
				"block",
				"stagger",
				"emote",
				"sheathe",
				"unsheathe",
				"summon",
				"desummon",
				"startup",
				"loop",
				"fishing",
				"training",
				"knockback",
				"guardbreak",
				"target",
				"character",
				"user",
				"beam",
				"shoot",
				"cart",
				"sit",
			},
			Dodge = {
				"heavy",
				"grab",
				"smash",
			},
		},
		BreaksParry = "through block and parry",
		-- parrying these doesn't stop them either, by animation name, with its folder where the name
		-- alone could be anything. The game doesn't say so in its move data
		Unparryable = {
			"SwingHeavy",
			"Smash",
			"Smash Flipped",
			"LeapSmash",
			"Shadow Strike",
			"AkazaBarrage",
			"AkazaBarrageNew / Startup",
			"AkazaBarrageNew / Barrage",
			"WingRushStartUp",
		},
		HitboxPadding = 2,
		HitboxViewRange = 250,
		HitboxViewTransparency = 0.6,
		GameHitboxForward = 0.5,
		Effects = "ReplicatedStorage.EVENTS.Effects",
		EffectReferences = "ReplicatedStorage.Runtime.EffectObjectReferences",
		SharedFunctions = "ReplicatedStorage.SharedFunctions",
		MoveData = "ReplicatedStorage.Info.Components",
		WeaponData = "ReplicatedStorage.Info.Weapons",
		MoveAnimations = "ReplicatedStorage.Assets.Animations",
		IgnoreIds = {
			"121635483511257",
			"119078964753417",
			"71635041974259",
			"108388916729796",
			"106901274547867",
			"88279299074329",
			"127260149238995",
			"77236094669435",
			"79146253676747",
			"88465360825835",
			"80398103029770",
			"95234356640418",
			"82078928670832",
			"124737217888258",
			"102975623657051",
			"106234045227968",
			"78215777712681",
			"99671354490461",
			"92634681743287",
			"94645292822450",
			"82308589095236",
			-- the Leap that opens a Kick: it never hits, and pressing for it spoils the Kick's parry
			"73079616652147",
		},
		Ball = {
			Arena = "Workspace.TemariBallArena_Live",
			Name = "EventBall_Live",
		},
		Keys = { 
			Parry = "F", 
			Dash = "Q" 
		},
	},
	Alerts = {
		Schedule = "ReplicatedStorage.Info.Events",
		State = "ReplicatedStorage.State",
		Characters = "Workspace.Live",
		Markers = "Workspace.MapMarkers",
		House = "Workspace.HouseArenaInterior_Active",
		DoorFile = "w_w/doors.json",
		HouseFile = "w_w/houses.json",
		Servers = "ReplicatedStorage.EVENTS.ServerLists",
		CanLeave = "ReplicatedStorage.SharedFunctions.CanExitServer",
		-- where the world events with an arena keep it: Kyogai's house and the Dream Realm
		Arenas = {
			Vector3.new(12000, 8005, 0),
			Vector3.new(12090, 9005, 0),
		},
	},
}
end

__modules["Features/Alerts/Events"] = function()
local Config = require("Config")
local Path = require("Util/Path")
local Services = require("Util/Services")
local WorldEvent = require("Features/Alerts/WorldEvent")

local Workspace = Services.Workspace
local LocalPlayer = Services.Players.LocalPlayer

-- Which event is on, from the same flags the game's own menus read. There are two kinds:
-- scheduled ones, with a two minute signup shared by every public server and a server of their own,
-- and world events, which turn up at random in this one (see WorldEvent)
local Events = {}

local MODES = {
	{ "ActiveGauntlet", "Gauntlet" },
	{ "ActiveBladeBall", "Temari Ball" },
	{ "ActiveCTF", "Secure" },
	{ "ActivePayload", "Convoy" },
}

local schedule

function Events.load()
	local ok, module = pcall(require, Path.find(Config.Alerts.Schedule))

	schedule = ok and type(module) == "table" and module or nil
end

local function named(mode)
	-- the watermark is rich text
	local plain = type(mode) == "string" and mode:gsub("<[^>]*>", ""):gsub("[<>&]", "") or ""

	return plain ~= "" and plain .. " event" or "Event"
end

-- the scheduled event this server is running, or nil
function Events.running()
	for _, mode in MODES do
		if Workspace:GetAttribute(mode[1]) then
			return mode[2]
		end
	end

	if Workspace:GetAttribute("ActiveEvent") then
		local state = Path.find(Config.Alerts.State)
		local display = state and state:FindFirstChild("EventDisplay")

		return named(display and display:GetAttribute("DisplayName"))
	end

	return nil
end

-- the event you can sign up for right now and whether you already have, or nil
function Events.open()
	local mode = Workspace:GetAttribute("EventSignup")
	-- what the button in the Servers menu says
	local action = LocalPlayer:GetAttribute("GauntletAction")
	if not mode and not action then
		return nil
	end

	local button = tostring(action)
	local joined = button:find("Joining", 1, true) ~= nil or button:find("Cancel", 1, true) ~= nil
	if mode or button:find("Event", 1, true) then
		return named(mode), joined
	end

	return "Gauntlet", joined
end

-- "event in 1h 6m", or nil when the game's schedule can't be read
function Events.next()
	local ok, text = pcall(function()
		local times = schedule.GetSchedule(math.floor(Workspace:GetServerTimeNow()))
		if times.NextGauntlet < times.NextEvent then
			return "gauntlet in " .. times.NextGauntletIn
		end

		return "event in " .. times.NextEventIn
	end)

	return ok and text or nil
end

-- what the watermark says, and whether something is on
function Events.status()
	local running = Events.running()
	if running then
		return running .. " on", true
	end

	local name, joined = Events.open()
	if name then
		return name .. (joined and ": joined" or ": join now"), true
	end

	local world = WorldEvent.text()
	if world then
		return world, true
	end

	return Events.next() or "no event", false
end

return Events
end

__modules["Features/Alerts/HouseDoors"] = function()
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
end

__modules["Features/Alerts/Servers"] = function()
local Config = require("Config")
local Path = require("Util/Path")
local Services = require("Util/Services")

local LocalPlayer = Services.Players.LocalPlayer

local ASK = 25
local TRIED = 120 -- a server that was full or gone isn't picked again this soon

-- The other servers that have a world event on, from the list behind the game's Servers menu. It
-- only says which have one, not which event it is or when the next one comes.
local Servers = {}

local servers = {}
local tried = {}
local known = false
local waiting = false -- somebody asked while there was none

local function read(entry, now)
	local value = type(entry) == "table" and entry.value
	if type(value) ~= "table" or type(entry.key) ~= "string" then
		return nil
	end

	local old = servers[entry.key]
	local on = value.HasWorldEvent == true

	return {
		key = entry.key,
		own = value.IsCurrent == true or (value.JobId or entry.key) == game.JobId,
		free = (tonumber(value.MaxPlayers) or 30) - (tonumber(value.PlayerCount) or 0),
		on = on,
		-- one that was on at first sight can be about to end
		since = on and old and (old.on and old.since or not old.on and now) or nil,
	}
end

-- where to go: the event that started last, as that one has the most time left
local function best()
	local pick
	for _, server in servers do
		local fresh = not tried[server.key] or os.clock() - tried[server.key] > TRIED
		if server.on and not server.own and server.free > 0 and fresh then
			local since, other = server.since or 0, pick and pick.since or 0
			if not pick or since > other or since == other and server.free > pick.free then
				pick = server
			end
		end
	end

	return pick
end

-- leaving in combat counts as a death, so the game's own check has to agree
local function canLeave()
	local tags = LocalPlayer:FindFirstChild("CombatTags")
	if tags and #tags:GetChildren() > 0 then
		return false
	end

	local ok, allowed = pcall(function()
		return require(Path.find(Config.Alerts.CanLeave))(LocalPlayer)
	end)

	return ok and allowed == true
end

local function send(...)
	local remote = Path.find(Config.Alerts.Servers)
	if remote then
		remote:FireServer(...)
	end
end

function Servers.text()
	if not known then
		return "Waiting for the server list"
	end

	local on, total = 0, 0
	for _, server in servers do
		if not server.own then
			total += 1
			on += server.on and 1 or 0
		end
	end

	return string.format("World event on in %d of %d other servers", on, total)
end

-- "joining", "combat" when leaving would count as a death, or "none"
function Servers.join()
	local server = best()
	if not server then
		waiting = true
		return "none"
	elseif not canLeave() then
		return "combat"
	end

	waiting = false
	tried[server.key] = os.clock()
	send(server.key, "JoinServer")

	return "joining"
end

function Servers.start(trove, onFound)
	local remote = Path.find(Config.Alerts.Servers)
	if not remote then
		return
	end

	trove:Connect(remote.OnClientEvent, function(list)
		if type(list) ~= "table" then
			return
		end

		local now = os.clock()
		local fresh = {}
		for _, entry in list do
			local server = read(entry, now)
			if server then
				fresh[server.key] = server
			end
		end
		servers = fresh
		known = next(fresh) ~= nil

		local server = waiting and best()
		if server then
			waiting = false
			onFound(server)
		end
	end)

	trove:Spawn(function()
		while true do
			send("RequestNew")
			task.wait(ASK)
		end
	end)
end

return Servers
end

__modules["Features/Alerts/WorldEvent"] = function()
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
end

__modules["Features/Alerts"] = function()
local Services = require("Util/Services")
local Events = require("Features/Alerts/Events")
local HouseDoors = require("Features/Alerts/HouseDoors")
local Servers = require("Features/Alerts/Servers")
local WorldEvent = require("Features/Alerts/WorldEvent")

local Players = Services.Players
local SoundService = Services.SoundService
local TextChatService = Services.TextChatService
local UserInputService = Services.UserInputService
local LocalPlayer = Players.LocalPlayer

local SOUND = "rbxasset://sounds/electronicpingshort.wav"
local SCAN = 1
local REPEAT_GAP = 60 -- the same prompt coming back doesn't ring again this soon
local PINGS = 3
local PING_GAP = 0.35
local SAME_EVENT = 10 -- an event and its prompt show up about together, and ring once

-- Rings when the game asks for you, so you hear it while tabbed out.
local Alerts = {
	settings = {
		enabled = true,
		tabbedOnly = true,
		watermark = true,
		words = nil,
		volume = 3,
	},
	ring = function() end, -- there is a sound to play once the menu is built
}

local JOIN = {
	joining = "Joining a server with one on. If it turns out full, press again for the next.",
	combat = "Not leaving now: you're in combat or in danger, and leaving could count as a death.",
	none = "No other server has one right now. You'll hear a sound when one does.",
}

local DEFAULT_WORDS = "press g, event"

-- lower case without rich text or punctuation, spaced so words only match whole
local function normalize(text)
	local flat = text:gsub("<[^>]->", " "):lower():gsub("[^%w]+", " ")

	return " " .. flat:match("^%s*(.-)%s*$") .. " "
end

function Alerts.parseWords(text)
	local words = {}
	for part in tostring(text):gmatch("[^,]+") do
		local word = normalize(part)
		if word:find("%w") then
			table.insert(words, word)
		end
	end

	return words
end

function Alerts.matches(text, words)
	local lower = text:lower()
	for _, word in words do
		-- cheap look first, since every label on screen goes through here
		if lower:find(word:match("%w+"), 1, true) and normalize(text):find(word, 1, true) then
			return true
		end
	end

	return false
end

Alerts.settings.words = Alerts.parseWords(DEFAULT_WORDS)

-- a countdown is one prompt however its number changes
local function keyOf(text)
	return (normalize(text):gsub("%d+", "#"))
end

local function onScreen(label)
	if label.TextTransparency >= 1 then
		return false
	end

	local current = label
	while current do
		if current:IsA("GuiObject") and not current.Visible then
			return false
		end
		if current:IsA("LayerCollector") then
			return current.Enabled
		end
		current = current.Parent
	end

	return false
end

-- every matching prompt showing right now, by key
local function prompts(gui, words, own)
	local found = {}
	for _, item in gui:GetDescendants() do
		if (item:IsA("TextLabel") or item:IsA("TextButton")) and not (own and item:IsDescendantOf(own)) then
			local text = item.Text
			if Alerts.matches(text, words) and onScreen(item) then
				found[keyOf(text)] = text
			end
		end
	end

	return found
end

function Alerts.build(Tab, ctx)
	local settings = Alerts.settings
	local trove = ctx.trove
	local focused = true
	local sound
	local rang = {}
	local lastRing = -math.huge
	local shown -- what was up at the last look, nil until there has been one
	local wasOpen = true -- whether an event could be joined then

	local function ring()
		if not sound then
			sound = Instance.new("Sound")
			sound.SoundId = SOUND
			sound.Parent = SoundService
			trove:Add(sound)
		end
		sound.Volume = settings.volume

		for i = 1, PINGS do
			task.delay((i - 1) * PING_GAP, function()
				sound:Play()
			end)
		end
	end

	Alerts.ring = ring

	local function looking()
		if isrbxactive then
			return isrbxactive()
		end

		return focused
	end

	local function alert(key, text)
		if rang[key] and os.clock() - rang[key] < REPEAT_GAP or os.clock() - lastRing < SAME_EVENT then
			return
		end
		if settings.tabbedOnly and looking() then
			return
		end

		rang[key] = os.clock()
		lastRing = os.clock()
		ring()
		ctx.notify("Event alert", (text:gsub("<[^>]->", "")), 8)
	end

	local function scan()
		local open = Events.open()
		if open and not wasOpen and settings.enabled then
			alert("signup", open .. " open, join now")
		end
		wasOpen = open ~= nil

		local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not settings.enabled or not gui then
			shown = nil
			return
		end

		local found = prompts(gui, settings.words, ctx.Sense.Gui)
		if shown then
			for key, text in found do
				if not shown[key] then
					alert(key, text)
				end
			end
		end
		shown = found
	end

	local function showStatus()
		if settings.watermark then
			ctx.Sense:SetWatermarkStatus(Events.status())
		else
			ctx.Sense:SetWatermarkStatus(nil)
		end
	end

	local Box = Tab:AddGroupbox({ Name = "Event alert", Side = "Left" })

	Box:AddToggle({
		Text = "Show events in the watermark",
		Description = "Lights up when an event can be joined, or says which world event is in your server and how far away. Counts down to the next event otherwise.",
		Flag = "AlertWatermark",
		Default = settings.watermark,
		Callback = function(value)
			settings.watermark = value
			WorldEvent.wanted.watermark = value
			showStatus()
		end,
	})

	Box:AddToggle({
		Text = "Search the map for world events",
		Description = "Loads the far parts of the map for a moment to find where one is. Waits until you're out of combat, as it can stutter a little.",
		Flag = "AlertSearch",
		Default = WorldEvent.settings.search,
		Callback = function(value)
			WorldEvent.settings.search = value
		end,
	})

	Box:AddToggle({
		Text = "Sound when an event starts",
		Description = "Rings when an event can be joined, or when one of these words shows up on screen or in a system message.",
		Flag = "AlertEnabled",
		Default = settings.enabled,
		Callback = function(value)
			settings.enabled = value
		end,
	})

	Box:AddToggle({
		Text = "Only while tabbed out",
		Flag = "AlertTabbedOnly",
		Default = settings.tabbedOnly,
		Callback = function(value)
			settings.tabbedOnly = value
		end,
	})

	Box:AddTextbox({
		Text = "Words to listen for",
		Flag = "AlertWords",
		Default = DEFAULT_WORDS,
		Placeholder = DEFAULT_WORDS,
		Callback = function(value)
			settings.words = Alerts.parseWords(value)
			-- what's already up isn't news just because the words changed
			shown = nil
		end,
	})

	Box:AddSlider({
		Text = "Volume",
		Flag = "AlertVolume",
		Default = settings.volume,
		Min = 1,
		Max = 10,
		Step = 1,
		Callback = function(value)
			settings.volume = value
		end,
	})

	Box:AddButton({
		Text = "Test in 5 seconds",
		Callback = function()
			ctx.notify("Event alert", "Tab out now to check you can hear it.", 4)
			task.delay(5, ring)
		end,
	})

	local Other = Tab:AddGroupbox({ Name = "Other servers", Side = "Right" })
	local count = Other:AddLabel({ Text = Servers.text(), Wrap = true })

	Other:AddButton({
		Text = "Join a server with a world event",
		Callback = function()
			ctx.notify("World event", JOIN[Servers.join()], 6)
		end,
	})

	local function showServers()
		count:Set(Servers.text())
	end

	trove:Connect(UserInputService.WindowFocused, function()
		focused = true
	end)
	trove:Connect(UserInputService.WindowFocusReleased, function()
		focused = false
	end)

	-- the game's own announcements in chat, which have no player behind them
	pcall(function()
		trove:Connect(TextChatService.MessageReceived, function(message)
			if settings.enabled and message.TextSource == nil and Alerts.matches(message.Text, settings.words) then
				alert(keyOf(message.Text), message.Text)
			end
		end)
	end)

	WorldEvent.wanted.watermark = settings.watermark
	WorldEvent.start(trove)
	HouseDoors.start(trove)
	Servers.start(trove, function()
		ring()
		ctx.notify("World event", "Another server just got one. Press the join button to go there.", 10)
	end)

	trove:Spawn(function()
		Events.load()
		while true do
			for _, look in { showStatus, showServers, scan } do
				local ok, err = pcall(look)
				if not ok then
					warn("[w_w] event alert:", err)
				end
			end
			task.wait(SCAN)
		end
	end)
end

return Alerts
end

__modules["Features/AnimationLogger/Exporter"] = function()
local Config = require("Config")
local Storage = require("Util/Storage")

local Exporter = {}

function Exporter.toText(entries)
	local lines = {}
	for _, e in ipairs(entries) do
		table.insert(
			lines,
			string.format("%s | rbxassetid://%s | %s", e.name, e.id, table.concat(e.ownerList, ", "))
		)
	end
	return table.concat(lines, "\n")
end

function Exporter.save(entries)
	local path = string.format("%s/%d_%s.txt", Config.AnimationLogger.SaveFolder, game.PlaceId, os.date("%Y%m%d_%H%M%S"))
	local ok, err = Storage.write(path, Exporter.toText(entries))
	if not ok then
		return false, err
	end

	return true, path
end

return Exporter
end

__modules["Features/AnimationLogger/HitEditor"] = function()
local HitEditor = {}

local AXES = {
	{ dir = Vector3.xAxis, color = Color3.fromRGB(255, 90, 90) },
	{ dir = Vector3.yAxis, color = Color3.fromRGB(110, 230, 110) },
	{ dir = Vector3.zAxis, color = Color3.fromRGB(100, 160, 255) }
}
local KNOB = 11
local REACH = 10
local ARROW = 0.06
local MIN_SIZE = 0.5
local MAX_SIZE = 60
local MAX_OFFSET = 60
local CIRCLE_POINTS = 28

local function tidy(n)
	return math.floor(n * 100 + 0.5) / 100
end

local function sizeOf(hit)
	return hit.shape == "Ball" and Vector3.one * hit.size[1] or Vector3.new(hit.size[1], hit.size[2], hit.size[3])
end

local function cframeOf(root, hit)
	return root * CFrame.new(hit.offset[1], hit.offset[2], hit.offset[3])
end

function HitEditor.project(view, point)
	local p = view.camera:PointToObjectSpace(point)
	if p.Z > -0.05 then
		return nil
	end

	local scale = view.size.Y / 2 / math.tan(math.rad(view.fov) / 2) / -p.Z

	return Vector2.new(view.size.X / 2 + p.X * scale, view.size.Y / 2 - p.Y * scale)
end

function HitEditor.ray(view, at)
	local tan = math.tan(math.rad(view.fov) / 2)
	local x = (at.X - view.size.X / 2) / (view.size.Y / 2) * tan
	local y = (view.size.Y / 2 - at.Y) / (view.size.Y / 2) * tan

	return view.camera.Position, view.camera:VectorToWorldSpace(Vector3.new(x, y, -1)).Unit
end

local function rayBall(origin, dir, center, radius)
	local toCenter = center - origin
	local along = toCenter:Dot(dir)
	local miss = toCenter:Dot(toCenter) - along * along
	if miss > radius * radius then
		return nil
	end

	local half = math.sqrt(radius * radius - miss)
	if along + half < 0 then
		return nil
	end

	return math.max(along - half, 0)
end

local function rayBox(origin, dir, cf, size)
	local o, d = cf:PointToObjectSpace(origin), cf:VectorToObjectSpace(dir)
	local near, far = 0, math.huge
	for _, axis in { "X", "Y", "Z" } do
		local half = size[axis] / 2
		if math.abs(d[axis]) < 1e-6 then
			if math.abs(o[axis]) > half then
				return nil
			end
		else
			local a, b = (-half - o[axis]) / d[axis], (half - o[axis]) / d[axis]
			near = math.max(near, math.min(a, b))
			far = math.min(far, math.max(a, b))
		end
	end

	return near <= far and near or nil
end

function HitEditor.hitUnder(view, at, root, hits, isShown)
	local origin, dir = HitEditor.ray(view, at)
	local best, bestAt = nil, math.huge
	for i, hit in hits do
		if isShown(i, hit) then
			local cf, size = cframeOf(root, hit), sizeOf(hit)
			local t = hit.shape == "Ball" and rayBall(origin, dir, cf.Position, size.X / 2) or nil
			if hit.shape ~= "Ball" then
				t = rayBox(origin, dir, cf, size)
			end
			if t and t < bestAt then
				best, bestAt = i, t
			end
		end
	end

	return best
end

local function knobsOf(view, root, hit, mode)
	local cf, size = cframeOf(root, hit), sizeOf(hit)
	local gap = mode == "Move" and (view.camera.Position - cf.Position).Magnitude * ARROW or 0
	local out = {}
	for axis, info in AXES do
		for _, sign in { 1, -1 } do
			local dir = cf:VectorToWorldSpace(info.dir) * sign
			local face = cf.Position + dir * (size:Dot(info.dir) / 2)
			table.insert(out, {
				axis = axis,
				sign = sign,
				color = info.color,
				face = HitEditor.project(view, face),
				at = HitEditor.project(view, face + dir * gap)
			})
		end
	end

	return out
end

function HitEditor.knobUnder(view, at, root, hit, mode)
	local best, bestGap = nil, REACH
	for _, knob in knobsOf(view, root, hit, mode) do
		local gap = knob.at and (knob.at - at).Magnitude
		if gap and gap <= bestGap then
			best, bestGap = knob, gap
		end
	end

	return best
end

local function alongAxis(point, axis, origin, dir)
	local w = point - origin
	local b = axis:Dot(dir)
	local denom = 1 - b * b
	if denom < 0.002 then
		return nil
	end

	return (b * dir:Dot(w) - axis:Dot(w)) / denom
end

function HitEditor.dragKnob(view, at, root, hit, knob, mode, snap)
	local center = cframeOf(root, hit).Position
	local axis = root:VectorToWorldSpace(AXES[knob.axis].dir)
	local start = alongAxis(center, axis, HitEditor.ray(view, at))
	local size, offset = table.clone(hit.size), table.clone(hit.offset)

	return function(to)
		local now = start and alongAxis(center, axis, HitEditor.ray(view, to))
		if not now then
			return nil
		end

		local newSize, newOffset = table.clone(size), table.clone(offset)
		local moved = math.round((now - start) / snap) * snap
		if mode == "Move" then
			newOffset[knob.axis] = math.clamp(tidy(offset[knob.axis] + moved), -MAX_OFFSET, MAX_OFFSET)
		elseif hit.shape == "Ball" then
			local d = math.clamp(tidy(size[1] + moved * knob.sign * 2), MIN_SIZE, MAX_SIZE)
			newSize = { d, d, d }
		else
			local n = math.clamp(tidy(size[knob.axis] + moved * knob.sign), MIN_SIZE, MAX_SIZE)
			newSize[knob.axis] = n
			newOffset[knob.axis] = tidy(offset[knob.axis] + (n - size[knob.axis]) * knob.sign / 2)
		end

		return newSize, newOffset
	end
end

local function facingAxis(view, root)
	local best, bestDot = nil, -1
	for _, info in AXES do
		local axis = root:VectorToWorldSpace(info.dir)
		local dot = math.abs(axis:Dot(view.camera.LookVector))
		if dot > bestDot then
			best, bestDot = axis, dot
		end
	end

	return best
end

function HitEditor.dragBody(view, at, root, hit, snap)
	local center = cframeOf(root, hit).Position
	local normal = facingAxis(view, root)
	local offset = table.clone(hit.offset)

	local function onPlane(point)
		local origin, dir = HitEditor.ray(view, point)

		return origin + dir * ((center - origin):Dot(normal) / dir:Dot(normal))
	end

	local start = onPlane(at)

	return function(to)
		local moved = root:VectorToObjectSpace(onPlane(to) - start)
		local newOffset = {}
		for i, axis in { "X", "Y", "Z" } do
			local n = offset[i] + math.round(moved[axis] / snap) * snap
			newOffset[i] = math.clamp(tidy(n), -MAX_OFFSET, MAX_OFFSET)
		end

		return table.clone(hit.size), newOffset
	end
end

function HitEditor.fitZoom(hit, fov, viewSize)
	local offset = Vector3.new(hit.offset[1], hit.offset[2], hit.offset[3])
	local reach = offset.Magnitude + sizeOf(hit).Magnitude / (hit.shape == "Ball" and math.sqrt(3) or 1) / 2
	local half = math.rad(fov) / 2
	local narrow = math.min(1, viewSize.X / math.max(viewSize.Y, 1))

	return reach / math.sin(math.atan(math.tan(half) * narrow))
end

local function outlineOf(root, hit, view)
	local cf, size = cframeOf(root, hit), sizeOf(hit)
	local lines = {}
	if hit.shape == "Ball" then
		local camera = view.camera
		local last
		for i = 0, CIRCLE_POINTS do
			local angle = i / CIRCLE_POINTS * math.pi * 2
			local point = cf.Position
				+ camera.RightVector * math.cos(angle) * size.X / 2
				+ camera.UpVector * math.sin(angle) * size.X / 2
			if last then
				table.insert(lines, { last, point })
			end
			last = point
		end

		return lines
	end

	local corners = {}
	for _, x in { -0.5, 0.5 } do
		for _, y in { -0.5, 0.5 } do
			for _, z in { -0.5, 0.5 } do
				table.insert(corners, Vector3.new(x, y, z))
			end
		end
	end
	for i, a in corners do
		for j = i + 1, #corners do
			if (a - corners[j]).Magnitude < 1.01 then
				table.insert(lines, { cf:PointToWorldSpace(a * size), cf:PointToWorldSpace(corners[j] * size) })
			end
		end
	end

	return lines
end

function HitEditor.overlay(parent)
	local lines, knobs = {}, {}
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromScale(1, 1)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.ZIndex = 3
	holder.Parent = parent

	local used = 0
	local function line(from, to, color)
		if not from or not to then
			return
		end

		used += 1
		local frame = lines[used]
		if not frame then
			frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.BorderSizePixel = 0
			frame.Parent = holder
			lines[used] = frame
		end

		local gap = to - from
		local middle = (from + to) / 2
		frame.Position = UDim2.fromOffset(middle.X, middle.Y)
		frame.Size = UDim2.fromOffset(gap.Magnitude + 1, 1)
		frame.Rotation = math.deg(math.atan2(gap.Y, gap.X))
		frame.BackgroundColor3 = color
		frame.Visible = true
	end

	local function knob(i, info, mode)
		local frame = knobs[i]
		if not frame then
			frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.Size = UDim2.fromOffset(KNOB, KNOB)
			frame.BorderSizePixel = 0
			frame.ZIndex = 2
			local corner = Instance.new("UICorner")
			corner.Parent = frame
			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.new(0, 0, 0)
			stroke.Parent = frame
			frame.Parent = holder
			knobs[i] = frame
		end

		frame.Visible = info ~= nil and info.at ~= nil
		if frame.Visible then
			frame.Position = UDim2.fromOffset(info.at.X, info.at.Y)
			frame.BackgroundColor3 = info.color
			frame.UICorner.CornerRadius = UDim.new(0, mode == "Move" and KNOB or 2)
		end
	end

	local function draw(view, root, hit, mode, color)
		used = 0
		if hit then
			for _, pair in outlineOf(root, hit, view) do
				line(HitEditor.project(view, pair[1]), HitEditor.project(view, pair[2]), color)
			end
		end

		local list = hit and knobsOf(view, root, hit, mode) or {}
		for i = 1, 6 do
			local info = list[i]
			if info and mode == "Move" then
				line(info.face, info.at, info.color)
			end
			knob(i, info, mode)
		end

		for i = used + 1, #lines do
			lines[i].Visible = false
		end
	end

	return draw
end

return HitEditor
end

__modules["Features/AnimationLogger/Logger"] = function()
local Config = require("Config")
local Storage = require("Util/Storage")
local Signal = require("Packages/Signal")
local Sources = require("Features/AutoReact/Sources")

local Logger = {
	paused = false,
	entries = {},
	count = 0,
	_order = 0,

	Added = Signal.new(),
	Updated = Signal.new(),
	Cleared = Signal.new(),
	Loaded = Signal.new(),
}

local loaded = false

local function path(id)
	return string.format("%s/%d.json", Config.AnimationLogger.SaveFolder, id or Storage.gameKey())
end

local GENERIC_NAMES = { [""] = true, Animation = true, AnimationTrack = true }

local function cleanId(raw)
	return tostring(raw):match("%d+")
end

local function names()
	local out = {}
	for id, e in pairs(Logger.entries) do
		if not e.fromGame then
			out[id] = e.name
		end
	end

	return out
end

function Logger.save()
	if loaded then
		Storage.queue(path(), 2, names)
	end
end

local function add(id, name, fromGame)
	Logger._order += 1
	local entry = {
		id = id,
		name = name or "Animation",
		owners = {},
		ownerList = {},
		plays = 0,
		order = Logger._order,
		fromGame = fromGame,
	}
	Logger.entries[id] = entry
	if not fromGame then
		Logger.count += 1
	end

	return entry
end

local function addGameAttacks()
	local rows = {}
	for id, name in Sources.attacks do
		if not Logger.entries[id] then
			table.insert(rows, { id = id, name = name })
		end
	end
	table.sort(rows, function(a, b)
		return a.name > b.name
	end)

	for _, row in rows do
		add(row.id, row.name, true)
	end
end

local function claim(entry)
	Logger._order += 1
	entry.order = Logger._order
	entry.fromGame = nil
	Logger.count += 1
end

function Logger.seed(ids)
	local added = 0
	for rawId, name in pairs(ids) do
		local id = cleanId(rawId)
		if id and id ~= "0" then
			local entry = Logger.entries[id]
			if not entry then
				add(id, type(name) == "string" and name or nil)
				added += 1
			elseif entry.fromGame then
				claim(entry)
				added += 1
			elseif type(name) == "string" and GENERIC_NAMES[entry.name] and not GENERIC_NAMES[name] then
				entry.name = name
				added += 1
			end
		end
	end
	if added > 0 then
		Logger.save()
		Logger.Loaded:Fire(added)
	end
	return added
end

function Logger.load()
	if loaded then
		return 0
	end
	loaded = true
	Sources.load()
	addGameAttacks()

	local data = Storage.readJson(path(), path(game.PlaceId))

	return data and Logger.seed(data) or 0
end

function Logger.log(rawId, name, owner)
	if Logger.paused then
		return nil, false
	end
	
	local id = cleanId(rawId)
	if not id or id == "0" then
		return nil, false
	end
	owner = owner or "?"

	local entry = Logger.entries[id]
	local isNew = entry == nil
	local changed, renamed = false, false
	if isNew then
		entry = add(id, name)
	elseif entry.fromGame then
		claim(entry)
		isNew = true
	elseif GENERIC_NAMES[entry.name] and name and not GENERIC_NAMES[name] then
		entry.name = name
		changed = true
		renamed = true
	end

	if not entry.owners[owner] then
		entry.owners[owner] = true
		table.insert(entry.ownerList, owner)
		changed = true
	end

	entry.plays += 1
	entry.lastSeen = os.clock()

	if isNew or renamed then
		Logger.save()
	end

	if isNew then
		Logger.Added:Fire(entry)
	else
		Logger.Updated:Fire(entry, changed)
	end

	return entry, isNew
end

function Logger.get(id)
	return Logger.entries[id]
end

function Logger.applyNames(lookup)
	local renamed = 0
	for id, entry in pairs(Logger.entries) do
		local name = GENERIC_NAMES[entry.name] and lookup(id)
		if name then
			entry.name = name
			renamed += 1
		end
	end
	if renamed > 0 then
		Logger.save()
		Logger.Loaded:Fire(renamed)
	end
	return renamed
end

function Logger.list(filter)
	filter = filter or {}
	local text = filter.text or ""
	local out = {}
	for _, e in pairs(Logger.entries) do
		local ok = true
		if filter.onlyOwner and not e.owners[filter.onlyOwner] then
			ok = false
		end
		if filter.group and Sources.groupOf(e.id) ~= filter.group then
			ok = false
		end

		if ok and text ~= "" then
			local hay = (e.name .. " " .. e.id .. " " .. table.concat(e.ownerList, " ")):lower()
			ok = hay:find(text, 1, true) ~= nil
		end

		if ok then
			table.insert(out, e)
		end
	end
	table.sort(out, function(a, b)
		return a.order > b.order
	end)
	return out
end

function Logger.clear()
	table.clear(Logger.entries)
	Logger.count = 0
	Logger._order = 0
	addGameAttacks()
	Logger.save()
	Logger.Cleared:Fire()
end

return Logger
end

__modules["Features/AnimationLogger/Names"] = function()
local Services = require("Util/Services")
local Signal = require("Packages/Signal")

local ReplicatedStorage = Services.ReplicatedStorage

local Names = {
	map = {},
	ready = false,
	Updated = Signal.new(),
}

local shorts = {}

local GENERIC = {
	[""] = true,
	Animation = true,
	Animations = true,
	Anims = true,
	Assets = true,
	AnimationRequests = true,
	ReplicatedStorage = true,
}

local function idOf(value)
	if type(value) ~= "string" then
		return nil
	end

	return value:match("rbxassetid://(%d+)") or value:match("[?&]id=(%d+)") or value:match("^(%d%d%d%d%d+)$")
end

local function folderName(inst)
	local parent = inst.Parent
	if
		not parent
		or parent.Parent == game
		or GENERIC[parent.Name]
		or parent:IsA("Humanoid")
		or parent:IsA("AnimationController")
	then
		return nil
	end

	return parent.Name
end

local function put(id, full, short)
	if not id then
		return false
	end

	local old = Names.map[id]
	if not old then
		Names.map[id] = full
		shorts[id] = short

		return true
	end

	if old ~= full and old ~= short and shorts[id] == short then
		Names.map[id] = short

		return true
	end

	return false
end

function Names.add(inst)
	local folder = folderName(inst)
	local short = not GENERIC[inst.Name] and inst.Name or folder
	if not short then
		return false
	end

	local full = folder and short ~= folder and (folder .. " / " .. short) or short
	local added = put(idOf(inst.AnimationId), full, short)
	for _, value in inst:GetAttributes() do
		added = put(idOf(value), full, short) or added
	end

	return added
end

Names.idOf = idOf

function Names.get(id)
	return Names.map[id]
end

function Names.start(trove)
	trove:Connect(ReplicatedStorage.DescendantAdded, function(inst)
		if inst:IsA("Animation") and Names.add(inst) and Names.ready then
			Names.Updated:Fire()
		end
	end)

	trove:Spawn(function()
		for i, inst in ipairs(ReplicatedStorage:GetDescendants()) do
			if inst:IsA("Animation") then
				Names.add(inst)
			end

			if i % 4000 == 0 then
				task.wait()
			end
		end

		Names.ready = true
		Names.Updated:Fire()
	end)
end

return Names
end

__modules["Features/AnimationLogger/Preview"] = function()
local Services = require("Util/Services")

local LocalPlayer = Services.Players.LocalPlayer

local Preview = {}

local current, currentAnimation

function Preview.stop()
	if current then
		pcall(current.Stop, current)
		pcall(current.Destroy, current)
		current = nil
	end
	if currentAnimation then
		currentAnimation:Destroy()
		currentAnimation = nil
	end
end

function Preview.play(id)
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false, "No character"
	end
	local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid

	Preview.stop()

	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. id
	local ok, track = pcall(animator.LoadAnimation, animator, animation)
	if not ok or not track then
		animation:Destroy()
		return false, "Could not load (it may be owned by another game/group)"
	end

	current, currentAnimation = track, animation
	track:Play()

	return true
end

return Preview
end

__modules["Features/AnimationLogger/PreviewWindow"] = function()
local Services = require("Util/Services")
local Trove = require("Packages/Trove")
local Rig = require("Features/AnimationLogger/Rig")
local HitEditor = require("Features/AnimationLogger/HitEditor")
local Logger = require("Features/AnimationLogger/Logger")
local Reactions = require("Features/AutoReact/Reactions")
local GameMoves = require("Features/AutoReact/GameMoves")
local Sources = require("Features/AutoReact/Sources")
local Motion = require("Features/AutoReact/Motion")

local UserInputService = Services.UserInputService
local RunService = Services.RunService
local ContextActionService = Services.ContextActionService
local GuiService = Services.GuiService

local PreviewWindow = {}

local DEFAULT_THEME = {
	FontColor = Color3.fromRGB(205, 205, 205),
	MainColor = Color3.fromRGB(31, 31, 31),
	BackgroundColor = Color3.fromRGB(23, 23, 23),
	WindowColor = Color3.fromRGB(17, 17, 17),
	WindowBorder = Color3.fromRGB(60, 60, 60),
	AccentColor = Color3.fromRGB(150, 200, 60),
	OutlineColor = Color3.fromRGB(48, 48, 48),
	DisabledTextColor = Color3.fromRGB(144, 144, 144),
	RiskColor = Color3.fromRGB(255, 50, 50),
	Black = Color3.new(0, 0, 0),
}
local THEME_KEYS = {
	FontColor = "Text",
	MainColor = "ControlTop",
	BackgroundColor = "Groupbox",
	WindowColor = "Background",
	WindowBorder = "WindowBorderLight",
	AccentColor = "Accent",
	OutlineColor = "BorderLight",
	DisabledTextColor = "TextDim",
	Black = "Outline",
}
local ACTION_COLORS = {
	Dash = Color3.fromRGB(90, 220, 120),
}

local SPEEDS = { 0.25, 0.5, 1, 1.5, 2 }
local MAX_LIST_ITEMS = 200
local LIST_WIDTH = 180
local MARKER_WIDTH = 190
local START_SIZE = Vector2.new(760, 540)
local MIN_SIZE = Vector2.new(660, 490)
local MAX_SIZE = Vector2.new(1600, 1000)
local HIT_STEPS = { 0.1, 0.25, 0.5, 1 }
local HIT_FIELDS = {
	{ "Size X", "size", 1 },
	{ "Size Y", "size", 2 },
	{ "Size Z", "size", 3 },
	{ "Offset X", "offset", 1 },
	{ "Offset Y", "offset", 2 },
	{ "Offset Z", "offset", 3 },
}
local DEFAULT_HIT = { size = { 5, 5, 6 }, offset = { 0, 0, -3.5 }, shape = "Block" }
local PRESETS = {
	{ name = "Short swing", hit = DEFAULT_HIT },
	{ name = "Long swing", hit = { size = { 6, 6, 10 }, offset = { 0, 0, -5.5 }, shape = "Block" } },
	{ name = "Wide swing", hit = { size = { 10, 5, 7 }, offset = { 0, 0, -4 }, shape = "Block" } },
	{ name = "Component size", hit = { size = { 12, 12, 12 }, offset = { 0, 0, -6 }, shape = "Ball" } },
	{ name = "All around them", hit = { size = { 16, 16, 16 }, offset = { 0, 0, 0 }, shape = "Ball" } }
}
local FILTERS = {
	{ "All", "Combat", "NPC" },
	{ "Components", "Guess" },
	{ "Parry", "Dash", "None" }
}
local FILTER_GROUPS = {
	Combat = "Combat swings",
	Components = "Components",
	NPC = "NPC attacks"
}
local HIT_COLOR = Color3.fromRGB(255, 60, 60)
local GAME_HIT_COLOR = Color3.fromRGB(255, 170, 50)
local BLOCK_CAMERA_ACTION = "w_wPreviewBlockCamera"
local MENU_WIDTH = 176
local MENU_ROW = 18
local TICK_REACH = 7
local SNAP_REACH = 5
local CLICK_REACH = 4
local DOUBLE_CLICK = 0.35
local NUDGE = 0.01
local MAX_ZOOM = 70
local FOV = 40
local EDIT_KEYS_ACTION = "w_wPreviewEditKeys"

local library
local gui
local ui = {}
local themed = {}
local uiTrove = Trove.new()
local state = {
	finished = false,
	entry = nil,
	rigKind = "Me",
	rig = nil,
	track = nil,
	playing = true,
	looped = true,
	speedIndex = 3,
	yaw = math.pi,
	pitch = 0.15,
	zoom = 8,
	defaultZoom = 8,
	height = 0,
	search = "",
	listFilter = "All",
	listDirty = true,
	markersDirty = true,
	lastListRefresh = 0,
	lastThemeCheck = 0,
	themeKey = "",
	cameraBlocked = false,
	keysBound = false,
	action = "Parry",
	markerIndex = nil,
	result = nil,
	confirmClear = 0,
	page = "Markers",
	hitIndex = nil,
	hitStepIndex = 3,
	showAllHits = true,
	hitMode = "Move",
	hitsDirty = true,
	tickDrag = nil,
	draft = nil,
	lastClick = 0,
	lastClickX = 0,
}

local function senseTheme()
	return library and library.Theme
end

local function color(key)
	local t = senseTheme()
	local mapped = t and THEME_KEYS[key] and t[THEME_KEYS[key]]
	if typeof(mapped) == "Color3" then
		return mapped
	end
	return DEFAULT_THEME[key]
end

local function font(bold)
	local t = senseTheme()
	local face = t and (bold and t.FontBold or t.Font)
	if typeof(face) == "Font" then
		return face
	end
	return Font.fromName("Arimo", bold and Enum.FontWeight.Bold or Enum.FontWeight.Regular)
end

local function theme(inst, props)
	themed[inst] = props
	for prop, key in pairs(props) do
		inst[prop] = color(key)
	end
	return inst
end

local function applyTheme()
	for inst, props in pairs(themed) do
		if inst.Parent then
			for prop, key in pairs(props) do
				inst[prop] = color(key)
			end
		else
			themed[inst] = nil
		end
	end
end

local function themeKey()
	local parts = {}
	for key in pairs(DEFAULT_THEME) do
		table.insert(parts, key .. tostring(color(key)))
	end
	table.sort(parts)
	return table.concat(parts)
end

local function new(class, props, children)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	return inst
end

local layoutOrder = 0
local function nextOrder()
	layoutOrder += 1
	return layoutOrder
end

local function label(props)
	local colorKey = props.ColorKey or "FontColor"
	props.ColorKey = nil
	local l = new("TextLabel", {
		LayoutOrder = nextOrder(),
		BackgroundTransparency = 1,
		FontFace = font(),
		TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	for k, v in pairs(props) do
		l[k] = v
	end
	theme(l, { TextColor3 = colorKey })
	return l
end

local function highlight(outer, idleKey)
	uiTrove:Connect(outer.MouseEnter, function()
		outer.BorderColor3 = color("AccentColor")
	end)
	uiTrove:Connect(outer.MouseLeave, function()
		outer.BorderColor3 = color(idleKey or "Black")
	end)
end

local function button(parent, text, size)
	local outer = new("TextButton", {
		Size = size or UDim2.new(1, 0, 0, 20),
		LayoutOrder = nextOrder(),
		BorderSizePixel = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = parent,
	})
	theme(outer, { BackgroundColor3 = "Black", BorderColor3 = "Black" })
	local inner = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = outer,
	}, {
		new("UIGradient", {
			Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(212, 212, 212)),
			Rotation = 90,
		}),
	})
	theme(inner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
	local text_ = label({
		Size = UDim2.fromScale(1, 1),
		Text = text,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = inner,
	})
	highlight(outer)
	return outer, text_
end

local function groupbox(parent, title, position, size)
	local outer = new("Frame", {
		Position = position,
		Size = size,
		BorderSizePixel = 1,
		Parent = parent,
	})
	theme(outer, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "Black" })
	local inner = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = outer,
	})
	theme(inner, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
	label({
		Size = UDim2.new(1, -8, 0, 18),
		Position = UDim2.fromOffset(6, 2),
		Text = title,
		FontFace = font(true),
		Parent = inner,
	})
	return new("Frame", {
		Size = UDim2.new(1, -8, 1, -26),
		Position = UDim2.fromOffset(4, 22),
		BackgroundTransparency = 1,
		Parent = inner,
	})
end

local function row(parent, position)
	return new("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		Position = position,
		BackgroundTransparency = 1,
		Parent = parent,
	}, {
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
end

local function setStatus(text, isError)
	local key = isError and "RiskColor" or "DisabledTextColor"
	ui.status.Text = text or ""
	themed[ui.status] = { TextColor3 = key }
	ui.status.TextColor3 = color(key)
end

local function speed()
	return SPEEDS[state.speedIndex]
end

local function applySpeed()
	if state.track then
		state.track:AdjustSpeed(state.playing and speed() or 0)
	end
	ui.speed.Text = string.format("%gx", speed())
	ui.playLabel.Text = state.playing and "Pause" or "Play"
end

local function stopTrack()
	local track, animation = state.track, state.animation
	state.track, state.animation = nil, nil
	uiTrove:Set("track", nil)
	if track then
		pcall(track.Stop, track, 0)
		pcall(track.Destroy, track)
	end
	if animation then
		animation:Destroy()
	end
end

local function loadTrack(animator)
	stopTrack()

	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. state.entry.id
	local ok, track = pcall(animator.LoadAnimation, animator, animation)
	if not ok or not track then
		animation:Destroy()
		setStatus("Couldn't load this animation (it may belong to another game/group).", true)
		return
	end

	track.Looped = state.looped
	uiTrove:Set("track", track.Stopped:Connect(function()
		if state.track == track and not track.Looped and not track.IsPlaying then
			state.finished = true
			state.playing = false
			applySpeed()
		end
	end))
	track:Play(0)
	state.track, state.animation = track, animation
	state.finished = false
	state.markersDirty = true
	state.hitsDirty = true
	applySpeed()
end

local function resetCamera()
	state.yaw, state.pitch, state.zoom = math.pi, 0.15, state.defaultZoom
end

local function rebuildRig()
	stopTrack()
	if state.rig then
		state.rig:Destroy()
		state.rig = nil
	end

	if not state.entry then
		return
	end
	setStatus("")

	local owner = state.entry.ownerList[1]
	local rig, animator = Rig.build(Rig.findSource(state.rigKind, owner))
	if not rig then
		setStatus(animator, true)
		return
	end

	rig.Parent = ui.world
	state.rig = rig

	local size = rig:GetExtentsSize()
	state.height = 0
	state.defaultZoom = math.max(size.Y, size.X) * 1.6 + 2
	resetCamera()

	loadTrack(animator)
end

local function escape(text)
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function setRowSelected(r, selected)
	r.selected = selected
	local border = selected and "AccentColor" or "OutlineColor"
	local text = selected and "AccentColor" or "FontColor"
	themed[r.button] = { BackgroundColor3 = "MainColor", BorderColor3 = border }
	themed[r.text] = { TextColor3 = text }
	r.button.BorderColor3 = color(border)
	r.text.TextColor3 = color(text)
end

local function listRow(list, rows, i, height, onClick)
	local r = rows[i]
	if r then
		return r
	end

	local outer = new("TextButton", {
		Size = UDim2.new(1, -5, 0, height),
		BorderSizePixel = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = list,
	})
	theme(outer, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
	local text = label({
		Size = UDim2.new(1, -10, 1, 0),
		Position = UDim2.fromOffset(5, 0),
		RichText = true,
		Parent = outer,
	})
	r = { button = outer, text = text, selected = false }
	uiTrove:Connect(outer.MouseEnter, function()
		outer.BorderColor3 = color("AccentColor")
	end)
	uiTrove:Connect(outer.MouseLeave, function()
		outer.BorderColor3 = color(r.selected and "AccentColor" or "OutlineColor")
	end)
	uiTrove:Connect(outer.MouseButton1Click, function()
		onClick(r)
	end)
	rows[i] = r
	return r
end

local function scrollList(parent, position, size)
	local list = new("ScrollingFrame", {
		Position = position,
		Size = size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = parent,
	}, {
		new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIPadding", { PaddingTop = UDim.new(0, 1), PaddingLeft = UDim.new(0, 1) }),
	})
	theme(list, { ScrollBarImageColor3 = "AccentColor" })
	return list
end

local function matchesFilter(id)
	local filter = state.listFilter
	if filter == "All" then
		return true
	elseif FILTER_GROUPS[filter] then
		return Sources.groupOf(id) == FILTER_GROUPS[filter]
	elseif filter == "Guess" then
		local r = Reactions.get(id)
		return r ~= nil and r.suggested == true
	end

	local markers = Reactions.markers(id)
	if filter == "None" then
		return #markers == 0 and GameMoves.reaction(id) == nil
	end
	for _, m in ipairs(markers) do
		if m.action == filter then
			return true
		end
	end

	return false
end

local function refreshList()
	state.listDirty = false
	state.lastListRefresh = os.clock()

	local list = Logger.list({ text = state.search })
	if state.listFilter ~= "All" then
		local kept = {}
		for _, entry in ipairs(list) do
			if matchesFilter(entry.id) then
				table.insert(kept, entry)
			end
		end
		list = kept
	end
	local selectedId = state.entry and state.entry.id
	local count = math.min(#list, MAX_LIST_ITEMS)
	local sub = color("DisabledTextColor"):ToHex()
	local accent = color("AccentColor"):ToHex()

	for i = 1, count do
		local entry = list[i]
		local r = listRow(ui.list, ui.rows, i, 32, function(r)
			local e = r.id and Logger.get(r.id)
			if e then
				PreviewWindow.show(e)
			end
		end)
		r.id = entry.id
		r.button.LayoutOrder = i
		r.button.Visible = true
		local tag = ""
		local saved = Reactions.get(entry.id)
		if saved and saved.suggested then
			tag = string.format(' <font color="#%s">○</font>', accent)
		elseif Reactions.has(entry.id) then
			tag = string.format(' <font color="#%s">●</font>', accent)
		elseif GameMoves.reaction(entry.id) then
			tag = string.format(' <font color="#%s">●</font>', GAME_HIT_COLOR:ToHex())
		end
		r.text.Text = string.format(
			'%s%s\n<font size="12" color="#%s">%s</font>',
			escape(entry.name),
			tag,
			sub,
			entry.id
		)
		setRowSelected(r, entry.id == selectedId)
	end
	for i = count + 1, #ui.rows do
		ui.rows[i].button.Visible = false
	end

	ui.empty.Visible = count == 0
	ui.empty.Text = Logger.count == 0 and "No animations logged yet." or "No matches."
end

local function currentMarkers()
	return state.entry and Reactions.markers(state.entry.id) or {}
end

local function markerColor(action)
	return ACTION_COLORS[action] or color("AccentColor")
end

local function updateMarkerControls()
	for action, text in ui.actionLabels do
		local picked = action == state.action
		themed[text] = not picked and { TextColor3 = "DisabledTextColor" } or nil
		text.TextColor3 = picked and markerColor(action) or color("DisabledTextColor")
	end
end

local function tickTime(kind, index, t)
	local drag = state.tickDrag
	if drag and drag.kind == kind and drag.index == index then
		return drag.t
	end

	return t
end

local function refreshTicks(markers)
	local track = state.track
	local length = track and track.Length or 0
	for i, m in ipairs(markers) do
		local tick = ui.ticks[i]
		if not tick then
			tick = {
				line = new("Frame", {
					AnchorPoint = Vector2.new(0.5, 0),
					BorderSizePixel = 0,
					ZIndex = 4,
					Parent = ui.timelineInner,
				}),
				knob = new("Frame", {
					AnchorPoint = Vector2.new(0.5, 0),
					BorderColor3 = Color3.new(0, 0, 0),
					BorderSizePixel = 1,
					ZIndex = 5,
					Parent = ui.timelineInner,
				}),
			}
			ui.ticks[i] = tick
		end
		local visible = length > 0
		local x = visible and math.clamp(tickTime("marker", i, m.t) / length, 0, 1) or 0
		local selected = i == state.markerIndex
		local c = markerColor(m.action)
		tick.line.Visible = visible
		tick.line.BackgroundColor3 = selected and color("FontColor") or c
		tick.line.Position = UDim2.fromScale(x, 0)
		tick.line.Size = UDim2.new(0, selected and 2 or 1, 1, 0)
		tick.knob.Visible = visible
		tick.knob.BackgroundColor3 = c
		tick.knob.BorderColor3 = selected and color("FontColor") or Color3.new(0, 0, 0)
		tick.knob.Position = UDim2.new(x, 0, 0, 1)
		tick.knob.Size = UDim2.fromOffset(7, 9)
	end
	for i = #markers + 1, #ui.ticks do
		ui.ticks[i].line.Visible = false
		ui.ticks[i].knob.Visible = false
	end

	local r = state.entry and Reactions.get(state.entry.id)
	local swing = length > 0 and r and r.swing or nil
	ui.swingBand.Visible = swing ~= nil
	if swing then
		local from = math.clamp(swing[1] / length, 0, 1)
		local to = math.clamp(swing[3] / length, from, 1)
		ui.swingBand.Position = UDim2.fromScale(from, 1)
		ui.swingBand.Size = UDim2.new(to - from, 2, 1, 0)
	end

	local samples = r and r.samples or {}
	for i, t in ipairs(samples) do
		local tick = ui.sampleTicks[i]
		if not tick then
			tick = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Size = UDim2.new(0, 2, 0.35, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = ui.timelineInner,
			})
			ui.sampleTicks[i] = tick
		end
		tick.Visible = length > 0
		tick.Position = UDim2.fromScale(length > 0 and math.clamp(t / length, 0, 1) or 0, 0)
	end
	for i = #samples + 1, #ui.sampleTicks do
		ui.sampleTicks[i].Visible = false
	end
end

local function lateBy(markers, landed)
	local worst = 0
	for _, m in ipairs(markers) do
		if m.action == "Parry" then
			worst = math.max(worst, m.t - landed)
		end
	end

	return worst > 0.03 and worst or nil
end

local function refreshMarkers()
	state.markersDirty = false
	local markers = currentMarkers()
	if state.markerIndex and not markers[state.markerIndex] then
		state.markerIndex = nil
	end

	for i, m in ipairs(markers) do
		local r = listRow(ui.markerList, ui.markerRows, i, 20, function(r)
			PreviewWindow.selectMarker(r.index)
		end)
		r.index = i
		r.button.LayoutOrder = i
		r.button.Visible = true
		r.text.Text = string.format(
			'%d. <font color="#%s">%s</font> %.2fs',
			i,
			markerColor(m.action):ToHex(),
			m.action,
			tickTime("marker", i, m.t)
		)
		setRowSelected(r, i == state.markerIndex)
	end
	for i = #markers + 1, #ui.markerRows do
		ui.markerRows[i].button.Visible = false
	end

	local r = state.entry and Reactions.get(state.entry.id)
	local ignored = r ~= nil and r.ignored == true
	ui.ignoreLabel.Text = ignored and "Ignore: on" or "Ignore: off"
	themed[ui.ignoreLabel] = { TextColor3 = ignored and "RiskColor" or "FontColor" }
	ui.ignoreLabel.TextColor3 = color(ignored and "RiskColor" or "FontColor")
	if not state.entry then
		ui.markerInfo.Text = "Pick an animation first."
	elseif ignored then
		ui.markerInfo.Text = "Ignored: never reacted to."
	elseif #markers == 0 then
		ui.markerInfo.Text = "Press + Parry, or double-click the timeline."
	elseif r and r.suggested then
		local landed = Reactions.hitTime(r)
		if landed then
			ui.markerInfo.Text = string.format("Motion guess. %d hit(s) so far, at %.2fs.", #r.samples, landed)
		else
			ui.markerInfo.Text = string.format("Motion guess. %d matching hits replace it.", Reactions.hitsNeeded)
		end
	elseif r and r.learned and Reactions.confirmed(r) then
		ui.markerInfo.Text = string.format("Learned: %d of %d hits landed at %.2fs.", r.agree or 0, #r.samples, markers[1].t)
	elseif r and r.learned then
		ui.markerInfo.Text = string.format("Learned from %d hit(s). Reacts once %d hits match.", #r.samples, Reactions.hitsNeeded)
	else
		local landed = Reactions.hitTime(r)
		local late = landed and lateBy(markers, landed)
		if late then
			ui.markerInfo.Text = string.format("Hits land at %.2fs, this parry is %d ms later, so it will be late.", landed, math.floor(late * 1000 + 0.5))
		else
			ui.markerInfo.Text = string.format("%d marker(s).", #markers)
		end
	end

	refreshTicks(markers)
end

local function currentHits()
	return state.entry and Reactions.hits(state.entry.id) or {}
end

local function gameHits()
	if not state.entry or #currentHits() > 0 then
		return nil
	end
	local r = GameMoves.reaction(state.entry.id)

	return r and r.hits
end

local function shownHits()
	return gameHits() or currentHits()
end

local function adoptGameHits()
	local hits = gameHits()
	if not hits then
		return false
	end
	for _, h in ipairs(hits) do
		Reactions.addManualHit(state.entry.id, h.t, h.size, h.offset, h.shape)
	end
	setStatus("Copied the game hitbox, it's yours to edit now.")

	return true
end

local function hitSize(h)
	if h.shape == "Ball" then
		return string.format("ball %g", h.size[1])
	end

	return string.format("%gx%gx%g", h.size[1], h.size[2], h.size[3])
end

local function refreshHitTicks(hits, game)
	local track = state.track
	local length = track and track.Length or 0
	for i, h in ipairs(hits) do
		local tick = ui.hitTicks[i]
		if not tick then
			tick = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				BorderColor3 = Color3.new(0, 0, 0),
				BorderSizePixel = 1,
				ZIndex = 5,
				Parent = ui.timelineInner,
			})
			ui.hitTicks[i] = tick
		end
		local selected = state.page == "Hitboxes" and i == state.hitIndex
		local x = length > 0 and math.clamp(tickTime("hit", i, h.t) / length, 0, 1) or 0
		tick.Visible = length > 0
		tick.BackgroundColor3 = game and GAME_HIT_COLOR or HIT_COLOR
		tick.BorderColor3 = selected and color("FontColor") or Color3.new(0, 0, 0)
		tick.Position = UDim2.new(x, 0, 1, -1)
		tick.Size = UDim2.fromOffset(9, 7)
	end
	for i = #hits + 1, #ui.hitTicks do
		ui.hitTicks[i].Visible = false
	end
end

local function hitStep()
	return HIT_STEPS[state.hitStepIndex]
end

local function drawn(i, h)
	local draft = state.draft
	if draft and draft.index == i then
		return { t = h.t, shape = h.shape, size = draft.size, offset = draft.offset }
	end

	return h
end

local function refreshHits()
	state.hitsDirty = false
	local game = gameHits()
	local hits = game or currentHits()
	if state.hitIndex and not hits[state.hitIndex] then
		state.hitIndex = nil
	end

	for i, h in ipairs(hits) do
		local r = listRow(ui.hitList, ui.hitRows, i, 20, function(r)
			PreviewWindow.selectHit(r.index)
		end)
		r.index = i
		r.button.LayoutOrder = i
		r.button.Visible = true
		r.text.Text = string.format(
			'%d. <font color="#%s">%.2fs</font> %s%s',
			i,
			(game and GAME_HIT_COLOR or HIT_COLOR):ToHex(),
			tickTime("hit", i, h.t),
			hitSize(drawn(i, h)),
			game and " game" or (h.manual and "" or " rec")
		)
		setRowSelected(r, i == state.hitIndex)
	end
	for i = #hits + 1, #ui.hitRows do
		ui.hitRows[i].button.Visible = false
	end

	local h = state.hitIndex and hits[state.hitIndex]
	local source = h and drawn(state.hitIndex, h) or DEFAULT_HIT
	local textKey = h and "FontColor" or "DisabledTextColor"
	for _, f in ipairs(ui.hitFields) do
		if not f.value:IsFocused() then
			f.value.Text = string.format("%.2f", source[f.key][f.axis])
		end
		themed[f.value] = { TextColor3 = textKey }
		f.value.TextColor3 = color(textKey)
	end
	ui.hitStepLabel.Text = string.format("Snap: %g", hitStep())
	ui.hitModeLabel.Text = state.hitMode == "Move" and "Handles: move" or "Handles: resize"
	ui.shapeLabel.Text = source.shape == "Ball" and "Shape: ball" or "Shape: box"
	ui.showAllLabel.Text = state.showAllHits and "Show all: on" or "Show all: off"

	if not state.entry then
		ui.hitInfo.Text = "Pick an animation first."
	elseif game then
		ui.hitInfo.Text = h and "Game hitbox, editing copies it." or "Game hitbox. Select it to edit."
	elseif not h then
		ui.hitInfo.Text = #hits == 0 and "Press + Hitbox to add one." or "Click a hitbox to edit it."
	else
		ui.hitInfo.Text = string.format("Hitbox %d at %.2fs.", state.hitIndex, tickTime("hit", state.hitIndex, h.t))
	end

	refreshHitTicks(hits, game ~= nil)
end

local function pauseAt(t)
	local track = state.track
	if not track or track.Length <= 0 then
		return
	end
	if not track.IsPlaying then
		track:Play(0)
		state.finished = false
	end
	track.TimePosition = math.clamp(t, 0, track.Length)
	state.playing = false
	applySpeed()
end

local function refreshResults()
	local r = state.entry and Reactions.get(state.entry.id)
	local history = r and r.history or {}
	local shown = state.result and table.find(history, state.result) and state.result

	for i = 1, #history do
		local index = #history - i + 1
		local e = history[index]
		local row = listRow(ui.resultList, ui.resultRows, i, 20, function(row)
			PreviewWindow.selectResult(row.index)
		end)
		row.index = index
		row.button.LayoutOrder = i
		row.button.Visible = true
		local text = Reactions.resultText(e)
		if e.kind == "hit" then
			text = string.format('<font color="#%s">%s</font>', color("RiskColor"):ToHex(), text)
		end
		row.text.Text = text
		setRowSelected(row, e == shown)
	end
	for i = #history + 1, #ui.resultRows do
		ui.resultRows[i].button.Visible = false
	end

	if shown then
		ui.resultInfo.Text = Reactions.resultDetail(shown, r)
	elseif #history > 0 then
		ui.resultInfo.Text = "Click one to see that moment."
	elseif state.entry then
		ui.resultInfo.Text = "Nothing yet. Parries, blocks and hits show up here."
	else
		ui.resultInfo.Text = "Pick an animation first."
	end
end

function PreviewWindow.selectResult(index)
	local r = state.entry and Reactions.get(state.entry.id)
	local e = r and r.history and r.history[index]
	if not e then
		return
	end
	state.result = e
	state.markersDirty = true
	if e.t then
		pauseAt(e.t)
	end
end

function PreviewWindow.selectMarker(index)
	local m = currentMarkers()[index]
	if not m then
		return
	end
	state.markerIndex = index
	state.action = m.action
	updateMarkerControls()
	pauseAt(m.t)
	state.markersDirty = true
end

local function fitHit(h)
	local needed = HitEditor.fitZoom(h, FOV, ui.viewport.AbsoluteSize)
	state.zoom = math.clamp(math.max(state.zoom, needed), 2, MAX_ZOOM)
end

function PreviewWindow.selectHit(index)
	local h = shownHits()[index]
	if not h then
		return
	end
	state.hitIndex = index
	pauseAt(h.t)
	fitHit(h)
	state.hitsDirty = true
end

local function editHit(fields)
	if state.entry and state.hitIndex then
		adoptGameHits()
		state.hitIndex = Reactions.updateHit(state.entry.id, state.hitIndex, fields)
	end
end

local function deleteHit()
	if not state.entry or not state.hitIndex then
		return
	end
	if gameHits() then
		setStatus("Game hitboxes come from the move data, copy one to change it.", true)
		return
	end
	Reactions.removeHit(state.entry.id, state.hitIndex)
	state.hitIndex = nil
end

local function addHit(t, preset)
	local from = preset or shownHits()[state.hitIndex or 0] or DEFAULT_HIT
	adoptGameHits()
	state.hitIndex = Reactions.addManualHit(state.entry.id, t, from.size, from.offset, from.shape)
	fitHit(from)
end

local function editSelected(fields)
	if state.entry and state.markerIndex then
		state.markerIndex = Reactions.updateMarker(state.entry.id, state.markerIndex, fields)
	end
end

local function deleteMarker()
	if state.entry and state.markerIndex then
		Reactions.removeMarker(state.entry.id, state.markerIndex)
		state.markerIndex = nil
	end
end

local function selectedItem()
	if state.page == "Results" then
		return nil
	end
	if state.page == "Hitboxes" then
		return state.hitIndex and shownHits()[state.hitIndex]
	end

	return state.markerIndex and currentMarkers()[state.markerIndex]
end

local function moveSelected(t)
	t = math.max(0, math.floor(t * 100 + 0.5) / 100)
	if state.page == "Hitboxes" then
		editHit({ t = t })
	else
		editSelected({ t = t })
	end
	pauseAt(t)
end

local function nudgeSelected(amount)
	local item = selectedItem()
	if item then
		moveSelected(item.t + amount)
	end
end

local function deleteSelected()
	if state.page == "Hitboxes" then
		deleteHit()
	else
		deleteMarker()
	end
end

local function sink()
	return Enum.ContextActionResult.Sink
end

local function pressed(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function mouse()
	return UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
end

local function follow(step, finish, button)
	local last = mouse()
	step(last)

	local drag = Trove.new()
	drag:Connect(RunService.RenderStepped, function()
		local at = mouse()
		if at ~= last then
			last = at
			step(at)
		end
	end)
	drag:Connect(UserInputService.InputEnded, function(input)
		local kind = input.UserInputType
		if kind == (button or Enum.UserInputType.MouseButton1) or kind == Enum.UserInputType.Touch then
			uiTrove:Set("pointer", nil)
			if finish then
				finish(last)
			end
		end
	end)
	uiTrove:Set("pointer", drag)
end

local function inside(object, point)
	local pos, size = object.AbsolutePosition, object.AbsoluteSize
	return point.X >= pos.X and point.X <= pos.X + size.X and point.Y >= pos.Y and point.Y <= pos.Y + size.Y
end

local function timelineTime(x)
	local track = state.track
	if not track or track.Length <= 0 then
		return nil
	end
	local frac = math.clamp((x - ui.timeline.AbsolutePosition.X) / ui.timeline.AbsoluteSize.X, 0, 1)
	return frac * track.Length
end

local function nearestTick(list, x)
	local length = state.track.Length
	local left, width = ui.timeline.AbsolutePosition.X, ui.timeline.AbsoluteSize.X
	local best, bestGap = nil, TICK_REACH
	for i, item in ipairs(list) do
		local gap = math.abs(left + math.clamp(item.t / length, 0, 1) * width - x)
		if gap <= bestGap then
			best, bestGap = i, gap
		end
	end
	return best
end

local function closeMenu()
	uiTrove:Set("menu", nil)
end

local function menuText(parent, item)
	local dot = item.dot and string.format('<font color="#%s">●</font>', item.dot:ToHex()) or '<font transparency="1">●</font>'
	return new("TextLabel", {
		Size = UDim2.new(1, -12, 1, 0),
		Position = UDim2.fromOffset(6, 0),
		BackgroundTransparency = 1,
		FontFace = font(item.header ~= nil),
		TextSize = 12,
		TextColor3 = item.color or color(item.header and "DisabledTextColor" or "FontColor"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		RichText = true,
		Text = dot .. "  " .. (item.text or item.header),
		Parent = parent,
	})
end

local function menuButton(menu, parent, props, item, run)
	local b = new("TextButton", {
		BackgroundColor3 = color("OutlineColor"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = parent,
	})
	for k, v in pairs(props) do
		b[k] = v
	end
	menuText(b, item)
	menu:Connect(b.MouseEnter, function()
		b.BackgroundTransparency = 0
	end)
	menu:Connect(b.MouseLeave, function()
		b.BackgroundTransparency = 1
	end)
	menu:Connect(b.MouseButton1Click, run)
	return b
end

local function openMenu(point, items)
	local menu = Trove.new()
	local height = 8
	for _, item in ipairs(items) do
		height += item.separator and 7 or MENU_ROW
	end
	local area = gui.AbsoluteSize
	local spot = point - gui.AbsolutePosition
	local outer = menu:Add(new("Frame", {
		Position = UDim2.fromOffset(
			math.round(math.clamp(spot.X, 0, math.max(0, area.X - MENU_WIDTH))),
			math.round(math.clamp(spot.Y, 0, math.max(0, area.Y - height)))
		),
		Size = UDim2.fromOffset(MENU_WIDTH, height),
		BackgroundColor3 = color("Black"),
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 50,
	}))
	local inner = new("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundColor3 = color("WindowColor"),
		BorderColor3 = color("WindowBorder"),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Active = true,
		Parent = outer,
	}, {
		new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIPadding", {
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2),
		}),
	})

	for i, item in ipairs(items) do
		if item.separator then
			new("Frame", {
				Size = UDim2.new(1, 0, 0, 7),
				BackgroundTransparency = 1,
				LayoutOrder = i,
				Parent = inner,
			}, {
				new("Frame", {
					Position = UDim2.fromOffset(4, 3),
					Size = UDim2.new(1, -8, 0, 1),
					BackgroundColor3 = color("OutlineColor"),
					BorderSizePixel = 0,
				}),
			})
		elseif item.header then
			menuText(new("Frame", {
				Size = UDim2.new(1, 0, 0, MENU_ROW),
				BackgroundTransparency = 1,
				LayoutOrder = i,
				Parent = inner,
			}), item)
		else
			menuButton(menu, inner, { Size = UDim2.new(1, 0, 0, MENU_ROW), LayoutOrder = i }, item, function()
				item.run()
				closeMenu()
			end)
		end
	end

	menu:Connect(UserInputService.InputBegan, function(input)
		if input.KeyCode == Enum.KeyCode.Escape then
			closeMenu()
			return
		end
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.MouseButton2 and kind ~= Enum.UserInputType.Touch then
			return
		end
		local at = Vector2.new(input.Position.X, input.Position.Y)
		if inside(outer, at) or (kind == Enum.UserInputType.MouseButton2 and inside(ui.timeline, at)) then
			return
		end
		closeMenu()
	end)
	menu:Add(function()
		ui.menu = nil
	end)

	outer.Parent = gui
	ui.menu = outer
	uiTrove:Set("menu", menu)
end

local function noAnimation()
	if state.entry and state.track then
		return false
	end
	setStatus("Pick an animation first.", true)

	return true
end

local function addHitAt(t, preset)
	if noAnimation() then
		return
	end

	pauseAt(t)
	addHit(t, preset)
	ui.setPage("Hitboxes")
	setStatus(string.format("Added a hitbox at %.2fs. Drag it to move it.", t))
end

local function addMarkerAt(t, action)
	if noAnimation() then
		return
	end

	pauseAt(t)
	state.action = action
	updateMarkerControls()
	state.markerIndex = Reactions.addMarker(state.entry.id, t, action)
	ui.setPage("Markers")
	setStatus(string.format("Added %s at %.2fs. Drag it on the timeline to move it.", action, t))
end

local function playhead()
	local track = state.track
	if not track then
		return 0
	end

	return state.finished and track.Length or math.clamp(track.TimePosition, 0, math.max(track.Length, 0))
end

local function spotMenu(point, t)
	pauseAt(t)
	local items = { { header = string.format("At %.2fs", t) } }
	for _, action in ipairs(Reactions.ACTIONS) do
		table.insert(items, {
			text = "Add " .. action,
			dot = markerColor(action),
			run = function()
				addMarkerAt(t, action)
			end,
		})
	end
	if #currentMarkers() == 0 then
		table.insert(items, {
			text = "Guess from motion",
			run = function()
				local entry = state.entry
				setStatus("Reading the motion...")
				task.spawn(function()
					local guess, reason = Motion.guessOne(entry.id, entry.name)
					if state.entry ~= entry then
						return
					end
					if guess then
						state.markerIndex = 1
						ui.setPage("Markers")
						setStatus(string.format("Guessed %s at %.2fs from the swing.", guess.action, guess.t))
					else
						setStatus("No guess: " .. tostring(reason), true)
					end
				end)
			end,
		})
	end
	table.insert(items, { separator = true })
	table.insert(items, {
		text = "Add hitbox",
		dot = HIT_COLOR,
		run = function()
			addHitAt(t)
		end,
	})
	table.insert(items, { separator = true })
	table.insert(items, {
		text = "Play from here",
		run = function()
			pauseAt(t)
			state.playing = true
			applySpeed()
		end,
	})
	openMenu(point, items)
end

local function markerMenu(point, index)
	PreviewWindow.selectMarker(index)
	ui.setPage("Markers")
	local m = currentMarkers()[index]
	local items = { { header = string.format("Marker %d: %s at %.2fs", index, m.action, m.t), dot = markerColor(m.action) } }
	for _, action in ipairs(Reactions.ACTIONS) do
		if action ~= m.action then
			table.insert(items, {
				text = "Change to " .. action,
				dot = markerColor(action),
				run = function()
					state.action = action
					updateMarkerControls()
					editSelected({ action = action })
				end,
			})
		end
	end
	local landed = Reactions.hitTime(state.entry and Reactions.get(state.entry.id))
	if landed and math.abs(landed - m.t) > 0.005 then
		table.insert(items, {
			text = string.format("Move to where hits land (%.2fs)", landed),
			run = function()
				editSelected({ t = landed })
			end,
		})
	end
	table.insert(items, { separator = true })
	table.insert(items, {
		text = "Add hitbox here",
		dot = HIT_COLOR,
		run = function()
			addHitAt(m.t)
		end,
	})
	table.insert(items, {
		text = "Delete marker",
		color = color("RiskColor"),
		run = deleteMarker,
	})
	openMenu(point, items)
end

local function toggleShape()
	local h = state.hitIndex and shownHits()[state.hitIndex]
	if not h then
		setStatus("Select or add a hitbox first.", true)
		return
	end
	if h.shape == "Ball" then
		editHit({ shape = "Block" })
	else
		local d = math.max(h.size[1], h.size[2], h.size[3])
		editHit({ shape = "Ball", size = { d, d, d } })
	end
end

local function presetMenu(point)
	if noAnimation() then
		return
	end

	local t = playhead()
	local items = { { header = string.format("New hitbox at %.2fs", t) } }
	for _, preset in PRESETS do
		table.insert(items, {
			text = preset.name,
			dot = HIT_COLOR,
			run = function()
				addHitAt(t, preset.hit)
			end,
		})
	end
	openMenu(point, items)
end

local function hitMenu(point, index)
	PreviewWindow.selectHit(index)
	ui.setPage("Hitboxes")
	local game = gameHits() ~= nil
	local h = shownHits()[index]
	local items = {
		{
			header = string.format("%s %d at %.2fs  %s", game and "Game hitbox" or "Hitbox", index, h.t, hitSize(h)),
			dot = game and GAME_HIT_COLOR or HIT_COLOR,
		},
	}
	if game then
		table.insert(items, {
			text = "Copy to my hitboxes",
			dot = HIT_COLOR,
			run = function()
				adoptGameHits()
			end,
		})
	end
	local markers = currentMarkers()
	if #markers > 0 then
		table.insert(items, {
			text = "Snap to nearest marker",
			run = function()
				local best
				for _, m in ipairs(markers) do
					if not best or math.abs(m.t - h.t) < math.abs(best.t - h.t) then
						best = m
					end
				end
				editHit({ t = best.t })
			end,
		})
	end
	table.insert(items, {
		text = h.shape == "Ball" and "Change to box" or "Change to ball",
		run = toggleShape,
	})
	if not game then
		table.insert(items, {
			text = "Reset size and offset",
			run = function()
				editHit({ shape = "Block", size = table.clone(DEFAULT_HIT.size), offset = table.clone(DEFAULT_HIT.offset) })
			end,
		})
		table.insert(items, { separator = true })
		table.insert(items, {
			text = "Delete hitbox",
			color = color("RiskColor"),
			run = deleteHit,
		})
	end
	openMenu(point, items)
end

local function tickUnder(point)
	local markerAt = nearestTick(currentMarkers(), point.X)
	local hitAt = nearestTick(shownHits(), point.X)
	local lowerHalf = point.Y > ui.timeline.AbsolutePosition.Y + ui.timeline.AbsoluteSize.Y / 2
	if hitAt and (lowerHalf or not markerAt) then
		return "hit", hitAt
	elseif markerAt then
		return "marker", markerAt
	end

	return nil
end

local function timelineMenu(point)
	local t = timelineTime(point.X)
	if not state.entry or not t then
		setStatus("Pick an animation first.", true)
		return
	end

	local kind, index = tickUnder(point)
	if kind == "hit" then
		hitMenu(point, index)
	elseif kind == "marker" then
		markerMenu(point, index)
	else
		spotMenu(point, t)
	end
end

local function snapTime(t, kind)
	local reach = SNAP_REACH / ui.timeline.AbsoluteSize.X * state.track.Length
	local best, bestGap = math.floor(t * 100 + 0.5) / 100, reach
	local function try(other)
		if other and math.abs(other - t) < bestGap then
			best, bestGap = other, math.abs(other - t)
		end
	end

	try(Reactions.hitTime(Reactions.get(state.entry.id)))
	for _, item in ipairs(kind == "marker" and shownHits() or currentMarkers()) do
		try(item.t)
	end

	return best
end

local function dragTick(kind, index)
	if kind == "hit" then
		PreviewWindow.selectHit(index)
		ui.setPage("Hitboxes")
	else
		PreviewWindow.selectMarker(index)
		ui.setPage("Markers")
	end

	local item = selectedItem()
	local startX = mouse().X
	local moving = false
	follow(function(at)
		moving = moving or math.abs(at.X - startX) >= CLICK_REACH
		if not moving or not state.track then
			return
		end

		local t = snapTime(timelineTime(at.X), kind)
		state.tickDrag = { kind = kind, index = index, t = t }
		state.track.TimePosition = math.clamp(t, 0, state.track.Length)
		state.markersDirty = true
		state.hitsDirty = true
	end, function()
		local drag = state.tickDrag
		state.tickDrag = nil
		state.markersDirty = true
		state.hitsDirty = true
		if drag and item and drag.t ~= item.t then
			moveSelected(drag.t)
		end
	end)
end

local function seek(x)
	local track = state.track
	local t = timelineTime(x)
	if not t then
		return
	end
	if not track.IsPlaying then
		track:Play(0)
		state.finished = false
	end
	track.TimePosition = t
	track:AdjustSpeed(0)
end

local function pressTimeline(point)
	if not state.track or state.track.Length <= 0 then
		return
	end

	local kind, index = tickUnder(point)
	if kind then
		dragTick(kind, index)
		return
	end

	local now = os.clock()
	local double = now - state.lastClick < DOUBLE_CLICK and math.abs(point.X - state.lastClickX) < CLICK_REACH
	state.lastClick, state.lastClickX = double and 0 or now, point.X
	if double then
		local t = timelineTime(point.X)
		if state.page == "Hitboxes" then
			addHitAt(t)
		else
			ui.setPage("Markers")
			addMarkerAt(t, state.action)
		end
		return
	end

	follow(function(at)
		seek(at.X)
	end, applySpeed)
end

local function view()
	return {
		camera = ui.camera.CFrame,
		fov = FOV,
		size = ui.viewport.AbsoluteSize
	}
end

local function rigRoot()
	local part = state.rig and state.rig.PrimaryPart

	return part and part.CFrame
end

local function isHitShown(i, h)
	local editing = state.page == "Hitboxes"

	return (editing and (i == state.hitIndex or state.showAllHits)) or math.abs(playhead() - h.t) < 0.12
end

local function orbit(button, onClick)
	local start = mouse()
	local last = start
	local moving = false
	follow(function(at)
		moving = moving or (at - start).Magnitude >= CLICK_REACH
		if moving then
			local delta = at - last
			state.yaw -= delta.X * 0.01
			state.pitch = math.clamp(state.pitch + delta.Y * 0.01, -1.5, 1.5)
		end
		last = at
	end, function()
		if not moving and onClick then
			onClick()
		end
	end, button)
end

local function dragHit(index, dragged)
	local corner = ui.viewport.AbsolutePosition
	follow(function(at)
		local size, offset = dragged(at - corner)
		if size then
			state.draft = { index = index, size = size, offset = offset }
			state.hitsDirty = true
		end
	end, function()
		local draft = state.draft
		local h = shownHits()[index]
		state.draft = nil
		state.hitsDirty = true
		if not draft or not h then
			return
		end

		for i = 1, 3 do
			if draft.size[i] ~= h.size[i] or draft.offset[i] ~= h.offset[i] then
				editHit({ size = draft.size, offset = draft.offset })
				return
			end
		end
	end)
end

local function pressViewport(point)
	local root = rigRoot()
	if not root then
		return
	end

	local at = point - ui.viewport.AbsolutePosition
	local now = view()
	local hits = shownHits()
	local selected = state.page == "Hitboxes" and state.hitIndex and hits[state.hitIndex]
	if selected then
		local knob = HitEditor.knobUnder(now, at, root, selected, state.hitMode)
		if knob then
			dragHit(state.hitIndex, HitEditor.dragKnob(now, at, root, selected, knob, state.hitMode, hitStep()))
			return
		end
		if HitEditor.hitUnder(now, at, root, { selected }, function() return true end) then
			dragHit(state.hitIndex, HitEditor.dragBody(now, at, root, selected, hitStep()))
			return
		end
	end

	local under = HitEditor.hitUnder(now, at, root, hits, isHitShown)
	orbit(Enum.UserInputType.MouseButton1, function()
		if under then
			PreviewWindow.selectHit(under)
			ui.setPage("Hitboxes")
		elseif state.hitIndex then
			state.hitIndex = nil
			state.hitsDirty = true
		end
	end)
end

local function rightPressViewport(point)
	local root = rigRoot()
	local under = root and HitEditor.hitUnder(view(), point - ui.viewport.AbsolutePosition, root, shownHits(), isHitShown)
	orbit(Enum.UserInputType.MouseButton2, function()
		if under then
			hitMenu(point, under)
		end
	end)
end

local function build()
	gui = new("ScreenGui", {
		Name = "w_wPreview",
		ResetOnSpawn = false,
		DisplayOrder = 1000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		Enabled = false,
	})

	local outer = new("Frame", {
		Size = UDim2.fromOffset(START_SIZE.X, START_SIZE.Y),
		Position = UDim2.new(0.5, -START_SIZE.X / 2, 0.5, -START_SIZE.Y / 2),
		BorderSizePixel = 0,
		Parent = gui,
	})
	theme(outer, { BackgroundColor3 = "Black" })
	ui.main = outer

	local inner = new("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = outer,
	})
	theme(inner, { BackgroundColor3 = "WindowColor", BorderColor3 = "WindowBorder" })

	local strip = new("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 5,
		Parent = inner,
	}, {
		new("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(55, 177, 218)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(204, 70, 205)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(204, 227, 53)),
			}),
		}),
	})
	new("Frame", {
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.5,
		Parent = strip,
	})

	ui.title = label({
		Position = UDim2.fromOffset(8, 2),
		Size = UDim2.new(1, -40, 0, 23),
		Text = "Preview",
		FontFace = font(true),
		Parent = inner,
	})

	local close = new("TextButton", {
		Size = UDim2.fromOffset(25, 25),
		Position = UDim2.new(1, -27, 0, 0),
		BackgroundTransparency = 1,
		Text = "X",
		FontFace = font(),
		TextSize = 12,
				Parent = inner,
	})
	theme(close, { TextColor3 = "FontColor" })
	uiTrove:Connect(close.MouseEnter, function()
		close.TextColor3 = color("RiskColor")
	end)
	uiTrove:Connect(close.MouseLeave, function()
		close.TextColor3 = color("FontColor")
	end)
	uiTrove:Connect(close.MouseButton1Click, PreviewWindow.close)

	uiTrove:Connect(inner.InputBegan, function(input)
		if not pressed(input) or input.Position.Y - outer.AbsolutePosition.Y > 25 then
			return
		end
		local start = mouse()
		local startPos = outer.AbsolutePosition - gui.AbsolutePosition
		follow(function(at)
			local d = at - start
			outer.Position = UDim2.fromOffset(math.round(startPos.X + d.X), math.round(startPos.Y + d.Y))
		end)
	end)

	local section = new("Frame", {
		Position = UDim2.fromOffset(8, 25),
		Size = UDim2.new(1, -16, 1, -33),
		BorderSizePixel = 1,
		Parent = inner,
	})
	theme(section, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
	local sectionInner = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = section,
	})
	theme(sectionInner, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "Black" })

	local side = groupbox(sectionInner, "Animations", UDim2.fromOffset(6, 6), UDim2.new(0, LIST_WIDTH - 8, 1, -12))

	local searchOuter = new("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		BorderSizePixel = 1,
		Parent = side,
	})
	theme(searchOuter, { BackgroundColor3 = "Black", BorderColor3 = "Black" })
	local searchInner = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = searchOuter,
	})
	theme(searchInner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
	ui.search = new("TextBox", {
		Size = UDim2.new(1, -10, 1, 0),
		Position = UDim2.fromOffset(5, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Search...",
		FontFace = font(),
		TextSize = 12,
				ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = searchInner,
	})
	theme(ui.search, { TextColor3 = "FontColor", PlaceholderColor3 = "DisabledTextColor" })
	highlight(searchOuter)
	uiTrove:Connect(ui.search:GetPropertyChangedSignal("Text"), function()
		state.search = ui.search.Text:lower()
		state.listDirty = true
	end)

	ui.filterLabels = {}
	local function setFilter(name)
		state.listFilter = name
		for key, filterLabel in pairs(ui.filterLabels) do
			local colorKey = key == name and "AccentColor" or "FontColor"
			themed[filterLabel] = { TextColor3 = colorKey }
			filterLabel.TextColor3 = color(colorKey)
		end
		state.listDirty = true
	end

	for i, names in ipairs(FILTERS) do
		local filterRow = row(side, UDim2.fromOffset(0, 25 + (i - 1) * 22))
		for _, name in ipairs(names) do
			local width = UDim2.new(1 / #names, -4 * (#names - 1) / #names, 0, 20)
			local filterButton
			filterButton, ui.filterLabels[name] = button(filterRow, name, width)
			uiTrove:Connect(filterButton.MouseButton1Click, function()
				setFilter(name)
			end)
		end
	end
	setFilter(state.listFilter)

	local listTop = 25 + #FILTERS * 22 + 3
	ui.list = scrollList(side, UDim2.fromOffset(0, listTop), UDim2.new(1, 0, 1, -listTop))
	ui.empty = label({
		Size = UDim2.new(1, 0, 0, 36),
		Text = "No animations logged yet.",
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		ColorKey = "DisabledTextColor",
		Parent = ui.list,
	})
	ui.rows = {}

	for _, signal in ipairs({ Logger.Added, Logger.Cleared, Logger.Loaded }) do
		uiTrove:Connect(signal, function()
			state.listDirty = true
		end)
	end
	uiTrove:Connect(Logger.Updated, function(_, changed)
		if changed then
			state.listDirty = true
		end
	end)

	local content = groupbox(
		sectionInner,
		"Preview",
		UDim2.fromOffset(LIST_WIDTH + 4, 6),
		UDim2.new(1, -(LIST_WIDTH + MARKER_WIDTH + 8), 1, -12)
	)

	ui.viewport = new("ViewportFrame", {
		Size = UDim2.new(1, 0, 1, -135),
		BorderSizePixel = 1,
		Ambient = Color3.fromRGB(170, 170, 180),
		LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-1, -1, -1),
		Parent = content,
	})
	theme(ui.viewport, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
	ui.world = new("WorldModel", { Parent = ui.viewport })
	ui.camera = new("Camera", { FieldOfView = FOV, Parent = ui.viewport })
	ui.viewport.CurrentCamera = ui.camera
	ui.drawHit = HitEditor.overlay(ui.viewport)
	ui.hint = label({
		Size = UDim2.new(1, -8, 0, 14),
		Position = UDim2.new(0, 4, 1, -16),
		Text = "",
		TextSize = 12,
		TextTransparency = 0.3,
		TextXAlignment = Enum.TextXAlignment.Right,
		ColorKey = "DisabledTextColor",
		ZIndex = 4,
		Parent = ui.viewport,
	})
	ui.time = label({
		Size = UDim2.new(1, -8, 0, 14),
		Position = UDim2.fromOffset(4, 3),
		Text = "0.00s / 0.00s",
		TextSize = 12,
		ZIndex = 4,
		Parent = ui.viewport,
	})

	uiTrove:Connect(ui.viewport.InputBegan, function(input)
		local point = Vector2.new(input.Position.X, input.Position.Y)
		if pressed(input) then
			pressViewport(point)
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			rightPressViewport(point)
		end
	end)
	uiTrove:Connect(ui.viewport.InputChanged, function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			state.zoom = math.clamp(state.zoom - input.Position.Z * math.max(0.8, state.zoom * 0.08), 2, MAX_ZOOM)
		end
	end)

	ui.timeline = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 28),
		Position = UDim2.new(0, 0, 1, -126),
		BorderSizePixel = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = content,
	})
	theme(ui.timeline, { BackgroundColor3 = "Black", BorderColor3 = "Black" })
	highlight(ui.timeline)
	ui.timelineInner = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = ui.timeline,
	})
	theme(ui.timelineInner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
	ui.progress = new("Frame", {
		Size = UDim2.fromScale(0, 1),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = ui.timelineInner,
	})
	theme(ui.progress, { BackgroundColor3 = "OutlineColor" })
	ui.head = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = ui.timelineInner,
	})
	theme(ui.head, { BackgroundColor3 = "FontColor" })
	ui.ticks = {}
	ui.addLabels = {}
	ui.sampleTicks = {}
	ui.swingBand = new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
		Parent = ui.timelineInner,
	})
	theme(ui.swingBand, { BackgroundColor3 = "FontColor" })
	ui.hitTicks = {}

	uiTrove:Connect(ui.timeline.InputBegan, function(input)
		local point = Vector2.new(input.Position.X, input.Position.Y)
		if pressed(input) then
			pressTimeline(point)
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			timelineMenu(point)
		end
	end)

	local addRow = row(content, UDim2.new(0, 0, 1, -92))
	local third = UDim2.new(1 / 3, -3, 0, 20)
	for _, action in ipairs(Reactions.ACTIONS) do
		local addButton, addLabel = button(addRow, "+ " .. action, third)
		themed[addLabel] = nil
		addLabel.TextColor3 = markerColor(action)
		ui.addLabels[action] = addLabel
		uiTrove:Connect(addButton.MouseButton1Click, function()
			addMarkerAt(playhead(), action)
		end)
	end
	local addHitButton, addHitLabel = button(addRow, "+ Hitbox", third)
	themed[addHitLabel] = nil
	addHitLabel.TextColor3 = HIT_COLOR
	uiTrove:Connect(addHitButton.MouseButton1Click, function()
		addHitAt(playhead())
	end)

	local row1 = row(content, UDim2.new(0, 0, 1, -68))
	local play
	play, ui.playLabel = button(row1, "Pause", UDim2.fromOffset(56, 20))
	uiTrove:Connect(play.MouseButton1Click, function()
		state.playing = not state.playing
		if state.playing and state.track and not state.track.IsPlaying then
			state.finished = false
			state.track:Play(0)
			state.track.TimePosition = 0
		end
		applySpeed()
	end)

	local restart = button(row1, "Restart", UDim2.fromOffset(62, 20))
	uiTrove:Connect(restart.MouseButton1Click, function()
		if state.track then
			state.playing = true
			state.finished = false
			state.track:Play(0)
			state.track.TimePosition = 0
			applySpeed()
		end
	end)

	local slower = button(row1, "-", UDim2.fromOffset(20, 20))
	ui.speed = label({
		Size = UDim2.fromOffset(38, 20),
		Text = "1x",
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = row1,
	})
	local faster = button(row1, "+", UDim2.fromOffset(20, 20))
	uiTrove:Connect(slower.MouseButton1Click, function()
		state.speedIndex = math.max(1, state.speedIndex - 1)
		applySpeed()
	end)
	uiTrove:Connect(faster.MouseButton1Click, function()
		state.speedIndex = math.min(#SPEEDS, state.speedIndex + 1)
		applySpeed()
	end)

	local loop, loopLabel = button(row1, "Loop: on", UDim2.fromOffset(70, 20))
	uiTrove:Connect(loop.MouseButton1Click, function()
		state.looped = not state.looped
		loopLabel.Text = state.looped and "Loop: on" or "Loop: off"
		if state.track then
			state.track.Looped = state.looped
		end
	end)

	local row2 = row(content, UDim2.new(0, 0, 1, -44))
	local rigButton, rigLabel = button(row2, "Rig: my character", UDim2.fromOffset(150, 20))
	uiTrove:Connect(rigButton.MouseButton1Click, function()
		state.rigKind = state.rigKind == "Me" and "Owner" or "Me"
		rigLabel.Text = state.rigKind == "Me" and "Rig: my character" or "Rig: who played it"
		rebuildRig()
	end)
	local camButton = button(row2, "Reset camera", UDim2.fromOffset(100, 20))
	uiTrove:Connect(camButton.MouseButton1Click, resetCamera)

	ui.status = label({
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.new(0, 0, 1, -20),
		Text = "",
		TextSize = 12,
		ColorKey = "DisabledTextColor",
		Parent = content,
	})

	local editor = groupbox(
		sectionInner,
		"Editor",
		UDim2.new(1, -(MARKER_WIDTH + 2), 0, 6),
		UDim2.new(0, MARKER_WIDTH - 4, 1, -12)
	)

	local function page()
		return new("Frame", {
			Position = UDim2.fromOffset(0, 25),
			Size = UDim2.new(1, 0, 1, -25),
			BackgroundTransparency = 1,
			Parent = editor,
		})
	end
	local markers = page()
	local hitPage = page()
	local results = page()
	ui.pages = { Markers = markers, Hitboxes = hitPage, Results = results }

	local tabRow = row(editor, UDim2.fromOffset(0, 0))
	ui.tabLabels = {}
	local function setPage(name)
		state.page = name
		for key, frame in pairs(ui.pages) do
			frame.Visible = key == name
			local key_ = key == name and "AccentColor" or "FontColor"
			themed[ui.tabLabels[key]] = { TextColor3 = key_ }
			ui.tabLabels[key].TextColor3 = color(key_)
		end
		state.hitsDirty = true
	end
	ui.setPage = setPage
	for _, name in ipairs({ "Markers", "Hitboxes", "Results" }) do
		local tab
		tab, ui.tabLabels[name] = button(tabRow, name, UDim2.new(1 / 3, -3, 0, 20))
		uiTrove:Connect(tab.MouseButton1Click, function()
			setPage(name)
		end)
	end

	ui.actionLabels = {}
	local actionRow = row(markers, UDim2.fromOffset(0, 0))
	for _, action in ipairs(Reactions.ACTIONS) do
		local actionButton
		actionButton, ui.actionLabels[action] = button(actionRow, action, UDim2.new(0.5, -2, 0, 20))
		uiTrove:Connect(actionButton.MouseButton1Click, function()
			state.action = action
			updateMarkerControls()
			editSelected({ action = action })
		end)
	end

	local function editRow(parent, y)
		local nudgeRow = row(parent, UDim2.fromOffset(0, y))
		local earlier = button(nudgeRow, "10 ms earlier", UDim2.new(0.5, -2, 0, 20))
		uiTrove:Connect(earlier.MouseButton1Click, function()
			nudgeSelected(-NUDGE)
		end)
		local later = button(nudgeRow, "10 ms later", UDim2.new(0.5, -2, 0, 20))
		uiTrove:Connect(later.MouseButton1Click, function()
			nudgeSelected(NUDGE)
		end)

		local moveRow = row(parent, UDim2.fromOffset(0, y + 25))
		local move = button(moveRow, "To playhead", UDim2.new(0.5, -2, 0, 20))
		uiTrove:Connect(move.MouseButton1Click, function()
			if selectedItem() then
				moveSelected(playhead())
			end
		end)
		local delete = button(moveRow, "Delete", UDim2.new(0.5, -2, 0, 20))
		uiTrove:Connect(delete.MouseButton1Click, deleteSelected)
	end
	editRow(markers, 25)

	ui.markerList = scrollList(markers, UDim2.fromOffset(0, 77), UDim2.new(1, 0, 1, -159))
	ui.markerRows = {}

	ui.markerInfo = label({
		Size = UDim2.new(1, 0, 0, 30),
		Position = UDim2.new(0, 0, 1, -78),
		Text = "",
		TextSize = 12,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		TextYAlignment = Enum.TextYAlignment.Top,
		ColorKey = "DisabledTextColor",
		Parent = markers,
	})

	local ignore
	ignore, ui.ignoreLabel = button(markers, "Ignore: off", UDim2.new(1, 0, 0, 20))
	ignore.Position = UDim2.new(0, 0, 1, -45)
	uiTrove:Connect(ignore.MouseButton1Click, function()
		if state.entry then
			Reactions.setIgnored(state.entry.id, not Reactions.isIgnored(state.entry.id))
		end
	end)

	local clear, clearLabel = button(markers, "Clear markers", UDim2.new(1, 0, 0, 20))
	clear.Position = UDim2.new(0, 0, 1, -20)
	uiTrove:Connect(clear.MouseButton1Click, function()
		if not state.entry then
			return
		end
		if os.clock() - state.confirmClear < 2 then
			state.confirmClear = 0
			clearLabel.Text = "Clear markers"
			Reactions.clearMarkers(state.entry.id)
			state.markerIndex = nil
		else
			state.confirmClear = os.clock()
			clearLabel.Text = "Click again to clear"
			task.delay(2, function()
				if os.clock() - state.confirmClear >= 2 then
					clearLabel.Text = "Clear markers"
				end
			end)
		end
	end)

	ui.resultList = scrollList(results, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, -100))
	ui.resultRows = {}
	ui.resultInfo = label({
		Size = UDim2.new(1, 0, 0, 94),
		Position = UDim2.new(0, 0, 1, -96),
		Text = "",
		TextSize = 12,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		TextYAlignment = Enum.TextYAlignment.Top,
		ColorKey = "DisabledTextColor",
		Parent = results,
	})

	local preset = button(hitPage, "Add from preset", UDim2.new(1, 0, 0, 20))
	uiTrove:Connect(preset.MouseButton1Click, function()
		presetMenu(preset.AbsolutePosition + Vector2.new(0, preset.AbsoluteSize.Y + 1))
	end)
	editRow(hitPage, 25)

	local modeButton
	modeButton, ui.hitModeLabel = button(hitPage, "Handles: move", UDim2.new(1, 0, 0, 20))
	modeButton.Position = UDim2.fromOffset(0, 75)
	uiTrove:Connect(modeButton.MouseButton1Click, function()
		state.hitMode = state.hitMode == "Move" and "Resize" or "Move"
		state.hitsDirty = true
	end)

	local shapeRow = row(hitPage, UDim2.fromOffset(0, 100))
	local shapeButton
	shapeButton, ui.shapeLabel = button(shapeRow, "Shape: box", UDim2.new(0.5, -2, 0, 20))
	uiTrove:Connect(shapeButton.MouseButton1Click, toggleShape)
	local stepButton
	stepButton, ui.hitStepLabel = button(shapeRow, "Snap: 0.5", UDim2.new(0.5, -2, 0, 20))
	uiTrove:Connect(stepButton.MouseButton1Click, function()
		state.hitStepIndex = state.hitStepIndex % #HIT_STEPS + 1
		state.hitsDirty = true
	end)

	ui.hitFields = {}
	for i, def in ipairs(HIT_FIELDS) do
		local fieldRow = row(hitPage, UDim2.fromOffset(0, 127 + (i - 1) * 22))
		local less = button(fieldRow, "-", UDim2.fromOffset(22, 20))
		label({
			Size = UDim2.new(0.5, -28, 0, 20),
			Text = def[1],
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = fieldRow,
		})
		local box = new("TextBox", {
			LayoutOrder = nextOrder(),
			Size = UDim2.new(0.5, -28, 0, 20),
			BorderSizePixel = 1,
			ClearTextOnFocus = false,
			FontFace = font(),
			Text = "",
			TextSize = 12,
			Parent = fieldRow,
		})
		theme(box, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor", TextColor3 = "FontColor" })
		local more = button(fieldRow, "+", UDim2.fromOffset(22, 20))
		local field = { name = def[1], key = def[2], axis = def[3], value = box }

		local function set(getValue)
			local h = state.hitIndex and shownHits()[state.hitIndex]
			if not h then
				setStatus("Select or add a hitbox first.", true)
				return
			end

			local v = table.clone(h[field.key])
			local n = getValue(v[field.axis])
			if not n or n ~= n then
				state.hitsDirty = true
				return
			end

			n = math.clamp(math.floor(n * 100 + 0.5) / 100, field.key == "size" and 0.5 or -60, 60)
			v[field.axis] = n
			if field.key == "size" and h.shape == "Ball" then
				v = { n, n, n }
			end
			editHit({ [field.key] = v })
		end

		uiTrove:Connect(less.MouseButton1Click, function()
			set(function(n)
				return n - hitStep()
			end)
		end)
		uiTrove:Connect(more.MouseButton1Click, function()
			set(function(n)
				return n + hitStep()
			end)
		end)
		uiTrove:Connect(box.FocusLost, function()
			set(function()
				return tonumber(box.Text)
			end)
		end)
		table.insert(ui.hitFields, field)
	end

	ui.hitList = scrollList(hitPage, UDim2.fromOffset(0, 263), UDim2.new(1, 0, 1, -307))
	ui.hitRows = {}

	ui.hitInfo = label({
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.new(0, 0, 1, -40),
		Text = "",
		TextSize = 12,
		ColorKey = "DisabledTextColor",
		Parent = hitPage,
	})

	local showAll
	showAll, ui.showAllLabel = button(hitPage, "Show all: off", UDim2.new(1, 0, 0, 20))
	showAll.Position = UDim2.new(0, 0, 1, -20)
	uiTrove:Connect(showAll.MouseButton1Click, function()
		state.showAllHits = not state.showAllHits
		state.hitsDirty = true
	end)

	setPage("Markers")

	uiTrove:Connect(Reactions.Changed, function(id)
		if id == nil or (state.entry and id == state.entry.id) then
			state.markersDirty = true
			state.hitsDirty = true
		end
		state.listDirty = true
	end)
	uiTrove:Connect(GameMoves.Changed, function()
		state.hitsDirty = true
		state.listDirty = true
	end)

	local grip = new("TextButton", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(1, -16, 1, -16),
		BackgroundTransparency = 1,
		Text = "◢",
		TextSize = 12,
		FontFace = font(),
		ZIndex = 10,
		Parent = outer,
	})
	theme(grip, { TextColor3 = "OutlineColor" })
	uiTrove:Connect(grip.InputBegan, function(input)
		if not pressed(input) then
			return
		end
		local start = mouse()
		local startSize = outer.AbsoluteSize
		follow(function(at)
			local d = at - start
			outer.Size = UDim2.fromOffset(
				math.clamp(math.round(startSize.X + d.X), MIN_SIZE.X, MAX_SIZE.X),
				math.clamp(math.round(startSize.Y + d.Y), MIN_SIZE.Y, MAX_SIZE.Y)
			)
		end)
	end)

	state.themeKey = themeKey()
	updateMarkerControls()
	gui.Parent = (library and library.GuiParent) or Services.Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function setCameraBlocked(blocked)
	if blocked == state.cameraBlocked then
		return
	end
	state.cameraBlocked = blocked
	if blocked then
		ContextActionService:BindActionAtPriority(
			BLOCK_CAMERA_ACTION,
			sink,
			false,
			Enum.ContextActionPriority.High.Value + 1,
			Enum.UserInputType.MouseWheel,
			Enum.UserInputType.MouseButton2,
			Enum.UserInputType.MouseMovement
		)
	else
		ContextActionService:UnbindAction(BLOCK_CAMERA_ACTION)
	end
end

local function onEditKey(_, inputState, input)
	if UserInputService:GetFocusedTextBox() then
		return Enum.ContextActionResult.Pass
	end
	if inputState ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Sink
	end

	if input.KeyCode == Enum.KeyCode.Left then
		nudgeSelected(-NUDGE)
	elseif input.KeyCode == Enum.KeyCode.Right then
		nudgeSelected(NUDGE)
	else
		deleteSelected()
	end

	return Enum.ContextActionResult.Sink
end

local function setKeysBound(bound)
	if bound == state.keysBound then
		return
	end

	state.keysBound = bound
	if bound then
		ContextActionService:BindActionAtPriority(
			EDIT_KEYS_ACTION,
			onEditKey,
			false,
			Enum.ContextActionPriority.High.Value + 1,
			Enum.KeyCode.Left,
			Enum.KeyCode.Right,
			Enum.KeyCode.Delete,
			Enum.KeyCode.Backspace
		)
	else
		ContextActionService:UnbindAction(EDIT_KEYS_ACTION)
	end
end

local function mouseOverWindow()
	local at = mouse()
	return inside(ui.main, at) or (ui.menu ~= nil and inside(ui.menu, at))
end

local function updateHitboxes(position)
	ui.boxes = ui.boxes or {}
	local root = state.rig and state.rig.PrimaryPart
	local game = gameHits()
	local hits = root and (game or currentHits()) or {}
	local editing = state.page == "Hitboxes"
	for i, h in ipairs(hits) do
		local box = ui.boxes[i]
		if not box then
			box = new("Part", {
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
				Material = Enum.Material.SmoothPlastic,
				Color = HIT_COLOR,
				Transparency = 1,
				Parent = ui.world,
			})
			ui.boxes[i] = box
		end
		local selected = editing and i == state.hitIndex
		local near = math.abs(position - h.t) < 0.12
		local active = selected or near or (editing and state.showAllHits)
		box.Color = selected and color("AccentColor") or (game and GAME_HIT_COLOR or HIT_COLOR)
		box.Transparency = not active and 1 or (selected or near) and 0.6 or 0.85
		if active then
			h = drawn(i, h)
			local ball = h.shape == "Ball"
			local shape = ball and Enum.PartType.Ball or Enum.PartType.Block
			if box.Shape ~= shape then
				box.Shape = shape
			end
			box.Size = ball and Vector3.one * h.size[1] or Vector3.new(h.size[1], h.size[2], h.size[3])
			box.CFrame = root.CFrame * CFrame.new(h.offset[1], h.offset[2], h.offset[3])
		end
	end
	for i = #hits + 1, #ui.boxes do
		ui.boxes[i].Transparency = 1
	end

	local h = editing and state.hitIndex and hits[state.hitIndex]
	ui.drawHit(view(), root and root.CFrame, h and drawn(state.hitIndex, h), state.hitMode, color("AccentColor"))
	ui.hint.Text = h and "drag the box or a handle, right-drag rotates"
		or (#hits > 0 and "drag rotates, scroll zooms, click a hitbox to edit" or "drag rotates, scroll zooms")
end

local function step()
	local over = mouseOverWindow()
	setCameraBlocked(gui.Enabled and (uiTrove:Get("pointer") ~= nil or over))
	setKeysBound(gui.Enabled and over and selectedItem() ~= nil)

	local now = os.clock()
	if now - state.lastThemeCheck > 0.5 then
		state.lastThemeCheck = now
		local key = themeKey()
		if key ~= state.themeKey then
			state.themeKey = key
			applyTheme()
			updateMarkerControls()
			for action, text in ui.addLabels do
				text.TextColor3 = markerColor(action)
			end
			state.listDirty = true
			state.markersDirty = true
		end
	end

	if state.listDirty and now - state.lastListRefresh > 0.3 then
		refreshList()
	end
	local loaded = state.track and state.track.Length or 0
	if loaded ~= state.shownLength then
		state.shownLength = loaded
		state.markersDirty = true
		state.hitsDirty = true
	end
	if state.markersDirty then
		refreshMarkers()
		refreshResults()
	end
	if state.hitsDirty then
		refreshHits()
	end

	local cam = ui.camera
	local center = Vector3.new(0, state.height, 0)
	cam.CFrame = CFrame.new(center)
		* CFrame.Angles(0, state.yaw, 0)
		* CFrame.Angles(-state.pitch, 0, 0)
		* CFrame.new(0, 0, state.zoom)

	local track = state.track
	local length = track and track.Length or 0
	local position = 0
	if state.finished then
		position = length
	elseif track and length > 0 then
		position = math.clamp(track.TimePosition, 0, length)
	end
	local progress = length > 0 and position / length or 0
	ui.progress.Size = UDim2.fromScale(progress, 1)
	ui.head.Position = UDim2.fromScale(progress, 0)
	ui.time.Text = string.format("%.2fs / %.2fs", position, length)
	updateHitboxes(position)
end

function PreviewWindow.setLibrary(lib)
	library = lib
	if gui then
		applyTheme()
	end
end

function PreviewWindow.isOpen()
	return gui ~= nil and gui.Enabled
end

function PreviewWindow.open()
	if not gui then
		build()
	end
	if not uiTrove:Get("render") then
		uiTrove:Set("render", RunService.RenderStepped:Connect(step))
	end
	gui.Enabled = true
	if library then
		library:SetExternalOpen(PreviewWindow, true)
	end
	state.listDirty = true
	state.markersDirty = true
	state.hitsDirty = true

	if not state.entry then
		ui.title.Text = "Preview"
		setStatus("Pick an animation from the list.")
	end
end

function PreviewWindow.show(entry)
	closeMenu()
	if not state.entry or state.entry.id ~= entry.id then
		state.markerIndex = nil
		state.hitIndex = nil
		state.result = nil
	end
	state.entry = entry
	PreviewWindow.open()

	ui.title.Text = string.format("Preview - %s [%s]", entry.name, entry.id)
	state.playing = true

	rebuildRig()
	local move = GameMoves.reaction(entry.id)
	if move and ui.status.Text == "" then
		setStatus("Game move: " .. move.name)
	end
	state.markersDirty = true
	state.hitsDirty = true
end

function PreviewWindow.close()
	if not gui then
		return
	end
	closeMenu()
	gui.Enabled = false
	if library then
		library:SetExternalOpen(PreviewWindow, false)
	end
	state.entry = nil
	state.markerIndex = nil
	state.hitIndex = nil
	state.result = nil
	state.tickDrag = nil
	state.draft = nil
	setCameraBlocked(false)
	setKeysBound(false)
	uiTrove:Set("pointer", nil)
	uiTrove:Set("render", nil)
	stopTrack()
	if state.rig then
		state.rig:Destroy()
		state.rig = nil
	end
end

function PreviewWindow.destroy()
	PreviewWindow.close()
	uiTrove:Clean()

	if gui then
		gui:Destroy()
		gui = nil
	end
	table.clear(themed)
	table.clear(ui)
end

return PreviewWindow
end

__modules["Features/AnimationLogger/Rig"] = function()
local Services = require("Util/Services")
local Tracker = require("Features/AnimationLogger/Tracker")

local Players = Services.Players
local LocalPlayer = Players.LocalPlayer

local Rig = {}

local STRIP = {"LuaSourceContainer", "Sound", "ForceField", "BillboardGui", "ParticleEmitter", "Trail"}

local function shouldStrip(inst)
	for _, class in ipairs(STRIP) do
		if inst:IsA(class) then
			return true
		end
	end
	return false
end


function Rig.findSource(kind, ownerName)
	if kind == "Owner" and ownerName and not ownerName:find("^scan:") then
		local player = Players:FindFirstChild(ownerName)
		if player and player:IsA("Player") and player.Character then
			return player.Character
		end

		local folder = Tracker.folder()
		local model = folder and folder:FindFirstChild(ownerName)
		if model and model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") then
			return model
		end
	end

	return LocalPlayer.Character
end

function Rig.build(source)
	if not source then
		return nil, "No character to copy"
	end

	local wasArchivable = source.Archivable
	source.Archivable = true

	local ok, rig = pcall(source.Clone, source)
	source.Archivable = wasArchivable

	if not ok or not rig then
		return nil, "Couldn't copy the character"
	end

	for _, inst in ipairs(rig:GetDescendants()) do
		if shouldStrip(inst) then
			inst:Destroy()
		elseif inst:IsA("BasePart") then
			inst.Anchored = false
			inst.CanCollide = false
		end
	end

	local humanoid = rig:FindFirstChildOfClass("Humanoid")
	local root = rig:FindFirstChild("HumanoidRootPart") or rig.PrimaryPart
	if not humanoid or not root then
		rig:Destroy()
		return nil, "That character has no Humanoid/root part"
	end

	root.Anchored = true
	root.Transparency = 1
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	rig.PrimaryPart = root
	rig:PivotTo(CFrame.new())
	
	return rig, animator, root
end

return Rig
end

__modules["Features/AnimationLogger/Scanner"] = function()
local Logger = require("Features/AnimationLogger/Logger")
local Names = require("Features/AnimationLogger/Names")

local Scanner = {}

function Scanner.scan()
	local seen = {}
	local found = 0

	local function check(inst)
		if seen[inst] or typeof(inst) ~= "Instance" or not inst:IsA("Animation") then
			return
		end
		seen[inst] = true
		local where = inst.Parent and inst.Parent.Name or "nil"
		Names.add(inst)
		local name = Names.get(tostring(inst.AnimationId):match("%d+")) or inst.Name
		local _, isNew = Logger.log(inst.AnimationId, name, "scan:" .. where)
		if isNew then
			found += 1
		end
	end

	local function sweep(list)
		for i, inst in ipairs(list) do
			pcall(check, inst)
			if i % 5000 == 0 then
				task.wait()
			end
		end
	end

	sweep(game:GetDescendants())
	if getinstances then
		sweep(getinstances())
	end

	if getnilinstances then
		sweep(getnilinstances())
	end

	return found
end

return Scanner
end

__modules["Features/AnimationLogger/Tracker"] = function()
local Services = require("Util/Services")
local Config = require("Config")
local Trove = require("Packages/Trove")
local Signal = require("Packages/Signal")
local Logger = require("Features/AnimationLogger/Logger")
local Names = require("Features/AnimationLogger/Names")

local Players = Services.Players
local LocalPlayer = Players.LocalPlayer

local Tracker = {
	Played = Signal.new(),
	damagedAt = {},
	skipLooped = Config.AnimationLogger.SkipLooped ~= false,
}

local GENERIC_NAMES = { [""] = true, Animation = true, AnimationTrack = true }

local characters = {}
local folderTrove

local function ownerOf(model)
	local player = Players:GetPlayerFromCharacter(model)

	return player and player.Name or model.Name
end

local function nameOf(track, anim)
	local name = track.Name
	if GENERIC_NAMES[name] then
		name = anim.Name
	end
	if GENERIC_NAMES[name] then
		name = Names.get(anim.AnimationId:match("%d+")) or name
	end

	return name
end

local function onTrack(model, track)
	local anim = track.Animation
	if not anim or (Tracker.skipLooped and track.Looped) then
		return
	end

	Logger.log(anim.AnimationId, nameOf(track, anim), ownerOf(model))
	Tracker.Played:Fire(model, track, anim.AnimationId)
end

local function hookAnimator(model, charTrove, animators, animator)
	if animators[animator] then
		return
	end

	local animTrove = charTrove:Extend()
	animators[animator] = animTrove

	animTrove:Connect(animator.AnimationPlayed, function(track)
		onTrack(model, track)
	end)
	animTrove:Connect(animator.AncestryChanged, function()
		if not animator:IsDescendantOf(model) then
			animators[animator] = nil
			charTrove:Remove(animTrove)
		end
	end)

	local ok, playing = pcall(animator.GetPlayingAnimationTracks, animator)
	if ok then
		for _, track in ipairs(playing) do
			onTrack(model, track)
		end
	end
end

local function unhookCharacter(model)
	local charTrove = characters[model]
	if charTrove then
		characters[model] = nil
		Tracker.damagedAt[model] = nil
		charTrove:Clean()
	end
end

local function hookHumanoid(model, charTrove, humanoid)
	local last = humanoid.Health
	charTrove:Connect(humanoid.HealthChanged, function(health)
		if health < last - 0.01 then
			local list = Tracker.damagedAt[model]
			if not list then
				list = {}
				Tracker.damagedAt[model] = list
			end
			table.insert(list, os.clock())
			if #list > 4 then
				table.remove(list, 1)
			end
		end
		last = health
	end)
end

local function hookCharacter(model)
	if characters[model] or not model:IsA("Model") then
		return
	end

	local charTrove = Trove.new()
	local animators = {}
	characters[model] = charTrove
	charTrove:Add(function()
		table.clear(animators)
	end)

	local function check(inst)
		if inst:IsA("Animator") then
			hookAnimator(model, charTrove, animators, inst)
		elseif inst:IsA("Animation") then
			Names.add(inst)
		elseif inst:IsA("Humanoid") and inst.Parent == model then
			hookHumanoid(model, charTrove, inst)
		end
	end

	charTrove:Connect(model.DescendantAdded, check)
	for _, inst in ipairs(model:GetDescendants()) do
		check(inst)
	end
end

local function unhookAll()
	for model in pairs(characters) do
		unhookCharacter(model)
	end
end

local function isCharacter(model)
	return model:IsA("Model")
		and (
			Players:GetPlayerFromCharacter(model) ~= nil
			or model:FindFirstChildOfClass("Humanoid") ~= nil
			or model:FindFirstChildOfClass("AnimationController") ~= nil
		)
end

local function tryHookChild(folder, model)
	if folder ~= workspace or isCharacter(model) then
		hookCharacter(model)
	end
end

local function watchFolder(folder)
	if folder == Tracker.current then
		return
	end
	if folderTrove then
		folderTrove:Clean()
	end
	unhookAll()
	Tracker.current = folder
	folderTrove = Trove.new()
	if not folder then
		return
	end

	folderTrove:Connect(folder.ChildAdded, function(model)
		if folder == workspace then
			task.defer(tryHookChild, folder, model)
		else
			hookCharacter(model)
		end
	end)
	folderTrove:Connect(folder.ChildRemoved, unhookCharacter)
	folderTrove:Connect(folder.AncestryChanged, function()
		if not folder:IsDescendantOf(game) then
			watchFolder(nil)
		end
	end)

	for _, model in ipairs(folder:GetChildren()) do
		tryHookChild(folder, model)
	end
end

local function findFolder()
	local name = Config.AnimationLogger.ScanFolder
	if name and name ~= "" and name ~= "Auto" then
		return workspace:FindFirstChild(name)
	end
	local character = LocalPlayer.Character
	local parent = character and character.Parent
	if parent and parent:IsDescendantOf(workspace) or parent == workspace then
		return parent
	end
end

function Tracker.folder()
	return Tracker.current or findFolder()
end

function Tracker.start(trove)
	trove:Connect(Names.Updated, function()
		Logger.applyNames(Names.get)
	end)
	Names.start(trove)

	local function update()
		local folder = findFolder()
		if folder then
			watchFolder(folder)
		end
	end

	local charTrove = trove:Extend()
	local function onCharacter(character)
		charTrove:Clean()
		if character then
			charTrove:Connect(character.AncestryChanged, function()
				task.defer(update)
			end)
		end
		task.defer(update)
	end

	trove:Connect(LocalPlayer.CharacterAdded, onCharacter)
	trove:Connect(workspace.ChildAdded, function(child)
		if not Tracker.current then
			task.defer(update)
		elseif child.Name == Config.AnimationLogger.ScanFolder then
			task.defer(update)
		end
	end)
	onCharacter(LocalPlayer.Character)
	update()

	trove:Add(function()
		watchFolder(nil)
		if folderTrove then
			folderTrove:Clean()
			folderTrove = nil
		end
		Tracker.current = nil
	end)
end

return Tracker
end

__modules["Features/AnimationLogger"] = function()
local Services = require("Util/Services")
local Clipboard = require("Util/Clipboard")
local LazyDropdown = require("Util/LazyDropdown")
local ConfirmButton = require("Util/ConfirmButton")
local Shorten = require("Util/Shorten")
local Config = require("Config")
local Logger = require("Features/AnimationLogger/Logger")
local Scanner = require("Features/AnimationLogger/Scanner")
local Preview = require("Features/AnimationLogger/Preview")
local Exporter = require("Features/AnimationLogger/Exporter")
local Tracker = require("Features/AnimationLogger/Tracker")
local PreviewWindow = require("Features/AnimationLogger/PreviewWindow")
local Sources = require("Features/AutoReact/Sources")

local LocalPlayer = Services.Players.LocalPlayer

local MAX_LINE = 38

local AnimationLogger = {
	Title = "Animations",
	Icon = "film",
	IgnoreOptions = { "Search", "AnimList", "AnimShow" },
}

local function label(entry)
	return string.format("%s [%s]", entry.name, entry.id)
end

local function buildLogging(Tab, state, notify)
	local Logging = Tab:AddGroupbox({ Name = "Logging", Side = "Right" })

	Logging:AddToggle({
		Text = "Pause logging",
		Flag = "Paused",
		Default = false,
		Callback = function(value)
			Logger.paused = value
			state.summaryDirty = true
		end,
	})

	Logging:AddToggle({
		Text = "Skip looped animations",
		Flag = "SkipLooped",
		Default = Tracker.skipLooped,
		Callback = function(value)
			Tracker.skipLooped = value
		end,
	})

	Logging:AddToggle({
		Text = "Notify on new animation",
		Flag = "NotifyNew",
		Default = false,
		Callback = function(value)
			state.notify = value
		end,
	})

	Logging:AddButton({
		Text = "Scan game",
		Callback = function()
			local found = Scanner.scan()
			notify("Scan finished", string.format("%d new animation(s) found", found))
		end,
	})

	ConfirmButton(Logging, "Clear log", Logger.clear)
end

local function buildExport(Tab, currentList, notify)
	local Export = Tab:AddGroupbox({ Name = "Export", Side = "Right" })

	Export:AddLabel({
		Text = "Uses the search and filter from the list.",
		Wrap = true
	})

	Export:AddButton({
		Text = "Copy all shown",
		Callback = function()
			local shown = currentList()
			local ok = Clipboard.copy(Exporter.toText(shown))
			notify(ok and "Copied" or "Clipboard unavailable", string.format("%d animation(s)", #shown))
		end,
	})

	Export:AddButton({
		Text = "Save to file",
		Callback = function()
			local ok, result = Exporter.save(currentList())
			notify(ok and "Saved" or "Save failed", result)
		end,
	})
end

function AnimationLogger.build(Tab, ctx)
	local Sense, trove, notify = ctx.Sense, ctx.trove, ctx.notify
	PreviewWindow.setLibrary(Sense)

	local state = {
		search = "",
		group = nil,
		onlyMe = false,
		notify = false,
		selectedId = nil,
		labelToId = {},
		summaryDirty = true,
		detailsDirty = true,
	}

	local function currentList()
		return Logger.list({
			text = state.search,
			group = state.group,
			onlyOwner = state.onlyMe and LocalPlayer.Name or nil,
		})
	end

	local function selected()
		return state.selectedId and Logger.get(state.selectedId)
	end

	local list
	local function changed()
		state.summaryDirty = true
		if list then
			list.markDirty()
		end
	end

	local Log = Tab:AddGroupbox({ Name = "Logged animations", Side = "Left" })

	local summary = Log:AddLabel({ Text = "0 logged" })
	local status = Log:AddLabel({ Text = "Listening for animations..." })

	Log:AddTextbox({
		Text = "Search",
		Flag = "Search",
		Placeholder = "name, id or player",
		Callback = function(text)
			state.search = text:lower()
			changed()
		end,
	})

	local groups = { "All" }
	table.move(Sources.GROUPS, 1, #Sources.GROUPS, 2, groups)

	Log:AddDropdown({
		Text = "Show",
		Flag = "AnimShow",
		Options = groups,
		Default = "All",
		Callback = function(value)
			state.group = value ~= "All" and value or nil
			changed()
		end,
	})

	Log:AddToggle({
		Text = "Only my animations",
		Flag = "OnlyMe",
		Default = false,
		Callback = function(value)
			state.onlyMe = value
			changed()
		end,
	})

	local dropdown = Log:AddDropdown({
		Text = "Animation",
		Flag = "AnimList",
		Options = {},
		Callback = function(value)
			local previous = state.selectedId
			state.selectedId = value and state.labelToId[value] or state.selectedId
			state.detailsDirty = true

			local e = selected()
			if e and e.id ~= previous and PreviewWindow.isOpen() then
				PreviewWindow.show(e)
			end
		end,
	})

	list = LazyDropdown.wrap(dropdown, function()
		local values, labelToId = {}, {}
		local current = selected()

		local function add(e)
			local text = label(e)
			table.insert(values, text)
			labelToId[text] = e.id
		end

		for i, e in ipairs(currentList()) do
			if i > Config.AnimationLogger.MaxDropdownItems then
				break
			end
			add(e)
		end
		if current and not labelToId[label(current)] then
			add(current)
		end
		state.labelToId = labelToId

		return values
	end, function()
		local e = selected()

		return e and label(e)
	end)

	local details = {
		Log:AddLabel({ Text = "Nothing selected." }),
		Log:AddLabel({ Text = "" }),
		Log:AddLabel({ Text = "" }),
		Log:AddLabel({ Text = "" }),
	}

	local lastSummary, lastDetails
	local function updateSummary()
		local shown = #currentList()
		local max = Config.AnimationLogger.MaxDropdownItems
		local counts = string.format("%d logged, %d shown", Logger.count, shown)
		if shown > max then
			counts = string.format("%d logged, %d match, newest %d listed", Logger.count, shown, max)
		end

		local text = Logger.paused and "Logging is paused." or "Listening for animations..."
		if counts .. text ~= lastSummary then
			lastSummary = counts .. text
			summary:Set(counts)
			status:Set(text)
		end
	end

	local function detailLines()
		local e = selected()
		if not e then
			return { "Nothing selected.", "", "", "" }
		end

		local owners = #e.ownerList > 0 and "Played by: " .. table.concat(e.ownerList, ", ")

		return {
			Shorten(e.name, MAX_LINE),
			"ID: " .. e.id,
			owners and Shorten(owners, MAX_LINE) or (e.fromGame and "In the game files, not seen yet" or "Saved, not played yet"),
			"Times played: " .. e.plays
		}
	end

	local function updateDetails()
		local lines = detailLines()
		local text = table.concat(lines, "\n")
		if text ~= lastDetails then
			lastDetails = text
			for i, line in ipairs(lines) do
				details[i]:Set(line)
			end
		end
	end

	local function withSelected(fn)
		return function()
			local e = selected()
			if not e then
				notify("No animation selected", "Pick one from the list first.")
				return
			end
			fn(e)
		end
	end

	local Actions = Tab:AddGroupbox({ Name = "Selected animation", Side = "Left" })

	Actions:AddButton({
		Text = "Open preview window",
		Callback = function()
			local e = selected()
			if e then
				PreviewWindow.show(e)
			else
				PreviewWindow.open()
			end
		end,
	})

	Actions:AddButton({
		Text = "Play on me",
		Callback = withSelected(function(e)
			local ok, err = Preview.play(e.id)
			if not ok then
				notify("Couldn't play", err)
			end
		end),
	})

	Actions:AddButton({ Text = "Stop playing", Callback = Preview.stop })

	Actions:AddButton({
		Text = "Copy ID",
		Callback = withSelected(function(e)
			local ok = Clipboard.copy("rbxassetid://" .. e.id)
			notify(ok and "Copied" or "Clipboard unavailable", e.id)
		end),
	})

	Actions:AddButton({
		Text = "Copy number only",
		Callback = withSelected(function(e)
			local ok = Clipboard.copy(e.id)
			notify(ok and "Copied" or "Clipboard unavailable", e.id)
		end),
	})

	buildLogging(Tab, state, notify)
	buildExport(Tab, currentList, notify)

	trove:Connect(Logger.Added, function(entry)
		changed()
		local now = os.clock()
		if state.notify and now - (state.lastNotify or 0) > 0.5 then
			state.lastNotify = now
			notify("New animation", label(entry))
		end
	end)
	trove:Connect(Logger.Updated, function(entry, didChange)
		if didChange then
			changed()
		end
		if entry.id == state.selectedId then
			state.detailsDirty = true
		end
	end)
	trove:Connect(Logger.Loaded, function()
		changed()
		state.detailsDirty = true
	end)
	trove:Connect(Logger.Cleared, function()
		state.selectedId = nil
		state.detailsDirty = true
		changed()
		list.rebuild()
	end)

	trove:Spawn(function()
		while true do
			if state.summaryDirty then
				state.summaryDirty = false
				pcall(updateSummary)
			end
			if state.detailsDirty then
				state.detailsDirty = false
				pcall(updateDetails)
			end
			task.wait(Config.AnimationLogger.RefreshInterval)
		end
	end)

	Logger.load()
	Tracker.start(trove)
	trove:Add(Preview.stop)
	trove:Add(PreviewWindow.destroy)
end

function AnimationLogger.status()
	return {
		string.format("Animations: %d logged%s", Logger.count, Logger.paused and " (paused)" or "")
	}
end

return AnimationLogger
end

__modules["Features/AutoFarm/Bite"] = function()
local Pages = require("Features/AutoFarm/Pages")

-- The reel screen flashes in the colour of what's on the hook, before you land it.
local GOLD = Color3.fromRGB(255, 180, 40) -- the game's colour for Mythical
local CLOSE = 0.02
local CLEAR = 0.99

local Bite = {}

local function flashFrame()
	local root = Pages.folder()
	local page = root and root:FindFirstChild("FishingReel")
	local main = page and page:FindFirstChild("Main")

	return main and main:FindFirstChild("RarityFlash")
end

local function gold(color)
	return math.abs(color.R - GOLD.R) < CLOSE
		and math.abs(color.G - GOLD.G) < CLOSE
		and math.abs(color.B - GOLD.B) < CLOSE
end

-- Returns a function to call now and then, so it keeps up if the game rebuilds the screen.
function Bite.watcher(trove, onMythical)
	local watched, connection

	local function drop()
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end
	trove:Add(drop)

	return function()
		local found = flashFrame()
		if found == watched then
			return
		end
		drop()
		watched = found
		if not found then
			return
		end

		local clear = found.BackgroundTransparency >= CLEAR
		connection = found:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
			local was = clear
			clear = found.BackgroundTransparency >= CLEAR
			if was and not clear and gold(found.BackgroundColor3) then
				onMythical()
			end
		end)
	end
end

return Bite
end

__modules["Features/AutoFarm/Fish"] = function()
local Services = require("Util/Services")
local Signal = require("Packages/Signal")
local Pages = require("Features/AutoFarm/Pages")
local Press = require("Features/AutoFarm/Press")
local Minigames = require("Features/AutoFarm/Minigames")

local LocalPlayer = Services.Players.LocalPlayer

local REST = 2.5
local BITE = 25
local REEL = 8
local METER_WAIT = 3
local CAST_TRIES = 3

local Fish = {
	enabled = false,
	casts = 0,
	Stopped = Signal.new()
}

local nextCast = 0
local tries = 0

function Fish.start()
	nextCast, tries = 0, 0
	Fish.casts = 0
	Fish.enabled = true
end

function Fish.stop(reason)
	if Fish.enabled then
		Fish.enabled = false
		Fish.Stopped:Fire(reason)
	end
end

function Fish.shaken()
	nextCast = os.clock() + REEL
end

function Fish.reeled()
	nextCast = os.clock() + REST
end

local function holdRod()
	local rod, held = Pages.rod()
	if not rod then
		return false
	end
	if held then
		return true
	end

	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:EquipTool(rod)
		task.wait(0.6)
	end
	rod, held = Pages.rod()

	return rod ~= nil and held
end

local function wanted()
	return Fish.enabled
end

local function cast()
	if not holdRod() then
		Fish.stop("Get a fishing rod first.")

		return
	end

	tries += 1
	if tries > CAST_TRIES then
		Fish.stop("Casting didn't work. Face the water and check that you still have bait.")

		return
	end

	local spot = Press.emptySpot()
	if not spot then
		Fish.stop("Something covers the whole screen, so it can't cast.")

		return
	end

	Press.mouseDown(spot)
	local untilTime = os.clock() + METER_WAIT
	local meter
	while not meter and os.clock() < untilTime and Fish.enabled do
		task.wait()
		meter = Pages.open("FishingCastMeter")
	end

	if not meter then
		Press.mouseUp()
		nextCast = os.clock() + REST

		return
	end

	Minigames.playCast(meter, wanted)
	tries = 0
	Fish.casts += 1
	nextCast = os.clock() + BITE
end

function Fish.step()
	if Fish.enabled and os.clock() >= nextCast then
		cast()
	end
end

return Fish
end

__modules["Features/AutoFarm/Gourd"] = function()
local Services = require("Util/Services")
local Press = require("Features/AutoFarm/Press")

local RunService = Services.RunService

-- D-pad keys: the game's own gourd binding takes them, so the character doesn't walk
local KEYS = {
	Top = Enum.KeyCode.DPadUp,
	Left = Enum.KeyCode.DPadLeft,
	Bottom = Enum.KeyCode.DPadDown,
	Right = Enum.KeyCode.DPadRight
}

-- the game calls a note great above 0.95, good above 0.85, and takes it away at 1
local HIT_AT = 0.952
local GOOD_AT = 0.87

-- a note's place along the game's curve is x = -(1.533 u^2 + 4.2 u), u being the flight left
local CURVE_A = 1.533
local CURVE_B = 4.2

local MASH_GAP = 0.07
local MASH_JITTER = 0.05
local MASH_LIMIT = 100

local Gourd = {}

function Gourd.progress(x)
	return 1 - (math.sqrt(CURVE_B ^ 2 - 4 * CURVE_A * x) - CURVE_B) / (2 * CURVE_A)
end

local function hitNotes(page, pressed, seen)
	for name, code in KEYS do
		local arrow = page:FindFirstChild(name)
		for _, note in arrow and arrow:GetChildren() or {} do
			if note.Name ~= "Hit" or pressed[note] then
				continue
			end

			local progress = Gourd.progress(note.Position.X.Scale)
			local step = progress - (seen[note] or progress)
			seen[note] = progress

			-- at a very low frame rate the next frame may be too late, so a good beats nothing
			if progress >= HIT_AT or (progress >= GOOD_AT and progress + step * 1.25 >= 1) then
				pressed[note] = true
				Press.down(code)
			end
		end
	end
end

-- the game hides the arrows when the mashing starts
local function mashing(page)
	local mash = page:FindFirstChild("Mash")
	local arrow = page:FindFirstChild("Top")

	return mash and mash.Visible and not (arrow and arrow.Visible) and mash
end

function Gourd.play(page, wanted)
	local pressed, seen = {}, {}
	local mashes, nextMash = 0, 0
	local done = false

	while page.Parent and wanted() do
		Press.lift()

		local mash = mashing(page)
		if mash then
			local inner = mash:FindFirstChild("Inner")
			done = not inner or not inner.Visible
			if done or mashes >= MASH_LIMIT then
				break
			end
			if os.clock() >= nextMash then
				Press.down(KEYS.Top)
				mashes += 1
				nextMash = os.clock() + MASH_GAP + math.random() * MASH_JITTER
			end
		else
			hitNotes(page, pressed, seen)
		end

		RunService.Heartbeat:Wait()
	end

	Press.lift()

	return done
end

return Gourd
end

__modules["Features/AutoFarm/Minigames"] = function()
local Services = require("Util/Services")
local Pages = require("Features/AutoFarm/Pages")
local Press = require("Features/AutoFarm/Press")

local RunService = Services.RunService

local LOOK_AHEAD = 0.2
local BAND = 0.02
local STUCK_AFTER = 0.2
local STUCK_MOVE = 0.004
local TOP = 0.85
local SHAKE_RETRY = 0.7

local Minigames = {
	catches = 0
}

function Minigames.brain()
	local hold = false
	local lastX, lastLine, lastAt
	local lineSpeed = 0

	return function(x, line, now)
		local speed = 0
		if lastAt and now > lastAt then
			local dt = now - lastAt
			speed = (x - lastX) / dt
			lineSpeed = lineSpeed * 0.6 + (line - lastLine) / dt * 0.4
		end
		lastX, lastLine, lastAt = x, line, now

		local gap = (line + lineSpeed * LOOK_AHEAD) - (x + speed * LOOK_AHEAD)
		if gap > BAND then
			hold = true
		elseif gap < -BAND then
			hold = false
		end

		return hold
	end
end

function Minigames.playBar(page, wanted)
	local bar, line = Pages.bar(page)
	if not bar or not line then
		return false
	end

	local think = Minigames.brain()
	local holding = false
	local heldAt, heldFrom = 0, 0
	Press.guard(true)

	while Pages.isOpen(page) and wanted() do
		local now = os.clock()
		local x = bar.Position.X.Scale
		local hold = think(x, line.Position.X.Scale, now)
		if hold and holding and now - heldAt > STUCK_AFTER then
			if x - heldFrom < STUCK_MOVE and x < TOP then
				hold = false
			end
			heldAt, heldFrom = now, x
		end
		if hold ~= holding then
			holding = hold
			heldAt, heldFrom = now, x
			Press.hold(hold)
		end

		RunService.Heartbeat:Wait()
	end

	Press.hold(false)
	Press.guard(false)

	return not Pages.isOpen(page)
end

function Minigames.playCast(page, wanted)
	local perfect, _, fill = Pages.bar(page)
	if not perfect or not fill then
		return false
	end

	local last = fill.Size.X.Scale
	while Pages.isOpen(page) and wanted() do
		local now = fill.Size.X.Scale
		local step = math.max(now - last, 0)
		last = now
		if step > 0 and now + step / 2 >= perfect.Position.X.Scale then
			break
		end

		RunService.Heartbeat:Wait()
	end
	Press.mouseUp()

	return true
end

function Minigames.playShake(page, wanted)
	local last, tappedAt, tries = nil, 0, 0
	Press.guard(true)

	while Pages.isOpen(page) and wanted() do
		local circle = page:FindFirstChild("ShakeCircle", true)
		if circle and (circle ~= last or os.clock() - tappedAt > SHAKE_RETRY) then
			tries = circle == last and tries + 1 or 0
			last = circle
			task.wait(0.12 + math.random() * 0.12)
			if circle:IsDescendantOf(page) then
				if tries % 2 == 0 then
					Press.tap()
				else
					Press.click(circle)
				end
			end
			tappedAt = os.clock()
		end

		RunService.Heartbeat:Wait()
	end

	Press.guard(false)
end

return Minigames
end

__modules["Features/AutoFarm/Pages"] = function()
local Services = require("Util/Services")
local Config = require("Config")

local LocalPlayer = Services.Players.LocalPlayer

local Pages = {}

local moneyLabel
local folder

local function walk(root, path)
	for name in path:gmatch("[^%.]+") do
		root = root and root:FindFirstChild(name)
	end

	return root
end

local function playerGui()
	return LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

function Pages.folder()
	if not folder or not folder.Parent then
		folder = walk(playerGui(), Config.AutoFarm.Minigames)
	end

	return folder
end

-- the server sends the gourd game as its own ScreenGui and removes it afterwards
function Pages.gourd()
	local gui = playerGui()
	local page = gui and gui:FindFirstChild(Config.AutoFarm.Gourd)

	return page and page:FindFirstChild("Mash") and page:FindFirstChild("Top") and page or nil
end

function Pages.isOpen(page)
	return page ~= nil and page.Parent ~= nil and page.Visible
end

function Pages.open(name)
	local root = Pages.folder()
	local page = root and root:FindFirstChild(name)

	return Pages.isOpen(page) and page or nil
end

function Pages.bar(page)
	local holder = walk(page, "Main.MainBarHolder")
	if not holder then
		return nil
	end

	return holder:FindFirstChild("Bar"), holder:FindFirstChild("Marker"), holder:FindFirstChild("FillBar")
end

local function plain(text)
	return (text:gsub("<[^>]+>", ""))
end

function Pages.question()
	local root = walk(playerGui(), Config.AutoFarm.Questions)
	for _, frame in root and root:GetChildren() or {} do
		local buttons = walk(frame, "Main.Buttons")
		local title = walk(frame, "Topbar.Title")
		if buttons and title then
			local question = {
				frame = frame,
				title = plain(title.Text),
				buttons = {}
			}
			for _, button in buttons:GetChildren() do
				if button:IsA("TextButton") then
					question.buttons[button.Name] = {
						gui = button,
						crossed = button.Text:find("<s>", 1, true) ~= nil
					}
				end
			end

			local words = {}
			local flow = walk(frame, "Main.DescriptionFlow")
			for _, label in flow and flow:GetDescendants() or {} do
				if label:IsA("TextLabel") then
					table.insert(words, plain(label.Text))
				end
			end
			question.text = (table.concat(words, " "):gsub("%s+", " "))

			return question
		end
	end

	return nil
end

function Pages.yen()
	if not moneyLabel or not moneyLabel:IsDescendantOf(game) then
		local menu = walk(playerGui(), Config.AutoFarm.MoneyMenu)
		local money = menu and menu:FindFirstChild("Money", true)
		moneyLabel = money and money:FindFirstChild("Content")
	end

	return moneyLabel and tonumber((moneyLabel.Text:gsub("[^%d]", ""))) or nil
end

local function root()
	local character = LocalPlayer.Character

	return character and character:FindFirstChild("HumanoidRootPart")
end

function Pages.station()
	local stations = workspace:FindFirstChild(Config.AutoFarm.Stations)
	local mine = root()
	if not stations or not mine then
		return nil
	end

	local best, bestDistance
	for _, prompt in stations:GetDescendants() do
		if prompt:IsA("ProximityPrompt") and prompt.ObjectText:lower():find("training", 1, true) then
			local part = prompt.Parent
			local distance = part and part:IsA("BasePart") and (part.Position - mine.Position).Magnitude
			if distance and (not best or distance < bestDistance) then
				best, bestDistance = prompt, distance
			end
		end
	end

	return best, bestDistance
end

-- the luckiest rod you carry, and whether it's the one in your hand
function Pages.rod()
	local character = LocalPlayer.Character
	local best, bestLuck, held
	for _, holder in { character, LocalPlayer:FindFirstChildOfClass("Backpack") } do
		for _, tool in holder:GetChildren() do
			if tool:IsA("Tool") and tool.Name:find("Rod", 1, true) then
				-- one the list doesn't know yet still beats having none
				local luck = Config.AutoFarm.RodLuck[tool.Name] or -1
				if not best or luck > bestLuck then
					best, bestLuck, held = tool, luck, holder == character
				end
			end
		end
	end

	return best, held
end

return Pages
end

__modules["Features/AutoFarm/Press"] = function()
local Services = require("Util/Services")

local ContextActionService = Services.ContextActionService
local CoreGui = Services.CoreGui
local GuiService = Services.GuiService
local UserInputService = Services.UserInputService
local VirtualInputManager = Services.VirtualInputManager
local LocalPlayer = Services.Players.LocalPlayer

local HOLD_KEY = Enum.KeyCode.ButtonR2
local TAP_KEY = Enum.KeyCode.ButtonA
local GUARD_ACTION = "w_wFarmKeys"
local GUARD_PRIORITY = Enum.ContextActionPriority.High.Value + 900
local SPOTS = {
	Vector2.new(0.5, 0.45),
	Vector2.new(0.5, 0.3),
	Vector2.new(0.3, 0.45),
	Vector2.new(0.7, 0.45),
	Vector2.new(0.2, 0.7),
	Vector2.new(0.8, 0.7)
}

local Press = {
	menu = nil
}

local guarded = false
local holding = false
local mouseAt = nil
local tapped = {}

local function sendKey(down, code)
	pcall(VirtualInputManager.SendKeyEvent, VirtualInputManager, down, code, false, game)
end

local function sendMouse(down, point)
	pcall(VirtualInputManager.SendMouseButtonEvent, VirtualInputManager, point.X, point.Y, 0, down, game, 1)
end

local function sink()
	return Enum.ContextActionResult.Sink
end

function Press.guard(value)
	if value == guarded then
		return
	end

	guarded = value
	if value then
		ContextActionService:BindActionAtPriority(GUARD_ACTION, sink, false, GUARD_PRIORITY, HOLD_KEY, TAP_KEY)
	else
		ContextActionService:UnbindAction(GUARD_ACTION)
	end
end

function Press.hold(value)
	if value ~= holding then
		holding = value
		sendKey(value, HOLD_KEY)
	end
end

-- a key held until the next lift
function Press.down(code)
	tapped[code] = true
	sendKey(true, code)
end

function Press.lift()
	for code in tapped do
		sendKey(false, code)
	end
	table.clear(tapped)
end

function Press.tap()
	sendKey(true, TAP_KEY)
	task.wait(0.04)
	sendKey(false, TAP_KEY)
end

local function underMenu(at)
	for _, frame in Press.menu and Press.menu:GetChildren() or {} do
		if frame:IsA("GuiObject") and frame.Visible and frame.Name ~= "Overlay" then
			local offset = at - frame.AbsolutePosition
			if offset.X >= 0 and offset.Y >= 0 and offset.X <= frame.AbsoluteSize.X and offset.Y <= frame.AbsoluteSize.Y then
				return true
			end
		end
	end

	return false
end

local function blocked(point)
	local inset = GuiService:GetGuiInset()
	if underMenu(point - inset) then
		return true
	end

	for _, root in { LocalPlayer:FindFirstChildOfClass("PlayerGui"), CoreGui } do
		local ok, objects = pcall(root.GetGuiObjectsAtPosition, root, point.X - inset.X, point.Y - inset.Y)
		for _, object in ok and objects or {} do
			if object.Active or object:IsA("GuiButton") then
				return true
			end
		end
	end

	return false
end

function Press.emptySpot()
	local camera = workspace.CurrentCamera
	local mouse = UserInputService:GetMouseLocation()
	if not camera then
		return nil
	end

	local screen = camera.ViewportSize
	local onScreen = mouse.X > 5 and mouse.Y > 60 and mouse.X < screen.X - 5 and mouse.Y < screen.Y - 5
	if onScreen and not blocked(mouse) then
		return mouse
	end

	for _, spot in SPOTS do
		local point = Vector2.new(math.floor(screen.X * spot.X), math.floor(screen.Y * spot.Y))
		if not blocked(point) then
			return point
		end
	end

	return nil
end

function Press.mouseDown(point)
	mouseAt = point
	sendMouse(true, point)
end

function Press.mouseUp()
	sendMouse(false, mouseAt or UserInputService:GetMouseLocation())
	mouseAt = nil
end

function Press.click(button)
	local inset = GuiService:GetGuiInset()
	local point = button.AbsolutePosition + button.AbsoluteSize / 2 + inset
	point = Vector2.new(math.floor(point.X), math.floor(point.Y))

	local menu = Press.menu
	local shown = menu ~= nil and menu.Enabled
	if shown then
		menu.Enabled = false
	end

	sendMouse(true, point)
	task.wait(0.06)
	sendMouse(false, point)
	task.wait(0.03)

	if shown then
		menu.Enabled = true
	end
end

function Press.prompt(prompt)
	prompt:InputHoldBegin()
	task.wait(prompt.HoldDuration + 0.15)
	prompt:InputHoldEnd()
end

function Press.release()
	Press.lift()
	Press.hold(false)
	Press.guard(false)
	if mouseAt then
		Press.mouseUp()
	end
end

return Press
end

__modules["Features/AutoFarm/Question"] = function()
local Question = {
	BEST = "Best for me",
	DIFFICULTIES = { "Best for me", "Easy", "Medium", "Hard", "Very Hard" },
	ROUNDS = { "1x", "3x", "5x" }
}

local function number(text)
	return tonumber((text:gsub(",", "")))
end

local function readDifficulties(text)
	local list = {}
	for name, price, efficiency in text:gmatch("([%a ]-)%s*%-%s*Price:[^%d]*([%d,]+)[^%a]*Efficiency:%s*(%d+)%%") do
		table.insert(list, {
			name = name:match("^%s*(.-)%s*$"),
			price = number(price),
			efficiency = tonumber(efficiency)
		})
	end

	return list
end

local function readRounds(text)
	local list = {}
	for count, price in text:gmatch("(%d+)x%s*%-%s*Price:[^%d]*([%d,]+)") do
		table.insert(list, {
			name = count .. "x",
			count = tonumber(count),
			price = number(price)
		})
	end

	return list
end

local function usable(question, option, budget)
	local button = question.buttons[option.name]

	return button ~= nil and not button.crossed and (not budget or option.price <= budget)
end

local function pickDifficulty(question, settings, budget)
	local best
	for _, option in readDifficulties(question.text) do
		if settings.difficulty == Question.BEST then
			if
				usable(question, option, budget)
				and (
					not best
					or option.efficiency > best.efficiency
					or (option.efficiency == best.efficiency and option.price > best.price)
				)
			then
				best = option
			end
		elseif option.name == settings.difficulty then
			best = usable(question, option, budget) and option or nil
		end
	end

	return best
end

local function pickRounds(question, settings, budget)
	local wanted = tonumber(settings.rounds:match("%d+"))
	local best
	for _, option in readRounds(question.text) do
		if option.count <= wanted and usable(question, option, budget) and (not best or option.count > best.count) then
			best = option
		end
	end

	return best
end

function Question.pick(question, settings, budget)
	local title = question.title:upper()
	if title == "TRAINING" then
		local option = pickDifficulty(question, settings, budget)

		return option, option == nil and "difficulty" or nil
	elseif title == "ROUNDS" then
		local option = pickRounds(question, settings, budget)

		return option, option == nil and "rounds" or nil
	end

	return nil, nil
end

return Question
end

__modules["Features/AutoFarm/Train"] = function()
local Signal = require("Packages/Signal")
local Pages = require("Features/AutoFarm/Pages")
local Press = require("Features/AutoFarm/Press")
local Question = require("Features/AutoFarm/Question")

local REST = 4
local BUSY = 40
local MENU_TRIES = 3
local CLICK_TRIES = 3
local CLICK_WAIT = 2

local Train = {
	enabled = false,
	settings = {
		difficulty = Question.BEST,
		rounds = "1x",
		keep = 0
	},
	rounds = 0,
	spent = 0,
	Stopped = Signal.new()
}

local activeAt = 0
local busySince = nil
local tries = 0

local function comma(n)
	local text = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse()

	return (text:gsub("^,", ""))
end

Train.comma = comma

function Train.start()
	activeAt, busySince, tries = 0, nil, 0
	Train.rounds, Train.spent = 0, 0
	Train.enabled = true
end

function Train.stop(reason)
	if Train.enabled then
		Train.enabled = false
		Train.Stopped:Fire(reason)
	end
end

function Train.touch()
	activeAt, busySince = os.clock(), nil
end

local function sameQuestion(question)
	local now = Pages.question()

	return now ~= nil and now.frame == question.frame and now.title == question.title
end

local function click(question, name)
	for _ = 1, CLICK_TRIES do
		local button = question.buttons[name]
		if not button or not button.gui.Parent then
			return true
		end

		Press.click(button.gui)
		local untilTime = os.clock() + CLICK_WAIT
		while os.clock() < untilTime do
			if not sameQuestion(question) then
				return true
			end
			task.wait(0.05)
		end
	end

	return false
end

local function answer()
	task.wait(0.4 + math.random() * 0.3)
	local question = Pages.question()
	if not question or not Train.enabled then
		return
	end

	local settings = Train.settings
	local yen = Pages.yen()
	if settings.keep > 0 and not yen then
		Train.stop("It couldn't read your yen, so it can't tell when to stop.")

		return
	end

	local option, missing = Question.pick(question, settings, yen and yen - settings.keep)
	if missing then
		click(question, "Dismiss")
		if missing == "difficulty" and settings.difficulty ~= Question.BEST then
			Train.stop(string.format("%s isn't available here, or costs more than you allow.", settings.difficulty))
		else
			Train.stop(string.format("Not enough yen for another set while keeping ¥%s.", comma(settings.keep)))
		end

		return
	end
	if not option then
		return
	end

	if not click(question, option.name) then
		Train.stop(string.format("It couldn't press the %s button.", option.name))

		return
	end

	tries = 0
	if option.count then
		Train.spent += option.price
	end
	Train.touch()
end

local function begin()
	local prompt, distance = Pages.station()
	if not prompt or distance > prompt.MaxActivationDistance then
		Train.stop("Stand next to a training station first.")

		return
	end

	local now = os.clock()
	if not prompt.Enabled then
		busySince = busySince or now
		if now - busySince > BUSY then
			Train.stop("The station stayed in use.")
		end

		return
	end

	tries += 1
	if tries > MENU_TRIES then
		Train.stop("The station didn't open its menu.")

		return
	end

	Press.prompt(prompt)
	Train.touch()
end

function Train.step()
	if not Train.enabled then
		return
	end

	if Pages.question() then
		answer()
	elseif os.clock() - activeAt >= REST then
		begin()
	end
end

return Train
end

__modules["Features/AutoFarm"] = function()
local Services = require("Util/Services")
local Pages = require("Features/AutoFarm/Pages")
local Press = require("Features/AutoFarm/Press")
local Minigames = require("Features/AutoFarm/Minigames")
local Gourd = require("Features/AutoFarm/Gourd")
local Question = require("Features/AutoFarm/Question")
local Train = require("Features/AutoFarm/Train")
local Fish = require("Features/AutoFarm/Fish")
local Bite = require("Features/AutoFarm/Bite")
local Alerts = require("Features/Alerts")

local LocalPlayer = Services.Players.LocalPlayer

local TICK = 0.1
local STOP_TIME = 8

local AutoFarm = {
	Title = "Auto farm",
	Icon = "dumbbell",
	IgnoreOptions = { "FarmTrain", "FarmFish" }
}

local settings = {
	playBar = false,
	playGourd = false,
	playFishing = false,
	mythicalAlert = true,
	stopHit = true
}

local lastHealth
local lastGourd

local function wantsBar()
	return settings.playBar or Train.enabled
end

local function wantsGourd()
	return settings.playGourd or Train.enabled
end

local function wantsFishing()
	return settings.playFishing or Fish.enabled
end

local function stopAll(reason)
	Train.stop(reason)
	Fish.stop(reason)
end

local function checkHealth()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local health = humanoid and humanoid.Health or 0
	local before = lastHealth or health
	lastHealth = health

	if not Train.enabled and not Fish.enabled then
		return
	end
	if health <= 0 then
		stopAll("You died.")
	elseif settings.stopHit and health < before - 0.5 then
		stopAll("You got hit.")
	end
end

-- once per screen: the game takes it away a moment after the round ends
local function playGourd()
	local page = wantsGourd() and Pages.gourd()
	if not page or page == lastGourd then
		return
	end

	if Gourd.play(page, wantsGourd) and Train.enabled then
		Train.rounds += 1
	end
	if wantsGourd() then
		lastGourd = page
	end
	Train.touch()
end

local function playOpenPages()
	playGourd()

	local page = wantsBar() and Pages.open("KeepBarOverLine")
	if page then
		if Minigames.playBar(page, wantsBar) and Train.enabled then
			Train.rounds += 1
		end
		Train.touch()
	end

	if not wantsFishing() then
		return
	end

	page = Pages.open("FishingCastMeter")
	if page then
		Minigames.playCast(page, wantsFishing)
	end

	page = Pages.open("FishingShake")
	if page then
		Minigames.playShake(page, wantsFishing)
		Fish.shaken()
	end

	page = Pages.open("FishingReel")
	if page then
		if Minigames.playBar(page, wantsFishing) then
			Minigames.catches += 1
		end
		Fish.reeled()
	end
end

local function tick()
	checkHealth()
	playOpenPages()
	Train.step()
	Fish.step()
end

local function runLoop(trove)
	trove:Spawn(function()
		while true do
			local ok, err = pcall(tick)
			if not ok then
				warn("[w_w] auto farm failed:", err)
				Press.release()
				task.wait(1)
			end
			task.wait(TICK)
		end
	end)

	trove:Add(function()
		Train.enabled = false
		Fish.enabled = false
		Press.release()
	end)
end

local function runToggle(trove, notify, toggle, name, job)
	trove:Connect(job.Stopped, function(reason)
		toggle:Set(false, true)
		if reason then
			notify(name .. " stopped", reason, STOP_TIME)
		end
	end)
end

local function buildTraining(Tab, ctx)
	local Training = Tab:AddGroupbox({ Name = "Training", Side = "Left" })

	Training:AddToggle({
		Text = "Play the bar minigame",
		Description = "Keeps the bar over the line for you whenever the game shows it.",
		Flag = "FarmBar",
		Default = settings.playBar,
		Callback = function(value)
			settings.playBar = value
		end,
	})

	Training:AddToggle({
		Text = "Play the gourd minigame",
		Description = "Hits the gourd notes and does the mashing for you whenever the game shows them.",
		Flag = "FarmGourd",
		Default = settings.playGourd,
		Callback = function(value)
			settings.playGourd = value
		end,
	})

	local keep = Training:AddToggle({
		Text = "Keep training",
		Description = "Stand next to a station. It pays for a set, plays it and starts the next one.",
		Flag = "FarmTrain",
		Default = false,
		Callback = function(value)
			if value then
				Train.start()
			else
				Train.stop()
			end
		end,
	})
	runToggle(ctx.trove, ctx.notify, keep, "Training", Train)

	Training:AddDropdown({
		Text = "Difficulty",
		Description = "Best for me picks the one that gives you the most experience and that you can pay for.",
		Flag = "FarmDifficulty",
		Options = Question.DIFFICULTIES,
		Default = Train.settings.difficulty,
		Callback = function(value)
			Train.settings.difficulty = value or Question.BEST
		end,
	})

	Training:AddDropdown({
		Text = "Rounds per set",
		Description = "3x adds 10% experience and 5x adds 15%.",
		Flag = "FarmRounds",
		Options = Question.ROUNDS,
		Default = Train.settings.rounds,
		Callback = function(value)
			Train.settings.rounds = value or "1x"
		end,
	})

	Training:AddSlider({
		Text = "Never go below",
		Flag = "FarmKeepYen",
		Suffix = " yen",
		Default = Train.settings.keep,
		Min = 0,
		Max = 500000,
		Step = 5000,
		Callback = function(value)
			Train.settings.keep = value
		end,
	})

	return Training:AddLabel({ Text = "Rounds played: 0" })
end

local function buildFishing(Tab, ctx)
	local Fishing = Tab:AddGroupbox({ Name = "Fishing", Side = "Right" })

	Fishing:AddToggle({
		Text = "Play the fishing minigames",
		Description = "Lets go of your cast at the perfect spot, clicks the shakes and reels in.",
		Flag = "FarmFishPlay",
		Default = settings.playFishing,
		Callback = function(value)
			settings.playFishing = value
		end,
	})

	local keep = Fishing:AddToggle({
		Text = "Keep fishing",
		Description = "Face the water with a rod and bait. It takes out your best rod and casts again after every catch.",
		Flag = "FarmFish",
		Default = false,
		Callback = function(value)
			if value then
				Fish.start()
			else
				Fish.stop()
			end
		end,
	})
	runToggle(ctx.trove, ctx.notify, keep, "Fishing", Fish)

	Fishing:AddToggle({
		Text = "Sound on a mythical bite",
		Description = "Rings when the reel flashes gold: a mythical fish or a Fallen Warrior piece.",
		Flag = "FarmFishMythical",
		Default = settings.mythicalAlert,
		Callback = function(value)
			settings.mythicalAlert = value
		end,
	})

	return Fishing:AddLabel({ Text = "Casts: 0" })
end

local function buildSafety(Tab)
	local Safety = Tab:AddGroupbox({ Name = "Safety", Side = "Right" })

	Safety:AddToggle({
		Text = "Stop if I get hit",
		Flag = "FarmStopHit",
		Default = settings.stopHit,
		Callback = function(value)
			settings.stopHit = value
		end,
	})
end

local function trainText()
	return string.format("Rounds played: %d, spent ¥%s", Train.rounds, Train.comma(Train.spent))
end

local function fishText()
	return string.format("Casts: %d, reeled in: %d", Fish.casts, Minigames.catches)
end

function AutoFarm.build(Tab, ctx)
	Press.menu = ctx.Sense and ctx.Sense.Gui or nil

	local trainLabel = buildTraining(Tab, ctx)
	local fishLabel = buildFishing(Tab, ctx)
	buildSafety(Tab)

	local watchBite = Bite.watcher(ctx.trove, function()
		if settings.mythicalAlert then
			Alerts.ring()
			ctx.notify("Mythical bite", "A mythical fish or a Fallen Warrior piece is on the hook.", STOP_TIME)
		end
	end)

	runLoop(ctx.trove)
	-- not part of the farm loop, which is busy for as long as a minigame lasts
	ctx.trove:Spawn(function()
		while true do
			watchBite()
			trainLabel:Set(trainText())
			fishLabel:Set(fishText())
			task.wait(0.5)
		end
	end)
end

function AutoFarm.status()
	return {
		"Auto train: " .. (Train.enabled and string.format("on, %d rounds", Train.rounds) or "off"),
		"Auto fish: " .. (Fish.enabled and string.format("on, %d casts", Fish.casts) or "off")
	}
end

return AutoFarm
end

__modules["Features/AutoReact/Ball"] = function()
local Config = require("Config")
local Path = require("Util/Path")
local Services = require("Util/Services")
local Engine = require("Features/AutoReact/Engine")
local Ready = require("Features/AutoReact/Ready")

local Workspace = Services.Workspace
local RunService = Services.RunService
local UserInputService = Services.UserInputService
local LocalPlayer = Services.Players.LocalPlayer

-- all measured in matches
local HIT = 5 -- studs from you where it counts as a hit
local START_SPEED = 25
local FASTER = 15 -- studs a second it gains with every parry
-- a parry stops the ball for about 0.3 s here, so it can go up a little sooner than in a fight
local SOONER = 0.04

local SAMPLES = 8
local WALK = 40 -- faster than this is a dash or a fling, which won't last
-- One press for each time it comes at you. At high ping it still looks like it's after you for a while
-- once it's parried, and a parry that met nothing isn't back any sooner than this
local AGAIN = 1

-- Parries the ball in Temari Ball. The server puts its place, the time and who it's after on the
-- ball itself.
local Ball = {
	settings = {
		enabled = true,
	},
}

local ball
local target
local samples = {}
local speed = START_SPEED
local nextPress = 0

local function read(now)
	local arena = Path.find(Config.AutoReact.Ball.Arena)
	local current = arena and arena:FindFirstChild(Config.AutoReact.Ball.Name)
	if current ~= ball then
		ball, target = current, nil
		speed = START_SPEED - FASTER
	end
	if not ball then
		return
	end

	local after = ball:GetAttribute("BladeBallTargetUserId")
	if after ~= target then
		target = after
		-- until it's been seen moving
		speed += FASTER
		table.clear(samples)
		nextPress = 0
	end

	local position, t = ball:GetAttribute("NetPos"), ball:GetAttribute("NetT")
	local last = samples[#samples]
	if typeof(position) ~= "Vector3" or type(t) ~= "number" or last and last.t == t then
		return
	end
	table.insert(samples, { position = position, t = t, at = now })
	if #samples > SAMPLES then
		table.remove(samples, 1)
	end
end

-- seconds between a parry pressed now getting to the server and the ball reaching you there. By then
-- the ball is a whole ping further than what you see, while you're where you are on your screen
local function spare(root, now)
	local first, last = samples[1], samples[#samples]
	if not last then
		return nil
	end

	local offset = root.Position - last.position
	local distance = offset.Magnitude
	if distance <= HIT then
		return -1
	end

	local toMe = offset / distance
	local straight = 1
	if #samples >= 3 and last.t > first.t then
		local velocity = (last.position - first.position) / (last.t - first.t)
		if velocity.Magnitude > 1 then
			speed = velocity.Magnitude
			-- it can set off sideways, but always turns to you
			straight = math.max(velocity.Unit:Dot(toMe), 0.5)
		end
	end

	local walk = root.AssemblyLinearVelocity
	local toward = speed * straight
	local closing = toward - (walk.Magnitude < WALK and walk:Dot(toMe) or 0)
	local further = toward * (now - last.at + Engine.ping())

	return (distance - HIT - further) / math.max(closing, 1)
end

local function step(dt)
	local playing = Ball.settings.enabled and Workspace:GetAttribute("ActiveBladeBall") == true
	-- a parry spent on somebody's swing is missing when the ball comes
	Engine.paused = playing
	if not playing then
		ball = nil
		return
	end

	local now = os.clock()
	read(now)

	local character = LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not ball or target ~= LocalPlayer.UserId or not root or not Engine.settings.enabled then
		return
	end

	local left = spare(root, now)
	local wanted = Engine.early() - Engine.ping() + SOONER
	if not left or left - dt / 2 > wanted or now < nextPress then
		return
	end

	local busy = Ready.busy(character, now)
	-- the game ignores one that gets there during your own swing
	if busy == "swinging" and Ready.swingLeft(now) <= Engine.ping() then
		busy = nil
	end
	if busy or UserInputService:GetFocusedTextBox() then
		return
	end
	if Engine.send("Parry") then
		Engine.hold(Engine.settings.holdTime)
		nextPress = now + AGAIN
	end
end

function Ball.start(trove)
	trove:Connect(RunService.Heartbeat, function(dt)
		local ok, err = pcall(step, dt)
		if not ok then
			warn("[w_w] ball:", err)
		end
	end)
	trove:Add(function()
		Engine.paused = false
	end)
end

return Ball
end

__modules["Features/AutoReact/Engine"] = function()
local Services = require("Util/Services")
local Config = require("Config")
local Signal = require("Packages/Signal")
local Allies = require("Util/Allies")
local Side = require("Util/Side")
local Tracker = require("Features/AnimationLogger/Tracker")
local Reactions = require("Features/AutoReact/Reactions")
local HitboxView = require("Features/AutoReact/HitboxView")
local GameMoves = require("Features/AutoReact/GameMoves")
local Sources = require("Features/AutoReact/Sources")
local Misses = require("Features/AutoReact/Misses")
local Verdict = require("Features/AutoReact/Verdict")
local Ready = require("Features/AutoReact/Ready")
local Rules = require("Features/AutoReact/Rules")

local Players = Services.Players
local RunService = Services.RunService
local Stats = Services.Stats
local ContextActionService = Services.ContextActionService
local VirtualInputManager = Services.VirtualInputManager
local UserInputService = Services.UserInputService
local LocalPlayer = Players.LocalPlayer

local Engine = {
	settings = {
		enabled = false,
		skipOwn = false,
		learn = false,
		fixMarkers = true,
		useLearned = true,
		useSuggested = true,
		useGameMoves = true,
		sources = {
			["Combat swings"] = true,
			["Components"] = true,
			["NPC attacks"] = true
		},
		explain = true,
		learnAction = "Parry",
		range = Config.AutoReact.Range,
		swingReach = Config.AutoReact.SwingReach,
		lead = Config.AutoReact.Lead,
		learnWindow = Config.AutoReact.LearnWindow,
		inputMethod = "Auto",
		pingMode = "Auto",
		pingManual = 0,
		pingScale = 0.5,
		facingOnly = true,
		cancelOnFeint = true,
		dodgeOnCooldown = true,
		feintToParry = true,
		useHitboxes = true,
		hitboxPadding = Config.AutoReact.HitboxPadding,
		facingAngle = 70,
		holdInputs = true,
		holdSkills = false,
		holdTime = Config.AutoReact.HoldTime,
		keys = table.clone(Config.AutoReact.Keys),
	},
	Learned = Signal.new(),
	Fixed = Signal.new(),
	Switched = Signal.new(),
	Missed = Signal.new(),
	lastMiss = nil,
	-- while something else needs your parry, attacks are left alone
	paused = false,
}

local VK = {
	Space = 0x20,
	Tab = 0x09,
	LeftShift = 0xA0,
	RightShift = 0xA1,
	LeftControl = 0xA2,
	RightControl = 0xA3,
	LeftAlt = 0xA4,
	RightAlt = 0xA5,
	Zero = 0x30,
	One = 0x31,
	Two = 0x32,
	Three = 0x33,
	Four = 0x34,
	Five = 0x35,
	Six = 0x36,
	Seven = 0x37,
	Eight = 0x38,
	Nine = 0x39,
}

local HOLD_ACTION = "w_wHoldInputs"
local HOLD_PRIORITY = Enum.ContextActionPriority.High.Value + 1000
-- long enough for a swing you've already started to be nearly over by the press
local HOLD_EARLY = 0.3
-- A press takes a whole ping to count, and the parry then lasts about 0.18 s. This lands the
-- hit inside it with room to spare either way
local PING_MARGIN = 0.08
local PARRY_TIME = 0.18
-- how long the feint key is down once the game allows it, and how far behind it the parry goes
local FEINT_PRESS = 0.05
local FEINT_GAP = 0.01
local PARRY_AGAIN = 0.045
local MOUSE = { MouseButton1 = 0, MouseButton2 = 1, MouseButton3 = 2 }
local SKILL_KEYS = {
	Enum.KeyCode.One,
	Enum.KeyCode.Two,
	Enum.KeyCode.Three,
	Enum.KeyCode.Four,
	Enum.KeyCode.Five,
	Enum.KeyCode.Six,
	Enum.KeyCode.Seven,
	Enum.KeyCode.Eight,
	Enum.KeyCode.Nine,
	Enum.KeyCode.Zero
}

local smoothedPing = nil
local pending = {}
local watching = {}
local watchTrove
local lastFire = {}
local holding = false
local holdUntil = 0
local parrySeen = false
local parryAt = 0
local presses = {}

local function keyCode(name)
	local ok, code = pcall(function()
		return Enum.KeyCode[name]
	end)
	return ok and code or nil
end

local function vkFor(code)
	if VK[code.Name] then
		return VK[code.Name]
	end
	if #code.Name == 1 and code.Name:match("%a") then
		return string.byte(code.Name:upper())
	end
end

local function useKeypress(code)
	local method = Engine.settings.inputMethod
	if method == "VirtualInputManager" then
		return false
	end
	-- keypress types into whatever window is in front, so only use it while that's the game
	if isrbxactive and not isrbxactive() then
		return false
	end
	return keypress ~= nil and keyrelease ~= nil and vkFor(code) ~= nil
end

-- presses the key and returns what lets it go again, the same way it went down
local function press(code)
	if useKeypress(code) then
		local vk = vkFor(code)
		keypress(vk)

		return function()
			keyrelease(vk)
		end
	end

	VirtualInputManager:SendKeyEvent(true, code, false, game)

	return function()
		VirtualInputManager:SendKeyEvent(false, code, false, game)
	end
end

-- the same for a mouse button, numbered from 0
local function pressMouse(button)
	local method = Engine.settings.inputMethod
	local inFront = not isrbxactive or isrbxactive()
	if button == 1 and method ~= "VirtualInputManager" and inFront and mouse2press and mouse2release then
		mouse2press()

		return mouse2release
	end

	local at = UserInputService:GetMouseLocation()
	VirtualInputManager:SendMouseButtonEvent(at.X, at.Y, button, true, game, 0)

	return function()
		VirtualInputManager:SendMouseButtonEvent(at.X, at.Y, button, false, game, 0)
	end
end

local function sink()
	return Enum.ContextActionResult.Sink
end

local function heldInputs()
	local inputs = {
		Enum.UserInputType.MouseButton1,
		Enum.UserInputType.MouseButton2
	}
	if Engine.settings.holdSkills then
		for _, code in SKILL_KEYS do
			local used = false
			for _, name in Engine.settings.keys do
				used = used or keyCode(name) == code
			end
			if not used then
				table.insert(inputs, code)
			end
		end
	end

	return inputs
end

local function setHolding(value)
	if value == holding then
		return
	end

	holding = value
	if value then
		ContextActionService:BindActionAtPriority(HOLD_ACTION, sink, false, HOLD_PRIORITY, table.unpack(heldInputs()))
	else
		ContextActionService:UnbindAction(HOLD_ACTION)
	end
end

local function releaseHold()
	if os.clock() >= holdUntil - 0.005 then
		setHolding(false)
	end
end

function Engine.hold(seconds)
	if not Engine.settings.holdInputs or seconds <= 0 then
		return
	end

	local untilTime = os.clock() + seconds
	if untilTime > holdUntil then
		holdUntil = untilTime
		task.delay(seconds, releaseHold)
	end
	setHolding(true)
end

function Engine.send(action)
	local code = keyCode(Engine.settings.keys[action] or "")
	if not code then
		return false
	end

	local now = os.clock()
	if now - (lastFire[action] or 0) < Config.AutoReact.Cooldown then
		return false
	end
	lastFire[action] = now

	local ok, release = pcall(press, code)
	if not ok then
		return false
	end
	task.delay(0.03, pcall, release)

	return true
end

-- presses the game's feint key for `seconds`, to cancel your own swing
function Engine.feint(seconds)
	local name = Rules.setting("Feint") or "MouseButton2"
	local button = MOUSE[name]
	local code = not button and keyCode(name)
	if not button and not code then
		return false
	end
	-- already held down, so the game feints by itself
	if button and UserInputService:IsMouseButtonPressed(Enum.UserInputType[name]) then
		return true
	end

	-- the input blocking would swallow a feint on the mouse
	setHolding(false)
	local ok, release
	if button then
		ok, release = pcall(pressMouse, button)
	else
		ok, release = pcall(press, code)
	end
	if not ok then
		return false
	end

	task.delay(seconds, function()
		pcall(release)
		if Engine.settings.holdInputs and os.clock() < holdUntil then
			setHolding(true)
		end
	end)

	return true
end

-- A parry sent right as your swing ends can still get there too soon. The game just ignores it then,
-- so it's sent again for as long as one could get there before the hit
local function keepParrying(hitAt)
	task.delay(PARRY_AGAIN, function()
		local character = LocalPlayer.Character
		local code = keyCode(Engine.settings.keys.Parry or "")
		if not code or not character or character:FindFirstChild("Blocking") then
			return
		end
		if os.clock() + Engine.ping() > hitAt then
			return
		end

		local ok, release = pcall(press, code)
		if ok then
			task.delay(0.03, pcall, release)
			keepParrying(hitAt)
		end
	end)
end

local function samplePing()
	local ok, ms = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and type(ms) == "number" and ms > 0 then
		return ms / 1000
	end
	local ok2, seconds = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)
	if ok2 and type(seconds) == "number" and seconds > 0 then
		return seconds * 2
	end
end

function Engine.ping()
	return smoothedPing or samplePing() or 0
end

function Engine.pingOffset()
	local s = Engine.settings
	if s.pingMode == "Manual" then
		return s.pingManual / 1000
	elseif s.pingMode == "Auto" then
		return Engine.ping() * s.pingScale
	end
	return 0
end

-- how long before the marker the key goes down
function Engine.early()
	local s = Engine.settings
	local early = s.lead + Engine.pingOffset()
	if s.pingMode == "Auto" then
		early = math.max(early, Engine.ping() + math.min(s.lead, PING_MARGIN))
	end

	return early
end

local function rootOf(model)
	return model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
end

local function distanceTo(model)
	local mine = rootOf(LocalPlayer.Character)
	local theirs = rootOf(model)
	if not mine or not theirs then
		return math.huge
	end
	return (mine.Position - theirs.Position).Magnitude
end

local HIT_BEFORE = 0.35
local HIT_AFTER = 0.2
local PLAYER_WIDTH = 2
local LEARN_FACING = 100
local LEARN_AMBIGUOUS = 3
local LUNGE = 20
local BLAME_SLACK = 6
local MIN_HIT = 0.1 -- nothing lands in a swing's first moments
local LATER_WINDOW = 6 -- how long an attack is watched for more hits
local STUN_BEFORE = 0.1
local STUN_SETTLE = 0.15
local END_SLACK = 0.1
local LATE_SLACK = 0.05
local MAX_AHEAD = 0.3
local MAX_SPEED = 150
local WALK = 40 -- faster than this is a dash or a fling, which won't last

local function wasHit(model, start)
	for _, at in ipairs(Tracker.damagedAt[model] or {}) do
		if at >= start - HIT_BEFORE and at <= start + HIT_AFTER then
			return true
		end
	end
	return false
end

local function facingMe(model, angle)
	local mine = rootOf(LocalPlayer.Character)
	local theirs = rootOf(model)
	if not mine or not theirs then
		return false
	end
	local offset = mine.Position - theirs.Position
	offset = Vector3.new(offset.X, 0, offset.Z)
	if offset.Magnitude < 0.5 then
		return true
	end
	local look = theirs.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	if look.Magnitude < 0.01 then
		return true
	end
	return look.Unit:Dot(offset.Unit) >= math.cos(math.rad(angle or Engine.settings.facingAngle))
end

local function trackSpeed(track)
	local ok, speed = pcall(function()
		return track.Speed
	end)
	return (ok and speed and speed > 0.01) and speed or 1
end

-- an animation that ran out by itself wasn't cancelled
local function finished(w, now)
	local ok, length = pcall(function()
		return w.track.Length
	end)

	return ok and length ~= nil and length > 0 and w.seen + (now - w.seenAt) * w.rate >= length - END_SLACK
end

-- hurt around the start of a swing that then stopped, or hasn't had time to show it carried on.
-- Damage alone isn't enough: burns and other people's hits don't stop an attack
local function interrupted(w, now)
	for _, at in ipairs(Tracker.damagedAt[w.model] or {}) do
		if at >= w.start - STUN_BEFORE then
			if not w.track.IsPlaying and not finished(w, now) then
				return true
			end
			if at <= w.start + HIT_AFTER and now - at < STUN_SETTLE then
				return true
			end
		end
	end

	return false
end

local function ahead(part, seconds)
	local velocity = part.AssemblyLinearVelocity
	if not velocity or velocity.Magnitude > MAX_SPEED then
		return part.CFrame
	end

	return part.CFrame + velocity * seconds
end

-- how far away an attack with no hitbox can land from
-- how much wider than a player something is. A boss's swings reach further the bigger it is
local function bulk(model)
	local root = rootOf(model)
	local size = root and root.Size

	return size and math.max(size.X / PLAYER_WIDTH, 1) or 1
end

local function rangeOf(id, model)
	local s = Engine.settings
	local size = bulk(model)
	-- distances go by its middle
	local most = s.range + (size - 1) * PLAYER_WIDTH
	if Sources.groupOf(id) ~= Sources.SWINGS then
		return most
	end

	return math.min(most, math.max(s.swingReach * size, Reactions.swingReach(id)))
end

-- whether the hit gets to you, as things stand or carried forward to when it lands
local function reaches(model, hit, seconds, range)
	local mine = rootOf(LocalPlayer.Character)
	local theirs = rootOf(model)
	if not mine or not theirs then
		return false
	end

	for _, after in { 0, seconds } do
		local root = { CFrame = ahead(theirs, after) }
		local me = ahead(mine, after).Position
		if hit then
			if Reactions.inside(Reactions.hitCFrame(root, hit), hit, me, Engine.settings.hitboxPadding) then
				return true
			end
		elseif (me - root.CFrame.Position).Magnitude <= range then
			return true
		end
	end

	return false
end

local function canFire(w, marker, position, now)
	if interrupted(w, now) then
		return false, "stunned"
	end
	if UserInputService:GetFocusedTextBox() then
		return false, "typing"
	end
	if Engine.settings.facingOnly and not w.attempt.faced and not facingMe(w.model) then
		return false, "facing"
	end

	local hit = Engine.settings.useHitboxes and Reactions.hitNear(w.reaction, marker.t)
	local seconds = math.clamp((marker.t - position) / w.speed, 0, MAX_AHEAD)

	if not reaches(w.model, hit, seconds, rangeOf(w.attempt.id, w.model)) then
		return false, hit and "outside" or "left"
	end

	return true
end

-- gives your inputs back early when the press they were blocked for isn't coming
local function unhold(w)
	if w.held == w.next and holdUntil == w.holdTo then
		holdUntil = w.holdFrom
		releaseHold()
	end
end

-- whether to dodge because parry won't be back before this attack lands
local function dodgesInstead(w, marker, position, now)
	local character = LocalPlayer.Character
	local wait = Ready.cooldown(character, now)
	if not Engine.settings.dodgeOnCooldown or not wait or Ready.noDash(character) then
		return false
	end
	-- you're holding block yourself
	local key = keyCode(Engine.settings.keys.Parry or "")
	if key and UserInputService:IsKeyDown(key) then
		return false
	end

	return wait > (marker.t - position) / w.speed - w.latest
		and not Reactions.dodgeFails(w.attempt.id)
end

-- Your own swing is in the way. Feints it if it won't be over in time, and returns whether to
-- send the parry now
local function cancelsSwing(w, marker, position, now)
	if w.parryAt then
		return now >= w.parryAt
	end

	local left = (marker.t - position) / w.speed
	local ping = Engine.ping()
	local swingLeft = Ready.swingLeft(now)
	-- over by the time the parry gets there
	if swingLeft <= ping then
		w.parryAt = now

		return true
	end
	if not Engine.settings.feintToParry or swingLeft <= left - w.latest then
		return false
	end
	local wait = Ready.feintIn(LocalPlayer.Character, now, ping)
	if not wait or wait > left + 0.01 or not Engine.feint(wait - ping + FEINT_PRESS) then
		return false
	end
	w.parryAt = now + wait - ping + FEINT_GAP

	return false
end

-- Whether the parry you sent last is still up when this lands. At high ping the game takes a while to
-- show it, and pressing again would only start another one after it
local function covered(w, marker, position, now)
	local arrives = (lastFire.Parry or -math.huge) + Engine.ping()

	return now + (marker.t - position) / w.speed <= arrives + PARRY_TIME
end

-- returns whether that marker is done with. While a press could still count in time, one that
-- can't be made yet is tried again on the next frame
local function fire(w, marker, position, now)
	local attempt = w.attempt
	local action = marker.action
	local ok, reason = canFire(w, marker, position, now)
	if ok and action == "Dash" then
		reason = Ready.noDash(LocalPlayer.Character)
		ok = not reason
	end
	if ok and action == "Parry" and covered(w, marker, position, now) then
		attempt.reason = nil
		attempt.action = action
		attempt.pressedAt = lastFire.Parry

		return true
	end
	if ok and action == "Parry" then
		reason = Ready.busy(LocalPlayer.Character, now)
		ok = not reason
		if reason == "cooldown" and marker.action == "Parry" and dodgesInstead(w, marker, position, now) then
			action, ok = "Dash", true
		elseif reason == "swinging" then
			ok = cancelsSwing(w, marker, position, now)
		end
	end
	if not ok then
		attempt.reason = reason
		attempt.distance = distanceTo(w.model)
		if position < marker.t - w.latest * w.speed or w.parryAt and now < w.parryAt then
			return false
		end
		unhold(w)

		return true
	end

	if marker.later and not Reactions.tryLater(attempt.id, marker) then
		return true
	end

	local sent = Engine.send(action)
	attempt.reason = nil
	attempt.action = action
	attempt.pressedAt = lastFire[action]
	if sent and action == "Parry" then
		Engine.hold(Engine.settings.holdTime)
		Engine.expect(w)
		if w.parryAt then
			keepParrying(now + (marker.t - position) / w.speed)
		end
	end

	return true
end

-- A thrown attack lands when it gets to you, so that moves along with you
local function aim(w, position)
	local mine = rootOf(LocalPlayer.Character)
	local theirs = rootOf(w.model)
	if not mine or not theirs then
		return
	end

	local flight = w.reaction.flight
	-- it flies from where they let go of it
	if not w.from or position < flight.base then
		w.from = theirs.Position
	end
	local offset = mine.Position - w.from
	local distance = offset.Magnitude
	local velocity = mine.AssemblyLinearVelocity
	local away = 0
	if velocity and distance > 0.1 and velocity.Magnitude < WALK then
		away = velocity:Dot(offset) / distance
	end

	local left = flight.base + flight.per * distance - position
	-- running from it as fast as it flies would never end
	w.markers[1].t = position + left * w.speed / math.max(w.speed - flight.per * away, w.speed / 4)
end

local function advance(w, now)
	local s = Engine.settings
	if not s.enabled or not w.model.Parent or now > w.deadline or now - w.start > 15 then
		return true
	end

	local track = w.track
	local playing = track.IsPlaying
	if playing then
		w.seen, w.seenAt, w.rate = track.TimePosition, now, track.Speed
	elseif s.cancelOnFeint and now - w.start > 0.05 and not finished(w, now) then
		unhold(w)

		return true
	end

	local position
	if w.elapsed then
		position = w.elapsed + now - w.start
	elseif playing then
		position = track.TimePosition
		w.speed = trackSpeed(track)
		w.position, w.at = position, now
		w.deadline = math.max(w.deadline, now + (w.markers[#w.markers].t - position) / w.speed + 1)
	else
		position = w.position + (now - w.at) * w.speed
	end

	if w.thrown then
		aim(w, position)
	end

	local lead = w.early * w.speed
	-- press on the closest frame rather than always the one after
	local slack = w.frame * w.speed / 2
	local marker = w.markers[w.next]
	if marker and marker.action == "Parry" and s.holdInputs and w.held ~= w.next then
		local wait = (marker.t - lead - position) / w.speed
		if wait <= HOLD_EARLY and canFire(w, marker, position, now) then
			w.held = w.next
			w.holdFrom = holdUntil
			Engine.hold(math.max(wait, 0) + s.holdTime)
			w.holdTo = holdUntil
		end
	end
	while marker and position + slack >= marker.t - lead do
		if position > marker.t + LATE_SLACK * w.speed then
			unhold(w)
			w.attempt.reason = "late"
		elseif not fire(w, marker, position, now) then
			break
		end
		w.next += 1
		marker = w.markers[w.next]
	end

	return marker == nil
end

local function step(dt)
	local now = os.clock()
	for i = #watching, 1, -1 do
		local w = watching[i]
		w.frame = math.min(dt or 0, 0.05)

		-- one that breaks is dropped, so it can't stop the rest being parried
		local ok, done = pcall(advance, w, now)
		if not ok then
			warn("[w_w] auto react:", done)
		end
		if not ok or done then
			table.remove(watching, i)
		end
	end

	if #watching == 0 then
		watchTrove:Set("step", nil)
	end
end

local function watch(model, track, r, elapsed, attempt)
	local early = Engine.early()
	local thrown = r.learned and r.flight ~= nil
	local markers = table.clone(r.markers)
	if thrown then
		markers = { table.clone(r.markers[1]) }
	end
	for _, marker in not thrown and r.later or {} do
		table.insert(markers, marker)
	end
	table.sort(markers, function(a, b)
		return a.t < b.t
	end)
	local speed = elapsed and 1 or trackSpeed(track)
	local now = os.clock()
	local w = {
		model = model,
		track = track,
		reaction = r,
		attempt = attempt,
		markers = markers,
		single = #r.markers == 1,
		thrown = thrown,
		elapsed = elapsed,
		next = 1,
		start = now,
		at = now,
		speed = speed,
		position = track.TimePosition,
		seen = track.TimePosition,
		seenAt = now,
		rate = track.Speed,
		frame = 0,
		early = early,
		latest = math.min(early, Engine.ping()),
		deadline = now + markers[#markers].t / speed + 2,
	}

	if advance(w, now) then
		return
	end

	table.insert(watching, w)
	if not watchTrove:Get("step") then
		watchTrove:Set("step", RunService.Heartbeat:Connect(step))
	end
end

local function prune(now)
	for i = #pending, 1, -1 do
		local p = pending[i]
		local window = Engine.settings.learnWindow
		-- a slow attack with a known marker is given until just after it
		if p.lastAt then
			window = math.max(window, p.lastAt + 0.4)
		end
		local over = now - p.start > window
		if p.past then
			over = not p.track.IsPlaying or now - p.start > LATER_WINDOW
		end
		if over or not p.model.Parent then
			table.remove(pending, i)
		end
	end
end

function Engine.reactionFor(id)
	local r = Reactions.get(id)
	local fromGame = Engine.settings.useGameMoves and GameMoves.reaction(id)
	if not fromGame or not r then
		return fromGame or r
	end

	-- the game's own timing beats a guess, or a learned marker you've switched off
	local ownMarkers = #r.markers > 0
		and Reactions.confirmed(r)
		and not r.suggested
		and (Engine.settings.useLearned or not r.learned)
	local ownHits = r.hits ~= nil and #r.hits > 0
	if ownMarkers and ownHits then
		return r
	end

	return {
		name = fromGame.name,
		game = true,
		breaksParry = fromGame.breaksParry,
		realTime = not ownMarkers,
		learned = ownMarkers and r.learned,
		agree = ownMarkers and r.agree,
		landed = ownMarkers and r.landed,
		later = ownMarkers and r.later or nil,
		suggested = ownMarkers and r.suggested,
		markers = ownMarkers and r.markers or fromGame.markers,
		hits = ownHits and r.hits or fromGame.hits
	}
end

local function elapsedIn(track, r)
	return r and r.realTime and track.TimePosition / trackSpeed(track) or nil
end

local function showHitbox(model, track, id, r, mine)
	local shown = r and r.hits and #r.hits > 0 and r or GameMoves.reaction(id)
	if not HitboxView.enabled or not shown or not shown.hits then
		return
	end

	local elapsed = elapsedIn(track, shown)
	HitboxView.follow(model, track, shown, Engine.settings.hitboxPadding, elapsed, mine)
end

-- what rules an attack out wherever anyone is standing
local function ruledOut(id, r)
	local s = Engine.settings
	if Reactions.isIgnored(id) then
		return "ignored"
	elseif not Sources.allowed(id, s.sources) and not Reactions.byHand(id) and not Reactions.proven(id) then
		return "group"
	elseif not r or #r.markers == 0 then
		return "none"
	elseif r.learned and not s.useLearned then
		return "learnedOff"
	elseif not Reactions.confirmed(r) then
		return "unsure"
	elseif r.suggested and not s.useSuggested then
		return "guessOff"
	end

	return nil
end

local function onOwnPlayed(model, track, id)
	if Sources.isParry(id) then
		parrySeen = true
		parryAt = os.clock()
	elseif Sources.groupOf(id) == Sources.SWINGS then
		Ready.swung(track, model)
	end

	if HitboxView.enabled and HitboxView.mine then
		showHitbox(model, track, id, Engine.reactionFor(id), true)
	end
end

local function onPlayed(model, track, rawId)
	local s = Engine.settings
	if not s.enabled and not s.learn and not HitboxView.enabled then
		return
	end
	local id = Reactions.cleanId(rawId)
	if not id then
		return
	end
	if model == LocalPlayer.Character then
		onOwnPlayed(model, track, id)

		return
	end
	if Allies.skipsReact(model) or (s.skipOwn and Side.same(model)) then
		return
	end

	local ignored = Reactions.isIgnored(id)
	if Sources.breaksParry(id) then
		Reactions.neverParry(id)
	end
	local r = Engine.reactionFor(id)
	local distance = distanceTo(model)
	if not ignored and distance <= HitboxView.range then
		showHitbox(model, track, id, r, false)
	end

	local reach = s.useHitboxes and Reactions.reach(r, s.hitboxPadding) or 0
	local limit = math.max(rangeOf(id, model), reach)
	if Engine.paused or distance > limit + LUNGE or not (s.enabled or s.learn) then
		return
	end
	if not Rules.canHit(model, LocalPlayer.Character) then
		return
	end

	local now = os.clock()
	-- they can still close in, so learning goes by Range and checks again at the hit
	local near = distance <= math.max(s.range, limit)
	local faced = facingMe(model)
	local hurt = wasHit(model, now)
	local reason = ruledOut(id, r)
	local watched = s.enabled and not reason
	-- where they stand can change before the press, so it gets checked again then
	if not reason then
		reason = (distance > limit and "far") or (s.facingOnly and not faced and "facing") or nil
	end
	local attempt = {
		id = id,
		model = model,
		track = track,
		start = now,
		reason = reason,
		faced = faced,
		learn = s.learn and near and not track.Looped and not hurt and reason ~= "group" and not ignored,
		fix = s.enabled
			and s.fixMarkers
			and near
			and not track.Looped
			and not hurt
			and r ~= nil
			and #r.markers > 0
			and not ignored,
		explain = s.enabled and s.explain and not track.Looped and (r ~= nil or Sources.isAttack(id)),
		distance = distance,
		startDistance = distance,
		range = limit,
		group = Sources.groupOf(id),
		agree = r and r.agree or 0,
		breaksParry = Sources.breaksParry(id) or r ~= nil and r.breaksParry,
		markerAt = r and (r.flight and Reactions.flightTime(r, distance) or r.markers[1] and r.markers[1].t),
		lastAt = r
			and (
				r.flight and Reactions.flightTime(r, distance + LUNGE)
				or r.markers[#r.markers] and r.markers[#r.markers].t
			),
		-- its time says where the track is only when that isn't real time
		follows = r ~= nil and not r.realTime
	}
	if attempt.learn or attempt.fix or attempt.explain then
		prune(now)
		table.insert(pending, attempt)
	end

	if watched then
		watch(model, track, r, elapsedIn(track, r), attempt)
	end
end

local function playingAt(track)
	local ok, position, length = pcall(function()
		return track.TimePosition, track.Length
	end)
	if not ok or not track.IsPlaying or position <= 0.02 then
		return nil
	end
	if length > 0 and position > length + 0.05 then
		return nil
	end

	return position
end

local function attackers(now, anyFacing)
	local found = {}
	local strays = {}
	for _, p in ipairs(pending) do
		if now - p.start > 0.05 and (p.past or p.reason == "stunned" or p.pressedAt or not wasHit(p.model, p.start)) then
			local distance = distanceTo(p.model)
			local facing = anyFacing or facingMe(p.model, LEARN_FACING)
			local position = distance <= p.range + BLAME_SLACK and facing and playingAt(p.track)
			-- a hit this early in a swing belongs to something else
			if position and (position < MIN_HIT or p.past and position <= p.past) then
				position = nil
			end
			if position and Reactions.isStray(p.id, position) then
				table.insert(strays, { id = p.id, position = position, distance = distance })
			elseif position then
				table.insert(found, { pending = p, distance = distance, position = position })
			end
		end
	end

	return found, strays
end

local function closest(candidates)
	local best
	for _, c in ipairs(candidates) do
		if
			not best
			or c.distance < best.distance - 2
			or (math.abs(c.distance - best.distance) <= 2 and c.pending.start > best.pending.start)
		then
			best = c
		end
	end
	if not best then
		return nil
	end

	for _, c in ipairs(candidates) do
		if c.pending.model ~= best.pending.model and c.distance - best.distance < LEARN_AMBIGUOUS then
			return nil
		end
	end

	return best
end

local function rounded(distance)
	return distance and distance < math.huge and math.floor(distance + 0.5) or nil
end

local function record(attempt, kind, position, waited)
	Reactions.record(attempt.id, {
		kind = kind,
		t = position,
		ms = waited and math.floor(waited * 1000 + 0.5) or nil,
		dist = rounded(attempt.startDistance),
		near = rounded(distanceTo(attempt.model)),
		ping = math.floor(Engine.ping() * 1000 + 0.5),
		why = not waited and attempt.reason or nil,
		dash = waited and attempt.action == "Dash" or nil,
	})
end

-- an attack that has only begun is likelier than one you already parried
local function withoutPast(candidates)
	local fresh = {}
	for _, c in ipairs(candidates) do
		if not c.pending.past then
			table.insert(fresh, c)
		end
	end

	return #fresh > 0 and fresh or candidates
end

-- its hit was parried, so what comes next is another one of the same attack
local function passed(p)
	local position = playingAt(p.track)
	if not position or not p.follows then
		table.remove(pending, table.find(pending, p))
		return
	end
	p.past = position
	p.pressedAt, p.reason, p.action = nil, nil, nil
end

local function learnLater(p, position)
	local s = Engine.settings
	if p.learn and s.learn or p.fix and s.fixMarkers then
		local r = Reactions.addLater(p.id, position)
		if r then
			Engine.Learned:Fire(p.id, r)
		end
	end
end

-- an attack that parries never stop is dashed from now on
local function giveUpParry(id)
	-- until the game's animations are known, it could be a normal swing
	return Sources.groupOf(id) ~= nil and not Sources.isSwing(id) and Reactions.giveUpParry(id)
end

local function dashUnparryable()
	for id in table.clone(Reactions.data) do
		if Sources.breaksParry(id) then
			Reactions.neverParry(id)
		else
			giveUpParry(id)
		end
	end
end

local function onDamaged()
	local now = os.clock()
	prune(now)

	local facing, strays = attackers(now, false)
	if #facing == 0 then
		for _, stray in ipairs(strays) do
			Reactions.noteStray(stray.id, stray.position, stray.distance)
		end
	end
	local best = closest(withoutPast(facing))
	local canLearn = best ~= nil
	if #facing == 0 and Engine.settings.explain then
		best = closest(withoutPast((attackers(now, true))))
	end
	if not best then
		return
	end

	local p = best.pending
	if p.past and canLearn then
		learnLater(p, best.position)
	end
	if p.past and not p.pressedAt and not p.reason then
		p.past = best.position
		return
	end
	table.remove(pending, table.find(pending, p))
	record(p, "hit", best.position, p.pressedAt and now - p.pressedAt)
	if p.reason == "left" and canLearn and p.group == Sources.SWINGS then
		Reactions.noteReach(p.id, best.distance)
	end
	local moved
	local learn = p.learn and Engine.settings.learn
	local fix = p.fix and Engine.settings.fixMarkers
	if p.pressedAt and p.action == "Dash" and canLearn then
		Reactions.dashHit(p.id)
	end
	if (learn or fix) and canLearn and p.reason ~= "stunned" and not p.past then
		local r
		local action = p.breaksParry and "Dash" or Engine.settings.learnAction
		r, moved = Reactions.addSample(p.id, best.position, action, fix)
		if learn and not moved then
			Engine.Learned:Fire(p.id, r)
		end
	end

	if (learn or fix) and canLearn and p.action == "Parry" and giveUpParry(p.id) then
		Engine.lastMiss = p.id
		Engine.Switched:Fire(p.id)

		return
	end

	if moved then
		Engine.lastMiss = p.id
		Engine.Fixed:Fire(p.id, moved)

		return
	end

	if p.explain and Engine.settings.enabled and Engine.settings.explain then
		Engine.lastMiss = p.id
		Engine.Missed:Fire(p.id, Misses.explain(p, now, best.position, {
			ping = Engine.ping(),
			parrySeen = parrySeen,
			parryAt = parryAt
		}))
	end
end

local VERDICT_WINDOW = 0.9

-- remembers a parry press until the game says how it went
function Engine.expect(w)
	table.insert(presses, {
		attempt = w.attempt,
		at = w.attempt.pressedAt,
		early = w.early,
		marker = w.markers[w.next].t,
		single = w.single and not w.markers[w.next].later,
		later = w.markers[w.next].later and w.markers[w.next],
		position = playingAt(w.track),
		speed = trackSpeed(w.track),
	})
end

-- a result shows up about `early` after the press it answers
local function answered(now)
	while presses[1] and now - presses[1].at > VERDICT_WINDOW do
		table.remove(presses, 1)
	end

	local best, gap
	for i, press in ipairs(presses) do
		local off = math.abs(now - press.at - press.early)
		if not gap or off < gap then
			best, gap = i, off
		end
	end

	return best and table.remove(presses, best)
end

function Engine.judged(kind)
	local now = os.clock()
	local press = answered(now)
	if not press then
		-- you parried this one yourself
		local best = kind == "parried" and closest(withoutPast((attackers(now, false))))
		if best and best.pending.past then
			learnLater(best.pending, best.position)
			best.pending.past = best.position
		end

		return
	end

	local attempt = press.attempt
	if press.later and kind ~= "auto" then
		Reactions.metLater(attempt.id, press.later)
	end
	-- this attack has been dealt with, so damage taken after it isn't its fault, unless it hits again
	local index = (press.single or press.later) and table.find(pending, attempt)
	if index and kind == "parried" then
		passed(attempt)
	elseif index then
		table.remove(pending, index)
	end
	if kind == "auto" then
		return
	end

	-- someone else's attack, or this one's follow-up, could be the one that reached you
	for _, candidate in ipairs((attackers(now, false))) do
		local other = candidate.pending
		local separate = not other.past and (other.model ~= attempt.model or other.start > press.at)
		if separate and (Sources.isAttack(other.id) or Engine.reactionFor(other.id)) then
			return
		end
	end

	local s = Engine.settings
	-- a parried attacker's animation can be cut off, so fall back to where it would have been
	local position = playingAt(attempt.track)
		or press.position and press.position + (now - press.at) * press.speed
	local learns = press.single
		and position ~= nil
		and ((attempt.learn and s.learn) or (attempt.fix and s.fixMarkers))
	local waited = now - press.at
	-- the parry would have been over by then, so it was for something else
	if kind == "parried" and waited > math.max(press.early, Engine.ping() + PARRY_TIME) + PING_MARGIN then
		return
	end
	record(attempt, kind, position, waited)

	if kind == "parried" then
		if learns then
			Reactions.confirm(attempt.id, position)
		end

		return
	end

	local early = waited > math.max(press.early, Engine.ping() + PARRY_TIME)
	local moved
	if early and learns then
		local _
		_, moved = Reactions.addBlock(attempt.id, position, press.marker, attempt.action, attempt.fix and s.fixMarkers)
	end

	local through = kind == "blocked"
		and learns
		and attempt.action == "Parry"
		and attempt.track.IsPlaying
		and LocalPlayer.Character
		and LocalPlayer.Character:FindFirstChild("Parry") ~= nil
	if through and Reactions.wentThrough(attempt.id) or learns and giveUpParry(attempt.id) then
		Engine.lastMiss = attempt.id
		Engine.Switched:Fire(attempt.id)
	elseif moved then
		moved.blocked = true
		Engine.lastMiss = attempt.id
		Engine.Fixed:Fire(attempt.id, moved)
	elseif attempt.explain and s.explain then
		Engine.lastMiss = attempt.id
		Engine.Missed:Fire(attempt.id, Misses.blocked(waited, early, {
			ping = Engine.ping(),
			parrySeen = parrySeen,
			parryAt = parryAt,
			pressedAt = press.at
		}), "Blocked ")
	end
end

local function watchCharacter(charTrove, character)
	charTrove:Clean()
	if not character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 10)
	if not humanoid or character ~= LocalPlayer.Character then
		return
	end

	Ready.watch(charTrove, character)

	local last = humanoid.Health
	charTrove:Connect(humanoid.HealthChanged, function(health)
		local s = Engine.settings
		if health < last - 0.01 and (s.learn or (s.enabled and (s.explain or s.fixMarkers))) then
			onDamaged()
		end
		last = health
	end)
end

function Engine.start(trove)
	Reactions.load()
	GameMoves.load()
	Sources.load()
	Rules.load()
	dashUnparryable()

	watchTrove = trove:Extend()
	trove:Connect(Tracker.Played, onPlayed)
	trove:Connect(Verdict.Reached, Engine.judged)
	Verdict.start(trove)

	local charTrove = trove:Extend()
	trove:Connect(LocalPlayer.CharacterAdded, function(character)
		task.spawn(watchCharacter, charTrove, character)
	end)
	task.spawn(watchCharacter, charTrove, LocalPlayer.Character)

	local running = true
	trove:Spawn(function()
		while running do
			local sample = samplePing()
			if sample then
				smoothedPing = smoothedPing and (smoothedPing * 0.8 + sample * 0.2) or sample
			end
			task.wait(0.5)
		end
	end)

	trove:Add(function()
		running = false
		holdUntil = 0
		table.clear(presses)
		setHolding(false)
		HitboxView.clear()
		table.clear(pending)
		table.clear(watching)
	end)
end

return Engine
end

__modules["Features/AutoReact/GameMoves"] = function()
local Config = require("Config")
local Path = require("Util/Path")
local Signal = require("Packages/Signal")
local Names = require("Features/AnimationLogger/Names")

local GameMoves = {
	count = 0,
	animations = 0,
	forward = Config.AutoReact.GameHitboxForward,
	Changed = Signal.new()
}

local moves
local weapons
local byId = {}
local cache = {}

local function loadData(path)
	local module = Path.find(path)
	if not module or not module:IsA("ModuleScript") then
		return nil
	end

	local ok, data = pcall(require, module)

	return ok and type(data) == "table" and data or nil
end

local function isMove(name)
	local move = moves and moves[name]

	return type(move) == "table" and typeof(move.Hitbox) == "Vector3"
end

-- whether the game's own text for a move says it can't be parried
function GameMoves.breaksParry(name)
	local move = moves and moves[name]
	local text = type(move) == "table" and type(move.Description) == "string" and move.Description:lower() or ""

	return text:find(Config.AutoReact.BreaksParry, 1, true) ~= nil
end

local function weaponStats(weapon, name)
	local info = weapon and weapons and weapons[weapon]
	local stats = type(info) == "table" and info.BreathingStats
	if type(stats) ~= "table" then
		return 1, 0
	end

	local scale = tonumber(stats.HitboxSizeMultiplier) or 1
	if type(stats.GetHitboxSizeMultiplier) == "function" then
		local ok, value = pcall(stats.GetHitboxSizeMultiplier, { components = { name } })
		scale = ok and tonumber(value) or scale
	end

	local setbacks = stats.ComponentHitboxSetbackFractions
	local setback = type(setbacks) == "table" and tonumber(setbacks[name]) or 0

	return scale, setback
end

function GameMoves.load()
	table.clear(byId)
	table.clear(cache)
	GameMoves.count, GameMoves.animations = 0, 0

	moves = loadData(Config.AutoReact.MoveData)
	local weaponData = loadData(Config.AutoReact.WeaponData)
	weapons = weaponData and type(weaponData.List) == "table" and weaponData.List or nil

	local folder = Path.find(Config.AutoReact.MoveAnimations)
	if not moves or not folder then
		GameMoves.Changed:Fire()

		return false
	end

	local overrides = folder:FindFirstChild("StyleAnimOverrides")
	local found = {}
	for _, anim in folder:GetDescendants() do
		if anim:IsA("Animation") and isMove(anim.Name) then
			local weapon = overrides and anim:IsDescendantOf(overrides) and anim.Parent.Name or nil
			local values = { anim.AnimationId }
			for _, value in anim:GetAttributes() do
				table.insert(values, value)
			end

			for _, value in values do
				local id = Names.idOf(value)
				if id and (not byId[id] or weapon) then
					byId[id] = {
						name = anim.Name,
						weapon = weapon
					}
				end
			end

			found[anim.Name] = true
		end
	end

	for _ in byId do
		GameMoves.animations += 1
	end
	for _ in found do
		GameMoves.count += 1
	end
	GameMoves.Changed:Fire()

	return GameMoves.count > 0
end

function GameMoves.setForward(value)
	GameMoves.forward = value
	table.clear(cache)
	GameMoves.Changed:Fire()
end

function GameMoves.reaction(id)
	local r = cache[id]
	if r then
		return r
	end

	local entry = byId[id]
	if not entry then
		return nil
	end

	local move = moves[entry.name]
	local scale, setback = weaponStats(entry.weapon, entry.name)
	local size = math.max(move.Hitbox.X, move.Hitbox.Y, move.Hitbox.Z) * scale
	local t = tonumber(move.Windup) or 0.3
	local back = size * math.max(0, GameMoves.forward - setback)
	local unparryable = GameMoves.breaksParry(entry.name)
	r = {
		name = entry.weapon and (entry.weapon .. " / " .. entry.name) or entry.name,
		game = true,
		realTime = true,
		breaksParry = unparryable,
		markers = {
			{ t = t, action = unparryable and "Dash" or "Parry" }
		},
		hits = {
			{
				t = t,
				shape = "Ball",
				size = { size, size, size },
				offset = { 0, 0, back > 0 and -back or 0 }
			}
		}
	}
	cache[id] = r

	return r
end

GameMoves.isMove = isMove

return GameMoves
end

__modules["Features/AutoReact/HitboxView"] = function()
local Services = require("Util/Services")
local Config = require("Config")
local Trove = require("Packages/Trove")
local Reactions = require("Features/AutoReact/Reactions")

local RunService = Services.RunService
local LocalPlayer = Services.Players.LocalPlayer

local HitboxView = {
	SHAPES = { "Box", "Ball" },
	enabled = false,
	mine = true,
	onTop = false,
	shape = "Box",
	range = Config.AutoReact.HitboxViewRange,
	transparency = Config.AutoReact.HitboxViewTransparency,
	colors = {
		inside = Color3.fromRGB(255, 70, 70),
		outside = Color3.fromRGB(110, 180, 255),
		mine = Color3.fromRGB(90, 230, 120)
	}
}

local SHOW_BEFORE = 0.6
local SHOW_AFTER = 0.2
local ACTIVE_BEFORE = 0.05
local WINDUP_FADE = 0.55
local MAX_TIME = 5
local MAX_ACTIVE = 32
local CIRCLE_POINTS = 32

local folder
local pool = {}
local active = {}
local trove = Trove.new()

local function rootOf(model)
	return model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
end

local function getFolder()
	if not folder or not folder.Parent then
		folder = Instance.new("Folder")
		folder.Name = "w_wHitboxes"
		folder.Parent = gethui and gethui() or Services.CoreGui
	end

	return folder
end

local function adorn(class)
	local adornment = Instance.new(class)
	adornment.Adornee = workspace.Terrain
	adornment.Parent = getFolder()

	return adornment
end

local function addBoxLines(wire)
	local corners = {}
	for _, x in { -0.5, 0.5 } do
		for _, y in { -0.5, 0.5 } do
			for _, z in { -0.5, 0.5 } do
				table.insert(corners, Vector3.new(x, y, z))
			end
		end
	end

	for i, a in corners do
		for j = i + 1, #corners do
			if (a - corners[j]).Magnitude < 1.01 then
				wire:AddLine(a, corners[j])
			end
		end
	end
end

local function addBallLines(wire)
	local flat, front, side = {}, {}, {}
	for i = 1, CIRCLE_POINTS do
		local angle = i / CIRCLE_POINTS * math.pi * 2
		local a, b = math.cos(angle) / 2, math.sin(angle) / 2
		flat[i] = Vector3.new(a, 0, b)
		front[i] = Vector3.new(a, b, 0)
		side[i] = Vector3.new(0, a, b)
	end

	wire:AddPath(flat, true)
	wire:AddPath(front, true)
	wire:AddPath(side, true)
end

local function makeDrawing(shape)
	return {
		shape = shape,
		fill = adorn(shape == "Ball" and "SphereHandleAdornment" or "BoxHandleAdornment"),
		wire = adorn("WireframeHandleAdornment")
	}
end

local function paint(drawing, color)
	if drawing.color == color then
		return
	end

	drawing.color = color
	drawing.fill.Color3 = color
	drawing.wire:Clear()
	drawing.wire.Color3 = color
	if drawing.shape == "Ball" then
		addBallLines(drawing.wire)
	else
		addBoxLines(drawing.wire)
	end
end

local function takeDrawing(entry)
	local shape = entry.hit.shape == "Ball" and HitboxView.shape or "Box"
	local drawing
	for i, spare in pool do
		if spare.shape == shape then
			drawing = table.remove(pool, i)
			break
		end
	end
	drawing = drawing or makeDrawing(shape)

	local size = entry.hit.size
	if shape == "Ball" then
		drawing.fill.Radius = size[1] / 2
	else
		drawing.fill.Size = Vector3.new(size[1], size[2], size[3])
	end
	drawing.wire.Scale = Vector3.new(size[1], size[2], size[3])

	for _, adornment in { drawing.fill, drawing.wire } do
		adornment.AlwaysOnTop = HitboxView.onTop
		adornment.Visible = true
	end
	entry.drawing = drawing

	return drawing
end

local function dropDrawing(entry)
	local drawing = entry.drawing
	if drawing then
		drawing.fill.Visible = false
		drawing.wire.Visible = false
		table.insert(pool, drawing)
		entry.drawing = nil
	end
end

local function positionOf(entry, now)
	if now >= entry.expires or not entry.track.IsPlaying then
		return nil
	end

	local position = entry.started and now - entry.started or entry.track.TimePosition

	return position <= entry.hit.t + SHOW_AFTER and position or nil
end

local function colorOf(entry, cf, mine)
	local colors = HitboxView.colors
	if entry.mine then
		return colors.mine
	end

	return mine and Reactions.inside(cf, entry.hit, mine.Position, entry.padding) and colors.inside or colors.outside
end

local function draw(entry, root, position, mine)
	local drawing = entry.drawing or takeDrawing(entry)
	local cf = Reactions.hitCFrame(root, entry.hit)
	local transparency = HitboxView.transparency
	if position < entry.hit.t - ACTIVE_BEFORE then
		transparency += (1 - transparency) * WINDUP_FADE
	end

	paint(drawing, colorOf(entry, cf, mine))
	drawing.fill.CFrame = cf
	drawing.fill.Transparency = transparency
	drawing.wire.CFrame = cf
end

local function step()
	local now = os.clock()
	local mine = rootOf(LocalPlayer.Character)

	for i = #active, 1, -1 do
		local entry = active[i]
		local root = rootOf(entry.model)
		local position = root and positionOf(entry, now)

		if not position then
			table.remove(active, i)
			dropDrawing(entry)
		elseif position < entry.hit.t - SHOW_BEFORE then
			dropDrawing(entry)
		else
			draw(entry, root, position, mine)
		end
	end

	if #active == 0 then
		trove:Set("step", nil)
	end
end

local function add(entry)
	if #active >= MAX_ACTIVE then
		return
	end

	table.insert(active, entry)
	if not trove:Get("step") then
		trove:Set("step", RunService.RenderStepped:Connect(step))
	end
end

function HitboxView.follow(model, track, r, padding, elapsed, mine)
	local now = os.clock()
	for _, hit in r.hits do
		add({
			model = model,
			track = track,
			hit = hit,
			mine = mine,
			started = elapsed and now - elapsed,
			expires = now + MAX_TIME,
			padding = padding or 0
		})
	end
end

function HitboxView.redraw()
	for _, entry in active do
		dropDrawing(entry)
	end
end

function HitboxView.clear()
	table.clear(active)
	table.clear(pool)
	trove:Clean()
	if folder then
		folder:Destroy()
		folder = nil
	end
end

return HitboxView
end

__modules["Features/AutoReact/Misses"] = function()
local Reactions = require("Features/AutoReact/Reactions")

local ON_TIME = 0.02
local TOO_EARLY = 0.5
local ACCEPTED = 0.05

local Misses = {}

local function ms(seconds)
	return math.floor(seconds * 1000 + 0.5)
end

local REASONS = {
	ignored = function()
		return "This animation is set to Ignore."
	end,
	far = function(p)
		return string.format("They were %d studs away when it started, past the %d studs it should reach.", p.distance, p.range)
	end,
	left = function(p)
		return string.format("They were %d studs away at the marker, past the %d studs it should reach.", p.distance, p.range)
	end,
	outside = function()
		return "You looked outside its hitbox at the marker. Raise Hitbox padding if this keeps happening."
	end,
	stunned = function()
		return "They had just been hit, so w_w expected the attack to be cancelled."
	end,
	group = function(p)
		return string.format('"%s" is not ticked in React to.', p.group)
	end,
	none = function()
		return "It has no marker yet. Add one in the preview, or turn on Learn from damage."
	end,
	unsure = function(p)
		return string.format("Learned from %d hit(s) so far. It reacts once %d match.", p.agree, Reactions.hitsNeeded)
	end,
	learnedOff = function()
		return "React to learned animations is off."
	end,
	guessOff = function()
		return "React to motion guesses is off."
	end,
	facing = function()
		return "They weren't facing you. Raise Facing angle or turn that check off."
	end,
	typing = function()
		return "You were typing, so nothing was pressed."
	end,
	late = function()
		return "w_w noticed this attack too late to press."
	end,
	skill = function()
		return "You were using a skill, and the game won't start a parry until it ends."
	end,
	swinging = function()
		return "You were mid swing, and the game won't start a parry until it ends."
	end,
	cooldown = function()
		return "Your last parry met nothing, so parry was still on cooldown."
	end,
	stun = function()
		return "This one can't be parried, and the game won't let you dash while you're stunned."
	end,
	disabled = function()
		return "The game wouldn't let you act at that moment."
	end
}

local function explainPress(p, now, info)
	local before = now - p.pressedAt
	local press = string.format("%s was pressed %d ms before the hit", p.action, ms(before))

	if p.action == "Parry" and p.breaksParry then
		return "This move goes through parries. Change its marker to Dash."
	end
	if before - info.ping <= ON_TIME then
		return string.format("%s, too late for your %d ms ping. Raise Press early or move the marker earlier.", press, ms(info.ping))
	end
	if before > TOO_EARLY then
		return press .. ", too early. Move the marker later."
	end
	if p.action == "Parry" and info.parrySeen and info.parryAt < p.pressedAt - ACCEPTED then
		return press .. ", but the game didn't start a parry. You may have been mid swing, using a skill or on cooldown."
	end

	return press .. ", which should be in time. It may have been on cooldown, or this attack can't be stopped that way."
end

function Misses.blocked(before, early, info)
	local press = string.format("You only blocked: parry was pressed %d ms before the hit", ms(before))
	if before - info.ping <= ON_TIME then
		return string.format("%s, too late for your %d ms ping. Raise Press early or move the marker earlier.", press, ms(info.ping))
	end
	if early then
		return press .. ", too early. Move the marker later."
	end
	if info.parrySeen and info.parryAt < info.pressedAt - ACCEPTED then
		return press .. ", but the game didn't start a parry. You may have been mid swing, using a skill or on cooldown."
	end

	return press .. ", which should be in time. Parry may have been on cooldown."
end

function Misses.explain(p, now, position, info)
	if p.pressedAt then
		return explainPress(p, now, info)
	end

	local reason = REASONS[p.reason]
	if reason then
		return reason(p)
	end
	if p.markerAt then
		return string.format("It hit at %.2fs, before the marker at %.2fs. Move the marker earlier.", position, p.markerAt)
	end

	return "w_w had no time to react to it."
end

return Misses
end

__modules["Features/AutoReact/Motion"] = function()
local Services = require("Util/Services")
local Config = require("Config")
local Logger = require("Features/AnimationLogger/Logger")
local Tracker = require("Features/AnimationLogger/Tracker")
local Reactions = require("Features/AutoReact/Reactions")
local GameMoves = require("Features/AutoReact/GameMoves")
local Sources = require("Features/AutoReact/Sources")

local KeyframeSequenceProvider = Services.KeyframeSequenceProvider
local TweenService = Services.TweenService
local LocalPlayer = Services.Players.LocalPlayer

local Settings = Config.AutoReact.Motion
local STEP = 1 / 60

local Motion = {
	running = false,
}

local POINTS = {
	RightHand = 1,
	LeftHand = 1,
	["Right Arm"] = 1,
	["Left Arm"] = 1,
	RightFoot = 0.6,
	LeftFoot = 0.6,
	["Right Leg"] = 0.6,
	["Left Leg"] = 0.6,
	Head = 0.3,
}

local TIPS = {
	["Right Arm"] = Vector3.new(0, -1, 0),
	["Left Arm"] = Vector3.new(0, -1, 0),
	["Right Leg"] = Vector3.new(0, -1, 0),
	["Left Leg"] = Vector3.new(0, -1, 0),
}

local R6 = {
	Torso = {
		"HumanoidRootPart",
		CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
		CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
	},
	Head = {
		"Torso",
		CFrame.new(0, 1, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
		CFrame.new(0, -0.5, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
	},
	["Right Arm"] = {
		"Torso",
		CFrame.new(1, 0.5, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
		CFrame.new(-0.5, 0.5, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
	},
	["Left Arm"] = {
		"Torso",
		CFrame.new(-1, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
		CFrame.new(0.5, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
	},
	["Right Leg"] = {
		"Torso",
		CFrame.new(1, -1, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
		CFrame.new(0.5, 1, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
	},
	["Left Leg"] = {
		"Torso",
		CFrame.new(-1, -1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
		CFrame.new(-0.5, 1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
	},
}

local EASING = {
	Linear = Enum.EasingStyle.Linear,
	Cubic = Enum.EasingStyle.Cubic,
	CubicV2 = Enum.EasingStyle.Cubic,
	Elastic = Enum.EasingStyle.Elastic,
	Bounce = Enum.EasingStyle.Bounce,
}

local DIRECTIONS = {
	In = Enum.EasingDirection.In,
	Out = Enum.EasingDirection.Out,
	InOut = Enum.EasingDirection.InOut,
}

local profiles = {}

local function words(name)
	local out = {}
	local spaced = name:gsub("(%l)(%u)", "%1 %2"):gsub("(%a)(%d)", "%1 %2"):lower()
	for word in spaced:gmatch("%a+") do
		table.insert(out, word)
	end

	return out
end

local function mentions(list, keys)
	for _, word in ipairs(list) do
		for _, key in ipairs(keys) do
			if word:sub(1, #key) == key then
				return true
			end
		end
	end

	return false
end

function Motion.actionFor(name)
	local list = words(name or "")
	if mentions(list, Settings.Skip) or not mentions(list, Settings.Attack) then
		return nil
	end

	return mentions(list, Settings.Dodge) and "Dash" or "Parry"
end

local function addJoints(joints, root)
	if not root then
		return
	end

	for _, motor in ipairs(root:GetDescendants()) do
		if motor:IsA("Motor6D") and motor.Part0 and motor.Part1 and not joints[motor.Part1.Name] then
			joints[motor.Part1.Name] = {
				parent = motor.Part0.Name,
				c0 = motor.C0,
				c1 = motor.C1:Inverse(),
			}
		end
	end
end

function Motion.joints()
	local joints = {}
	addJoints(joints, LocalPlayer.Character)
	addJoints(joints, Tracker.folder())
	for name, joint in pairs(R6) do
		joints[name] = joints[name] or {
			parent = joint[1],
			c0 = joint[2],
			c1 = joint[3]:Inverse(),
		}
	end

	return joints
end

local function poseAt(keys, t)
	if t <= keys[1].t then
		return keys[1].cf
	end

	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if t < b.t then
			if a.style == "Constant" then
				return a.cf
			end

			local alpha = (t - a.t) / math.max(b.t - a.t, 1e-4)
			alpha = TweenService:GetValue(
				alpha,
				EASING[a.style] or Enum.EasingStyle.Linear,
				DIRECTIONS[a.direction] or Enum.EasingDirection.In
			)

			return a.cf:Lerp(b.cf, alpha)
		end
	end

	return keys[#keys].cf
end

local function readSequence(sequence)
	local poses, length = {}, 0
	for _, keyframe in ipairs(sequence:GetKeyframes()) do
		length = math.max(length, keyframe.Time)
		for _, pose in ipairs(keyframe:GetDescendants()) do
			if pose:IsA("Pose") and pose.Weight > 0 then
				poses[pose.Name] = poses[pose.Name] or {}
				table.insert(poses[pose.Name], {
					t = keyframe.Time,
					cf = pose.CFrame,
					style = pose.EasingStyle.Name,
					direction = pose.EasingDirection.Name,
				})
			end
		end
	end

	for _, keys in pairs(poses) do
		table.sort(keys, function(a, b)
			return a.t < b.t
		end)
	end

	return poses, length
end

local function limbSpeeds(poses, joints, count)
	local speeds, previous = {}, nil
	for i = 0, count do
		local t = i * STEP
		local solved = {}
		local function solve(name, depth)
			local cf = solved[name]
			if cf then
				return cf
			end

			local joint = joints[name]
			cf = CFrame.identity
			if joint and depth < 12 then
				local keys = poses[name]
				cf = solve(joint.parent, depth + 1) * joint.c0 * (keys and poseAt(keys, t) or CFrame.identity) * joint.c1
			end
			solved[name] = cf

			return cf
		end

		local points = {}
		for name in pairs(POINTS) do
			if joints[name] then
				points[name] = (solve(name, 0) * CFrame.new(TIPS[name] or Vector3.zero)).Position
			end
		end

		local speed = 0
		if previous then
			for name, position in pairs(points) do
				speed = math.max(speed, (position - previous[name]).Magnitude / STEP * POINTS[name])
			end
		end
		speeds[i] = speed
		previous = points
	end

	return speeds
end

local function jointSpeeds(poses, count)
	local speeds, previous = {}, {}
	for i = 0, count do
		local t = i * STEP
		local speed = 0
		for name, keys in pairs(poses) do
			local cf = poseAt(keys, t)
			local last = previous[name]
			if last then
				local _, angle = (last:Inverse() * cf):ToAxisAngle()
				local moved = math.abs(angle) * Settings.JointRadius + (cf.Position - last.Position).Magnitude
				speed = math.max(speed, moved / STEP)
			end
			previous[name] = cf
		end
		speeds[i] = speed
	end

	return speeds
end

local function smooth(raw, count)
	local edge = math.floor(Settings.IgnoreEdges / STEP + 0.5)
	for i = 0, count do
		if i <= edge or i >= count - edge then
			raw[i] = 0
		end
	end

	local out = {}
	for i = 0, count do
		local total, n = 0, 0
		for k = i - 2, i + 2 do
			if raw[k] then
				total += raw[k]
				n += 1
			end
		end
		out[i] = total / n
	end

	return out
end

local function peakOf(speeds, count)
	local peak = 0
	for i = 0, count do
		peak = math.max(peak, speeds[i])
	end

	return peak
end

function Motion.profile(id, joints)
	local cached = profiles[id]
	if cached then
		return cached
	end

	local ok, sequence = pcall(KeyframeSequenceProvider.GetKeyframeSequenceAsync, KeyframeSequenceProvider, "rbxassetid://" .. id)
	if not ok or typeof(sequence) ~= "Instance" then
		return nil, "couldn't load"
	end
	if sequence.Loop then
		return nil, "looped"
	end

	local poses, length = readSequence(sequence)
	if length <= 0 then
		return nil, "empty"
	end
	if length > Settings.MaxLength then
		return nil, "too long"
	end

	local count = math.floor(length / STEP + 0.5)
	local speeds = smooth(limbSpeeds(poses, joints or Motion.joints(), count), count)
	if peakOf(speeds, count) < Settings.MinSpeed then
		speeds = smooth(jointSpeeds(poses, count), count)
	end

	local profile = {
		length = length,
		count = count,
		speeds = speeds,
	}
	profiles[id] = profile

	return profile
end

function Motion.swing(profile)
	local speeds, count = profile.speeds, profile.count
	local top = peakOf(speeds, count)
	if top < Settings.MinSpeed then
		return nil, "barely moves"
	end

	local i = 0
	while i <= count do
		if speeds[i] >= top * Settings.Floor then
			local peak, at = 0, i
			while i <= count and speeds[i] >= top * Settings.Floor do
				if speeds[i] > peak then
					peak, at = speeds[i], i
				end
				i += 1
			end

			if peak >= top * Settings.Strong then
				local first = at
				local reach = math.floor(Settings.MaxRise / STEP + 0.5)
				while first > 0 and first > at - reach and speeds[first - 1] >= peak / 2 do
					first -= 1
				end

				local last = at
				while last < count and speeds[last + 1] >= peak / 2 do
					last += 1
				end

				return {
					start = first * STEP,
					peak = at * STEP,
					finish = last * STEP,
				}
			end
		end
		i += 1
	end

	return nil, "barely moves"
end

local function round(t)
	return math.floor(t * 100 + 0.5) / 100
end

function Motion.guess(id, name, joints, force)
	local action = Motion.actionFor(name) or (force and "Parry")
	if not action then
		return nil, "not an attack"
	end

	local profile, reason = Motion.profile(id, joints)
	if not profile then
		return nil, reason
	end

	local swing
	swing, reason = Motion.swing(profile)
	if not swing then
		return nil, reason
	end

	return {
		id = id,
		t = round(math.min(math.max(swing.start + Settings.Offset, swing.peak - Settings.PeakLead), swing.finish)),
		action = action,
		swing = {
			round(swing.start),
			round(swing.peak),
			round(swing.finish),
		},
	}
end

local function open(id)
	local r = Reactions.get(id)

	return not Reactions.isIgnored(id) and not (r and #r.markers > 0) and GameMoves.reaction(id) == nil
end

function Motion.guessLogged()
	if Motion.running then
		return nil
	end
	Motion.running = true

	local result = {
		checked = 0,
		added = 0,
		Parry = 0,
		Dash = 0,
		failed = 0,
	}
	local ok, err = pcall(function()
		local joints = Motion.joints()
		local found = {}
		for _, entry in ipairs(Logger.list()) do
			if open(entry.id) and Sources.isAttack(entry.id) and Motion.actionFor(entry.name) then
				result.checked += 1
				local guess = Motion.guess(entry.id, entry.name, joints)
				if guess then
					table.insert(found, guess)
					result[guess.action] += 1
				else
					result.failed += 1
				end
				task.wait()
			end
		end

		local kept = {}
		for _, guess in ipairs(found) do
			if open(guess.id) then
				table.insert(kept, guess)
			end
		end
		result.added = Reactions.suggestMany(kept)
	end)
	Motion.running = false
	if not ok then
		warn("[w_w] motion guess failed:", err)
	end

	return result
end

function Motion.guessOne(id, name)
	if not open(id) then
		return nil, "already has markers"
	end

	local guess, reason = Motion.guess(id, name, nil, true)
	if not guess then
		return nil, reason
	end
	Reactions.suggestMany({ guess })

	return guess
end

return Motion
end

__modules["Features/AutoReact/Reactions"] = function()
local Config = require("Config")
local Storage = require("Util/Storage")
local Signal = require("Packages/Signal")

local Reactions = {
	ACTIONS = { "Parry", "Dash" },
	KINDS = { "Set by hand", "Learned", "Motion guesses", "Ignored" },
	data = {},
	hitsNeeded = Config.AutoReact.HitsNeeded,
	Changed = Signal.new(),
}

local function path(id)
	return string.format("%s/%d.json", Config.AutoReact.Folder, id or Storage.gameKey())
end

local function cleanId(raw)
	return raw and tostring(raw):match("%d+")
end

Reactions.cleanId = cleanId

local MOVE_EARLIER = 0.02
local MOVE_LATER = 0.08
local STRAYS_TO_FORGET = 3
local MAX_HISTORY = 8
local PARRIES_TO_AGREE = 2
local BLOCKS_TO_DASH = 2
local FAILS_TO_DASH = 3
-- how long after a press, on top of your ping, its parry is certain to be up
local UP_FROM = 0.03
local UP_TO = 0.18
-- hits of one attack closer together than this share a parry
local LATER_GAP = 0.25
local UNMET_TO_DROP = 3
-- Something thrown lands later the further away you are. Results that sit this close to one line,
-- from distances this far apart, show that. Of 312 saved attacks only the temari's Play Ball did
local MAX_POINTS = 12
local FLIGHT_POINTS = 4
local FLIGHT_SPREAD = 8
local FLIGHT_TIME = 0.15
local FLIGHT_OFF = 0.03
local FLIGHT_LOST = 0.08
-- seconds for each stud
local FLIGHT_FASTEST = 0.01
local FLIGHT_SLOWEST = 0.1
local OUTCOMES = { parried = "Parried", blocked = "Blocked", hit = "Hit" }
local NOT_PRESSED = {
	ignored = "set to Ignore",
	far = "out of range",
	left = "too far away",
	outside = "outside its hitbox",
	stunned = "they had just been hit",
	group = "not ticked in React to",
	none = "no marker",
	unsure = "still learning",
	learnedOff = "learned reactions off",
	guessOff = "motion guesses off",
	facing = "not facing you",
	typing = "you were typing",
	late = "noticed too late",
	skill = "you were using a skill",
	swinging = "you were mid swing",
	cooldown = "parry was on cooldown",
	stun = "you were stunned",
	disabled = "you couldn't act",
}

local function sortMarkers(r)
	table.sort(r.markers, function(a, b)
		return a.t < b.t
	end)
end

local function estimate(samples)
	local spread = Config.AutoReact.SampleSpread
	local bestT, bestCount = nil, 0
	for _, s in ipairs(samples) do
		local group = {}
		for _, other in ipairs(samples) do
			if math.abs(other - s) <= spread then
				table.insert(group, other)
			end
		end
		table.sort(group)
		local t = group[math.ceil(#group / 2)]
		if #group > bestCount or (#group == bestCount and t < bestT) then
			bestT, bestCount = t, #group
		end
	end

	return bestT, bestCount
end

Reactions.estimate = estimate

-- the line through all points but `skip`, or nil when they don't sit on one
local function flightLine(points, skip)
	local count, sumNear, sumT = 0, 0, 0
	local near, far, first, last = math.huge, -math.huge, math.huge, -math.huge
	for i, p in ipairs(points) do
		if i ~= skip then
			count += 1
			sumNear += p.near
			sumT += p.t
			near, far = math.min(near, p.near), math.max(far, p.near)
			first, last = math.min(first, p.t), math.max(last, p.t)
		end
	end
	if count < FLIGHT_POINTS or far - near < FLIGHT_SPREAD or last - first < FLIGHT_TIME then
		return nil
	end

	local meanNear, meanT = sumNear / count, sumT / count
	local square, cross = 0, 0
	for i, p in ipairs(points) do
		if i ~= skip then
			square += (p.near - meanNear) ^ 2
			cross += (p.near - meanNear) * (p.t - meanT)
		end
	end
	local per = cross / square
	local base = meanT - per * meanNear
	if per < FLIGHT_FASTEST or per > FLIGHT_SLOWEST or base < 0 then
		return nil
	end
	for i, p in ipairs(points) do
		if i ~= skip and math.abs(base + per * p.near - p.t) > FLIGHT_OFF then
			return nil
		end
	end

	return { base = base, per = per }
end

local function findFlight(points)
	local line = flightLine(points)
	if line or #points <= FLIGHT_POINTS then
		return line
	end
	-- one of them can have been somebody else's hit
	for skip = 1, #points do
		line = flightLine(points, skip)
		if line then
			return line
		end
	end

	return nil
end

local function updateFlight(r)
	local points = r.points or {}
	local line = r.learned and findFlight(points)
	if line then
		r.flight = line
	elseif r.flight then
		local fits = 0
		for _, p in ipairs(points) do
			if math.abs(r.flight.base + r.flight.per * p.near - p.t) <= FLIGHT_LOST then
				fits += 1
			end
		end
		if not r.learned or fits < #points / 2 then
			r.flight = nil
		end
	end
end

-- when and how far away an attack landed
local function notePoint(r, t, near)
	if not t or t <= 0 or not near then
		return
	end

	r.points = r.points or {}
	table.insert(r.points, { t = t, near = near })
	if #r.points > MAX_POINTS then
		table.remove(r.points, 1)
	end
	updateFlight(r)
end

-- the time a thrown attack lands on someone `distance` studs away
function Reactions.flightTime(r, distance)
	return r.flight.base + r.flight.per * distance
end

local function relearn(r)
	local t, agree = estimate(r.samples)
	if not t then
		return
	end

	local action = r.markers[1] and r.markers[1].action
	r.markers = { { t = t, action = action or "Parry" } }
	r.agree = agree
end

-- A parry proves when an attack lands. Damage from well before then was something else, and a
-- marker that auto fix moved earlier because of it goes back
local function trustParry(r)
	local landed = r.landed
	if not landed or #r.markers ~= 1 then
		return
	end
	for i = #r.samples, 1, -1 do
		if r.samples[i] < landed - Config.AutoReact.SampleSpread then
			table.remove(r.samples, i)
		end
	end
	local marker = r.markers[1]
	if marker.from and marker.t < landed - MOVE_EARLIER then
		marker.t = landed
	end
end

-- When most saved parries agree on where an attack lands: that time and how many agree
local function agreedParry(r)
	local parries = {}
	for _, e in ipairs(r.history or {}) do
		if e.kind == "parried" and not e.old and e.t and e.t > 0 then
			table.insert(parries, e.t)
		end
	end
	local t, agree = estimate(parries)
	if agree < PARRIES_TO_AGREE then
		return nil
	end

	return t, parries
end

-- For when an attack's timing starts over: the results still show, but no longer count
local function retire(history)
	for _, e in ipairs(history or {}) do
		e.old = true
	end
end

-- One odd parry used to wipe out the ones that agreed, which left an attack at the wrong time
local function repairLanded(r)
	local spread = Config.AutoReact.SampleSpread
	local t, parries = agreedParry(r)
	if not t or not r.landed then
		return
	end

	local marker = #r.markers == 1 and r.markers[1]
	if r.learned and math.abs(r.landed - t) > spread then
		r.samples = {}
		for _, parry in ipairs(parries) do
			if math.abs(parry - t) <= spread then
				table.insert(r.samples, parry)
			end
		end
	elseif not r.learned and marker and marker.from and math.abs(marker.t - r.landed) < 0.001 then
		marker.t = t
	end
	r.landed = t
end

local function cleanHistory(list)
	local kept = {}
	for _, e in ipairs(type(list) == "table" and list or {}) do
		if type(e) == "table" and OUTCOMES[e.kind] then
			table.insert(kept, {
				kind = e.kind,
				t = tonumber(e.t),
				ms = tonumber(e.ms),
				dist = tonumber(e.dist),
				near = tonumber(e.near),
				ping = tonumber(e.ping),
				why = NOT_PRESSED[e.why] and e.why or nil,
				old = e.old == true or nil,
				dash = e.dash == true or nil,
			})
		end
	end

	return #kept > 0 and kept or nil
end

-- an attack's hits after its first, each learned like the first one was
local function cleanLater(list)
	local kept = {}
	for _, m in ipairs(type(list) == "table" and list or {}) do
		local t = type(m) == "table" and tonumber(m.t)
		if t then
			table.insert(kept, { t = t, action = "Parry", later = true, unmet = tonumber(m.unmet) })
		end
	end

	return #kept > 0 and kept or nil
end

local function cleanPoints(list)
	local kept = {}
	for _, p in ipairs(type(list) == "table" and list or {}) do
		local t, near = type(p) == "table" and tonumber(p.t), type(p) == "table" and tonumber(p.near)
		if t and near and t > 0 then
			table.insert(kept, { t = t, near = near })
		end
	end

	return #kept > 0 and kept or nil
end

local function migrate(r)
	r.later = cleanLater(r.later)
	r.laterSamples = nil
	r.history = cleanHistory(r.history)
	r.points = cleanPoints(r.points or r.history)
	local flight = type(r.flight) == "table" and r.flight
	local base, per = flight and tonumber(flight.base), flight and tonumber(flight.per)
	r.flight = base and per and { base = base, per = per } or nil
	r.samples = r.samples or {}
	for i, s in ipairs(r.samples) do
		r.samples[i] = tonumber(s) or 0
	end
	r.markers = r.markers or {}
	if #r.markers == 0 and r.action and r.hit then
		table.insert(r.markers, { t = r.hit, action = r.action })
	end
	r.action, r.hit, r.manualHit = nil, nil, nil
	r.landed = tonumber(r.landed)
	r.strays = tonumber(r.strays)
	r.reach = tonumber(r.reach)
	r.farHit = tonumber(r.farHit)
	r.through = tonumber(r.through)
	for _, m in ipairs(r.markers) do
		m.t = tonumber(m.t) or 0
		if not table.find(Reactions.ACTIONS, m.action) then
			m.action = "Parry"
		end
		m.hold = nil
	end
	sortMarkers(r)
	repairLanded(r)
	trustParry(r)
	if r.learned then
		relearn(r)
		r.suggested = nil
	else
		r.agree = nil
	end
	if type(r.swing) == "table" then
		for i = 1, 3 do
			r.swing[i] = tonumber(r.swing[i]) or 0
		end
	else
		r.swing = nil
	end
	updateFlight(r)
	if #r.markers == 0 then
		r.suggested = nil
	end
	if r.suggested then
		r.guess = tonumber(r.guess) or r.markers[1].t
	end
	return r
end

function Reactions.load()
	table.clear(Reactions.data)

	for id, r in pairs(Storage.readJson(path(), path(game.PlaceId)) or {}) do
		if type(r) == "table" then
			Reactions.data[tostring(id)] = migrate(r)
		end
	end
	Reactions.Changed:Fire()
end

function Reactions.save()
	Storage.queue(path(), 1, function()
		return Reactions.data
	end)
end

local function changed(id)
	Reactions.Changed:Fire(id)
	Reactions.save()
end

function Reactions.get(id)
	return Reactions.data[cleanId(id) or ""]
end

function Reactions.markers(id)
	local r = Reactions.get(id)
	return r and r.markers or {}
end

function Reactions.has(id)
	return #Reactions.markers(id) > 0
end

local hardIgnored = {}
for _, id in ipairs(Config.AutoReact.IgnoreIds or {}) do
	local clean = cleanId(id)
	if clean then
		hardIgnored[clean] = true
	end
end

function Reactions.isIgnored(id)
	id = cleanId(id)
	if not id then
		return false
	end
	if hardIgnored[id] then
		return true
	end
	local r = Reactions.data[id]
	return r ~= nil and r.ignored == true
end

function Reactions.setIgnored(id, ignored)
	id = cleanId(id)
	if not id then
		return
	end
	local r = Reactions.data[id] or { samples = {}, markers = {} }
	Reactions.data[id] = r
	r.ignored = ignored or nil
	changed(id)
end

local function ensure(id)
	local r = Reactions.data[id]
	if not r then
		r = { samples = {}, markers = {} }
		Reactions.data[id] = r
	end
	return r
end

function Reactions.addMarker(id, t, action)
	id = cleanId(id)
	if not id then
		return
	end
	local r = ensure(id)
	r.learned = false
	r.agree = nil
	r.suggested = nil
	r.flight = nil
	local marker = { t = math.max(0, t), action = action }
	table.insert(r.markers, marker)
	sortMarkers(r)
	changed(id)
	return table.find(r.markers, marker)
end

function Reactions.updateMarker(id, index, fields)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	local marker = r and r.markers[index]
	if not marker then
		return index
	end
	for k, v in pairs(fields) do
		marker[k] = v
	end
	marker.t = math.max(0, marker.t)
	if fields.t then
		marker.from = nil
		marker.keep = nil
	end
	r.learned = false
	r.agree = nil
	r.suggested = nil
	r.flight = nil
	sortMarkers(r)
	changed(id)
	return table.find(r.markers, marker)
end

function Reactions.removeMarker(id, index)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	if r and r.markers[index] then
		table.remove(r.markers, index)
		r.suggested = nil
		changed(id)
	end
end

local function nearestMarker(r, t)
	local best
	for _, marker in ipairs(r.markers) do
		if not best or math.abs(marker.t - t) < math.abs(best.t - t) then
			best = marker
		end
	end

	return best
end

-- whether a hit at `t` is one the attack is already known to have
local function knownHit(r, t)
	if t < r.markers[1].t + LATER_GAP then
		return true
	end
	for _, list in { r.markers, r.later or {} } do
		for _, marker in ipairs(list) do
			if math.abs(marker.t - t) <= LATER_GAP then
				return true
			end
		end
	end

	return false
end

-- For what reaches you once an attack's first hit was parried: another hit of it, if it keeps coming
-- at the same moment. Returns the reaction once that's certain
function Reactions.addLater(id, hit)
	local r = Reactions.get(id)
	if not r or r.ignored or #r.markers == 0 or knownHit(r, hit) then
		return nil
	end

	local samples = r.laterSamples or {}
	r.laterSamples = samples
	table.insert(samples, hit)
	if #samples > Config.AutoReact.MaxSamples then
		table.remove(samples, 1)
	end

	local spread = Config.AutoReact.SampleSpread
	local t, agree = estimate(samples)
	if agree < Reactions.hitsNeeded or math.abs(t - hit) > spread then
		return nil
	end

	r.later = r.later or {}
	table.insert(r.later, { t = t, action = "Parry", later = true })
	table.sort(r.later, function(a, b)
		return a.t < b.t
	end)
	r.laterSamples = nil
	changed(cleanId(id))

	return r
end

-- One that stops coming would waste your parry every time. Returns whether it's worth pressing for
function Reactions.tryLater(id, marker)
	local r = Reactions.get(id)
	local index = r and r.later and table.find(r.later, marker)
	if not index then
		return false
	end

	marker.unmet = (marker.unmet or 0) + 1
	if marker.unmet > UNMET_TO_DROP then
		table.remove(r.later, index)
		r.later = #r.later > 0 and r.later or nil
	end
	changed(cleanId(id))

	return marker.unmet <= UNMET_TO_DROP
end

function Reactions.metLater(id, marker)
	marker.unmet = nil
	changed(cleanId(id))
end

local function correct(r, hit)
	local marker = nearestMarker(r, hit)
	if not marker or marker.keep then
		return nil
	end

	local own = {}
	for _, sample in ipairs(r.samples) do
		if nearestMarker(r, sample) == marker then
			table.insert(own, sample)
		end
	end

	local t, agree = estimate(own)
	local from = marker.t
	if not t or agree < Reactions.hitsNeeded or (t >= from - MOVE_EARLIER and t <= from + MOVE_LATER) then
		return nil
	end

	marker.from = marker.from or from
	marker.t = t
	sortMarkers(r)

	return {
		action = marker.action,
		from = from,
		to = t,
		hits = agree
	}
end

function Reactions.addSample(id, hit, defaultAction, fix)
	id = cleanId(id)
	if not id then
		return
	end
	if Reactions.isIgnored(id) then
		return nil
	end
	local moved
	local r = ensure(id)
	local samples = r.samples
	table.insert(samples, hit)
	while #samples > Config.AutoReact.MaxSamples do
		table.remove(samples, 1)
	end

	if r.suggested then
		local _, agree = estimate(samples)
		if agree >= Reactions.hitsNeeded then
			local from = r.markers[1].t
			r.suggested = nil
			r.learned = true
			relearn(r)
			moved = {
				action = r.markers[1].action,
				from = from,
				to = r.markers[1].t,
				hits = agree,
				guess = true
			}
		end
	elseif r.learned or #r.markers == 0 then
		if #r.markers == 0 then
			r.markers = { { t = hit, action = defaultAction } }
		end
		r.learned = true
		relearn(r)
	elseif fix then
		moved = correct(r, hit)
	end
	changed(id)

	return r, moved
end

-- A hit that was only blocked means the press came too early: the attack really lands at `hit`
function Reactions.addBlock(id, hit, used, defaultAction, fix)
	id = cleanId(id)
	if not id or Reactions.isIgnored(id) then
		return
	end
	local r = ensure(id)
	-- it goes by distance, and the saved result has that
	if r.flight then
		return r
	end
	local marker = nearestMarker(r, hit)
	local from = marker and marker.t or used
	-- only ever moves a marker later
	if marker and marker.keep or from and hit <= from + MOVE_LATER then
		return r
	end

	local count = 1
	if not r.landed then
		-- never parried, so this one hit settles it, and earlier samples came from something else
		for i = #r.samples, 1, -1 do
			local sample = r.samples[i]
			if sample < hit - Config.AutoReact.SampleSpread and (not marker or nearestMarker(r, sample) == marker) then
				table.remove(r.samples, i)
			end
		end
		count = Reactions.hitsNeeded
		for _ = 2, count do
			table.insert(r.samples, hit)
		end
	end

	local _, moved = Reactions.addSample(id, hit, defaultAction, fix)
	local now = nearestMarker(r, hit)
	if not moved and now and from and now.t > from + MOVE_LATER then
		moved = { action = now.action, from = from, to = now.t, hits = count }
	end

	return r, moved
end

-- A parry shows when the attack really lands
function Reactions.confirm(id, hit)
	id = cleanId(id)
	if not id or Reactions.isIgnored(id) then
		return
	end
	local r = ensure(id)
	r.through = nil
	if r.flight then
		r.landed = r.landed or hit
		changed(id)

		return
	end
	if #r.markers > 1 then
		return
	end
	-- an odd one out was probably another attack's parry
	local agreed = agreedParry(r)
	if agreed and math.abs(hit - agreed) > Config.AutoReact.SampleSpread then
		return
	end

	r.landed = agreed or hit
	r.strays = nil
	trustParry(r)
	if #r.markers == 1 then
		Reactions.addSample(id, hit, nil, false)
	else
		changed(id)
	end
end

-- A learned attack that lands while your parry is up can't be parried, so it gets dashed. If
-- that has been tried and didn't work, it stays on parry
function Reactions.wentThrough(id)
	local r = Reactions.get(id)
	local marker = r and r.learned and r.markers[1]
	if not marker or marker.action ~= "Parry" or r.dashFailed then
		return nil
	end

	r.through = (r.through or 0) + 1
	local switched = r.through >= BLOCKS_TO_DASH
	if switched then
		marker.action = "Dash"
	end
	changed(id)

	return switched
end

-- Whether parries that were up in time keep failing to stop it, and none ever has
local function neverParried(r)
	if r.landed then
		return false
	end

	local fails = 0
	for _, e in ipairs(r.history or {}) do
		local after = e.ms and e.ping and (e.ms - e.ping) / 1000
		if e.kind == "parried" and not e.old then
			return false
		elseif after and not e.old and not e.dash and after >= UP_FROM and after <= UP_TO then
			fails += 1
		end
	end

	return fails >= FAILS_TO_DASH
end

-- the same, going by the saved results. Returns whether it has just been switched
function Reactions.giveUpParry(id)
	local r = Reactions.get(id)
	local marker = r and r.learned and r.markers[1]
	if not marker or marker.action ~= "Parry" or r.dashFailed or not neverParried(r) then
		return false
	end

	marker.action = "Dash"
	r.through = r.through or 1
	changed(id)

	return true
end

-- for an attack known to go through parries, unless you set its marker yourself
function Reactions.neverParry(id)
	local r = Reactions.get(id)
	if not r or not (r.learned or r.suggested) then
		return
	end

	-- a dash that fails wouldn't make it one to parry
	r.through = nil
	local switched = false
	for _, marker in ipairs(r.markers) do
		if marker.action ~= "Dash" then
			marker.action = "Dash"
			switched = true
		end
	end
	if switched then
		changed(id)
	end
end

function Reactions.dashHit(id)
	local r = Reactions.get(id)
	if not r or not r.learned or not r.through or #r.markers == 0 then
		return
	end

	r.markers[1].action = "Parry"
	r.through, r.dashFailed = nil, true
	changed(id)
end

function Reactions.dodgeFails(id)
	local r = Reactions.get(id)

	return r ~= nil and r.dashFailed == true
end

-- Damage from before a parried attack could have landed came from something else
function Reactions.isStray(id, hit)
	local r = Reactions.get(id)

	return r ~= nil
		and r.landed ~= nil
		and not r.flight
		and #r.markers <= 1
		and hit < r.landed - Config.AutoReact.SampleSpread
end

-- If that keeps happening with no parry in between, the attack's timing has probably changed
function Reactions.noteStray(id, t, near)
	local r = Reactions.get(id)
	if not r or not r.landed then
		return
	end

	-- or it's thrown, and lands sooner from up close
	notePoint(r, t, near)
	r.strays = (r.strays or 0) + 1
	if r.strays >= STRAYS_TO_FORGET then
		r.landed, r.strays = nil, nil
		retire(r.history)
	end
	changed(id)
end

function Reactions.swingReach(id)
	local r = Reactions.get(id)

	return r and r.reach or 0
end

-- A swing that lands twice from further away than swings should reach does reach that far
function Reactions.noteReach(id, distance)
	if distance > Config.AutoReact.SwingReachMax then
		return
	end

	local r = ensure(cleanId(id))
	if r.farHit then
		r.reach = math.max(r.reach or 0, math.min(r.farHit, distance) + 1)
		r.farHit = nil
	else
		r.farHit = distance
	end
	changed(id)
end

-- what happened each time, kept so a bad timing can be traced afterwards
function Reactions.record(id, entry)
	id = cleanId(id)
	if not id or Reactions.isIgnored(id) then
		return
	end
	local r = ensure(id)
	r.history = r.history or {}
	table.insert(r.history, entry)
	while #r.history > MAX_HISTORY do
		table.remove(r.history, 1)
	end
	notePoint(r, entry.t, entry.near)
	changed(id)
end

function Reactions.resultText(e)
	local text = OUTCOMES[e.kind]
	if e.t then
		text ..= string.format(" at %.2fs", e.t)
	end
	if e.ms then
		text ..= string.format(", %d ms", e.ms)
	end
	if e.dist then
		text ..= string.format(", %d st", e.dist)
	end

	return text
end

function Reactions.resultDetail(e, r)
	local parts = {}
	if e.ms then
		local ping = e.ping and string.format(" (ping %d ms)", e.ping) or ""
		table.insert(parts, string.format("%s pressed %d ms before%s.", e.dash and "Dash" or "Parry", e.ms, ping))
	else
		local why = NOT_PRESSED[e.why]
		table.insert(parts, why and string.format("Nothing was pressed (%s).", why) or "Nothing was pressed.")
	end
	local marker = r and r.markers[1]
	if e.t and marker then
		table.insert(parts, string.format("Hit at %.2fs, marker at %.2fs.", e.t, marker.t))
	elseif e.t then
		table.insert(parts, string.format("Hit at %.2fs.", e.t))
	end
	if e.dist and e.near then
		table.insert(parts, string.format("They started %d studs away and were %d studs away when it landed.", e.dist, e.near))
	elseif e.dist then
		table.insert(parts, string.format("They started %d studs away.", e.dist))
	end

	return table.concat(parts, " ")
end

function Reactions.isMoved(r)
	for _, marker in ipairs(r and r.markers or {}) do
		if marker.from then
			return true
		end
	end

	return false
end

function Reactions.undoMoves(id)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	if not Reactions.isMoved(r) then
		return false
	end

	for _, marker in ipairs(r.markers) do
		if marker.from then
			marker.t = marker.from
			marker.from = nil
			marker.keep = true
		end
	end
	sortMarkers(r)
	changed(id)

	return true
end

function Reactions.suggestMany(guesses)
	local added = 0
	for _, guess in ipairs(guesses) do
		local id = cleanId(guess.id)
		local r = id and ensure(id)
		if r and not r.ignored and #r.markers == 0 then
			r.markers = { { t = math.max(0, guess.t), action = guess.action } }
			r.guess = guess.t
			r.swing = guess.swing
			r.suggested = true
			r.learned = false
			r.agree = nil
			added += 1
		end
	end
	if added > 0 then
		changed(nil)
	end

	return added
end

function Reactions.setGuess(id, t)
	local r = Reactions.get(id)
	if r then
		r.guess = t
		Reactions.save()
	end
end

function Reactions.shiftGuesses(shiftFor)
	local shifted = 0
	for id, r in pairs(Reactions.data) do
		if r.suggested and r.guess then
			local t = math.max(0, r.guess + shiftFor(id))
			if math.abs(r.markers[1].t - t) > 0.001 then
				r.markers[1].t = t
				shifted += 1
			end
		end
	end
	if shifted > 0 then
		changed(nil)
	end

	return shifted
end

function Reactions.suggestedCount()
	local n = 0
	for _, r in pairs(Reactions.data) do
		if r.suggested then
			n += 1
		end
	end

	return n
end

function Reactions.clearSuggested()
	local removed = 0
	for id, r in pairs(Reactions.data) do
		if r.suggested then
			removed += 1
			r.suggested = nil
			r.guess = nil
			r.swing = nil
			r.markers = {}
			if #r.samples == 0 and not (r.hits and #r.hits > 0) and not r.ignored then
				Reactions.data[id] = nil
			end
		end
	end
	if removed > 0 then
		changed(nil)
	end

	return removed
end

local function sortHits(r)
	table.sort(r.hits, function(a, b)
		return a.t < b.t
	end)
end

function Reactions.hits(id)
	local r = Reactions.get(id)
	return r and r.hits or {}
end

function Reactions.addManualHit(id, t, size, offset, shape)
	id = cleanId(id)
	if not id then
		return
	end
	local r = ensure(id)
	r.hits = r.hits or {}
	local hit = { t = math.max(0, t), n = 1, manual = true, shape = shape, size = table.clone(size), offset = table.clone(offset) }
	table.insert(r.hits, hit)
	sortHits(r)
	changed(id)
	return table.find(r.hits, hit)
end

function Reactions.updateHit(id, index, fields)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	local hit = r and r.hits and r.hits[index]
	if not hit then
		return index
	end
	for k, v in pairs(fields) do
		hit[k] = v
	end
	hit.t = math.max(0, hit.t)
	hit.manual = true
	sortHits(r)
	changed(id)
	return table.find(r.hits, hit)
end

function Reactions.removeHit(id, index)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	if r and r.hits and r.hits[index] then
		table.remove(r.hits, index)
		changed(id)
	end
end

function Reactions.hitNear(r, t)
	local best, bestGap
	for _, h in ipairs(r and r.hits or {}) do
		local gap = math.abs(h.t - t)
		if gap < 0.25 and (not best or gap < bestGap) then
			best, bestGap = h, gap
		end
	end
	return best
end

function Reactions.hitCFrame(root, hit)
	local o = hit.offset

	return root.CFrame * CFrame.new(o[1], o[2], o[3])
end

function Reactions.inside(cf, hit, position, padding)
	local p = cf:PointToObjectSpace(position)
	local sz = hit.size
	if hit.shape == "Ball" then
		return p.Magnitude <= sz[1] / 2 + padding
	end

	return math.abs(p.X) <= sz[1] / 2 + padding
		and math.abs(p.Y) <= sz[2] / 2 + padding + 2
		and math.abs(p.Z) <= sz[3] / 2 + padding
end

function Reactions.reach(r, padding)
	local reach = 0
	for _, h in ipairs(r and r.hits or {}) do
		local o, sz = h.offset, h.size
		local d = math.sqrt(o[1] ^ 2 + o[2] ^ 2 + o[3] ^ 2) + math.max(sz[1], sz[2], sz[3]) / 2 + (padding or 0)
		reach = math.max(reach, d)
	end
	return reach
end

function Reactions.hitboxCount()
	local n = 0
	for _, r in pairs(Reactions.data) do
		if r.hits and #r.hits > 0 then
			n += 1
		end
	end
	return n
end

-- forgets an attack's timing, but not its hitboxes, results or whether it's ignored
function Reactions.clearMarkers(id)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	if not r then
		return
	end

	retire(r.history)
	Reactions.data[id] = {
		markers = {},
		samples = {},
		hits = r.hits,
		history = r.history,
		ignored = r.ignored
	}
	changed(id)
end

function Reactions.clear(id)
	id = cleanId(id)
	if id and Reactions.data[id] then
		Reactions.data[id] = nil
		changed(id)
	end
end

function Reactions.clearAll()
	table.clear(Reactions.data)
	changed(nil)
end

function Reactions.hitTime(r)
	return r and #r.samples > 0 and (estimate(r.samples)) or nil
end

function Reactions.confirmed(r)
	if not r.learned or r.flight or (r.agree or 0) >= Reactions.hitsNeeded then
		return true
	end
	local marker = r.markers[1]

	-- one parry there is proof enough
	return marker ~= nil
		and r.landed ~= nil
		and math.abs(r.landed - marker.t) <= Config.AutoReact.SampleSpread
end

function Reactions.kind(r)
	if r.ignored then
		return "Ignored"
	elseif #r.markers == 0 and not (r.hits and #r.hits > 0) then
		return nil
	elseif r.suggested then
		return "Motion guesses"
	elseif r.learned then
		return "Learned"
	end

	return "Set by hand"
end

function Reactions.byHand(id)
	local r = Reactions.get(id)

	return r ~= nil and #r.markers > 0 and Reactions.kind(r) == "Set by hand"
end

function Reactions.proven(id)
	local r = Reactions.get(id)

	return r ~= nil and r.learned == true and (r.agree or 0) >= math.max(2, Reactions.hitsNeeded)
end

function Reactions.savedCount()
	local n = 0
	for _, r in pairs(Reactions.data) do
		if Reactions.kind(r) then
			n += 1
		end
	end

	return n
end

function Reactions.describeMarker(m)
	local text = string.format("%s %.2fs", m.action, m.t)

	return m.from and string.format("%s (was %.2fs)", text, m.from) or text
end

function Reactions.describe(id)
	local r = Reactions.get(id)
	if r and r.ignored then
		return "Ignored"
	end
	if not r or #r.markers == 0 then
		return "No reaction set"
	end
	if r.learned and r.flight then
		return string.format(
			"%s %.2fs at 5 studs, %.2fs at 15 (thrown)",
			r.markers[1].action,
			Reactions.flightTime(r, 5),
			Reactions.flightTime(r, 15)
		)
	end
	local parts = {}
	for i, m in ipairs(r.markers) do
		if i > 3 then
			table.insert(parts, string.format("+%d more", #r.markers - 3))
			break
		end
		table.insert(parts, Reactions.describeMarker(m))
	end
	for _, m in ipairs(r.later or {}) do
		table.insert(parts, "then " .. Reactions.describeMarker(m))
	end
	local text = table.concat(parts, ", ")
	if r.hits and #r.hits > 0 then
		text ..= " [hitbox]"
	end
	if r.learned then
		text ..= string.format(" (learned, %d hit%s)", r.agree or 0, r.agree == 1 and "" or "s")
	elseif r.suggested then
		text ..= " (motion guess)"
	end
	return text
end

return Reactions
end

__modules["Features/AutoReact/ReactionsTab"] = function()
local LazyDropdown = require("Util/LazyDropdown")
local ConfirmButton = require("Util/ConfirmButton")
local Shorten = require("Util/Shorten")
local Logger = require("Features/AnimationLogger/Logger")
local Names = require("Features/AnimationLogger/Names")
local PreviewWindow = require("Features/AnimationLogger/PreviewWindow")
local Engine = require("Features/AutoReact/Engine")
local Motion = require("Features/AutoReact/Motion")
local Reactions = require("Features/AutoReact/Reactions")
local WeaponTiming = require("Features/AutoReact/WeaponTiming")

local MAX_LINE = 38

local ReactionsTab = {
	Title = "Reactions",
	Icon = "clock",
	IgnoreOptions = { "ReactSaved", "ReactSearch", "ReactShow" },
}

local function nameOf(id)
	local entry = Logger.get(id)
	if entry and entry.name ~= "Animation" then
		return entry.name
	end

	return Names.get(id) or "Unknown"
end

local function buildLearn(Tab, state)
	local settings = Engine.settings
	local Learn = Tab:AddGroupbox({ Name = "Learn from damage", Side = "Left" })

	Learn:AddToggle({
		Text = "Learn from damage",
		Flag = "ReactLearn",
		Default = false,
		Callback = function(value)
			settings.learn = value
		end,
	})

	Learn:AddToggle({
		Text = "Fix markers when a hit gets through",
		Description = "Moves the marker to when the hits really land, when one gets through or only hits your block. Even one you set by hand, which you can undo under Saved reactions.",
		Flag = "ReactFixMarkers",
		Default = settings.fixMarkers,
		Callback = function(value)
			settings.fixMarkers = value
		end,
	})

	Learn:AddDropdown({
		Text = "Learned animations use",
		Flag = "ReactLearnAction",
		Options = Reactions.ACTIONS,
		Default = settings.learnAction,
		Callback = function(value)
			settings.learnAction = table.find(Reactions.ACTIONS, value) and value or "Parry"
		end,
	})

	Learn:AddSlider({
		Text = "Max time to hit",
		Flag = "ReactLearnWindow",
		Suffix = "s",
		Default = settings.learnWindow,
		Min = 0.3,
		Max = 4,
		Step = 0.1,
		Callback = function(value)
			settings.learnWindow = value
		end,
	})

	Learn:AddSlider({
		Text = "Matching hits to react",
		Flag = "ReactHitsNeeded",
		Default = Reactions.hitsNeeded,
		Min = 1,
		Max = 5,
		Step = 1,
		Callback = function(value)
			Reactions.hitsNeeded = value
		end,
	})

	Learn:AddToggle({
		Text = "Notify when something is learned",
		Flag = "ReactNotifyLearn",
		Default = true,
		Callback = function(value)
			state.notifyLearn = value
		end,
	})
end

local function buildGuess(Tab, notify)
	local Guess = Tab:AddGroupbox({ Name = "Guess from motion", Side = "Left" })

	local count = Guess:AddLabel({ Text = "0 motion guesses saved" })
	local weapons = Guess:AddLabel({ Text = "Weapons timed from real hits: 0" })
	Guess:AddLabel({
		Text = "Reads the swing of every combat swing and logged attack that has no markers yet.",
		Wrap = true
	})

	Guess:AddButton({
		Text = "Guess markers from motion",
		Callback = function()
			if Motion.running then
				notify("Still guessing", "Wait for the current run to finish.")
				return
			end

			notify("Guessing markers", "Reading the motion of logged attacks...")
			task.spawn(function()
				local result = Motion.guessLogged()
				if not result then
					return
				end

				notify(
					"Motion guesses",
					string.format(
						"Added %d guesses (%d parry, %d dodge) out of %d attacks. %d skipped.",
						result.added,
						result.Parry,
						result.Dash,
						result.checked,
						result.failed
					)
				)
			end)
		end,
	})

	ConfirmButton(Guess, "Remove motion guesses", function()
		notify("Motion guesses", string.format("Removed %d", Reactions.clearSuggested()))
	end)

	return count, weapons
end

function ReactionsTab.build(Tab, ctx)
	local trove, notify = ctx.trove, ctx.notify
	local state = {
		search = "",
		show = "All",
		labels = {},
		labelToId = {},
		selectedId = nil,
		notifyLearn = true,
		dirty = true,
	}

	buildLearn(Tab, state)
	local guessCount, weaponCount = buildGuess(Tab, notify)

	local Saved = Tab:AddGroupbox({ Name = "Saved reactions", Side = "Right" })
	local summary = Saved:AddLabel({ Text = "0 saved for this game" })

	local list
	local function filtered()
		state.dirty = true
		if list then
			list.markDirty()
		end
	end

	Saved:AddTextbox({
		Text = "Search",
		Flag = "ReactSearch",
		Placeholder = "name or id",
		Callback = function(text)
			state.search = text:lower()
			filtered()
		end,
	})

	local kinds = { "All" }
	table.move(Reactions.KINDS, 1, #Reactions.KINDS, 2, kinds)

	Saved:AddDropdown({
		Text = "Show",
		Flag = "ReactShow",
		Options = kinds,
		Default = state.show,
		Callback = function(value)
			state.show = value or "All"
			filtered()
		end,
	})

	local function shown(id, r, name)
		local kind = Reactions.kind(r)
		if not kind then
			return false
		end
		if id == state.selectedId then
			return true
		end
		if state.show ~= "All" and kind ~= state.show then
			return false
		end

		return state.search == "" or (name .. " " .. id):lower():find(state.search, 1, true) ~= nil
	end

	local dropdown = Saved:AddDropdown({
		Text = "Reactions",
		Flag = "ReactSaved",
		Options = {},
		Callback = function(value)
			state.selectedId = value and state.labelToId[value] or nil
			state.dirty = true
		end,
	})

	list = LazyDropdown.wrap(dropdown, function()
		local rows = {}
		for id, r in pairs(Reactions.data) do
			local name = nameOf(id)
			if shown(id, r, name) then
				table.insert(rows, { id = id, name = name })
			end
		end
		table.sort(rows, function(a, b)
			if a.name ~= b.name then
				return a.name < b.name
			end

			return a.id < b.id
		end)

		local values, labels, labelToId = {}, {}, {}
		for _, row in ipairs(rows) do
			local text = row.name .. " - " .. Reactions.describe(row.id)
			if labelToId[text] then
				text ..= " [" .. row.id .. "]"
			end
			table.insert(values, text)
			labels[row.id] = text
			labelToId[text] = row.id
		end
		state.labels, state.labelToId = labels, labelToId

		return values
	end, function()
		return state.selectedId and state.labels[state.selectedId]
	end)

	local details = {
		Saved:AddLabel({ Text = "Nothing selected." }),
		Saved:AddLabel({ Text = "" }),
		Saved:AddLabel({ Text = "" }),
		Saved:AddLabel({ Text = "" }),
	}

	local function detailLines()
		local id = state.selectedId
		local r = id and Reactions.get(id)
		if not r then
			return { "Nothing selected.", "", "", "" }
		end

		return {
			Shorten(nameOf(id), MAX_LINE),
			"ID: " .. id,
			Shorten(Reactions.describe(id), MAX_LINE),
			string.format("Hits recorded: %d", #r.samples)
		}
	end

	local function withSelected(fn)
		return function()
			if not state.selectedId then
				notify("Nothing selected", "Pick a reaction first.")
				return
			end

			fn(state.selectedId)
		end
	end

	Saved:AddButton({
		Text = "Open in preview",
		Callback = withSelected(function(id)
			if not Logger.get(id) then
				Logger.seed({ [id] = Names.get(id) or true })
			end
			PreviewWindow.show(Logger.get(id))
		end),
	})

	Saved:AddButton({
		Text = "Ignore / unignore",
		Callback = withSelected(function(id)
			Reactions.setIgnored(id, not Reactions.isIgnored(id))
		end),
	})

	Saved:AddButton({
		Text = "Undo marker fix",
		Callback = withSelected(function(id)
			if Reactions.undoMoves(id) then
				notify("Marker put back", Reactions.describe(id) .. ". It won't move by itself again.")
			else
				notify("Nothing to undo", "This marker hasn't been moved.")
			end
		end),
	})

	local function unselect()
		state.selectedId = nil
		state.dirty = true
		dropdown:Set(nil, true)
	end

	ConfirmButton(Saved, "Delete", withSelected(function(id)
		unselect()
		Reactions.clear(id)
	end))

	ConfirmButton(Saved, "Delete all", function()
		unselect()
		Reactions.clearAll()
	end)

	trove:Connect(Reactions.Changed, function()
		filtered()

		local id = state.selectedId
		if not id then
			return
		end

		local r = Reactions.get(id)
		if r and Reactions.kind(r) then
			list.rebuild()
		else
			unselect()
		end
	end)
	trove:Connect(Logger.Loaded, filtered)
	trove:Connect(Logger.Added, function(entry)
		if Reactions.get(entry.id) then
			filtered()
		end
	end)
	trove:Connect(Engine.Learned, function(id, r)
		if state.notifyLearn and r then
			notify("Learned " .. nameOf(id), Reactions.describe(id))
		end
	end)

	local function refresh()
		summary:Set(string.format("%d saved for this game", Reactions.savedCount()))
		guessCount:Set(string.format("%d motion guesses saved", Reactions.suggestedCount()))
		weaponCount:Set(string.format("Weapons timed from real hits: %d", WeaponTiming.count))
		for i, line in ipairs(detailLines()) do
			details[i]:Set(line)
		end
	end

	trove:Spawn(function()
		while true do
			if state.dirty then
				state.dirty = false
				pcall(refresh)
			end
			task.wait(0.25)
		end
	end)

	Logger.load()

	local ids = {}
	for id in pairs(Reactions.data) do
		ids[id] = true
	end
	Logger.seed(ids)
end

function ReactionsTab.status()
	return {
		string.format("Reactions: %d saved", Reactions.savedCount()),
		"Learn from damage: " .. (Engine.settings.learn and "on" or "off")
	}
end

return ReactionsTab
end

__modules["Features/AutoReact/Ready"] = function()
-- Whether the game would start a parry for you right now. It ignores the key while you're mid
-- swing, using a skill, or for about a second after a parry that met nothing
local Ready = {}

-- only used when the game's own "attacking" state can't be found
local SWING_TIME = 0.4
-- a swing's attack state lasts about this long unless it's feinted or cut short
local ATTACK_TIME = 0.65
local LONGEST_SWING = 1
-- a feint counts for about this long once the game opens it, 0.19 s into a katana swing
local FEINT_OPEN = 0.16
local FEINT_DELAY = 0.19
-- how long a parry that met nothing keeps you blocking. The Unrelenting perk makes it about 0.78 s,
-- so it's measured on your own. One that's cut short or held down says nothing about it
local MISS_TIME = 0.9
local MISS_SHORTEST = 0.65
local MISS_LONGEST = 1
-- the game takes the next parry this long after that
local RECOVERY = 0.19
-- a parry that stops something is over sooner than this, and has no cooldown
local WORKED = 0.3

local BUSY = {
	{ "UsingSkill", "skill" },
	{ "Blocking", "cooldown" },
	{ "Disabled", "disabled" },
	{ "PauseCharacter", "disabled" },
}

-- a dash is refused in these. A parry still starts while you're stunned
local NO_DASH = {
	{ "Stun", "stun" },
	{ "UsingSkill", "skill" },
	{ "isDashing", "disabled" },
	{ "Disabled", "disabled" },
	{ "PauseCharacter", "disabled" },
}

-- the attacking state has a scrambled name that changes every server, so it's told apart from these
local OTHER_STATES = {
	Blocking = true,
	Running = true,
	ClientRunning = true,
	M1 = true,
	S = true,
}

-- your last three, as lag can stretch or shorten one
local misses = {}
local blockedAt = 0
local readyAt = 0
local swing
local swingAt = 0
local attacking
local feintAt
local feintDelay = FEINT_DELAY

local function missTime()
	local sorted = table.clone(misses)
	table.sort(sorted)

	return sorted[math.ceil(#sorted / 2)] or MISS_TIME
end

function Ready.watch(trove, character)
	readyAt = 0
	swing, attacking, feintAt = nil, nil, nil

	trove:Connect(character.ChildAdded, function(child)
		if child.Name == "Blocking" then
			blockedAt = os.clock()
			readyAt = blockedAt + missTime() + RECOVERY
		elseif child.Name == "feintTrigger" then
			feintAt = os.clock()
			-- slower weapons open it later
			if swing and swing.IsPlaying then
				feintDelay = feintAt - swingAt
			end
		end
	end)
	trove:Connect(character.ChildRemoved, function(child)
		if child.Name == "Blocking" then
			local now = os.clock()
			local lasted = now - blockedAt
			if lasted < WORKED then
				readyAt = 0
			elseif lasted > MISS_SHORTEST and lasted < MISS_LONGEST then
				table.insert(misses, lasted)
				if #misses > 3 then
					table.remove(misses, 1)
				end
				readyAt = now + RECOVERY
			end
		elseif child.Name == "feintTrigger" then
			feintAt = nil
		end
	end)
end

local function attackState(character)
	local states = character and character:FindFirstChild("States")
	for _, state in states and states:GetChildren() or {} do
		if state:IsA("BoolValue") and state.Value and not OTHER_STATES[state.Name] then
			return state
		end
	end

	return nil
end

function Ready.swung(track, character)
	swing = track
	swingAt = os.clock()
	attacking = attackState(character)
end

-- seconds until your own swing lets you parry, or 0
function Ready.swingLeft(now)
	if not swing or now > swingAt + LONGEST_SWING then
		return 0
	elseif attacking then
		return attacking.Value and math.max(swingAt + ATTACK_TIME - now, 0.01) or 0
	end

	return swing.IsPlaying and math.max(swingAt + SWING_TIME - now, 0) or 0
end

-- seconds until a feint pressed now would end your swing, or nil if it wouldn't. One pressed
-- before the game allows it counts as soon as it does, if the button is still down
function Ready.feintIn(character, now, ping)
	if Ready.swingLeft(now) == 0 or character:FindFirstChild("FeintCD") then
		return nil
	elseif feintAt then
		return now - feintAt + ping <= FEINT_OPEN and ping or nil
	end

	local wait = swingAt + feintDelay - now

	return wait > 0 and wait + ping or nil
end

local function stateIn(character, states)
	for _, state in states do
		if character:FindFirstChild(state[1]) then
			return state[2]
		end
	end

	return nil
end

-- what is stopping a dash, or nil when nothing is
function Ready.noDash(character)
	return stateIn(character, NO_DASH)
end

-- seconds until you can parry again after one that met nothing, or nil. While the last parry is
-- still up it could yet stop something, so that doesn't count
function Ready.cooldown(character, now)
	if now >= readyAt or character:FindFirstChild("Parry") then
		return nil
	end

	return readyAt - now
end

-- what is stopping a parry, or nil when nothing is
function Ready.busy(character, now)
	local state = stateIn(character, BUSY)
	if state then
		return state
	end
	if Ready.swingLeft(now) > 0 then
		return "swinging"
	end

	return now < readyAt and "cooldown" or nil
end

return Ready
end

__modules["Features/AutoReact/Rules"] = function()
local Config = require("Config")
local Path = require("Util/Path")
local Services = require("Util/Services")

local LocalPlayer = Services.Players.LocalPlayer

-- The game's own rules on who can hurt whom, so no parry is spent on an attack that can't count
local Rules = {}

local shared

function Rules.load()
	local module = Path.find(Config.AutoReact.SharedFunctions)
	local ok, functions = pcall(require, module)

	shared = ok and type(functions) == "table" and functions or nil
end

-- one of the game's own settings, like the key you feint with
function Rules.setting(name)
	local ok, value = pcall(function()
		return shared.GetSetting(LocalPlayer, name)
	end)

	return ok and type(value) == "string" and value or nil
end

function Rules.canHit(attacker, me)
	if not me then
		return false
	end
	if attacker:GetAttribute("GauntletArena") ~= me:GetAttribute("GauntletArena") then
		return false
	end
	if me:FindFirstChild("Forcefield") then
		return false
	end

	local ok, shielded = pcall(function()
		return shared.PvPShieldBlocks(attacker, me)
	end)

	return not (ok and shielded)
end

return Rules
end

__modules["Features/AutoReact/Sources"] = function()
local Config = require("Config")
local Path = require("Util/Path")
local Names = require("Features/AnimationLogger/Names")
local GameMoves = require("Features/AutoReact/GameMoves")

local SWINGS = "Combat swings"
local COMPONENTS = "Components"
local NPCS = "NPC attacks"
local SKILLS = "Other skills"
local REST = "Everything else"

local RANK = {
	[SWINGS] = 5,
	[COMPONENTS] = 4,
	[NPCS] = 3,
	[SKILLS] = 2,
	[REST] = 1
}

local NPC_MOVEMENT = {
	"^Idle",
	"^Walk",
	"^Run",
	"^Rest",
	"^Stagger",
	"^Death"
}

local Sources = {
	GROUPS = { SWINGS, COMPONENTS, NPCS, SKILLS, REST },
	SWINGS = SWINGS,
	attacks = {},
	ready = false
}

local groups = {}
local families = {}
local parries = {}
local swings = {}
local breaks = {}

local function isNpcAttack(name)
	for _, pattern in NPC_MOVEMENT do
		if name:find(pattern) then
			return false
		end
	end

	return true
end

local function fullName(anim)
	return anim.Parent.Name .. " / " .. anim.Name
end

local function cantParry(anim)
	local list = Config.AutoReact.Unparryable

	return table.find(list, anim.Name) ~= nil
		or table.find(list, fullName(anim)) ~= nil
		or GameMoves.breaksParry(anim.Name)
end

local function put(anim, group, isParry)
	local ids = { Names.idOf(anim.AnimationId) }
	for _, value in anim:GetAttributes() do
		table.insert(ids, Names.idOf(value))
	end

	for _, id in ids do
		if not groups[id] or RANK[group] > RANK[groups[id]] then
			groups[id] = group
			families[id] = (group == SWINGS or group == NPCS) and anim.Parent.Name or nil
		end
		if isParry then
			parries[id] = true
		end
		if cantParry(anim) then
			breaks[id] = true
		elseif anim.Name:find("^Swing") then
			swings[id] = true
		end
	end
end

local function readFolder(root, name, classify)
	local folder = root:FindFirstChild(name)
	if not folder then
		return
	end

	for _, anim in folder:GetDescendants() do
		if anim:IsA("Animation") then
			local group, title, isParry = classify(anim)
			put(anim, group, isParry)

			local id = title and Names.idOf(anim.AnimationId)
			if id and not Sources.attacks[id] then
				Sources.attacks[id] = title
			end
		end
	end
end

function Sources.load()
	if Sources.ready then
		return true
	end

	local root = Path.find(Config.AutoReact.MoveAnimations)
	if not root or not root:FindFirstChild("Combat") then
		return false
	end

	readFolder(root, "Combat", function(anim)
		if anim.Name:find("Swing") then
			return SWINGS, fullName(anim)
		end

		return REST, nil, anim.Name:find("Parry") ~= nil
	end)
	readFolder(root, "StyleAnimOverrides", function(anim)
		return COMPONENTS, fullName(anim)
	end)
	readFolder(root, "Skills", function(anim)
		if GameMoves.isMove(anim.Name) then
			return COMPONENTS, anim.Name
		end

		return SKILLS
	end)
	readFolder(root, "NPCAnimPacks", function(anim)
		return isNpcAttack(anim.Name) and NPCS or REST
	end)

	Sources.ready = true

	return true
end

function Sources.groupOf(id)
	return Sources.ready and (groups[id] or REST) or nil
end

function Sources.familyOf(id)
	return families[id], groups[id]
end

function Sources.isAttack(id)
	return Sources.groupOf(id) ~= REST
end

function Sources.isParry(id)
	return parries[id] == true
end

-- a guard break, smash or other attack that goes through parries
function Sources.breaksParry(id)
	return breaks[id] == true
end

-- a normal swing, which can always be parried
function Sources.isSwing(id)
	return swings[id] == true
end

function Sources.allowed(id, picked)
	local group = Sources.groupOf(id)

	return group == nil or picked[group] == true
end

return Sources
end

__modules["Features/AutoReact/Verdict"] = function()
local Services = require("Util/Services")
local Path = require("Util/Path")
local Signal = require("Packages/Signal")
local Config = require("Config")

local Players = Services.Players

local BLOCKS = { Block = true, BlockWeapon = true }

-- What the game says happened when an attack reached you: "parried", "blocked",
-- or "auto" for a move's own auto parry frames
local Verdict = {
	Reached = Signal.new(),
}

function Verdict.read(name, data, character, references)
	if name ~= "Parry Effect" or type(data) ~= "table" or not character then
		return nil
	end

	-- the game sends the defender as a reference to an ObjectValue
	local target = data.character
	if type(target) == "table" then
		local reference = references and references:FindFirstChild(tostring(target.__EffectObjectReference))
		target = reference and reference.Value
	end
	if typeof(target) ~= "Instance" or (target ~= character and not target:IsDescendantOf(character)) then
		return nil
	end

	if data.state == "Parry" then
		return data.parryeffect == "Auto" and "auto" or "parried"
	end

	return BLOCKS[data.state] and "blocked" or nil
end

function Verdict.start(trove)
	trove:Spawn(function()
		local effects
		for _ = 1, 30 do
			effects = Path.find(Config.AutoReact.Effects)
			if effects then
				break
			end
			task.wait(2)
		end
		if not effects then
			return
		end

		trove:Connect(effects.OnClientEvent, function(name, data)
			local references = Path.find(Config.AutoReact.EffectReferences)
			local kind = Verdict.read(name, data, Players.LocalPlayer.Character, references)
			if kind then
				Verdict.Reached:Fire(kind)
			end
		end)
	end)
end

return Verdict
end

__modules["Features/AutoReact/WeaponTiming"] = function()
local Reactions = require("Features/AutoReact/Reactions")
local Sources = require("Features/AutoReact/Sources")
local Motion = require("Features/AutoReact/Motion")
local Names = require("Features/AnimationLogger/Names")

local MAX_SHIFT = 0.3
local WEAPONS_NEEDED = 3
local SETTLE = 1

local WeaponTiming = {
	count = 0
}

local shifts = {}
local overall = 0
local failed = {}

local function key(id)
	local family, group = Sources.familyOf(id)

	return family and (group .. "/" .. family), group
end

local function median(values)
	table.sort(values)

	return values[math.ceil(#values / 2)]
end

local function guessMissing()
	local joints
	for id, r in table.clone(Reactions.data) do
		if not r.guess and #r.samples > 0 and not failed[id] and Sources.familyOf(id) then
			joints = joints or Motion.joints()
			local guess = Motion.guess(id, Names.get(id), joints, true)
			if guess then
				Reactions.setGuess(id, guess.t)
			else
				failed[id] = true
			end
			task.wait()
		end
	end
end

local function measure()
	local errors, swings = {}, {}
	for id, r in Reactions.data do
		local name = key(id)
		if name and r.guess and not r.ignored then
			errors[name] = errors[name] or {}
			for _, sample in r.samples do
				table.insert(errors[name], sample - r.guess)
			end
		end
	end

	table.clear(shifts)
	WeaponTiming.count = 0
	for name, list in errors do
		local shift, agree = Reactions.estimate(list)
		if shift and agree >= Reactions.hitsNeeded then
			shifts[name] = math.clamp(shift, -MAX_SHIFT, MAX_SHIFT)
			WeaponTiming.count += 1
			if name:sub(1, #Sources.SWINGS) == Sources.SWINGS then
				table.insert(swings, shifts[name])
			end
		end
	end

	overall = #swings >= WEAPONS_NEEDED and median(swings) or 0
end

function WeaponTiming.shiftFor(id)
	local name, group = key(id)

	return name and (shifts[name] or (group == Sources.SWINGS and overall)) or 0
end

function WeaponTiming.refresh()
	guessMissing()
	measure()

	return Reactions.shiftGuesses(WeaponTiming.shiftFor)
end

function WeaponTiming.start(trove)
	local dirty = true
	trove:Connect(Reactions.Changed, function()
		dirty = true
	end)

	trove:Spawn(function()
		while true do
			if dirty and Sources.ready then
				dirty = false
				local ok, err = pcall(WeaponTiming.refresh)
				if not ok then
					warn("[w_w] weapon timing failed:", err)
				end
			end
			task.wait(SETTLE)
		end
	end)
end

return WeaponTiming
end

__modules["Features/AutoReact"] = function()
local Shorten = require("Util/Shorten")
local Reactions = require("Features/AutoReact/Reactions")
local Engine = require("Features/AutoReact/Engine")
local Ball = require("Features/AutoReact/Ball")
local HitboxView = require("Features/AutoReact/HitboxView")
local GameMoves = require("Features/AutoReact/GameMoves")
local Sources = require("Features/AutoReact/Sources")
local WeaponTiming = require("Features/AutoReact/WeaponTiming")
local Logger = require("Features/AnimationLogger/Logger")
local Names = require("Features/AnimationLogger/Names")

local DIGITS = { "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", [0] = "Zero" }

local MISS_TIME = 6
local MISS_GAP = 0.5

local AutoReact = {
	Title = "Auto react",
	Icon = "shield",
}

local function keyName(text)
	local wanted = text:gsub("%s", ""):lower()
	wanted = (DIGITS[tonumber(wanted)] or wanted):lower()

	for _, code in Enum.KeyCode:GetEnumItems() do
		if code ~= Enum.KeyCode.Unknown and code.Name:lower() == wanted then
			return code.Name
		end
	end

	return nil
end

local function nameOf(id)
	local entry = Logger.get(id)

	return entry and entry.name or Names.get(id) or "an unnamed attack"
end

local function buildMain(Tab, settings)
	local Main = Tab:AddGroupbox({ Name = "Auto react", Side = "Left" })

	Main:AddToggle({
		Text = "Enabled",
		Flag = "ReactEnabled",
		Default = false,
		Callback = function(value)
			settings.enabled = value
		end,
	}):AddKeybind({ Text = "Auto react", Flag = "ReactEnabledKey", Mode = "Toggle" })

	Main:AddToggle({
		Text = "Say why it failed",
		Description = "When a hit gets through, a notification tells you what went wrong.",
		Flag = "ReactNotifyMiss",
		Default = settings.explain,
		Callback = function(value)
			settings.explain = value
		end,
	})

	Main:AddToggle({
		Text = "Parry the ball in Temari Ball",
		Description = "Parries only the ball while that event is on, and leaves other attacks alone.",
		Flag = "ReactBall",
		Default = Ball.settings.enabled,
		Callback = function(value)
			Ball.settings.enabled = value
		end,
	})

	Main:AddDivider()

	Main:AddDropdown({
		Text = "React to",
		Description = "Your own and proven ones always work.",
		Flag = "ReactSources",
		Options = Sources.GROUPS,
		Multi = true,
		Default = settings.sources,
		Callback = function(value)
			settings.sources = value or {}
		end,
	})

	Main:AddToggle({
		Text = "React to learned animations",
		Flag = "ReactUseLearned",
		Default = settings.useLearned,
		Callback = function(value)
			settings.useLearned = value
		end,
	})

	Main:AddToggle({
		Text = "React to motion guesses",
		Flag = "ReactUseSuggested",
		Default = settings.useSuggested,
		Callback = function(value)
			settings.useSuggested = value
		end,
	})

	Main:AddToggle({
		Text = "Use game move data",
		Flag = "ReactGameMoves",
		Default = settings.useGameMoves,
		Callback = function(value)
			settings.useGameMoves = value
		end,
	})
end

local function buildConditions(Tab, settings)
	local When = Tab:AddGroupbox({ Name = "When to react", Side = "Left" })

	When:AddSlider({
		Text = "Range",
		Flag = "ReactRange",
		Suffix = " studs",
		Default = settings.range,
		Min = 4,
		Max = 80,
		Step = 1,
		Callback = function(value)
			settings.range = value
		end,
	})

	When:AddSlider({
		Text = "Swing reach",
		Description = "How close a normal M1 swing has to be before a parry is spent on it. Everything else goes by Range.",
		Flag = "ReactSwingReach",
		Suffix = " studs",
		Default = settings.swingReach,
		Min = 4,
		Max = 40,
		Step = 1,
		Callback = function(value)
			settings.swingReach = value
		end,
	})

	When:AddToggle({
		Text = "Only when they face me",
		Flag = "ReactFacing",
		Default = settings.facingOnly,
		Callback = function(value)
			settings.facingOnly = value
		end,
	})

	When:AddSlider({
		Text = "Facing angle",
		Flag = "ReactFacingAngle",
		Suffix = "°",
		Default = settings.facingAngle,
		Min = 20,
		Max = 180,
		Step = 1,
		Callback = function(value)
			settings.facingAngle = value
		end,
	})

	When:AddToggle({
		Text = "Skip my own faction / race",
		Description = "No parry or dash for attacks coming from your own side.",
		Flag = "ReactSkipOwn",
		Default = settings.skipOwn,
		Callback = function(value)
			settings.skipOwn = value
		end,
	})

	When:AddToggle({
		Text = "Cancel on feint",
		Flag = "ReactFeint",
		Default = settings.cancelOnFeint,
		Callback = function(value)
			settings.cancelOnFeint = value
		end,
	})

	When:AddToggle({
		Text = "Dodge when parry is on cooldown",
		Description = "Dodges an attack that lands before you can parry again, unless you're holding block.",
		Flag = "ReactDodgeCooldown",
		Default = settings.dodgeOnCooldown,
		Callback = function(value)
			settings.dodgeOnCooldown = value
		end,
	})

	When:AddToggle({
		Text = "Feint my swing to parry",
		Description = "Cancels your own M1 when it's in the way of a parry, using your feint key from the game's settings.",
		Flag = "ReactFeintToParry",
		Default = settings.feintToParry,
		Callback = function(value)
			settings.feintToParry = value
		end,
	})
end

local function buildTiming(Tab, settings, trove)
	local Timing = Tab:AddGroupbox({ Name = "Timing", Side = "Left" })

	local pingInfo = Timing:AddLabel({ Text = "Ping: ..." })
	local earlyInfo = Timing:AddLabel({ Text = "Pressing early: ..." })

	Timing:AddSlider({
		Text = "Press early",
		Flag = "ReactLead",
		Suffix = " ms",
		Default = math.floor(settings.lead * 1000 + 0.5),
		Min = 0,
		Max = 400,
		Step = 1,
		Callback = function(value)
			settings.lead = value / 1000
		end,
	})

	Timing:AddDropdown({
		Text = "Ping adjustment",
		Flag = "ReactPingMode",
		Options = { "Auto", "Manual", "Off" },
		Default = settings.pingMode,
		Callback = function(value)
			settings.pingMode = value or "Auto"
		end,
	})

	Timing:AddSlider({
		Text = "Auto amount",
		Description = "Auto always covers one whole ping. This only changes anything above that.",
		Flag = "ReactPingScale",
		Suffix = "%",
		Default = math.floor(settings.pingScale * 100 + 0.5),
		Min = 0,
		Max = 150,
		Step = 1,
		Callback = function(value)
			settings.pingScale = value / 100
		end,
	})

	Timing:AddSlider({
		Text = "Manual adjustment",
		Flag = "ReactPingManual",
		Suffix = " ms",
		Default = settings.pingManual,
		Min = 0,
		Max = 500,
		Step = 1,
		Callback = function(value)
			settings.pingManual = value
		end,
	})

	trove:Spawn(function()
		local last
		while true do
			pcall(function()
				local total = math.round(Engine.early() * 1000)
				local lead = math.round(settings.lead * 1000)
				local ping = string.format("Ping: %d ms", math.round(Engine.ping() * 1000))
				local early = string.format("Pressing %d ms early (%d ping + %d)", total, total - lead, lead)
				if ping .. early ~= last then
					last = ping .. early
					pingInfo:Set(ping)
					earlyInfo:Set(early)
				end
			end)
			task.wait(0.5)
		end
	end)
end

local function buildBlocking(Tab, settings)
	local Blocking = Tab:AddGroupbox({ Name = "Input blocking", Side = "Left" })

	Blocking:AddToggle({
		Text = "Block input",
		Description = "Holds back your M1 and M2 from just before a parry until it's done, so your own swing can't cancel it.",
		Flag = "ReactHoldInputs",
		Default = settings.holdInputs,
		Callback = function(value)
			settings.holdInputs = value
		end,
	})

	Blocking:AddToggle({
		Text = "Block skill keys 1-0 too",
		Flag = "ReactHoldSkills",
		Default = settings.holdSkills,
		Callback = function(value)
			settings.holdSkills = value
		end,
	})

	Blocking:AddSlider({
		Text = "Keep blocking after the press",
		Flag = "ReactHoldTime",
		Suffix = " ms",
		Default = math.floor(settings.holdTime * 1000 + 0.5),
		Min = 100,
		Max = 1000,
		Step = 10,
		Callback = function(value)
			settings.holdTime = value / 1000
		end,
	})
end

local function buildKeys(Tab, settings, notify)
	local Keys = Tab:AddGroupbox({ Name = "Keys", Side = "Right" })

	for _, action in ipairs(Reactions.ACTIONS) do
		local box
		box = Keys:AddTextbox({
			Text = action .. " key",
			Flag = "ReactKey" .. action,
			Default = settings.keys[action],
			Placeholder = "F",
			Callback = function(value)
				local name = keyName(value)
				if name then
					settings.keys[action] = name
				else
					notify("Unknown key", string.format('"%s" isn\'t a key, so %s stays on %s.', value, action, settings.keys[action]))
				end
				box:Set(settings.keys[action], true)
			end,
		})
	end

	Keys:AddDropdown({
		Text = "Input method",
		Flag = "ReactInputMethod",
		Options = { "Auto", "VirtualInputManager" },
		Default = settings.inputMethod,
		Callback = function(value)
			settings.inputMethod = value or "Auto"
		end,
	})

	for _, action in ipairs(Reactions.ACTIONS) do
		Keys:AddButton({
			Text = "Test " .. action,
			Callback = function()
				Engine.send(action)
			end,
		})
	end
end

local function buildHitboxes(Tab, settings, trove)
	local Boxes = Tab:AddGroupbox({ Name = "Hitboxes", Side = "Right" })

	local gameInfo = Boxes:AddLabel({ Text = "Game moves: loading" })
	local ownInfo = Boxes:AddLabel({ Text = "Hitboxes you added: 0" })

	Boxes:AddToggle({
		Text = "Use hitboxes for range",
		Flag = "ReactUseHitboxes",
		Default = settings.useHitboxes,
		Callback = function(value)
			settings.useHitboxes = value
		end,
	})

	Boxes:AddSlider({
		Text = "Hitbox padding",
		Flag = "ReactHitboxPadding",
		Suffix = " studs",
		Default = settings.hitboxPadding,
		Min = 0,
		Max = 10,
		Step = 0.1,
		Callback = function(value)
			settings.hitboxPadding = value
		end,
	})

	Boxes:AddSlider({
		Text = "Game hitbox forward",
		Flag = "ReactGameForward",
		Suffix = "%",
		Default = math.floor(GameMoves.forward * 100 + 0.5),
		Min = 0,
		Max = 100,
		Step = 5,
		Callback = function(value)
			GameMoves.setForward(value / 100)
		end,
	})

	local function updateOwn()
		ownInfo:Set(string.format("Hitboxes you added: %d", Reactions.hitboxCount()))
	end

	trove:Connect(Reactions.Changed, updateOwn)
	trove:Connect(GameMoves.Changed, function()
		if GameMoves.count > 0 then
			gameInfo:Set(string.format("Game moves: %d (%d anims)", GameMoves.count, GameMoves.animations))
		else
			gameInfo:Set("Game moves: none in this game")
		end
	end)
end

local function buildView(Tab)
	local View = Tab:AddGroupbox({ Name = "Hitbox view", Side = "Right" })

	View:AddToggle({
		Text = "Show hitboxes",
		Flag = "ReactShowHitboxes",
		Default = false,
		Callback = function(value)
			HitboxView.enabled = value
			if not value then
				HitboxView.clear()
			end
		end,
	})

	View:AddToggle({
		Text = "Show my own moves",
		Flag = "ReactViewMine",
		Default = HitboxView.mine,
		Callback = function(value)
			HitboxView.mine = value
		end,
	})

	View:AddToggle({
		Text = "Show through walls",
		Flag = "ReactViewOnTop",
		Default = HitboxView.onTop,
		Callback = function(value)
			HitboxView.onTop = value
			HitboxView.redraw()
		end,
	})

	View:AddDropdown({
		Text = "Shape",
		Description = "The game checks a ball, so a box's corners don't hit.",
		Flag = "ReactViewShape",
		Options = HitboxView.SHAPES,
		Default = HitboxView.shape,
		Callback = function(value)
			HitboxView.shape = value or "Box"
			HitboxView.redraw()
		end,
	})

	View:AddSlider({
		Text = "Draw range",
		Flag = "ReactViewRange",
		Suffix = " studs",
		Default = HitboxView.range,
		Min = 25,
		Max = 500,
		Step = 5,
		Callback = function(value)
			HitboxView.range = value
		end,
	})

	View:AddSlider({
		Text = "Transparency",
		Flag = "ReactViewTransparency",
		Suffix = "%",
		Default = math.floor(HitboxView.transparency * 100 + 0.5),
		Min = 0,
		Max = 90,
		Step = 5,
		Callback = function(value)
			HitboxView.transparency = value / 100
		end,
	})

	View:AddColorPicker({
		Text = "In range color",
		Flag = "ReactViewInside",
		Default = HitboxView.colors.inside,
		Callback = function(color)
			HitboxView.colors.inside = color
		end,
	})

	View:AddColorPicker({
		Text = "Out of range color",
		Flag = "ReactViewOutside",
		Default = HitboxView.colors.outside,
		Callback = function(color)
			HitboxView.colors.outside = color
		end,
	})

	View:AddColorPicker({
		Text = "My moves color",
		Flag = "ReactViewMineColor",
		Default = HitboxView.colors.mine,
		Callback = function(color)
			HitboxView.colors.mine = color
		end,
	})
end

local function watchMisses(ctx)
	local last = 0

	ctx.trove:Connect(Engine.Missed, function(id, reason, title)
		local now = os.clock()
		if now - last < MISS_GAP then
			return
		end

		last = now
		ctx.notify((title or "Hit by ") .. nameOf(id), reason, MISS_TIME)
	end)

	ctx.trove:Connect(Engine.Switched, function(id)
		ctx.notify(
			"Dashing " .. nameOf(id),
			"It keeps going through your parry, so w_w dashes it from now on. You can change that in Reactions.",
			MISS_TIME
		)
	end)

	ctx.trove:Connect(Engine.Fixed, function(id, moved)
		if moved.blocked then
			ctx.notify(
				"Fixed " .. nameOf(id),
				string.format(
					"You pressed early and only blocked, so %s moved from %.2fs to %.2fs.%s",
					moved.action,
					moved.from,
					moved.to,
					Reactions.isMoved(Reactions.get(id)) and " You can undo it in Reactions." or ""
				),
				MISS_TIME
			)

			return
		end

		ctx.notify(
			"Fixed " .. nameOf(id),
			string.format(
				"%s moved from %.2fs to %.2fs, where %d hits really landed.%s",
				moved.action,
				moved.from,
				moved.to,
				moved.hits,
				moved.guess and "" or " You can undo it in Reactions."
			),
			MISS_TIME
		)
	end)
end

function AutoReact.build(Tab, ctx)
	local settings = Engine.settings

	buildMain(Tab, settings)
	buildConditions(Tab, settings)
	buildTiming(Tab, settings, ctx.trove)
	buildBlocking(Tab, settings)
	buildKeys(Tab, settings, ctx.notify)
	buildHitboxes(Tab, settings, ctx.trove)
	buildView(Tab)
	watchMisses(ctx)

	Engine.start(ctx.trove)
	Ball.start(ctx.trove)
	WeaponTiming.start(ctx.trove)
end

function AutoReact.status()
	local ping = math.round(Engine.ping() * 1000)
	local early = math.round(Engine.early() * 1000)

	return {
		"Auto react: " .. (Engine.settings.enabled and "on" or "off"),
		string.format("Ping: %d ms, pressing %d ms early", ping, early),
		"Last hit taken: " .. (Engine.lastMiss and Shorten(nameOf(Engine.lastMiss), 22) or "none")
	}
end

return AutoReact
end

__modules["Features/List"] = function()
return {
	require("Features/AutoReact"),
	require("Features/AutoReact/ReactionsTab"),
	require("Features/AnimationLogger"),
	require("Features/AutoFarm"),
	require("Features/Visuals"),
	require("Features/Players"),
}
end

__modules["Features/Players"] = function()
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
end

__modules["Features/Visuals/Draw"] = function()
local Services = require("Util/Services")
local Esp = require("Features/Visuals/Esp")

local UserInputService = Services.UserInputService

local Immediate = DrawingImmediate

local OUTLINE = Color3.new(0, 0, 0)
local WIDTH_RATIO = 0.55
local CORNER_RATIO = 0.25
local FILL_OPACITY = 0.15
local BAR_GAP = 6
local UP = Vector3.yAxis

local Draw = {
	available = Immediate ~= nil
}

local settings = Esp.settings
local trove
local window
local paintTrove

local function wants(opts)
	return opts.enabled and (opts.boxes or opts.tracers)
end

local function menuBounds()
	if not window or not window.Visible then
		return nil
	end

	local root = window.Root
	local low = root.AbsolutePosition

	return low, low + root.AbsoluteSize
end

local function overlaps(position, size, low, high)
	return position.X - BAR_GAP < high.X and position.X + size.X > low.X and position.Y < high.Y and position.Y + size.Y > low.Y
end

local function span(p, q, t0, t1)
	if p == 0 then
		if q < 0 then
			return nil
		end

		return t0, t1
	end

	local t = q / p
	if p < 0 then
		t0 = math.max(t0, t)
	else
		t1 = math.min(t1, t)
	end

	if t0 > t1 then
		return nil
	end

	return t0, t1
end

local function line(a, b, color, low, high)
	if not low then
		Immediate.Line(a, b, color, 1, 1)
		return
	end

	local d = b - a
	local t0, t1 = span(-d.X, a.X - low.X, 0, 1)
	if t0 then
		t0, t1 = span(d.X, high.X - a.X, t0, t1)
	end
	if t0 then
		t0, t1 = span(-d.Y, a.Y - low.Y, t0, t1)
	end
	if t0 then
		t0, t1 = span(d.Y, high.Y - a.Y, t0, t1)
	end

	if not t0 then
		Immediate.Line(a, b, color, 1, 1)
		return
	end

	if t0 > 0 then
		Immediate.Line(a, a + d * t0, color, 1, 1)
	end
	if t1 < 1 then
		Immediate.Line(a + d * t1, b, color, 1, 1)
	end
end

local function corner(x, y, dx, dy, length, color, thickness)
	local point = Vector2.new(x, y)
	Immediate.Line(point, Vector2.new(x + dx * length, y), color, 1, thickness)
	Immediate.Line(point, Vector2.new(x, y + dy * length), color, 1, thickness)
end

local function corners(position, size, color, thickness)
	local x, y = position.X, position.Y
	local w, h = size.X, size.Y
	local length = math.max(math.round(math.min(w, h) * CORNER_RATIO), 2)

	corner(x, y, 1, 1, length, color, thickness)
	corner(x + w, y, -1, 1, length, color, thickness)
	corner(x, y + h, 1, -1, length, color, thickness)
	corner(x + w, y + h, -1, -1, length, color, thickness)
end

local function box(opts, position, size, color, fillColor)
	if opts.boxFill then
		Immediate.FilledRectangle(position, size, fillColor, FILL_OPACITY, 0)
	end

	if opts.boxStyle == "Corners" then
		corners(position, size, OUTLINE, 3)
		corners(position, size, color, 1)
	else
		Immediate.Rectangle(position, size, OUTLINE, 1, 0, 3)
		Immediate.Rectangle(position, size, color, 1, 0, 1)
	end
end

local function healthBar(humanoid, position, size, high)
	local fraction = humanoid.MaxHealth > 0 and math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1) or 0
	local filled = math.round(size.Y * fraction)

	Immediate.FilledRectangle(Vector2.new(position.X - BAR_GAP, position.Y - 1), Vector2.new(4, size.Y + 2), OUTLINE, 1, 0)
	if filled > 0 then
		Immediate.FilledRectangle(Vector2.new(position.X - BAR_GAP + 1, position.Y + size.Y - filled), Vector2.new(2, filled), Esp.healthColor(fraction, high), 1, 0)
	end
end

local function tracerOrigin(camera)
	local viewport = camera.ViewportSize
	if settings.tracerFrom == "Mouse" then
		return UserInputService:GetMouseLocation()
	elseif settings.tracerFrom == "Center" then
		return viewport / 2
	end

	return Vector2.new(viewport.X / 2, viewport.Y)
end

local function drawEntry(entry, camera, origin, low, high)
	local opts = entry.opts
	if not (opts.boxes or opts.tracers) then
		return
	end

	local root, head, humanoid = entry.root, entry.head, entry.humanoid
	local legs = if humanoid.RigType == Enum.HumanoidRigType.R6 then 2 else humanoid.HipHeight
	local top = camera:WorldToViewportPoint(head.Position + UP * (head.Size.Y / 2))
	local bottom = camera:WorldToViewportPoint(root.Position - UP * (root.Size.Y / 2 + legs))
	if top.Z <= 0 or bottom.Z <= 0 then
		return
	end

	local height = math.max(math.round(bottom.Y - top.Y), 4)
	local width = math.max(math.round(height * WIDTH_RATIO), 3)
	local position = Vector2.new(math.round((top.X + bottom.X) / 2 - width / 2), math.round(top.Y))
	local size = Vector2.new(width, height)
	local colors = entry.colors

	if opts.tracers then
		line(origin, Vector2.new(position.X + width / 2, position.Y + height), colors.tracers, low, high)
	end

	if opts.boxes and not (low and overlaps(position, size, low, high)) then
		box(opts, position, size, colors.boxes, colors.boxFill)
		if opts.boxHealth then
			healthBar(humanoid, position, size, colors.boxHealth)
		end
	end
end

local function paint()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local origin = tracerOrigin(camera)
	local low, high = menuBounds()
	local range = settings.range

	for _, entry in Esp.entries do
		if entry.distance <= range and entry.root.Parent then
			drawEntry(entry, camera, origin, low, high)
		end
	end
end

function Draw.refresh()
	if not Immediate or not trove then
		return
	end

	local want = settings.enabled and (wants(settings.players) or wants(settings.npcs))
	if want and not paintTrove then
		paintTrove = trove:Extend()
		paintTrove:Add(Immediate.GetPaint(0):Connect(paint), "Disconnect")
	elseif not want and paintTrove then
		trove:Remove(paintTrove)
		paintTrove = nil
	end
end

function Draw.start(parentTrove, menu)
	trove = parentTrove
	window = menu
	trove:Add(function()
		paintTrove = nil
	end)
	Draw.refresh()
end

return Draw
end

__modules["Features/Visuals/Esp"] = function()
local Config = require("Config")
local Services = require("Util/Services")
local Path = require("Util/Path")
local Storage = require("Util/Storage")
local Sense = require("Packages/Sense")
local Signal = require("Packages/Signal")
local Allies = require("Util/Allies")
local Side = require("Util/Side")

local Players = Services.Players
local RunService = Services.RunService
local LocalPlayer = Players.LocalPlayer

local UPDATE_INTERVAL = 0.2
local SIDE_INTERVAL = 1
local LOW_HEALTH = Color3.fromRGB(230, 60, 60)
local WHITE = Color3.new(1, 1, 1)
-- Every ESP part that can have its own color. Identity parts follow the group color (and the
-- ally / demon colors); the rest follow the health, posture or text defaults.
local KEYS = { "names", "distance", "weapon", "health", "posture", "limbs", "chams", "boxes", "boxFill", "boxHealth", "tracers" }
local IDENTITY = { names = true, chams = true, boxes = true, boxFill = true, tracers = true }
local BAR_BACK = Color3.fromRGB(15, 15, 15)
local LIMB_VALUE = "LIMB_HEALTH"
local LIMB_WIDTH = 34
local LIMB_GAP = 2
local LIMBS = {
	"LeftUpperArm",
	"RightUpperArm",
	"LeftUpperLeg",
	"RightUpperLeg"
}

local function group(enabled, color)
	return {
		enabled = enabled,
		color = color,
		names = true,
		distance = true,
		weapon = true,
		health = true,
		posture = true,
		limbs = false,
		chams = false,
		boxes = false,
		boxStyle = "Full",
		boxFill = false,
		boxHealth = true,
		tracers = false,
		hideOwn = false,
		-- Per-part color overrides, by key in KEYS. Missing means follow the default.
		colors = {}
	}
end

local entries = {}

local Esp = {
	settings = {
		enabled = false,
		range = Config.Visuals.Range,
		textSize = 13,
		maxChams = Config.Visuals.MaxOutlines,
		fill = 0.8,
		demonColor = true,
		tracerFrom = "Bottom",
		npcFilter = "All",
		npcPicked = {},
		players = group(true, Color3.fromRGB(150, 200, 60)),
		npcs = group(false, Color3.fromRGB(230, 200, 90)),
		events = {
			enabled = true,
			color = Color3.fromRGB(200, 120, 255)
		},
		colors = {
			demon = Color3.fromRGB(235, 70, 70),
			health = Color3.fromRGB(90, 220, 110),
			posture = Color3.fromRGB(240, 190, 60),
			low = LOW_HEALTH
		}
	},
	entries = entries,
	count = 0,
	npcNames = {},
	NpcNamesChanged = Signal.new()
}

local settings = Esp.settings
local trove
local enabledTrove
local folder
local pending = {}
local elapsed = 0
local sinceSides = 0

local function create(class, props)
	local inst = Instance.new(class)
	for k, v in props do
		inst[k] = v
	end

	return inst
end

local function guiParent()
	if Sense.GuiParent then
		return Sense.GuiParent
	end

	return LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

local function isDemon(model, player)
	local race = model:GetAttribute("Race") or model:GetAttribute("Team")

	return race == "Demon" or (player == nil and model:GetAttribute("Team") == "Demon")
end

-- What a part uses when it has no color of its own.
function Esp.baseColor(opts, key)
	if IDENTITY[key] then
		return opts.color
	elseif key == "distance" or key == "weapon" then
		return WHITE
	elseif key == "posture" then
		return settings.colors.posture
	end

	return settings.colors.health
end

function Esp.colorOf(opts, key)
	return opts.colors[key] or Esp.baseColor(opts, key)
end

-- Ally and demon colors win over the group color for the identity parts.
local function overrideFor(entry)
	if entry.player and Allies.settings.color and Allies.isAlly(entry.player) then
		return Allies.settings.allyColor
	end
	if settings.demonColor and isDemon(entry.model, entry.player) then
		return settings.colors.demon
	end

	return nil
end

local function recolor(entry)
	local override = overrideFor(entry)
	local colors = entry.colors
	for _, key in KEYS do
		colors[key] = IDENTITY[key] and override or Esp.colorOf(entry.opts, key)
	end
	entry.color = colors.names
end

function Esp.healthColor(fraction, high)
	return settings.colors.low:Lerp(high or settings.colors.health, math.clamp(fraction, 0, 1))
end

local function nameFor(model, player)
	if player then
		return player.DisplayName
	end

	return model:GetAttribute("NPCName") or model.Name
end

local function weaponFor(model)
	local data = model:FindFirstChild("WeaponData")
	local kind = data and data:FindFirstChild("Type")
	if kind and kind:IsA("StringValue") and kind.Value ~= "" then
		return kind.Value
	end

	local breath = model:GetAttribute("Breath")

	return type(breath) == "string" and breath ~= "" and breath or nil
end

local function playerOf(model)
	local player = Players:GetPlayerFromCharacter(model)
	if player or model:GetAttribute("IsNPC") then
		return player
	end

	local named = Players:FindFirstChild(model.Name)

	return named and named:IsA("Player") and named or nil
end

local function wanted(model)
	if model == LocalPlayer.Character or not model:IsA("Model") then
		return false
	end

	local player = playerOf(model)
	if player then
		if Allies.settings.hide and Allies.isAlly(player) then
			return false
		end

		if settings.players.hideOwn and Side.same(model) then
			return false
		end

		return player ~= LocalPlayer and settings.players.enabled
	end
	if not settings.npcs.enabled then
		return false
	end
	if settings.npcs.hideOwn and Side.same(model) then
		return false
	end

	local filter = settings.npcFilter
	local picked = settings.npcPicked[nameFor(model)] == true
	if filter == "Only picked" then
		return picked
	elseif filter == "Hide picked" then
		return not picked
	end

	return true
end

local function namesPath()
	return string.format("%s/%d.json", Config.Visuals.NpcFolder, Storage.gameKey())
end

function Esp.npcList()
	local list = {}
	for name in Esp.npcNames do
		table.insert(list, name)
	end
	for name in settings.npcPicked do
		if not Esp.npcNames[name] then
			table.insert(list, name)
		end
	end
	table.sort(list)

	return list
end

local function sortedNames()
	local list = {}
	for name in Esp.npcNames do
		table.insert(list, name)
	end
	table.sort(list)

	return list
end

local function saveNames()
	Storage.queue(namesPath(), 2, sortedNames)
end

local function loadNames()
	for _, name in ipairs(Storage.readJson(namesPath()) or {}) do
		if type(name) == "string" and name ~= "" then
			Esp.npcNames[name] = true
		end
	end
	Esp.NpcNamesChanged:Fire()
end

local function noteNpc(model)
	if not model:IsA("Model") or playerOf(model) then
		return
	end

	local name = model:GetAttribute("NPCName")
	if type(name) ~= "string" or name == "" or Esp.npcNames[name] then
		return
	end

	Esp.npcNames[name] = true
	Esp.NpcNamesChanged:Fire()
	saveNames()
end

local function bar(parent, order, height)
	local back = create("Frame", {
		Size = UDim2.new(0, 70, 0, height + 2),
		BackgroundColor3 = BAR_BACK,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		LayoutOrder = order,
		Parent = parent
	})
	local fill = create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 0, height),
		BorderSizePixel = 0,
		Parent = back
	})

	return back, fill
end

local function text(parent, order)
	return create("TextLabel", {
		Size = UDim2.new(1, 0, 0, settings.textSize + 2),
		BackgroundTransparency = 1,
		FontFace = Sense.Theme.Font,
		TextSize = settings.textSize,
		TextColor3 = Color3.new(1, 1, 1),
		TextStrokeTransparency = 0.4,
		LayoutOrder = order,
		Parent = parent
	})
end

local function limbGrid(parent, order)
	local grid = create("Frame", {
		Size = UDim2.fromOffset(LIMB_WIDTH * 2 + LIMB_GAP, 9),
		BackgroundTransparency = 1,
		Visible = false,
		LayoutOrder = order,
		Parent = parent
	})
	local fills = {}
	for i in LIMBS do
		local back = create("Frame", {
			Position = UDim2.fromOffset((i - 1) % 2 * (LIMB_WIDTH + LIMB_GAP), (i - 1) // 2 * 5),
			Size = UDim2.fromOffset(LIMB_WIDTH, 4),
			BackgroundColor3 = BAR_BACK,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			Parent = grid
		})
		fills[i] = create("Frame", {
			Position = UDim2.fromOffset(1, 1),
			Size = UDim2.new(1, -2, 0, 2),
			BorderSizePixel = 0,
			Parent = back
		})
	end

	return grid, fills
end

local function setFill(fill, fraction, full, low)
	fraction = math.clamp(fraction, 0, 1)
	fill.Size = UDim2.new(fraction, -2 * fraction, 0, fill.Size.Y.Offset)
	fill.BackgroundColor3 = low and low:Lerp(full, fraction) or full
end

local function updateHealth(entry)
	local h = entry.humanoid
	setFill(entry.healthFill, h.MaxHealth > 0 and h.Health / h.MaxHealth or 0, entry.colors.health, settings.colors.low)
end

local function updatePosture(entry)
	local p = entry.postureValue
	if not p then
		entry.postureBar.Visible = false
		return
	end

	entry.postureBar.Visible = entry.opts.posture
	local max = p:IsA("DoubleConstrainedValue") and p.MaxValue or 100
	setFill(entry.postureFill, max > 0 and p.Value / max or 0, entry.colors.posture)
end

local function limbFraction(model, name)
	local part = model:FindFirstChild(name)
	local value = part and part:FindFirstChild(LIMB_VALUE)
	if not value or not value:IsA("DoubleConstrainedValue") then
		return nil
	end

	return if value.MaxValue > 0 then value.Value / value.MaxValue else 0
end

local function updateLimbs(entry)
	local fractions = entry.limbFractions
	for i, name in LIMBS do
		local fraction = limbFraction(entry.model, name)
		if fraction then
			entry.hasLimbs = true
		end
		fraction = fraction or 0
		if fractions[i] ~= fraction then
			fractions[i] = fraction
			setFill(entry.limbFills[i], fraction, entry.colors.limbs, settings.colors.low)
		end
	end

	entry.limbGrid.Visible = entry.opts.limbs and entry.hasLimbs
end

local function tint(color, text)
	return string.format('<font color="#%s">%s</font>', color:ToHex(), text)
end

local function escape(text)
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function updateInfo(entry)
	local opts = entry.opts
	local parts = {}
	if opts.distance and entry.distance < math.huge then
		table.insert(parts, tint(entry.colors.distance, string.format("%dm", entry.distance)))
	end
	if opts.weapon then
		local weapon = weaponFor(entry.model)
		if weapon then
			table.insert(parts, tint(entry.colors.weapon, escape(weapon)))
		end
	end

	local info = table.concat(parts, "  ")
	entry.info.Visible = info ~= ""
	if entry.info.Text ~= info then
		entry.info.Text = info
	end
end

local function style(entry)
	local opts = entry.opts
	recolor(entry)
	local colors = entry.colors
	entry.name.Text = nameFor(entry.model, entry.player)
	entry.name.TextColor3 = colors.names
	entry.name.Visible = opts.names
	entry.healthBar.Visible = opts.health
	entry.gui.MaxDistance = settings.range
	entry.gui.Enabled = opts.names or opts.distance or opts.weapon or opts.health or opts.posture or opts.limbs
	for _, label in { entry.name, entry.info } do
		label.TextSize = settings.textSize
		label.Size = UDim2.new(1, 0, 0, settings.textSize + 2)
	end

	if entry.highlight then
		entry.highlight.FillColor = colors.chams
		entry.highlight.OutlineColor = colors.chams
		entry.highlight.FillTransparency = settings.fill
	end

	updateHealth(entry)
	updatePosture(entry)
	updateInfo(entry)
	table.clear(entry.limbFractions)
	updateLimbs(entry)
end

local function removeEntry(model)
	local entry = entries[model]
	if entry then
		entries[model] = nil
		Esp.count -= 1
		enabledTrove:Remove(entry.trove)
	end

	local waiting = pending[model]
	if waiting then
		pending[model] = nil
		enabledTrove:Remove(waiting)
	end
end

local function addEntry(model)
	if entries[model] or not wanted(model) then
		return
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local head = model:FindFirstChild("Head")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not humanoid or not head or not root then
		if not pending[model] then
			local waiting = enabledTrove:Extend()
			pending[model] = waiting
			waiting:Connect(model.ChildAdded, function()
				if model:FindFirstChildOfClass("Humanoid") and model:FindFirstChild("Head") and model:FindFirstChild("HumanoidRootPart") then
					pending[model] = nil
					enabledTrove:Remove(waiting)
					addEntry(model)
				end
			end)
		end

		return
	end

	local entryTrove = enabledTrove:Extend()
	local gui = entryTrove:Add(create("BillboardGui", {
		Name = "w_wEsp",
		Adornee = head,
		AlwaysOnTop = true,
		LightInfluence = 0,
		Size = UDim2.fromOffset(200, 60),
		SizeOffset = Vector2.new(0, 0.5),
		StudsOffsetWorldSpace = Vector3.new(0, 1.2, 0),
		MaxDistance = settings.range,
		ResetOnSpawn = false
	}))
	create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 1),
		Parent = gui
	})

	local player = playerOf(model)
	local entry = {
		model = model,
		player = player,
		opts = player and settings.players or settings.npcs,
		humanoid = humanoid,
		head = head,
		root = root,
		gui = gui,
		trove = entryTrove,
		distance = math.huge,
		colors = {},
		limbFractions = {},
		hasLimbs = false,
		name = text(gui, 1),
		info = text(gui, 2)
	}
	entry.info.RichText = true
	recolor(entry)
	entry.healthBar, entry.healthFill = bar(gui, 3, 3)
	entry.postureBar, entry.postureFill = bar(gui, 4, 2)
	entry.limbGrid, entry.limbFills = limbGrid(gui, 5)

	entryTrove:Connect(humanoid.HealthChanged, function()
		updateHealth(entry)
	end)
	entryTrove:Connect(humanoid:GetPropertyChangedSignal("MaxHealth"), function()
		updateHealth(entry)
	end)
	local function watchPosture(value)
		if not value or value.Name ~= "Posture" then
			return
		end

		entry.postureValue = value
		entryTrove:Set("posture", value.Changed:Connect(function()
			updatePosture(entry)
		end))
		updatePosture(entry)
	end
	watchPosture(model:FindFirstChild("Posture"))
	entryTrove:Connect(model.ChildAdded, watchPosture)
	for _, attribute in { "Race", "Team" } do
		entryTrove:Connect(model:GetAttributeChangedSignal(attribute), function()
			style(entry)
		end)
	end
	entryTrove:Connect(model.AncestryChanged, function(_, parent)
		if not parent then
			removeEntry(model)
		end
	end)

	entries[model] = entry
	Esp.count += 1
	style(entry)
	gui.Parent = folder
end

local function highlightFor(entry)
	if not entry.highlight then
		local color = entry.colors.chams
		entry.highlight = entry.trove:Add(create("Highlight", {
			Name = "w_wOutline",
			Adornee = entry.model,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			FillColor = color,
			OutlineColor = color,
			FillTransparency = settings.fill,
			OutlineTransparency = 0,
			Enabled = false,
			Parent = folder
		}))
	end

	return entry.highlight
end

local function charactersFolder()
	return Path.find(Config.Visuals.Characters)
end

-- factions can show up after the character does, and yours can change
local function recheck()
	for model in table.clone(entries) do
		if not wanted(model) then
			removeEntry(model)
		end
	end
	local live = charactersFolder()
	for _, model in live and live:GetChildren() or {} do
		addEntry(model)
	end
	for _, player in Players:GetPlayers() do
		if player.Character then
			addEntry(player.Character)
		end
	end
end

local function step(dt)
	sinceSides += dt
	if sinceSides >= SIDE_INTERVAL and (settings.players.hideOwn or settings.npcs.hideOwn) then
		sinceSides = 0
		recheck()
	end

	elapsed += dt
	if elapsed < UPDATE_INTERVAL then
		return
	end
	elapsed = 0

	local character = LocalPlayer.Character
	local myRoot = character and character:FindFirstChild("HumanoidRootPart")
	local camera = workspace.CurrentCamera
	local origin = myRoot and myRoot.Position or (camera and camera.CFrame.Position)
	if not origin then
		return
	end

	local near = {}
	for _, entry in entries do
		local distance = math.floor((entry.root.Position - origin).Magnitude + 0.5)
		local inRange = distance <= settings.range
		if distance ~= entry.distance and inRange then
			entry.distance = distance
			updateInfo(entry)
		end
		entry.distance = distance

		if entry.opts.limbs and inRange then
			updateLimbs(entry)
		end

		if entry.opts.chams and inRange then
			table.insert(near, entry)
		elseif entry.highlight and entry.highlight.Enabled then
			entry.highlight.Enabled = false
		end
	end

	table.sort(near, function(a, b)
		return a.distance < b.distance
	end)
	for i, entry in near do
		local show = i <= settings.maxChams
		if show then
			highlightFor(entry).Enabled = true
		elseif entry.highlight and entry.highlight.Enabled then
			entry.highlight.Enabled = false
		end
	end
end

local function enable()
	enabledTrove = trove:Extend()
	folder = enabledTrove:Add(create("Folder", {
		Name = "w_wEsp"
	}))

	local live = charactersFolder()
	if live then
		enabledTrove:Connect(live.ChildAdded, addEntry)
		enabledTrove:Connect(live.ChildRemoved, removeEntry)
		for _, model in live:GetChildren() do
			addEntry(model)
		end
	end

	local function watchPlayer(player)
		if player == LocalPlayer then
			return
		end
		enabledTrove:Connect(player.CharacterAdded, function(model)
			task.defer(addEntry, model)
		end)
		if player.Character then
			addEntry(player.Character)
		end
	end
	enabledTrove:Connect(Players.PlayerAdded, watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end

	enabledTrove:Connect(RunService.Heartbeat, step)
	folder.Parent = guiParent()
	elapsed = UPDATE_INTERVAL
end

local function disable()
	if enabledTrove then
		trove:Remove(enabledTrove)
		enabledTrove = nil
	end
	table.clear(entries)
	table.clear(pending)
	folder = nil
	Esp.count = 0
end

function Esp.setEnabled(value)
	settings.enabled = value
	if value and not enabledTrove and trove then
		enable()
	elseif not value then
		disable()
	end
end

function Esp.refresh()
	if not enabledTrove then
		return
	end

	recheck()

	for _, entry in entries do
		style(entry)
	end
	elapsed = UPDATE_INTERVAL
end

function Esp.start(parentTrove)
	trove = parentTrove
	trove:Add(disable)
	loadNames()

	-- Ally changes recolor or hide entries right away, without waiting on any tab.
	trove:Connect(Allies.Changed, function()
		task.defer(Esp.refresh)
	end)

	local live = charactersFolder()
	if live then
		trove:Connect(live.ChildAdded, function(model)
			task.defer(noteNpc, model)
		end)
		for _, model in live:GetChildren() do
			noteNpc(model)
		end
	end

	if settings.enabled then
		enable()
	end
end

return Esp
end

__modules["Features/Visuals/EventMarker"] = function()
local Services = require("Util/Services")
local Sense = require("Packages/Sense")
local Esp = require("Features/Visuals/Esp")
local HouseDoors = require("Features/Alerts/HouseDoors")
local WorldEvent = require("Features/Alerts/WorldEvent")

local RunService = Services.RunService
local LocalPlayer = Services.Players.LocalPlayer

local MARGIN = 60
local RAISE = Vector3.new(0, 8, 0)

-- Points to the world event, and inside Kyogai's house to its doors. It's drawn on the screen and not in the world, so it works for a place
-- that isn't loaded, and stays on the edge of the screen when that place is out of view.
local EventMarker = {}

local settings = Esp.settings
local trove
local markerTrove
local gui
local labels = {}

-- where on the screen a point goes, from what the camera says about it
function EventMarker.place(point, size)
	local middle = size / 2
	local away = Vector2.new(point.X, point.Y) - middle
	local behind = point.Z <= 0
	if behind then
		-- the camera mirrors what's behind it
		away = -away
	end

	local room = middle - Vector2.new(MARGIN, MARGIN)
	local out = math.max(math.abs(away.X) / room.X, math.abs(away.Y) / room.Y)
	if out > 1 or behind then
		away = out > 0 and away / out or Vector2.new(0, room.Y)
	end

	return middle + away
end

local function labelFor(i)
	local label = labels[i]
	if not label then
		label = Instance.new("TextLabel")
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Size = UDim2.fromOffset(200, 40)
		label.BackgroundTransparency = 1
		label.FontFace = Sense.Theme.FontBold
		label.TextStrokeTransparency = 0.4
		label.Parent = gui
		labels[i] = label
	end

	return label
end

function EventMarker.marks()
	-- the place on the map means nothing from inside the arena
	if WorldEvent.inArena() then
		return HouseDoors.list()
	end

	local marks = {}
	for _, event in WorldEvent.list() do
		if event.position then
			table.insert(marks, {
				position = event.position + RAISE,
				text = string.format("%s\n%dm", event.name, event.distance),
				color = settings.events.color,
			})
		end
	end

	return marks
end

local function draw()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local shown = 0
	for _, mark in EventMarker.marks() do
		shown += 1
		local label = labelFor(shown)
		local spot = EventMarker.place(camera:WorldToViewportPoint(mark.position), camera.ViewportSize)
		label.Position = UDim2.fromOffset(math.round(spot.X), math.round(spot.Y))
		label.Text = mark.text
		label.TextColor3 = mark.color
		label.TextSize = settings.textSize + 1
		label.Visible = true
	end
	for i = shown + 1, #labels do
		labels[i].Visible = false
	end
end

function EventMarker.refresh()
	if not trove then
		return
	end

	local want = settings.enabled and settings.events.enabled
	WorldEvent.wanted.esp = want
	if want and not markerTrove then
		markerTrove = trove:Extend()
		gui = markerTrove:Add(Instance.new("ScreenGui"))
		gui.Name = "w_wEvents"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.Parent = Sense.GuiParent or LocalPlayer:FindFirstChildOfClass("PlayerGui")
		markerTrove:Connect(RunService.RenderStepped, draw)
	elseif not want and markerTrove then
		trove:Remove(markerTrove)
		markerTrove = nil
		table.clear(labels)
	end
end

function EventMarker.start(parentTrove)
	trove = parentTrove
	EventMarker.refresh()
end

return EventMarker
end

__modules["Features/Visuals/Preview"] = function()
local Esp = require("Features/Visuals/Esp")
local Sense = require("Packages/Sense")

local HEIGHT = 230
local BODY = Color3.fromRGB(70, 70, 70)
local OUTLINE = Color3.new(0, 0, 0)
local BAR_BACK = Color3.fromRGB(15, 15, 15)
local HEALTH = 0.7
local POSTURE = 0.4
local LIMB_SAMPLE = { 1, 0.55, 0.8, 0.2 }
local FIGURE_TOP = 78
local FIGURE_HEIGHT = 124
local WIDTH_RATIO = 0.55

local SAMPLES = {
	Players = {
		name = "Player",
		info = "35m  Katana"
	},
	NPCs = {
		name = "Bandit",
		info = "35m  Water"
	}
}

local Preview = {}

local function create(class, props)
	local inst = Instance.new(class)
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
	end
	for k, v in props do
		inst[k] = v
	end

	return inst
end

local function rect(parent, x, y, w, h, color, transparency)
	return create("Frame", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = color,
		BackgroundTransparency = transparency or 0,
		Parent = parent
	})
end

local function placeLine(frame, a, b)
	local delta = b - a
	local center = (a + b) / 2
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromOffset(center.X, center.Y)
	frame.Size = UDim2.fromOffset(delta.Magnitude, 1)
	frame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
end

local function figure(parent, x, y, height)
	local unit = height / 6.2
	local parts = {}

	local function part(px, py, pw, ph, round)
		local frame = rect(parent, math.round(x + px * unit), math.round(y + py * unit), math.round(pw * unit), math.round(ph * unit), BODY)
		if round then
			create("UICorner", {
				CornerRadius = UDim.new(0.5, 0),
				Parent = frame
			})
		end
		table.insert(parts, frame)
	end

	part(-0.6, 0, 1.2, 1.2, true)
	part(-1, 1.25, 2, 2.1)
	part(-1.55, 1.25, 0.5, 2)
	part(1.05, 1.25, 0.5, 2)
	part(-1, 3.4, 0.95, 2.8)
	part(0.05, 3.4, 0.95, 2.8)

	return parts
end

function Preview.build(Box, trove)
	local settings = Esp.settings
	local holder = Box:AddFrame(HEIGHT)
	holder.ClipsDescendants = true

	local area = rect(holder, 0, 0, 0, HEIGHT, Color3.fromRGB(14, 14, 14))
	area.Size = UDim2.new(1, 0, 1, 0)

	local which = "Players"
	local parts = {}
	local strokes = {}
	local overlay

	local function clear()
		for _, frame in parts do
			frame:Destroy()
		end
		table.clear(parts)
		table.clear(strokes)
		if overlay then
			overlay:Destroy()
		end
	end

	local function render()
		clear()

		local width = area.AbsoluteSize.X
		if width <= 0 then
			width = 200
		end

		local opts = which == "NPCs" and settings.npcs or settings.players
		local sample = SAMPLES[which]
		local function pick(key)
			return Esp.colorOf(opts, key)
		end
		local shown = settings.enabled and opts.enabled
		local centerX = math.round(width / 2)

		parts = figure(area, centerX, FIGURE_TOP, FIGURE_HEIGHT)
		overlay = create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = area
		})

		if not shown then
			create("TextLabel", {
				Position = UDim2.fromOffset(0, 8),
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				FontFace = Sense.Theme.Font,
				TextSize = 12,
				TextColor3 = Sense.Theme.TextDim,
				Text = settings.enabled and ("Show " .. which .. " is off") or "ESP is off",
				Parent = overlay
			})
			return
		end

		if opts.chams then
			local chams = pick("chams")
			local tint = BODY:Lerp(chams, 1 - settings.fill)
			for _, frame in parts do
				frame.BackgroundColor3 = tint
				table.insert(strokes, create("UIStroke", {
					Color = chams,
					Thickness = 1,
					Parent = frame
				}))
			end
		end

		local boxHeight = FIGURE_HEIGHT
		local boxWidth = math.round(boxHeight * WIDTH_RATIO)
		local boxX = centerX - math.round(boxWidth / 2)
		local boxY = FIGURE_TOP

		if opts.tracers then
			local origin = Vector2.new(width / 2, HEIGHT)
			if settings.tracerFrom == "Center" then
				origin = Vector2.new(width / 2, HEIGHT / 2)
			elseif settings.tracerFrom == "Mouse" then
				origin = Vector2.new(width * 0.2, HEIGHT * 0.85)
			end
			local tracer = rect(overlay, 0, 0, 1, 1, pick("tracers"))
			placeLine(tracer, origin, Vector2.new(centerX, boxY + boxHeight))
		end

		if opts.boxes then
			if opts.boxFill then
				rect(overlay, boxX, boxY, boxWidth, boxHeight, pick("boxFill"), 0.85)
			end

			local length = if opts.boxStyle == "Corners" then math.round(math.min(boxWidth, boxHeight) * 0.25) else nil
			local lines = {}
			for _, c in {
				{ boxX, boxY, 1, 1 },
				{ boxX + boxWidth, boxY, -1, 1 },
				{ boxX, boxY + boxHeight, 1, -1 },
				{ boxX + boxWidth, boxY + boxHeight, -1, -1 },
			} do
				local cx, cy, dx, dy = c[1], c[2], c[3], c[4]
				local across = length or boxWidth
				local down = length or boxHeight
				table.insert(lines, { if dx > 0 then cx else cx - across, cy, across + 1, 1 })
				table.insert(lines, { cx, if dy > 0 then cy else cy - down, 1, down + 1 })
			end
			for _, l in lines do
				rect(overlay, l[1] - 1, l[2] - 1, l[3] + 2, l[4] + 2, OUTLINE)
			end
			for _, l in lines do
				rect(overlay, l[1], l[2], l[3], l[4], pick("boxes"))
			end

			if opts.boxHealth then
				local filled = math.round(boxHeight * HEALTH)
				rect(overlay, boxX - 6, boxY - 1, 4, boxHeight + 2, OUTLINE)
				rect(overlay, boxX - 5, boxY + boxHeight - filled, 2, filled, Esp.healthColor(HEALTH, pick("boxHealth")))
			end
		end

		local stack = {}
		if opts.names then
			table.insert(stack, { kind = "text", text = sample.name, color = pick("names") })
		end
		local info = {}
		if opts.distance then
			table.insert(info, string.format('<font color="#%s">%s</font>', pick("distance"):ToHex(), string.match(sample.info, "^(%S+)")))
		end
		if opts.weapon then
			table.insert(info, string.format('<font color="#%s">%s</font>', pick("weapon"):ToHex(), string.match(sample.info, "(%S+)$")))
		end
		if #info > 0 then
			table.insert(stack, { kind = "text", text = table.concat(info, "  "), color = Color3.new(1, 1, 1), rich = true })
		end
		if opts.health then
			table.insert(stack, { kind = "bar", height = 3, fraction = HEALTH, color = Esp.healthColor(HEALTH, pick("health")) })
		end
		if opts.posture then
			table.insert(stack, { kind = "bar", height = 2, fraction = POSTURE, color = pick("posture") })
		end
		if opts.limbs then
			table.insert(stack, { kind = "limbs" })
		end

		local y = FIGURE_TOP - 6
		for i = #stack, 1, -1 do
			local item = stack[i]
			if item.kind == "bar" then
				y -= item.height + 2
				local back = rect(overlay, centerX - 35, y, 70, item.height + 2, BAR_BACK, 0.25)
				rect(back, 1, 1, math.round(68 * item.fraction), item.height, item.color)
			elseif item.kind == "limbs" then
				y -= 9
				for i, fraction in LIMB_SAMPLE do
					local back = rect(overlay, centerX - 35 + (i - 1) % 2 * 36, y + (i - 1) // 2 * 5, 34, 4, BAR_BACK, 0.25)
					rect(back, 1, 1, math.round(32 * fraction), 2, Esp.healthColor(fraction, pick("limbs")))
				end
			else
				local size = settings.textSize
				y -= size + 2
				create("TextLabel", {
					Position = UDim2.fromOffset(0, y),
					Size = UDim2.new(1, 0, 0, size + 2),
					BackgroundTransparency = 1,
					FontFace = Sense.Theme.Font,
					TextSize = size,
					TextColor3 = item.color,
					RichText = item.rich == true,
					TextStrokeTransparency = 0.4,
					Text = item.text,
					Parent = overlay
				})
			end
			y -= 1
		end
	end

	local queued = false
	local function schedule()
		if queued then
			return
		end

		queued = true
		task.defer(function()
			queued = false
			if holder.Parent then
				render()
			end
		end)
	end

	Box:AddDropdown({
		Text = "Preview",
		Flag = "VisualsPreviewKind",
		Options = { "Players", "NPCs" },
		Default = which,
		Callback = function(value)
			which = value or "Players"
			schedule()
		end,
	})

	trove:Connect(holder:GetPropertyChangedSignal("AbsoluteSize"), schedule)

	Preview.update = schedule
	render()
end

function Preview.update() end

return Preview
end

__modules["Features/Visuals"] = function()
local Esp = require("Features/Visuals/Esp")
local Draw = require("Features/Visuals/Draw")
local EventMarker = require("Features/Visuals/EventMarker")
local Preview = require("Features/Visuals/Preview")
local LazyDropdown = require("Util/LazyDropdown")

local Visuals = {
	Title = "Visuals",
	Icon = "eye",
}

-- One per ESP group: keeps the pickers that follow a default showing that default.
local syncers = {}

local function refresh()
	for _, sync in syncers do
		sync()
	end

	Esp.refresh()
	Draw.refresh()
	EventMarker.refresh()
	Preview.update()
end

-- Config files store colors as hex, so compare with that much slack.
local function close(a, b)
	return math.abs(a.R - b.R) < 0.004 and math.abs(a.G - b.G) < 0.004 and math.abs(a.B - b.B) < 0.004
end

local function groupBox(Tab, side, title, prefix, colorFlag, opts, extra)
	local pickers = {}

	local function sync()
		for key, picker in pickers do
			local base = Esp.baseColor(opts, key)
			local custom = opts.colors[key]
			if custom and close(custom, base) then
				opts.colors[key] = nil
				custom = nil
			end
			if not custom then
				picker:Set(base, true)
			end
		end
	end

	table.insert(syncers, sync)

	-- Gives an option's toggle its own color swatch.
	local function withColor(toggle, key, flag)
		toggle:AddColorPicker({
			Flag = flag .. "Color",
			Default = Esp.baseColor(opts, key),
			Callback = function(color)
				opts.colors[key] = not close(color, Esp.baseColor(opts, key)) and color or nil
				refresh()
			end,
		})
		pickers[key] = toggle.Addons[#toggle.Addons]
	end

	local Box = Tab:AddGroupbox({
		Name = title,
		Side = side
	})

	Box:AddToggle({
		Text = "Show " .. title,
		Flag = prefix,
		Default = opts.enabled,
		Callback = function(value)
			opts.enabled = value
			refresh()
		end,
	}):AddColorPicker({
		Flag = colorFlag,
		Default = opts.color,
		Callback = function(color)
			opts.color = color
			refresh()
		end,
	})

	Box:AddToggle({
		Text = "Hide my own faction / race",
		Flag = prefix .. "HideOwn",
		Default = opts.hideOwn,
		Callback = function(value)
			opts.hideOwn = value
			refresh()
		end,
	})

	Box:AddDivider()

	if extra then
		extra(Box)
		Box:AddDivider()
	end

	for _, def in {
		{ "Names", "Names", "names" },
		{ "Distance", "Distance", "distance" },
		{ "Weapon / breathing", "Weapon", "weapon" },
		{ "Health bar", "Health", "health" },
		{ "Posture bar", "Posture", "posture" },
		{ "Limb health", "Limbs", "limbs" },
		{ "Outline", "Chams", "chams" },
	} do
		withColor(Box:AddToggle({
			Text = def[1],
			Flag = prefix .. def[2],
			Default = opts[def[3]],
			Callback = function(value)
				opts[def[3]] = value
				refresh()
			end,
		}), def[3], prefix .. def[2])
	end

	if not Draw.available then
		Box:AddLabel({
			Text = "Boxes and tracers need Volt's DrawingImmediate.",
			Wrap = true
		})

		return Box
	end

	Box:AddDivider()

	withColor(Box:AddToggle({
		Text = "Boxes",
		Flag = prefix .. "Boxes",
		Default = opts.boxes,
		Callback = function(value)
			opts.boxes = value
			refresh()
		end,
	}), "boxes", prefix .. "Boxes")

	Box:AddDropdown({
		Text = "Box style",
		Flag = prefix .. "BoxStyle",
		Options = { "Full", "Corners" },
		Default = opts.boxStyle,
		Callback = function(value)
			opts.boxStyle = value or "Full"
			refresh()
		end,
	})

	withColor(Box:AddToggle({
		Text = "Box fill",
		Flag = prefix .. "BoxFill",
		Default = opts.boxFill,
		Callback = function(value)
			opts.boxFill = value
			refresh()
		end,
	}), "boxFill", prefix .. "BoxFill")

	withColor(Box:AddToggle({
		Text = "Health bar on box",
		Flag = prefix .. "BoxHealth",
		Default = opts.boxHealth,
		Callback = function(value)
			opts.boxHealth = value
			refresh()
		end,
	}), "boxHealth", prefix .. "BoxHealth")

	withColor(Box:AddToggle({
		Text = "Tracers",
		Flag = prefix .. "Tracers",
		Default = opts.tracers,
		Callback = function(value)
			opts.tracers = value
			refresh()
		end,
	}), "tracers", prefix .. "Tracers")

	return Box
end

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
			Draw.refresh()
			EventMarker.refresh()
			Preview.update()
		end,
	}):AddKeybind({
		Text = "ESP",
		Flag = "VisualsEspKey",
		Mode = "Toggle"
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
			refresh()
		end,
	})

	Main:AddSlider({
		Text = "Text size",
		Flag = "VisualsTextSize",
		Default = settings.textSize,
		Min = 10,
		Max = 20,
		Step = 1,
		Callback = function(value)
			settings.textSize = value
			refresh()
		end,
	})

	Main:AddToggle({
		Text = "World events",
		Description = "Points to the world event in your server from any distance, on the edge of the screen when it's behind you. Inside Kyogai's house it marks the doors you've tried.",
		Flag = "VisualsEvents",
		Default = settings.events.enabled,
		Callback = function(value)
			settings.events.enabled = value
			refresh()
		end,
	}):AddColorPicker({
		Flag = "VisualsEventsColor",
		Default = settings.events.color,
		Callback = function(color)
			settings.events.color = color
			refresh()
		end,
	})

	Main:AddToggle({
		Text = "Demons in their own color",
		Flag = "VisualsDemonColor",
		Default = settings.demonColor,
		Callback = function(value)
			settings.demonColor = value
			refresh()
		end,
	}):AddColorPicker({
		Flag = "VisualsDemonColorPick",
		Default = colors.demon,
		Callback = function(color)
			colors.demon = color
			refresh()
		end,
	})

	Main:AddLabel({
		Text = "Health color"
	}):AddColorPicker({
		Flag = "VisualsHealthColor",
		Default = colors.health,
		Callback = function(color)
			colors.health = color
			refresh()
		end,
	})

	Main:AddLabel({
		Text = "Posture color"
	}):AddColorPicker({
		Flag = "VisualsPostureColor",
		Default = colors.posture,
		Callback = function(color)
			colors.posture = color
			refresh()
		end,
	})

	Main:AddLabel({
		Text = "Low health color"
	}):AddColorPicker({
		Flag = "VisualsLowHealthColor",
		Default = colors.low,
		Callback = function(color)
			colors.low = color
			refresh()
		end,
	})

	if Draw.available then
		Main:AddDropdown({
			Text = "Tracers from",
			Flag = "VisualsTracerFrom",
			Options = { "Bottom", "Center", "Mouse" },
			Default = settings.tracerFrom,
			Callback = function(value)
				settings.tracerFrom = value or "Bottom"
				refresh()
			end,
		})
	end

	Main:AddDivider()

	Main:AddSlider({
		Text = "Max outlines",
		Flag = "VisualsMaxOutlines",
		Default = settings.maxChams,
		Min = 1,
		Max = 25,
		Step = 1,
		Callback = function(value)
			settings.maxChams = value
			refresh()
		end,
	})

	Main:AddSlider({
		Text = "Outline fill",
		Flag = "VisualsFill",
		Suffix = "%",
		Default = math.floor(settings.fill * 100 + 0.5),
		Min = 0,
		Max = 100,
		Step = 5,
		Callback = function(value)
			settings.fill = value / 100
			refresh()
		end,
	})

	Main:AddLabel({
		Text = "Roblox draws at most 31 outlines.",
		Wrap = true
	})

	local Look = Tab:AddGroupbox({
		Name = "Preview",
		Side = "Right"
	})
	Preview.build(Look, ctx.trove)

	groupBox(Tab, "Left", "Players", "VisualsPlayers", "VisualsPlayerColor", settings.players)
	groupBox(Tab, "Right", "NPCs", "VisualsNpcs", "VisualsNpcColor", settings.npcs, function(Box)
		local names
		local queued = false

		local function rebuildSoon()
			if queued or not names then
				return
			end

			queued = true
			task.defer(function()
				queued = false
				names.rebuild()
			end)
		end

		Box:AddDropdown({
			Text = "Which NPCs",
			Flag = "VisualsNpcFilter",
			Options = { "All", "Only picked", "Hide picked" },
			Default = settings.npcFilter,
			Callback = function(value)
				settings.npcFilter = value or "All"
				refresh()
			end,
		})

		local picker = Box:AddDropdown({
			Text = "Picked NPCs",
			Flag = "VisualsNpcPicked",
			Options = {},
			Multi = true,
			Default = {},
			Callback = function(value)
				settings.npcPicked = value or {}
				rebuildSoon()
				refresh()
			end,
		})

		names = LazyDropdown.wrap(picker, Esp.npcList)
		ctx.trove:Connect(Esp.NpcNamesChanged, rebuildSoon)
	end)

	Esp.start(ctx.trove)
	Draw.start(ctx.trove, ctx.Window)
	EventMarker.start(ctx.trove)
end

function Visuals.status()
	return {
		Esp.settings.enabled and string.format("ESP: on, %d tracked", Esp.count) or "ESP: off"
	}
end

return Visuals
end

__modules["Packages/Sense/Cursor"] = function()
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Theme = require("Packages/Sense/Theme")
local Util = require("Packages/Sense/Util")

local Cursor = {}

local HEIGHT = 16

local function fillRows()
	local rows = {}

	for y = 0, HEIGHT do
		rows[y] = {
			math.floor(y * 6 / 16 + 0.5),
			math.floor(math.min(y * 16 / 6, 22 - y) + 0.5)
		}
	end

	return rows
end

local function outlineRows(fill)
	local rows = {}

	for y = -1, HEIGHT + 1 do
		local left, right

		for near = y - 1, y + 1 do
			local row = fill[near]
			if row then
				left = math.min(left or row[1], row[1])
				right = math.max(right or row[2], row[2])
			end
		end

		rows[y] = {
			left - 1,
			right + 1
		}
	end

	return rows
end

local function drawRows(parent, rows, color, zIndex)
	local frames = {}

	for y, row in rows do
		table.insert(frames, Util.create("Frame", {
			Position = UDim2.fromOffset(row[1], y),
			Size = UDim2.fromOffset(row[2] - row[1] + 1, 1),
			BackgroundColor3 = color,
			ZIndex = zIndex,
			Parent = parent
		}))
	end

	return frames
end

function Cursor.attach(library, parent)
	local gui = library._trove:Add(Util.create("ScreenGui", {
		Name = "SenseCursor",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 100000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parent
	}))

	local container = Util.create("Frame", {
		Name = "Cursor",
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = gui
	})

	local fill = fillRows()
	drawRows(container, outlineRows(fill), Theme.Outline, 1)
	local fills = drawRows(container, fill, Theme.Accent, 2)

	library:OnAccentChanged(function(color)
		for _, frame in fills do
			frame.BackgroundColor3 = color
		end
	end)

	local follow

	return function(active)
		if active == (follow ~= nil) then
			return
		end

		if not active then
			library:Disconnect(follow)
			follow = nil
			container.Visible = false

			return
		end

		local last
		follow = library:Extend()
		follow:Connect(RunService.RenderStepped, function()
			local show = not UserInputService.MouseIconEnabled
			container.Visible = show

			if not show then
				return
			end

			local mouse = UserInputService:GetMouseLocation()
			if mouse ~= last then
				last = mouse
				container.Position = UDim2.fromOffset(math.round(mouse.X), math.round(mouse.Y))
			end
		end)
	end
end

return Cursor
end

__modules["Packages/Sense/Elements/Addons"] = function()
-- Addons
-- Gives a row element :AddKeybind() and :AddColorPicker(), which place small widgets on its right side.
-- Container: ReplicatedStorage.Sense.Elements

local ColorPicker = require("Packages/Sense/Elements/ColorPicker")
local Keybind = require("Packages/Sense/Elements/Keybind")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local Addons = {}

function Addons.attach(element: any, row: Frame)
	element.Addons = {}

	local holder: Frame? = nil
	local function getHolder(): Frame
		if holder then
			return holder
		end
		local created: Frame = Util.create("Frame", {
			Name = "Addons",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -18, 0, 0),
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = row,
		}, {
			Util.create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			}),
		})
		holder = created
		
		return created
	end

	-- Both return the parent element so calls can be chained; the addon itself is in element.Addons.
	function element:AddKeybind(options: Types.KeybindOptions)
		table.insert(self.Addons, Keybind(self, getHolder(), options))

		return self
	end

	function element:AddColorPicker(options: Types.ColorPickerOptions)
		table.insert(self.Addons, ColorPicker(self, getHolder(), options))

		return self
	end
end

return Addons
end

__modules["Packages/Sense/Elements/Base"] = function()
-- Base
-- Shared behaviour for every element: value storage, flags, change listeners, row creation.
-- Container: ReplicatedStorage.Sense.Elements

local Signal = require("Packages/Signal")
local Theme = require("Packages/Sense/Theme")
local Util = require("Packages/Sense/Util")

local Base = {}

-- Creates the element object and registers its flag with the library.
function Base.new(groupbox: any, kind: string, flag: string?, default: any): any
	local library = groupbox.Library
	local element: any = {
		Type = kind,
		Library = library,
		Groupbox = groupbox,
		Flag = flag,
		Value = default,
		Changed = Signal.new(),
	}

	-- Calls `callback(value)` every time the value changes. Returns the element for chaining.
	function element:OnChanged(callback: (any) -> ())
		library:Connect(self.Changed, callback)
		
		return self
	end

	function element:Get(): any
		return self.Value
	end

	-- Stores the value, updates the flag and notifies listeners (unless silent).
	function element:_commit(value: any, silent: boolean?)
		self.Value = value

		if self.Flag then
			library.Flags[self.Flag] = value
		end

		if not silent then
			task.spawn(self.Changed.Fire, self.Changed, value)
		end
	end

	if flag then
		if library.Elements[flag] then
			warn(`[Sense] Flag "{flag}" is used by more than one element`)
		end

		library.Flags[flag] = default
		library.Elements[flag] = element
	end

	return element
end

-- A full-width row in the groupbox body, placed after everything added so far.
function Base.row(groupbox: any, height: number): Frame
	groupbox._order += 1

	local row = Util.create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		LayoutOrder = groupbox._order,
		Parent = groupbox.Body,
	})
	groupbox._lastRow = row

	return row
end

-- A dim, wrapped line under the last row that says what the element does.
function Base.describe(groupbox: any, text: string?)
	if not text or text == "" then
		return
	end

	local described = groupbox._lastRow
	local row = Base.row(groupbox, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	Util.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -36, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = text,
		TextColor3 = Theme.TextDim,
		TextWrapped = true,
		Parent = row,
	})
	groupbox._lastRow = described
end

return Base
end

__modules["Packages/Sense/Elements/Button"] = function()
-- Button
-- A flat bordered button that runs a callback.
-- Container: ReplicatedStorage.Sense.Elements

local Base = require("Packages/Sense/Elements/Base")
local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local create = Util.create

return function(groupbox: any, options: Types.ButtonOptions): any
	local library = groupbox.Library
	local element = Base.new(groupbox, "Button", nil, nil)
	local row = Base.row(groupbox, 25)

	local button = create("TextButton", {
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -36, 1, 0),
		BackgroundColor3 = Theme.Outline,
		Text = "",
		Parent = row,
	})
	local border = Util.inset(button, 1, Theme.BorderLight)
	local face = Util.inset(border, 1, Theme.ButtonTop)
	local gradient = Util.gradient(face, Theme.ButtonTop, Theme.ButtonBottom)

	local label = Util.label({
		Size = UDim2.fromScale(1, 1),
		Text = options.Text,
		FontFace = Theme.FontBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = face,
	})

	-- Flip the gradient while held so the button looks pressed.
	library:Connect(button.MouseButton1Down, function()
		gradient.Rotation = -90
	end)
	
	library:Connect(button.MouseButton1Up, function()
		gradient.Rotation = 90
	end)

	library:Connect(button.MouseLeave, function()
		gradient.Rotation = 90
	end)

	library:Connect(button.Activated, function()
		task.spawn(element.Changed.Fire, element.Changed)
	end)

	function element:SetText(text: string)
		label.Text = text
	end

	if options.Callback then
		element:OnChanged(options.Callback)
	end

	return element
end
end

__modules["Packages/Sense/Elements/ColorPicker"] = function()
-- ColorPicker
-- A small colour swatch on the right of a row that opens a saturation/value square and a hue bar.
-- Container: ReplicatedStorage.Sense.Elements

local Base = require("Packages/Sense/Elements/Base")
local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local SQUARE_SIZE = 146
local HUE_WIDTH = 14
local GAP = 4
local POPUP_SIZE = Vector2.new(GAP * 3 + SQUARE_SIZE + HUE_WIDTH + 8, GAP * 2 + SQUARE_SIZE + 6)

local create = Util.create

local function hueSequence(): ColorSequence
	local keypoints = {}
	
	for index = 0, 6 do
		table.insert(keypoints, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV(index / 6, 1, 1)))
	end

	return ColorSequence.new(keypoints)
end

return function(parent: any, holder: Frame, options: Types.ColorPickerOptions): any
	local library = parent.Library
	local element = Base.new(parent.Groupbox, "ColorPicker", options.Flag, options.Default or Color3.new(1, 1, 1))
	-- Kept separately so hue survives when saturation or value hits zero.
	local hue, saturation, value = element.Value:ToHSV()

	----- Swatch -----
	local swatch = create("TextButton", {
		Size = UDim2.fromOffset(17, 9),
		BackgroundColor3 = Theme.Outline,
		Text = "",
		LayoutOrder = #parent.Addons + 1,
		Parent = holder,
	})
	local swatchFill = Util.inset(swatch, 1, element.Value)
	Util.shade(swatchFill)

	----- Popup -----
	local popup = create("Frame", {
		Name = "ColorPicker",
		Size = UDim2.fromOffset(POPUP_SIZE.X, POPUP_SIZE.Y),
		BackgroundColor3 = Theme.Outline,
		Visible = false,
		Active = true,
		Parent = library.Overlay,
	})
	local popupBorder = Util.inset(popup, 1, Theme.WindowBorderLight)
	local popupBody = Util.inset(popupBorder, 1, Theme.WindowBorderMid)

	-- Saturation (x) / value (y) square: hue colour, white fading right, black fading up.
	local squareBorder = create("Frame", {
		Position = UDim2.fromOffset(GAP, GAP),
		Size = UDim2.fromOffset(SQUARE_SIZE + 2, SQUARE_SIZE + 2),
		BackgroundColor3 = Theme.Outline,
		Parent = popupBody,
	})

	local square = create("TextButton", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.fromOffset(SQUARE_SIZE, SQUARE_SIZE),
		BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
		Text = "",
		Parent = squareBorder,
	})

	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = square,
	}, {
		create("UIGradient", {
			Transparency = NumberSequence.new(0, 1)
		}),
	})

	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		Parent = square,
	}, {
		create("UIGradient", {
			Rotation = 90, 
			Transparency = NumberSequence.new(1, 0)
		}),
	})

	local squareCursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(4, 4),
		BackgroundColor3 = Theme.Outline,
		ZIndex = 3,
		Parent = square,
	})
	Util.inset(squareCursor, 1, Color3.new(1, 1, 1))

	-- Hue bar.
	local hueBorder = create("Frame", {
		Position = UDim2.fromOffset(GAP * 2 + SQUARE_SIZE + 2, GAP),
		Size = UDim2.fromOffset(HUE_WIDTH + 2, SQUARE_SIZE + 2),
		BackgroundColor3 = Theme.Outline,
		Parent = popupBody,
	})
	local hueBar = create("TextButton", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.fromOffset(HUE_WIDTH, SQUARE_SIZE),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Text = "",
		Parent = hueBorder,
	}, {
		create("UIGradient", {
			Rotation = 90, 
			Color = hueSequence()
		}),
	})
	local hueCursor = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -1, 0, 0),
		Size = UDim2.new(1, 2, 0, 3),
		BackgroundColor3 = Theme.Outline,
		ZIndex = 3,
		Parent = hueBar,
	})
	Util.inset(hueCursor, 1, Color3.new(1, 1, 1))

	----- Behaviour -----
	local function refresh()
		swatchFill.BackgroundColor3 = element.Value
		square.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		squareCursor.Position = UDim2.fromScale(saturation, 1 - value)
		hueCursor.Position = UDim2.new(0, -1, hue, 0)
	end

	function element:Set(color: Color3, silent: boolean?)
		hue, saturation, value = color:ToHSV()
		self:_commit(color, silent)

		refresh()
	end

	local function apply()
		element:_commit(Color3.fromHSV(hue, saturation, value))

		refresh()
	end

	local function dragSquare(mouse: Vector2)
		saturation = math.clamp((mouse.X - square.AbsolutePosition.X) / square.AbsoluteSize.X, 0, 1)
		value = 1 - math.clamp((mouse.Y - square.AbsolutePosition.Y) / square.AbsoluteSize.Y, 0, 1)

		apply()
	end

	local function dragHue(mouse: Vector2)
		hue = math.clamp((mouse.Y - hueBar.AbsolutePosition.Y) / hueBar.AbsoluteSize.Y, 0, 1)
		apply()
	end

	library:Connect(square.MouseButton1Down, function()
		Util.drag(library, dragSquare)
	end)

	library:Connect(hueBar.MouseButton1Down, function()
		Util.drag(library, dragHue)
	end)

	library:Connect(swatch.Activated, function()
		if library:IsPopupOpen(popup) then
			library:ClosePopup()
			return
		end

		-- Open under the swatch, kept on screen.
		local screen = library.Overlay.AbsoluteSize
		local origin = swatch.AbsolutePosition - library.Overlay.AbsolutePosition
		local x = math.clamp(origin.X, 0, math.max(0, screen.X - POPUP_SIZE.X))
		local y = math.clamp(origin.Y + swatch.AbsoluteSize.Y + 3, 0, math.max(0, screen.Y - POPUP_SIZE.Y))
		popup.Position = UDim2.fromOffset(x, y)
		library:OpenPopup(popup, swatch)
	end)

	if options.Callback then
		element:OnChanged(options.Callback)
	end

	refresh()

	return element
end
end

__modules["Packages/Sense/Elements/Dropdown"] = function()
-- Dropdown
-- A flat box that opens a list. Single-select stores a string, Multi stores {[option] = true}.
-- Container: ReplicatedStorage.Sense.Elements

local Base = require("Packages/Sense/Elements/Base")
local Scroll = require("Packages/Sense/Scroll")
local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local OPTION_HEIGHT = 18
local MAX_VISIBLE_OPTIONS = 8

local create = Util.create

return function(groupbox: any, options: Types.DropdownOptions): any
	local library = groupbox.Library
	local multi = options.Multi == true
	local choices: {string} = table.clone(options.Options)

	-- Turns a string / array / set into the stored representation.
	local function normalize(value: any): any
		if not multi then
			return if typeof(value) == "string" and table.find(choices, value) then value else nil
		end

		local set: {[string]: boolean} = {}
		if typeof(value) == "table" then
			for key, item in value do
				if typeof(key) == "number" and typeof(item) == "string" then
					set[item] = true
				elseif typeof(key) == "string" and item == true then
					set[key] = true
				end
			end
		elseif typeof(value) == "string" then
			set[value] = true
		end

		return set
	end

	local element = Base.new(groupbox, "Dropdown", options.Flag, normalize(options.Default))
	local row = Base.row(groupbox, 38)

	Util.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -36, 0, 12),
		Text = options.Text,
		Parent = row,
	})

	local box = create("TextButton", {
		Position = UDim2.fromOffset(18, 16),
		Size = UDim2.new(1, -36, 0, 20),
		BackgroundColor3 = Theme.Outline,
		Text = "",
		Parent = row,
	})
	local face = Util.inset(box, 1, Theme.ControlTop)
	Util.gradient(face, Theme.ControlTop, Theme.ControlBottom)

	local display = Util.label({
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -26, 1, 0),
		TextColor3 = Theme.TextDim,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = face,
	})
	local arrow = Util.arrow(face, Theme.TextDim)
	arrow.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Position = UDim2.new(1, -7, 0.5, 0)

	-- The list lives on the overlay so the groupbox and window never clip it.
	local popup = create("Frame", {
		Name = "DropdownList",
		BackgroundColor3 = Theme.Outline,
		Visible = false,
		Parent = library.Overlay,
	})
	local inner = Util.inset(popup, 1, Theme.Popup)
	local list = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		Parent = inner,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
	})
	Scroll.attach(library, list, inner, false)

	local empty = Util.label({
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 0, OPTION_HEIGHT),
		Text = "Nothing here yet",
		TextColor3 = Theme.TextDark,
		Visible = false,
		Parent = inner,
	})

	local function isSelected(option: string): boolean
		if multi then
			return element.Value[option] == true
		end
		
		return element.Value == option
	end

	local function refresh()
		if multi then
			local selected = {}

			for _, option in choices do
				if element.Value[option] then
					table.insert(selected, option)
				end
			end
			display.Text = if #selected > 0 then table.concat(selected, ", ") else "-"
		else
			display.Text = element.Value or "-"
		end

		for _, child in list:GetChildren() do
			if child:IsA("TextButton") then
				local selected = isSelected(child.Name)
				child.TextColor3 = if selected then Theme.Accent else Theme.Text
				child.FontFace = if selected then Theme.FontBold else Theme.Font
			end
		end
	end

	function element:Set(value: any, silent: boolean?)
		self:_commit(normalize(value), silent)
		refresh()
	end

	local optionTrove = library:Extend()

	local function buildOptions()
		optionTrove:Clean()

		for index, option in choices do
			local item = create("TextButton", {
				Name = option,
				Size = UDim2.new(1, 0, 0, OPTION_HEIGHT),
				BackgroundColor3 = Theme.Popup,
				Text = option,
				FontFace = Theme.Font,
				TextSize = Theme.TextSize,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = index,
				Parent = list,
			})
			optionTrove:Add(item)
			Util.padding(item, 0, 8, 0, 8)
			optionTrove:Connect(item.MouseEnter, function()
				item.BackgroundColor3 = Theme.PopupHover
			end)

			optionTrove:Connect(item.MouseLeave, function()
				item.BackgroundColor3 = Theme.Popup
			end)

			optionTrove:Connect(item.Activated, function()
				if multi then
					local nextValue = table.clone(element.Value)
					nextValue[option] = if nextValue[option] then nil else true
					element:Set(nextValue)
				else
					element:Set(option)
					library:ClosePopup()
				end
			end)
		end

		refresh()
	end

	-- Replaces the option list. Selections that no longer exist are dropped.
	function element:SetOptions(newOptions: {string})
		choices = table.clone(newOptions)
		buildOptions()

		self:Set(self.Value, true)
	end

	library:Connect(box.Activated, function()
		if library:IsPopupOpen(popup) then
			library:ClosePopup()
			return
		end

		-- Lets the owner refresh the options right before the list opens.
		if element.BeforeOpen then
			element.BeforeOpen(element)
		end

		empty.Visible = #choices == 0

		-- Opens downwards, or upwards when the list would run off the bottom of the screen.
		local height = math.clamp(#choices, 1, MAX_VISIBLE_OPTIONS) * OPTION_HEIGHT + 2
		local origin = box.AbsolutePosition - library.Overlay.AbsolutePosition
		local top = origin.Y + box.AbsoluteSize.Y + 1
		if top + height > library.Overlay.AbsoluteSize.Y and origin.Y - height - 1 >= 0 then
			top = origin.Y - height - 1
		end

		popup.Position = UDim2.fromOffset(origin.X, top)
		popup.Size = UDim2.fromOffset(box.AbsoluteSize.X, height)
		library:OpenPopup(popup, box)
	end)
	library:OnAccentChanged(refresh)

	if options.Callback then
		element:OnChanged(options.Callback)
	end

	buildOptions()
	Base.describe(groupbox, options.Description)

	return element
end
end

__modules["Packages/Sense/Elements/Keybind"] = function()
-- Keybind
-- "[E]" text on the right of a row.
--   Left click:  press a key to rebind (Escape / Backspace removes the bind).
--   Right click: pick the mode (Always on / On hotkey / Toggle / Off hotkey) or remove the bind.
-- On a Toggle it drives the toggle; anywhere else it tracks its own Active state.
-- Container: ReplicatedStorage.Sense.Elements

local UserInputService = game:GetService("UserInputService")

local Base = require("Packages/Sense/Elements/Base")
local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local NONE = Enum.KeyCode.Unknown
local MODE_HEIGHT = 18
local MENU_WIDTH = 92

-- Order shown in the right-click menu.
local MODES: {{Id: string, Text: string}} = {
	{
		Id = "Always", 
		Text = "Always on"
	}, -- active no matter what the key does
	{
		Id = "Hold", 
		Text = "On hotkey"
	}, -- active while the key is held
	{
		Id = "Toggle", 
		Text = "Toggle"
	}, -- each press flips it
	{
		Id = "OffHold", 
		Text = "Off hotkey"
	}, -- active unless the key is held
}

local SHORT_NAMES: {[string]: string} = {
	LeftShift = "LSHIFT",
	RightShift = "RSHIFT",
	LeftControl = "LCTRL",
	RightControl = "RCTRL",
	LeftAlt = "LALT",
	RightAlt = "RALT",
	CapsLock = "CAPS",
	Return = "ENTER",
	Insert = "INS",
	Delete = "DEL",
	PageUp = "PGUP",
	PageDown = "PGDN",
}

return function(parent: any, holder: Frame, options: Types.KeybindOptions): any
	local library = parent.Library
	local element = Base.new(parent.Groupbox, "Keybind", options.Flag, options.Default or NONE)
	local defaultMode = options.Mode or "Toggle"
	element.Mode = defaultMode
	element.Active = false
	element.Parent = parent
	element.Name = options.Text or parent.Text or options.Flag or "Keybind"

	local button: TextButton = Util.create("TextButton", {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = Theme.Font,
		TextSize = 11,
		TextColor3 = Theme.TextDim,
		Text = "[-]",
		LayoutOrder = #parent.Addons + 1,
		Parent = holder,
	})

	function element.KeyText(): string
		local key: Enum.KeyCode = element.Value
		return if key == NONE then "-" else (SHORT_NAMES[key.Name] or string.upper(key.Name))
	end

	local function refresh()
		local name = element.KeyText()
		button.Text = `[{name}]`
		button.TextColor3 = Theme.TextDim
	end

	local function isHeld(): boolean
		return element.Value ~= NONE and UserInputService:IsKeyDown(element.Value)
	end

	local function setActive(active: boolean)
		if element.Active == active and (parent.Type ~= "Toggle" or parent.Value == active) then
			return
		end

		element.Active = active
		if parent.Type == "Toggle" then
			parent:Set(active)
		end

		if options.Callback then
			task.spawn(options.Callback, active)
		end
	end

	----- Mode menu (right click) -----
	local menu = Util.create("Frame", {
		Name = "KeybindModes",
		Size = UDim2.fromOffset(MENU_WIDTH, (#MODES + 1) * MODE_HEIGHT + 2),
		BackgroundColor3 = Theme.Outline,
		Visible = false,
		Active = true,
		Parent = library.Overlay,
	})
	local menuBody = Util.inset(menu, 1, Theme.Popup)
	Util.create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder, 
		Parent = menuBody
	})

	local modeButtons: {[string]: TextButton} = {}

	local function refreshModes()
		for id, item in modeButtons do
			local selected = id == element.Mode
			item.TextColor3 = if selected then Theme.Accent else Theme.Text
			item.FontFace = if selected then Theme.FontBold else Theme.Font
		end
	end

	-- Changes the mode and puts Active into the state that mode implies right now.
	function element:SetMode(mode: string)
		if not modeButtons[mode] then
			warn(`[Sense] Unknown keybind mode "{mode}"`)
			return
		end

		self.Mode = mode
		refreshModes()

		if mode == "Always" then
			setActive(true)
		elseif mode == "Hold" then
			setActive(isHeld())
		elseif mode == "OffHold" then
			setActive(not isHeld())
		end
	end

	local function menuItem(id: string, text: string, order: number, activated: () -> ()): TextButton
		local item: TextButton = Util.create("TextButton", {
			Name = id,
			Size = UDim2.new(1, 0, 0, MODE_HEIGHT),
			BackgroundColor3 = Theme.Popup,
			Text = text,
			FontFace = Theme.Font,
			TextSize = Theme.TextSize,
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = order,
			Parent = menuBody,
		})
		Util.padding(item, 0, 8, 0, 8)
		library:Connect(item.MouseEnter, function()
			item.BackgroundColor3 = Theme.PopupHover
		end)

		library:Connect(item.MouseLeave, function()
			item.BackgroundColor3 = Theme.Popup
		end)

		library:Connect(item.Activated, function()
			activated()
			library:ClosePopup()
		end)

		return item
	end

	for index, mode in MODES do
		modeButtons[mode.Id] = menuItem(mode.Id, mode.Text, index, function()
			element:SetMode(mode.Id)
		end)
	end

	menuItem("Unbind", "Remove bind", #MODES + 1, function()
		element:Unbind()
	end)

	library:Connect(button.MouseButton2Click, function()
		if library.Binding or options.Modes == false then
			return
		end

		if library:IsPopupOpen(menu) then
			library:ClosePopup()
			return
		end

		-- Open under the key text, kept on screen.
		local screen = library.Overlay.AbsoluteSize
		local origin = button.AbsolutePosition - library.Overlay.AbsolutePosition
		local menuHeight = (#MODES + 1) * MODE_HEIGHT + 2
		local x = math.clamp(origin.X, 0, math.max(0, screen.X - MENU_WIDTH))
		local y = math.clamp(origin.Y + button.AbsoluteSize.Y + 2, 0, math.max(0, screen.Y - menuHeight))
		menu.Position = UDim2.fromOffset(x, y)
		library:OpenPopup(menu, button)
	end)

	library:OnAccentChanged(refreshModes)

	----- Rebinding (left click) -----
	function element:Set(key: Enum.KeyCode?, silent: boolean?)
		self:_commit(key or NONE, silent)

		refresh()
	end

	-- Clears the key and puts the mode back, so nothing is left holding the feature on.
	function element:Unbind()
		local heldOn = self.Mode == "Always" or self.Mode == "OffHold"
		self:Set(NONE)

		if options.Modes == false then
			return
		end

		self.Mode = defaultMode
		refreshModes()

		if heldOn then
			setActive(false)
		end
	end

	library:Connect(button.Activated, function()
		if library.Binding then
			return
		end

		library:ClosePopup()
		library.Binding = true
		button.Text = "[...]"
		button.TextColor3 = Theme.Accent

		local connection: any
		local function finish(key: Enum.KeyCode?)
			library:Disconnect(connection)

			if key == NONE then
				element:Unbind()
			elseif key then
				element:Set(key)
			else
				refresh()
			end

			-- Deferred so handlers running for this same key press still see Binding = true.
			task.defer(function()
				library.Binding = false
			end)
		end

		connection = library:Connect(UserInputService.InputBegan, function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Keyboard then
				local key = input.KeyCode
				if key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace then
					key = NONE
				end

				finish(key)
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
				finish(nil)
			end
		end)
	end)

	----- Using the bind -----
	-- `processed` is true while typing in a TextBox, so binds stay quiet then.
	library:Connect(UserInputService.InputBegan, function(input: InputObject, processed: boolean)
		if processed or library.Binding or element.Value == NONE or input.KeyCode ~= element.Value then
			return
		end

		local mode = element.Mode
		if mode == "Hold" then
			setActive(true)
		elseif mode == "OffHold" then
			setActive(false)
		elseif mode == "Toggle" then
			local current = if parent.Type == "Toggle" then parent.Value else element.Active
			setActive(not current)
		end
	end)

	library:Connect(UserInputService.InputEnded, function(input: InputObject)
		if element.Value == NONE or input.KeyCode ~= element.Value then
			return
		end

		if element.Mode == "Hold" then
			setActive(false)
		elseif element.Mode == "OffHold" then
			setActive(true)
		end
	end)

	refresh()
	refreshModes()

	-- Keys that only open something have no on/off state to list.
	if options.Modes ~= false then
		table.insert(library._keybinds, element)
	end

	if element.Mode == "Always" or element.Mode == "OffHold" then
		setActive(true)
	end

	return element
end
end

__modules["Packages/Sense/Elements/Label"] = function()
-- Label
-- A line of text. Supports :AddKeybind() and :AddColorPicker() on its right side.
-- Container: ReplicatedStorage.Sense.Elements

local Addons = require("Packages/Sense/Elements/Addons")
local Base = require("Packages/Sense/Elements/Base")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

return function(groupbox: any, options: Types.LabelOptions): any
	local element = Base.new(groupbox, "Label", nil, options.Text)
	element.Text = options.Text
	local row = Base.row(groupbox, 14)

	local label = Util.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -18, 1, 0),
		Text = options.Text,
		Parent = row,
	})

	if options.Wrap then
		row.AutomaticSize = Enum.AutomaticSize.Y
		label.Size = UDim2.new(1, -18, 0, 14)
		label.AutomaticSize = Enum.AutomaticSize.Y
		label.TextWrapped = true
	end

	function element:Set(text: string)
		self.Value = text
		label.Text = text
	end

	Addons.attach(element, row)
	return element
end
end

__modules["Packages/Sense/Elements/Slider"] = function()
-- Slider
-- A thin bar with the current value printed under the end of the fill.
-- Container: ReplicatedStorage.Sense.Elements

local Base = require("Packages/Sense/Elements/Base")
local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local MAX_DECIMALS = 4

local create = Util.create

return function(groupbox: any, options: Types.SliderOptions): any
	local library = groupbox.Library
	local min, max = options.Min, options.Max
	local step = options.Step or 1
	local suffix = options.Suffix or ""

	-- Number of decimals needed to print a multiple of `step` exactly.
	local decimals = 0
	while decimals < MAX_DECIMALS do
		local scaled = step * 10 ^ decimals
		if math.abs(scaled - math.round(scaled)) < 1e-6 then
			break
		end

		decimals += 1
	end

	local valueFormat = `%.{decimals}f`
	
	local function snap(value: number): number
		value = min + math.round((math.clamp(value, min, max) - min) / step) * step
		local scale = 10 ^ decimals

		return math.clamp(math.round(value * scale) / scale, min, max)
	end

	local element = Base.new(groupbox, "Slider", options.Flag, snap(options.Default or min))
	local row = Base.row(groupbox, 30)

	Util.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -36, 0, 12),
		Text = options.Text,
		Parent = row,
	})

	local bar = create("TextButton", {
		Position = UDim2.fromOffset(18, 16),
		Size = UDim2.new(1, -36, 0, 7),
		BackgroundColor3 = Theme.Outline,
		Text = "",
		Parent = row,
	})
	local track = Util.inset(bar, 1, Theme.SliderTop)
	Util.gradient(track, Theme.SliderTop, Theme.SliderBottom)

	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.Accent,
		Parent = track,
	})
	Util.shade(fill)

	local valueLabel = Util.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.fromOffset(0, 12),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Theme.FontBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
		Parent = bar,
	})

	create("UIStroke", {
		Color = Theme.Outline, 
		Thickness = 1, 
		Parent = valueLabel
	})

	local function refresh()
		local alpha = if max > min then (element.Value - min) / (max - min) else 0
		fill.Size = UDim2.fromScale(alpha, 1)
		valueLabel.Position = UDim2.new(alpha, 0, 0, 2)
		valueLabel.Text = string.format(valueFormat, element.Value) .. suffix
	end

	function element:Set(value: number, silent: boolean?)
		local snapped = snap(value)
		if snapped == self.Value then
			refresh()
			return
		end

		self:_commit(snapped, silent)
		refresh()
	end

	local function updateFromMouse(mouse: Vector2)
		local alpha = math.clamp((mouse.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		element:Set(min + (max - min) * alpha)
	end

	library:Connect(bar.MouseButton1Down, function()
		Util.drag(library, updateFromMouse)
	end)

	library:OnAccentChanged(function(color: Color3)
		fill.BackgroundColor3 = color
	end)

	if options.Callback then
		element:OnChanged(options.Callback)
	end
	
	refresh()
	Base.describe(groupbox, options.Description)

	return element
end
end

__modules["Packages/Sense/Elements/Textbox"] = function()
-- Textbox
-- A labelled single-line text input. The value commits when focus is lost.
-- Container: ReplicatedStorage.Sense.Elements

local Base = require("Packages/Sense/Elements/Base")
local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local create = Util.create

return function(groupbox: any, options: Types.TextboxOptions): any
	local library = groupbox.Library
	local element = Base.new(groupbox, "Textbox", options.Flag, options.Default or "")
	local row = Base.row(groupbox, 38)

	Util.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -36, 0, 12),
		Text = options.Text,
		Parent = row,
	})

	local box = create("Frame", {
		Position = UDim2.fromOffset(18, 16),
		Size = UDim2.new(1, -36, 0, 20),
		BackgroundColor3 = Theme.Outline,
		Parent = row,
	})
	local face = Util.inset(box, 1, Theme.ControlTop)
	Util.gradient(face, Theme.ControlTop, Theme.ControlBottom)

	local input = create("TextBox", {
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		FontFace = Theme.Font,
		TextSize = Theme.TextSize,
		TextColor3 = Theme.Text,
		PlaceholderColor3 = Theme.TextDark,
		PlaceholderText = options.Placeholder or "",
		Text = element.Value,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Parent = face,
	})

	function element:Set(value: string, silent: boolean?)
		local text = tostring(value)
		input.Text = text
		
		self:_commit(text, silent)
	end

	library:Connect(input.FocusLost, function()
		if input.Text ~= element.Value then
			element:Set(input.Text)
		end
	end)

	if options.Callback then
		element:OnChanged(options.Callback)
	end

	return element
end
end

__modules["Packages/Sense/Elements/Toggle"] = function()
-- Toggle
-- A small square checkbox with a label. Supports :AddKeybind() and :AddColorPicker().
-- Container: ReplicatedStorage.Sense.Elements

local Addons = require("Packages/Sense/Elements/Addons")
local Base = require("Packages/Sense/Elements/Base")
local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local create = Util.create

return function(groupbox: any, options: Types.ToggleOptions): any
	local library = groupbox.Library
	local element = Base.new(groupbox, "Toggle", options.Flag, options.Default == true)
	element.Text = options.Text
	local row = Base.row(groupbox, 14)

	local button = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})

	local box = create("Frame", {
		Position = UDim2.new(0, 0, 0.5, -4),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = Theme.Outline,
		Parent = row,
	})
	local fill = Util.inset(box, 1, Theme.ControlOff)
	Util.shade(fill)

	Util.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -18, 1, 0),
		Text = options.Text,
		Parent = row,
	})

	local function refresh()
		fill.BackgroundColor3 = if element.Value then Theme.Accent else Theme.ControlOff
	end

	function element:Set(value: boolean, silent: boolean?)
		self:_commit(value == true, silent)
		
		refresh()
	end

	library:Connect(button.Activated, function()
		element:Set(not element.Value)
	end)

	library:OnAccentChanged(refresh)

	Addons.attach(element, row)
	if options.Callback then
		element:OnChanged(options.Callback)
	end

	refresh()
	Base.describe(groupbox, options.Description)

	return element
end
end

__modules["Packages/Sense/Groupbox"] = function()
-- Groupbox
-- A bordered box with its title sitting on the top border. Holds the elements.
-- Container: ReplicatedStorage.Sense

local Elements = "Packages/Sense/Elements"
local Button = require("Packages/Sense/Elements/Button")
local Dropdown = require("Packages/Sense/Elements/Dropdown")
local Label = require("Packages/Sense/Elements/Label")
local Slider = require("Packages/Sense/Elements/Slider")
local Textbox = require("Packages/Sense/Elements/Textbox")
local Toggle = require("Packages/Sense/Elements/Toggle")
local Base = require("Packages/Sense/Elements/Base")

local Scroll = require("Packages/Sense/Scroll")
local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local PADDING_TOP = 16
local PADDING_BOTTOM = 14
local BORDER = 2
local CLIP = 6

local create = Util.create

local Groupbox = {}
Groupbox.__index = Groupbox

function Groupbox.new(tab: any, options: Types.GroupboxOptions): any
	local self: any = setmetatable({}, Groupbox)
	self.Tab = tab
	self.Window = tab.Window
	self.Library = tab.Library
	self.Name = options.Name
	self._order = 0

	local side = if options.Side == "Right" then "Right" else "Left"
	local list = tab.Boxes[side]

	local holder = create("Frame", {
		Name = options.Name,
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundColor3 = Theme.BorderDark,
		LayoutOrder = #list + 1,
		Parent = tab[side],
	})
	self.Holder = holder

	local border = Util.inset(holder, 1, Theme.BorderLight)
	local inner = Util.inset(border, 1, Theme.Groupbox)

	local body = create("ScrollingFrame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, CLIP),
		Size = UDim2.new(1, 0, 1, -CLIP),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		Parent = inner,
	})
	Util.padding(body, PADDING_TOP - CLIP, 10, PADDING_BOTTOM, 10)
	self.Body = body

	local layout = create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = body,
	})
	self.Layout = layout

	Scroll.attach(self.Library, body, inner, true)

	local cut = create("Frame", {
		Name = "Title",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.fromOffset(0, 2),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Theme.Groupbox,
		ZIndex = 2,
		Parent = holder,
	})
	Util.padding(cut, 0, 3, 0, 3)
	Util.label({
		Position = UDim2.fromOffset(0, -6),
		Size = UDim2.fromOffset(0, 12),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = options.Name,
		FontFace = Theme.FontBold,
		Parent = cut,
	})

	self.Library:Connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		body.CanvasSize = UDim2.fromOffset(0, math.ceil(layout.AbsoluteContentSize.Y) + PADDING_TOP - CLIP + PADDING_BOTTOM)
		tab:Relayout()
	end)

	table.insert(list, self)
	table.insert(self.Library._search, {
		Text = options.Name,
		Tab = tab,
		Groupbox = self,
		Row = holder,
	})

	tab:Relayout()
	return self
end

function Groupbox.GetHeight(self: any): number
	return BORDER * 2 + PADDING_TOP + PADDING_BOTTOM + math.ceil(self.Layout.AbsoluteContentSize.Y)
end

function Groupbox.SetHeight(self: any, height: number)
	self.Holder.Size = UDim2.new(1, 0, 0, height)
end

function Groupbox._index(self: any, text: string?, element: any): any
	if text and text ~= "" then
		table.insert(self.Library._search, {
			Text = text,
			Tab = self.Tab,
			Groupbox = self,
			Row = self._lastRow,
			Element = element,
		})
	end

	return element
end

function Groupbox.AddToggle(self: any, options: Types.ToggleOptions): any
	return self:_index(options.Text, Toggle(self, options))
end

function Groupbox.AddSlider(self: any, options: Types.SliderOptions): any
	return self:_index(options.Text, Slider(self, options))
end

function Groupbox.AddDropdown(self: any, options: Types.DropdownOptions): any
	return self:_index(options.Text, Dropdown(self, options))
end

function Groupbox.AddButton(self: any, options: Types.ButtonOptions): any
	return self:_index(options.Text, Button(self, options))
end

function Groupbox.AddTextbox(self: any, options: Types.TextboxOptions): any
	return self:_index(options.Text, Textbox(self, options))
end

function Groupbox.AddLabel(self: any, options: Types.LabelOptions): any
	return self:_index(options.Text, Label(self, options))
end

function Groupbox.AddFrame(self: any, height: number): Frame
	return Base.row(self, height)
end

function Groupbox.AddKeybind(self: any, options: Types.KeybindOptions): any
	local label = self:_index(options.Text or "Keybind", Label(self, {
		Text = options.Text or "Keybind"
	}))

	label:AddKeybind(options)
	return label.Addons[#label.Addons]
end

function Groupbox.AddColorPicker(self: any, options: Types.ColorPickerOptions): any
	local label = self:_index(options.Text or "Color", Label(self, {
		Text = options.Text or "Color"
	}))
	label:AddColorPicker(options)

	return label.Addons[#label.Addons]
end

function Groupbox.AddDivider(self: any)
	self._order += 1

	create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.BorderLight,
		LayoutOrder = self._order,
		Parent = self.Body,
	})
end

return Groupbox
end

__modules["Packages/Sense/Icons"] = function()
-- Icons
-- Built-in tab icons, drawn from shapes at the exact size they are shown so they stay sharp at any tab height.
-- Container: ReplicatedStorage.Sense

local Texture = require("Packages/Sense/Texture")
local Util = require("Packages/Sense/Util")

local UNITS = 28
local LEVELS = 8
local SETTLE_TIME = 0.15

local Icons = {}

local gear = {
	{"circle", 14, 14, 9.2},
}

for index = 0, 7 do
	table.insert(gear, {"spoke", 14, 14, index * math.pi / 4, 6, 12.6, 4.4})
end

table.insert(gear, {"cut", {"circle", 14, 14, 4}})

Icons.Shapes = {
	crosshair = {
		{"ring", 14, 14, 6.5, 2},
		{"rect", 13, 1, 2, 6.5},
		{"rect", 13, 20.5, 2, 6.5},
		{"rect", 1, 13, 6.5, 2},
		{"rect", 20.5, 13, 6.5, 2},
		{"circle", 14, 14, 1.5},
	},

	eye = {
		{"lens", 14, 14, 14.06, 5.36, 1.8},
		{"ring", 14, 14, 3.6, 1.6},
		{"circle", 14, 14, 1.4},
	},

	globe = {
		{"ring", 14, 14, 10.1, 2},
		{"ellipse", 14, 14, 4.2, 10.1, 1.6},
		{"rect", 3, 13, 22, 2},
		{"rect", 3, 7.8, 22, 1.6},
		{"rect", 3, 18.6, 22, 1.6},
		{"clip", {"circle", 14, 14, 11.1}},
	},

	gear = gear,

	user = {
		{"circle", 14, 9, 5.4},
		{"circle", 14, 27.25, 11},
		{"cut", {"rect", 0, 27.25, 28, 2}},
	},

	sliders = {
		{"rect", 3, 6, 22, 2},
		{"rect", 3, 13, 22, 2},
		{"rect", 3, 20, 22, 2},
		{"cut", {"circle", 9, 7, 3.4}},
		{"cut", {"circle", 19, 14, 3.4}},
		{"cut", {"circle", 12, 21, 3.4}},
		{"ring", 9, 7, 2.6, 1.6},
		{"ring", 19, 14, 2.6, 1.6},
		{"ring", 12, 21, 2.6, 1.6},
	},

	bolt = {
		{"poly", {16, 2, 16, 11.2, 22, 11.2, 10.8, 25.8, 12.3, 15.5, 6, 15.5}},
	},

	list = {
		{"circle", 5.5, 7, 1.8},
		{"circle", 5.5, 14, 1.8},
		{"circle", 5.5, 21, 1.8},
		{"rect", 10, 5.75, 15, 2.5},
		{"rect", 10, 12.75, 15, 2.5},
		{"rect", 10, 19.75, 15, 2.5},
	},

	shield = {
		{"path", {14, 3.7, 9.9, 4.9, 5.5, 6.6, 5.5, 13, 6, 15.2, 7, 17.7, 8.4, 20, 10.2, 22, 12, 23.4, 14, 24.4, 16, 23.4, 17.8, 22, 19.6, 20, 21, 17.7, 22, 15.2, 22.5, 13, 22.5, 6.6, 18.1, 4.9}, 3},
		{"rect", 13, 4, 2, 20},
	},

	house = {
		{"poly", {14, 2.6, 26.2, 13.6, 24.6, 15.4, 14, 5.9, 3.4, 15.4, 1.8, 13.6}},
		{"poly", {14, 7.6, 22, 14.8, 22, 24, 6, 24, 6, 14.8}},
		{"rect", 20, 4, 2.667, 6.5},
		{"cut", {"rect", 12, 17.333, 4, 8}},
	},

	clock = {
		{"ring", 14, 15.5, 9.4, 2},
		{"rect", 11, 2, 6, 2},
		{"rect", 13, 2, 2, 4.5},
		{"line", 21, 7.2, 22.8, 5.4, 2},
		{"rect", 13, 9.5, 2, 7},
		{"line", 14, 15.5, 17.6, 18.2, 2},
	},

	film = {
		{"rect", 2, 5, 24, 18},
		{"cut", {"rect", 8, 7, 12, 14}},
		{"cut", {"rect", 4, 7, 2, 2}},
		{"cut", {"rect", 4, 11, 2, 2}},
		{"cut", {"rect", 4, 15, 2, 2}},
		{"cut", {"rect", 4, 19, 2, 2}},
		{"cut", {"rect", 22, 7, 2, 2}},
		{"cut", {"rect", 22, 11, 2, 2}},
		{"cut", {"rect", 22, 15, 2, 2}},
		{"cut", {"rect", 22, 19, 2, 2}},
		{"poly", {11.5, 9.8, 18, 14, 11.5, 18.2}},
	},

	dumbbell = {
		{"rect", 2, 9.333, 2.667, 9.333},
		{"rect", 5.333, 6.667, 4, 14.667},
		{"rect", 9.333, 12.667, 9.333, 2.667},
		{"rect", 18.667, 6.667, 4, 14.667},
		{"rect", 23.333, 9.333, 2.667, 9.333},
	},

	search = {
		{"ring", 11.5, 11.5, 7.6, 2.3},
		{"line", 18, 18, 24.2, 24.2, 3},
	},
}

local function length(x: number, y: number): number
	return math.sqrt(x * x + y * y)
end

local function segment(x: number, y: number, ax: number, ay: number, bx: number, by: number): number
	local dx, dy = bx - ax, by - ay
	local t = math.clamp(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1)

	return length(x - ax - dx * t, y - ay - dy * t)
end

local function box(x: number, y: number, halfWidth: number, halfHeight: number): number
	local qx = math.abs(x) - halfWidth
	local qy = math.abs(y) - halfHeight

	return length(math.max(qx, 0), math.max(qy, 0)) + math.min(math.max(qx, qy), 0)
end

local function outline(points: {number}, x: number, y: number): (number, boolean)
	local count = #points
	local nearest = math.huge
	local inside = false
	local bx, by = points[count - 1], points[count]

	for index = 1, count, 2 do
		local ax, ay = points[index], points[index + 1]
		nearest = math.min(nearest, segment(x, y, ax, ay, bx, by))

		if (ay > y) ~= (by > y) and x < (bx - ax) * (y - ay) / (by - ay) + ax then
			inside = not inside
		end

		bx, by = ax, ay
	end

	return nearest, inside
end

local Distance = {
	circle = function(s: {any}, x: number, y: number): number
		return length(x - s[2], y - s[3]) - s[4]
	end,

	ring = function(s: {any}, x: number, y: number): number
		return math.abs(length(x - s[2], y - s[3]) - s[4]) - s[5] / 2
	end,

	line = function(s: {any}, x: number, y: number): number
		return segment(x, y, s[2], s[3], s[4], s[5]) - s[6] / 2
	end,

	rect = function(s: {any}, x: number, y: number): number
		return box(x - s[2] - s[4] / 2, y - s[3] - s[5] / 2, s[4] / 2, s[5] / 2)
	end,

	poly = function(s: {any}, x: number, y: number): number
		local nearest, inside = outline(s[2], x, y)
		return if inside then -nearest else nearest
	end,

	path = function(s: {any}, x: number, y: number): number
		local nearest = outline(s[2], x, y)
		return nearest - s[3] / 2
	end,

	lens = function(s: {any}, x: number, y: number): number
		local edge = math.max(length(x - s[2], y - s[3] - s[5]), length(x - s[2], y - s[3] + s[5])) - s[4]
		return math.abs(edge + s[6] / 2) - s[6] / 2
	end,

	ellipse = function(s: {any}, x: number, y: number): number
		local a, b = s[4], s[5]
		local dx, dy = x - s[2], y - s[3]
		local g = length(dx / a, dy / b)

		if g < 1e-6 then
			return math.min(a, b) - s[6] / 2
		end

		return math.abs((g - 1) / length(dx / (a * a) / g, dy / (b * b) / g)) - s[6] / 2
	end,

	spoke = function(s: {any}, x: number, y: number): number
		local cos, sin = math.cos(s[4]), math.sin(s[4])
		local dx, dy = x - s[2], y - s[3]
		return box(dx * cos + dy * sin - (s[5] + s[6]) / 2, dy * cos - dx * sin, (s[6] - s[5]) / 2, s[7] / 2)
	end,
}

local function field(shapes: {any}, x: number, y: number): number
	local result = math.huge

	for _, shape in shapes do
		local kind = shape[1]

		if kind == "cut" then
			result = math.max(result, -Distance[shape[2][1]](shape[2], x, y))
		elseif kind == "clip" then
			result = math.max(result, Distance[shape[2][1]](shape[2], x, y))
		else
			result = math.min(result, Distance[kind](shape, x, y))
		end
	end

	return result
end

local function draw(shapes: {any}, size: number, offsetX: number, offsetY: number): {{number}}
	local scale = UNITS / size
	local grid = {}

	for py = 0, size - 1 do
		local row = table.create(size, 0)

		for px = 0, size - 1 do
			local distance = field(shapes, (px + 0.5 + offsetX) * scale, (py + 0.5 + offsetY) * scale) / scale
			row[px + 1] = math.clamp(0.5 - distance, 0, 1)
		end

		grid[py + 1] = row
	end

	return grid
end

local function blur(grid: {{number}}): number
	local total = 0

	for _, row in grid do
		for _, alpha in row do
			total += alpha * (1 - alpha)
		end
	end

	return total
end

local function snap(edges: {number}, size: number): number
	local best, bestCost = 0, math.huge

	for _, offset in {0, 0.5} do
		local cost = 0

		for _, edge in edges do
			local at = edge * size / UNITS - offset
			cost += math.abs(at - math.round(at))
		end

		if cost < bestCost - 1e-6 then
			best, bestCost = offset, cost
		end
	end

	return best
end

local rasters = {}

function Icons.has(name: string): boolean
	return Icons.Shapes[name] ~= nil
end

function Icons.raster(name: string, size: number): {{number}}
	local key = `{name}-{size}`
	if rasters[key] then
		return rasters[key]
	end

	local shapes = Icons.Shapes[name]
	local grid = draw(shapes, size, 0, 0)
	local xs, ys = {}, {}

	for _, shape in shapes do
		if shape[1] == "rect" then
			table.insert(xs, shape[2])
			table.insert(xs, shape[2] + shape[4])
			table.insert(ys, shape[3])
			table.insert(ys, shape[3] + shape[5])
		end
	end

	local offsetX, offsetY = snap(xs, size), snap(ys, size)
	if offsetX ~= 0 or offsetY ~= 0 then
		local shifted = draw(shapes, size, offsetX, offsetY)
		if blur(shifted) < blur(grid) then
			grid = shifted
		end
	end

	rasters[key] = grid

	return grid
end

function Icons.render(name: string, color: Color3, size: number?): Frame
	local pixels = size or UNITS
	local grid = Icons.raster(name, pixels)
	local holder: Frame = Util.create("Frame", {
		Name = name,
		Size = UDim2.fromOffset(pixels, pixels),
		BackgroundTransparency = 1,
	})

	for y, row in grid do
		local x = 1

		while x <= pixels do
			local level = math.round(row[x] * LEVELS)
			local runEnd = x

			while runEnd < pixels and math.round(row[runEnd + 1] * LEVELS) == level do
				runEnd += 1
			end

			if level > 0 then
				Util.create("Frame", {
					Position = UDim2.fromOffset(x - 1, y - 1),
					Size = UDim2.fromOffset(runEnd - x + 1, 1),
					BackgroundColor3 = color,
					BackgroundTransparency = 1 - level / LEVELS,
					Parent = holder,
				})
			end

			x = runEnd + 1
		end
	end

	return holder
end

function Icons.setColor(holder: Frame, color: Color3)
	for _, pixel in holder:GetChildren() do
		if pixel:IsA("Frame") then
			pixel.BackgroundColor3 = color
		end
	end
end

local function png(name: string, size: number): string
	local rows = {}

	for _, line in Icons.raster(name, size) do
		local row = table.create(size)

		for x, alpha in line do
			row[x] = string.char(255, 255, 255, math.round(alpha * 255))
		end

		table.insert(rows, table.concat(row))
	end

	return Texture.encode(size, size, rows)
end

function Icons.image(library: any, name: string, size: number): string?
	local cache = library._icons
	local key = `{name}-{size}`

	if cache[key] == nil then
		local ok, asset = pcall(Texture.asset, library, `icon-{key}.png`, function()
			return png(name, size)
		end)

		cache[key] = if ok and asset then asset else false
	end

	return cache[key] or nil
end

function Icons.create(library: any, name: string, color: Color3): {[string]: any}
	local holder = Util.create("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(UNITS, UNITS),
		BackgroundTransparency = 1,
	})

	local current = color
	local view: GuiObject? = nil
	local shown = 0
	local version = 0

	local function build(size: number)
		shown = size

		if view then
			view:Destroy()
		end

		local asset = Icons.image(library, name, size)
		if asset then
			view = Util.create("ImageLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Image = asset,
				ImageColor3 = current,
				Parent = holder,
			})
		else
			local frames = Icons.render(name, current, size)
			frames.Parent = holder
			view = frames
		end
	end

	return {
		Object = holder,

		SetColor = function(value: Color3)
			current = value

			if view and view:IsA("ImageLabel") then
				view.ImageColor3 = value
			elseif view then
				Icons.setColor(view :: Frame, value)
			end
		end,

		SetSize = function(pixels: number)
			local size = math.max(math.round(pixels), 1)
			holder.Size = UDim2.fromOffset(size, size)
			version += 1

			if size == shown then
				return
			end

			if shown == 0 then
				build(size)
				return
			end

			local mine = version
			task.delay(SETTLE_TIME, function()
				if mine == version and holder.Parent then
					build(size)
				end
			end)
		end,
	}
end

return Icons
end

__modules["Packages/Sense/KeybindList"] = function()
-- KeybindList
-- Draggable popout listing the bound keys: indicator, name, key and mode.
-- Container: ReplicatedStorage.Sense

local RunService = game:GetService("RunService")

local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local UPDATE_INTERVAL = 0.1
local WIDTH = 210
local ROW_HEIGHT = 16
local HEADER_HEIGHT = 22
local BORDER = 5

local MODE_NAMES: {[string]: string} = {
	Always = "always",
	Hold = "hold",
	Toggle = "toggle",
	OffHold = "off hold",
}

local create = Util.create

local lastPosition: UDim2? = nil

local KeybindList = {}
KeybindList.__index = KeybindList

local function isActive(bind: any): boolean
	-- A bind on a toggle is as active as the toggle, however it was switched.
	if bind.Parent.Type == "Toggle" then
		return bind.Parent.Value == true
	end

	return bind.Active == true
end

local function makeRow(body: Frame, order: number)
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = body,
	})
	local dot = create("Frame", {
		Position = UDim2.new(0, 8, 0.5, -3),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Theme.ControlOff,
		Parent = frame,
	})
	local name = Util.label({
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -110, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = frame,
	})
	local detail = Util.label({
		Position = UDim2.new(1, -96, 0, 0),
		Size = UDim2.new(0, 88, 1, 0),
		TextSize = 11,
		TextColor3 = Theme.TextDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = frame,
	})

	return { Frame = frame, Dot = dot, Name = name, Detail = detail }
end

function KeybindList.new(library: any, options: Types.KeybindListOptions): any
	local self: any = setmetatable({}, KeybindList)
	self.Library = library
	self.ActiveOnly = options.ActiveOnly == true

	local root = create("Frame", {
		Name = "KeybindList",
		Position = lastPosition or UDim2.new(0, 12, 0.4, 0),
		Size = UDim2.fromOffset(WIDTH, HEADER_HEIGHT + BORDER * 2),
		BackgroundColor3 = Theme.Outline,
		Active = true,
		Parent = library:GetGui(),
	})
	self.Root = root

	local light1 = Util.inset(root, 1, Theme.WindowBorderLight)
	local mid = Util.inset(light1, 1, Theme.WindowBorderMid)
	local light2 = Util.inset(mid, 2, Theme.WindowBorderLight)
	local body = Util.inset(light2, 1, Theme.Background)

	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = body,
	}, {
		create("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Theme.StripLeft),
				ColorSequenceKeypoint.new(0.5, Theme.StripMiddle),
				ColorSequenceKeypoint.new(1, Theme.StripRight),
			}),
		}),
	})
	Util.label({
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.new(1, 0, 0, HEADER_HEIGHT - 2),
		Text = "keybinds",
		FontFace = Theme.FontBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = body,
	})

	local list = create("Frame", {
		Position = UDim2.fromOffset(0, HEADER_HEIGHT - 1),
		Size = UDim2.new(1, 0, 1, -(HEADER_HEIGHT - 1)),
		BackgroundTransparency = 1,
		Parent = body,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	self._drag = library:Connect(root.InputBegan, function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local gui = library:GetGui()
		local startMouse = Util.mouse()
		local startPosition = root.AbsolutePosition - gui.AbsolutePosition

		Util.drag(library, function(mouse: Vector2)
			local delta = mouse - startMouse
			local bounds, size = gui.AbsoluteSize, root.AbsoluteSize
			local x = math.clamp(math.round(startPosition.X + delta.X), 0, math.max(0, bounds.X - size.X))
			local y = math.clamp(math.round(startPosition.Y + delta.Y), 0, math.max(0, bounds.Y - size.Y))
			root.Position = UDim2.fromOffset(x, y)
			lastPosition = root.Position
		end)
	end)

	local rows = {}

	local function refresh()
		local count = 0
		for _, bind in library._keybinds do
			local active = isActive(bind)
			local bound = bind.Value ~= Enum.KeyCode.Unknown or bind.Mode == "Always"
			if not bound or (self.ActiveOnly and not active) then
				continue
			end

			count += 1
			local row = rows[count]
			if not row then
				row = makeRow(list, count)
				rows[count] = row
			end

			local mode = MODE_NAMES[bind.Mode] or string.lower(bind.Mode)
			local key = if bind.Value == Enum.KeyCode.Unknown then "" else `[{bind.KeyText()}] `
			row.Frame.Visible = true
			row.Name.Text = bind.Name
			row.Name.TextColor3 = if active then Theme.Text else Theme.TextDim
			row.Detail.Text = key .. mode
			row.Dot.BackgroundColor3 = if active then Theme.Accent else Theme.ControlOff
		end

		for index = count + 1, #rows do
			rows[index].Frame.Visible = false
		end

		local rowsHeight = if count > 0 then count * ROW_HEIGHT + 4 else 0
		root.Size = UDim2.fromOffset(WIDTH, HEADER_HEIGHT + BORDER * 2 + rowsHeight)
	end
	refresh()

	local elapsed = 0
	self._connection = library:Connect(RunService.RenderStepped, function(deltaTime: number)
		elapsed += deltaTime
		if elapsed >= UPDATE_INTERVAL then
			elapsed = 0
			refresh()
		end
	end)

	return self
end

-- Where the user dragged it, or nil while it sits in its default spot.
function KeybindList.getPosition(): Types.WatermarkPosition?
	if not lastPosition then
		return nil
	end

	return {
		X = lastPosition.X.Offset,
		Y = lastPosition.Y.Offset
	}
end

function KeybindList.setPosition(library: any, position: Types.WatermarkPosition): UDim2
	local bounds = library:GetGui().AbsoluteSize
	local x = tonumber(position.X) or 12
	local y = tonumber(position.Y) or 12

	if bounds.X > 0 and bounds.Y > 0 then
		x = math.clamp(x, 0, math.max(0, bounds.X - WIDTH))
		y = math.clamp(y, 0, math.max(0, bounds.Y - HEADER_HEIGHT))
	end

	local spot = UDim2.fromOffset(math.round(x), math.round(y))
	lastPosition = spot

	return spot
end

function KeybindList.Destroy(self: any)
	self.Library:Disconnect(self._connection)
	self.Library:Disconnect(self._drag)
	self.Root:Destroy()
end

return KeybindList
end

__modules["Packages/Sense/Notify"] = function()
-- Notify
-- Stack of short messages in the top-left corner, below Roblox's top bar, styled like the window border.
-- Container: ReplicatedStorage.Sense

local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local DEFAULT_TIME = 3
local FADE_TIME = 0.2
local HOLD_TIME = 0.15
local FADE_OUT_TIME = 0.35
local WIDTH = 240
local MAX_SHOWN = 6
local INNER_WIDTH = WIDTH - 4
local MARGIN = 12

local create = Util.create

local order = 0

local function topInset(): number
	local ok, inset = pcall(function()
		return GuiService.TopbarInset
	end)

	if ok and inset then
		return inset.Max.Y
	end

	return GuiService:GetGuiInset().Y
end

local function place(holder: Frame)
	local top = topInset() + MARGIN
	holder.Position = UDim2.fromOffset(MARGIN, top)
	holder.Size = UDim2.new(0, WIDTH, 1, -(top + MARGIN))
end

local function getHolder(library: any): Frame
	local gui = library:GetGui()
	local existing = gui:FindFirstChild("Notifications")
	if existing then
		return existing :: Frame
	end

	local holder = create("Frame", {
		Name = "Notifications",
		BackgroundTransparency = 1,
		ZIndex = 50,
		Parent = gui,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6)
		}),
	})
	place(holder)
	local ok, changed = pcall(GuiService.GetPropertyChangedSignal, GuiService, "TopbarInset")
	if ok then
		library:Connect(changed, function()
			place(holder)
		end)
	end

	return holder
end

return function(library: any, options: Types.NotifyOptions)
	order += 1
	local holder = getHolder(library)
	local duration = options.Time or DEFAULT_TIME

	local items = {}
	for _, child in holder:GetChildren() do
		if child:IsA("Frame") then
			table.insert(items, child)
		end
	end

	if #items >= MAX_SHOWN then
		table.sort(items, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		
		items[1]:Destroy()
	end

	local item = create("Frame", {
		Size = UDim2.fromOffset(WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = holder,
	})
	local root = create("CanvasGroup", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Outline,
		GroupTransparency = 1,
		Parent = item,
	})
	Util.padding(root, 1, 1, 1, 1)
	local border = create("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.WindowBorderLight,
		Parent = root,
	})
	Util.padding(border, 1, 1, 1, 1)
	local body = create("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Background,
		Parent = border,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3)
		}),
	})
	Util.padding(body, 7, 8, 7, 10)

	create("Frame", {
		Size = UDim2.new(0, 2, 1, 0),
		BackgroundColor3 = Theme.Accent,
		ZIndex = 2,
		Parent = border,
	})

	if options.Title and options.Title ~= "" then
		Util.label({
			Size = UDim2.new(1, 0, 0, 12),
			Text = options.Title,
			FontFace = Theme.FontBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 1,
			Parent = body,
		})
	end
	if options.Text and options.Text ~= "" then
		Util.label({
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = options.Text,
			TextColor3 = Theme.TextDim,
			TextWrapped = true,
			LayoutOrder = 2,
			Parent = body,
		})
	end

	local timer = create("Frame", {
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 0, 2),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = item,
	})
	local strip = create("Frame", {
		Size = UDim2.fromOffset(INNER_WIDTH, 2),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		Parent = timer,
	}, {
		create("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Theme.StripLeft),
				ColorSequenceKeypoint.new(0.5, Theme.StripMiddle),
				ColorSequenceKeypoint.new(1, Theme.StripRight),
			}),
		}),
	})
	local shade = create("Frame", {
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.fromOffset(INNER_WIDTH, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		Parent = timer,
	})

	Util.tween(root, FADE_TIME, {
		GroupTransparency = 0
	})

	Util.tween(strip, FADE_TIME, {
		BackgroundTransparency = 0
	})

	Util.tween(shade, FADE_TIME, {
		BackgroundTransparency = 0.5
	})

	TweenService:Create(timer, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = UDim2.new(0, 0, 0, 2)
	}):Play()

	task.delay(duration + HOLD_TIME, function()
		if not item.Parent then
			return
		end

		TweenService:Create(root, TweenInfo.new(FADE_OUT_TIME, Enum.EasingStyle.Linear), {
			GroupTransparency = 1
		}):Play()
		task.wait(FADE_OUT_TIME)

		item:Destroy()
	end)
end
end

__modules["Packages/Sense/Scroll"] = function()
-- Scroll
-- Gamesense-style scrollbar for a ScrollingFrame: a flat track, a draggable thumb and clickable arrows.
-- Container: ReplicatedStorage.Sense

local Theme = require("Packages/Sense/Theme")
local Util = require("Packages/Sense/Util")

local WIDTH = 6
local STEP = 60
local MIN_THUMB = 12
local TWEEN_TIME = 0.12

local create = Util.create

local Scroll = {
	Width = WIDTH
}

local function limit(frame: ScrollingFrame): number
	return math.max(0, frame.AbsoluteCanvasSize.Y - frame.AbsoluteWindowSize.Y)
end

function Scroll.to(frame: ScrollingFrame, y: number)
	frame.CanvasPosition = Vector2.new(0, math.clamp(math.round(y), 0, limit(frame)))
end

function Scroll.by(frame: ScrollingFrame, delta: number)
	local target = math.clamp(math.round(frame.CanvasPosition.Y + delta), 0, limit(frame))

	Util.tween(frame, TWEEN_TIME, {
		CanvasPosition = Vector2.new(0, target)
	})
end

function Scroll.reveal(frame: ScrollingFrame, target: GuiObject)
	local top = target.AbsolutePosition.Y - frame.AbsolutePosition.Y + frame.CanvasPosition.Y
	local room = frame.AbsoluteWindowSize.Y - target.AbsoluteSize.Y

	Scroll.to(frame, top - math.max(0, room) / 2)
end

local function arrowButton(holder: GuiObject, up: boolean): TextButton
	local button = create("TextButton", {
		Name = if up then "ScrollUp" else "ScrollDown",
		AnchorPoint = Vector2.new(1, if up then 0 else 1),
		Position = UDim2.new(1, -(WIDTH + 1), if up then 0 else 1, if up then 2 else -2),
		Size = UDim2.fromOffset(13, 9),
		BackgroundTransparency = 1,
		Text = "",
		Visible = false,
		ZIndex = 3,
		Parent = holder,
	})

	local arrow = Util.arrow(button, Theme.Text, up)
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Position = UDim2.fromScale(0.5, 0.5)

	return button
end

function Scroll.attach(library: any, frame: ScrollingFrame, holder: GuiObject, arrows: boolean?): () -> ()
	frame.ScrollBarThickness = 0

	local track = create("TextButton", {
		Name = "ScrollTrack",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, WIDTH, 1, 0),
		BackgroundColor3 = Theme.ScrollTrack,
		Text = "",
		Visible = false,
		ZIndex = 3,
		Parent = holder,
	})

	local thumb = create("TextButton", {
		Name = "Thumb",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.fromOffset(WIDTH - 2, MIN_THUMB),
		BackgroundColor3 = Theme.ScrollThumb,
		Text = "",
		ZIndex = 3,
		Parent = track,
	})

	local up = if arrows then arrowButton(holder, true) else nil
	local down = if arrows then arrowButton(holder, false) else nil

	local function update()
		local view = frame.AbsoluteWindowSize.Y
		local canvas = frame.AbsoluteCanvasSize.Y
		local max = canvas - view
		local position = frame.CanvasPosition.Y
		local room = holder.AbsoluteSize.Y - 2
		local scrollable = max >= 1 and room >= MIN_THUMB

		track.Visible = scrollable

		if up and down then
			up.Visible = scrollable and position >= 1
			down.Visible = scrollable and position <= max - 1
		end

		if not scrollable then
			return
		end

		local size = math.clamp(math.round(room * view / canvas), MIN_THUMB, room)
		local offset = math.round((room - size) * math.clamp(position / max, 0, 1))

		thumb.Size = UDim2.fromOffset(WIDTH - 2, size)
		thumb.Position = UDim2.fromOffset(1, 1 + offset)
	end

	library:Connect(frame:GetPropertyChangedSignal("CanvasPosition"), update)
	library:Connect(frame:GetPropertyChangedSignal("AbsoluteCanvasSize"), update)
	library:Connect(frame:GetPropertyChangedSignal("AbsoluteWindowSize"), update)
	library:Connect(holder:GetPropertyChangedSignal("AbsoluteSize"), update)

	library:Connect(thumb.MouseButton1Down, function()
		local startMouse = Util.mouse().Y
		local startCanvas = frame.CanvasPosition.Y

		Util.drag(library, function(mouse: Vector2)
			local room = holder.AbsoluteSize.Y - 2 - thumb.AbsoluteSize.Y
			if room <= 0 then
				return
			end

			Scroll.to(frame, startCanvas + (mouse.Y - startMouse) * limit(frame) / room)
		end)
	end)

	library:Connect(track.MouseButton1Down, function()
		local page = frame.AbsoluteWindowSize.Y * 0.8
		local above = Util.mouse().Y < thumb.AbsolutePosition.Y

		Scroll.by(frame, if above then -page else page)
	end)

	if up and down then
		library:Connect(up.Activated, function()
			Scroll.by(frame, -STEP)
		end)

		library:Connect(down.Activated, function()
			Scroll.by(frame, STEP)
		end)
	end

	update()
	return update
end

return Scroll
end

__modules["Packages/Sense/Search"] = function()
-- Search
-- The magnifier at the bottom of the tab column: finds any setting, opens its tab and highlights it.
-- Container: ReplicatedStorage.Sense

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Icons = require("Packages/Sense/Icons")
local Scroll = require("Packages/Sense/Scroll")
local Theme = require("Packages/Sense/Theme")
local Util = require("Packages/Sense/Util")

local BUTTON_HEIGHT = 34
local BUTTON_ICON = 18
local FIELD_ICON = 12
local FIELD_HEIGHT = 22
local RESULT_HEIGHT = 20
local MAX_RESULTS = 10
local MARGIN = 8
local INSET = 20
local HOVER_COLOR = Color3.fromRGB(150, 150, 150)
local PULSE_TIME = 0.3
local HOLD_TIME = 1.2
local FADE_TIME = 0.8

local ESCAPES = {
	["<"] = "&lt;",
	[">"] = "&gt;",
	["&"] = "&amp;",
	['"'] = "&quot;",
	["'"] = "&apos;",
}

local create = Util.create

local Search = {
	Height = BUTTON_HEIGHT
}

local function escape(text: string): string
	return (string.gsub(text, "[<>&\"']", ESCAPES))
end

local function words(query: string): {string}
	local list = {}

	for word in string.gmatch(string.lower(query), "%S+") do
		table.insert(list, word)
	end

	return list
end

local function shown(entry: any): boolean
	local element = entry.Element
	if element and element.Type == "Label" then
		return element.Addons ~= nil and #element.Addons > 0
	end

	return true
end

local function where(entry: any): string
	if entry.Groupbox and entry.Row ~= entry.Groupbox.Holder then
		return entry.Tab.Name .. " / " .. entry.Groupbox.Name
	end

	return entry.Tab.Name
end

local function find(library: any, query: {string}): {any}
	local results = {}
	if #query == 0 then
		return results
	end

	for order, entry in library._search do
		if not shown(entry) then
			continue
		end

		local text = string.lower(entry.Text)
		local context = string.lower(where(entry))
		local score = 0
		local matched = true

		for _, word in query do
			local at = string.find(text, word, 1, true)

			if at == 1 then
				score += 3
			elseif at and string.sub(text, at - 1, at - 1) == " " then
				score += 2
			elseif at then
				score += 1
			elseif not string.find(context, word, 1, true) then
				matched = false
				break
			end
		end

		if matched then
			table.insert(results, {
				Entry = entry,
				Score = score,
				Order = order,
			})
		end
	end

	table.sort(results, function(a, b)
		if a.Score ~= b.Score then
			return a.Score > b.Score
		end

		return a.Order < b.Order
	end)

	return results
end

local function mark(text: string, query: {string}): string
	local lower = string.lower(text)

	for _, word in query do
		local first, last = string.find(lower, word, 1, true)

		if first then
			return escape(string.sub(text, 1, first - 1))
				.. `<font color="#{Theme.Accent:ToHex()}">`
				.. escape(string.sub(text, first, last))
				.. "</font>"
				.. escape(string.sub(text, last + 1))
		end
	end

	return escape(text)
end

function Search.flash(target: GuiObject, outline: boolean)
	local glow = create("Frame", {
		Name = "SearchHighlight",
		Position = if outline then UDim2.fromOffset(0, 0) else UDim2.fromOffset(-4, -3),
		Size = if outline then UDim2.fromScale(1, 1) else UDim2.new(1, 8, 1, 6),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = if outline then 1 else 0.55,
		ZIndex = if outline then 3 else 0,
		Parent = target,
	})

	local stroke = create("UIStroke", {
		Color = Theme.Accent,
		Transparency = 0,
		Parent = glow,
	})

	if not outline then
		Util.tween(glow, PULSE_TIME, {
			BackgroundTransparency = 0.82
		})
	end

	task.delay(HOLD_TIME, function()
		if not glow.Parent then
			return
		end

		Util.tween(glow, FADE_TIME, {
			BackgroundTransparency = 1
		})

		Util.tween(stroke, FADE_TIME, {
			Transparency = 1
		})

		task.delay(FADE_TIME, function()
			glow:Destroy()
		end)
	end)
end

function Search.reveal(window: any, entry: any)
	window:SelectTab(entry.Tab)

	local row = entry.Row
	if not row then
		return
	end

	task.spawn(function()
		for _ = 1, 3 do
			RunService.RenderStepped:Wait()
		end

		if window.Library.Unloaded or not row.Parent then
			return
		end

		local groupbox = entry.Groupbox
		local holder = groupbox.Holder

		if row ~= holder then
			Scroll.reveal(groupbox.Body, row)
		end

		local column = holder.Parent
		if column and column:IsA("ScrollingFrame") then
			Scroll.reveal(column, holder)
		end

		Search.flash(row, row == holder)
	end)
end

function Search.attach(window: any, column: Frame, inner: Frame, left: number, top: number, bottom: number)
	local library = window.Library

	local button = create("TextButton", {
		Name = "Search",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -bottom),
		Size = UDim2.new(1, -1, 0, BUTTON_HEIGHT),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 2,
		Parent = column,
	})

	local icon = Icons.create(library, "search", Theme.TextDark)
	icon.SetSize(BUTTON_ICON)
	icon.Object.Parent = button

	local panel = create("Frame", {
		Name = "SearchPanel",
		Position = UDim2.fromOffset(left + INSET, top + MARGIN),
		Size = UDim2.new(1, -(left + INSET * 2), 0, 0),
		BackgroundColor3 = Theme.Outline,
		Visible = false,
		ZIndex = 20,
		Parent = inner,
	})
	local border = Util.inset(panel, 1, Theme.BorderLight)
	local body = Util.inset(border, 1, Theme.Groupbox)

	local field = create("Frame", {
		Position = UDim2.fromOffset(MARGIN, MARGIN),
		Size = UDim2.new(1, -MARGIN * 2, 0, FIELD_HEIGHT),
		BackgroundColor3 = Theme.Outline,
		Parent = body,
	})
	local face = Util.inset(field, 1, Theme.ControlTop)
	Util.gradient(face, Theme.ControlTop, Theme.ControlBottom)

	local glass = Icons.create(library, "search", Theme.TextDark)
	glass.SetSize(FIELD_ICON)
	glass.Object.AnchorPoint = Vector2.new(0.5, 0.5)
	glass.Object.Position = UDim2.new(0, 12, 0.5, 0)
	glass.Object.Parent = face

	local input = create("TextBox", {
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.new(1, -32, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		FontFace = Theme.Font,
		TextSize = Theme.TextSize,
		TextColor3 = Theme.Text,
		PlaceholderColor3 = Theme.TextDark,
		PlaceholderText = "Search settings",
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Parent = face,
	})

	local listTop = MARGIN + FIELD_HEIGHT + 6

	local list = create("Frame", {
		Position = UDim2.fromOffset(MARGIN, listTop),
		Size = UDim2.new(1, -MARGIN * 2, 0, 0),
		BackgroundTransparency = 1,
		Parent = body,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
	})

	local empty = Util.label({
		Position = UDim2.fromOffset(MARGIN + 6, listTop),
		Size = UDim2.new(1, -(MARGIN + 6) * 2, 0, RESULT_HEIGHT),
		Text = "No matches",
		TextColor3 = Theme.TextDark,
		Visible = false,
		Parent = body,
	})

	local results = {}
	local selected = 1
	local hovered = false
	local rows = {}

	local function paint()
		for index, row in rows do
			row.Button.BackgroundColor3 = if index == selected then Theme.Popup else Theme.Groupbox
		end
	end

	local function pick(index: number)
		local result = results[index]
		if not result then
			return
		end

		library:ClosePopup()
		Search.reveal(window, result.Entry)
	end

	for index = 1, MAX_RESULTS do
		local row = create("TextButton", {
			Name = "Result",
			Size = UDim2.new(1, 0, 0, RESULT_HEIGHT),
			BackgroundColor3 = Theme.Groupbox,
			Text = "",
			LayoutOrder = index,
			Visible = false,
			Parent = list,
		})

		local name = Util.label({
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(0.6, -6, 1, 0),
			RichText = true,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})

		local path = Util.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -6, 0, 0),
			Size = UDim2.new(0.4, -6, 1, 0),
			TextColor3 = Theme.TextDark,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})

		rows[index] = {
			Button = row,
			Name = name,
			Path = path,
		}

		library:Connect(row.MouseEnter, function()
			selected = index
			paint()
		end)

		library:Connect(row.Activated, function()
			pick(index)
		end)
	end

	local function refresh()
		local query = words(input.Text)
		results = find(library, query)
		selected = 1

		local count = math.min(#results, MAX_RESULTS)
		for index, row in rows do
			local result = results[index]
			row.Button.Visible = index <= count

			if result and index <= count then
				row.Name.Text = mark(result.Entry.Text, query)
				row.Path.Text = where(result.Entry)
			end
		end

		empty.Visible = #query > 0 and count == 0

		local height = if count > 0 then count * RESULT_HEIGHT + 6 elseif empty.Visible then RESULT_HEIGHT + 6 else 0
		list.Size = UDim2.new(1, -MARGIN * 2, 0, count * RESULT_HEIGHT)
		panel.Size = UDim2.new(1, -(left + INSET * 2), 0, 4 + MARGIN * 2 + FIELD_HEIGHT + height)

		paint()
	end

	local function recolor()
		icon.SetColor(if panel.Visible then Theme.Text elseif hovered then HOVER_COLOR else Theme.TextDark)
	end

	library:Connect(input:GetPropertyChangedSignal("Text"), refresh)

	library:Connect(input.FocusLost, function(enterPressed: boolean)
		if enterPressed and panel.Visible then
			pick(selected)
		end
	end)

	library:Connect(UserInputService.InputBegan, function(key: InputObject)
		if not input:IsFocused() then
			return
		end

		local count = math.min(#results, MAX_RESULTS)
		if count == 0 then
			return
		end

		if key.KeyCode == Enum.KeyCode.Down then
			selected = selected % count + 1
			paint()
		elseif key.KeyCode == Enum.KeyCode.Up then
			selected = (selected - 2) % count + 1
			paint()
		end
	end)

	library:Connect(button.Activated, function()
		if library:IsPopupOpen(panel) then
			library:ClosePopup()
			return
		end

		library:OpenPopup(panel, button)
		refresh()
		input:CaptureFocus()
	end)

	library:Connect(button.MouseEnter, function()
		hovered = true
		recolor()
	end)

	library:Connect(button.MouseLeave, function()
		hovered = false
		recolor()
	end)

	library:Connect(panel:GetPropertyChangedSignal("Visible"), recolor)
end

return Search
end

__modules["Packages/Sense/Tab"] = function()
-- Tab
-- A button in the tab column plus its page of two scrolling columns.
-- Container: ReplicatedStorage.Sense

local Groupbox = require("Packages/Sense/Groupbox")
local Icons = require("Packages/Sense/Icons")
local Texture = require("Packages/Sense/Texture")
local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local TAB_HEIGHT = 54
local HOVER_COLOR = Color3.fromRGB(150, 150, 150)
local SCROLL_INSET = 10
local COLUMN_TOP = 20 - SCROLL_INSET
local COLUMN_BOTTOM = 16 - SCROLL_INSET
local GAP = 18
local MIN_BOX = 140
local ICON_RATIO = 0.45
local MIN_ICON = 20
local MAX_ICON = 42

local create = Util.create

local Tab = {}
Tab.__index = Tab

local function createColumn(page: Instance, isLeft: boolean): ScrollingFrame
	local column: ScrollingFrame = create("ScrollingFrame", {
		Name = if isLeft then "Left" else "Right",
		Position = UDim2.new(if isLeft then 0 else 0.5, 0, 0, SCROLL_INSET),
		Size = UDim2.new(0.5, 0, 1, -SCROLL_INSET * 2),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.WindowBorderLight,
		Parent = page,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, GAP)
		}),
	})
	Util.padding(column, COLUMN_TOP, if isLeft then 10 else 20, COLUMN_BOTTOM, if isLeft then 20 else 10)
	return column
end

local function layoutColumn(column: ScrollingFrame, boxes: {any})
	local count = #boxes
	if count == 0 then
		return
	end

	local available = column.AbsoluteSize.Y - COLUMN_TOP - COLUMN_BOTTOM - GAP * (count - 1)
	if available <= 0 then
		return
	end

	local natural = {}
	local total = 0
	for index, box in boxes do
		natural[index] = box:GetHeight()
		total += natural[index]
	end

	local cap = math.huge
	if total > available then
		local sorted = table.clone(natural)
		table.sort(sorted)

		local remaining = available
		for index, height in sorted do
			local share = remaining / (count - index + 1)
			if height > share then
				cap = math.max(math.floor(share), MIN_BOX)
				break
			end

			remaining -= height
		end
	end

	local used = 0
	for index, box in boxes do
		local height = math.min(natural[index], cap)
		if index == count then
			height = math.max(height, available - used)
		end

		box:SetHeight(height)
		used += height
	end

	column.CanvasSize = UDim2.fromOffset(0, used + GAP * (count - 1) + COLUMN_TOP + COLUMN_BOTTOM)
end

function Tab.new(window: any, options: Types.TabOptions): any
	local self: any = setmetatable({}, Tab)
	self.Window = window
	self.Library = window.Library
	self.Name = options.Name
	self.Selected = false
	self.Boxes = {
		Left = {},
		Right = {},
	}
	self._queued = false

	local button = create("TextButton", {
		Name = options.Name,
		Size = UDim2.new(1, 0, 0, TAB_HEIGHT),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 1,
		Text = "",
		ClipsDescendants = true,
		LayoutOrder = #window.Tabs + 1,
		Parent = window.TabList,
	})
	self.Button = button

	self.Lines = {
		create("Frame", {
			Size = UDim2.new(1, 0, 0, 1), 
			BackgroundColor3 = Theme.BorderLight, 
			Visible = false, 
			Parent = button
		}),

		create("Frame", {
			Position = UDim2.new(0, 0, 1, -1),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Theme.BorderLight,
			Visible = false,
			Parent = button,
		}),
	}

	local top = window.TabTop + #window.Tabs * TAB_HEIGHT

	self.Texture = Texture.label(window.Library, {
		Position = UDim2.fromOffset(0, -(top % Texture.Size)),
		Size = UDim2.new(1, 0, 1, Texture.Size),
		ZIndex = 0,
		Visible = false,
		Parent = button,
	})

	self.SetSize = function() end

	local icon = options.Icon
	if icon and Icons.has(icon) then
		local view = Icons.create(window.Library, icon, Theme.TextDark)
		view.Object.Parent = button
		self.SetColor = view.SetColor
		self.SetSize = view.SetSize
	elseif icon and string.find(icon, "rbxasset", 1, true) then
		local image = create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(28, 28),
			BackgroundTransparency = 1,
			Image = icon,
			ImageColor3 = Theme.TextDark,
			Parent = button,
		})
		self.SetColor = function(color: Color3)
			image.ImageColor3 = color
		end
		self.SetSize = function(pixels: number)
			image.Size = UDim2.fromOffset(pixels, pixels)
		end
	else
		if icon then
			warn(`[Sense] Unknown tab icon "{icon}", showing the name instead`)
		end

		local label = Util.label({
			Size = UDim2.fromScale(1, 1),
			Text = options.Name,
			FontFace = Theme.FontBold,
			TextColor3 = Theme.TextDark,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = button,
		})

		self.SetColor = function(color: Color3)
			label.TextColor3 = color
		end
	end

	local page = create("Frame", {
		Name = options.Name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})
	window.Library:Extend():Add(page)

	self.Page = page
	self.Left = createColumn(page, true)
	self.Right = createColumn(page, false)

	for _, column in {self.Left, self.Right} do
		window.Library:Connect(column:GetPropertyChangedSignal("AbsoluteSize"), function()
			self:Relayout()
		end)
	end

	table.insert(window.Library._search, {
		Text = options.Name,
		Tab = self,
	})

	window.Library:Connect(button.Activated, function()
		window:SelectTab(self)
	end)

	window.Library:Connect(button.MouseEnter, function()
		if not self.Selected then
			self.SetColor(HOVER_COLOR)
		end
	end)

	window.Library:Connect(button.MouseLeave, function()
		if not self.Selected then
			self.SetColor(Theme.TextDark)
		end
	end)

	return self
end

function Tab.SetSelected(self: any, selected: boolean)
	self.Selected = selected
	self.Button.BackgroundTransparency = if selected then 0 else 1

	for _, line in self.Lines do
		line.Visible = selected
	end

	if self.Texture then
		self.Texture.Visible = selected
	end

	self.SetColor(if selected then Theme.Text else Theme.TextDark)
	self.Page.Parent = if selected then self.Window.Pages else nil

	if selected then
		self:Relayout()
	end
end

function Tab.SetHeight(self: any, height: number, top: number)
	self.Button.Size = UDim2.new(1, 0, 0, height)
	self.SetSize(math.clamp(math.round(height * ICON_RATIO), MIN_ICON, MAX_ICON))

	if self.Texture then
		self.Texture.Position = UDim2.fromOffset(0, -(top % Texture.Size))
	end
end

function Tab.Relayout(self: any)
	if self._queued then
		return
	end
	self._queued = true

	task.defer(function()
		self._queued = false
		if self.Library.Unloaded then
			return
		end

		layoutColumn(self.Left, self.Boxes.Left)
		layoutColumn(self.Right, self.Boxes.Right)
	end)
end

function Tab.AddGroupbox(self: any, options: Types.GroupboxOptions): any
	return Groupbox.new(self, options)
end

return Tab
end

__modules["Packages/Sense/Texture"] = function()
-- Texture
-- The fine striped pattern behind the pages and the selected tab.
-- Container: ReplicatedStorage.Sense

local AssetService = game:GetService("AssetService")

local Theme = require("Packages/Sense/Theme")
local Util = require("Packages/Sense/Util")

local SIZE = 8
local FILE = "texture.png"

local Texture = {
	Size = SIZE
}

local function shades(): {number}
	local list = {}
	local seed = 7

	for i = 1, SIZE * SIZE do
		seed = (seed * 75 + 74) % 65537
		local x = (i - 1) % SIZE
		list[i] = (if x % 2 == 1 then 3 else -3) + seed % 7 - 3
	end

	return list
end

local function channels(shade: number): (number, number, number)
	local base = Theme.Background

	return math.clamp(math.round(base.R * 255) + shade, 0, 255),
		math.clamp(math.round(base.G * 255) + shade, 0, 255),
		math.clamp(math.round(base.B * 255) + shade, 0, 255)
end

local function crc32(data: string): number
	local crc = 0xFFFFFFFF

	for i = 1, #data do
		crc = bit32.bxor(crc, string.byte(data, i))
		for _ = 1, 8 do
			if bit32.band(crc, 1) == 1 then
				crc = bit32.bxor(bit32.rshift(crc, 1), 0xEDB88320)
			else
				crc = bit32.rshift(crc, 1)
			end
		end
	end

	return bit32.bnot(crc)
end

local function adler32(data: string): number
	local a, b = 1, 0

	for i = 1, #data do
		a = (a + string.byte(data, i)) % 65521
		b = (b + a) % 65521
	end

	return b * 65536 + a
end

local function chunk(kind: string, data: string): string
	return string.pack(">I4", #data) .. kind .. data .. string.pack(">I4", crc32(kind .. data))
end

function Texture.encode(width: number, height: number, rows: {string}): string
	local raw = "\0" .. table.concat(rows, "\0")
	local blocks = {}
	local position = 1

	repeat
		local piece = string.sub(raw, position, position + 65534)
		position += #piece

		local final = if position > #raw then "\1" else "\0"
		table.insert(blocks, final .. string.pack("<I2<I2", #piece, bit32.bxor(#piece, 0xFFFF)) .. piece)
	until position > #raw

	local zlib = "\120\1" .. table.concat(blocks) .. string.pack(">I4", adler32(raw))

	return "\137PNG\r\n\26\n"
		.. chunk("IHDR", string.pack(">I4>I4", width, height) .. "\8\6\0\0\0")
		.. chunk("IDAT", zlib)
		.. chunk("IEND", "")
end

function Texture.asset(library: any, file: string, data: () -> string): string?
	if not (writefile and getcustomasset) then
		return nil
	end

	local folder = library.AssetFolder
	if isfolder and makefolder and not isfolder(folder) then
		makefolder(folder)
	end

	local path = folder .. "/" .. file
	writefile(path, data())

	return getcustomasset(path)
end

local function png(): string
	local list = shades()
	local rows = {}

	for y = 0, SIZE - 1 do
		local row = {}

		for x = 1, SIZE do
			local r, g, b = channels(list[y * SIZE + x])
			table.insert(row, string.char(r, g, b, 255))
		end

		table.insert(rows, table.concat(row))
	end

	return Texture.encode(SIZE, SIZE, rows)
end

local function fromEditable(library: any): Content
	local image = AssetService:CreateEditableImage({
		Size = Vector2.new(SIZE, SIZE)
	})
	library._trove:Add(image, "Destroy")

	local pixels = buffer.create(SIZE * SIZE * 4)

	for i, shade in shades() do
		local r, g, b = channels(shade)
		local offset = (i - 1) * 4

		buffer.writeu8(pixels, offset, r)
		buffer.writeu8(pixels, offset + 1, g)
		buffer.writeu8(pixels, offset + 2, b)
		buffer.writeu8(pixels, offset + 3, 255)
	end

	image:WritePixelsBuffer(Vector2.zero, image.Size, pixels)

	return Content.fromObject(image)
end

local function load(library: any): {[string]: any} | false
	local ok, asset = pcall(Texture.asset, library, FILE, png)
	if ok and asset then
		return {
			Image = asset
		}
	end

	local made, content = pcall(fromEditable, library)
	if made then
		return {
			ImageContent = content
		}
	end

	return false
end

function Texture.label(library: any, props: {[string]: any}): ImageLabel?
	if library._texture == nil then
		library._texture = load(library)
	end

	local source = library._texture
	if not source then
		return nil
	end

	local merged = {
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(SIZE, SIZE),
		ResampleMode = Enum.ResamplerMode.Pixelated,
	}

	for key, value in source do
		merged[key] = value
	end

	for key, value in props do
		merged[key] = value
	end

	return Util.create("ImageLabel", merged)
end

return Texture
end

__modules["Packages/Sense/Theme"] = function()
-- Theme
-- Every colour, font and size the library uses. Edit values here to restyle everything.
-- Container: ReplicatedStorage.Sense

local Theme = {
	-- Accent (toggles, slider fill, selected dropdown entries). Change at runtime with Sense:SetAccent().
	Accent = Color3.fromRGB(150, 200, 60),

	-- Surfaces
	Background = Color3.fromRGB(17, 17, 17),
	TabBackground = Color3.fromRGB(12, 12, 12),
	Groupbox = Color3.fromRGB(23, 23, 23),
	Popup = Color3.fromRGB(35, 35, 35),
	PopupHover = Color3.fromRGB(26, 26, 26),

	-- Borders
	Outline = Color3.fromRGB(0, 0, 0),
	BorderDark = Color3.fromRGB(12, 12, 12),
	BorderLight = Color3.fromRGB(48, 48, 48),
	WindowBorderLight = Color3.fromRGB(60, 60, 60),
	WindowBorderMid = Color3.fromRGB(40, 40, 40),

	-- Controls
	ControlOff = Color3.fromRGB(77, 77, 77),
	ControlTop = Color3.fromRGB(31, 31, 31),
	ControlBottom = Color3.fromRGB(36, 36, 36),
	SliderTop = Color3.fromRGB(52, 52, 52),
	SliderBottom = Color3.fromRGB(68, 68, 68),
	ButtonTop = Color3.fromRGB(36, 36, 36),
	ButtonBottom = Color3.fromRGB(26, 26, 26),

	-- Scrollbars
	ScrollTrack = Color3.fromRGB(45, 45, 45),
	ScrollThumb = Color3.fromRGB(65, 65, 65),

	-- Text
	Text = Color3.fromRGB(205, 205, 205),
	TextDim = Color3.fromRGB(144, 144, 144),
	TextDark = Color3.fromRGB(90, 90, 90),

	-- Top strip gradient (left, middle, right)
	StripLeft = Color3.fromRGB(55, 177, 218),
	StripMiddle = Color3.fromRGB(204, 70, 205),
	StripRight = Color3.fromRGB(204, 227, 53),

	-- Typography
	Font = Font.fromEnum(Enum.Font.Arimo),
	FontBold = Font.fromName("Arimo", Enum.FontWeight.Bold),
	TextSize = 12,
}

return Theme
end

__modules["Packages/Sense/Types"] = function()
-- Types
-- Option tables accepted by the public API. Required by the other modules for autocomplete.
-- Container: ReplicatedStorage.Sense

export type WindowOptions = {
	Name: string?,
	Size: Vector2?,
	Position: UDim2?,
	ToggleKey: Enum.KeyCode?,
	Search: boolean?,
}

export type TabOptions = {
	Name: string,
	-- Shown instead of the name. Either a built-in icon name from Icons.luau ("crosshair", "eye",
	-- "globe", "gear", "user", "sliders", "bolt", "list", "shield",
	-- "house", "clock", "film") or an image ("rbxassetid://...").
	Icon: string?,
}

export type GroupboxOptions = {
	Name: string,
	Side: ("Left" | "Right")?,
}

export type ToggleOptions = {
	Text: string,
	-- A dim line under the element that says what it does.
	Description: string?,
	Flag: string?,
	Default: boolean?,
	Callback: ((value: boolean) -> ())?,
}

export type SliderOptions = {
	Text: string,
	-- A dim line under the element that says what it does.
	Description: string?,
	Flag: string?,
	Min: number,
	Max: number,
	Default: number?,
	Step: number?,
	Suffix: string?,
	Callback: ((value: number) -> ())?,
}

export type DropdownOptions = {
	Text: string,
	-- A dim line under the element that says what it does.
	Description: string?,
	Flag: string?,
	Options: { string },
	Default: (string | { string })?,
	Multi: boolean?,
	Callback: ((value: any) -> ())?,
}

export type ButtonOptions = {
	Text: string,
	Callback: (() -> ())?,
}

export type TextboxOptions = {
	Text: string,
	Flag: string?,
	Default: string?,
	Placeholder: string?,
	Callback: ((value: string) -> ())?,
}

export type LabelOptions = {
	Text: string,
	Wrap: boolean?,
}

export type KeybindOptions = {
	Text: string?,
	Flag: string?,
	Default: Enum.KeyCode?,
	-- "Always" = always on, "Hold" = on while held, "Toggle" = press to flip, "OffHold" = on unless held.
	-- The user can change it by right-clicking the keybind.
	Mode: ("Always" | "Hold" | "Toggle" | "OffHold")?,
	-- false hides the right-click mode menu, for keys that only open something.
	Modes: boolean?,
	-- Called with true/false when the bind activates/deactivates.
	Callback: ((active: boolean) -> ())?,
}

export type ColorPickerOptions = {
	Text: string?,
	Flag: string?,
	Default: Color3?,
	Callback: ((value: Color3) -> ())?,
}

export type WatermarkOptions = {
	Title: string?,
}

export type WatermarkStatus = {
	Text: string,
	Active: boolean,
}

-- X counts back from the right edge of the screen, Y down from the top.
export type WatermarkPosition = {
	X: number,
	Y: number,
}

export type KeybindListOptions = {
	-- Hide the binds that are not active right now.
	ActiveOnly: boolean?,
}

export type NotifyOptions = {
	Title: string?,
	Text: string?,
	-- Seconds before it fades out. Defaults to 3.
	Time: number?,
}

return {}
end

__modules["Packages/Sense/Util"] = function()
-- Util
-- Small instance-building helpers shared by every module.
-- Container: ReplicatedStorage.Sense

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = require("Packages/Sense/Theme")

local Util = {}

-- Creates an instance, applies props (Parent last) and parents the children to it.
function Util.create(className: string, props: {[string]: any}?, children: {Instance}?): any
	local instance: any = Instance.new(className)

	if instance:IsA("GuiObject") then
		instance.BorderSizePixel = 0
	end

	if instance:IsA("GuiButton") then
		instance.AutoButtonColor = false
	end

	local parent: Instance? = nil
	if props then
		for key, value in props do
			if key == "Parent" then
				parent = value
			else
				instance[key] = value
			end
		end
	end

	if children then
		for _, child in children do
			child.Parent = instance
		end
	end

	if parent then
		instance.Parent = parent
	end

	return instance
end

-- A frame inset by `pixels` on every side of its parent. Nest these to draw crisp 1px borders.
function Util.inset(parent: Instance, pixels: number, color: Color3): Frame
	return Util.create("Frame", {
		Position = UDim2.fromOffset(pixels, pixels),
		Size = UDim2.new(1, -pixels * 2, 1, -pixels * 2),
		BackgroundColor3 = color,
		Parent = parent,
	})
end

-- A text label with the library defaults; props override them.
function Util.label(props: {[string]: any}): TextLabel
	local merged: {[string]: any} = {
		BackgroundTransparency = 1,
		FontFace = Theme.Font,
		TextSize = Theme.TextSize,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 12),
	}

	for key, value in props do
		merged[key] = value
	end

	return Util.create("TextLabel", merged)
end

-- Vertical two-colour gradient. The frame's BackgroundColor3 is forced to white so the colours show as given.
function Util.gradient(frame: GuiObject, top: Color3, bottom: Color3): UIGradient
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	return Util.create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(top, bottom),
		Parent = frame,
	})
end

-- Darkens the lower half of a frame, keeping its BackgroundColor3 as the base (used for accent fills).
function Util.shade(frame: GuiObject): UIGradient
	return Util.create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(165, 165, 165)),
		Parent = frame,
	})
end

function Util.padding(parent: Instance, top: number, right: number, bottom: number, left: number): UIPadding
	return Util.create("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingRight = UDim.new(0, right),
		PaddingBottom = UDim.new(0, bottom),
		PaddingLeft = UDim.new(0, left),
		Parent = parent,
	})
end

-- A tiny 5x3 arrow built from frames, so it stays pixel-crisp. Points down unless `up` is true.
function Util.arrow(parent: Instance, color: Color3, up: boolean?): Frame
	local holder = Util.create("Frame", {
		Size = UDim2.fromOffset(5, 3),
		BackgroundTransparency = 1,
		Parent = parent,
	})

	for row = 0, 2 do
		Util.create("Frame", {
			Position = UDim2.fromOffset(row, if up then 2 - row else row),
			Size = UDim2.fromOffset(5 - row * 2, 1),
			BackgroundColor3 = color,
			Parent = holder,
		})
	end

	return holder
end

-- Mouse position in the same space as AbsolutePosition. GetMouseLocation() counts from the very top of
-- the screen, while AbsolutePosition has the top-bar inset subtracted, so remove the inset here.
function Util.mouse(): Vector2
	local topLeftInset = GuiService:GetGuiInset()

	return UserInputService:GetMouseLocation() - topLeftInset
end

-- Calls step(mouse) now and on every frame the mouse has moved, until the left button is released.
-- The per-frame connection only exists while something is being dragged.
function Util.drag(library: any, step: (mouse: Vector2) -> ())
	local trove = library:Extend()
	local last = Util.mouse()
	step(last)

	trove:Connect(RunService.RenderStepped, function()
		local mouse = Util.mouse()
		if mouse ~= last then
			last = mouse
			step(mouse)
		end
	end)

	trove:Connect(UserInputService.InputEnded, function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			library:Disconnect(trove)
		end
	end)
end

function Util.isInside(gui: GuiObject, point: Vector2): boolean
	local position, size = gui.AbsolutePosition, gui.AbsoluteSize

	return point.X >= position.X and point.X <= position.X + size.X and point.Y >= position.Y and point.Y <= position.Y + size.Y
end

function Util.tween(instance: Instance, duration: number, props: {[string]: any}): Tween
	local tween = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tween:Play()
	
	return tween
end

return Util
end

__modules["Packages/Sense/Watermark"] = function()
-- Watermark
-- Small status box in the top-right corner: title | player | fps | time, then the status if one is set.
-- Container: ReplicatedStorage.Sense

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

local UPDATE_INTERVAL = 0.5
local EDGE_WIDTH = 200
local EDGE_HEIGHT = 30

local create = Util.create

local lastPosition: UDim2? = nil

local Watermark = {}
Watermark.__index = Watermark

local function autoFrame(parent: Instance, color: Color3, pad: number): Frame
	local frame = create("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = color,
		Parent = parent,
	})
	Util.padding(frame, pad, pad, pad, pad)

	return frame
end

function Watermark.new(library: any, options: Types.WatermarkOptions): any
	local self: any = setmetatable({}, Watermark)
	self.Library = library
	self.Title = options.Title or "sense"

	local root = autoFrame(library:GetGui(), Theme.Outline, 1)
	root.Name = "Watermark"
	root.AnchorPoint = Vector2.new(1, 0)
	root.Position = lastPosition or UDim2.new(1, -12, 0, 12)
	root.Active = true
	self.Root = root

	self._drag = library:Connect(root.InputBegan, function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local gui = library:GetGui()
		local startMouse = Util.mouse()
		local startPosition = root.AbsolutePosition - gui.AbsolutePosition + Vector2.new(root.AbsoluteSize.X, 0)

		Util.drag(library, function(mouse: Vector2)
			local delta = mouse - startMouse
			local bounds, size = gui.AbsoluteSize, root.AbsoluteSize
			local x = math.clamp(math.round(startPosition.X + delta.X), size.X, math.max(size.X, bounds.X))
			local y = math.clamp(math.round(startPosition.Y + delta.Y), 0, math.max(0, bounds.Y - size.Y))
			root.Position = UDim2.new(1, x - bounds.X, 0, y)
			lastPosition = root.Position
		end)
	end)

	local light1 = autoFrame(root, Theme.WindowBorderLight, 1)
	local mid = autoFrame(light1, Theme.WindowBorderMid, 2)
	local light2 = autoFrame(mid, Theme.WindowBorderLight, 1)
	local body = create("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Theme.Background,
		Parent = light2,
	})

	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = body,
	}, {
		create("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Theme.StripLeft),
				ColorSequenceKeypoint.new(0.5, Theme.StripMiddle),
				ColorSequenceKeypoint.new(1, Theme.StripRight),
			}),
		}),
	})

	local label = Util.label({
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		RichText = true,
		Text = "",
		Parent = body,
	})
	Util.padding(label, 6, 8, 5, 8)

	local player = Players.LocalPlayer :: Player
	local frames, elapsed = 0, 0

	self._fps = 60

	function self.Refresh()
		local text = string.format(
			'<font color="#%s">%s</font> | %s | %d fps | %s',
			Theme.Accent:ToHex(),
			self.Title,
			player.Name,
			self._fps,
			os.date("%H:%M:%S")
		)

		local status: Types.WatermarkStatus? = library._watermarkStatus
		if status and status.Active then
			text ..= string.format(' | <font color="#%s"><b>%s</b></font>', Theme.Accent:ToHex(), status.Text)
		elseif status then
			text ..= " | " .. status.Text
		end
		label.Text = text
	end
	self.Refresh()

	self._connection = library:Connect(RunService.RenderStepped, function(deltaTime: number)
		frames += 1
		elapsed += deltaTime
		if elapsed >= UPDATE_INTERVAL then
			self._fps = math.round(frames / elapsed)
			self.Refresh()
			frames, elapsed = 0, 0
		end
	end)

	return self
end

-- Where the user dragged it, or nil while it sits in its default spot.
function Watermark.getPosition(): Types.WatermarkPosition?
	if not lastPosition then
		return nil
	end

	return {
		X = -lastPosition.X.Offset,
		Y = lastPosition.Y.Offset
	}
end

function Watermark.setPosition(library: any, position: Types.WatermarkPosition): UDim2
	local bounds = library:GetGui().AbsoluteSize
	local x = tonumber(position.X) or 12
	local y = tonumber(position.Y) or 12

	if bounds.X > 0 and bounds.Y > 0 then
		x = math.clamp(x, 0, math.max(0, bounds.X - EDGE_WIDTH))
		y = math.clamp(y, 0, math.max(0, bounds.Y - EDGE_HEIGHT))
	end

	local spot = UDim2.new(1, -math.round(x), 0, math.round(y))
	lastPosition = spot

	return spot
end

function Watermark.SetVisible(self: any, visible: boolean)
	self.Root.Visible = visible
end

function Watermark.Destroy(self: any)
	self.Library:Disconnect(self._connection)
	self.Library:Disconnect(self._drag)
	self.Root:Destroy()
end

return Watermark
end

__modules["Packages/Sense/Window"] = function()
-- Window
-- The draggable, resizable frame with the gradient strip and the tab column.
-- Container: ReplicatedStorage.Sense

----- Services -----
local UserInputService = game:GetService("UserInputService")

----- Dependencies -----
local Search = require("Packages/Sense/Search")
local Tab = require("Packages/Sense/Tab")
local Texture = require("Packages/Sense/Texture")
local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")

----- Constants -----
local DEFAULT_SIZE = Vector2.new(660, 560)
local MIN_SIZE = Vector2.new(480, 360)
local SCREEN_MARGIN = 20
local TAB_WIDTH = 74
local STRIP_HEIGHT = 2
local TAB_PADDING = 10
local BORDER_SIZE = 6
local MIN_TAB = 36
local MAX_TAB = 120
local FADE_TIME = 0.15

local create = Util.create

local Window = {}
Window.__index = Window

-- Shrinks the starting size on small screens so the whole window, borders included, stays reachable.
local function fit(size: Vector2): Vector2
	local camera = workspace.CurrentCamera
	local screen = if camera then camera.ViewportSize else Vector2.zero
	if screen.X < MIN_SIZE.X or screen.Y < MIN_SIZE.Y then
		return size
	end

	return Vector2.new(
		math.clamp(size.X, MIN_SIZE.X, math.max(MIN_SIZE.X, screen.X - SCREEN_MARGIN)),
		math.clamp(size.Y, MIN_SIZE.Y, math.max(MIN_SIZE.Y, screen.Y - SCREEN_MARGIN))
	)
end

function Window.new(library: any, options: Types.WindowOptions): any
	local self: any = setmetatable({}, Window)
	self.Library = library
	self.Name = options.Name or "sense"
	self.Tabs = {}
	self.SelectedTab = nil
	self.Visible = true
	self.ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift

	local size = fit(options.Size or DEFAULT_SIZE)
	local gui = library:GetGui()

	-- CanvasGroup so the whole window can fade with GroupTransparency.
	local root = create("CanvasGroup", {
		Name = "Window",
		Size = UDim2.fromOffset(size.X, size.Y),
		Position = options.Position or UDim2.new(0.5, -size.X / 2, 0.5, -size.Y / 2),
		BackgroundColor3 = Theme.Outline,
		Parent = gui,
	})
	self.Root = root

	-- Border stack: black, light, 3px mid, light, then the background.
	local light1 = Util.inset(root, 1, Theme.WindowBorderLight)
	local mid = Util.inset(light1, 1, Theme.WindowBorderMid)
	local light2 = Util.inset(mid, 3, Theme.WindowBorderLight)
	local inner = Util.inset(light2, 1, Theme.Background)
	inner.ClipsDescendants = true
	self.Inner = inner

	Texture.label(library, {
		Name = "Texture",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
		Parent = inner,
	})

	-- Gradient strip across the top, with a darker second row.
	local strip = create("Frame", {
		Name = "Strip",
		Size = UDim2.new(1, 0, 0, STRIP_HEIGHT),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 5,
		Parent = inner,
	}, {
		create("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Theme.StripLeft),
				ColorSequenceKeypoint.new(0.5, Theme.StripMiddle),
				ColorSequenceKeypoint.new(1, Theme.StripRight),
			}),
		}),
	})
	create("Frame", {
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.5,
		Parent = strip,
	})

	-- Tab column on the left.
	local column = create("Frame", {
		Name = "TabColumn",
		Position = UDim2.fromOffset(0, STRIP_HEIGHT),
		Size = UDim2.new(0, TAB_WIDTH, 1, -STRIP_HEIGHT),
		BackgroundColor3 = Theme.TabBackground,
		Parent = inner,
	})
	create("Frame", {
		Name = "Separator",
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = Theme.BorderLight,
		Parent = column,
	})
	self.TabTop = STRIP_HEIGHT + TAB_PADDING
	self.TabList = create("Frame", {
		Name = "TabList",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = column,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		
		create("UIPadding", {
			PaddingTop = UDim.new(0, TAB_PADDING)
		}),
	})

	self.SearchHeight = 0
	if options.Search ~= false then
		Search.attach(self, column, inner, TAB_WIDTH, STRIP_HEIGHT, TAB_PADDING)
		self.SearchHeight = Search.Height
	end

	-- Pages sit to the right of the tab column. Active so clicks on them never start a window drag.
	local pages = create("Frame", {
		Name = "Pages",
		Position = UDim2.fromOffset(TAB_WIDTH, STRIP_HEIGHT),
		Size = UDim2.new(1, -TAB_WIDTH, 1, -STRIP_HEIGHT),
		BackgroundTransparency = 1,
		Active = true,
		Parent = inner,
	})
	self.Pages = pages

	-- Resize grip in the bottom-right corner.
	local grip = create("TextButton", {
		Name = "ResizeGrip",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 10,
		Parent = root,
	})

	----- Dragging and resizing -----
	library:Connect(grip.MouseButton1Down, function()
		local startMouse = Util.mouse()
		local startSize = root.AbsoluteSize

		Util.drag(library, function(mouse: Vector2)
			local delta = mouse - startMouse
			root.Size = UDim2.fromOffset(math.max(MIN_SIZE.X, math.round(startSize.X + delta.X)), math.max(MIN_SIZE.Y, math.round(startSize.Y + delta.Y)))
		end)
	end)

	library:Connect(root.InputBegan, function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local startMouse = Util.mouse()

		-- Only the border, strip and tab column drag the window; the pages hold the controls.
		if Util.isInside(pages, startMouse) or Util.isInside(grip, startMouse) then
			return
		end

		-- Offset-only and rounded from here on, so the window always sits on whole pixels.
		local startPosition = root.AbsolutePosition - gui.AbsolutePosition
		Util.drag(library, function(mouse: Vector2)
			local delta = mouse - startMouse
			root.Position = UDim2.fromOffset(math.round(startPosition.X + delta.X), math.round(startPosition.Y + delta.Y))
		end)
	end)

	library:Connect(root:GetPropertyChangedSignal("Size"), function()
		self:LayoutTabs()
	end)

	----- Toggle key -----
	library:Connect(UserInputService.InputBegan, function(input: InputObject)
		if input.KeyCode ~= self.ToggleKey or input.KeyCode == Enum.KeyCode.Unknown then
			return
		end

		if library.Binding or UserInputService:GetFocusedTextBox() then
			return
		end

		self:Toggle()
	end)

	return self
end

function Window.AddTab(self: any, options: Types.TabOptions): any
	local tab = Tab.new(self, options)
	table.insert(self.Tabs, tab)
	self:LayoutTabs()

	if not self.SelectedTab then
		self:SelectTab(tab)
	end

	return tab
end

function Window.LayoutTabs(self: any)
	local count = #self.Tabs
	if count == 0 then
		return
	end

	local height = self.Root.Size.Y.Offset - BORDER_SIZE * 2 - STRIP_HEIGHT
	local available = height - TAB_PADDING * 2 - self.SearchHeight
	local each = math.clamp(math.floor(available / count), MIN_TAB, MAX_TAB)
	local extra = if each < MAX_TAB and each * count < available then available - each * count else 0

	local top = self.TabTop
	for index, tab in self.Tabs do
		local size = each + (if index <= extra then 1 else 0)
		tab:SetHeight(size, top)
		top += size
	end
end

function Window.SelectTab(self: any, tab: any)
	self.Library:ClosePopup()

	for _, other in self.Tabs do
		other:SetSelected(other == tab)
	end

	self.SelectedTab = tab
end

function Window.SetVisible(self: any, visible: boolean)
	if self.Visible == visible then
		return
	end

	self.Visible = visible
	self.Library:ClosePopup()
	self.Library:UpdateModal()

	local root = self.Root
	if visible then
		root.Visible = true
	end

	Util.tween(root, FADE_TIME, {
		GroupTransparency = if visible then 0 else 1
	})

	if not visible then
		task.delay(FADE_TIME, function()
			if not self.Visible then
				root.Visible = false
			end
		end)
	end
end

function Window.Toggle(self: any)
	self:SetVisible(not self.Visible)
end

function Window.SetToggleKey(self: any, key: Enum.KeyCode)
	self.ToggleKey = key
end

return Window
end

__modules["Packages/Sense"] = function()
-- Sense
-- Entry point of the UI library. require() this from a LocalScript.
-- Container: ReplicatedStorage.Sense
--
--   local Sense = require(ReplicatedStorage.Sense)
--   local window = Sense:CreateWindow({Name = "sense"})
--   local tab = window:AddTab({Name = "Main"})
--   local box = tab:AddGroupbox({Name = "General", Side = "Left"})
--   box:AddToggle({Text = "Enabled", Flag = "enabled", Callback = print})
--   print(Sense.Flags.enabled)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Signal = require("Packages/Signal")
local Trove = require("Packages/Trove")
local Cursor = require("Packages/Sense/Cursor")
local KeybindList = require("Packages/Sense/KeybindList")
local Notify = require("Packages/Sense/Notify")
local Theme = require("Packages/Sense/Theme")
local Types = require("Packages/Sense/Types")
local Util = require("Packages/Sense/Util")
local Watermark = require("Packages/Sense/Watermark")
local Window = require("Packages/Sense/Window")

export type WindowOptions = Types.WindowOptions
export type TabOptions = Types.TabOptions
export type GroupboxOptions = Types.GroupboxOptions
export type ToggleOptions = Types.ToggleOptions
export type SliderOptions = Types.SliderOptions
export type DropdownOptions = Types.DropdownOptions
export type ButtonOptions = Types.ButtonOptions
export type TextboxOptions = Types.TextboxOptions
export type LabelOptions = Types.LabelOptions
export type KeybindOptions = Types.KeybindOptions
export type ColorPickerOptions = Types.ColorPickerOptions
export type WatermarkOptions = Types.WatermarkOptions
export type NotifyOptions = Types.NotifyOptions

type Popup = {
	Frame: GuiObject, 
	Owner: GuiObject
}

local Library = {
	Flags = {} :: {[string]: any},

	Elements = {} :: {[string]: any},
	Theme = Theme,
	Windows = {} :: {any},
	Gui = nil :: ScreenGui?,
	Overlay = nil :: Frame?,

	Binding = false,

	GuiParent = nil :: Instance?,
	AssetFolder = "sense-ui",
	Unloaded = false,
	AccentChanged = Signal.new(),
	Unloading = Signal.new(),

	_modal = nil :: TextButton?,
	_cursor = nil :: ((boolean) -> ())?,
	_external = {} :: {[any]: boolean},
	_popup = nil :: Popup?,
	_watermark = nil :: any,
	_watermarkStatus = nil :: Types.WatermarkStatus?,
	_keybindList = nil :: any,
	_keybinds = {} :: {any},
	_texture = nil :: any,
	_icons = {} :: {[string]: any},
	_search = {} :: {any},
	_trove = Trove.new(),
}

function Library:Connect(signal: any, callback: (...any) -> ()): any
	return self._trove:Connect(signal, callback)
end

function Library:Extend(): any
	return self._trove:Extend()
end

function Library:Disconnect(connection: any)
	self._trove:Remove(connection)
end

function Library:OnAccentChanged(callback: (Color3) -> ()): any
	return self:Connect(self.AccentChanged, callback)
end

function Library:GetGui(): ScreenGui
	if self.Gui then
		return self.Gui
	end

	local player = Players.LocalPlayer :: Player
	local gui: ScreenGui = Util.create("ScreenGui", {
		Name = "SenseUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	self.Overlay = Util.create("Frame", {
		Name = "Overlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 100,
		Parent = gui,
	})

	self._modal = Util.create("TextButton", {
		Name = "Modal",
		Modal = true,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 0),
		Visible = false,
		Parent = gui,
	})

	self:Connect(UserInputService.InputBegan, function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		local popup = self._popup
		if popup then
			local mouse = Util.mouse()
			if not Util.isInside(popup.Frame, mouse) and not Util.isInside(popup.Owner, mouse) then
				self:ClosePopup()
			end
		end
	end)

	gui.Parent = self.GuiParent or player:WaitForChild("PlayerGui")
	self.Gui = gui
	self._cursor = Cursor.attach(self, gui.Parent)
	self:UpdateModal()

	return gui
end

function Library:OpenPopup(frame: GuiObject, owner: GuiObject)
	self:ClosePopup()
	frame.Visible = true

	self._popup = {
		Frame = frame,
		Owner = owner
	}
end

function Library:ClosePopup()
	local popup = self._popup
	if popup then
		popup.Frame.Visible = false
		self._popup = nil
	end
end

function Library:IsPopupOpen(frame: GuiObject): boolean
	local popup = self._popup
	return popup ~= nil and popup.Frame == frame
end

function Library:SetExternalOpen(key: any, open: boolean)
	if self.Unloaded then
		return
	end

	self._external[key] = open or nil
	self:UpdateModal()
end

function Library:UpdateModal()
	local anyVisible = next(self._external) ~= nil
	for _, window in self.Windows do
		if window.Visible then
			anyVisible = true
			break
		end
	end
	if self._modal then
		self._modal.Visible = anyVisible
	end
	if self._cursor then
		self._cursor(anyVisible)
	end
end

----- Public API -----

function Library:CreateWindow(options: WindowOptions?): any
	local window = Window.new(self, options or {})
	table.insert(self.Windows, window)
	self:UpdateModal()
	return window
end

-- Recolours every accent-coloured part of the UI.
function Library:SetAccent(color: Color3)
	Theme.Accent = color
	self.AccentChanged:Fire(color)
end

-- Shows the small status box in the top-right corner. Pass false to remove it.
function Library:SetWatermark(options: (WatermarkOptions | boolean)?): any
	if self._watermark then
		self._watermark:Destroy()
		self._watermark = nil
	end
	if options == false then
		return nil
	end
	local resolved: WatermarkOptions = if typeof(options) == "table" then options else {}
	self._watermark = Watermark.new(self, resolved)
	return self._watermark
end

-- Adds a last part to the watermark, in the accent color while active. nil takes it away.
function Library:SetWatermarkStatus(text: string?, active: boolean?)
	self._watermarkStatus = if text then { Text = text, Active = active == true } else nil
	if self._watermark then
		self._watermark:Refresh()
	end
end

-- Where the watermark was dragged to, for saving. nil while it is in its default corner.
function Library:GetWatermarkPosition(): Types.WatermarkPosition?
	return Watermark.getPosition()
end

function Library:SetWatermarkPosition(position: Types.WatermarkPosition)
	local spot = Watermark.setPosition(self, position)

	if self._watermark then
		self._watermark.Root.Position = spot
	end
end

-- Shows the draggable list of bound keys. Pass false to remove it.
function Library:SetKeybindList(options: (Types.KeybindListOptions | boolean)?): any
	if self._keybindList then
		self._keybindList:Destroy()
		self._keybindList = nil
	end
	if options == false then
		return nil
	end
	local resolved: Types.KeybindListOptions = if typeof(options) == "table" then options else {}
	self._keybindList = KeybindList.new(self, resolved)
	return self._keybindList
end

function Library:GetKeybindListPosition(): Types.WatermarkPosition?
	return KeybindList.getPosition()
end

function Library:SetKeybindListPosition(position: Types.WatermarkPosition)
	local spot = KeybindList.setPosition(self, position)

	if self._keybindList then
		self._keybindList.Root.Position = spot
	end
end

function Library:GetConfig(): {[string]: any}
	local config: {[string]: any} = {}
	for flag, element in self.Elements do
		local value = element.Value
		if typeof(value) == "Color3" then
			config[flag] = {
				Type = "Color3", 
				Value = value:ToHex()
			}
		elseif typeof(value) == "EnumItem" then
			config[flag] = {
				Type = "KeyCode",
				Value = value.Name,
				Mode = element.Mode
			}
		elseif typeof(value) == "table" then
			config[flag] = {
				Type = "Set", 
				Value = table.clone(value)
			}
		else
			config[flag] = value
		end
	end

	return config
end

function Library:LoadConfig(config: {[string]: any})
	for flag, saved in config do
		local element = self.Elements[flag]
		if not element then
			continue
		end
		local value = saved

		if typeof(saved) == "table" then
			if saved.Type == "Color3" then
				local ok, color = pcall(Color3.fromHex, saved.Value)
				if not ok then
					continue
				end

				value = color
			elseif saved.Type == "KeyCode" then
				local ok, key = pcall(function()
					return (Enum.KeyCode :: any)[saved.Value]
				end)

				if not ok then
					continue
				end

				value = key
				if typeof(saved.Mode) == "string" and element.SetMode then
					element:SetMode(saved.Mode)
				end
			elseif saved.Type == "Set" then
				value = saved.Value
			end
		end

		element:Set(value)
	end
end

function Library:Notify(options: Types.NotifyOptions)
	if self.Unloaded then
		return
	end

	Notify(self, options)
end

function Library:OnUnload(callback: () -> ()): any
	return self.Unloading:Connect(callback)
end

function Library:Unload()
	if self.Unloaded then
		return
	end

	self.Unloaded = true
	self.Unloading:Fire()
	self.Unloading:DisconnectAll()
	self._trove:Clean()

	table.clear(self.Windows)
	table.clear(self.Flags)
	table.clear(self.Elements)
	table.clear(self._keybinds)

	table.clear(self._external)
	table.clear(self._icons)
	table.clear(self._search)

	self._popup = nil
	self._watermark = nil
	self._watermarkStatus = nil
	self._keybindList = nil
	self._texture = nil
	self._modal = nil
	self._cursor = nil
	self.Overlay = nil
	self.Binding = false

	if self.Gui then
		self.Gui:Destroy()
		self.Gui = nil
	end
end

return Library
end

__modules["Packages/Signal"] = function()
local Connection = {}
Connection.__index = Connection

function Connection:Disconnect()
	if not self.Connected then
		return
	end

	self.Connected = false
	self._signal._handlers[self] = nil
end

Connection.Destroy = Connection.Disconnect

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({
		_handlers = {} 
	}, Signal)
end

function Signal.is(value)
	return getmetatable(value) == Signal
end

function Signal:Connect(fn)
	local connection = setmetatable({
		Connected = true, 
		_signal = self, 
		_fn = fn
	}, Connection)

	self._handlers[connection] = true
	return connection
end

function Signal:Once(fn)
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		fn(...)
	end)

	return connection
end

function Signal:Wait()
	local thread = coroutine.running()
	self:Once(function(...)
		task.spawn(thread, ...)
	end)

	return coroutine.yield()
end

function Signal:Fire(...)
	for connection in pairs(self._handlers) do
		if connection.Connected then
			local ok, err = pcall(connection._fn, ...)
			if not ok then
				warn(err)
			end
		end
	end
end

function Signal:DisconnectAll()
	for connection in pairs(self._handlers) do
		connection.Connected = false
	end
	
	table.clear(self._handlers)
end

Signal.Destroy = Signal.DisconnectAll

return Signal
end

__modules["Packages/Trove"] = function()
local Trove = {}
Trove.__index = Trove

local function cleanup(item, method)
	if method then
		item[method](item)
	elseif type(item) == "function" then
		item()
	elseif type(item) == "thread" then
		if coroutine.status(item) ~= "dead" then
			task.cancel(item)
		end
	elseif typeof(item) == "RBXScriptConnection" then
		item:Disconnect()
	elseif typeof(item) == "Instance" then
		item:Destroy()
	elseif type(item) == "table" then
		if item.Destroy then
			item:Destroy()
		elseif item.Clean then
			item:Clean()
		elseif item.Disconnect then
			item:Disconnect()
		end
	end
end

function Trove.new()
	return setmetatable({
		_tasks = {}, 
		_keyed = {}, 
		_cleaning = false 
	}, Trove)
end

function Trove.is(value)
	return getmetatable(value) == Trove
end

function Trove:Add(item, method)
	if self._cleaning then
		task.defer(cleanup, item, method)
		return item
	end

	table.insert(self._tasks, {
		item, method
	})
	
	return item
end

function Trove:Connect(signal, handler)
	return self:Add(signal:Connect(handler))
end

function Trove:Once(signal, handler)
	return self:Add(signal:Once(handler))
end

function Trove:BindToRenderStep(name, priority, handler)
	local RunService = game:GetService("RunService")
	RunService:BindToRenderStep(name, priority, handler)
	self:Add(function()
		RunService:UnbindFromRenderStep(name)
	end)
end

function Trove:Spawn(fn, ...)
	return self:Add(task.spawn(fn, ...))
end

function Trove:Extend()
	return self:Add(Trove.new())
end

function Trove:Set(key, item, method)
	local old = self._keyed[key]
	self._keyed[key] = nil
	if old then
		pcall(cleanup, old[1], old[2])
	end
	if item ~= nil then
		if self._cleaning then
			task.defer(cleanup, item, method)
		else
			self._keyed[key] = {
				item, method
			}
		end
	end
	return item
end

function Trove:Get(key)
	local entry = self._keyed[key]
	return entry and entry[1]
end

function Trove:Remove(item, keep)
	for i = #self._tasks, 1, -1 do
		local entry = self._tasks[i]
		if entry[1] == item then
			table.remove(self._tasks, i)
			if not keep then
				pcall(cleanup, entry[1], entry[2])
			end
			return true
		end
	end
	return false
end

function Trove:Clean()
	if self._cleaning then
		return
	end
	self._cleaning = true

	local keyed = self._keyed
	self._keyed = {}
	for _, entry in pairs(keyed) do
		local ok, err = pcall(cleanup, entry[1], entry[2])
		if not ok then
			warn("[Trove] cleanup failed:", err)
		end
	end

	local tasks = self._tasks
	self._tasks = {}
	for i = #tasks, 1, -1 do
		local ok, err = pcall(cleanup, tasks[i][1], tasks[i][2])
		if not ok then
			warn("[Trove] cleanup failed:", err)
		end
	end

	self._cleaning = false
end

Trove.Destroy = Trove.Clean

return Trove
end

__modules["UI/HomeTab"] = function()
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
end

__modules["UI/SettingsTab"] = function()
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
end

__modules["Util/Allies"] = function()
local Config = require("Config")
local Services = require("Util/Services")
local Storage = require("Util/Storage")
local Signal = require("Packages/Signal")

local Players = Services.Players

local SAVE_DELAY = 1

-- Allies are remembered by UserId, so a name change never loses them.
local Allies = {
	settings = {
		color = true,
		allyColor = Color3.fromRGB(80, 170, 255),
		hide = false,
		skipReact = true,
		notify = false,
	},
	Changed = Signal.new(),
}

local byId = {}
local loaded = false

local function path()
	return Config.Allies.File
end

local function save()
	Storage.queue(path(), SAVE_DELAY, function()
		local list = {}
		for id, name in byId do
			table.insert(list, { id = id, name = name })
		end

		table.sort(list, function(a, b)
			return a.name:lower() < b.name:lower()
		end)

		return { allies = list }
	end)
end

local function load()
	if loaded then
		return
	end

	loaded = true
	local data = Storage.readJson(path())
	for _, entry in ipairs(data and data.allies or {}) do
		if type(entry) == "table" and type(entry.id) == "number" then
			byId[entry.id] = tostring(entry.name or entry.id)
		end
	end
end

function Allies.isAllyId(userId)
	return byId[userId] ~= nil
end

function Allies.isAlly(player)
	return player ~= nil and byId[player.UserId] ~= nil
end

function Allies.isAllyModel(model)
	return Allies.isAlly(Players:GetPlayerFromCharacter(model))
end

-- True when AutoReact should leave this character alone.
function Allies.skipsReact(model)
	return Allies.settings.skipReact and Allies.isAllyModel(model)
end

function Allies.add(userId, name)
	if byId[userId] then
		return false
	end

	byId[userId] = tostring(name)
	save()
	Allies.Changed:Fire(userId, true)

	return true
end

function Allies.remove(userId)
	if not byId[userId] then
		return false
	end

	byId[userId] = nil
	save()
	Allies.Changed:Fire(userId, false)

	return true
end

function Allies.toggle(userId, name)
	if byId[userId] then
		Allies.remove(userId)

		return false
	end

	Allies.add(userId, name)

	return true
end

function Allies.clear()
	if next(byId) == nil then
		return
	end

	table.clear(byId)
	save()
	Allies.Changed:Fire(nil, false)
end

function Allies.count()
	local n = 0
	for _ in byId do
		n += 1
	end

	return n
end

-- Sorted list of { id, name }.
function Allies.list()
	local list = {}
	for id, name in byId do
		table.insert(list, { id = id, name = name })
	end

	table.sort(list, function(a, b)
		return a.name:lower() < b.name:lower()
	end)

	return list
end

load()

return Allies
end

__modules["Util/Clipboard"] = function()
local Clipboard = {}

local setter = setclipboard or toclipboard

function Clipboard.copy(text)
	if not setter then
		return false
	end
	
	return (pcall(setter, text))
end

return Clipboard
end

__modules["Util/Configs"] = function()
local Services = require("Util/Services")
local Config = require("Config")
local Storage = require("Util/Storage")

local HttpService = Services.HttpService

local WATERMARK = "WatermarkPosition"
local KEYBIND_LIST = "KeybindListPosition"

local Configs = {}

local ignored = {}

local function folder()
	return Config.ConfigFolder .. "/" .. Storage.gameKey()
end

local function clean(name)
	local text = tostring(name or ""):gsub("[^%w%-_ ]", "")

	return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function pathOf(name)
	return folder() .. "/" .. name .. ".json"
end

local function autoloadPath()
	return folder() .. "/autoload.txt"
end

local function exists(path)
	return isfile ~= nil and isfile(path)
end

local function strip(data)
	for flag in pairs(ignored) do
		data[flag] = nil
	end

	return data
end

function Configs.ignore(flags)
	for _, flag in ipairs(flags) do
		ignored[flag] = true
	end
end

function Configs.list()
	if not listfiles then
		return {}
	end

	Storage.makeFolder(folder())

	local ok, files = pcall(listfiles, folder())
	local names = {}

	for _, file in ipairs(ok and files or {}) do
		local name = tostring(file):gsub("\\", "/"):match("([^/]+)%.json$")
		if name then
			table.insert(names, name)
		end
	end

	table.sort(names)

	return names
end

function Configs.save(Sense, name)
	name = clean(name)
	if name == "" then
		return false, "Type a config name first."
	end

	local data = strip(Sense:GetConfig())
	data[WATERMARK] = Sense:GetWatermarkPosition()
	data[KEYBIND_LIST] = Sense:GetKeybindListPosition()

	local ok, err = Storage.writeJson(pathOf(name), data)
	if not ok then
		return false, err
	end

	return true, name
end

function Configs.load(Sense, name)
	name = clean(name)
	if name == "" then
		return false, "Pick a config first."
	end

	local raw = Storage.read(pathOf(name))
	if not raw then
		return false, "No config named " .. name .. "."
	end

	local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(data) ~= "table" then
		return false, "That config file is broken."
	end

	local spot = data[WATERMARK]
	data[WATERMARK] = nil

	local listSpot = data[KEYBIND_LIST]
	data[KEYBIND_LIST] = nil

	local applied, err = pcall(Sense.LoadConfig, Sense, strip(data))
	if not applied then
		return false, tostring(err)
	end

	if type(spot) == "table" then
		Sense:SetWatermarkPosition(spot)
	end
	if type(listSpot) == "table" then
		Sense:SetKeybindListPosition(listSpot)
	end

	return true, name
end

function Configs.delete(name)
	name = clean(name)
	if name == "" then
		return false, "Pick a config first."
	end
	if not (delfile and exists(pathOf(name))) then
		return false, "No config named " .. name .. "."
	end

	local ok, err = pcall(delfile, pathOf(name))
	if not ok then
		return false, tostring(err)
	end
	if Configs.getAutoload() == name then
		Configs.clearAutoload()
	end

	return true, name
end

function Configs.getAutoload()
	local name = clean(Storage.read(autoloadPath()))

	return name ~= "" and name or nil
end

function Configs.setAutoload(name)
	name = clean(name)
	if name == "" then
		return false, "Type or pick a config name first."
	end
	if not exists(pathOf(name)) then
		return false, "Save a config named " .. name .. " first."
	end

	local ok, err = Storage.write(autoloadPath(), name)
	if not ok then
		return false, err
	end

	return true, name
end

function Configs.clearAutoload()
	if delfile and exists(autoloadPath()) then
		pcall(delfile, autoloadPath())
	end
end

return Configs
end

__modules["Util/ConfirmButton"] = function()
local WINDOW = 2

return function(groupbox, text, callback)
	local button
	local armed = 0

	button = groupbox:AddButton({
		Text = text,

		Callback = function()
			if os.clock() - armed < WINDOW then
				armed = 0
				button:SetText(text)
				callback()

				return
			end
			
			armed = os.clock()
			button:SetText("Click again to confirm")
			task.delay(WINDOW, function()
				if os.clock() - armed >= WINDOW then
					button:SetText(text)
				end
			end)
		end,
	})

	return button
end
end

__modules["Util/LazyDropdown"] = function()
local LazyDropdown = {}

local function same(a, b)
	if not a or #a ~= #b then
		return false
	end

	for i, v in ipairs(a) do
		if b[i] ~= v then
			return false
		end
	end
	
	return true
end

function LazyDropdown.wrap(dropdown, getValues, getSelected)
	local self = {
		dirty = true,
		last = nil
	}

	function self.rebuild()
		self.dirty = false
		local values = getValues()

		if not same(self.last, values) then
			self.last = values
			dropdown:SetOptions(values)
		end

		if getSelected then
			dropdown:Set(getSelected(), true)
		end
	end

	function self.markDirty()
		self.dirty = true
	end

	dropdown.BeforeOpen = function()
		if self.dirty then
			local ok, err = pcall(self.rebuild)
			if not ok then
				warn("[w_w] dropdown refresh failed:", err)
			end
		end
	end

	return self
end

return LazyDropdown
end

__modules["Util/Path"] = function()
local Path = {}

function Path.find(path)
	local current = game
	for name in string.gmatch(path or "", "[^%.]+") do
		local ok, child = pcall(function()
			return current == game and game:GetService(name) or current:FindFirstChild(name)
		end)

		if not ok or not child then
			return nil
		end

		current = child
	end
	
	return current ~= game and current or nil
end

return Path
end

__modules["Util/Services"] = function()
local Services = {}

local cloneref = cloneref or function(x)
	return x
end

return setmetatable(Services, {
	__index = function(self, name)
		local service = cloneref(game:GetService(name))
		rawset(self, name, service)
		
		return service
	end,
})
end

__modules["Util/Shorten"] = function()
return function(text, max)
	if #text > max then
		return text:sub(1, max - 3) .. "..."
	end

	return text
end
end

__modules["Util/Side"] = function()
local Services = require("Util/Services")

local LocalPlayer = Services.Players.LocalPlayer

local Side = {}

-- Whether a character is on your side. The faction decides when you both have one,
-- otherwise the race. Anyone with neither counts as not on it.
function Side.same(model)
	local mine = LocalPlayer.Character
	if not mine then
		return false
	end

	local team, race = mine:GetAttribute("Team"), mine:GetAttribute("Race")
	local theirTeam, theirRace = model:GetAttribute("Team"), model:GetAttribute("Race")
	if team and theirTeam then
		return team == theirTeam
	end
	if race and theirRace then
		return race == theirRace
	end

	local side = team or race

	return side ~= nil and side == (theirTeam or theirRace)
end

return Side
end

__modules["Util/Storage"] = function()
local Services = require("Util/Services")

local HttpService = Services.HttpService

local Storage = {}

local queued = {}

function Storage.gameKey()
	return game.GameId ~= 0 and game.GameId or game.PlaceId
end

function Storage.makeFolder(folder)
	if not makefolder then
		return
	end

	local path = ""
	for part in folder:gmatch("[^/]+") do
		path = path == "" and part or (path .. "/" .. part)
		if not (isfolder and isfolder(path)) then
			pcall(makefolder, path)
		end
	end
end

function Storage.write(path, text)
	if not writefile then
		return false, "writefile is not available"
	end

	Storage.makeFolder(path:match("^(.*)/[^/]+$") or "")

	local ok, err = pcall(writefile, path, text)
	if not ok then
		return false, tostring(err)
	end

	return true
end

function Storage.writeJson(path, data)
	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
	if not ok then
		return false, tostring(encoded)
	end

	return Storage.write(path, encoded)
end

function Storage.read(path)
	if not (readfile and isfile) then
		return nil
	end

	local ok, raw = pcall(function()
		return isfile(path) and readfile(path) or nil
	end)

	return ok and raw or nil
end

function Storage.readJson(...)
	for _, path in ipairs({ ... }) do
		local raw = Storage.read(path)
		if raw then
			local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
			if ok and type(data) == "table" then
				return data
			end

			Storage.write((path:gsub("%.json$", ".broken.json")), raw)

			return nil
		end
	end

	return nil
end

local function run(path)
	local getData = queued[path]
	if getData then
		queued[path] = nil
		Storage.writeJson(path, getData())
	end
end

function Storage.queue(path, seconds, getData)
	if queued[path] or not writefile then
		return
	end

	queued[path] = getData
	task.delay(seconds, run, path)
end

function Storage.flush()
	for path in table.clone(queued) do
		local ok, err = pcall(run, path)
		if not ok then
			warn("[w_w] save failed:", err)
		end
	end
end

return Storage
end

__modules["Util/Version"] = function()
local Config = require("Config")
local Build = require("Build")
local Changelog = require("Changelog")

local latest = Changelog[1]
local number = latest and latest.Version or "dev"

return {
	Number = number,
	Build = Build.Id,
	Label = string.format("%s v%s (%s)", Config.Title, number, Build.Id)
}
end

__modules["Build"] = function()
return {
	Id = "23c02ee"
}
end

do
if not game:IsLoaded() then
	game.Loaded:Wait()
end

local Config = require("Config")
local Services = require("Util/Services")
local Version = require("Util/Version")
local Configs = require("Util/Configs")
local Storage = require("Util/Storage")
local Trove = require("Packages/Trove")
local Sense = require("Packages/Sense")
local Features = require("Features/List")
local HomeTab = require("UI/HomeTab")
local SettingsTab = require("UI/SettingsTab")

local env = getgenv and getgenv() or _G
if env.__w_wUnload then
	pcall(env.__w_wUnload)
end

Sense.GuiParent = gethui and gethui() or nil
Sense.AssetFolder = Config.RootFolder

local trove = Trove.new()

local Window = Sense:CreateWindow({
	Name = Config.Title,
	Size = Config.WindowSize,
	ToggleKey = Config.ToggleKey,
})

Sense:SetWatermark({
	Title = Version.Label
})

local function notify(title, text, duration)
	Sense:Notify({
		Title = title,
		Text = text or "",
		Time = duration or 3
	})
end

local ctx = {
	Window = Window,
	Sense = Sense,
	trove = trove,
	notify = notify
}

HomeTab.build(ctx, Features)
for _, feature in ipairs(Features) do
	local Tab = Window:AddTab({
		Name = feature.Title,
		Icon = feature.Icon
	})

	local ok, err = pcall(feature.build, Tab, ctx)
	if not ok then
		notify(feature.Title .. " failed to load", tostring(err), 8)
	end
end
SettingsTab.build(ctx, Features)

local function unload()
	Sense:Unload()
end

Sense:OnUnload(function()
	Storage.flush()
	trove:Clean()

	if env.__w_wUnload == unload then
		env.__w_wUnload = nil
	end
end)
env.__w_wUnload = unload

trove:Connect(Services.Players.LocalPlayer.OnTeleport, Storage.flush)

local autoload = Configs.getAutoload()
local loadedText = "Loaded."
if autoload then
	local ok, result = Configs.load(Sense, autoload)
	loadedText = ok and string.format("Loaded with config %s.", result) or "Loaded, but autoload failed: " .. result
end

notify(Version.Label, string.format("%s Press %s to hide or show.", loadedText, Window.ToggleKey.Name), 5)
end
