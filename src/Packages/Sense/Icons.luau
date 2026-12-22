-- Icons
-- Built-in tab icons, drawn from shapes at the exact size they are shown so they stay sharp at any tab height.
-- Container: ReplicatedStorage.Sense

local Texture = require(script.Parent.Texture)
local Util = require(script.Parent.Util)

local UNITS = 28
local LEVELS = 8
local SETTLE_TIME = 0.15

local Icons = {}

local gear = {
	{"circle", 14, 14, 9.2},
}

for index = 0, 7 do
	table.insert(gear, {"spoke", 14, 14, index * math.pi / 4, 6, 12.6, 4.4})
end

table.insert(gear, {"cut", {"circle", 14, 14, 4}})

Icons.Shapes = {
	crosshair = {
		{"ring", 14, 14, 6.5, 2},
		{"rect", 13, 1, 2, 6.5},
		{"rect", 13, 20.5, 2, 6.5},
		{"rect", 1, 13, 6.5, 2},
		{"rect", 20.5, 13, 6.5, 2},
		{"circle", 14, 14, 1.5},
	},

	eye = {
		{"lens", 14, 14, 14.06, 5.36, 1.8},
		{"ring", 14, 14, 3.6, 1.6},
		{"circle", 14, 14, 1.4},
	},

	globe = {
		{"ring", 14, 14, 10.1, 2},
		{"ellipse", 14, 14, 4.2, 10.1, 1.6},
		{"rect", 3, 13, 22, 2},
		{"rect", 3, 7.8, 22, 1.6},
		{"rect", 3, 18.6, 22, 1.6},
		{"clip", {"circle", 14, 14, 11.1}},
	},

	gear = gear,

	user = {
		{"circle", 14, 9, 5.4},
		{"circle", 14, 27.25, 11},
		{"cut", {"rect", 0, 27.25, 28, 2}},
	},

	sliders = {
		{"rect", 3, 6, 22, 2},
		{"rect", 3, 13, 22, 2},
		{"rect", 3, 20, 22, 2},
		{"cut", {"circle", 9, 7, 3.4}},
		{"cut", {"circle", 19, 14, 3.4}},
		{"cut", {"circle", 12, 21, 3.4}},
		{"ring", 9, 7, 2.6, 1.6},
		{"ring", 19, 14, 2.6, 1.6},
		{"ring", 12, 21, 2.6, 1.6},
	},

	bolt = {
		{"poly", {16, 2, 16, 11.2, 22, 11.2, 10.8, 25.8, 12.3, 15.5, 6, 15.5}},
	},

	list = {
		{"circle", 5.5, 7, 1.8},
		{"circle", 5.5, 14, 1.8},
		{"circle", 5.5, 21, 1.8},
		{"rect", 10, 5.75, 15, 2.5},
		{"rect", 10, 12.75, 15, 2.5},
		{"rect", 10, 19.75, 15, 2.5},
	},

	shield = {
		{"path", {14, 3.7, 9.9, 4.9, 5.5, 6.6, 5.5, 13, 6, 15.2, 7, 17.7, 8.4, 20, 10.2, 22, 12, 23.4, 14, 24.4, 16, 23.4, 17.8, 22, 19.6, 20, 21, 17.7, 22, 15.2, 22.5, 13, 22.5, 6.6, 18.1, 4.9}, 3},
		{"rect", 13, 4, 2, 20},
	},

	house = {
		{"poly", {14, 2.6, 26.2, 13.6, 24.6, 15.4, 14, 5.9, 3.4, 15.4, 1.8, 13.6}},
		{"poly", {14, 7.6, 22, 14.8, 22, 24, 6, 24, 6, 14.8}},
		{"rect", 20, 4, 2.667, 6.5},
		{"cut", {"rect", 12, 17.333, 4, 8}},
	},

	clock = {
		{"ring", 14, 15.5, 9.4, 2},
		{"rect", 11, 2, 6, 2},
		{"rect", 13, 2, 2, 4.5},
		{"line", 21, 7.2, 22.8, 5.4, 2},
		{"rect", 13, 9.5, 2, 7},
		{"line", 14, 15.5, 17.6, 18.2, 2},
	},

	film = {
		{"rect", 2, 5, 24, 18},
		{"cut", {"rect", 8, 7, 12, 14}},
		{"cut", {"rect", 4, 7, 2, 2}},
		{"cut", {"rect", 4, 11, 2, 2}},
		{"cut", {"rect", 4, 15, 2, 2}},
		{"cut", {"rect", 4, 19, 2, 2}},
		{"cut", {"rect", 22, 7, 2, 2}},
		{"cut", {"rect", 22, 11, 2, 2}},
		{"cut", {"rect", 22, 15, 2, 2}},
		{"cut", {"rect", 22, 19, 2, 2}},
		{"poly", {11.5, 9.8, 18, 14, 11.5, 18.2}},
	},

	dumbbell = {
		{"rect", 2, 9.333, 2.667, 9.333},
		{"rect", 5.333, 6.667, 4, 14.667},
		{"rect", 9.333, 12.667, 9.333, 2.667},
		{"rect", 18.667, 6.667, 4, 14.667},
		{"rect", 23.333, 9.333, 2.667, 9.333},
	},

	search = {
		{"ring", 11.5, 11.5, 7.6, 2.3},
		{"line", 18, 18, 24.2, 24.2, 3},
	},
}

