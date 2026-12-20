-- Textbox
-- A labelled single-line text input. The value commits when focus is lost.
-- Container: ReplicatedStorage.Sense.Elements

local Base = require(script.Parent.Base)
local Theme = require(script.Parent.Parent.Theme)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)

local create = Util.create

return function(groupbox: any, options: Types.TextboxOptions): any
	local library = groupbox.Library
	local element = Base.new(groupbox, "Textbox", options.Flag, options.Default or "")
	local row = Base.row(groupbox, 38)

	Util.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -36, 0, 12),
		Text = options.Text,
		Parent = row,
	})

	local box = create("Frame", {
		Position = UDim2.fromOffset(18, 16),
		Size = UDim2.new(1, -36, 0, 20),
		BackgroundColor3 = Theme.Outline,
		Parent = row,
	})
	local face = Util.inset(box, 1, Theme.ControlTop)
	Util.gradient(face, Theme.ControlTop, Theme.ControlBottom)

	local input = create("TextBox", {
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		FontFace = Theme.Font,
		TextSize = Theme.TextSize,
		TextColor3 = Theme.Text,
		PlaceholderColor3 = Theme.TextDark,
		PlaceholderText = options.Placeholder or "",
		Text = element.Value,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Parent = face,
	})

	function element:Set(value: string, silent: boolean?)
		local text = tostring(value)
		input.Text = text
		
		self:_commit(text, silent)
	end

	library:Connect(input.FocusLost, function()
		if input.Text ~= element.Value then
			element:Set(input.Text)
		end
	end)

	if options.Callback then
		element:OnChanged(options.Callback)
	end

	return element
end
