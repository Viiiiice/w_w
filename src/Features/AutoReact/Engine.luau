local Services = require("Util/Services")
local Config = require("Config")
local Signal = require("Packages/Signal")
local Tracker = require("Features/AnimationLogger/Tracker")
local Reactions = require("Features/AutoReact/Reactions")
local Hitboxes = require("Features/AutoReact/Hitboxes")
local HitboxView = require("Features/AutoReact/HitboxView")
local GameMoves = require("Features/AutoReact/GameMoves")

local Players = Services.Players
local RunService = Services.RunService
local Stats = Services.Stats
local VirtualInputManager = Services.VirtualInputManager
local LocalPlayer = Players.LocalPlayer

local Engine = {
	settings = {
		enabled = false,
		learn = false,
		useLearned = true,
		useGameMoves = true,
		learnAction = "Parry",
		range = Config.AutoReact.Range,
		lead = Config.AutoReact.Lead,
		learnWindow = Config.AutoReact.LearnWindow,
		inputMethod = "Auto",
		pingMode = "Auto",
		pingManual = 0,
		pingScale = 0.5,
		facingOnly = true,
		cancelOnFeint = true,
		useHitboxes = true,
		hitboxPadding = Config.AutoReact.HitboxPadding,
		facingAngle = 70,
		keys = table.clone(Config.AutoReact.Keys),
	},
	Fired = Signal.new(),
	Learned = Signal.new(),
}

local VK = {
	Space = 0x20,
	Tab = 0x09,
	LeftShift = 0xA0,
	RightShift = 0xA1,
	LeftControl = 0xA2,
	RightControl = 0xA3,
	LeftAlt = 0xA4,
	RightAlt = 0xA5,
	Zero = 0x30,
	One = 0x31,
	Two = 0x32,
	Three = 0x33,
	Four = 0x34,
	Five = 0x35,
	Six = 0x36,
	Seven = 0x37,
	Eight = 0x38,
	Nine = 0x39,
}

local smoothedPing = nil
local pending = {}
local watching = {}
local watchTrove
local lastFire = {}

local function keyCode(name)
	local ok, code = pcall(function()
		return Enum.KeyCode[name]
	end)
	return ok and code or nil
end

local function vkFor(code)
	if VK[code.Name] then
		return VK[code.Name]
	end
	if #code.Name == 1 and code.Name:match("%a") then
		return string.byte(code.Name:upper())
	end
end

local function useKeypress(code)
	local method = Engine.settings.inputMethod
	if method == "VirtualInputManager" then
		return false
	end
	return keypress ~= nil and keyrelease ~= nil and vkFor(code) ~= nil
end

local function press(code)
	if useKeypress(code) then
		keypress(vkFor(code))
	else
		VirtualInputManager:SendKeyEvent(true, code, false, game)
	end
end

local function release(code)
	if useKeypress(code) then
		keyrelease(vkFor(code))
	else
		VirtualInputManager:SendKeyEvent(false, code, false, game)
	end
end

function Engine.send(action)
	local code = keyCode(Engine.settings.keys[action] or "")
	if not code then
		return false
	end

	local now = os.clock()
	if now - (lastFire[action] or 0) < Config.AutoReact.Cooldown then
		return false
	end
	lastFire[action] = now

	pcall(press, code)
	task.delay(0.03, pcall, release, code)

	Engine.Fired:Fire(action)
	return true
end

local function samplePing()
	local ok, ms = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and type(ms) == "number" and ms > 0 then
		return ms / 1000
	end
	local ok2, seconds = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)
	if ok2 and type(seconds) == "number" and seconds > 0 then
		return seconds * 2
	end
end

function Engine.ping()
	return smoothedPing or samplePing() or 0
end

function Engine.pingOffset()
	local s = Engine.settings
	if s.pingMode == "Manual" then
		return s.pingManual / 1000
	elseif s.pingMode == "Auto" then
		return Engine.ping() * s.pingScale
	end
	return 0
end

local function rootOf(model)
	return model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
end

local function distanceTo(model)
	local mine = rootOf(LocalPlayer.Character)
	local theirs = rootOf(model)
	if not mine or not theirs then
		return math.huge
	end
	return (mine.Position - theirs.Position).Magnitude
