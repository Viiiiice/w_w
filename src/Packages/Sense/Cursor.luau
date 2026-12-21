local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local Cursor = {}

local HEIGHT = 16

local function fillRows()
	local rows = {}

	for y = 0, HEIGHT do
		rows[y] = {
			math.floor(y * 6 / 16 + 0.5),
			math.floor(math.min(y * 16 / 6, 22 - y) + 0.5)
		}
	end

	return rows
end

local function outlineRows(fill)
	local rows = {}

	for y = -1, HEIGHT + 1 do
		local left, right

		for near = y - 1, y + 1 do
			local row = fill[near]
			if row then
				left = math.min(left or row[1], row[1])
				right = math.max(right or row[2], row[2])
			end
		end

		rows[y] = {
			left - 1,
			right + 1
		}
	end

	return rows
end

local function drawRows(parent, rows, color, zIndex)
	local frames = {}

	for y, row in rows do
		table.insert(frames, Util.create("Frame", {
			Position = UDim2.fromOffset(row[1], y),
			Size = UDim2.fromOffset(row[2] - row[1] + 1, 1),
			BackgroundColor3 = color,
			ZIndex = zIndex,
			Parent = parent
		}))
	end

	return frames
end

function Cursor.attach(library, parent)
	local gui = library._trove:Add(Util.create("ScreenGui", {
		Name = "SenseCursor",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 100000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parent
	}))

	local container = Util.create("Frame", {
		Name = "Cursor",
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = gui
	})

	local fill = fillRows()
	drawRows(container, outlineRows(fill), Theme.Outline, 1)
	local fills = drawRows(container, fill, Theme.Accent, 2)

	library:OnAccentChanged(function(color)
		for _, frame in fills do
			frame.BackgroundColor3 = color
		end
	end)

	local follow

	return function(active)
		if active == (follow ~= nil) then
			return
		end

		if not active then
			library:Disconnect(follow)
			follow = nil
			container.Visible = false

			return
		end

		local last
		follow = library:Extend()
		follow:Connect(RunService.RenderStepped, function()
			local show = not UserInputService.MouseIconEnabled
			container.Visible = show

			if not show then
				return
			end

			local mouse = UserInputService:GetMouseLocation()
			if mouse ~= last then
				last = mouse
				container.Position = UDim2.fromOffset(math.round(mouse.X), math.round(mouse.Y))
			end
		end)
	end
end

return Cursor
