local Config = require("Config")
local Path = require("Util/Path")
local Services = require("Util/Services")
local Engine = require("Features/AutoReact/Engine")
local Ready = require("Features/AutoReact/Ready")

local Workspace = Services.Workspace
local RunService = Services.RunService
local UserInputService = Services.UserInputService
local LocalPlayer = Services.Players.LocalPlayer

-- all measured in matches
local HIT = 5 -- studs from you where it counts as a hit
local START_SPEED = 25
local FASTER = 15 -- studs a second it gains with every parry
-- a parry stops the ball for about 0.3 s here, so it can go up a little sooner than in a fight
local SOONER = 0.04

local SAMPLES = 8
local WALK = 40 -- faster than this is a dash or a fling, which won't last
-- One press for each time it comes at you. At high ping it still looks like it's after you for a while
-- once it's parried, and a parry that met nothing isn't back any sooner than this
local AGAIN = 1

-- Parries the ball in Temari Ball. The server puts its place, the time and who it's after on the
-- ball itself.
local Ball = {
	settings = {
		enabled = true,
	},
}

local ball
local target
local samples = {}
local speed = START_SPEED
local nextPress = 0

local function read(now)
	local arena = Path.find(Config.AutoReact.Ball.Arena)
	local current = arena and arena:FindFirstChild(Config.AutoReact.Ball.Name)
	if current ~= ball then
		ball, target = current, nil
		speed = START_SPEED - FASTER
	end
	if not ball then
		return
	end

	local after = ball:GetAttribute("BladeBallTargetUserId")
	if after ~= target then
		target = after
		-- until it's been seen moving
		speed += FASTER
		table.clear(samples)
		nextPress = 0
	end

	local position, t = ball:GetAttribute("NetPos"), ball:GetAttribute("NetT")
	local last = samples[#samples]
	if typeof(position) ~= "Vector3" or type(t) ~= "number" or last and last.t == t then
		return
	end
	table.insert(samples, { position = position, t = t, at = now })
	if #samples > SAMPLES then
		table.remove(samples, 1)
	end
end

-- seconds between a parry pressed now getting to the server and the ball reaching you there. By then
-- the ball is a whole ping further than what you see, while you're where you are on your screen
local function spare(root, now)
	local first, last = samples[1], samples[#samples]
	if not last then
		return nil
	end

	local offset = root.Position - last.position
	local distance = offset.Magnitude
	if distance <= HIT then
		return -1
	end

	local toMe = offset / distance
	local straight = 1
	if #samples >= 3 and last.t > first.t then
		local velocity = (last.position - first.position) / (last.t - first.t)
		if velocity.Magnitude > 1 then
			speed = velocity.Magnitude
			-- it can set off sideways, but always turns to you
			straight = math.max(velocity.Unit:Dot(toMe), 0.5)
		end
	end

	local walk = root.AssemblyLinearVelocity
	local toward = speed * straight
	local closing = toward - (walk.Magnitude < WALK and walk:Dot(toMe) or 0)
	local further = toward * (now - last.at + Engine.ping())

	return (distance - HIT - further) / math.max(closing, 1)
end

local function step(dt)
	local playing = Ball.settings.enabled and Workspace:GetAttribute("ActiveBladeBall") == true
	-- a parry spent on somebody's swing is missing when the ball comes
	Engine.paused = playing
	if not playing then
		ball = nil
		return
	end

	local now = os.clock()
	read(now)

	local character = LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not ball or target ~= LocalPlayer.UserId or not root or not Engine.settings.enabled then
		return
	end

	local left = spare(root, now)
	local wanted = Engine.early() - Engine.ping() + SOONER
	if not left or left - dt / 2 > wanted or now < nextPress then
		return
	end

	local busy = Ready.busy(character, now)
	-- the game ignores one that gets there during your own swing
	if busy == "swinging" and Ready.swingLeft(now) <= Engine.ping() then
		busy = nil
	end
	if busy or UserInputService:GetFocusedTextBox() then
		return
	end
	if Engine.send("Parry") then
		Engine.hold(Engine.settings.holdTime)
		nextPress = now + AGAIN
	end
end

function Ball.start(trove)
	trove:Connect(RunService.Heartbeat, function(dt)
		local ok, err = pcall(step, dt)
		if not ok then
			warn("[w_w] ball:", err)
		end
	end)
	trove:Add(function()
		Engine.paused = false
	end)
end

return Ball