end

local function insideHitbox(model, hit)
	local mine = rootOf(LocalPlayer.Character)
	local theirs = rootOf(model)
	if not mine or not theirs then
		return false
	end

	return Reactions.inside(Reactions.hitCFrame(theirs, hit), hit, mine.Position, Engine.settings.hitboxPadding)
end

local HIT_BEFORE = 0.35
local HIT_AFTER = 0.2

local function wasHit(model, start)
	for _, at in ipairs(Tracker.damagedAt[model] or {}) do
		if at >= start - HIT_BEFORE and at <= start + HIT_AFTER then
			return true
		end
	end
	return false
end

local function facingMe(model)
	local mine = rootOf(LocalPlayer.Character)
	local theirs = rootOf(model)
	if not mine or not theirs then
		return false
	end
	local offset = mine.Position - theirs.Position
	offset = Vector3.new(offset.X, 0, offset.Z)
	if offset.Magnitude < 0.5 then
		return true
	end
	local look = theirs.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	if look.Magnitude < 0.01 then
		return true
	end
	return look.Unit:Dot(offset.Unit) >= math.cos(math.rad(Engine.settings.facingAngle))
end

local function trackSpeed(track)
	local ok, speed = pcall(function()
		return track.Speed
	end)
	return (ok and speed and speed > 0.01) and speed or 1
end

local function fire(w, marker)
	local s = Engine.settings
	if wasHit(w.model, w.start) then
		return
	end

	local hit = s.useHitboxes and Reactions.hitNear(w.reaction, marker.t)
	if hit then
		if not insideHitbox(w.model, hit) then
			return
		end
	elseif distanceTo(w.model) > s.range then
		return
	end

	Engine.send(marker.action)
end

