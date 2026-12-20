local Services = require("Util/Services")
local Config = require("Config")

local HttpService = Services.HttpService

local Configs = {}

local ignored = {}

local function gameKey()
	return tostring(game.GameId ~= 0 and game.GameId or game.PlaceId)
end

local function folder()
	return Config.ConfigFolder .. "/" .. gameKey()
end

local function ensureFolder()
	if not makefolder then
		return
	end

	local path = ""
	for part in folder():gmatch("[^/]+") do
		path = path == "" and part or (path .. "/" .. part)
		if not (isfolder and isfolder(path)) then
			pcall(makefolder, path)
		end
	end
end

local function clean(name)
	local text = tostring(name or ""):gsub("[^%w%-_ ]", "")

	return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function pathOf(name)
	return folder() .. "/" .. name .. ".json"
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

	ensureFolder()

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

	if not writefile then
		return false, "writefile is not available."
	end

	ensureFolder()

	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, strip(Sense:GetConfig()))
	if not ok then
		return false, tostring(encoded)
	end

	local written, err = pcall(writefile, pathOf(name), encoded)
	if not written then
		return false, tostring(err)
	end
	
	return true, name
end

function Configs.load(Sense, name)
	name = clean(name)
	if name == "" then
		return false, "Pick a config first."
	end
	if not (readfile and isfile and isfile(pathOf(name))) then
		return false, "No config named " .. name .. "."
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(pathOf(name)))
	end)
	if not ok or type(data) ~= "table" then
		return false, "That config file is broken."
	end
	local applied, err = pcall(Sense.LoadConfig, Sense, strip(data))
	if not applied then
		return false, tostring(err)
	end
	return true, name
end

function Configs.delete(name)
	name = clean(name)
	if name == "" or not (delfile and isfile and isfile(pathOf(name))) then
		return false, "No config named " .. name .. "."
	end
	local ok, err = pcall(delfile, pathOf(name))
	if not ok then
		return false, tostring(err)
	end
	if Configs.getAutoload() == name then
		Configs.setAutoload(nil)
	end
	return true, name
end

function Configs.getAutoload()
	local file = folder() .. "/autoload.txt"
	if not (readfile and isfile and isfile(file)) then
		return nil
	end
	local ok, name = pcall(readfile, file)
	name = ok and clean(name) or ""
	return name ~= "" and name or nil
end

function Configs.setAutoload(name)
	local file = folder() .. "/autoload.txt"
	if not name then
		if delfile and isfile and isfile(file) then
			pcall(delfile, file)
		end
		return true
	end
	if not writefile then
		return false
	end
	ensureFolder()
	return (pcall(writefile, file, clean(name)))
end

return Configs
