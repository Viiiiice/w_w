local Services = require("Util/Services")

local LocalPlayer = Services.Players.LocalPlayer

local Side = {}

-- Whether a character is on your side. The faction decides when you both have one,
-- otherwise the race. Anyone with neither counts as not on it.
function Side.same(model)
	local mine = LocalPlayer.Character
	if not mine then
		return false
	end

	local team, race = mine:GetAttribute("Team"), mine:GetAttribute("Race")
	local theirTeam, theirRace = model:GetAttribute("Team"), model:GetAttribute("Race")
	if team and theirTeam then
		return team == theirTeam
	end
	if race and theirRace then
		return race == theirRace
	end

	local side = team or race

	return side ~= nil and side == (theirTeam or theirRace)
end

return Side
