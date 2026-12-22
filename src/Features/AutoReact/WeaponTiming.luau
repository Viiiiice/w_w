local Reactions = require("Features/AutoReact/Reactions")
local Sources = require("Features/AutoReact/Sources")
local Motion = require("Features/AutoReact/Motion")
local Names = require("Features/AnimationLogger/Names")

local MAX_SHIFT = 0.3
local WEAPONS_NEEDED = 3
local SETTLE = 1

local WeaponTiming = {
	count = 0
}

local shifts = {}
local overall = 0
local failed = {}

local function key(id)
	local family, group = Sources.familyOf(id)

	return family and (group .. "/" .. family), group
end

local function median(values)
	table.sort(values)

	return values[math.ceil(#values / 2)]
end

local function guessMissing()
	local joints
	for id, r in table.clone(Reactions.data) do
		if not r.guess and #r.samples > 0 and not failed[id] and Sources.familyOf(id) then
			joints = joints or Motion.joints()
			local guess = Motion.guess(id, Names.get(id), joints, true)
			if guess then
				Reactions.setGuess(id, guess.t)
			else
				failed[id] = true
			end
			task.wait()
		end
	end
end

local function measure()
	local errors, swings = {}, {}
	for id, r in Reactions.data do
		local name = key(id)
		if name and r.guess and not r.ignored then
			errors[name] = errors[name] or {}
			for _, sample in r.samples do
				table.insert(errors[name], sample - r.guess)
			end
		end
	end

	table.clear(shifts)
	WeaponTiming.count = 0
	for name, list in errors do
		local shift, agree = Reactions.estimate(list)
		if shift and agree >= Reactions.hitsNeeded then
			shifts[name] = math.clamp(shift, -MAX_SHIFT, MAX_SHIFT)
			WeaponTiming.count += 1
			if name:sub(1, #Sources.SWINGS) == Sources.SWINGS then
				table.insert(swings, shifts[name])
			end
		end
	end

	overall = #swings >= WEAPONS_NEEDED and median(swings) or 0
end

function WeaponTiming.shiftFor(id)
	local name, group = key(id)

	return name and (shifts[name] or (group == Sources.SWINGS and overall)) or 0
end

function WeaponTiming.refresh()
	guessMissing()
	measure()

	return Reactions.shiftGuesses(WeaponTiming.shiftFor)
end

function WeaponTiming.start(trove)
	local dirty = true
	trove:Connect(Reactions.Changed, function()
		dirty = true
	end)

	trove:Spawn(function()
		while true do
			if dirty and Sources.ready then
				dirty = false
				local ok, err = pcall(WeaponTiming.refresh)
				if not ok then
					warn("[w_w] weapon timing failed:", err)
				end
			end
			task.wait(SETTLE)
		end
	end)
end

return WeaponTiming
