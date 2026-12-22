-- Dropdown
-- A flat box that opens a list. Single-select stores a string, Multi stores {[option] = true}.
-- Container: ReplicatedStorage.Sense.Elements

local Base = require(script.Parent.Base)
local Scroll = require(script.Parent.Parent.Scroll)
local Theme = require(script.Parent.Parent.Theme)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)

local OPTION_HEIGHT = 18
local MAX_VISIBLE_OPTIONS = 8

local create = Util.create

return function(groupbox: any, options: Types.DropdownOptions): any
	local library = groupbox.Library
	local multi = options.Multi == true
	local choices: {string} = table.clone(options.Options)

	-- Turns a string / array / set into the stored representation.
	local function normalize(value: any): any
		if not multi then
			return if typeof(value) == "string" and table.find(choices, value) then value else nil
		end

		local set: {[string]: boolean} = {}
		if typeof(value) == "table" then
			for key, item in value do
				if typeof(key) == "number" and typeof(item) == "string" then
					set[item] = true
				elseif typeof(key) == "string" and item == true then
					set[key] = true
				end
			end
		elseif typeof(value) == "string" then
			set[value] = true
		end

		return set
	end

	local element = Base.new(groupbox, "Dropdown", options.Flag, normalize(options.Default))
	local row = Base.row(groupbox, 38)

	Util.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -36, 0, 12),
		Text = options.Text,
		Parent = row,
	})

	local box = create("TextButton", {
		Position = UDim2.fromOffset(18, 16),
		Size = UDim2.new(1, -36, 0, 20),
		BackgroundColor3 = Theme.Outline,
		Text = "",
		Parent = row,
	})
	local face = Util.inset(box, 1, Theme.ControlTop)
	Util.gradient(face, Theme.ControlTop, Theme.ControlBottom)

	local display = Util.label({
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -26, 1, 0),
		TextColor3 = Theme.TextDim,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = face,
	})
	local arrow = Util.arrow(face, Theme.TextDim)
	arrow.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Position = UDim2.new(1, -7, 0.5, 0)

	-- The list lives on the overlay so the groupbox and window never clip it.
	local popup = create("Frame", {
		Name = "DropdownList",
		BackgroundColor3 = Theme.Outline,
		Visible = false,
		Parent = library.Overlay,
	})
	local inner = Util.inset(popup, 1, Theme.Popup)
	local list = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		Parent = inner,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
	})
	Scroll.attach(library, list, inner, false)

	local empty = Util.label({
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 0, OPTION_HEIGHT),
		Text = "Nothing here yet",
		TextColor3 = Theme.TextDark,
		Visible = false,
		Parent = inner,
	})

	local function isSelected(option: string): boolean
		if multi then
			return element.Value[option] == true
		end
		
		return element.Value == option
	end

	local function refresh()
		if multi then
			local selected = {}

			for _, option in choices do
				if element.Value[option] then
					table.insert(selected, option)
				end
			end
			display.Text = if #selected > 0 then table.concat(selected, ", ") else "-"
		else
			display.Text = element.Value or "-"
		end

		for _, child in list:GetChildren() do
			if child:IsA("TextButton") then
				local selected = isSelected(child.Name)
				child.TextColor3 = if selected then Theme.Accent else Theme.Text
				child.FontFace = if selected then Theme.FontBold else Theme.Font
			end
		end
	end

	function element:Set(value: any, silent: boolean?)
		self:_commit(normalize(value), silent)
		refresh()
	end

	local optionTrove = library:Extend()

	local function buildOptions()
		optionTrove:Clean()

		for index, option in choices do
			local item = create("TextButton", {
				Name = option,
				Size = UDim2.new(1, 0, 0, OPTION_HEIGHT),
				BackgroundColor3 = Theme.Popup,
				Text = option,
				FontFace = Theme.Font,
				TextSize = Theme.TextSize,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = index,
				Parent = list,
			})
			optionTrove:Add(item)
			Util.padding(item, 0, 8, 0, 8)
			optionTrove:Connect(item.MouseEnter, function()
				item.BackgroundColor3 = Theme.PopupHover
			end)

			optionTrove:Connect(item.MouseLeave, function()
				item.BackgroundColor3 = Theme.Popup
			end)

			optionTrove:Connect(item.Activated, function()
				if multi then
					local nextValue = table.clone(element.Value)
					nextValue[option] = if nextValue[option] then nil else true
					element:Set(nextValue)
				else
					element:Set(option)
					library:ClosePopup()
				end
			end)
		end

		refresh()
	end

	-- Replaces the option list. Selections that no longer exist are dropped.
	function element:SetOptions(newOptions: {string})
		choices = table.clone(newOptions)
		buildOptions()

		self:Set(self.Value, true)
	end

	library:Connect(box.Activated, function()
		if library:IsPopupOpen(popup) then
			library:ClosePopup()
			return
		end

		-- Lets the owner refresh the options right before the list opens.
		if element.BeforeOpen then
			element.BeforeOpen(element)
		end

		empty.Visible = #choices == 0

		-- Opens downwards, or upwards when the list would run off the bottom of the screen.
		local height = math.clamp(#choices, 1, MAX_VISIBLE_OPTIONS) * OPTION_HEIGHT + 2
		local origin = box.AbsolutePosition - library.Overlay.AbsolutePosition
		local top = origin.Y + box.AbsoluteSize.Y + 1
		if top + height > library.Overlay.AbsoluteSize.Y and origin.Y - height - 1 >= 0 then
			top = origin.Y - height - 1
		end

		popup.Position = UDim2.fromOffset(origin.X, top)
		popup.Size = UDim2.fromOffset(box.AbsoluteSize.X, height)
		library:OpenPopup(popup, box)
	end)
	library:OnAccentChanged(refresh)

	if options.Callback then
		element:OnChanged(options.Callback)
	end

	buildOptions()
	Base.describe(groupbox, options.Description)

	return element
end
