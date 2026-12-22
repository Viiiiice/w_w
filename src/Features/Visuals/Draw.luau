local Services = require("Util/Services")
local Esp = require("Features/Visuals/Esp")

local UserInputService = Services.UserInputService

local Immediate = DrawingImmediate

local OUTLINE = Color3.new(0, 0, 0)
local WIDTH_RATIO = 0.55
local CORNER_RATIO = 0.25
local FILL_OPACITY = 0.15
local BAR_GAP = 6
local UP = Vector3.yAxis

local Draw = {
	available = Immediate ~= nil
}

local settings = Esp.settings
local trove
local window
local paintTrove

local function wants(opts)
	return opts.enabled and (opts.boxes or opts.tracers)
end

local function menuBounds()
	if not window or not window.Visible then
		return nil
	end

	local root = window.Root
	local low = root.AbsolutePosition

	return low, low + root.AbsoluteSize
end

local function overlaps(position, size, low, high)
	return position.X - BAR_GAP < high.X and position.X + size.X > low.X and position.Y < high.Y and position.Y + size.Y > low.Y
end

local function span(p, q, t0, t1)
	if p == 0 then
		if q < 0 then
			return nil
		end

		return t0, t1
	end

	local t = q / p
	if p < 0 then
		t0 = math.max(t0, t)
	else
		t1 = math.min(t1, t)
	end

	if t0 > t1 then
		return nil
	end

	return t0, t1
end

local function line(a, b, color, low, high)
	if not low then
		Immediate.Line(a, b, color, 1, 1)
		return
	end

	local d = b - a
	local t0, t1 = span(-d.X, a.X - low.X, 0, 1)
	if t0 then
		t0, t1 = span(d.X, high.X - a.X, t0, t1)
	end
	if t0 then
		t0, t1 = span(-d.Y, a.Y - low.Y, t0, t1)
	end
	if t0 then
		t0, t1 = span(d.Y, high.Y - a.Y, t0, t1)
	end

	if not t0 then
		Immediate.Line(a, b, color, 1, 1)
		return
	end

	if t0 > 0 then
		Immediate.Line(a, a + d * t0, color, 1, 1)
	end
	if t1 < 1 then
		Immediate.Line(a + d * t1, b, color, 1, 1)
	end
end

local function corner(x, y, dx, dy, length, color, thickness)
	local point = Vector2.new(x, y)
	Immediate.Line(point, Vector2.new(x + dx * length, y), color, 1, thickness)
	Immediate.Line(point, Vector2.new(x, y + dy * length), color, 1, thickness)
end

local function corners(position, size, color, thickness)
	local x, y = position.X, position.Y
	local w, h = size.X, size.Y
	local length = math.max(math.round(math.min(w, h) * CORNER_RATIO), 2)

	corner(x, y, 1, 1, length, color, thickness)
	corner(x + w, y, -1, 1, length, color, thickness)
	corner(x, y + h, 1, -1, length, color, thickness)
	corner(x + w, y + h, -1, -1, length, color, thickness)
end

local function box(opts, position, size, color, fillColor)
	if opts.boxFill then
		Immediate.FilledRectangle(position, size, fillColor, FILL_OPACITY, 0)
	end

	if opts.boxStyle == "Corners" then
		corners(position, size, OUTLINE, 3)
		corners(position, size, color, 1)
	else
		Immediate.Rectangle(position, size, OUTLINE, 1, 0, 3)
		Immediate.Rectangle(position, size, color, 1, 0, 1)
	end
end

local function healthBar(humanoid, position, size, high)
	local fraction = humanoid.MaxHealth > 0 and math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1) or 0
	local filled = math.round(size.Y * fraction)

	Immediate.FilledRectangle(Vector2.new(position.X - BAR_GAP, position.Y - 1), Vector2.new(4, size.Y + 2), OUTLINE, 1, 0)
	if filled > 0 then
		Immediate.FilledRectangle(Vector2.new(position.X - BAR_GAP + 1, position.Y + size.Y - filled), Vector2.new(2, filled), Esp.healthColor(fraction, high), 1, 0)
	end
end

local function tracerOrigin(camera)
	local viewport = camera.ViewportSize
	if settings.tracerFrom == "Mouse" then
		return UserInputService:GetMouseLocation()
	elseif settings.tracerFrom == "Center" then
		return viewport / 2
	end

	return Vector2.new(viewport.X / 2, viewport.Y)
end

local function drawEntry(entry, camera, origin, low, high)
	local opts = entry.opts
	if not (opts.boxes or opts.tracers) then
		return
	end

	local root, head, humanoid = entry.root, entry.head, entry.humanoid
	local legs = if humanoid.RigType == Enum.HumanoidRigType.R6 then 2 else humanoid.HipHeight
	local top = camera:WorldToViewportPoint(head.Position + UP * (head.Size.Y / 2))
	local bottom = camera:WorldToViewportPoint(root.Position - UP * (root.Size.Y / 2 + legs))
	if top.Z <= 0 or bottom.Z <= 0 then
		return
	end

	local height = math.max(math.round(bottom.Y - top.Y), 4)
	local width = math.max(math.round(height * WIDTH_RATIO), 3)
	local position = Vector2.new(math.round((top.X + bottom.X) / 2 - width / 2), math.round(top.Y))
	local size = Vector2.new(width, height)
	local colors = entry.colors

	if opts.tracers then
		line(origin, Vector2.new(position.X + width / 2, position.Y + height), colors.tracers, low, high)
	end

	if opts.boxes and not (low and overlaps(position, size, low, high)) then
		box(opts, position, size, colors.boxes, colors.boxFill)
		if opts.boxHealth then
			healthBar(humanoid, position, size, colors.boxHealth)
		end
	end
end

local function paint()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local origin = tracerOrigin(camera)
	local low, high = menuBounds()
	local range = settings.range

	for _, entry in Esp.entries do
		if entry.distance <= range and entry.root.Parent then
			drawEntry(entry, camera, origin, low, high)
		end
	end
end

function Draw.refresh()
	if not Immediate or not trove then
		return
	end

	local want = settings.enabled and (wants(settings.players) or wants(settings.npcs))
	if want and not paintTrove then
		paintTrove = trove:Extend()
		paintTrove:Add(Immediate.GetPaint(0):Connect(paint), "Disconnect")
	elseif not want and paintTrove then
		trove:Remove(paintTrove)
		paintTrove = nil
	end
end

function Draw.start(parentTrove, menu)
	trove = parentTrove
	window = menu
	trove:Add(function()
		paintTrove = nil
	end)
	Draw.refresh()
end

return Draw
