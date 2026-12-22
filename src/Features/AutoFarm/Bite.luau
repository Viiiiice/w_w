local Pages = require("Features/AutoFarm/Pages")

-- The reel screen flashes in the colour of what's on the hook, before you land it.
local GOLD = Color3.fromRGB(255, 180, 40) -- the game's colour for Mythical
local CLOSE = 0.02
local CLEAR = 0.99

local Bite = {}

local function flashFrame()
	local root = Pages.folder()
	local page = root and root:FindFirstChild("FishingReel")
	local main = page and page:FindFirstChild("Main")

	return main and main:FindFirstChild("RarityFlash")
end

local function gold(color)
	return math.abs(color.R - GOLD.R) < CLOSE
		and math.abs(color.G - GOLD.G) < CLOSE
		and math.abs(color.B - GOLD.B) < CLOSE
end

-- Returns a function to call now and then, so it keeps up if the game rebuilds the screen.
function Bite.watcher(trove, onMythical)
	local watched, connection

	local function drop()
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end
	trove:Add(drop)

	return function()
		local found = flashFrame()
		if found == watched then
			return
		end
		drop()
		watched = found
		if not found then
			return
		end

		local clear = found.BackgroundTransparency >= CLEAR
		connection = found:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
			local was = clear
			clear = found.BackgroundTransparency >= CLEAR
			if was and not clear and gold(found.BackgroundColor3) then
				onMythical()
			end
		end)
	end
end

return Bite
