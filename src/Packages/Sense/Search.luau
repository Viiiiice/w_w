-- Search
-- The magnifier at the bottom of the tab column: finds any setting, opens its tab and highlights it.
-- Container: ReplicatedStorage.Sense

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Icons = require(script.Parent.Icons)
local Scroll = require(script.Parent.Scroll)
local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local BUTTON_HEIGHT = 34
local BUTTON_ICON = 18
local FIELD_ICON = 12
local FIELD_HEIGHT = 22
local RESULT_HEIGHT = 20
local MAX_RESULTS = 10
local MARGIN = 8
local INSET = 20
local HOVER_COLOR = Color3.fromRGB(150, 150, 150)
local PULSE_TIME = 0.3
local HOLD_TIME = 1.2
local FADE_TIME = 0.8

local ESCAPES = {
	["<"] = "&lt;",
	[">"] = "&gt;",
	["&"] = "&amp;",
	['"'] = "&quot;",
	["'"] = "&apos;",
}

local create = Util.create

local Search = {
	Height = BUTTON_HEIGHT
}

local function escape(text: string): string
	return (string.gsub(text, "[<>&\"']", ESCAPES))
end

local function words(query: string): {string}
	local list = {}

	for word in string.gmatch(string.lower(query), "%S+") do
		table.insert(list, word)
	end

	return list
end

local function shown(entry: any): boolean
	local element = entry.Element
	if element and element.Type == "Label" then
		return element.Addons ~= nil and #element.Addons > 0
	end

	return true
end

local function where(entry: any): string
	if entry.Groupbox and entry.Row ~= entry.Groupbox.Holder then
		return entry.Tab.Name .. " / " .. entry.Groupbox.Name
	end

	return entry.Tab.Name
end

local function find(library: any, query: {string}): {any}
	local results = {}
	if #query == 0 then
		return results
	end

	for order, entry in library._search do
		if not shown(entry) then
			continue
		end

		local text = string.lower(entry.Text)
		local context = string.lower(where(entry))
		local score = 0
		local matched = true

		for _, word in query do
			local at = string.find(text, word, 1, true)

			if at == 1 then
				score += 3
			elseif at and string.sub(text, at - 1, at - 1) == " " then
				score += 2
			elseif at then
				score += 1
			elseif not string.find(context, word, 1, true) then
				matched = false
				break
			end
		end

		if matched then
			table.insert(results, {
				Entry = entry,
				Score = score,
				Order = order,
			})
		end
	end

	table.sort(results, function(a, b)
		if a.Score ~= b.Score then
			return a.Score > b.Score
		end

		return a.Order < b.Order
	end)

	return results
end

local function mark(text: string, query: {string}): string
	local lower = string.lower(text)

	for _, word in query do
		local first, last = string.find(lower, word, 1, true)

		if first then
			return escape(string.sub(text, 1, first - 1))
				.. `<font color="#{Theme.Accent:ToHex()}">`
				.. escape(string.sub(text, first, last))
				.. "</font>"
				.. escape(string.sub(text, last + 1))
		end
	end

	return escape(text)
end

function Search.flash(target: GuiObject, outline: boolean)
	local glow = create("Frame", {
		Name = "SearchHighlight",
		Position = if outline then UDim2.fromOffset(0, 0) else UDim2.fromOffset(-4, -3),
		Size = if outline then UDim2.fromScale(1, 1) else UDim2.new(1, 8, 1, 6),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = if outline then 1 else 0.55,
		ZIndex = if outline then 3 else 0,
		Parent = target,
	})

	local stroke = create("UIStroke", {
		Color = Theme.Accent,
		Transparency = 0,
		Parent = glow,
	})

	if not outline then
		Util.tween(glow, PULSE_TIME, {
			BackgroundTransparency = 0.82
		})
	end

	task.delay(HOLD_TIME, function()
		if not glow.Parent then
			return
		end

		Util.tween(glow, FADE_TIME, {
			BackgroundTransparency = 1
		})

		Util.tween(stroke, FADE_TIME, {
			Transparency = 1
		})

		task.delay(FADE_TIME, function()
			glow:Destroy()
		end)
	end)
end

function Search.reveal(window: any, entry: any)
	window:SelectTab(entry.Tab)

	local row = entry.Row
	if not row then
		return
	end

	task.spawn(function()
		for _ = 1, 3 do
			RunService.RenderStepped:Wait()
		end

		if window.Library.Unloaded or not row.Parent then
			return
		end

		local groupbox = entry.Groupbox
		local holder = groupbox.Holder

		if row ~= holder then
			Scroll.reveal(groupbox.Body, row)
		end

		local column = holder.Parent
		if column and column:IsA("ScrollingFrame") then
			Scroll.reveal(column, holder)
		end

		Search.flash(row, row == holder)
	end)
end

