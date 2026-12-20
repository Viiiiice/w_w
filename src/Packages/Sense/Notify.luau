-- Notify
-- Stack of short messages in the top-left corner, below Roblox's top bar, styled like the window border.
-- Container: ReplicatedStorage.Sense

local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local Types = require(script.Parent.Types)
local Util = require(script.Parent.Util)

local DEFAULT_TIME = 3
local FADE_TIME = 0.2
local HOLD_TIME = 0.15
local FADE_OUT_TIME = 0.35
local WIDTH = 240
local MAX_SHOWN = 6
local INNER_WIDTH = WIDTH - 4
local MARGIN = 12

local create = Util.create

local order = 0

local function topInset(): number
	local ok, inset = pcall(function()
		return GuiService.TopbarInset
	end)

	if ok and inset then
		return inset.Max.Y
	end

	return GuiService:GetGuiInset().Y
end

local function place(holder: Frame)
	local top = topInset() + MARGIN
	holder.Position = UDim2.fromOffset(MARGIN, top)
	holder.Size = UDim2.new(0, WIDTH, 1, -(top + MARGIN))
end

local function getHolder(library: any): Frame
	local gui = library:GetGui()
	local existing = gui:FindFirstChild("Notifications")
	if existing then
		return existing :: Frame
	end

	local holder = create("Frame", {
		Name = "Notifications",
		BackgroundTransparency = 1,
		ZIndex = 50,
		Parent = gui,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6)
		}),
	})
	place(holder)
	local ok, changed = pcall(GuiService.GetPropertyChangedSignal, GuiService, "TopbarInset")
	if ok then
		library:Connect(changed, function()
			place(holder)
		end)
	end

	return holder
end

return function(library: any, options: Types.NotifyOptions)
	order += 1
	local holder = getHolder(library)
	local duration = options.Time or DEFAULT_TIME

	local items = {}
	for _, child in holder:GetChildren() do
		if child:IsA("Frame") then
			table.insert(items, child)
		end
	end

	if #items >= MAX_SHOWN then
		table.sort(items, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		
		items[1]:Destroy()
	end

	local item = create("Frame", {
		Size = UDim2.fromOffset(WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = holder,
	})
	local root = create("CanvasGroup", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Outline,
		GroupTransparency = 1,
		Parent = item,
	})
	Util.padding(root, 1, 1, 1, 1)
	local border = create("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.WindowBorderLight,
		Parent = root,
	})
	Util.padding(border, 1, 1, 1, 1)
	local body = create("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Background,
		Parent = border,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3)
		}),
	})
	Util.padding(body, 7, 8, 7, 10)

	create("Frame", {
		Size = UDim2.new(0, 2, 1, 0),
		BackgroundColor3 = Theme.Accent,
		ZIndex = 2,
		Parent = border,
	})

	if options.Title and options.Title ~= "" then
		Util.label({
			Size = UDim2.new(1, 0, 0, 12),
			Text = options.Title,
			FontFace = Theme.FontBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 1,
			Parent = body,
		})
	end
	if options.Text and options.Text ~= "" then
		Util.label({
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = options.Text,
			TextColor3 = Theme.TextDim,
			TextWrapped = true,
			LayoutOrder = 2,
			Parent = body,
		})
	end

	local timer = create("Frame", {
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 0, 2),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = item,
	})
	local strip = create("Frame", {
		Size = UDim2.fromOffset(INNER_WIDTH, 2),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		Parent = timer,
	}, {
		create("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Theme.StripLeft),
				ColorSequenceKeypoint.new(0.5, Theme.StripMiddle),
				ColorSequenceKeypoint.new(1, Theme.StripRight),
			}),
		}),
	})
	local shade = create("Frame", {
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.fromOffset(INNER_WIDTH, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		Parent = timer,
	})

	Util.tween(root, FADE_TIME, {
		GroupTransparency = 0
	})

	Util.tween(strip, FADE_TIME, {
		BackgroundTransparency = 0
	})

	Util.tween(shade, FADE_TIME, {
		BackgroundTransparency = 0.5
	})

	TweenService:Create(timer, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = UDim2.new(0, 0, 0, 2)
	}):Play()

	task.delay(duration + HOLD_TIME, function()
		if not item.Parent then
			return
		end

		TweenService:Create(root, TweenInfo.new(FADE_OUT_TIME, Enum.EasingStyle.Linear), {
			GroupTransparency = 1
		}):Play()
		task.wait(FADE_OUT_TIME)

		item:Destroy()
	end)
end
