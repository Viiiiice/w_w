-- Toggle
-- A small square checkbox with a label. Supports :AddKeybind() and :AddColorPicker().
-- Container: ReplicatedStorage.Sense.Elements

local Addons = require(script.Parent.Addons)
local Base = require(script.Parent.Base)
local Theme = require(script.Parent.Parent.Theme)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)

local create = Util.create

return function(groupbox: any, options: Types.ToggleOptions): any
	local library = groupbox.Library
	local element = Base.new(groupbox, "Toggle", options.Flag, options.Default == true)
	element.Text = options.Text
	local row = Base.row(groupbox, 14)

	local button = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})

	local box = create("Frame", {
		Position = UDim2.new(0, 0, 0.5, -4),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = Theme.Outline,
		Parent = row,
	})
	local fill = Util.inset(box, 1, Theme.ControlOff)
	Util.shade(fill)

	Util.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -18, 1, 0),
		Text = options.Text,
		Parent = row,
	})

	local function refresh()
		fill.BackgroundColor3 = if element.Value then Theme.Accent else Theme.ControlOff
	end

	function element:Set(value: boolean, silent: boolean?)
		self:_commit(value == true, silent)
		
		refresh()
	end

	library:Connect(button.Activated, function()
		element:Set(not element.Value)
	end)

	library:OnAccentChanged(refresh)

	Addons.attach(element, row)
	if options.Callback then
		element:OnChanged(options.Callback)
	end

	refresh()
	Base.describe(groupbox, options.Description)

	return element
end
