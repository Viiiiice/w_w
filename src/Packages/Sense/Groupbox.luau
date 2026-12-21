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
local Base = require(Elements.Base)

local Scroll = require(script.Parent.Scroll)
local Theme = require(script.Parent.Theme)
local Types = require(script.Parent.Types)
local Util = require(script.Parent.Util)

local PADDING_TOP = 16
local PADDING_BOTTOM = 14
local BORDER = 2
local CLIP = 6

local create = Util.create

local Groupbox = {}
Groupbox.__index = Groupbox

function Groupbox.new(tab: any, options: Types.GroupboxOptions): any
	local self: any = setmetatable({}, Groupbox)
	self.Tab = tab
	self.Window = tab.Window
	self.Library = tab.Library
	self.Name = options.Name
	self._order = 0

	local side = if options.Side == "Right" then "Right" else "Left"
	local list = tab.Boxes[side]

	local holder = create("Frame", {
		Name = options.Name,
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundColor3 = Theme.BorderDark,
		LayoutOrder = #list + 1,
		Parent = tab[side],
	})
	self.Holder = holder

	local border = Util.inset(holder, 1, Theme.BorderLight)
	local inner = Util.inset(border, 1, Theme.Groupbox)

	local body = create("ScrollingFrame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, CLIP),
		Size = UDim2.new(1, 0, 1, -CLIP),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		Parent = inner,
	})
	Util.padding(body, PADDING_TOP - CLIP, 10, PADDING_BOTTOM, 10)
	self.Body = body

	local layout = create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = body,
	})
	self.Layout = layout

	Scroll.attach(self.Library, body, inner, true)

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

	self.Library:Connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		body.CanvasSize = UDim2.fromOffset(0, math.ceil(layout.AbsoluteContentSize.Y) + PADDING_TOP - CLIP + PADDING_BOTTOM)
		tab:Relayout()
	end)

	table.insert(list, self)
	table.insert(self.Library._search, {
		Text = options.Name,
		Tab = tab,
		Groupbox = self,
		Row = holder,
	})

	tab:Relayout()
	return self
end

function Groupbox.GetHeight(self: any): number
	return BORDER * 2 + PADDING_TOP + PADDING_BOTTOM + math.ceil(self.Layout.AbsoluteContentSize.Y)
end

function Groupbox.SetHeight(self: any, height: number)
	self.Holder.Size = UDim2.new(1, 0, 0, height)
end

function Groupbox._index(self: any, text: string?, element: any): any
	if text and text ~= "" then
		table.insert(self.Library._search, {
			Text = text,
			Tab = self.Tab,
			Groupbox = self,
			Row = self._lastRow,
			Element = element,
		})
	end

	return element
end

function Groupbox.AddToggle(self: any, options: Types.ToggleOptions): any
	return self:_index(options.Text, Toggle(self, options))
end

function Groupbox.AddSlider(self: any, options: Types.SliderOptions): any
	return self:_index(options.Text, Slider(self, options))
end

function Groupbox.AddDropdown(self: any, options: Types.DropdownOptions): any
	return self:_index(options.Text, Dropdown(self, options))
end

function Groupbox.AddButton(self: any, options: Types.ButtonOptions): any
	return self:_index(options.Text, Button(self, options))
end

function Groupbox.AddTextbox(self: any, options: Types.TextboxOptions): any
	return self:_index(options.Text, Textbox(self, options))
end

function Groupbox.AddLabel(self: any, options: Types.LabelOptions): any
	return self:_index(options.Text, Label(self, options))
end

function Groupbox.AddFrame(self: any, height: number): Frame
	return Base.row(self, height)
end

function Groupbox.AddKeybind(self: any, options: Types.KeybindOptions): any
	local label = self:_index(options.Text or "Keybind", Label(self, {
		Text = options.Text or "Keybind"
	}))

	label:AddKeybind(options)
	return label.Addons[#label.Addons]
end

function Groupbox.AddColorPicker(self: any, options: Types.ColorPickerOptions): any
	local label = self:_index(options.Text or "Color", Label(self, {
		Text = options.Text or "Color"
	}))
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
