-- Watermark
-- Small status box in the top-right corner: title | player | fps | time.
-- Container: ReplicatedStorage.Sense

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Theme = require(script.Parent.Theme)
local Types = require(script.Parent.Types)
local Util = require(script.Parent.Util)

local UPDATE_INTERVAL = 0.5

local create = Util.create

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
	root.Position = UDim2.new(1, -12, 0, 12)
	self.Root = root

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

	local function refresh(fps: number)
		label.Text = string.format(
			'<font color="#%s">%s</font> | %s | %d fps | %s',
			Theme.Accent:ToHex(),
			self.Title,
			player.Name,
			fps,
			os.date("%H:%M:%S")
		)
	end
	refresh(60)

	self._connection = library:Connect(RunService.RenderStepped, function(deltaTime: number)
		frames += 1
		elapsed += deltaTime
		if elapsed >= UPDATE_INTERVAL then
			refresh(math.round(frames / elapsed))
			frames, elapsed = 0, 0
		end
	end)

	return self
end

function Watermark.SetVisible(self: any, visible: boolean)
	self.Root.Visible = visible
end

function Watermark.Destroy(self: any)
	self.Library:Disconnect(self._connection)
	self.Root:Destroy()
end

return Watermark
