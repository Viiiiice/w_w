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
