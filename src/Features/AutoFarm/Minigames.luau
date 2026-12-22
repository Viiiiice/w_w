local Services = require("Util/Services")
local Pages = require("Features/AutoFarm/Pages")
local Press = require("Features/AutoFarm/Press")

local RunService = Services.RunService

local LOOK_AHEAD = 0.2
local BAND = 0.02
local STUCK_AFTER = 0.2
local STUCK_MOVE = 0.004
local TOP = 0.85
local SHAKE_RETRY = 0.7

local Minigames = {
	catches = 0
}

function Minigames.brain()
	local hold = false
	local lastX, lastLine, lastAt
	local lineSpeed = 0

	return function(x, line, now)
		local speed = 0
		if lastAt and now > lastAt then
			local dt = now - lastAt
			speed = (x - lastX) / dt
			lineSpeed = lineSpeed * 0.6 + (line - lastLine) / dt * 0.4
		end
		lastX, lastLine, lastAt = x, line, now

		local gap = (line + lineSpeed * LOOK_AHEAD) - (x + speed * LOOK_AHEAD)
		if gap > BAND then
			hold = true
		elseif gap < -BAND then
			hold = false
		end

		return hold
	end
end

function Minigames.playBar(page, wanted)
	local bar, line = Pages.bar(page)
	if not bar or not line then
		return false
	end

	local think = Minigames.brain()
	local holding = false
	local heldAt, heldFrom = 0, 0
	Press.guard(true)

	while Pages.isOpen(page) and wanted() do
		local now = os.clock()
		local x = bar.Position.X.Scale
		local hold = think(x, line.Position.X.Scale, now)
		if hold and holding and now - heldAt > STUCK_AFTER then
			if x - heldFrom < STUCK_MOVE and x < TOP then
				hold = false
			end
			heldAt, heldFrom = now, x
		end
		if hold ~= holding then
			holding = hold
			heldAt, heldFrom = now, x
			Press.hold(hold)
		end

		RunService.Heartbeat:Wait()
	end

	Press.hold(false)
	Press.guard(false)

	return not Pages.isOpen(page)
end

function Minigames.playCast(page, wanted)
	local perfect, _, fill = Pages.bar(page)
	if not perfect or not fill then
		return false
	end

	local last = fill.Size.X.Scale
	while Pages.isOpen(page) and wanted() do
		local now = fill.Size.X.Scale
		local step = math.max(now - last, 0)
		last = now
		if step > 0 and now + step / 2 >= perfect.Position.X.Scale then
			break
		end

		RunService.Heartbeat:Wait()
	end
	Press.mouseUp()

	return true
end

function Minigames.playShake(page, wanted)
	local last, tappedAt, tries = nil, 0, 0
	Press.guard(true)

	while Pages.isOpen(page) and wanted() do
		local circle = page:FindFirstChild("ShakeCircle", true)
		if circle and (circle ~= last or os.clock() - tappedAt > SHAKE_RETRY) then
			tries = circle == last and tries + 1 or 0
			last = circle
			task.wait(0.12 + math.random() * 0.12)
			if circle:IsDescendantOf(page) then
				if tries % 2 == 0 then
					Press.tap()
				else
					Press.click(circle)
				end
			end
			tappedAt = os.clock()
		end

		RunService.Heartbeat:Wait()
	end

	Press.guard(false)
end

return Minigames
