local Services = require("Util/Services")
local Config = require("Config")
local Signal = require("Packages/Signal")
local Allies = require("Util/Allies")
local Tracker = require("Features/AnimationLogger/Tracker")
local Reactions = require("Features/AutoReact/Reactions")
local HitboxView = require("Features/AutoReact/HitboxView")
local GameMoves = require("Features/AutoReact/GameMoves")
local Sources = require("Features/AutoReact/Sources")
local Misses = require("Features/AutoReact/Misses")
local Verdict = require("Features/AutoReact/Verdict")

local Players = Services.Players
local RunService = Services.RunService
local Stats = Services.Stats
local ContextActionService = Services.ContextActionService
local VirtualInputManager = Services.VirtualInputManager
local LocalPlayer = Players.LocalPlayer

local Engine = {
	settings = {
		enabled = false,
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
		holdInputs = true,
		holdSkills = false,
		holdTime = Config.AutoReact.HoldTime,
		keys = table.clone(Config.AutoReact.Keys),
	},
	Learned = Signal.new(),
	Fixed = Signal.new(),
	Missed = Signal.new(),
	lastMiss = nil,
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
local HOLD_EARLY = 0.2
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
local pressed = nil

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

	pcall(press, code)
	task.delay(0.03, pcall, release, code)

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
local LEARN_FACING = 100
local LEARN_AMBIGUOUS = 3
local LUNGE = 20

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

local function canFire(w, marker)
	if wasHit(w.model, w.start) then
		return false, "stunned"
	end

	local hit = Engine.settings.useHitboxes and Reactions.hitNear(w.reaction, marker.t)
	if hit then
		return insideHitbox(w.model, hit), "outside"
	end

	return distanceTo(w.model) <= Engine.settings.range, "left"
end

local function fire(w, marker)
	local attempt = w.attempt
	local ok, reason = canFire(w, marker)
	if not ok then
		attempt.reason = reason
		attempt.distance = distanceTo(w.model)

		return
	end

	local sent = Engine.send(marker.action)
	attempt.reason = nil
	attempt.action = marker.action
	attempt.pressedAt = lastFire[marker.action]
	if sent and marker.action == "Parry" then
		Engine.hold(Engine.settings.holdTime)
		Engine.expect(w)
	end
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
	if marker and marker.action == "Parry" and s.holdInputs and w.held ~= w.next then
		local wait = (marker.t - lead - position) / w.speed
		if wait <= HOLD_EARLY and canFire(w, marker) then
			w.held = w.next
			Engine.hold(math.max(wait, 0) + s.holdTime)
		end
	end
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

local function watch(model, track, r, elapsed, attempt)
	local markers = table.clone(r.markers)
	local speed = elapsed and 1 or trackSpeed(track)
	local now = os.clock()
	local w = {
		model = model,
		track = track,
		reaction = r,
		attempt = attempt,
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

	local ownMarkers = #r.markers > 0 and Reactions.confirmed(r)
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

local function whyNot(id, r, model, near)
	local s = Engine.settings
	if Reactions.isIgnored(id) then
		return "ignored"
	elseif not near then
		return "far"
	elseif wasHit(model, os.clock()) then
		return "stunned"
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
	elseif s.facingOnly and not facingMe(model) then
		return "facing"
	end

	return nil
end

local function onOwnPlayed(model, track, id)
	if Sources.isParry(id) then
		parrySeen = true
		parryAt = os.clock()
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
	if Allies.skipsReact(model) then
		return
	end

	local ignored = Reactions.isIgnored(id)
	local r = Engine.reactionFor(id)
	local distance = distanceTo(model)
	if not ignored and distance <= HitboxView.range then
		showHitbox(model, track, id, r, false)
	end

	local reach = s.useHitboxes and Reactions.reach(r, s.hitboxPadding) or 0
	local limit = math.max(s.range, reach)
	if distance > limit + LUNGE or not (s.enabled or s.learn) then
		return
	end

	local now = os.clock()
	local near = distance <= limit
	local reason = whyNot(id, r, model, near)
	local attempt = {
		id = id,
		model = model,
		track = track,
		start = now,
		reason = reason,
		learn = s.learn and near and not track.Looped and reason ~= "stunned" and reason ~= "group" and not ignored,
		fix = s.enabled and s.fixMarkers and near and not track.Looped and r ~= nil and #r.markers > 0 and not ignored,
		explain = s.enabled and s.explain and not track.Looped and (r ~= nil or Sources.isAttack(id)),
		distance = distance,
		startDistance = distance,
		range = limit,
		group = Sources.groupOf(id),
		agree = r and r.agree or 0,
		breaksParry = r and r.breaksParry,
		markerAt = r and r.markers[1] and r.markers[1].t
	}
	if attempt.learn or attempt.fix or attempt.explain then
		prune(now)
		table.insert(pending, attempt)
	end

	if s.enabled and not reason then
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
		if now - p.start > 0.05 and (p.reason == "stunned" or not wasHit(p.model, p.start)) then
			local distance = distanceTo(p.model)
			local facing = anyFacing or facingMe(p.model, LEARN_FACING)
			local position = distance <= math.max(Engine.settings.range, p.range) + 6 and facing and playingAt(p.track)
			if position and Reactions.isStray(p.id, position) then
				table.insert(strays, p.id)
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

local function record(attempt, kind, position, waited)
	Reactions.record(attempt.id, {
		kind = kind,
		t = position,
		ms = waited and math.floor(waited * 1000 + 0.5) or nil,
		dist = attempt.startDistance and attempt.startDistance < math.huge and math.floor(attempt.startDistance + 0.5) or nil,
		ping = math.floor(Engine.ping() * 1000 + 0.5),
		why = not waited and attempt.reason or nil,
	})
end

local function onDamaged()
	local now = os.clock()
	prune(now)

	local facing, strays = attackers(now, false)
	if #facing == 0 then
		for _, id in ipairs(strays) do
			Reactions.noteStray(id)
		end
	end
	local best = closest(facing)
	local canLearn = best ~= nil
	if #facing == 0 and Engine.settings.explain then
		best = closest(attackers(now, true))
	end
	if not best then
		return
	end

	local p = best.pending
	table.remove(pending, table.find(pending, p))
	record(p, "hit", best.position, p.pressedAt and now - p.pressedAt)
	local moved
	local learn = p.learn and Engine.settings.learn
	local fix = p.fix and Engine.settings.fixMarkers
	if (learn or fix) and canLearn and p.reason ~= "stunned" then
		local r
		local action = p.breaksParry and "Dash" or Engine.settings.learnAction
		r, moved = Reactions.addSample(p.id, best.position, action, fix)
		if learn and not moved then
			Engine.Learned:Fire(p.id, r)
		end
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
local BLOCK_LATE = 0.08

-- remembers a parry press until the game says how it went
function Engine.expect(w)
	pressed = {
		attempt = w.attempt,
		at = w.attempt.pressedAt,
		early = w.early,
		marker = w.markers[w.next].t,
		single = #w.markers == 1,
		position = playingAt(w.track),
		speed = trackSpeed(w.track),
	}
end

function Engine.judged(kind)
	local press = pressed
	local now = os.clock()
	if not press or now - press.at > VERDICT_WINDOW then
		return
	end
	pressed = nil

	local attempt = press.attempt
	-- this attack has been dealt with, so damage taken after it isn't its fault
	local index = press.single and table.find(pending, attempt)
	if index then
		table.remove(pending, index)
	end
	if kind == "auto" then
		return
	end

	-- someone else's attack could be the one that reached you
	for _, candidate in ipairs((attackers(now, false))) do
		local other = candidate.pending
		if other.model ~= attempt.model and (Sources.isAttack(other.id) or Engine.reactionFor(other.id)) then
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
	record(attempt, kind, position, waited)

	if kind == "parried" then
		if learns then
			Reactions.confirm(attempt.id, position)
		end

		return
	end

	local early = waited > press.early + BLOCK_LATE
	local moved
	if early and learns then
		local _
		_, moved = Reactions.addBlock(attempt.id, position, press.marker, attempt.action, attempt.fix and s.fixMarkers)
	end

	if moved then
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
		pressed = nil
		setHolding(false)
		HitboxView.clear()
		table.clear(pending)
		table.clear(watching)
	end)
end

return Engine
