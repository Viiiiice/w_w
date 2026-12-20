-- Button
-- A flat bordered button that runs a callback.
-- Container: ReplicatedStorage.Sense.Elements

local Base = require(script.Parent.Base)
local Theme = require(script.Parent.Parent.Theme)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)

local create = Util.create

return function(groupbox: any, options: Types.ButtonOptions): any
	local library = groupbox.Library
	local element = Base.new(groupbox, "Button", nil, nil)
	local row = Base.row(groupbox, 25)

	local button = create("TextButton", {
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -36, 1, 0),
		BackgroundColor3 = Theme.Outline,
		Text = "",
		Parent = row,
	})
	local border = Util.inset(button, 1, Theme.BorderLight)
	local face = Util.inset(border, 1, Theme.ButtonTop)
	local gradient = Util.gradient(face, Theme.ButtonTop, Theme.ButtonBottom)

	local label = Util.label({
		Size = UDim2.fromScale(1, 1),
		Text = options.Text,
		FontFace = Theme.FontBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = face,
	})

	-- Flip the gradient while held so the button looks pressed.
	library:Connect(button.MouseButton1Down, function()
		gradient.Rotation = -90
	end)
	
	library:Connect(button.MouseButton1Up, function()
		gradient.Rotation = 90
	end)

	library:Connect(button.MouseLeave, function()
		gradient.Rotation = 90
	end)

	library:Connect(button.Activated, function()
		task.spawn(element.Changed.Fire, element.Changed)
	end)

	function element:SetText(text: string)
		label.Text = text
	end

	if options.Callback then
		element:OnChanged(options.Callback)
	end

	return element
end
