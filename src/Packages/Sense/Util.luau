-- Util
-- Small instance-building helpers shared by every module.
-- Container: ReplicatedStorage.Sense

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Theme)

local Util = {}

-- Creates an instance, applies props (Parent last) and parents the children to it.
function Util.create(className: string, props: {[string]: any}?, children: {Instance}?): any
	local instance: any = Instance.new(className)

	if instance:IsA("GuiObject") then
		instance.BorderSizePixel = 0
	end

	if instance:IsA("GuiButton") then
		instance.AutoButtonColor = false
	end

	local parent: Instance? = nil
	if props then
		for key, value in props do
			if key == "Parent" then
				parent = value
			else
				instance[key] = value
			end
		end
	end

	if children then
		for _, child in children do
			child.Parent = instance
		end
	end

	if parent then
		instance.Parent = parent
	end

	return instance
end

-- A frame inset by `pixels` on every side of its parent. Nest these to draw crisp 1px borders.
function Util.inset(parent: Instance, pixels: number, color: Color3): Frame
	return Util.create("Frame", {
		Position = UDim2.fromOffset(pixels, pixels),
		Size = UDim2.new(1, -pixels * 2, 1, -pixels * 2),
		BackgroundColor3 = color,
		Parent = parent,
	})
end

-- A text label with the library defaults; props override them.
function Util.label(props: {[string]: any}): TextLabel
	local merged: {[string]: any} = {
		BackgroundTransparency = 1,
		FontFace = Theme.Font,
		TextSize = Theme.TextSize,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 12),
	}

	for key, value in props do
		merged[key] = value
	end

	return Util.create("TextLabel", merged)
end

-- Vertical two-colour gradient. The frame's BackgroundColor3 is forced to white so the colours show as given.
function Util.gradient(frame: GuiObject, top: Color3, bottom: Color3): UIGradient
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	return Util.create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(top, bottom),
		Parent = frame,
	})
end

-- Darkens the lower half of a frame, keeping its BackgroundColor3 as the base (used for accent fills).
function Util.shade(frame: GuiObject): UIGradient
	return Util.create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(165, 165, 165)),
		Parent = frame,
	})
end

function Util.padding(parent: Instance, top: number, right: number, bottom: number, left: number): UIPadding
	return Util.create("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingRight = UDim.new(0, right),
		PaddingBottom = UDim.new(0, bottom),
		PaddingLeft = UDim.new(0, left),
		Parent = parent,
	})
end

-- A tiny 5x3 arrow built from frames, so it stays pixel-crisp. Points down unless `up` is true.
function Util.arrow(parent: Instance, color: Color3, up: boolean?): Frame
	local holder = Util.create("Frame", {
		Size = UDim2.fromOffset(5, 3),
		BackgroundTransparency = 1,
		Parent = parent,
	})

	for row = 0, 2 do
		Util.create("Frame", {
			Position = UDim2.fromOffset(row, if up then 2 - row else row),
			Size = UDim2.fromOffset(5 - row * 2, 1),
			BackgroundColor3 = color,
			Parent = holder,
		})
	end

	return holder
end

-- Mouse position in the same space as AbsolutePosition. GetMouseLocation() counts from the very top of
-- the screen, while AbsolutePosition has the top-bar inset subtracted, so remove the inset here.
function Util.mouse(): Vector2
	local topLeftInset = GuiService:GetGuiInset()

	return UserInputService:GetMouseLocation() - topLeftInset
end

-- Calls step(mouse) now and on every frame the mouse has moved, until the left button is released.
-- The per-frame connection only exists while something is being dragged.
function Util.drag(library: any, step: (mouse: Vector2) -> ())
	local trove = library:Extend()
	local last = Util.mouse()
	step(last)

	trove:Connect(RunService.RenderStepped, function()
		local mouse = Util.mouse()
		if mouse ~= last then
			last = mouse
			step(mouse)
		end
	end)

	trove:Connect(UserInputService.InputEnded, function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			library:Disconnect(trove)
		end
	end)
end

function Util.isInside(gui: GuiObject, point: Vector2): boolean
	local position, size = gui.AbsolutePosition, gui.AbsoluteSize

	return point.X >= position.X and point.X <= position.X + size.X and point.Y >= position.Y and point.Y <= position.Y + size.Y
end

function Util.tween(instance: Instance, duration: number, props: {[string]: any}): Tween
	local tween = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tween:Play()
	
	return tween
end

return Util
