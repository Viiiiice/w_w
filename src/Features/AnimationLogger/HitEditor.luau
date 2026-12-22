local HitEditor = {}

local AXES = {
	{ dir = Vector3.xAxis, color = Color3.fromRGB(255, 90, 90) },
	{ dir = Vector3.yAxis, color = Color3.fromRGB(110, 230, 110) },
	{ dir = Vector3.zAxis, color = Color3.fromRGB(100, 160, 255) }
}
local KNOB = 11
local REACH = 10
local ARROW = 0.06
local MIN_SIZE = 0.5
local MAX_SIZE = 60
local MAX_OFFSET = 60
local CIRCLE_POINTS = 28

local function tidy(n)
	return math.floor(n * 100 + 0.5) / 100
end

local function sizeOf(hit)
	return hit.shape == "Ball" and Vector3.one * hit.size[1] or Vector3.new(hit.size[1], hit.size[2], hit.size[3])
end

local function cframeOf(root, hit)
	return root * CFrame.new(hit.offset[1], hit.offset[2], hit.offset[3])
end

function HitEditor.project(view, point)
	local p = view.camera:PointToObjectSpace(point)
	if p.Z > -0.05 then
		return nil
	end

	local scale = view.size.Y / 2 / math.tan(math.rad(view.fov) / 2) / -p.Z

	return Vector2.new(view.size.X / 2 + p.X * scale, view.size.Y / 2 - p.Y * scale)
end

function HitEditor.ray(view, at)
	local tan = math.tan(math.rad(view.fov) / 2)
	local x = (at.X - view.size.X / 2) / (view.size.Y / 2) * tan
	local y = (view.size.Y / 2 - at.Y) / (view.size.Y / 2) * tan

	return view.camera.Position, view.camera:VectorToWorldSpace(Vector3.new(x, y, -1)).Unit
end

local function rayBall(origin, dir, center, radius)
	local toCenter = center - origin
	local along = toCenter:Dot(dir)
	local miss = toCenter:Dot(toCenter) - along * along
	if miss > radius * radius then
		return nil
	end

	local half = math.sqrt(radius * radius - miss)
	if along + half < 0 then
		return nil
	end

	return math.max(along - half, 0)
end

local function rayBox(origin, dir, cf, size)
	local o, d = cf:PointToObjectSpace(origin), cf:VectorToObjectSpace(dir)
	local near, far = 0, math.huge
	for _, axis in { "X", "Y", "Z" } do
		local half = size[axis] / 2
		if math.abs(d[axis]) < 1e-6 then
			if math.abs(o[axis]) > half then
				return nil
			end
		else
			local a, b = (-half - o[axis]) / d[axis], (half - o[axis]) / d[axis]
			near = math.max(near, math.min(a, b))
			far = math.min(far, math.max(a, b))
		end
	end

	return near <= far and near or nil
end

function HitEditor.hitUnder(view, at, root, hits, isShown)
	local origin, dir = HitEditor.ray(view, at)
	local best, bestAt = nil, math.huge
	for i, hit in hits do
		if isShown(i, hit) then
			local cf, size = cframeOf(root, hit), sizeOf(hit)
			local t = hit.shape == "Ball" and rayBall(origin, dir, cf.Position, size.X / 2) or nil
			if hit.shape ~= "Ball" then
				t = rayBox(origin, dir, cf, size)
			end
			if t and t < bestAt then
				best, bestAt = i, t
			end
		end
	end

	return best
end

local function knobsOf(view, root, hit, mode)
	local cf, size = cframeOf(root, hit), sizeOf(hit)
	local gap = mode == "Move" and (view.camera.Position - cf.Position).Magnitude * ARROW or 0
	local out = {}
	for axis, info in AXES do
		for _, sign in { 1, -1 } do
			local dir = cf:VectorToWorldSpace(info.dir) * sign
			local face = cf.Position + dir * (size:Dot(info.dir) / 2)
			table.insert(out, {
				axis = axis,
				sign = sign,
				color = info.color,
				face = HitEditor.project(view, face),
				at = HitEditor.project(view, face + dir * gap)
			})
		end
	end

	return out
end

function HitEditor.knobUnder(view, at, root, hit, mode)
	local best, bestGap = nil, REACH
	for _, knob in knobsOf(view, root, hit, mode) do
		local gap = knob.at and (knob.at - at).Magnitude
		if gap and gap <= bestGap then
			best, bestGap = knob, gap
		end
	end

	return best
end

local function alongAxis(point, axis, origin, dir)
	local w = point - origin
	local b = axis:Dot(dir)
	local denom = 1 - b * b
	if denom < 0.002 then
		return nil
	end

	return (b * dir:Dot(w) - axis:Dot(w)) / denom
end

function HitEditor.dragKnob(view, at, root, hit, knob, mode, snap)
	local center = cframeOf(root, hit).Position
	local axis = root:VectorToWorldSpace(AXES[knob.axis].dir)
	local start = alongAxis(center, axis, HitEditor.ray(view, at))
	local size, offset = table.clone(hit.size), table.clone(hit.offset)

	return function(to)
		local now = start and alongAxis(center, axis, HitEditor.ray(view, to))
		if not now then
			return nil
		end

		local newSize, newOffset = table.clone(size), table.clone(offset)
		local moved = math.round((now - start) / snap) * snap
		if mode == "Move" then
			newOffset[knob.axis] = math.clamp(tidy(offset[knob.axis] + moved), -MAX_OFFSET, MAX_OFFSET)
		elseif hit.shape == "Ball" then
			local d = math.clamp(tidy(size[1] + moved * knob.sign * 2), MIN_SIZE, MAX_SIZE)
			newSize = { d, d, d }
		else
			local n = math.clamp(tidy(size[knob.axis] + moved * knob.sign), MIN_SIZE, MAX_SIZE)
			newSize[knob.axis] = n
			newOffset[knob.axis] = tidy(offset[knob.axis] + (n - size[knob.axis]) * knob.sign / 2)
		end

		return newSize, newOffset
	end
