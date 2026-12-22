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
