local Services = require("Util/Services")
local Path = require("Util/Path")
local Signal = require("Packages/Signal")
local Config = require("Config")

local Players = Services.Players

local BLOCKS = { Block = true, BlockWeapon = true }

-- What the game says happened when an attack reached you: "parried", "blocked",
-- or "auto" for a move's own auto parry frames
local Verdict = {
	Reached = Signal.new(),
}

function Verdict.read(name, data, character, references)
	if name ~= "Parry Effect" or type(data) ~= "table" or not character then
		return nil
	end

	-- the game sends the defender as a reference to an ObjectValue
	local target = data.character
	if type(target) == "table" then
		local reference = references and references:FindFirstChild(tostring(target.__EffectObjectReference))
		target = reference and reference.Value
	end
	if typeof(target) ~= "Instance" or (target ~= character and not target:IsDescendantOf(character)) then
		return nil
	end

	if data.state == "Parry" then
		return data.parryeffect == "Auto" and "auto" or "parried"
	end

	return BLOCKS[data.state] and "blocked" or nil
end

function Verdict.start(trove)
	trove:Spawn(function()
		local effects
		for _ = 1, 30 do
			effects = Path.find(Config.AutoReact.Effects)
			if effects then
				break
			end
			task.wait(2)
		end
		if not effects then
			return
		end

		trove:Connect(effects.OnClientEvent, function(name, data)
			local references = Path.find(Config.AutoReact.EffectReferences)
			local kind = Verdict.read(name, data, Players.LocalPlayer.Character, references)
			if kind then
				Verdict.Reached:Fire(kind)
			end
		end)
	end)
end

return Verdict