local function length(x: number, y: number): number
	return math.sqrt(x * x + y * y)
end

local function segment(x: number, y: number, ax: number, ay: number, bx: number, by: number): number
	local dx, dy = bx - ax, by - ay
	local t = math.clamp(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1)

	return length(x - ax - dx * t, y - ay - dy * t)
end

local function box(x: number, y: number, halfWidth: number, halfHeight: number): number
	local qx = math.abs(x) - halfWidth
	local qy = math.abs(y) - halfHeight

	return length(math.max(qx, 0), math.max(qy, 0)) + math.min(math.max(qx, qy), 0)
end

local function outline(points: {number}, x: number, y: number): (number, boolean)
	local count = #points
	local nearest = math.huge
	local inside = false
	local bx, by = points[count - 1], points[count]

	for index = 1, count, 2 do
		local ax, ay = points[index], points[index + 1]
		nearest = math.min(nearest, segment(x, y, ax, ay, bx, by))

		if (ay > y) ~= (by > y) and x < (bx - ax) * (y - ay) / (by - ay) + ax then
			inside = not inside
		end

		bx, by = ax, ay
	end

	return nearest, inside
end

local Distance = {
	circle = function(s: {any}, x: number, y: number): number
		return length(x - s[2], y - s[3]) - s[4]
	end,

	ring = function(s: {any}, x: number, y: number): number
		return math.abs(length(x - s[2], y - s[3]) - s[4]) - s[5] / 2
	end,

	line = function(s: {any}, x: number, y: number): number
		return segment(x, y, s[2], s[3], s[4], s[5]) - s[6] / 2
	end,

	rect = function(s: {any}, x: number, y: number): number
		return box(x - s[2] - s[4] / 2, y - s[3] - s[5] / 2, s[4] / 2, s[5] / 2)
	end,

	poly = function(s: {any}, x: number, y: number): number
		local nearest, inside = outline(s[2], x, y)
		return if inside then -nearest else nearest
	end,

	path = function(s: {any}, x: number, y: number): number
		local nearest = outline(s[2], x, y)
		return nearest - s[3] / 2
	end,

	lens = function(s: {any}, x: number, y: number): number
		local edge = math.max(length(x - s[2], y - s[3] - s[5]), length(x - s[2], y - s[3] + s[5])) - s[4]
		return math.abs(edge + s[6] / 2) - s[6] / 2
	end,

	ellipse = function(s: {any}, x: number, y: number): number
		local a, b = s[4], s[5]
		local dx, dy = x - s[2], y - s[3]
		local g = length(dx / a, dy / b)

		if g < 1e-6 then
			return math.min(a, b) - s[6] / 2
		end

		return math.abs((g - 1) / length(dx / (a * a) / g, dy / (b * b) / g)) - s[6] / 2
	end,

	spoke = function(s: {any}, x: number, y: number): number
		local cos, sin = math.cos(s[4]), math.sin(s[4])
		local dx, dy = x - s[2], y - s[3]
		return box(dx * cos + dy * sin - (s[5] + s[6]) / 2, dy * cos - dx * sin, (s[6] - s[5]) / 2, s[7] / 2)
	end,
}

local function field(shapes: {any}, x: number, y: number): number
	local result = math.huge

	for _, shape in shapes do
		local kind = shape[1]

		if kind == "cut" then
			result = math.max(result, -Distance[shape[2][1]](shape[2], x, y))
		elseif kind == "clip" then
			result = math.max(result, Distance[shape[2][1]](shape[2], x, y))
		else
			result = math.min(result, Distance[kind](shape, x, y))
		end
	end

	return result
end

local function draw(shapes: {any}, size: number, offsetX: number, offsetY: number): {{number}}
	local scale = UNITS / size
	local grid = {}

	for py = 0, size - 1 do
		local row = table.create(size, 0)

		for px = 0, size - 1 do
			local distance = field(shapes, (px + 0.5 + offsetX) * scale, (py + 0.5 + offsetY) * scale) / scale
			row[px + 1] = math.clamp(0.5 - distance, 0, 1)
		end

		grid[py + 1] = row
	end

	return grid
