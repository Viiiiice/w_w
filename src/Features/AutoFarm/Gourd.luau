local Services = require("Util/Services")
local Press = require("Features/AutoFarm/Press")

local RunService = Services.RunService

-- D-pad keys: the game's own gourd binding takes them, so the character doesn't walk
local KEYS = {
	Top = Enum.KeyCode.DPadUp,
	Left = Enum.KeyCode.DPadLeft,
	Bottom = Enum.KeyCode.DPadDown,
	Right = Enum.KeyCode.DPadRight
}

-- the game calls a note great above 0.95, good above 0.85, and takes it away at 1
local HIT_AT = 0.952
local GOOD_AT = 0.87

-- a note's place along the game's curve is x = -(1.533 u^2 + 4.2 u), u being the flight left
local CURVE_A = 1.533
local CURVE_B = 4.2

local MASH_GAP = 0.07
local MASH_JITTER = 0.05
local MASH_LIMIT = 100

local Gourd = {}

function Gourd.progress(x)
	return 1 - (math.sqrt(CURVE_B ^ 2 - 4 * CURVE_A * x) - CURVE_B) / (2 * CURVE_A)
end

local function hitNotes(page, pressed, seen)
	for name, code in KEYS do
		local arrow = page:FindFirstChild(name)
		for _, note in arrow and arrow:GetChildren() or {} do
			if note.Name ~= "Hit" or pressed[note] then
				continue
			end

			local progress = Gourd.progress(note.Position.X.Scale)
			local step = progress - (seen[note] or progress)
			seen[note] = progress

			-- at a very low frame rate the next frame may be too late, so a good beats nothing
			if progress >= HIT_AT or (progress >= GOOD_AT and progress + step * 1.25 >= 1) then
				pressed[note] = true
				Press.down(code)
			end
		end
	end
end

-- the game hides the arrows when the mashing starts
local function mashing(page)
	local mash = page:FindFirstChild("Mash")
	local arrow = page:FindFirstChild("Top")

	return mash and mash.Visible and not (arrow and arrow.Visible) and mash
end

function Gourd.play(page, wanted)
	local pressed, seen = {}, {}
	local mashes, nextMash = 0, 0
	local done = false

	while page.Parent and wanted() do
		Press.lift()

		local mash = mashing(page)
		if mash then
			local inner = mash:FindFirstChild("Inner")
			done = not inner or not inner.Visible
			if done or mashes >= MASH_LIMIT then
				break
			end
			if os.clock() >= nextMash then
				Press.down(KEYS.Top)
				mashes += 1
				nextMash = os.clock() + MASH_GAP + math.random() * MASH_JITTER
			end
		else
			hitNotes(page, pressed, seen)
		end

		RunService.Heartbeat:Wait()
	end

	Press.lift()

	return done
end

return Gourd
