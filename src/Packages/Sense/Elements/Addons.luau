-- Addons
-- Gives a row element :AddKeybind() and :AddColorPicker(), which place small widgets on its right side.
-- Container: ReplicatedStorage.Sense.Elements

local ColorPicker = require(script.Parent.ColorPicker)
local Keybind = require(script.Parent.Keybind)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)

local Addons = {}

function Addons.attach(element: any, row: Frame)
	element.Addons = {}

	local holder: Frame? = nil
	local function getHolder(): Frame
		if holder then
			return holder
		end
		local created: Frame = Util.create("Frame", {
			Name = "Addons",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -18, 0, 0),
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = row,
		}, {
			Util.create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			}),
		})
		holder = created
		
		return created
	end

	-- Both return the parent element so calls can be chained; the addon itself is in element.Addons.
	function element:AddKeybind(options: Types.KeybindOptions)
		table.insert(self.Addons, Keybind(self, getHolder(), options))

		return self
	end

	function element:AddColorPicker(options: Types.ColorPickerOptions)
		table.insert(self.Addons, ColorPicker(self, getHolder(), options))

		return self
	end
end

return Addons