end

local function facingAxis(view, root)
	local best, bestDot = nil, -1
	for _, info in AXES do
		local axis = root:VectorToWorldSpace(info.dir)
		local dot = math.abs(axis:Dot(view.camera.LookVector))
		if dot > bestDot then
			best, bestDot = axis, dot
		end
	end

	return best
end

function HitEditor.dragBody(view, at, root, hit, snap)
	local center = cframeOf(root, hit).Position
	local normal = facingAxis(view, root)
	local offset = table.clone(hit.offset)

	local function onPlane(point)
		local origin, dir = HitEditor.ray(view, point)

		return origin + dir * ((center - origin):Dot(normal) / dir:Dot(normal))
	end

	local start = onPlane(at)

	return function(to)
		local moved = root:VectorToObjectSpace(onPlane(to) - start)
		local newOffset = {}
		for i, axis in { "X", "Y", "Z" } do
			local n = offset[i] + math.round(moved[axis] / snap) * snap
			newOffset[i] = math.clamp(tidy(n), -MAX_OFFSET, MAX_OFFSET)
		end

		return table.clone(hit.size), newOffset
	end
end

function HitEditor.fitZoom(hit, fov, viewSize)
	local offset = Vector3.new(hit.offset[1], hit.offset[2], hit.offset[3])
	local reach = offset.Magnitude + sizeOf(hit).Magnitude / (hit.shape == "Ball" and math.sqrt(3) or 1) / 2
	local half = math.rad(fov) / 2
	local narrow = math.min(1, viewSize.X / math.max(viewSize.Y, 1))

	return reach / math.sin(math.atan(math.tan(half) * narrow))
end

local function outlineOf(root, hit, view)
	local cf, size = cframeOf(root, hit), sizeOf(hit)
	local lines = {}
	if hit.shape == "Ball" then
		local camera = view.camera
		local last
		for i = 0, CIRCLE_POINTS do
			local angle = i / CIRCLE_POINTS * math.pi * 2
			local point = cf.Position
				+ camera.RightVector * math.cos(angle) * size.X / 2
				+ camera.UpVector * math.sin(angle) * size.X / 2
			if last then
				table.insert(lines, { last, point })
			end
			last = point
		end

		return lines
	end

	local corners = {}
	for _, x in { -0.5, 0.5 } do
		for _, y in { -0.5, 0.5 } do
			for _, z in { -0.5, 0.5 } do
				table.insert(corners, Vector3.new(x, y, z))
			end
		end
	end
	for i, a in corners do
		for j = i + 1, #corners do
			if (a - corners[j]).Magnitude < 1.01 then
				table.insert(lines, { cf:PointToWorldSpace(a * size), cf:PointToWorldSpace(corners[j] * size) })
			end
		end
	end

	return lines
end

function HitEditor.overlay(parent)
	local lines, knobs = {}, {}
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromScale(1, 1)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.ZIndex = 3
	holder.Parent = parent

	local used = 0
	local function line(from, to, color)
		if not from or not to then
			return
		end

		used += 1
		local frame = lines[used]
		if not frame then
			frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.BorderSizePixel = 0
			frame.Parent = holder
			lines[used] = frame
		end

		local gap = to - from
		local middle = (from + to) / 2
		frame.Position = UDim2.fromOffset(middle.X, middle.Y)
		frame.Size = UDim2.fromOffset(gap.Magnitude + 1, 1)
		frame.Rotation = math.deg(math.atan2(gap.Y, gap.X))
		frame.BackgroundColor3 = color
		frame.Visible = true
	end

	local function knob(i, info, mode)
		local frame = knobs[i]
		if not frame then
			frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.Size = UDim2.fromOffset(KNOB, KNOB)
			frame.BorderSizePixel = 0
			frame.ZIndex = 2
			local corner = Instance.new("UICorner")
			corner.Parent = frame
			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.new(0, 0, 0)
			stroke.Parent = frame
			frame.Parent = holder
			knobs[i] = frame
		end

		frame.Visible = info ~= nil and info.at ~= nil
		if frame.Visible then
			frame.Position = UDim2.fromOffset(info.at.X, info.at.Y)
			frame.BackgroundColor3 = info.color
			frame.UICorner.CornerRadius = UDim.new(0, mode == "Move" and KNOB or 2)
		end
	end

	local function draw(view, root, hit, mode, color)
		used = 0
		if hit then
			for _, pair in outlineOf(root, hit, view) do
				line(HitEditor.project(view, pair[1]), HitEditor.project(view, pair[2]), color)
			end
		end

		local list = hit and knobsOf(view, root, hit, mode) or {}
		for i = 1, 6 do
			local info = list[i]
			if info and mode == "Move" then
				line(info.face, info.at, info.color)
			end
			knob(i, info, mode)
		end

		for i = used + 1, #lines do
			lines[i].Visible = false
		end
	end

	return draw
end

return HitEditor
