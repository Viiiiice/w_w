local Config = require("Config")
local Path = require("Util/Path")
local Services = require("Util/Services")

local LocalPlayer = Services.Players.LocalPlayer

-- The game's own rules on who can hurt whom, so no parry is spent on an attack that can't count
local Rules = {}

local shared

function Rules.load()
	local module = Path.find(Config.AutoReact.SharedFunctions)
	local ok, functions = pcall(require, module)

	shared = ok and type(functions) == "table" and functions or nil
end

-- one of the game's own settings, like the key you feint with
function Rules.setting(name)
	local ok, value = pcall(function()
		return shared.GetSetting(LocalPlayer, name)
	end)

	return ok and type(value) == "string" and value or nil
end

function Rules.canHit(attacker, me)
	if not me then
		return false
	end
	if attacker:GetAttribute("GauntletArena") ~= me:GetAttribute("GauntletArena") then
		return false
	end
	if me:FindFirstChild("Forcefield") then
		return false
	end

	local ok, shielded = pcall(function()
		return shared.PvPShieldBlocks(attacker, me)
	end)

	return not (ok and shielded)
end

return Rules
