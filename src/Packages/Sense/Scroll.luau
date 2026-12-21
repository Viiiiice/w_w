-- Scroll
-- Gamesense-style scrollbar for a ScrollingFrame: a flat track, a draggable thumb and clickable arrows.
-- Container: ReplicatedStorage.Sense

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local WIDTH = 6
local STEP = 60
local MIN_THUMB = 12
local TWEEN_TIME = 0.12

local create = Util.create

local Scroll = {
	Width = WIDTH
}

local function limit(frame: ScrollingFrame): number
	return math.max(0, frame.AbsoluteCanvasSize.Y - frame.AbsoluteWindowSize.Y)
end

function Scroll.to(frame: ScrollingFrame, y: number)
	frame.CanvasPosition = Vector2.new(0, math.clamp(math.round(y), 0, limit(frame)))
end

function Scroll.by(frame: ScrollingFrame, delta: number)
	local target = math.clamp(math.round(frame.CanvasPosition.Y + delta), 0, limit(frame))

	Util.tween(frame, TWEEN_TIME, {
		CanvasPosition = Vector2.new(0, target)
	})
end

function Scroll.reveal(frame: ScrollingFrame, target: GuiObject)
	local top = target.AbsolutePosition.Y - frame.AbsolutePosition.Y + frame.CanvasPosition.Y
	local room = frame.AbsoluteWindowSize.Y - target.AbsoluteSize.Y

	Scroll.to(frame, top - math.max(0, room) / 2)
end

local function arrowButton(holder: GuiObject, up: boolean): TextButton
	local button = create("TextButton", {
		Name = if up then "ScrollUp" else "ScrollDown",
		AnchorPoint = Vector2.new(1, if up then 0 else 1),
		Position = UDim2.new(1, -(WIDTH + 1), if up then 0 else 1, if up then 2 else -2),
		Size = UDim2.fromOffset(13, 9),
		BackgroundTransparency = 1,
		Text = "",
		Visible = false,
		ZIndex = 3,
		Parent = holder,
	})

	local arrow = Util.arrow(button, Theme.Text, up)
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Position = UDim2.fromScale(0.5, 0.5)

	return button
end

function Scroll.attach(library: any, frame: ScrollingFrame, holder: GuiObject, arrows: boolean?): () -> ()
	frame.ScrollBarThickness = 0

	local track = create("TextButton", {
		Name = "ScrollTrack",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, WIDTH, 1, 0),
		BackgroundColor3 = Theme.ScrollTrack,
		Text = "",
		Visible = false,
		ZIndex = 3,
		Parent = holder,
	})

	local thumb = create("TextButton", {
		Name = "Thumb",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.fromOffset(WIDTH - 2, MIN_THUMB),
		BackgroundColor3 = Theme.ScrollThumb,
		Text = "",
		ZIndex = 3,
		Parent = track,
	})

	local up = if arrows then arrowButton(holder, true) else nil
	local down = if arrows then arrowButton(holder, false) else nil

	local function update()
		local view = frame.AbsoluteWindowSize.Y
		local canvas = frame.AbsoluteCanvasSize.Y
		local max = canvas - view
		local position = frame.CanvasPosition.Y
		local room = holder.AbsoluteSize.Y - 2
		local scrollable = max >= 1 and room >= MIN_THUMB

		track.Visible = scrollable

		if up and down then
			up.Visible = scrollable and position >= 1
			down.Visible = scrollable and position <= max - 1
		end

		if not scrollable then
			return
		end

		local size = math.clamp(math.round(room * view / canvas), MIN_THUMB, room)
		local offset = math.round((room - size) * math.clamp(position / max, 0, 1))

		thumb.Size = UDim2.fromOffset(WIDTH - 2, size)
		thumb.Position = UDim2.fromOffset(1, 1 + offset)
	end

	library:Connect(frame:GetPropertyChangedSignal("CanvasPosition"), update)
	library:Connect(frame:GetPropertyChangedSignal("AbsoluteCanvasSize"), update)
	library:Connect(frame:GetPropertyChangedSignal("AbsoluteWindowSize"), update)
	library:Connect(holder:GetPropertyChangedSignal("AbsoluteSize"), update)

	library:Connect(thumb.MouseButton1Down, function()
		local startMouse = Util.mouse().Y
		local startCanvas = frame.CanvasPosition.Y

		Util.drag(library, function(mouse: Vector2)
			local room = holder.AbsoluteSize.Y - 2 - thumb.AbsoluteSize.Y
			if room <= 0 then
				return
			end

			Scroll.to(frame, startCanvas + (mouse.Y - startMouse) * limit(frame) / room)
		end)
	end)

	library:Connect(track.MouseButton1Down, function()
		local page = frame.AbsoluteWindowSize.Y * 0.8
		local above = Util.mouse().Y < thumb.AbsolutePosition.Y

		Scroll.by(frame, if above then -page else page)
	end)

	if up and down then
		library:Connect(up.Activated, function()
			Scroll.by(frame, -STEP)
		end)

		library:Connect(down.Activated, function()
			Scroll.by(frame, STEP)
		end)
	end

	update()
	return update
end

return Scroll
