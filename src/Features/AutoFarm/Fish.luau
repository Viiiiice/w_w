local Services = require("Util/Services")
local Signal = require("Packages/Signal")
local Pages = require("Features/AutoFarm/Pages")
local Press = require("Features/AutoFarm/Press")
local Minigames = require("Features/AutoFarm/Minigames")

local LocalPlayer = Services.Players.LocalPlayer

local REST = 2.5
local BITE = 25
local REEL = 8
local METER_WAIT = 3
local CAST_TRIES = 3

local Fish = {
	enabled = false,
	casts = 0,
	Stopped = Signal.new()
}

local nextCast = 0
local tries = 0

function Fish.start()
	nextCast, tries = 0, 0
	Fish.casts = 0
	Fish.enabled = true
end

function Fish.stop(reason)
	if Fish.enabled then
		Fish.enabled = false
		Fish.Stopped:Fire(reason)
	end
end

function Fish.shaken()
	nextCast = os.clock() + REEL
end

function Fish.reeled()
	nextCast = os.clock() + REST
end

local function holdRod()
	local rod, held = Pages.rod()
	if not rod then
		return false
	end
	if held then
		return true
	end

	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:EquipTool(rod)
		task.wait(0.6)
	end
	rod, held = Pages.rod()

	return rod ~= nil and held
end

local function wanted()
	return Fish.enabled
end

local function cast()
	if not holdRod() then
		Fish.stop("Get a fishing rod first.")

		return
	end

	tries += 1
	if tries > CAST_TRIES then
		Fish.stop("Casting didn't work. Face the water and check that you still have bait.")

		return
	end

	local spot = Press.emptySpot()
	if not spot then
		Fish.stop("Something covers the whole screen, so it can't cast.")

		return
	end

	Press.mouseDown(spot)
	local untilTime = os.clock() + METER_WAIT
	local meter
	while not meter and os.clock() < untilTime and Fish.enabled do
		task.wait()
		meter = Pages.open("FishingCastMeter")
	end

	if not meter then
		Press.mouseUp()
		nextCast = os.clock() + REST

		return
	end

	Minigames.playCast(meter, wanted)
	tries = 0
	Fish.casts += 1
	nextCast = os.clock() + BITE
end

function Fish.step()
	if Fish.enabled and os.clock() >= nextCast then
		cast()
	end
end

return Fish
