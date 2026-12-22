-- Slider
-- A thin bar with the current value printed under the end of the fill.
-- Container: ReplicatedStorage.Sense.Elements

local Base = require(script.Parent.Base)
local Theme = require(script.Parent.Parent.Theme)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)

local MAX_DECIMALS = 4

local create = Util.create

return function(groupbox: any, options: Types.SliderOptions): any
	local library = groupbox.Library
	local min, max = options.Min, options.Max
	local step = options.Step or 1
	local suffix = options.Suffix or ""

	-- Number of decimals needed to print a multiple of `step` exactly.
	local decimals = 0
	while decimals < MAX_DECIMALS do
		local scaled = step * 10 ^ decimals
		if math.abs(scaled - math.round(scaled)) < 1e-6 then
			break
		end

		decimals += 1
	end

	local valueFormat = `%.{decimals}f`
	
	local function snap(value: number): number
		value = min + math.round((math.clamp(value, min, max) - min) / step) * step
		local scale = 10 ^ decimals

		return math.clamp(math.round(value * scale) / scale, min, max)
	end

	local element = Base.new(groupbox, "Slider", options.Flag, snap(options.Default or min))
	local row = Base.row(groupbox, 30)

	Util.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -36, 0, 12),
		Text = options.Text,
		Parent = row,
	})

	local bar = create("TextButton", {
		Position = UDim2.fromOffset(18, 16),
		Size = UDim2.new(1, -36, 0, 7),
		BackgroundColor3 = Theme.Outline,
		Text = "",
		Parent = row,
	})
	local track = Util.inset(bar, 1, Theme.SliderTop)
	Util.gradient(track, Theme.SliderTop, Theme.SliderBottom)

	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.Accent,
		Parent = track,
	})
	Util.shade(fill)

	local valueLabel = Util.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.fromOffset(0, 12),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Theme.FontBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
		Parent = bar,
	})

	create("UIStroke", {
		Color = Theme.Outline, 
		Thickness = 1, 
		Parent = valueLabel
	})

	local function refresh()
		local alpha = if max > min then (element.Value - min) / (max - min) else 0
		fill.Size = UDim2.fromScale(alpha, 1)
		valueLabel.Position = UDim2.new(alpha, 0, 0, 2)
		valueLabel.Text = string.format(valueFormat, element.Value) .. suffix
	end

	function element:Set(value: number, silent: boolean?)
		local snapped = snap(value)
		if snapped == self.Value then
			refresh()
			return
		end

		self:_commit(snapped, silent)
		refresh()
	end

	local function updateFromMouse(mouse: Vector2)
		local alpha = math.clamp((mouse.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		element:Set(min + (max - min) * alpha)
	end

	library:Connect(bar.MouseButton1Down, function()
		Util.drag(library, updateFromMouse)
	end)

	library:OnAccentChanged(function(color: Color3)
		fill.BackgroundColor3 = color
	end)

	if options.Callback then
		element:OnChanged(options.Callback)
	end
	
	refresh()
	Base.describe(groupbox, options.Description)

	return element
end