function Search.attach(window: any, column: Frame, inner: Frame, left: number, top: number, bottom: number)
	local library = window.Library

	local button = create("TextButton", {
		Name = "Search",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -bottom),
		Size = UDim2.new(1, -1, 0, BUTTON_HEIGHT),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 2,
		Parent = column,
	})

	local icon = Icons.create(library, "search", Theme.TextDark)
	icon.SetSize(BUTTON_ICON)
	icon.Object.Parent = button

	local panel = create("Frame", {
		Name = "SearchPanel",
		Position = UDim2.fromOffset(left + INSET, top + MARGIN),
		Size = UDim2.new(1, -(left + INSET * 2), 0, 0),
		BackgroundColor3 = Theme.Outline,
		Visible = false,
		ZIndex = 20,
		Parent = inner,
	})
	local border = Util.inset(panel, 1, Theme.BorderLight)
	local body = Util.inset(border, 1, Theme.Groupbox)

	local field = create("Frame", {
		Position = UDim2.fromOffset(MARGIN, MARGIN),
		Size = UDim2.new(1, -MARGIN * 2, 0, FIELD_HEIGHT),
		BackgroundColor3 = Theme.Outline,
		Parent = body,
	})
	local face = Util.inset(field, 1, Theme.ControlTop)
	Util.gradient(face, Theme.ControlTop, Theme.ControlBottom)

	local glass = Icons.create(library, "search", Theme.TextDark)
	glass.SetSize(FIELD_ICON)
	glass.Object.AnchorPoint = Vector2.new(0.5, 0.5)
	glass.Object.Position = UDim2.new(0, 12, 0.5, 0)
	glass.Object.Parent = face

	local input = create("TextBox", {
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.new(1, -32, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		FontFace = Theme.Font,
		TextSize = Theme.TextSize,
		TextColor3 = Theme.Text,
		PlaceholderColor3 = Theme.TextDark,
		PlaceholderText = "Search settings",
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Parent = face,
	})

	local listTop = MARGIN + FIELD_HEIGHT + 6

	local list = create("Frame", {
		Position = UDim2.fromOffset(MARGIN, listTop),
		Size = UDim2.new(1, -MARGIN * 2, 0, 0),
		BackgroundTransparency = 1,
		Parent = body,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
	})

	local empty = Util.label({
		Position = UDim2.fromOffset(MARGIN + 6, listTop),
		Size = UDim2.new(1, -(MARGIN + 6) * 2, 0, RESULT_HEIGHT),
		Text = "No matches",
		TextColor3 = Theme.TextDark,
		Visible = false,
		Parent = body,
	})

	local results = {}
	local selected = 1
	local hovered = false
	local rows = {}

	local function paint()
		for index, row in rows do
			row.Button.BackgroundColor3 = if index == selected then Theme.Popup else Theme.Groupbox
		end
	end

	local function pick(index: number)
		local result = results[index]
		if not result then
			return
		end

		library:ClosePopup()
		Search.reveal(window, result.Entry)
	end

	for index = 1, MAX_RESULTS do
		local row = create("TextButton", {
			Name = "Result",
			Size = UDim2.new(1, 0, 0, RESULT_HEIGHT),
			BackgroundColor3 = Theme.Groupbox,
			Text = "",
			LayoutOrder = index,
			Visible = false,
			Parent = list,
		})

		local name = Util.label({
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(0.6, -6, 1, 0),
			RichText = true,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})

		local path = Util.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -6, 0, 0),
			Size = UDim2.new(0.4, -6, 1, 0),
			TextColor3 = Theme.TextDark,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})

		rows[index] = {
			Button = row,
			Name = name,
			Path = path,
		}

		library:Connect(row.MouseEnter, function()
			selected = index
			paint()
		end)

		library:Connect(row.Activated, function()
			pick(index)
		end)
	end

	local function refresh()
		local query = words(input.Text)
		results = find(library, query)
		selected = 1

		local count = math.min(#results, MAX_RESULTS)
		for index, row in rows do
			local result = results[index]
			row.Button.Visible = index <= count

			if result and index <= count then
				row.Name.Text = mark(result.Entry.Text, query)
				row.Path.Text = where(result.Entry)
			end
		end

		empty.Visible = #query > 0 and count == 0

		local height = if count > 0 then count * RESULT_HEIGHT + 6 elseif empty.Visible then RESULT_HEIGHT + 6 else 0
		list.Size = UDim2.new(1, -MARGIN * 2, 0, count * RESULT_HEIGHT)
		panel.Size = UDim2.new(1, -(left + INSET * 2), 0, 4 + MARGIN * 2 + FIELD_HEIGHT + height)

		paint()
	end

	local function recolor()
		icon.SetColor(if panel.Visible then Theme.Text elseif hovered then HOVER_COLOR else Theme.TextDark)
	end

	library:Connect(input:GetPropertyChangedSignal("Text"), refresh)

	library:Connect(input.FocusLost, function(enterPressed: boolean)
		if enterPressed and panel.Visible then
			pick(selected)
		end
	end)

	library:Connect(UserInputService.InputBegan, function(key: InputObject)
		if not input:IsFocused() then
			return
		end

		local count = math.min(#results, MAX_RESULTS)
		if count == 0 then
			return
		end

		if key.KeyCode == Enum.KeyCode.Down then
			selected = selected % count + 1
			paint()
		elseif key.KeyCode == Enum.KeyCode.Up then
			selected = (selected - 2) % count + 1
			paint()
		end
	end)

	library:Connect(button.Activated, function()
		if library:IsPopupOpen(panel) then
			library:ClosePopup()
			return
		end

		library:OpenPopup(panel, button)
		refresh()
		input:CaptureFocus()
	end)

	library:Connect(button.MouseEnter, function()
		hovered = true
		recolor()
	end)

	library:Connect(button.MouseLeave, function()
		hovered = false
		recolor()
	end)

	library:Connect(panel:GetPropertyChangedSignal("Visible"), recolor)
end

return Search
