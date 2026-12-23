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
