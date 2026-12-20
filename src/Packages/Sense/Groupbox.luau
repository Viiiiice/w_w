-- Groupbox
-- A bordered box with its title sitting on the top border. Holds the elements.
-- Container: ReplicatedStorage.Sense

local Elements = script.Parent.Elements
local Button = require(Elements.Button)
local Dropdown = require(Elements.Dropdown)
local Label = require(Elements.Label)
local Slider = require(Elements.Slider)
local Textbox = require(Elements.Textbox)
local Toggle = require(Elements.Toggle)

local Theme = require(script.Parent.Theme)
local Types = require(script.Parent.Types)
local Util = require(script.Parent.Util)

local create = Util.create

local Groupbox = {}
Groupbox.__index = Groupbox

-- A full-width frame that grows with its content and pads it by `pad` pixels.
local function autoFrame(parent: Instance, color: Color3, pad: number): Frame
	local frame = create("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = color,
		Parent = parent,
	})
	Util.padding(frame, pad, pad, pad, pad)
	return frame
end

function Groupbox.new(tab: any, options: Types.GroupboxOptions): any
	local self: any = setmetatable({}, Groupbox)
	self.Tab = tab
	self.Window = tab.Window
	self.Library = tab.Library
	self.Name = options.Name
	self._order = 0

	local column = if options.Side == "Right" then tab.Right else tab.Left
	local count = 0
	for _, child in column:GetChildren() do
		if child:IsA("Frame") then
			count += 1
		end
	end

	local holder = create("Frame", {
		Name = options.Name,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = count + 1,
		Parent = column,
	})

	-- Dark outer border, light inner border, then the body.
	local outer = autoFrame(holder, Theme.BorderDark, 1)
	local border = autoFrame(outer, Theme.BorderLight, 1)
	local body = create("Frame", {
		Name = "Body",
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Groupbox,
		Parent = border,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6)
		}),
	})
	Util.padding(body, 16, 10, 14, 10)
	self.Body = body

	local cut = create("Frame", {
		Name = "Title",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.fromOffset(0, 2),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Theme.Groupbox,
		ZIndex = 2,
		Parent = holder,
	})
	Util.padding(cut, 0, 3, 0, 3)
	Util.label({
		Position = UDim2.fromOffset(0, -6),
		Size = UDim2.fromOffset(0, 12),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = options.Name,
		FontFace = Theme.FontBold,
		Parent = cut,
	})

	return self
end

function Groupbox.AddToggle(self: any, options: Types.ToggleOptions): any
	return Toggle(self, options)
end

function Groupbox.AddSlider(self: any, options: Types.SliderOptions): any
	return Slider(self, options)
end

function Groupbox.AddDropdown(self: any, options: Types.DropdownOptions): any
	return Dropdown(self, options)
end

function Groupbox.AddButton(self: any, options: Types.ButtonOptions): any
	return Button(self, options)
end

function Groupbox.AddTextbox(self: any, options: Types.TextboxOptions): any
	return Textbox(self, options)
end

function Groupbox.AddLabel(self: any, options: Types.LabelOptions): any
	return Label(self, options)
end

function Groupbox.AddKeybind(self: any, options: Types.KeybindOptions): any
	local label = Label(self, {
		Text = options.Text or "Keybind"
	})

	label:AddKeybind(options)
	return label.Addons[#label.Addons]
end

function Groupbox.AddColorPicker(self: any, options: Types.ColorPickerOptions): any
	local label = Label(self, {
		Text = options.Text or "Color"
	})
	label:AddColorPicker(options)

	return label.Addons[#label.Addons]
end

function Groupbox.AddDivider(self: any)
	self._order += 1

	create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.BorderLight,
		LayoutOrder = self._order,
		Parent = self.Body,
	})
end

return Groupbox
