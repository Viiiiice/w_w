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
