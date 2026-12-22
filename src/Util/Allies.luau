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
