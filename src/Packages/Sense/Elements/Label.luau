-- Label
-- A line of text. Supports :AddKeybind() and :AddColorPicker() on its right side.
-- Container: ReplicatedStorage.Sense.Elements

local Addons = require(script.Parent.Addons)
local Base = require(script.Parent.Base)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)

return function(groupbox: any, options: Types.LabelOptions): any
	local element = Base.new(groupbox, "Label", nil, options.Text)
	element.Text = options.Text
	local row = Base.row(groupbox, 14)

	local label = Util.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -18, 1, 0),
		Text = options.Text,
		Parent = row,
	})

	if options.Wrap then
		row.AutomaticSize = Enum.AutomaticSize.Y
		label.Size = UDim2.new(1, -18, 0, 14)
		label.AutomaticSize = Enum.AutomaticSize.Y
		label.TextWrapped = true
	end

	function element:Set(text: string)
		self.Value = text
		label.Text = text
	end

	Addons.attach(element, row)
	return element
end
