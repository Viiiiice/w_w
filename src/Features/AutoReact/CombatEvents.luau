local Services = require("Util/Services")
local Config = require("Config")
local Signal = require("Packages/Signal")
local Path = require("Util/Path")
local Tracker = require("Features/AnimationLogger/Tracker")
local Logger = require("Features/AnimationLogger/Logger")

local Players = Services.Players
local LocalPlayer = Players.LocalPlayer

local CombatEvents = {
	settings = {
		logging = false,
		combatOnly = true,
		animations = true,
		range = 60,
	},
	lines = {},
	short = {},
	connected = false,
	Event = Signal.new(),
	Logged = Signal.new(),
}

local MAX_LINES = 500
local WORDS = {
	"Swing",
	"Hit",
	"Parry",
	"Block",
	"Feint",
	"Dodge",
	"Guard",
	"Clash",
	"Telegraph",
	"Counter",
	"Stun",
	"Attack",
	"Slash",
}

local startedAt = os.clock()
local lastEvent = setmetatable({}, { __mode = "k" })
local swingAt = setmetatable({}, { __mode = "k" })
local hookRemote

local function isCombat(name)
	for _, word in ipairs(WORDS) do
		if string.find(name, word, 1, true) then
			return true
		end
	end
	return false
end

local function rootOf(model)
	return model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
end

local function distanceTo(model)
	local mine, theirs = rootOf(LocalPlayer.Character), rootOf(model)
	if not mine or not theirs then
		return nil
	end
	return (mine.Position - theirs.Position).Magnitude
end

local function nameOf(model)
	if model == LocalPlayer.Character then
		return "me"
	end
	local player = Players:GetPlayerFromCharacter(model)
	return player and player.Name or model.Name
end

local function describe(value, depth)
	local kind = typeof(value)
	if kind == "Instance" then
		return value:IsA("Model") and nameOf(value) or value.Name
	elseif kind == "number" then
		return string.format("%g", math.floor(value * 1000 + 0.5) / 1000)
	elseif kind == "string" or kind == "boolean" or kind == "nil" then
		return tostring(value)
	elseif kind == "Vector3" then
		return string.format("(%.1f %.1f %.1f)", value.X, value.Y, value.Z)
	elseif kind == "CFrame" then
		return describe(value.Position)
	elseif kind == "table" then
		if (depth or 0) >= 1 then
			return "{...}"
		end
		local parts, count = {}, 0
		for key, item in pairs(value) do
			count += 1
			if count > 4 then
				table.insert(parts, "...")
				break
			end
			local prefix = type(key) == "number" and "" or tostring(key) .. "="
			table.insert(parts, prefix .. describe(item, (depth or 0) + 1))
		end
		return "{" .. table.concat(parts, " ") .. "}"
	end
	return kind
end

local function push(at, text, short)
	if #CombatEvents.lines == 0 then
		startedAt = at
	end
	local stamp = string.format("%.3f", at - startedAt)
	table.insert(CombatEvents.lines, stamp .. "  " .. text)
	table.insert(CombatEvents.short, stamp .. " " .. (short or text))
	if #CombatEvents.lines > MAX_LINES then
		table.remove(CombatEvents.lines, 1)
		table.remove(CombatEvents.short, 1)
	end
	CombatEvents.Logged:Fire()
end

local function timing(model, name, at)
	local parts = {}
	local previous = lastEvent[model]
	if previous and at - previous.at < 3 then
		table.insert(parts, string.format("+%.3f after %s", at - previous.at, previous.name))
	end
	local started = swingAt[model]
	if started and previous and started ~= previous.at and at - started < 3 then
		table.insert(parts, string.format("+%.3f since swing start", at - started))
	end
	if string.find(name, "SwingStart", 1, true) or string.find(name, "Telegraph", 1, true) then
		if not started or at - started > 0.5 then
			swingAt[model] = at
		end
	end
	lastEvent[model] = { at = at, name = name }
	return table.concat(parts, ", ")
end

