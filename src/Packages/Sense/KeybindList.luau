-- KeybindList
-- Draggable popout listing the bound keys: indicator, name, key and mode.
-- Container: ReplicatedStorage.Sense

local RunService = game:GetService("RunService")

local Theme = require(script.Parent.Theme)
local Types = require(script.Parent.Types)
local Util = require(script.Parent.Util)

local UPDATE_INTERVAL = 0.1
local WIDTH = 210
local ROW_HEIGHT = 16
local HEADER_HEIGHT = 22
local BORDER = 5

local MODE_NAMES: {[string]: string} = {
	Always = "always",
	Hold = "hold",
	Toggle = "toggle",
	OffHold = "off hold",
}

local create = Util.create

local lastPosition: UDim2? = nil

local KeybindList = {}
KeybindList.__index = KeybindList

local function isActive(bind: any): boolean
	-- A bind on a toggle is as active as the toggle, however it was switched.
	if bind.Parent.Type == "Toggle" then
		return bind.Parent.Value == true
	end

	return bind.Active == true
end

local function makeRow(body: Frame, order: number)
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = body,
	})
	local dot = create("Frame", {
		Position = UDim2.new(0, 8, 0.5, -3),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Theme.ControlOff,
		Parent = frame,
	})
	local name = Util.label({
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -110, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = frame,
	})
	local detail = Util.label({
		Position = UDim2.new(1, -96, 0, 0),
		Size = UDim2.new(0, 88, 1, 0),
		TextSize = 11,
		TextColor3 = Theme.TextDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = frame,
	})

	return { Frame = frame, Dot = dot, Name = name, Detail = detail }
end

function KeybindList.new(library: any, options: Types.KeybindListOptions): any
	local self: any = setmetatable({}, KeybindList)
	self.Library = library
	self.ActiveOnly = options.ActiveOnly == true

	local root = create("Frame", {
		Name = "KeybindList",
		Position = lastPosition or UDim2.new(0, 12, 0.4, 0),
		Size = UDim2.fromOffset(WIDTH, HEADER_HEIGHT + BORDER * 2),
		BackgroundColor3 = Theme.Outline,
		Active = true,
		Parent = library:GetGui(),
	})
	self.Root = root

	local light1 = Util.inset(root, 1, Theme.WindowBorderLight)
	local mid = Util.inset(light1, 1, Theme.WindowBorderMid)
	local light2 = Util.inset(mid, 2, Theme.WindowBorderLight)
	local body = Util.inset(light2, 1, Theme.Background)

	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = body,
	}, {
		create("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Theme.StripLeft),
				ColorSequenceKeypoint.new(0.5, Theme.StripMiddle),
				ColorSequenceKeypoint.new(1, Theme.StripRight),
			}),
		}),
	})
	Util.label({
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.new(1, 0, 0, HEADER_HEIGHT - 2),
		Text = "keybinds",
		FontFace = Theme.FontBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = body,
	})

	local list = create("Frame", {
		Position = UDim2.fromOffset(0, HEADER_HEIGHT - 1),
		Size = UDim2.new(1, 0, 1, -(HEADER_HEIGHT - 1)),
		BackgroundTransparency = 1,
		Parent = body,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	self._drag = library:Connect(root.InputBegan, function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local gui = library:GetGui()
		local startMouse = Util.mouse()
		local startPosition = root.AbsolutePosition - gui.AbsolutePosition

		Util.drag(library, function(mouse: Vector2)
			local delta = mouse - startMouse
			local bounds, size = gui.AbsoluteSize, root.AbsoluteSize
			local x = math.clamp(math.round(startPosition.X + delta.X), 0, math.max(0, bounds.X - size.X))
			local y = math.clamp(math.round(startPosition.Y + delta.Y), 0, math.max(0, bounds.Y - size.Y))
			root.Position = UDim2.fromOffset(x, y)
			lastPosition = root.Position
		end)
	end)

	local rows = {}

	local function refresh()
		local count = 0
		for _, bind in library._keybinds do
			local active = isActive(bind)
			local bound = bind.Value ~= Enum.KeyCode.Unknown or bind.Mode == "Always"
			if not bound or (self.ActiveOnly and not active) then
				continue
			end

			count += 1
			local row = rows[count]
			if not row then
				row = makeRow(list, count)
				rows[count] = row
			end

			local mode = MODE_NAMES[bind.Mode] or string.lower(bind.Mode)
			local key = if bind.Value == Enum.KeyCode.Unknown then "" else `[{bind.KeyText()}] `
			row.Frame.Visible = true
			row.Name.Text = bind.Name
			row.Name.TextColor3 = if active then Theme.Text else Theme.TextDim
			row.Detail.Text = key .. mode
			row.Dot.BackgroundColor3 = if active then Theme.Accent else Theme.ControlOff
		end

		for index = count + 1, #rows do
			rows[index].Frame.Visible = false
		end

		local rowsHeight = if count > 0 then count * ROW_HEIGHT + 4 else 0
		root.Size = UDim2.fromOffset(WIDTH, HEADER_HEIGHT + BORDER * 2 + rowsHeight)
	end
	refresh()

	local elapsed = 0
	self._connection = library:Connect(RunService.RenderStepped, function(deltaTime: number)
		elapsed += deltaTime
		if elapsed >= UPDATE_INTERVAL then
			elapsed = 0
			refresh()
		end
	end)

	return self
end

-- Where the user dragged it, or nil while it sits in its default spot.
function KeybindList.getPosition(): Types.WatermarkPosition?
	if not lastPosition then
		return nil
	end

	return {
		X = lastPosition.X.Offset,
		Y = lastPosition.Y.Offset
	}
end

function KeybindList.setPosition(library: any, position: Types.WatermarkPosition): UDim2
	local bounds = library:GetGui().AbsoluteSize
	local x = tonumber(position.X) or 12
	local y = tonumber(position.Y) or 12

	if bounds.X > 0 and bounds.Y > 0 then
		x = math.clamp(x, 0, math.max(0, bounds.X - WIDTH))
		y = math.clamp(y, 0, math.max(0, bounds.Y - HEADER_HEIGHT))
	end

	local spot = UDim2.fromOffset(math.round(x), math.round(y))
	lastPosition = spot

	return spot
end

function KeybindList.Destroy(self: any)
	self.Library:Disconnect(self._connection)
	self.Library:Disconnect(self._drag)
	self.Root:Destroy()
end

return KeybindList
