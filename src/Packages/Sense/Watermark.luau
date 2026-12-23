-- Watermark
-- Small status box in the top-right corner: title | player | fps | time, then the status if one is set.
-- Container: ReplicatedStorage.Sense

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Theme = require(script.Parent.Theme)
local Types = require(script.Parent.Types)
local Util = require(script.Parent.Util)

local UPDATE_INTERVAL = 0.5
local EDGE_WIDTH = 200
local EDGE_HEIGHT = 30

local create = Util.create

local lastPosition: UDim2? = nil

local Watermark = {}
Watermark.__index = Watermark

local function autoFrame(parent: Instance, color: Color3, pad: number): Frame
	local frame = create("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = color,
		Parent = parent,
	})
	Util.padding(frame, pad, pad, pad, pad)

	return frame
end

function Watermark.new(library: any, options: Types.WatermarkOptions): any
	local self: any = setmetatable({}, Watermark)
	self.Library = library
	self.Title = options.Title or "sense"

	local root = autoFrame(library:GetGui(), Theme.Outline, 1)
	root.Name = "Watermark"
	root.AnchorPoint = Vector2.new(1, 0)
	root.Position = lastPosition or UDim2.new(1, -12, 0, 12)
	root.Active = true
	self.Root = root

	self._drag = library:Connect(root.InputBegan, function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local gui = library:GetGui()
		local startMouse = Util.mouse()
		local startPosition = root.AbsolutePosition - gui.AbsolutePosition + Vector2.new(root.AbsoluteSize.X, 0)

		Util.drag(library, function(mouse: Vector2)
			local delta = mouse - startMouse
			local bounds, size = gui.AbsoluteSize, root.AbsoluteSize
			local x = math.clamp(math.round(startPosition.X + delta.X), size.X, math.max(size.X, bounds.X))
			local y = math.clamp(math.round(startPosition.Y + delta.Y), 0, math.max(0, bounds.Y - size.Y))
			root.Position = UDim2.new(1, x - bounds.X, 0, y)
			lastPosition = root.Position
		end)
	end)

	local light1 = autoFrame(root, Theme.WindowBorderLight, 1)
	local mid = autoFrame(light1, Theme.WindowBorderMid, 2)
	local light2 = autoFrame(mid, Theme.WindowBorderLight, 1)
	local body = create("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Theme.Background,
		Parent = light2,
	})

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

	local label = Util.label({
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		RichText = true,
		Text = "",
		Parent = body,
	})
	Util.padding(label, 6, 8, 5, 8)

	local player = Players.LocalPlayer :: Player
	local frames, elapsed = 0, 0

	self._fps = 60

	function self.Refresh()
		local text = string.format(
			'<font color="#%s">%s</font> | %s | %d fps | %s',
			Theme.Accent:ToHex(),
			self.Title,
			player.Name,
			self._fps,
			os.date("%H:%M:%S")
		)

		local status: Types.WatermarkStatus? = library._watermarkStatus
		if status and status.Active then
			text ..= string.format(' | <font color="#%s"><b>%s</b></font>', Theme.Accent:ToHex(), status.Text)
		elseif status then
			text ..= " | " .. status.Text
		end
		label.Text = text
	end
	self.Refresh()

	self._connection = library:Connect(RunService.RenderStepped, function(deltaTime: number)
		frames += 1
		elapsed += deltaTime
		if elapsed >= UPDATE_INTERVAL then
			self._fps = math.round(frames / elapsed)
			self.Refresh()
			frames, elapsed = 0, 0
		end
	end)

	return self
end

-- Where the user dragged it, or nil while it sits in its default spot.
function Watermark.getPosition(): Types.WatermarkPosition?
	if not lastPosition then
		return nil
	end

	return {
		X = -lastPosition.X.Offset,
		Y = lastPosition.Y.Offset
	}
end

function Watermark.setPosition(library: any, position: Types.WatermarkPosition): UDim2
	local bounds = library:GetGui().AbsoluteSize
	local x = tonumber(position.X) or 12
	local y = tonumber(position.Y) or 12

	if bounds.X > 0 and bounds.Y > 0 then
		x = math.clamp(x, 0, math.max(0, bounds.X - EDGE_WIDTH))
		y = math.clamp(y, 0, math.max(0, bounds.Y - EDGE_HEIGHT))
	end

	local spot = UDim2.new(1, -math.round(x), 0, math.round(y))
	lastPosition = spot

	return spot
end

function Watermark.SetVisible(self: any, visible: boolean)
	self.Root.Visible = visible
end

function Watermark.Destroy(self: any)
	self.Library:Disconnect(self._connection)
	self.Library:Disconnect(self._drag)
	self.Root:Destroy()
end

return Watermark
