local Services = require("Util/Services")
local Config = require("Config")
local Signal = require("Packages/Signal")

local HttpService = Services.HttpService

local Reactions = {
	ACTIONS = { "Parry", "Dash" },
	data = {},
	hitsNeeded = Config.AutoReact.HitsNeeded,
	Changed = Signal.new(),
}

local saveQueued = false

local function gameKey()
	return game.GameId ~= 0 and game.GameId or game.PlaceId
end

local function path(id)
	return string.format("%s/%d.json", Config.AutoReact.Folder, id or gameKey())
end

local function cleanId(raw)
	return raw and tostring(raw):match("%d+")
end

Reactions.cleanId = cleanId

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

local function relearn(r)
	local t, agree = estimate(r.samples)
	if not t then
		return
	end

	local action = r.markers[1] and r.markers[1].action
	r.markers = { { t = t, action = action or "Parry" } }
	r.agree = agree
end

local function migrate(r)
	r.samples = r.samples or {}
	for i, s in ipairs(r.samples) do
		r.samples[i] = tonumber(s) or 0
	end
	r.markers = r.markers or {}
	if #r.markers == 0 and r.action and r.hit then
		table.insert(r.markers, { t = r.hit, action = r.action })
	end
	r.action, r.hit, r.manualHit = nil, nil, nil
	for _, m in ipairs(r.markers) do
		m.t = tonumber(m.t) or 0
		if not table.find(Reactions.ACTIONS, m.action) then
			m.action = "Parry"
		end
		m.hold = nil
	end
	sortMarkers(r)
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
	if #r.markers == 0 then
		r.suggested = nil
	end
	return r
end

function Reactions.load()
	table.clear(Reactions.data)
	if not (readfile and isfile) then
		return
	end
	local ok, raw = pcall(function()
		for _, file in ipairs({ path(), path(game.PlaceId) }) do
			if isfile(file) then
				return readfile(file)
			end
		end
	end)
	if not ok or not raw then
		return
	end
	local decoded, data = pcall(HttpService.JSONDecode, HttpService, raw)
	if decoded and type(data) == "table" then
		for id, r in pairs(data) do
			if type(r) == "table" then
				Reactions.data[tostring(id)] = migrate(r)
			end
		end
	end
	Reactions.Changed:Fire()
end

function Reactions.save()
	if saveQueued or not writefile then
		return
	end
	saveQueued = true
	task.delay(1, function()
		saveQueued = false
		local folder = Config.AutoReact.Folder
		if makefolder and not (isfolder and isfolder(folder)) then
			pcall(makefolder, Config.RootFolder)
			pcall(makefolder, folder)
		end
		local ok, encoded = pcall(HttpService.JSONEncode, HttpService, Reactions.data)
		if ok then
			pcall(writefile, path(), encoded)
		end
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
	r.learned = false
	r.agree = nil
	r.suggested = nil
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

function Reactions.addSample(id, hit, defaultAction)
	id = cleanId(id)
	if not id then
		return
	end
	if Reactions.isIgnored(id) then
		return nil
	end
	local r = ensure(id)
	local samples = r.samples
	table.insert(samples, hit)
	while #samples > Config.AutoReact.MaxSamples do
		table.remove(samples, 1)
	end

	if r.suggested then
		local _, agree = estimate(samples)
		if agree >= Reactions.hitsNeeded then
			r.suggested = nil
			r.learned = true
			relearn(r)
		end
	elseif r.learned or #r.markers == 0 then
		if #r.markers == 0 then
			r.markers = { { t = hit, action = defaultAction } }
		end
		r.learned = true
		relearn(r)
	end
	changed(id)
	return r
end

function Reactions.suggestMany(guesses)
	local added = 0
	for _, guess in ipairs(guesses) do
		local id = cleanId(guess.id)
		local r = id and ensure(id)
		if r and not r.ignored and #r.markers == 0 then
			r.markers = { { t = math.max(0, guess.t), action = guess.action } }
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
	return not r.learned or (r.agree or 0) >= Reactions.hitsNeeded
end

function Reactions.describeMarker(m)
	return string.format("%s %.2fs", m.action, m.t)
end

function Reactions.describe(id)
	local r = Reactions.get(id)
	if r and r.ignored then
		return "Ignored"
	end
	if not r or #r.markers == 0 then
		return "No reaction set"
	end
	local parts = {}
	for i, m in ipairs(r.markers) do
		if i > 3 then
			table.insert(parts, string.format("+%d more", #r.markers - 3))
			break
		end
		table.insert(parts, Reactions.describeMarker(m))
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