end

local function blur(grid: {{number}}): number
	local total = 0

	for _, row in grid do
		for _, alpha in row do
			total += alpha * (1 - alpha)
		end
	end

	return total
end

local function snap(edges: {number}, size: number): number
	local best, bestCost = 0, math.huge

	for _, offset in {0, 0.5} do
		local cost = 0

		for _, edge in edges do
			local at = edge * size / UNITS - offset
			cost += math.abs(at - math.round(at))
		end

		if cost < bestCost - 1e-6 then
			best, bestCost = offset, cost
		end
	end

	return best
end

local rasters = {}

function Icons.has(name: string): boolean
	return Icons.Shapes[name] ~= nil
end

function Icons.raster(name: string, size: number): {{number}}
	local key = `{name}-{size}`
	if rasters[key] then
		return rasters[key]
	end

	local shapes = Icons.Shapes[name]
	local grid = draw(shapes, size, 0, 0)
	local xs, ys = {}, {}

	for _, shape in shapes do
		if shape[1] == "rect" then
			table.insert(xs, shape[2])
			table.insert(xs, shape[2] + shape[4])
			table.insert(ys, shape[3])
			table.insert(ys, shape[3] + shape[5])
		end
	end

	local offsetX, offsetY = snap(xs, size), snap(ys, size)
	if offsetX ~= 0 or offsetY ~= 0 then
		local shifted = draw(shapes, size, offsetX, offsetY)
		if blur(shifted) < blur(grid) then
			grid = shifted
		end
	end

	rasters[key] = grid

	return grid
end

function Icons.render(name: string, color: Color3, size: number?): Frame
	local pixels = size or UNITS
	local grid = Icons.raster(name, pixels)
	local holder: Frame = Util.create("Frame", {
		Name = name,
		Size = UDim2.fromOffset(pixels, pixels),
		BackgroundTransparency = 1,
	})

	for y, row in grid do
		local x = 1

		while x <= pixels do
			local level = math.round(row[x] * LEVELS)
			local runEnd = x

			while runEnd < pixels and math.round(row[runEnd + 1] * LEVELS) == level do
				runEnd += 1
			end

			if level > 0 then
				Util.create("Frame", {
					Position = UDim2.fromOffset(x - 1, y - 1),
					Size = UDim2.fromOffset(runEnd - x + 1, 1),
					BackgroundColor3 = color,
					BackgroundTransparency = 1 - level / LEVELS,
					Parent = holder,
				})
			end

			x = runEnd + 1
		end
	end

	return holder
end

function Icons.setColor(holder: Frame, color: Color3)
	for _, pixel in holder:GetChildren() do
		if pixel:IsA("Frame") then
			pixel.BackgroundColor3 = color
		end
	end
end

local function png(name: string, size: number): string
	local rows = {}

	for _, line in Icons.raster(name, size) do
		local row = table.create(size)

		for x, alpha in line do
			row[x] = string.char(255, 255, 255, math.round(alpha * 255))
		end

		table.insert(rows, table.concat(row))
	end

	return Texture.encode(size, size, rows)
end

function Icons.image(library: any, name: string, size: number): string?
	local cache = library._icons
	local key = `{name}-{size}`

	if cache[key] == nil then
		local ok, asset = pcall(Texture.asset, library, `icon-{key}.png`, function()
			return png(name, size)
		end)

		cache[key] = if ok and asset then asset else false
	end

	return cache[key] or nil
end

function Icons.create(library: any, name: string, color: Color3): {[string]: any}
	local holder = Util.create("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(UNITS, UNITS),
		BackgroundTransparency = 1,
	})

	local current = color
	local view: GuiObject? = nil
	local shown = 0
	local version = 0

	local function build(size: number)
		shown = size

		if view then
			view:Destroy()
		end

		local asset = Icons.image(library, name, size)
		if asset then
			view = Util.create("ImageLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Image = asset,
				ImageColor3 = current,
				Parent = holder,
			})
		else
			local frames = Icons.render(name, current, size)
			frames.Parent = holder
			view = frames
		end
	end

	return {
		Object = holder,

		SetColor = function(value: Color3)
			current = value

			if view and view:IsA("ImageLabel") then
				view.ImageColor3 = value
			elseif view then
				Icons.setColor(view :: Frame, value)
			end
		end,

		SetSize = function(pixels: number)
			local size = math.max(math.round(pixels), 1)
			holder.Size = UDim2.fromOffset(size, size)
			version += 1

			if size == shown then
				return
			end

			if shown == 0 then
				build(size)
				return
			end

			local mine = version
			task.delay(SETTLE_TIME, function()
				if mine == version and holder.Parent then
					build(size)
				end
			end)
		end,
	}
end

return Icons
