-- Window
-- The draggable, resizable frame with the gradient strip and the tab column.
-- Container: ReplicatedStorage.Sense

----- Services -----
local UserInputService = game:GetService("UserInputService")

----- Dependencies -----
local Search = require(script.Parent.Search)
local Tab = require(script.Parent.Tab)
local Texture = require(script.Parent.Texture)
local Theme = require(script.Parent.Theme)
local Types = require(script.Parent.Types)
local Util = require(script.Parent.Util)

----- Constants -----
local DEFAULT_SIZE = Vector2.new(660, 560)
local MIN_SIZE = Vector2.new(480, 360)
local SCREEN_MARGIN = 20
local TAB_WIDTH = 74
local STRIP_HEIGHT = 2
local TAB_PADDING = 10
local BORDER_SIZE = 6
local MIN_TAB = 36
local MAX_TAB = 120
local FADE_TIME = 0.15

local create = Util.create

local Window = {}
Window.__index = Window

-- Shrinks the starting size on small screens so the whole window, borders included, stays reachable.
local function fit(size: Vector2): Vector2
	local camera = workspace.CurrentCamera
	local screen = if camera then camera.ViewportSize else Vector2.zero
	if screen.X < MIN_SIZE.X or screen.Y < MIN_SIZE.Y then
		return size
	end

	return Vector2.new(
		math.clamp(size.X, MIN_SIZE.X, math.max(MIN_SIZE.X, screen.X - SCREEN_MARGIN)),
		math.clamp(size.Y, MIN_SIZE.Y, math.max(MIN_SIZE.Y, screen.Y - SCREEN_MARGIN))
	)
end

function Window.new(library: any, options: Types.WindowOptions): any
	local self: any = setmetatable({}, Window)
	self.Library = library
	self.Name = options.Name or "sense"
	self.Tabs = {}
	self.SelectedTab = nil
	self.Visible = true
	self.ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift

	local size = fit(options.Size or DEFAULT_SIZE)
	local gui = library:GetGui()

	-- CanvasGroup so the whole window can fade with GroupTransparency.
	local root = create("CanvasGroup", {
		Name = "Window",
		Size = UDim2.fromOffset(size.X, size.Y),
		Position = options.Position or UDim2.new(0.5, -size.X / 2, 0.5, -size.Y / 2),
		BackgroundColor3 = Theme.Outline,
		Parent = gui,
	})
	self.Root = root

	-- Border stack: black, light, 3px mid, light, then the background.
	local light1 = Util.inset(root, 1, Theme.WindowBorderLight)
	local mid = Util.inset(light1, 1, Theme.WindowBorderMid)
	local light2 = Util.inset(mid, 3, Theme.WindowBorderLight)
	local inner = Util.inset(light2, 1, Theme.Background)
	inner.ClipsDescendants = true
	self.Inner = inner

	Texture.label(library, {
		Name = "Texture",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
		Parent = inner,
	})

	-- Gradient strip across the top, with a darker second row.
	local strip = create("Frame", {
		Name = "Strip",
		Size = UDim2.new(1, 0, 0, STRIP_HEIGHT),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 5,
		Parent = inner,
	}, {
		create("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Theme.StripLeft),
				ColorSequenceKeypoint.new(0.5, Theme.StripMiddle),
				ColorSequenceKeypoint.new(1, Theme.StripRight),
			}),
		}),
	})
	create("Frame", {
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.5,
		Parent = strip,
	})

	-- Tab column on the left.
	local column = create("Frame", {
		Name = "TabColumn",
		Position = UDim2.fromOffset(0, STRIP_HEIGHT),
		Size = UDim2.new(0, TAB_WIDTH, 1, -STRIP_HEIGHT),
		BackgroundColor3 = Theme.TabBackground,
		Parent = inner,
	})
	create("Frame", {
		Name = "Separator",
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = Theme.BorderLight,
		Parent = column,
	})
	self.TabTop = STRIP_HEIGHT + TAB_PADDING
	self.TabList = create("Frame", {
		Name = "TabList",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = column,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		
		create("UIPadding", {
			PaddingTop = UDim.new(0, TAB_PADDING)
		}),
	})

	self.SearchHeight = 0
	if options.Search ~= false then
		Search.attach(self, column, inner, TAB_WIDTH, STRIP_HEIGHT, TAB_PADDING)
		self.SearchHeight = Search.Height
	end

	-- Pages sit to the right of the tab column. Active so clicks on them never start a window drag.
	local pages = create("Frame", {
		Name = "Pages",
		Position = UDim2.fromOffset(TAB_WIDTH, STRIP_HEIGHT),
		Size = UDim2.new(1, -TAB_WIDTH, 1, -STRIP_HEIGHT),
		BackgroundTransparency = 1,
		Active = true,
		Parent = inner,
	})
	self.Pages = pages

	-- Resize grip in the bottom-right corner.
	local grip = create("TextButton", {
		Name = "ResizeGrip",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 10,
		Parent = root,
	})

	----- Dragging and resizing -----
	library:Connect(grip.MouseButton1Down, function()
		local startMouse = Util.mouse()
		local startSize = root.AbsoluteSize

		Util.drag(library, function(mouse: Vector2)
			local delta = mouse - startMouse
			root.Size = UDim2.fromOffset(math.max(MIN_SIZE.X, math.round(startSize.X + delta.X)), math.max(MIN_SIZE.Y, math.round(startSize.Y + delta.Y)))
		end)
	end)

	library:Connect(root.InputBegan, function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local startMouse = Util.mouse()

		-- Only the border, strip and tab column drag the window; the pages hold the controls.
		if Util.isInside(pages, startMouse) or Util.isInside(grip, startMouse) then
			return
		end

		-- Offset-only and rounded from here on, so the window always sits on whole pixels.
		local startPosition = root.AbsolutePosition - gui.AbsolutePosition
		Util.drag(library, function(mouse: Vector2)
			local delta = mouse - startMouse
			root.Position = UDim2.fromOffset(math.round(startPosition.X + delta.X), math.round(startPosition.Y + delta.Y))
		end)
	end)

	library:Connect(root:GetPropertyChangedSignal("Size"), function()
		self:LayoutTabs()
	end)

	----- Toggle key -----
	library:Connect(UserInputService.InputBegan, function(input: InputObject)
		if input.KeyCode ~= self.ToggleKey or input.KeyCode == Enum.KeyCode.Unknown then
			return
		end

		if library.Binding or UserInputService:GetFocusedTextBox() then
			return
		end

		self:Toggle()
	end)

	return self
