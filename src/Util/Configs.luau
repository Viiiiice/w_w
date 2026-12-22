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
