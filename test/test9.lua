local SHA = ...
local P = "[w_w test] "
local function say(...) local t = {} for _, v in {...} do table.insert(t, tostring(v)) end print(P .. table.concat(t, " ")) end
local src = game:HttpGet("https://raw.githubusercontent.com/Viiiiice/w_w/" .. SHA .. "/dist/w_w_v2.lua")
local b = src:find('__modules["Build"]', 1, true)
local cut = src:find("\ndo\n", b, true)
local vfs, writes = {}, {}
local function text(path) return path:find("%.json$") or path:find("%.txt$") end
local env = setmetatable({
	writefile = function(p, d) if text(p) then vfs[p] = d table.insert(writes, p) else writefile(p, d) end end,
	readfile = function(p) if vfs[p] then return vfs[p] end return readfile(p) end,
	isfile = function(p) if vfs[p] ~= nil then return vfs[p] ~= false end return isfile(p) end,
	delfile = function(p) vfs[p] = false end,
	listfiles = function(p)
		local out = {}
		for path, d in vfs do if d and path:sub(1, #p + 1) == p .. "/" then table.insert(out, path) end end
		return out
	end,
	setclipboard = function() end,
}, { __index = getfenv() })
local fn = loadstring(src:sub(1, cut) .. "\nreturn require")
setfenv(fn, env)
local req = fn()
local ok, err = xpcall(function()
	local presses = {}
	rawset(env, "keypress", function(k) table.insert(presses, k) end)
	rawset(env, "keyrelease", function() end)
	local key = tostring(game.GameId)
	vfs["w_w/reactions/" .. key .. ".json"] = "{}"
	local Services = req("Util/Services")
	local Signal = req("Packages/Signal")
	local Trove = req("Packages/Trove")
	local hidden = Instance.new("Folder")
	local function body(name, cf)
		local m = Instance.new("Model") m.Name = name
		local root = Instance.new("Part") root.Name = "HumanoidRootPart" root.Anchored = true root.CFrame = cf root.Parent = m
		m.PrimaryPart = root
		local h = Instance.new("Humanoid") h.Parent = m
		m.Parent = hidden
		return m, h
	end
	local me, hum = body("me", CFrame.new(0, 0, 0))
	local foe = body("foe", CFrame.new(0, 0, 6) )
	Services.Players = { LocalPlayer = { Character = me, CharacterAdded = Signal.new(), GetNetworkPing = function() return 0.04 end } }
	local GameMoves = req("Features/AutoReact/GameMoves")
	local Sources = req("Features/AutoReact/Sources")
	local Reactions = req("Features/AutoReact/Reactions")
	local Engine = req("Features/AutoReact/Engine")
	local Tracker = req("Features/AnimationLogger/Tracker")
	local Logger = req("Features/AnimationLogger/Logger")
	local trove = Trove.new()
	local t0 = os.clock()
	Engine.start(trove)
	say("start ms", math.floor((os.clock() - t0) * 1000))
	local swing, other, skill
	for id, name in Sources.attacks do
		if name == "Katana / Swing 1" then swing = id elseif name == "Katana / Swing 2" then other = id end
	end
	for _, an in game:GetService("ReplicatedStorage").Assets.Animations.Skills:GetDescendants() do if an:IsA("Animation") then local id = an.AnimationId:match("%d+") if id and Sources.groupOf(id) == "Other skills" then skill = id break end end end
	local missed
	trove:Connect(Engine.Missed, function(id, why) missed = why end)
	local s = Engine.settings
	s.enabled, s.holdInputs = true, false
	s.pingMode = "Off" s.lead = 0
	Engine.ping = function() return 0.08 end
	local function attack(id, wait1, hitAt, start)
		missed = nil
		local n0 = #presses
		local born = os.clock() - (start or 0)
		local track = setmetatable({ IsPlaying = true, Speed = 1, Looped = false, Length = 1.2 }, { __index = function(_, k) if k == "TimePosition" then return os.clock() - born end end })
		Tracker.Played:Fire(foe, track, "rbxassetid://" .. id)
		task.wait(hitAt)
		hum.Health = 100 task.wait()
		hum.Health -= 5
		task.wait(0.1)
		track.IsPlaying = false
		task.wait(0.2)
		return #presses - n0, missed
	end
	s.pingMode = "Off"
	local fixed
	trove:Connect(Engine.Fixed, function(id, m) fixed = string.format("%s %.2f>%.2f hits %d guess %s", m.action, m.from, m.to, m.hits, tostring(m.guess)) end)
	local function go(id, at) fixed = nil local n, why = attack(id, 0, at) local r = Reactions.get(id) return n, "marker", r and r.markers[1] and string.format("%.2f", r.markers[1].t), "fixed", fixed, "miss", why end
	Reactions.addMarker(swing, 0.5, "Parry")
	say("1 hit 1, learn off", go(swing, 0.3))
	say("2 hit 2 moves it", go(swing, 0.3))
	say("3 now presses", go(swing, 0.33))
	say("describe", Reactions.describe(swing), "kind", Reactions.kind(Reactions.get(swing)))
	say("undo", Reactions.undoMoves(swing), Reactions.describe(swing))
	s.fixMarkers = true
	Reactions.suggestMany({ { id = other, t = 0.45, action = "Parry" } })
	go(other, 0.25) go(other, 0.25)
	s.sources = {}
	say("9 group off, proven", go(other, 0.3))
	Reactions.data[skill] = { samples = { 0.3 }, markers = { { t = 0.3, action = "Parry" } }, learned = true, agree = 1 }
	say("10 group off, 1 hit", go(skill, 0.4))
	s.sources = { ["Combat swings"] = true }
	local W = req("Features/AutoReact/WeaponTiming")
	Reactions.clear(swing) Reactions.clear(other)
	local M = req("Features/AutoReact/Motion")
	local g = M.guess(other, "x", nil, true)
	say("motion guess", g and g.t)
	Reactions.suggestMany({ g })
	local g1 = M.guess(swing, "x", nil, true)
	Reactions.data[swing] = { samples = { g1.t - 0.1, g1.t - 0.11 }, markers = { { t = g1.t - 0.1, action = "Parry" } }, learned = true, agree = 2 }
	W.refresh()
	say("weapon shift", W.count, "guess", g.t, "now", Reactions.markers(other)[1].t)
	trove:Clean()
end, function(e) return tostring(e) .. "\n" .. debug.traceback() end)
if not ok then say("ERR", err) end
say("done9")