local function onEffect(name, args, count, at)
	CombatEvents.Event:Fire(name, args, at)
	local s = CombatEvents.settings
	if not s.logging or type(name) ~= "string" then
		return
	end
	if s.combatOnly and not isCombat(name) then
		return
	end

	local model, involvesMe = nil, false
	for i = 1, count do
		local value = args[i]
		if typeof(value) == "Instance" and value:IsA("Model") then
			model = model or value
			if value == LocalPlayer.Character then
				involvesMe = true
			end
		end
	end
	local distance = model and distanceTo(model)
	if distance and distance > s.range and not involvesMe then
		return
	end

	local parts = { name }
	for i = 1, count do
		table.insert(parts, describe(args[i]))
	end
	if distance then
		table.insert(parts, string.format("%.1f studs", distance))
	end
	local short = table.concat(parts, " ")
	if model then
		local gap = timing(model, name, at)
		if gap ~= "" then
			table.insert(parts, gap)
		end
	end
	push(at, table.concat(parts, "  "), short)
end

function CombatEvents.note(text)
	if CombatEvents.settings.logging then
		push(os.clock(), "* " .. text)
	end
end

function CombatEvents.ensure()
	if not CombatEvents.connected and hookRemote then
		CombatEvents.connected = hookRemote()
	end
	return CombatEvents.connected
end

function CombatEvents.text(header)
	local out = table.clone(CombatEvents.lines)
	if header then
		table.insert(out, 1, header)
	end
	return table.concat(out, "\n")
end

function CombatEvents.save(header)
	if not writefile then
		return nil
	end
	local folder = Config.AutoReact.EventFolder
	if makefolder and not (isfolder and isfolder(folder)) then
		pcall(makefolder, Config.RootFolder)
		pcall(makefolder, folder)
	end
	local key = game.GameId ~= 0 and game.GameId or game.PlaceId
	local file = string.format("%s/%d-%s.txt", folder, key, os.date("%Y%m%d-%H%M%S"))
	local ok = pcall(writefile, file, CombatEvents.text(header))
	return ok and file or nil
end

function CombatEvents.clear()
	table.clear(CombatEvents.lines)
	table.clear(CombatEvents.short)
	table.clear(lastEvent)
	table.clear(swingAt)
	CombatEvents.Logged:Fire()
end

function CombatEvents.start(trove)
	local remoteTrove = trove:Extend()
	hookRemote = function()
		remoteTrove:Clean()
		local remote = Path.find(Config.AutoReact.EffectRemote)
		if not remote or not remote:IsA("RemoteEvent") then
			return false
		end
		remoteTrove:Connect(remote.OnClientEvent, function(batch, ...)
			local at = os.clock()
			if type(batch) == "table" and type(batch[1]) == "table" and batch[1].name ~= nil then
				for _, effect in ipairs(batch) do
					local args = type(effect.args) == "table" and effect.args or {}
					onEffect(effect.name, args, args.n or #args, at)
				end
			else
				local args = table.pack(batch, ...)
				onEffect("(unbatched)", args, args.n, at)
			end
		end)
		return true
	end
	CombatEvents.connected = hookRemote()

	trove:Connect(Tracker.Played, function(model, track, rawId)
		local s = CombatEvents.settings
		if not s.logging or not s.animations or track.Looped then
			return
		end
		local distance = distanceTo(model)
		if model ~= LocalPlayer.Character and (not distance or distance > s.range) then
			return
		end
		local id = tostring(rawId):match("%d+") or "?"
		local entry = Logger.get(id)
		local at = os.clock()
		local parts = {
			"anim",
			nameOf(model),
			id,
			entry and entry.name or track.Name,
			string.format("length %.2fs", track.Length),
		}
		local short = table.concat(parts, " ")
		local gap = timing(model, "anim " .. id, at)
		if gap ~= "" then
			table.insert(parts, gap)
		end
		push(at, table.concat(parts, "  "), short)
	end)

	local charTrove = trove:Extend()
	local function watch(character)
		charTrove:Clean()
		if not character then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 10)
		if not humanoid or character ~= LocalPlayer.Character then
			return
		end
		local last = humanoid.Health
		charTrove:Connect(humanoid.HealthChanged, function(health)
			if health < last - 0.01 then
				CombatEvents.note(string.format("I took %.1f damage", last - health))
			end
			last = health
		end)
	end
	trove:Connect(LocalPlayer.CharacterAdded, function(character)
		task.spawn(watch, character)
	end)
	task.spawn(watch, LocalPlayer.Character)

	trove:Add(function()
		CombatEvents.settings.logging = false
		CombatEvents.connected = false
		hookRemote = nil
	end)
end

return CombatEvents