local function advance(w, now)
	local s = Engine.settings
	if not s.enabled or not w.model.Parent or now > w.deadline or now - w.start > 15 then
		return true
	end

	local track = w.track
	local playing = track.IsPlaying
	if not playing and s.cancelOnFeint and now - w.start > 0.05 then
		return true
	end

	local position
	if w.elapsed then
		position = w.elapsed + now - w.start
	elseif playing then
		position = track.TimePosition
		w.speed = trackSpeed(track)
		w.position, w.at = position, now
		w.deadline = math.max(w.deadline, now + (w.markers[#w.markers].t - position) / w.speed + 1)
	else
		position = w.position + (now - w.at) * w.speed
	end

	local lead = w.early * w.speed
	local marker = w.markers[w.next]
	while marker and position >= marker.t - lead do
		fire(w, marker)
		w.next += 1
		marker = w.markers[w.next]
	end

	return marker == nil
end

local function step()
	local now = os.clock()
	for i = #watching, 1, -1 do
		if advance(watching[i], now) then
			table.remove(watching, i)
		end
	end

	if #watching == 0 then
		watchTrove:Set("step", nil)
	end
end

local function watch(model, track, r, elapsed)
	local markers = table.clone(r.markers)
	local speed = elapsed and 1 or trackSpeed(track)
	local now = os.clock()
	local w = {
		model = model,
		track = track,
		reaction = r,
		markers = markers,
		elapsed = elapsed,
		next = 1,
		start = now,
		at = now,
		speed = speed,
		position = track.TimePosition,
		early = Engine.settings.lead + Engine.pingOffset(),
		deadline = now + markers[#markers].t / speed + 2,
	}

	if advance(w, now) then
		return
	end

	table.insert(watching, w)
	if not watchTrove:Get("step") then
		watchTrove:Set("step", RunService.Heartbeat:Connect(step))
	end
end

local function prune(now)
	for i = #pending, 1, -1 do
		local p = pending[i]
		if now - p.start > Engine.settings.learnWindow or not p.model.Parent then
			table.remove(pending, i)
		end
	end
end

function Engine.reactionFor(id)
	local r = Reactions.get(id)
	local fromGame = Engine.settings.useGameMoves and GameMoves.reaction(id)
	if not fromGame or not r then
		return fromGame or r
	end

	local ownMarkers = #r.markers > 0
	local ownHits = r.hits ~= nil and #r.hits > 0
	if ownMarkers and ownHits then
		return r
	end

	return {
		name = fromGame.name,
		game = true,
		realTime = not ownMarkers,
		learned = ownMarkers and r.learned,
		markers = ownMarkers and r.markers or fromGame.markers,
		hits = ownHits and r.hits or fromGame.hits
	}
end

local function onPlayed(model, track, rawId)
	if model == LocalPlayer.Character then
		return
	end
	local s = Engine.settings
	if not s.enabled and not s.learn and not HitboxView.enabled then
		return
	end
	local id = Reactions.cleanId(rawId)
	if not id or Reactions.isIgnored(id) then
		return
	end

	local r = Engine.reactionFor(id)
	local elapsed = r and r.realTime and track.TimePosition / trackSpeed(track) or nil
	local distance = distanceTo(model)
	if HitboxView.enabled and r and r.hits and distance <= HitboxView.range then
		HitboxView.follow(model, track, r, s.hitboxPadding, elapsed)
	end

	local reach = s.useHitboxes and Reactions.reach(r, s.hitboxPadding) or 0
	if distance > math.max(s.range, reach) then
		return
	end

	local now = os.clock()
	if wasHit(model, now) then
		return
	end

	if s.learn and not track.Looped then
		prune(os.clock())
		table.insert(pending, { id = id, model = model, track = track, start = os.clock() })
	end

	if not s.enabled then
		return
	end
	if not r or #r.markers == 0 or (r.learned and not s.useLearned) then
		return
	end
	if s.facingOnly and not facingMe(model) then
		return
	end

	watch(model, track, r, elapsed)
end

local function onDamaged()
	local now = os.clock()
	prune(now)
	local best, bestDistance
	for _, p in ipairs(pending) do
		if now - p.start > 0.05 and not wasHit(p.model, p.start) and not Reactions.isIgnored(p.id) then
			local distance = distanceTo(p.model)
			if
				distance <= Engine.settings.range + 6
				and (
					not best
					or distance < bestDistance - 2
					or (math.abs(distance - bestDistance) <= 2 and p.start > best.start)
				)
			then
				best, bestDistance = p, distance
			end
		end
	end
	if not best then
		return
	end

	local hit = now - best.start
	if best.track.IsPlaying then
		local ok, position = pcall(function()
			return best.track.TimePosition
		end)
		if ok and position and position > 0 then
			hit = position
		end
	end

	table.remove(pending, table.find(pending, best))
	local r = Reactions.addSample(best.id, hit, Engine.settings.learnAction)
	Engine.Learned:Fire(best.id, r)
end

local function watchCharacter(charTrove, character)
	charTrove:Clean()
	if not character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 10)
	if not humanoid or character ~= LocalPlayer.Character then
		return
	end

	local last = humanoid.Health
	charTrove:Connect(humanoid.HealthChanged, function(health)
		if health < last - 0.01 and Engine.settings.learn then
			onDamaged()
		end
		last = health
	end)
end

function Engine.start(trove)
	Reactions.load()
	GameMoves.load()

	Hitboxes.start(trove)
	trove:Connect(Hitboxes.Recorded, function(id, t, size, offset)
		HitboxView.show(LocalPlayer.Character, {
			size = { size.X, size.Y, size.Z },
			offset = { offset.X, offset.Y, offset.Z },
		}, 0.35, 0, true)
		local r, isNew = Reactions.addHit(id, t, size, offset, Engine.settings.learnAction)
		if isNew then
			Engine.Learned:Fire(id, r, "hitbox")
		end
	end)

	watchTrove = trove:Extend()
	trove:Connect(Tracker.Played, onPlayed)

	local charTrove = trove:Extend()
	trove:Connect(LocalPlayer.CharacterAdded, function(character)
		task.spawn(watchCharacter, charTrove, character)
	end)
	task.spawn(watchCharacter, charTrove, LocalPlayer.Character)

	local running = true
	trove:Spawn(function()
		while running do
			local sample = samplePing()
			if sample then
				smoothedPing = smoothedPing and (smoothedPing * 0.8 + sample * 0.2) or sample
			end
			task.wait(0.5)
		end
	end)

	trove:Add(function()
		running = false
		HitboxView.clear()
		table.clear(pending)
		table.clear(watching)
	end)
end

return Engine
