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