end

function Window.AddTab(self: any, options: Types.TabOptions): any
	local tab = Tab.new(self, options)
	table.insert(self.Tabs, tab)
	self:LayoutTabs()

	if not self.SelectedTab then
		self:SelectTab(tab)
	end

	return tab
end

function Window.LayoutTabs(self: any)
	local count = #self.Tabs
	if count == 0 then
		return
	end

	local height = self.Root.Size.Y.Offset - BORDER_SIZE * 2 - STRIP_HEIGHT
	local available = height - TAB_PADDING * 2 - self.SearchHeight
	local each = math.clamp(math.floor(available / count), MIN_TAB, MAX_TAB)
	local extra = if each < MAX_TAB and each * count < available then available - each * count else 0

	local top = self.TabTop
	for index, tab in self.Tabs do
		local size = each + (if index <= extra then 1 else 0)
		tab:SetHeight(size, top)
		top += size
	end
end

function Window.SelectTab(self: any, tab: any)
	self.Library:ClosePopup()

	for _, other in self.Tabs do
		other:SetSelected(other == tab)
	end

	self.SelectedTab = tab
end

function Window.SetVisible(self: any, visible: boolean)
	if self.Visible == visible then
		return
	end

	self.Visible = visible
	self.Library:ClosePopup()
	self.Library:UpdateModal()

	local root = self.Root
	if visible then
		root.Visible = true
	end

	Util.tween(root, FADE_TIME, {
		GroupTransparency = if visible then 0 else 1
	})

	if not visible then
		task.delay(FADE_TIME, function()
			if not self.Visible then
				root.Visible = false
			end
		end)
	end
end

function Window.Toggle(self: any)
	self:SetVisible(not self.Visible)
end

function Window.SetToggleKey(self: any, key: Enum.KeyCode)
	self.ToggleKey = key
end

return Window
