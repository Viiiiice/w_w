local Config = require("Config")
local Storage = require("Util/Storage")
local Signal = require("Packages/Signal")

local Reactions = {
	ACTIONS = { "Parry", "Dash" },
	KINDS = { "Set by hand", "Learned", "Motion guesses", "Ignored" },
	data = {},
	hitsNeeded = Config.AutoReact.HitsNeeded,
	Changed = Signal.new(),
}

local function path(id)
	return string.format("%s/%d.json", Config.AutoReact.Folder, id or Storage.gameKey())
end

local function cleanId(raw)
	return raw and tostring(raw):match("%d+")
end

Reactions.cleanId = cleanId

local MOVE_EARLIER = 0.02
local MOVE_LATER = 0.08
local STRAYS_TO_FORGET = 3
local MAX_HISTORY = 8
local PARRIES_TO_AGREE = 2
local BLOCKS_TO_DASH = 2
local FAILS_TO_DASH = 3
-- how long after a press, on top of your ping, its parry is certain to be up
local UP_FROM = 0.03
local UP_TO = 0.18
-- hits of one attack closer together than this share a parry
local LATER_GAP = 0.25
local UNMET_TO_DROP = 3
-- Something thrown lands later the further away you are. Results that sit this close to one line,
-- from distances this far apart, show that. Of 312 saved attacks only the temari's Play Ball did
local MAX_POINTS = 12
local FLIGHT_POINTS = 4
local FLIGHT_SPREAD = 8
local FLIGHT_TIME = 0.15
local FLIGHT_OFF = 0.03
local FLIGHT_LOST = 0.08
-- seconds for each stud
local FLIGHT_FASTEST = 0.01
local FLIGHT_SLOWEST = 0.1
local OUTCOMES = { parried = "Parried", blocked = "Blocked", hit = "Hit" }
local NOT_PRESSED = {
	ignored = "set to Ignore",
	far = "out of range",
	left = "too far away",
	outside = "outside its hitbox",
	stunned = "they had just been hit",
	group = "not ticked in React to",
	none = "no marker",
	unsure = "still learning",
	learnedOff = "learned reactions off",
	guessOff = "motion guesses off",
	facing = "not facing you",
	typing = "you were typing",
	late = "noticed too late",
	skill = "you were using a skill",
	swinging = "you were mid swing",
	cooldown = "parry was on cooldown",
	stun = "you were stunned",
	disabled = "you couldn't act",
}

local function sortMarkers(r)
	table.sort(r.markers, function(a, b)
		return a.t < b.t
	end)
end

