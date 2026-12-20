-- ColorPicker
-- A small colour swatch on the right of a row that opens a saturation/value square and a hue bar.
-- Container: ReplicatedStorage.Sense.Elements

local Base = require(script.Parent.Base)
local Theme = require(script.Parent.Parent.Theme)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)

local SQUARE_SIZE = 146
local HUE_WIDTH = 14
local GAP = 4
local POPUP_SIZE = Vector2.new(GAP * 3 + SQUARE_SIZE + HUE_WIDTH + 8, GAP * 2 + SQUARE_SIZE + 6)

local create = Util.create

local function hueSequence(): ColorSequence
	local keypoints = {}
	
	for index = 0, 6 do
		table.insert(keypoints, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV(index / 6, 1, 1)))
	end

	return ColorSequence.new(keypoints)
end

return function(parent: any, holder: Frame, options: Types.ColorPickerOptions): any
	local library = parent.Library
	local element = Base.new(parent.Groupbox, "ColorPicker", options.Flag, options.Default or Color3.new(1, 1, 1))
	-- Kept separately so hue survives when saturation or value hits zero.
	local hue, saturation, value = element.Value:ToHSV()

	----- Swatch -----
	local swatch = create("TextButton", {
		Size = UDim2.fromOffset(17, 9),
		BackgroundColor3 = Theme.Outline,
		Text = "",
		LayoutOrder = #parent.Addons + 1,
		Parent = holder,
	})
	local swatchFill = Util.inset(swatch, 1, element.Value)
	Util.shade(swatchFill)

	----- Popup -----
	local popup = create("Frame", {
		Name = "ColorPicker",
		Size = UDim2.fromOffset(POPUP_SIZE.X, POPUP_SIZE.Y),
		BackgroundColor3 = Theme.Outline,
		Visible = false,
		Active = true,
		Parent = library.Overlay,
	})
	local popupBorder = Util.inset(popup, 1, Theme.WindowBorderLight)
	local popupBody = Util.inset(popupBorder, 1, Theme.WindowBorderMid)

	-- Saturation (x) / value (y) square: hue colour, white fading right, black fading up.
	local squareBorder = create("Frame", {
		Position = UDim2.fromOffset(GAP, GAP),
		Size = UDim2.fromOffset(SQUARE_SIZE + 2, SQUARE_SIZE + 2),
		BackgroundColor3 = Theme.Outline,
		Parent = popupBody,
	})

	local square = create("TextButton", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.fromOffset(SQUARE_SIZE, SQUARE_SIZE),
		BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
		Text = "",
		Parent = squareBorder,
	})

	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = square,
	}, {
		create("UIGradient", {
			Transparency = NumberSequence.new(0, 1)
		}),
	})

	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		Parent = square,
	}, {
		create("UIGradient", {
			Rotation = 90, 
			Transparency = NumberSequence.new(1, 0)
		}),
	})

	local squareCursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(4, 4),
		BackgroundColor3 = Theme.Outline,
		ZIndex = 3,
		Parent = square,
	})
	Util.inset(squareCursor, 1, Color3.new(1, 1, 1))

	-- Hue bar.
	local hueBorder = create("Frame", {
		Position = UDim2.fromOffset(GAP * 2 + SQUARE_SIZE + 2, GAP),
		Size = UDim2.fromOffset(HUE_WIDTH + 2, SQUARE_SIZE + 2),
		BackgroundColor3 = Theme.Outline,
		Parent = popupBody,
	})
	local hueBar = create("TextButton", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.fromOffset(HUE_WIDTH, SQUARE_SIZE),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Text = "",
		Parent = hueBorder,
	}, {
		create("UIGradient", {
			Rotation = 90, 
			Color = hueSequence()
		}),
	})
	local hueCursor = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -1, 0, 0),
		Size = UDim2.new(1, 2, 0, 3),
		BackgroundColor3 = Theme.Outline,
		ZIndex = 3,
		Parent = hueBar,
	})
	Util.inset(hueCursor, 1, Color3.new(1, 1, 1))

	----- Behaviour -----
	local function refresh()
		swatchFill.BackgroundColor3 = element.Value
		square.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		squareCursor.Position = UDim2.fromScale(saturation, 1 - value)
		hueCursor.Position = UDim2.new(0, -1, hue, 0)
	end

	function element:Set(color: Color3, silent: boolean?)
		hue, saturation, value = color:ToHSV()
		self:_commit(color, silent)

		refresh()
	end

	local function apply()
		element:_commit(Color3.fromHSV(hue, saturation, value))

		refresh()
	end

	local function dragSquare(mouse: Vector2)
		saturation = math.clamp((mouse.X - square.AbsolutePosition.X) / square.AbsoluteSize.X, 0, 1)
		value = 1 - math.clamp((mouse.Y - square.AbsolutePosition.Y) / square.AbsoluteSize.Y, 0, 1)

		apply()
	end

	local function dragHue(mouse: Vector2)
		hue = math.clamp((mouse.Y - hueBar.AbsolutePosition.Y) / hueBar.AbsoluteSize.Y, 0, 1)
		apply()
	end

	library:Connect(square.MouseButton1Down, function()
		Util.drag(library, dragSquare)
	end)

	library:Connect(hueBar.MouseButton1Down, function()
		Util.drag(library, dragHue)
	end)

	library:Connect(swatch.Activated, function()
		if library:IsPopupOpen(popup) then
			library:ClosePopup()
			return
		end

		-- Open under the swatch, kept on screen.
		local screen = library.Overlay.AbsoluteSize
		local origin = swatch.AbsolutePosition - library.Overlay.AbsolutePosition
		local x = math.clamp(origin.X, 0, math.max(0, screen.X - POPUP_SIZE.X))
		local y = math.clamp(origin.Y + swatch.AbsoluteSize.Y + 3, 0, math.max(0, screen.Y - POPUP_SIZE.Y))
		popup.Position = UDim2.fromOffset(x, y)
		library:OpenPopup(popup, swatch)
	end)

	if options.Callback then
		element:OnChanged(options.Callback)
	end

	refresh()

	return element
end
