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