local function estimate(samples)
	local spread = Config.AutoReact.SampleSpread
	local bestT, bestCount = nil, 0
	for _, s in ipairs(samples) do
		local group = {}
		for _, other in ipairs(samples) do
			if math.abs(other - s) <= spread then
				table.insert(group, other)
			end
		end
		table.sort(group)
		local t = group[math.ceil(#group / 2)]
		if #group > bestCount or (#group == bestCount and t < bestT) then
			bestT, bestCount = t, #group
		end
	end

	return bestT, bestCount
end

Reactions.estimate = estimate

-- the line through all points but `skip`, or nil when they don't sit on one
local function flightLine(points, skip)
	local count, sumNear, sumT = 0, 0, 0
	local near, far, first, last = math.huge, -math.huge, math.huge, -math.huge
	for i, p in ipairs(points) do
		if i ~= skip then
			count += 1
			sumNear += p.near
			sumT += p.t
			near, far = math.min(near, p.near), math.max(far, p.near)
			first, last = math.min(first, p.t), math.max(last, p.t)
		end
	end
	if count < FLIGHT_POINTS or far - near < FLIGHT_SPREAD or last - first < FLIGHT_TIME then
		return nil
	end

	local meanNear, meanT = sumNear / count, sumT / count
	local square, cross = 0, 0
	for i, p in ipairs(points) do
		if i ~= skip then
			square += (p.near - meanNear) ^ 2
			cross += (p.near - meanNear) * (p.t - meanT)
		end
	end
	local per = cross / square
	local base = meanT - per * meanNear
	if per < FLIGHT_FASTEST or per > FLIGHT_SLOWEST or base < 0 then
		return nil
	end
	for i, p in ipairs(points) do
		if i ~= skip and math.abs(base + per * p.near - p.t) > FLIGHT_OFF then
			return nil
		end
	end

	return { base = base, per = per }
end

local function findFlight(points)
	local line = flightLine(points)
	if line or #points <= FLIGHT_POINTS then
		return line
	end
	-- one of them can have been somebody else's hit
	for skip = 1, #points do
		line = flightLine(points, skip)
		if line then
			return line
		end
	end

	return nil
end

local function updateFlight(r)
	local points = r.points or {}
	local line = r.learned and findFlight(points)
	if line then
		r.flight = line
	elseif r.flight then
		local fits = 0
		for _, p in ipairs(points) do
			if math.abs(r.flight.base + r.flight.per * p.near - p.t) <= FLIGHT_LOST then
				fits += 1
			end
		end
		if not r.learned or fits < #points / 2 then
			r.flight = nil
		end
	end
end

-- when and how far away an attack landed
local function notePoint(r, t, near)
	if not t or t <= 0 or not near then
		return
	end

	r.points = r.points or {}
	table.insert(r.points, { t = t, near = near })
	if #r.points > MAX_POINTS then
		table.remove(r.points, 1)
	end
	updateFlight(r)
end

-- the time a thrown attack lands on someone `distance` studs away
function Reactions.flightTime(r, distance)
	return r.flight.base + r.flight.per * distance
end

local function relearn(r)
	local t, agree = estimate(r.samples)
	if not t then
		return
	end

	local action = r.markers[1] and r.markers[1].action
	r.markers = { { t = t, action = action or "Parry" } }
	r.agree = agree
end

-- A parry proves when an attack lands. Damage from well before then was something else, and a
-- marker that auto fix moved earlier because of it goes back
local function trustParry(r)
	local landed = r.landed
	if not landed or #r.markers ~= 1 then
		return
	end
	for i = #r.samples, 1, -1 do
		if r.samples[i] < landed - Config.AutoReact.SampleSpread then
			table.remove(r.samples, i)
		end
	end
	local marker = r.markers[1]
	if marker.from and marker.t < landed - MOVE_EARLIER then
		marker.t = landed
	end
end

-- When most saved parries agree on where an attack lands: that time and how many agree
local function agreedParry(r)
	local parries = {}
	for _, e in ipairs(r.history or {}) do
		if e.kind == "parried" and not e.old and e.t and e.t > 0 then
			table.insert(parries, e.t)
		end
	end
	local t, agree = estimate(parries)
	if agree < PARRIES_TO_AGREE then
		return nil
	end

	return t, parries
end

-- For when an attack's timing starts over: the results still show, but no longer count
local function retire(history)
	for _, e in ipairs(history or {}) do
		e.old = true
	end
end

-- One odd parry used to wipe out the ones that agreed, which left an attack at the wrong time
local function repairLanded(r)
	local spread = Config.AutoReact.SampleSpread
	local t, parries = agreedParry(r)
	if not t or not r.landed then
		return
	end

	local marker = #r.markers == 1 and r.markers[1]
	if r.learned and math.abs(r.landed - t) > spread then
		r.samples = {}
		for _, parry in ipairs(parries) do
			if math.abs(parry - t) <= spread then
				table.insert(r.samples, parry)
			end
		end
	elseif not r.learned and marker and marker.from and math.abs(marker.t - r.landed) < 0.001 then
		marker.t = t
	end
	r.landed = t
end

local function cleanHistory(list)
	local kept = {}
	for _, e in ipairs(type(list) == "table" and list or {}) do
		if type(e) == "table" and OUTCOMES[e.kind] then
			table.insert(kept, {
				kind = e.kind,
				t = tonumber(e.t),
				ms = tonumber(e.ms),
				dist = tonumber(e.dist),
				near = tonumber(e.near),
				ping = tonumber(e.ping),
				why = NOT_PRESSED[e.why] and e.why or nil,
				old = e.old == true or nil,
				dash = e.dash == true or nil,
			})
		end
	end

	return #kept > 0 and kept or nil
end

-- an attack's hits after its first, each learned like the first one was
local function cleanLater(list)
	local kept = {}
	for _, m in ipairs(type(list) == "table" and list or {}) do
		local t = type(m) == "table" and tonumber(m.t)
		if t then
			table.insert(kept, { t = t, action = "Parry", later = true, unmet = tonumber(m.unmet) })
		end
	end

	return #kept > 0 and kept or nil
end

local function cleanPoints(list)
	local kept = {}
	for _, p in ipairs(type(list) == "table" and list or {}) do
		local t, near = type(p) == "table" and tonumber(p.t), type(p) == "table" and tonumber(p.near)
		if t and near and t > 0 then
			table.insert(kept, { t = t, near = near })
		end
	end

	return #kept > 0 and kept or nil
end

local function migrate(r)
	r.later = cleanLater(r.later)
	r.laterSamples = nil
	r.history = cleanHistory(r.history)
	r.points = cleanPoints(r.points or r.history)
	local flight = type(r.flight) == "table" and r.flight
	local base, per = flight and tonumber(flight.base), flight and tonumber(flight.per)
	r.flight = base and per and { base = base, per = per } or nil
	r.samples = r.samples or {}
	for i, s in ipairs(r.samples) do
		r.samples[i] = tonumber(s) or 0
	end
	r.markers = r.markers or {}
	if #r.markers == 0 and r.action and r.hit then
		table.insert(r.markers, { t = r.hit, action = r.action })
	end
	r.action, r.hit, r.manualHit = nil, nil, nil
	r.landed = tonumber(r.landed)
	r.strays = tonumber(r.strays)
	r.reach = tonumber(r.reach)
	r.farHit = tonumber(r.farHit)
	r.through = tonumber(r.through)
	for _, m in ipairs(r.markers) do
		m.t = tonumber(m.t) or 0
		if not table.find(Reactions.ACTIONS, m.action) then
			m.action = "Parry"
		end
		m.hold = nil
	end
	sortMarkers(r)
	repairLanded(r)
	trustParry(r)
	if r.learned then
		relearn(r)
		r.suggested = nil
	else
		r.agree = nil
	end
	if type(r.swing) == "table" then
		for i = 1, 3 do
			r.swing[i] = tonumber(r.swing[i]) or 0
		end
	else
		r.swing = nil
	end
	updateFlight(r)
	if #r.markers == 0 then
		r.suggested = nil
	end
	if r.suggested then
		r.guess = tonumber(r.guess) or r.markers[1].t
	end
	return r
end

function Reactions.load()
	table.clear(Reactions.data)

	for id, r in pairs(Storage.readJson(path(), path(game.PlaceId)) or {}) do
		if type(r) == "table" then
			Reactions.data[tostring(id)] = migrate(r)
		end
	end
	Reactions.Changed:Fire()
end

function Reactions.save()
	Storage.queue(path(), 1, function()
		return Reactions.data
	end)
end

local function changed(id)
	Reactions.Changed:Fire(id)
	Reactions.save()
end

function Reactions.get(id)
	return Reactions.data[cleanId(id) or ""]
end

function Reactions.markers(id)
	local r = Reactions.get(id)
	return r and r.markers or {}
end

function Reactions.has(id)
	return #Reactions.markers(id) > 0
end

local hardIgnored = {}
for _, id in ipairs(Config.AutoReact.IgnoreIds or {}) do
	local clean = cleanId(id)
	if clean then
		hardIgnored[clean] = true
	end
end

function Reactions.isIgnored(id)
	id = cleanId(id)
	if not id then
		return false
	end
	if hardIgnored[id] then
		return true
	end
	local r = Reactions.data[id]
	return r ~= nil and r.ignored == true
end

function Reactions.setIgnored(id, ignored)
	id = cleanId(id)
	if not id then
		return
	end
	local r = Reactions.data[id] or { samples = {}, markers = {} }
	Reactions.data[id] = r
	r.ignored = ignored or nil
	changed(id)
end

local function ensure(id)
	local r = Reactions.data[id]
	if not r then
		r = { samples = {}, markers = {} }
		Reactions.data[id] = r
	end
	return r
end

function Reactions.addMarker(id, t, action)
	id = cleanId(id)
	if not id then
		return
	end
	local r = ensure(id)
	r.learned = false
	r.agree = nil
	r.suggested = nil
	r.flight = nil
	local marker = { t = math.max(0, t), action = action }
	table.insert(r.markers, marker)
	sortMarkers(r)
	changed(id)
	return table.find(r.markers, marker)
end

function Reactions.updateMarker(id, index, fields)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	local marker = r and r.markers[index]
	if not marker then
		return index
	end
	for k, v in pairs(fields) do
		marker[k] = v
	end
	marker.t = math.max(0, marker.t)
	if fields.t then
		marker.from = nil
		marker.keep = nil
	end
	r.learned = false
	r.agree = nil
	r.suggested = nil
	r.flight = nil
	sortMarkers(r)
	changed(id)
	return table.find(r.markers, marker)
end

function Reactions.removeMarker(id, index)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	if r and r.markers[index] then
		table.remove(r.markers, index)
		r.suggested = nil
		changed(id)
	end
end

local function nearestMarker(r, t)
	local best
	for _, marker in ipairs(r.markers) do
		if not best or math.abs(marker.t - t) < math.abs(best.t - t) then
			best = marker
		end
	end

	return best
end

-- whether a hit at `t` is one the attack is already known to have
local function knownHit(r, t)
	if t < r.markers[1].t + LATER_GAP then
		return true
	end
	for _, list in { r.markers, r.later or {} } do
		for _, marker in ipairs(list) do
			if math.abs(marker.t - t) <= LATER_GAP then
				return true
			end
		end
	end

	return false
end

-- For what reaches you once an attack's first hit was parried: another hit of it, if it keeps coming
-- at the same moment. Returns the reaction once that's certain
function Reactions.addLater(id, hit)
	local r = Reactions.get(id)
	if not r or r.ignored or #r.markers == 0 or knownHit(r, hit) then
		return nil
	end

	local samples = r.laterSamples or {}
	r.laterSamples = samples
	table.insert(samples, hit)
	if #samples > Config.AutoReact.MaxSamples then
		table.remove(samples, 1)
	end

	local spread = Config.AutoReact.SampleSpread
	local t, agree = estimate(samples)
	if agree < Reactions.hitsNeeded or math.abs(t - hit) > spread then
		return nil
	end

	r.later = r.later or {}
	table.insert(r.later, { t = t, action = "Parry", later = true })
	table.sort(r.later, function(a, b)
		return a.t < b.t
	end)
	r.laterSamples = nil
	changed(cleanId(id))

	return r
end

-- One that stops coming would waste your parry every time. Returns whether it's worth pressing for
function Reactions.tryLater(id, marker)
	local r = Reactions.get(id)
	local index = r and r.later and table.find(r.later, marker)
	if not index then
		return false
	end

	marker.unmet = (marker.unmet or 0) + 1
	if marker.unmet > UNMET_TO_DROP then
		table.remove(r.later, index)
		r.later = #r.later > 0 and r.later or nil
	end
	changed(cleanId(id))

	return marker.unmet <= UNMET_TO_DROP
end

function Reactions.metLater(id, marker)
	marker.unmet = nil
	changed(cleanId(id))
end

local function correct(r, hit)
	local marker = nearestMarker(r, hit)
	if not marker or marker.keep then
		return nil
	end

	local own = {}
	for _, sample in ipairs(r.samples) do
		if nearestMarker(r, sample) == marker then
			table.insert(own, sample)
		end
	end

	local t, agree = estimate(own)
	local from = marker.t
	if not t or agree < Reactions.hitsNeeded or (t >= from - MOVE_EARLIER and t <= from + MOVE_LATER) then
		return nil
	end

	marker.from = marker.from or from
	marker.t = t
	sortMarkers(r)

	return {
		action = marker.action,
		from = from,
		to = t,
		hits = agree
	}
end

function Reactions.addSample(id, hit, defaultAction, fix)
	id = cleanId(id)
	if not id then
		return
	end
	if Reactions.isIgnored(id) then
		return nil
	end
	local moved
	local r = ensure(id)
	local samples = r.samples
	table.insert(samples, hit)
	while #samples > Config.AutoReact.MaxSamples do
		table.remove(samples, 1)
	end

	if r.suggested then
		local _, agree = estimate(samples)
		if agree >= Reactions.hitsNeeded then
			local from = r.markers[1].t
			r.suggested = nil
			r.learned = true
			relearn(r)
			moved = {
				action = r.markers[1].action,
				from = from,
				to = r.markers[1].t,
				hits = agree,
				guess = true
			}
		end
	elseif r.learned or #r.markers == 0 then
		if #r.markers == 0 then
			r.markers = { { t = hit, action = defaultAction } }
		end
		r.learned = true
		relearn(r)
	elseif fix then
		moved = correct(r, hit)
	end
	changed(id)

	return r, moved
end

-- A hit that was only blocked means the press came too early: the attack really lands at `hit`
function Reactions.addBlock(id, hit, used, defaultAction, fix)
	id = cleanId(id)
	if not id or Reactions.isIgnored(id) then
		return
	end
	local r = ensure(id)
	-- it goes by distance, and the saved result has that
	if r.flight then
		return r
	end
	local marker = nearestMarker(r, hit)
	local from = marker and marker.t or used
	-- only ever moves a marker later
	if marker and marker.keep or from and hit <= from + MOVE_LATER then
		return r
	end

	local count = 1
	if not r.landed then
		-- never parried, so this one hit settles it, and earlier samples came from something else
		for i = #r.samples, 1, -1 do
			local sample = r.samples[i]
			if sample < hit - Config.AutoReact.SampleSpread and (not marker or nearestMarker(r, sample) == marker) then
				table.remove(r.samples, i)
			end
		end
		count = Reactions.hitsNeeded
		for _ = 2, count do
			table.insert(r.samples, hit)
		end
	end

	local _, moved = Reactions.addSample(id, hit, defaultAction, fix)
	local now = nearestMarker(r, hit)
	if not moved and now and from and now.t > from + MOVE_LATER then
		moved = { action = now.action, from = from, to = now.t, hits = count }
	end

	return r, moved
end

-- A parry shows when the attack really lands
function Reactions.confirm(id, hit)
	id = cleanId(id)
	if not id or Reactions.isIgnored(id) then
		return
	end
	local r = ensure(id)
	r.through = nil
	if r.flight then
		r.landed = r.landed or hit
		changed(id)

		return
	end
	if #r.markers > 1 then
		return
	end
	-- an odd one out was probably another attack's parry
	local agreed = agreedParry(r)
	if agreed and math.abs(hit - agreed) > Config.AutoReact.SampleSpread then
		return
	end

	r.landed = agreed or hit
	r.strays = nil
	trustParry(r)
	if #r.markers == 1 then
		Reactions.addSample(id, hit, nil, false)
	else
		changed(id)
	end
end

-- A learned attack that lands while your parry is up can't be parried, so it gets dashed. If
-- that has been tried and didn't work, it stays on parry
function Reactions.wentThrough(id)
	local r = Reactions.get(id)
	local marker = r and r.learned and r.markers[1]
	if not marker or marker.action ~= "Parry" or r.dashFailed then
		return nil
	end

	r.through = (r.through or 0) + 1
	local switched = r.through >= BLOCKS_TO_DASH
	if switched then
		marker.action = "Dash"
	end
	changed(id)

	return switched
end

-- Whether parries that were up in time keep failing to stop it, and none ever has
local function neverParried(r)
	if r.landed then
		return false
	end

	local fails = 0
	for _, e in ipairs(r.history or {}) do
		local after = e.ms and e.ping and (e.ms - e.ping) / 1000
		if e.kind == "parried" and not e.old then
			return false
		elseif after and not e.old and not e.dash and after >= UP_FROM and after <= UP_TO then
			fails += 1
		end
	end

	return fails >= FAILS_TO_DASH
end

-- the same, going by the saved results. Returns whether it has just been switched
function Reactions.giveUpParry(id)
	local r = Reactions.get(id)
	local marker = r and r.learned and r.markers[1]
	if not marker or marker.action ~= "Parry" or r.dashFailed or not neverParried(r) then
		return false
	end

	marker.action = "Dash"
	r.through = r.through or 1
	changed(id)

	return true
end

-- for an attack known to go through parries, unless you set its marker yourself
function Reactions.neverParry(id)
	local r = Reactions.get(id)
	if not r or not (r.learned or r.suggested) then
		return
	end

	-- a dash that fails wouldn't make it one to parry
	r.through = nil
	local switched = false
	for _, marker in ipairs(r.markers) do
		if marker.action ~= "Dash" then
			marker.action = "Dash"
			switched = true
		end
	end
	if switched then
		changed(id)
	end
end

function Reactions.dashHit(id)
	local r = Reactions.get(id)
	if not r or not r.learned or not r.through or #r.markers == 0 then
		return
	end

	r.markers[1].action = "Parry"
	r.through, r.dashFailed = nil, true
	changed(id)
end

function Reactions.dodgeFails(id)
	local r = Reactions.get(id)

	return r ~= nil and r.dashFailed == true
end

-- Damage from before a parried attack could have landed came from something else
function Reactions.isStray(id, hit)
	local r = Reactions.get(id)

	return r ~= nil
		and r.landed ~= nil
		and not r.flight
		and #r.markers <= 1
		and hit < r.landed - Config.AutoReact.SampleSpread
end

-- If that keeps happening with no parry in between, the attack's timing has probably changed
function Reactions.noteStray(id, t, near)
	local r = Reactions.get(id)
	if not r or not r.landed then
		return
	end

	-- or it's thrown, and lands sooner from up close
	notePoint(r, t, near)
	r.strays = (r.strays or 0) + 1
	if r.strays >= STRAYS_TO_FORGET then
		r.landed, r.strays = nil, nil
		retire(r.history)
	end
	changed(id)
end

function Reactions.swingReach(id)
	local r = Reactions.get(id)

	return r and r.reach or 0
end

-- A swing that lands twice from further away than swings should reach does reach that far
function Reactions.noteReach(id, distance)
	if distance > Config.AutoReact.SwingReachMax then
		return
	end

	local r = ensure(cleanId(id))
	if r.farHit then
		r.reach = math.max(r.reach or 0, math.min(r.farHit, distance) + 1)
		r.farHit = nil
	else
		r.farHit = distance
	end
	changed(id)
end

-- what happened each time, kept so a bad timing can be traced afterwards
function Reactions.record(id, entry)
	id = cleanId(id)
	if not id or Reactions.isIgnored(id) then
		return
	end
	local r = ensure(id)
	r.history = r.history or {}
	table.insert(r.history, entry)
	while #r.history > MAX_HISTORY do
		table.remove(r.history, 1)
	end
	notePoint(r, entry.t, entry.near)
	changed(id)
end

function Reactions.resultText(e)
	local text = OUTCOMES[e.kind]
	if e.t then
		text ..= string.format(" at %.2fs", e.t)
	end
	if e.ms then
		text ..= string.format(", %d ms", e.ms)
	end
	if e.dist then
		text ..= string.format(", %d st", e.dist)
	end

	return text
end

function Reactions.resultDetail(e, r)
	local parts = {}
	if e.ms then
		local ping = e.ping and string.format(" (ping %d ms)", e.ping) or ""
		table.insert(parts, string.format("%s pressed %d ms before%s.", e.dash and "Dash" or "Parry", e.ms, ping))
	else
		local why = NOT_PRESSED[e.why]
		table.insert(parts, why and string.format("Nothing was pressed (%s).", why) or "Nothing was pressed.")
	end
	local marker = r and r.markers[1]
	if e.t and marker then
		table.insert(parts, string.format("Hit at %.2fs, marker at %.2fs.", e.t, marker.t))
	elseif e.t then
		table.insert(parts, string.format("Hit at %.2fs.", e.t))
	end
	if e.dist and e.near then
		table.insert(parts, string.format("They started %d studs away and were %d studs away when it landed.", e.dist, e.near))
	elseif e.dist then
		table.insert(parts, string.format("They started %d studs away.", e.dist))
	end

	return table.concat(parts, " ")
end

function Reactions.isMoved(r)
	for _, marker in ipairs(r and r.markers or {}) do
		if marker.from then
			return true
		end
	end

	return false
end

function Reactions.undoMoves(id)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	if not Reactions.isMoved(r) then
		return false
	end

	for _, marker in ipairs(r.markers) do
		if marker.from then
			marker.t = marker.from
			marker.from = nil
			marker.keep = true
		end
	end
	sortMarkers(r)
	changed(id)

	return true
end

function Reactions.suggestMany(guesses)
	local added = 0
	for _, guess in ipairs(guesses) do
		local id = cleanId(guess.id)
		local r = id and ensure(id)
		if r and not r.ignored and #r.markers == 0 then
			r.markers = { { t = math.max(0, guess.t), action = guess.action } }
			r.guess = guess.t
			r.swing = guess.swing
			r.suggested = true
			r.learned = false
			r.agree = nil
			added += 1
		end
	end
	if added > 0 then
		changed(nil)
	end

	return added
end

function Reactions.setGuess(id, t)
	local r = Reactions.get(id)
	if r then
		r.guess = t
		Reactions.save()
	end
end

function Reactions.shiftGuesses(shiftFor)
	local shifted = 0
	for id, r in pairs(Reactions.data) do
		if r.suggested and r.guess then
			local t = math.max(0, r.guess + shiftFor(id))
			if math.abs(r.markers[1].t - t) > 0.001 then
				r.markers[1].t = t
				shifted += 1
			end
		end
	end
	if shifted > 0 then
		changed(nil)
	end

	return shifted
end

function Reactions.suggestedCount()
	local n = 0
	for _, r in pairs(Reactions.data) do
		if r.suggested then
			n += 1
		end
	end

	return n
end

function Reactions.clearSuggested()
	local removed = 0
	for id, r in pairs(Reactions.data) do
		if r.suggested then
			removed += 1
			r.suggested = nil
			r.guess = nil
			r.swing = nil
			r.markers = {}
			if #r.samples == 0 and not (r.hits and #r.hits > 0) and not r.ignored then
				Reactions.data[id] = nil
			end
		end
	end
	if removed > 0 then
		changed(nil)
	end

	return removed
end

local function sortHits(r)
	table.sort(r.hits, function(a, b)
		return a.t < b.t
	end)
end

function Reactions.hits(id)
	local r = Reactions.get(id)
	return r and r.hits or {}
end

function Reactions.addManualHit(id, t, size, offset, shape)
	id = cleanId(id)
	if not id then
		return
	end
	local r = ensure(id)
	r.hits = r.hits or {}
	local hit = { t = math.max(0, t), n = 1, manual = true, shape = shape, size = table.clone(size), offset = table.clone(offset) }
	table.insert(r.hits, hit)
	sortHits(r)
	changed(id)
	return table.find(r.hits, hit)
end

function Reactions.updateHit(id, index, fields)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	local hit = r and r.hits and r.hits[index]
	if not hit then
		return index
	end
	for k, v in pairs(fields) do
		hit[k] = v
	end
	hit.t = math.max(0, hit.t)
	hit.manual = true
	sortHits(r)
	changed(id)
	return table.find(r.hits, hit)
end

function Reactions.removeHit(id, index)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	if r and r.hits and r.hits[index] then
		table.remove(r.hits, index)
		changed(id)
	end
end

function Reactions.hitNear(r, t)
	local best, bestGap
	for _, h in ipairs(r and r.hits or {}) do
		local gap = math.abs(h.t - t)
		if gap < 0.25 and (not best or gap < bestGap) then
			best, bestGap = h, gap
		end
	end
	return best
end

function Reactions.hitCFrame(root, hit)
	local o = hit.offset

	return root.CFrame * CFrame.new(o[1], o[2], o[3])
end

function Reactions.inside(cf, hit, position, padding)
	local p = cf:PointToObjectSpace(position)
	local sz = hit.size
	if hit.shape == "Ball" then
		return p.Magnitude <= sz[1] / 2 + padding
	end

	return math.abs(p.X) <= sz[1] / 2 + padding
		and math.abs(p.Y) <= sz[2] / 2 + padding + 2
		and math.abs(p.Z) <= sz[3] / 2 + padding
end

function Reactions.reach(r, padding)
	local reach = 0
	for _, h in ipairs(r and r.hits or {}) do
		local o, sz = h.offset, h.size
		local d = math.sqrt(o[1] ^ 2 + o[2] ^ 2 + o[3] ^ 2) + math.max(sz[1], sz[2], sz[3]) / 2 + (padding or 0)
		reach = math.max(reach, d)
	end
	return reach
end

function Reactions.hitboxCount()
	local n = 0
	for _, r in pairs(Reactions.data) do
		if r.hits and #r.hits > 0 then
			n += 1
		end
	end
	return n
end

-- forgets an attack's timing, but not its hitboxes, results or whether it's ignored
function Reactions.clearMarkers(id)
	id = cleanId(id)
	local r = id and Reactions.data[id]
	if not r then
		return
	end

	retire(r.history)
	Reactions.data[id] = {
		markers = {},
		samples = {},
		hits = r.hits,
		history = r.history,
		ignored = r.ignored
	}
	changed(id)
end

function Reactions.clear(id)
	id = cleanId(id)
	if id and Reactions.data[id] then
		Reactions.data[id] = nil
		changed(id)
	end
end

function Reactions.clearAll()
	table.clear(Reactions.data)
	changed(nil)
end

function Reactions.hitTime(r)
	return r and #r.samples > 0 and (estimate(r.samples)) or nil
end

function Reactions.confirmed(r)
	if not r.learned or r.flight or (r.agree or 0) >= Reactions.hitsNeeded then
		return true
	end
	local marker = r.markers[1]

	-- one parry there is proof enough
	return marker ~= nil
		and r.landed ~= nil
		and math.abs(r.landed - marker.t) <= Config.AutoReact.SampleSpread
end

function Reactions.kind(r)
	if r.ignored then
		return "Ignored"
	elseif #r.markers == 0 and not (r.hits and #r.hits > 0) then
		return nil
	elseif r.suggested then
		return "Motion guesses"
	elseif r.learned then
		return "Learned"
	end

	return "Set by hand"
end

function Reactions.byHand(id)
	local r = Reactions.get(id)

	return r ~= nil and #r.markers > 0 and Reactions.kind(r) == "Set by hand"
end

function Reactions.proven(id)
	local r = Reactions.get(id)

	return r ~= nil and r.learned == true and (r.agree or 0) >= math.max(2, Reactions.hitsNeeded)
end

function Reactions.savedCount()
	local n = 0
	for _, r in pairs(Reactions.data) do
		if Reactions.kind(r) then
			n += 1
		end
	end

	return n
end

function Reactions.describeMarker(m)
	local text = string.format("%s %.2fs", m.action, m.t)

	return m.from and string.format("%s (was %.2fs)", text, m.from) or text
end

function Reactions.describe(id)
	local r = Reactions.get(id)
	if r and r.ignored then
		return "Ignored"
	end
	if not r or #r.markers == 0 then
		return "No reaction set"
	end
	if r.learned and r.flight then
		return string.format(
			"%s %.2fs at 5 studs, %.2fs at 15 (thrown)",
			r.markers[1].action,
			Reactions.flightTime(r, 5),
			Reactions.flightTime(r, 15)
		)
	end
	local parts = {}
	for i, m in ipairs(r.markers) do
		if i > 3 then
			table.insert(parts, string.format("+%d more", #r.markers - 3))
			break
		end
		table.insert(parts, Reactions.describeMarker(m))
	end
	for _, m in ipairs(r.later or {}) do
		table.insert(parts, "then " .. Reactions.describeMarker(m))
	end
	local text = table.concat(parts, ", ")
	if r.hits and #r.hits > 0 then
		text ..= " [hitbox]"
	end
	if r.learned then
		text ..= string.format(" (learned, %d hit%s)", r.agree or 0, r.agree == 1 and "" or "s")
	elseif r.suggested then
		text ..= " (motion guess)"
	end
	return text
end

return Reactions
