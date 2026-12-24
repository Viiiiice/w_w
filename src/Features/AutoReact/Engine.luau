local Services = require("Util/Services")
local Config = require("Config")
local Signal = require("Packages/Signal")
local Allies = require("Util/Allies")
local Side = require("Util/Side")
local Tracker = require("Features/AnimationLogger/Tracker")
local Reactions = require("Features/AutoReact/Reactions")
local HitboxView = require("Features/AutoReact/HitboxView")
local GameMoves = require("Features/AutoReact/GameMoves")
local Sources = require("Features/AutoReact/Sources")
local Misses = require("Features/AutoReact/Misses")
local Verdict = require("Features/AutoReact/Verdict")
local Ready = require("Features/AutoReact/Ready")
local Rules = require("Features/AutoReact/Rules")

local Players = Services.Players
local RunService = Services.RunService
local Stats = Services.Stats
local ContextActionService = Services.ContextActionService
local VirtualInputManager = Services.VirtualInputManager
local UserInputService = Services.UserInputService
local LocalPlayer = Players.LocalPlayer

local Engine = {
	settings = {
		enabled = false,
		skipOwn = false,
		learn = false,
		fixMarkers = true,
		useLearned = true,
		useSuggested = true,
		useGameMoves = true,
		sources = {
			["Combat swings"] = true,
			["Components"] = true,
			["NPC attacks"] = true
		},
		explain = true,
		learnAction = "Parry",
		range = Config.AutoReact.Range,
		swingReach = Config.AutoReact.SwingReach,
		lead = Config.AutoReact.Lead,
		learnWindow = Config.AutoReact.LearnWindow,
		inputMethod = "Auto",
		pingMode = "Auto",
		pingManual = 0,
		pingScale = 0.5,
		facingOnly = true,
		cancelOnFeint = true,
		dodgeOnCooldown = true,
		feintToParry = true,
		useHitboxes = true,
		hitboxPadding = Config.AutoReact.HitboxPadding,
		facingAngle = 70,
		holdInputs = true,
		holdSkills = false,
		holdTime = Config.AutoReact.HoldTime,
		keys = table.clone(Config.AutoReact.Keys),
	},
	Learned = Signal.new(),
	Fixed = Signal.new(),
	Switched = Signal.new(),
	Missed = Signal.new(),
	lastMiss = nil,
	-- while something else needs your parry, attacks are left alone
	paused = false,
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

local HOLD_ACTION = "w_wHoldInputs"
local HOLD_PRIORITY = Enum.ContextActionPriority.High.Value + 1000
-- long enough for a swing you've already started to be nearly over by the press
local HOLD_EARLY = 0.3
-- A press takes a whole ping to count, and the parry then lasts about 0.18 s. This lands the
-- hit inside it with room to spare either way
local PING_MARGIN = 0.08
local PARRY_TIME = 0.18
-- how long the feint key is down once the game allows it, and how far behind it the parry goes
local FEINT_PRESS = 0.05
local FEINT_GAP = 0.01
local PARRY_AGAIN = 0.045
local MOUSE = { MouseButton1 = 0, MouseButton2 = 1, MouseButton3 = 2 }
local SKILL_KEYS = {
	Enum.KeyCode.One,
	Enum.KeyCode.Two,
	Enum.KeyCode.Three,
	Enum.KeyCode.Four,
	Enum.KeyCode.Five,
	Enum.KeyCode.Six,
	Enum.KeyCode.Seven,
	Enum.KeyCode.Eight,
	Enum.KeyCode.Nine,
	Enum.KeyCode.Zero
}

local smoothedPing = nil
local pending = {}
local watching = {}
local watchTrove
local lastFire = {}
local holding = false
local holdUntil = 0
local parrySeen = false
local parryAt = 0
local presses = {}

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
	-- keypress types into whatever window is in front, so only use it while that's the game
	if isrbxactive and not isrbxactive() then
		return false
	end
	return keypress ~= nil and keyrelease ~= nil and vkFor(code) ~= nil
end

-- presses the key and returns what lets it go again, the same way it went down
local function press(code)
	if useKeypress(code) then
		local vk = vkFor(code)
		keypress(vk)

		return function()
			keyrelease(vk)
		end
	end

	VirtualInputManager:SendKeyEvent(true, code, false, game)

	return function()
		VirtualInputManager:SendKeyEvent(false, code, false, game)
	end
end

-- the same for a mouse button, numbered from 0
local function pressMouse(button)
	local method = Engine.settings.inputMethod
	local inFront = not isrbxactive or isrbxactive()
	if button == 1 and method ~= "VirtualInputManager" and inFront and mouse2press and mouse2release then
		mouse2press()

		return mouse2release
	end

	local at = UserInputService:GetMouseLocation()
	VirtualInputManager:SendMouseButtonEvent(at.X, at.Y, button, true, game, 0)

	return function()
		VirtualInputManager:SendMouseButtonEvent(at.X, at.Y, button, false, game, 0)
	end
end

local function sink()
	return Enum.ContextActionResult.Sink
end

local function heldInputs()
	local inputs = {
		Enum.UserInputType.MouseButton1,
		Enum.UserInputType.MouseButton2
	}
	if Engine.settings.holdSkills then
		for _, code in SKILL_KEYS do
			local used = false
			for _, name in Engine.settings.keys do
				used = used or keyCode(name) == code
			end
			if not used then
				table.insert(inputs, code)
			end
		end
	end

	return inputs
end

local function setHolding(value)
	if value == holding then
		return
	end

	holding = value
	if value then
		ContextActionService:BindActionAtPriority(HOLD_ACTION, sink, false, HOLD_PRIORITY, table.unpack(heldInputs()))
	else
		ContextActionService:UnbindAction(HOLD_ACTION)
	end
end

local function releaseHold()
	if os.clock() >= holdUntil - 0.005 then
		setHolding(false)
	end
end

function Engine.hold(seconds)
	if not Engine.settings.holdInputs or seconds <= 0 then
		return
	end

	local untilTime = os.clock() + seconds
	if untilTime > holdUntil then
		holdUntil = untilTime
		task.delay(seconds, releaseHold)
	end
	setHolding(true)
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

	local ok, release = pcall(press, code)
	if not ok then
		return false
	end
	task.delay(0.03, pcall, release)

	return true
end

-- presses the game's feint key for `seconds`, to cancel your own swing
function Engine.feint(seconds)
	local name = Rules.setting("Feint") or "MouseButton2"
	local button = MOUSE[name]
	local code = not button and keyCode(name)
	if not button and not code then
		return false
	end
	-- already held down, so the game feints by itself
	if button and UserInputService:IsMouseButtonPressed(Enum.UserInputType[name]) then
		return true
	end

	-- the input blocking would swallow a feint on the mouse
	setHolding(false)
	local ok, release
	if button then
		ok, release = pcall(pressMouse, button)
	else
		ok, release = pcall(press, code)
	end
	if not ok then
		return false
	end

	task.delay(seconds, function()
		pcall(release)
		if Engine.settings.holdInputs and os.clock() < holdUntil then
			setHolding(true)
		end
	end)

	return true
end

-- A parry sent right as your swing ends can still get there too soon. The game just ignores it then,
-- so it's sent again for as long as one could get there before the hit
local function keepParrying(hitAt)
	task.delay(PARRY_AGAIN, function()
		local character = LocalPlayer.Character
		local code = keyCode(Engine.settings.keys.Parry or "")
		if not code or not character or character:FindFirstChild("Blocking") then
			return
		end
		if os.clock() + Engine.ping() > hitAt then
			return
		end

		local ok, release = pcall(press, code)
		if ok then
			task.delay(0.03, pcall, release)
			keepParrying(hitAt)
		end
	end)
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

-- how long before the marker the key goes down
function Engine.early()
	local s = Engine.settings
	local early = s.lead + Engine.pingOffset()
	if s.pingMode == "Auto" then
		early = math.max(early, Engine.ping() + math.min(s.lead, PING_MARGIN))
	end

	return early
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

local HIT_BEFORE = 0.35
local HIT_AFTER = 0.2
local PLAYER_WIDTH = 2
local LEARN_FACING = 100
local LEARN_AMBIGUOUS = 3
local LUNGE = 20
local BLAME_SLACK = 6
local MIN_HIT = 0.1 -- nothing lands in a swing's first moments
local LATER_WINDOW = 6 -- how long an attack is watched for more hits
local STUN_BEFORE = 0.1
local STUN_SETTLE = 0.15
local END_SLACK = 0.1
local LATE_SLACK = 0.05
local MAX_AHEAD = 0.3
local MAX_SPEED = 150
local WALK = 40 -- faster than this is a dash or a fling, which won't last

local function wasHit(model, start)
	for _, at in ipairs(Tracker.damagedAt[model] or {}) do
		if at >= start - HIT_BEFORE and at <= start + HIT_AFTER then
			return true
		end
	end
	return false
end

local function facingMe(model, angle)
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
	return look.Unit:Dot(offset.Unit) >= math.cos(math.rad(angle or Engine.settings.facingAngle))
end

local function trackSpeed(track)
	local ok, speed = pcall(function()
		return track.Speed
	end)
	return (ok and speed and speed > 0.01) and speed or 1
end

-- an animation that ran out by itself wasn't cancelled
local function finished(w, now)
	local ok, length = pcall(function()
		return w.track.Length
	end)

	return ok and length ~= nil and length > 0 and w.seen + (now - w.seenAt) * w.rate >= length - END_SLACK
end

-- hurt around the start of a swing that then stopped, or hasn't had time to show it carried on.
-- Damage alone isn't enough: burns and other people's hits don't stop an attack
local function interrupted(w, now)
	for _, at in ipairs(Tracker.damagedAt[w.model] or {}) do
		if at >= w.start - STUN_BEFORE then
			if not w.track.IsPlaying and not finished(w, now) then
				return true
			end
			if at <= w.start + HIT_AFTER and now - at < STUN_SETTLE then
				return true
			end
		end
	end

	return false
end

local function ahead(part, seconds)
	local velocity = part.AssemblyLinearVelocity
	if not velocity or velocity.Magnitude > MAX_SPEED then
		return part.CFrame
	end

	return part.CFrame + velocity * seconds
end

-- how far away an attack with no hitbox can land from
-- how much wider than a player something is. A boss's swings reach further the bigger it is
local function bulk(model)
	local root = rootOf(model)
	local size = root and root.Size

	return size and math.max(size.X / PLAYER_WIDTH, 1) or 1
end

local function rangeOf(id, model)
	local s = Engine.settings
	local size = bulk(model)
	-- distances go by its middle
	local most = s.range + (size - 1) * PLAYER_WIDTH
	if Sources.groupOf(id) ~= Sources.SWINGS then
		return most
	end

	return math.min(most, math.max(s.swingReach * size, Reactions.swingReach(id)))
end

-- whether the hit gets to you, as things stand or carried forward to when it lands
local function reaches(model, hit, seconds, range)
	local mine = rootOf(LocalPlayer.Character)
	local theirs = rootOf(model)
	if not mine or not theirs then
		return false
	end

	for _, after in { 0, seconds } do
		local root = { CFrame = ahead(theirs, after) }
		local me = ahead(mine, after).Position
		if hit then
			if Reactions.inside(Reactions.hitCFrame(root, hit), hit, me, Engine.settings.hitboxPadding) then
				return true
			end
		elseif (me - root.CFrame.Position).Magnitude <= range then
			return true
		end
	end

	return false
end

local function canFire(w, marker, position, now)
	if interrupted(w, now) then
		return false, "stunned"
	end
	if UserInputService:GetFocusedTextBox() then
		return false, "typing"
	end
	if Engine.settings.facingOnly and not w.attempt.faced and not facingMe(w.model) then
		return false, "facing"
	end

	local hit = Engine.settings.useHitboxes and Reactions.hitNear(w.reaction, marker.t)
	local seconds = math.clamp((marker.t - position) / w.speed, 0, MAX_AHEAD)

	if not reaches(w.model, hit, seconds, rangeOf(w.attempt.id, w.model)) then
		return false, hit and "outside" or "left"
	end

	return true
end

-- gives your inputs back early when the press they were blocked for isn't coming
local function unhold(w)
	if w.held == w.next and holdUntil == w.holdTo then
		holdUntil = w.holdFrom
		releaseHold()
	end
end

-- whether to dodge because parry won't be back before this attack lands
local function dodgesInstead(w, marker, position, now)
	local character = LocalPlayer.Character
	local wait = Ready.cooldown(character, now)
	if not Engine.settings.dodgeOnCooldown or not wait or Ready.noDash(character) then
		return false
	end
	-- you're holding block yourself
	local key = keyCode(Engine.settings.keys.Parry or "")
	if key and UserInputService:IsKeyDown(key) then
		return false
	end

	return wait > (marker.t - position) / w.speed - w.latest
		and not Reactions.dodgeFails(w.attempt.id)
end

-- Your own swing is in the way. Feints it if it won't be over in time, and returns whether to
-- send the parry now
local function cancelsSwing(w, marker, position, now)
	if w.parryAt then
		return now >= w.parryAt
	end

	local left = (marker.t - position) / w.speed
	local ping = Engine.ping()
	local swingLeft = Ready.swingLeft(now)
	-- over by the time the parry gets there
	if swingLeft <= ping then
		w.parryAt = now

		return true
	end
	if not Engine.settings.feintToParry or swingLeft <= left - w.latest then
		return false
	end
	local wait = Ready.feintIn(LocalPlayer.Character, now, ping)
	if not wait or wait > left + 0.01 or not Engine.feint(wait - ping + FEINT_PRESS) then
		return false
	end
	w.parryAt = now + wait - ping + FEINT_GAP

	return false
end

-- Whether the parry you sent last is still up when this lands. At high ping the game takes a while to
-- show it, and pressing again would only start another one after it
local function covered(w, marker, position, now)
	local arrives = (lastFire.Parry or -math.huge) + Engine.ping()

	return now + (marker.t - position) / w.speed <= arrives + PARRY_TIME
end

-- returns whether that marker is done with. While a press could still count in time, one that
-- can't be made yet is tried again on the next frame
local function fire(w, marker, position, now)
	local attempt = w.attempt
	local action = marker.action
	local ok, reason = canFire(w, marker, position, now)
	if ok and action == "Dash" then
		reason = Ready.noDash(LocalPlayer.Character)
		ok = not reason
	end
	if ok and action == "Parry" and covered(w, marker, position, now) then
		attempt.reason = nil
		attempt.action = action
		attempt.pressedAt = lastFire.Parry

		return true
	end
	if ok and action == "Parry" then
		reason = Ready.busy(LocalPlayer.Character, now)
		ok = not reason
		if reason == "cooldown" and marker.action == "Parry" and dodgesInstead(w, marker, position, now) then
			action, ok = "Dash", true
		elseif reason == "swinging" then
			ok = cancelsSwing(w, marker, position, now)
		end
	end
	if not ok then
		attempt.reason = reason
		attempt.distance = distanceTo(w.model)
		if position < marker.t - w.latest * w.speed or w.parryAt and now < w.parryAt then
			return false
		end
		unhold(w)

		return true
	end

	if marker.later and not Reactions.tryLater(attempt.id, marker) then
		return true
	end

	local sent = Engine.send(action)
	attempt.reason = nil
	attempt.action = action
	attempt.pressedAt = lastFire[action]
	if sent and action == "Parry" then
		Engine.hold(Engine.settings.holdTime)
		Engine.expect(w)
		if w.parryAt then
			keepParrying(now + (marker.t - position) / w.speed)
		end
	end

	return true
end

-- A thrown attack lands when it gets to you, so that moves along with you
local function aim(w, position)
	local mine = rootOf(LocalPlayer.Character)
	local theirs = rootOf(w.model)
	if not mine or not theirs then
		return
	end

	local flight = w.reaction.flight
	-- it flies from where they let go of it
	if not w.from or position < flight.base then
		w.from = theirs.Position
	end
	local offset = mine.Position - w.from
	local distance = offset.Magnitude
	local velocity = mine.AssemblyLinearVelocity
	local away = 0
	if velocity and distance > 0.1 and velocity.Magnitude < WALK then
		away = velocity:Dot(offset) / distance
	end

	local left = flight.base + flight.per * distance - position
	-- running from it as fast as it flies would never end
	w.markers[1].t = position + left * w.speed / math.max(w.speed - flight.per * away, w.speed / 4)
end

local function advance(w, now)
	local s = Engine.settings
	if not s.enabled or not w.model.Parent or now > w.deadline or now - w.start > 15 then
		return true
	end

	local track = w.track
	local playing = track.IsPlaying
	if playing then
		w.seen, w.seenAt, w.rate = track.TimePosition, now, track.Speed
	elseif s.cancelOnFeint and now - w.start > 0.05 and not finished(w, now) then
		unhold(w)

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

	if w.thrown then
		aim(w, position)
	end

	local lead = w.early * w.speed
	-- press on the closest frame rather than always the one after
	local slack = w.frame * w.speed / 2
	local marker = w.markers[w.next]
	if marker and marker.action == "Parry" and s.holdInputs and w.held ~= w.next then
		local wait = (marker.t - lead - position) / w.speed
		if wait <= HOLD_EARLY and canFire(w, marker, position, now) then
			w.held = w.next
			w.holdFrom = holdUntil
			Engine.hold(math.max(wait, 0) + s.holdTime)
			w.holdTo = holdUntil
		end
	end
	while marker and position + slack >= marker.t - lead do
		if position > marker.t + LATE_SLACK * w.speed then
			unhold(w)
			w.attempt.reason = "late"
		elseif not fire(w, marker, position, now) then
			break
		end
		w.next += 1
		marker = w.markers[w.next]
	end

	return marker == nil
end

local function step(dt)
	local now = os.clock()
	for i = #watching, 1, -1 do
		local w = watching[i]
		w.frame = math.min(dt or 0, 0.05)

		-- one that breaks is dropped, so it can't stop the rest being parried
		local ok, done = pcall(advance, w, now)
		if not ok then
			warn("[w_w] auto react:", done)
		end
		if not ok or done then
			table.remove(watching, i)
		end
	end

	if #watching == 0 then
		watchTrove:Set("step", nil)
	end
end

local function watch(model, track, r, elapsed, attempt)
	local early = Engine.early()
	local thrown = r.learned and r.flight ~= nil
	local markers = table.clone(r.markers)
	if thrown then
		markers = { table.clone(r.markers[1]) }
	end
	for _, marker in not thrown and r.later or {} do
		table.insert(markers, marker)
	end
	table.sort(markers, function(a, b)
		return a.t < b.t
	end)
	local speed = elapsed and 1 or trackSpeed(track)
	local now = os.clock()
	local w = {
		model = model,
		track = track,
		reaction = r,
		attempt = attempt,
		markers = markers,
		single = #r.markers == 1,
		thrown = thrown,
		elapsed = elapsed,
		next = 1,
		start = now,
		at = now,
		speed = speed,
		position = track.TimePosition,
		seen = track.TimePosition,
		seenAt = now,
		rate = track.Speed,
		frame = 0,
		early = early,
		latest = math.min(early, Engine.ping()),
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
		local window = Engine.settings.learnWindow
		-- a slow attack with a known marker is given until just after it
		if p.lastAt then
			window = math.max(window, p.lastAt + 0.4)
		end
		local over = now - p.start > window
		if p.past then
			over = not p.track.IsPlaying or now - p.start > LATER_WINDOW
		end
		if over or not p.model.Parent then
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

	-- the game's own timing beats a guess, or a learned marker you've switched off
	local ownMarkers = #r.markers > 0
		and Reactions.confirmed(r)
		and not r.suggested
		and (Engine.settings.useLearned or not r.learned)
	local ownHits = r.hits ~= nil and #r.hits > 0
	if ownMarkers and ownHits then
		return r
	end

	return {
		name = fromGame.name,
		game = true,
		breaksParry = fromGame.breaksParry,
		realTime = not ownMarkers,
		learned = ownMarkers and r.learned,
		agree = ownMarkers and r.agree,
		landed = ownMarkers and r.landed,
		later = ownMarkers and r.later or nil,
		suggested = ownMarkers and r.suggested,
		markers = ownMarkers and r.markers or fromGame.markers,
		hits = ownHits and r.hits or fromGame.hits
	}
end

local function elapsedIn(track, r)
	return r and r.realTime and track.TimePosition / trackSpeed(track) or nil
end

local function showHitbox(model, track, id, r, mine)
	local shown = r and r.hits and #r.hits > 0 and r or GameMoves.reaction(id)
	if not HitboxView.enabled or not shown or not shown.hits then
		return
	end

	local elapsed = elapsedIn(track, shown)
	HitboxView.follow(model, track, shown, Engine.settings.hitboxPadding, elapsed, mine)
end

-- what rules an attack out wherever anyone is standing
local function ruledOut(id, r)
	local s = Engine.settings
	if Reactions.isIgnored(id) then
		return "ignored"
	elseif not Sources.allowed(id, s.sources) and not Reactions.byHand(id) and not Reactions.proven(id) then
		return "group"
	elseif not r or #r.markers == 0 then
		return "none"
	elseif r.learned and not s.useLearned then
		return "learnedOff"
	elseif not Reactions.confirmed(r) then
		return "unsure"
	elseif r.suggested and not s.useSuggested then
		return "guessOff"
	end

	return nil
end

local function onOwnPlayed(model, track, id)
	if Sources.isParry(id) then
		parrySeen = true
		parryAt = os.clock()
	elseif Sources.groupOf(id) == Sources.SWINGS then
		Ready.swung(track, model)
	end

	if HitboxView.enabled and HitboxView.mine then
		showHitbox(model, track, id, Engine.reactionFor(id), true)
	end
end

local function onPlayed(model, track, rawId)
	local s = Engine.settings
	if not s.enabled and not s.learn and not HitboxView.enabled then
		return
	end
	local id = Reactions.cleanId(rawId)
	if not id then
		return
	end
	if model == LocalPlayer.Character then
		onOwnPlayed(model, track, id)

		return
	end
	if Allies.skipsReact(model) or (s.skipOwn and Side.same(model)) then
		return
	end

	local ignored = Reactions.isIgnored(id)
	if Sources.breaksParry(id) then
		Reactions.neverParry(id)
	end
	local r = Engine.reactionFor(id)
	local distance = distanceTo(model)
	if not ignored and distance <= HitboxView.range then
		showHitbox(model, track, id, r, false)
	end

	local reach = s.useHitboxes and Reactions.reach(r, s.hitboxPadding) or 0
	local limit = math.max(rangeOf(id, model), reach)
	if Engine.paused or distance > limit + LUNGE or not (s.enabled or s.learn) then
		return
	end
	if not Rules.canHit(model, LocalPlayer.Character) then
		return
	end

	local now = os.clock()
	-- they can still close in, so learning goes by Range and checks again at the hit
	local near = distance <= math.max(s.range, limit)
	local faced = facingMe(model)
	local hurt = wasHit(model, now)
	local reason = ruledOut(id, r)
	local watched = s.enabled and not reason
	-- where they stand can change before the press, so it gets checked again then
	if not reason then
		reason = (distance > limit and "far") or (s.facingOnly and not faced and "facing") or nil
	end
	local attempt = {
		id = id,
		model = model,
		track = track,
		start = now,
		reason = reason,
		faced = faced,
		learn = s.learn and near and not track.Looped and not hurt and reason ~= "group" and not ignored,
		fix = s.enabled
			and s.fixMarkers
			and near
			and not track.Looped
			and not hurt
			and r ~= nil
			and #r.markers > 0
			and not ignored,
		explain = s.enabled and s.explain and not track.Looped and (r ~= nil or Sources.isAttack(id)),
		distance = distance,
		startDistance = distance,
		range = limit,
		group = Sources.groupOf(id),
		agree = r and r.agree or 0,
		breaksParry = Sources.breaksParry(id) or r ~= nil and r.breaksParry,
		markerAt = r and (r.flight and Reactions.flightTime(r, distance) or r.markers[1] and r.markers[1].t),
		lastAt = r
			and (
				r.flight and Reactions.flightTime(r, distance + LUNGE)
				or r.markers[#r.markers] and r.markers[#r.markers].t
			),
		-- its time says where the track is only when that isn't real time
		follows = r ~= nil and not r.realTime
	}
	if attempt.learn or attempt.fix or attempt.explain then
		prune(now)
		table.insert(pending, attempt)
	end

	if watched then
		watch(model, track, r, elapsedIn(track, r), attempt)
	end
end

local function playingAt(track)
	local ok, position, length = pcall(function()
		return track.TimePosition, track.Length
	end)
	if not ok or not track.IsPlaying or position <= 0.02 then
		return nil
	end
	if length > 0 and position > length + 0.05 then
		return nil
	end

	return position
end

local function attackers(now, anyFacing)
	local found = {}
	local strays = {}
	for _, p in ipairs(pending) do
		if now - p.start > 0.05 and (p.past or p.reason == "stunned" or p.pressedAt or not wasHit(p.model, p.start)) then
			local distance = distanceTo(p.model)
			local facing = anyFacing or facingMe(p.model, LEARN_FACING)
			local position = distance <= p.range + BLAME_SLACK and facing and playingAt(p.track)
			-- a hit this early in a swing belongs to something else
			if position and (position < MIN_HIT or p.past and position <= p.past) then
				position = nil
			end
			if position and Reactions.isStray(p.id, position) then
				table.insert(strays, { id = p.id, position = position, distance = distance })
			elseif position then
				table.insert(found, { pending = p, distance = distance, position = position })
			end
		end
	end

	return found, strays
end

local function closest(candidates)
	local best
	for _, c in ipairs(candidates) do
		if
			not best
			or c.distance < best.distance - 2
			or (math.abs(c.distance - best.distance) <= 2 and c.pending.start > best.pending.start)
		then
			best = c
		end
	end
	if not best then
		return nil
	end

	for _, c in ipairs(candidates) do
		if c.pending.model ~= best.pending.model and c.distance - best.distance < LEARN_AMBIGUOUS then
			return nil
		end
	end

	return best
end

local function rounded(distance)
	return distance and distance < math.huge and math.floor(distance + 0.5) or nil
end

local function record(attempt, kind, position, waited)
	Reactions.record(attempt.id, {
		kind = kind,
		t = position,
		ms = waited and math.floor(waited * 1000 + 0.5) or nil,
		dist = rounded(attempt.startDistance),
		near = rounded(distanceTo(attempt.model)),
		ping = math.floor(Engine.ping() * 1000 + 0.5),
		why = not waited and attempt.reason or nil,
		dash = waited and attempt.action == "Dash" or nil,
	})
end

-- an attack that has only begun is likelier than one you already parried
local function withoutPast(candidates)
	local fresh = {}
	for _, c in ipairs(candidates) do
		if not c.pending.past then
			table.insert(fresh, c)
		end
	end

	return #fresh > 0 and fresh or candidates
end

-- its hit was parried, so what comes next is another one of the same attack
local function passed(p)
	local position = playingAt(p.track)
	if not position or not p.follows then
		table.remove(pending, table.find(pending, p))
		return
	end
	p.past = position
	p.pressedAt, p.reason, p.action = nil, nil, nil
end

local function learnLater(p, position)
	local s = Engine.settings
	if p.learn and s.learn or p.fix and s.fixMarkers then
		local r = Reactions.addLater(p.id, position)
		if r then
			Engine.Learned:Fire(p.id, r)
		end
	end
end

-- an attack that parries never stop is dashed from now on
local function giveUpParry(id)
	-- until the game's animations are known, it could be a normal swing
	return Sources.groupOf(id) ~= nil and not Sources.isSwing(id) and Reactions.giveUpParry(id)
end

local function dashUnparryable()
	for id in table.clone(Reactions.data) do
		if Sources.breaksParry(id) then
			Reactions.neverParry(id)
		else
			giveUpParry(id)
		end
	end
end

local function onDamaged()
	local now = os.clock()
	prune(now)

	local facing, strays = attackers(now, false)
	if #facing == 0 then
		for _, stray in ipairs(strays) do
			Reactions.noteStray(stray.id, stray.position, stray.distance)
		end
	end
	local best = closest(withoutPast(facing))
	local canLearn = best ~= nil
	if #facing == 0 and Engine.settings.explain then
		best = closest(withoutPast((attackers(now, true))))
	end
	if not best then
		return
	end

	local p = best.pending
	if p.past and canLearn then
		learnLater(p, best.position)
	end
	if p.past and not p.pressedAt and not p.reason then
		p.past = best.position
		return
	end
	table.remove(pending, table.find(pending, p))
	record(p, "hit", best.position, p.pressedAt and now - p.pressedAt)
	if p.reason == "left" and canLearn and p.group == Sources.SWINGS then
		Reactions.noteReach(p.id, best.distance)
	end
	local moved
	local learn = p.learn and Engine.settings.learn
	local fix = p.fix and Engine.settings.fixMarkers
	if p.pressedAt and p.action == "Dash" and canLearn then
		Reactions.dashHit(p.id)
	end
	if (learn or fix) and canLearn and p.reason ~= "stunned" and not p.past then
		local r
		local action = p.breaksParry and "Dash" or Engine.settings.learnAction
		r, moved = Reactions.addSample(p.id, best.position, action, fix)
		if learn and not moved then
			Engine.Learned:Fire(p.id, r)
		end
	end

	if (learn or fix) and canLearn and p.action == "Parry" and giveUpParry(p.id) then
		Engine.lastMiss = p.id
		Engine.Switched:Fire(p.id)

		return
	end

	if moved then
		Engine.lastMiss = p.id
		Engine.Fixed:Fire(p.id, moved)

		return
	end

	if p.explain and Engine.settings.enabled and Engine.settings.explain then
		Engine.lastMiss = p.id
		Engine.Missed:Fire(p.id, Misses.explain(p, now, best.position, {
			ping = Engine.ping(),
			parrySeen = parrySeen,
			parryAt = parryAt
		}))
	end
end

local VERDICT_WINDOW = 0.9

-- remembers a parry press until the game says how it went
function Engine.expect(w)
	table.insert(presses, {
		attempt = w.attempt,
		at = w.attempt.pressedAt,
		early = w.early,
		marker = w.markers[w.next].t,
		single = w.single and not w.markers[w.next].later,
		later = w.markers[w.next].later and w.markers[w.next],
		position = playingAt(w.track),
		speed = trackSpeed(w.track),
	})
end

-- a result shows up about `early` after the press it answers
local function answered(now)
	while presses[1] and now - presses[1].at > VERDICT_WINDOW do
		table.remove(presses, 1)
	end

	local best, gap
	for i, press in ipairs(presses) do
		local off = math.abs(now - press.at - press.early)
		if not gap or off < gap then
			best, gap = i, off
		end
	end

	return best and table.remove(presses, best)
end

function Engine.judged(kind)
	local now = os.clock()
	local press = answered(now)
	if not press then
		-- you parried this one yourself
		local best = kind == "parried" and closest(withoutPast((attackers(now, false))))
		if best and best.pending.past then
			learnLater(best.pending, best.position)
			best.pending.past = best.position
		end

		return
	end

	local attempt = press.attempt
	if press.later and kind ~= "auto" then
		Reactions.metLater(attempt.id, press.later)
	end
	-- this attack has been dealt with, so damage taken after it isn't its fault, unless it hits again
	local index = (press.single or press.later) and table.find(pending, attempt)
	if index and kind == "parried" then
		passed(attempt)
	elseif index then
		table.remove(pending, index)
	end
	if kind == "auto" then
		return
	end

	-- someone else's attack, or this one's follow-up, could be the one that reached you
	for _, candidate in ipairs((attackers(now, false))) do
		local other = candidate.pending
		local separate = not other.past and (other.model ~= attempt.model or other.start > press.at)
		if separate and (Sources.isAttack(other.id) or Engine.reactionFor(other.id)) then
			return
		end
	end

	local s = Engine.settings
	-- a parried attacker's animation can be cut off, so fall back to where it would have been
	local position = playingAt(attempt.track)
		or press.position and press.position + (now - press.at) * press.speed
	local learns = press.single
		and position ~= nil
		and ((attempt.learn and s.learn) or (attempt.fix and s.fixMarkers))
	local waited = now - press.at
	-- the parry would have been over by then, so it was for something else
	if kind == "parried" and waited > math.max(press.early, Engine.ping() + PARRY_TIME) + PING_MARGIN then
		return
	end
	record(attempt, kind, position, waited)

	if kind == "parried" then
		if learns then
			Reactions.confirm(attempt.id, position)
		end

		return
	end

	local early = waited > math.max(press.early, Engine.ping() + PARRY_TIME)
	local moved
	if early and learns then
		local _
		_, moved = Reactions.addBlock(attempt.id, position, press.marker, attempt.action, attempt.fix and s.fixMarkers)
	end

	local through = kind == "blocked"
		and learns
		and attempt.action == "Parry"
		and attempt.track.IsPlaying
		and LocalPlayer.Character
		and LocalPlayer.Character:FindFirstChild("Parry") ~= nil
	if through and Reactions.wentThrough(attempt.id) or learns and giveUpParry(attempt.id) then
		Engine.lastMiss = attempt.id
		Engine.Switched:Fire(attempt.id)
	elseif moved then
		moved.blocked = true
		Engine.lastMiss = attempt.id
		Engine.Fixed:Fire(attempt.id, moved)
	elseif attempt.explain and s.explain then
		Engine.lastMiss = attempt.id
		Engine.Missed:Fire(attempt.id, Misses.blocked(waited, early, {
			ping = Engine.ping(),
			parrySeen = parrySeen,
			parryAt = parryAt,
			pressedAt = press.at
		}), "Blocked ")
	end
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

	Ready.watch(charTrove, character)

	local last = humanoid.Health
	charTrove:Connect(humanoid.HealthChanged, function(health)
		local s = Engine.settings
		if health < last - 0.01 and (s.learn or (s.enabled and (s.explain or s.fixMarkers))) then
			onDamaged()
		end
		last = health
	end)
end

function Engine.start(trove)
	Reactions.load()
	GameMoves.load()
	Sources.load()
	Rules.load()
	dashUnparryable()

	watchTrove = trove:Extend()
	trove:Connect(Tracker.Played, onPlayed)
	trove:Connect(Verdict.Reached, Engine.judged)
	Verdict.start(trove)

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
		holdUntil = 0
		table.clear(presses)
		setHolding(false)
		HitboxView.clear()
		table.clear(pending)
		table.clear(watching)
	end)
end

return Engine
