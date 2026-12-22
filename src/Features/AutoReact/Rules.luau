local Config = require("Config")
local Path = require("Util/Path")

-- The game's own rules on who can hurt whom, so no parry is spent on an attack that can't count
local Rules = {}

local shared

function Rules.load()
	local module = Path.find(Config.AutoReact.SharedFunctions)
	local ok, functions = pcall(require, module)

	shared = ok and type(functions) == "table" and functions or nil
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
