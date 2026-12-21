-- Tab
-- A button in the tab column plus its page of two scrolling columns.
-- Container: ReplicatedStorage.Sense

local Groupbox = require(script.Parent.Groupbox)
local Icons = require(script.Parent.Icons)
local Texture = require(script.Parent.Texture)
local Theme = require(script.Parent.Theme)
local Types = require(script.Parent.Types)
local Util = require(script.Parent.Util)

local TAB_HEIGHT = 54
local HOVER_COLOR = Color3.fromRGB(150, 150, 150)
local SCROLL_INSET = 10

local create = Util.create

local Tab = {}
Tab.__index = Tab

local function createColumn(page: Instance, isLeft: boolean): ScrollingFrame
	local column: ScrollingFrame = create("ScrollingFrame", {
		Name = if isLeft then "Left" else "Right",
		Position = UDim2.new(if isLeft then 0 else 0.5, 0, 0, SCROLL_INSET),
		Size = UDim2.new(0.5, 0, 1, -SCROLL_INSET * 2),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.WindowBorderLight,
		Parent = page,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 18)
		}),
	})
	Util.padding(column, 20 - SCROLL_INSET, if isLeft then 10 else 20, 16 - SCROLL_INSET, if isLeft then 20 else 10)
	return column
end

function Tab.new(window: any, options: Types.TabOptions): any
	local self: any = setmetatable({}, Tab)
	self.Window = window
	self.Library = window.Library
	self.Name = options.Name
	self.Selected = false

	local button = create("TextButton", {
		Name = options.Name,
		Size = UDim2.new(1, 0, 0, TAB_HEIGHT),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 1,
		Text = "",
		ClipsDescendants = true,
		LayoutOrder = #window.Tabs + 1,
		Parent = window.TabList,
	})
	self.Button = button

	self.Lines = {
		create("Frame", {
			Size = UDim2.new(1, 0, 0, 1), 
			BackgroundColor3 = Theme.BorderLight, 
			Visible = false, 
			Parent = button
		}),

		create("Frame", {
			Position = UDim2.new(0, 0, 1, -1),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Theme.BorderLight,
			Visible = false,
			Parent = button,
		}),
	}

	local top = window.TabTop + #window.Tabs * TAB_HEIGHT

	self.Texture = Texture.label(window.Library, {
		Position = UDim2.fromOffset(0, -(top % Texture.Size)),
		Size = UDim2.new(1, 0, 1, Texture.Size),
		ZIndex = 0,
		Visible = false,
		Parent = button,
	})

	local icon = options.Icon
	if icon and Icons.has(icon) then
		local holder = Icons.render(icon, Theme.TextDark)
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Position = UDim2.fromScale(0.5, 0.5)
		holder.Parent = button
		self.SetColor = function(color: Color3)
			Icons.setColor(holder, color)
		end
	elseif icon and string.find(icon, "rbxasset", 1, true) then
		local image = create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(28, 28),
			BackgroundTransparency = 1,
			Image = icon,
			ImageColor3 = Theme.TextDark,
			Parent = button,
		})
		self.SetColor = function(color: Color3)
			image.ImageColor3 = color
		end
	else
		if icon then
			warn(`[Sense] Unknown tab icon "{icon}", showing the name instead`)
		end

		local label = Util.label({
			Size = UDim2.fromScale(1, 1),
			Text = options.Name,
			FontFace = Theme.FontBold,
			TextColor3 = Theme.TextDark,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = button,
		})

		self.SetColor = function(color: Color3)
			label.TextColor3 = color
		end
	end

	local page = create("Frame", {
		Name = options.Name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})
	window.Library:Extend():Add(page)

	self.Page = page
	self.Left = createColumn(page, true)
	self.Right = createColumn(page, false)

	window.Library:Connect(button.Activated, function()
		window:SelectTab(self)
	end)

	window.Library:Connect(button.MouseEnter, function()
		if not self.Selected then
			self.SetColor(HOVER_COLOR)
		end
	end)

	window.Library:Connect(button.MouseLeave, function()
		if not self.Selected then
			self.SetColor(Theme.TextDark)
		end
	end)

	return self
end

function Tab.SetSelected(self: any, selected: boolean)
	self.Selected = selected
	self.Button.BackgroundTransparency = if selected then 0 else 1

	for _, line in self.Lines do
		line.Visible = selected
	end

	if self.Texture then
		self.Texture.Visible = selected
	end

	self.SetColor(if selected then Theme.Text else Theme.TextDark)
	self.Page.Parent = if selected then self.Window.Pages else nil
end

function Tab.AddGroupbox(self: any, options: Types.GroupboxOptions): any
	return Groupbox.new(self, options)
end

return Tab
