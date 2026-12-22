local Services = require("Util/Services")
local Config = require("Config")
local Logger = require("Features/AnimationLogger/Logger")
local Tracker = require("Features/AnimationLogger/Tracker")
local Reactions = require("Features/AutoReact/Reactions")
local GameMoves = require("Features/AutoReact/GameMoves")
local Sources = require("Features/AutoReact/Sources")

local KeyframeSequenceProvider = Services.KeyframeSequenceProvider
local TweenService = Services.TweenService
local LocalPlayer = Services.Players.LocalPlayer

local Settings = Config.AutoReact.Motion
local STEP = 1 / 60

local Motion = {
	running = false,
}

local POINTS = {
	RightHand = 1,
	LeftHand = 1,
	["Right Arm"] = 1,
	["Left Arm"] = 1,
	RightFoot = 0.6,
	LeftFoot = 0.6,
	["Right Leg"] = 0.6,
	["Left Leg"] = 0.6,
	Head = 0.3,
}

local TIPS = {
	["Right Arm"] = Vector3.new(0, -1, 0),
	["Left Arm"] = Vector3.new(0, -1, 0),
	["Right Leg"] = Vector3.new(0, -1, 0),
	["Left Leg"] = Vector3.new(0, -1, 0),
}

local R6 = {
	Torso = {
		"HumanoidRootPart",
		CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
		CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
	},
	Head = {
		"Torso",
		CFrame.new(0, 1, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
		CFrame.new(0, -0.5, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
	},
	["Right Arm"] = {
		"Torso",
		CFrame.new(1, 0.5, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
		CFrame.new(-0.5, 0.5, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
	},
	["Left Arm"] = {
		"Torso",
		CFrame.new(-1, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
		CFrame.new(0.5, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
	},
	["Right Leg"] = {
		"Torso",
		CFrame.new(1, -1, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
		CFrame.new(0.5, 1, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
	},
	["Left Leg"] = {
		"Torso",
		CFrame.new(-1, -1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
		CFrame.new(-0.5, 1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
	},
}

local EASING = {
	Linear = Enum.EasingStyle.Linear,
	Cubic = Enum.EasingStyle.Cubic,
	CubicV2 = Enum.EasingStyle.Cubic,
	Elastic = Enum.EasingStyle.Elastic,
	Bounce = Enum.EasingStyle.Bounce,
}

local DIRECTIONS = {
	In = Enum.EasingDirection.In,
	Out = Enum.EasingDirection.Out,
	InOut = Enum.EasingDirection.InOut,
}

local profiles = {}

local function words(name)
	local out = {}
	local spaced = name:gsub("(%l)(%u)", "%1 %2"):gsub("(%a)(%d)", "%1 %2"):lower()
	for word in spaced:gmatch("%a+") do
		table.insert(out, word)
	end

	return out
end

local function mentions(list, keys)
	for _, word in ipairs(list) do
		for _, key in ipairs(keys) do
			if word:sub(1, #key) == key then
				return true
			end
		end
	end

	return false
end

function Motion.actionFor(name)
	local list = words(name or "")
	if mentions(list, Settings.Skip) or not mentions(list, Settings.Attack) then
		return nil
	end

	return mentions(list, Settings.Dodge) and "Dash" or "Parry"
end

local function addJoints(joints, root)
	if not root then
		return
	end

	for _, motor in ipairs(root:GetDescendants()) do
		if motor:IsA("Motor6D") and motor.Part0 and motor.Part1 and not joints[motor.Part1.Name] then
			joints[motor.Part1.Name] = {
				parent = motor.Part0.Name,
				c0 = motor.C0,
				c1 = motor.C1:Inverse(),
			}
		end
	end
end

function Motion.joints()
	local joints = {}
	addJoints(joints, LocalPlayer.Character)
	addJoints(joints, Tracker.folder())
	for name, joint in pairs(R6) do
		joints[name] = joints[name] or {
			parent = joint[1],
			c0 = joint[2],
			c1 = joint[3]:Inverse(),
		}
	end

	return joints
end

local function poseAt(keys, t)
	if t <= keys[1].t then
		return keys[1].cf
	end

	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if t < b.t then
			if a.style == "Constant" then
				return a.cf
			end

			local alpha = (t - a.t) / math.max(b.t - a.t, 1e-4)
			alpha = TweenService:GetValue(
				alpha,
				EASING[a.style] or Enum.EasingStyle.Linear,
				DIRECTIONS[a.direction] or Enum.EasingDirection.In
			)

			return a.cf:Lerp(b.cf, alpha)
		end
	end

	return keys[#keys].cf
end

local function readSequence(sequence)
	local poses, length = {}, 0
	for _, keyframe in ipairs(sequence:GetKeyframes()) do
		length = math.max(length, keyframe.Time)
		for _, pose in ipairs(keyframe:GetDescendants()) do
			if pose:IsA("Pose") and pose.Weight > 0 then
				poses[pose.Name] = poses[pose.Name] or {}
				table.insert(poses[pose.Name], {
					t = keyframe.Time,
					cf = pose.CFrame,
					style = pose.EasingStyle.Name,
					direction = pose.EasingDirection.Name,
				})
			end
		end
	end

	for _, keys in pairs(poses) do
		table.sort(keys, function(a, b)
			return a.t < b.t
		end)
	end

	return poses, length
end

local function limbSpeeds(poses, joints, count)
	local speeds, previous = {}, nil
	for i = 0, count do
		local t = i * STEP
		local solved = {}
		local function solve(name, depth)
			local cf = solved[name]
			if cf then
				return cf
			end

			local joint = joints[name]
			cf = CFrame.identity
			if joint and depth < 12 then
				local keys = poses[name]
				cf = solve(joint.parent, depth + 1) * joint.c0 * (keys and poseAt(keys, t) or CFrame.identity) * joint.c1
			end
			solved[name] = cf

			return cf
		end

		local points = {}
		for name in pairs(POINTS) do
			if joints[name] then
				points[name] = (solve(name, 0) * CFrame.new(TIPS[name] or Vector3.zero)).Position
			end
		end

		local speed = 0
		if previous then
			for name, position in pairs(points) do
				speed = math.max(speed, (position - previous[name]).Magnitude / STEP * POINTS[name])
			end
		end
		speeds[i] = speed
		previous = points
	end

	return speeds
end

local function jointSpeeds(poses, count)
	local speeds, previous = {}, {}
	for i = 0, count do
		local t = i * STEP
		local speed = 0
		for name, keys in pairs(poses) do
			local cf = poseAt(keys, t)
			local last = previous[name]
			if last then
				local _, angle = (last:Inverse() * cf):ToAxisAngle()
				local moved = math.abs(angle) * Settings.JointRadius + (cf.Position - last.Position).Magnitude
				speed = math.max(speed, moved / STEP)
			end
			previous[name] = cf
		end
		speeds[i] = speed
	end

	return speeds
end

local function smooth(raw, count)
	local edge = math.floor(Settings.IgnoreEdges / STEP + 0.5)
	for i = 0, count do
		if i <= edge or i >= count - edge then
			raw[i] = 0
		end
	end

	local out = {}
	for i = 0, count do
		local total, n = 0, 0
		for k = i - 2, i + 2 do
			if raw[k] then
				total += raw[k]
				n += 1
			end
		end
		out[i] = total / n
	end

	return out
end

local function peakOf(speeds, count)
	local peak = 0
	for i = 0, count do
		peak = math.max(peak, speeds[i])
	end

	return peak
end

function Motion.profile(id, joints)
	local cached = profiles[id]
	if cached then
		return cached
	end

	local ok, sequence = pcall(KeyframeSequenceProvider.GetKeyframeSequenceAsync, KeyframeSequenceProvider, "rbxassetid://" .. id)
	if not ok or typeof(sequence) ~= "Instance" then
		return nil, "couldn't load"
	end
	if sequence.Loop then
		return nil, "looped"
	end

	local poses, length = readSequence(sequence)
	if length <= 0 then
		return nil, "empty"
	end
	if length > Settings.MaxLength then
		return nil, "too long"
	end

	local count = math.floor(length / STEP + 0.5)
	local speeds = smooth(limbSpeeds(poses, joints or Motion.joints(), count), count)
	if peakOf(speeds, count) < Settings.MinSpeed then
		speeds = smooth(jointSpeeds(poses, count), count)
	end

	local profile = {
		length = length,
		count = count,
		speeds = speeds,
	}
	profiles[id] = profile

	return profile
end

function Motion.swing(profile)
	local speeds, count = profile.speeds, profile.count
	local top = peakOf(speeds, count)
	if top < Settings.MinSpeed then
		return nil, "barely moves"
	end

	local i = 0
	while i <= count do
		if speeds[i] >= top * Settings.Floor then
			local peak, at = 0, i
			while i <= count and speeds[i] >= top * Settings.Floor do
				if speeds[i] > peak then
					peak, at = speeds[i], i
				end
				i += 1
			end

			if peak >= top * Settings.Strong then
				local first = at
				local reach = math.floor(Settings.MaxRise / STEP + 0.5)
				while first > 0 and first > at - reach and speeds[first - 1] >= peak / 2 do
					first -= 1
				end

				local last = at
				while last < count and speeds[last + 1] >= peak / 2 do
					last += 1
				end

				return {
					start = first * STEP,
					peak = at * STEP,
					finish = last * STEP,
				}
			end
		end
		i += 1
	end

	return nil, "barely moves"
end

local function round(t)
	return math.floor(t * 100 + 0.5) / 100
end

function Motion.guess(id, name, joints, force)
	local action = Motion.actionFor(name) or (force and "Parry")
	if not action then
		return nil, "not an attack"
	end

	local profile, reason = Motion.profile(id, joints)
	if not profile then
		return nil, reason
	end

	local swing
	swing, reason = Motion.swing(profile)
	if not swing then
		return nil, reason
	end

	return {
		id = id,
		t = round(math.min(math.max(swing.start + Settings.Offset, swing.peak - Settings.PeakLead), swing.finish)),
		action = action,
		swing = {
			round(swing.start),
			round(swing.peak),
			round(swing.finish),
		},
	}
end

local function open(id)
	local r = Reactions.get(id)

	return not Reactions.isIgnored(id) and not (r and #r.markers > 0) and GameMoves.reaction(id) == nil
end

function Motion.guessLogged()
	if Motion.running then
		return nil
	end
	Motion.running = true

	local result = {
		checked = 0,
		added = 0,
		Parry = 0,
		Dash = 0,
		failed = 0,
	}
	local ok, err = pcall(function()
		local joints = Motion.joints()
		local found = {}
		for _, entry in ipairs(Logger.list()) do
			if open(entry.id) and Sources.isAttack(entry.id) and Motion.actionFor(entry.name) then
				result.checked += 1
				local guess = Motion.guess(entry.id, entry.name, joints)
				if guess then
					table.insert(found, guess)
					result[guess.action] += 1
				else
					result.failed += 1
				end
				task.wait()
			end
		end

		local kept = {}
		for _, guess in ipairs(found) do
			if open(guess.id) then
				table.insert(kept, guess)
			end
		end
		result.added = Reactions.suggestMany(kept)
	end)
	Motion.running = false
	if not ok then
		warn("[w_w] motion guess failed:", err)
	end

	return result
end

function Motion.guessOne(id, name)
	if not open(id) then
		return nil, "already has markers"
	end

	local guess, reason = Motion.guess(id, name, nil, true)
	if not guess then
		return nil, reason
	end
	Reactions.suggestMany({ guess })

	return guess
end

return Motion
