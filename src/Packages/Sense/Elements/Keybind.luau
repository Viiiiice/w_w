-- Keybind
-- "[E]" text on the right of a row.
--   Left click:  press a key to rebind (Escape / Backspace removes the bind).
--   Right click: pick the mode (Always on / On hotkey / Toggle / Off hotkey) or remove the bind.
-- On a Toggle it drives the toggle; anywhere else it tracks its own Active state.
-- Container: ReplicatedStorage.Sense.Elements

local UserInputService = game:GetService("UserInputService")

local Base = require(script.Parent.Base)
local Theme = require(script.Parent.Parent.Theme)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)

local NONE = Enum.KeyCode.Unknown
local MODE_HEIGHT = 18
local MENU_WIDTH = 92

-- Order shown in the right-click menu.
local MODES: {{Id: string, Text: string}} = {
	{
		Id = "Always", 
		Text = "Always on"
	}, -- active no matter what the key does
	{
		Id = "Hold", 
		Text = "On hotkey"
	}, -- active while the key is held
	{
		Id = "Toggle", 
		Text = "Toggle"
	}, -- each press flips it
	{
		Id = "OffHold", 
		Text = "Off hotkey"
	}, -- active unless the key is held
}

local SHORT_NAMES: {[string]: string} = {
	LeftShift = "LSHIFT",
	RightShift = "RSHIFT",
	LeftControl = "LCTRL",
	RightControl = "RCTRL",
	LeftAlt = "LALT",
	RightAlt = "RALT",
	CapsLock = "CAPS",
	Return = "ENTER",
	Insert = "INS",
	Delete = "DEL",
	PageUp = "PGUP",
	PageDown = "PGDN",
}

return function(parent: any, holder: Frame, options: Types.KeybindOptions): any
	local library = parent.Library
	local element = Base.new(parent.Groupbox, "Keybind", options.Flag, options.Default or NONE)
	local defaultMode = options.Mode or "Toggle"
	element.Mode = defaultMode
	element.Active = false
	element.Parent = parent
	element.Name = options.Text or parent.Text or options.Flag or "Keybind"

	local button: TextButton = Util.create("TextButton", {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = Theme.Font,
		TextSize = 11,
		TextColor3 = Theme.TextDim,
		Text = "[-]",
		LayoutOrder = #parent.Addons + 1,
		Parent = holder,
	})

	function element.KeyText(): string
		local key: Enum.KeyCode = element.Value
		return if key == NONE then "-" else (SHORT_NAMES[key.Name] or string.upper(key.Name))
	end

	local function refresh()
		local name = element.KeyText()
		button.Text = `[{name}]`
		button.TextColor3 = Theme.TextDim
	end

	local function isHeld(): boolean
		return element.Value ~= NONE and UserInputService:IsKeyDown(element.Value)
	end

	local function setActive(active: boolean)
		if element.Active == active and (parent.Type ~= "Toggle" or parent.Value == active) then
			return
		end

		element.Active = active
		if parent.Type == "Toggle" then
			parent:Set(active)
		end

		if options.Callback then
			task.spawn(options.Callback, active)
		end
	end

	----- Mode menu (right click) -----
	local menu = Util.create("Frame", {
		Name = "KeybindModes",
		Size = UDim2.fromOffset(MENU_WIDTH, (#MODES + 1) * MODE_HEIGHT + 2),
		BackgroundColor3 = Theme.Outline,
		Visible = false,
		Active = true,
		Parent = library.Overlay,
	})
	local menuBody = Util.inset(menu, 1, Theme.Popup)
	Util.create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder, 
		Parent = menuBody
	})

	local modeButtons: {[string]: TextButton} = {}

	local function refreshModes()
		for id, item in modeButtons do
			local selected = id == element.Mode
			item.TextColor3 = if selected then Theme.Accent else Theme.Text
			item.FontFace = if selected then Theme.FontBold else Theme.Font
		end
	end

	-- Changes the mode and puts Active into the state that mode implies right now.
	function element:SetMode(mode: string)
		if not modeButtons[mode] then
			warn(`[Sense] Unknown keybind mode "{mode}"`)
			return
		end

		self.Mode = mode
		refreshModes()

		if mode == "Always" then
			setActive(true)
		elseif mode == "Hold" then
			setActive(isHeld())
		elseif mode == "OffHold" then
			setActive(not isHeld())
		end
	end

	local function menuItem(id: string, text: string, order: number, activated: () -> ()): TextButton
		local item: TextButton = Util.create("TextButton", {
			Name = id,
			Size = UDim2.new(1, 0, 0, MODE_HEIGHT),
			BackgroundColor3 = Theme.Popup,
			Text = text,
			FontFace = Theme.Font,
			TextSize = Theme.TextSize,
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = order,
			Parent = menuBody,
		})
		Util.padding(item, 0, 8, 0, 8)
		library:Connect(item.MouseEnter, function()
			item.BackgroundColor3 = Theme.PopupHover
		end)

		library:Connect(item.MouseLeave, function()
			item.BackgroundColor3 = Theme.Popup
		end)

		library:Connect(item.Activated, function()
			activated()
			library:ClosePopup()
		end)

		return item
	end

	for index, mode in MODES do
		modeButtons[mode.Id] = menuItem(mode.Id, mode.Text, index, function()
			element:SetMode(mode.Id)
		end)
	end

	menuItem("Unbind", "Remove bind", #MODES + 1, function()
		element:Unbind()
	end)

	library:Connect(button.MouseButton2Click, function()
		if library.Binding or options.Modes == false then
			return
		end

		if library:IsPopupOpen(menu) then
			library:ClosePopup()
			return
		end

		-- Open under the key text, kept on screen.
		local screen = library.Overlay.AbsoluteSize
		local origin = button.AbsolutePosition - library.Overlay.AbsolutePosition
		local menuHeight = (#MODES + 1) * MODE_HEIGHT + 2
		local x = math.clamp(origin.X, 0, math.max(0, screen.X - MENU_WIDTH))
		local y = math.clamp(origin.Y + button.AbsoluteSize.Y + 2, 0, math.max(0, screen.Y - menuHeight))
		menu.Position = UDim2.fromOffset(x, y)
		library:OpenPopup(menu, button)
	end)

	library:OnAccentChanged(refreshModes)

	----- Rebinding (left click) -----
	function element:Set(key: Enum.KeyCode?, silent: boolean?)
		self:_commit(key or NONE, silent)

		refresh()
	end

	-- Clears the key and puts the mode back, so nothing is left holding the feature on.
	function element:Unbind()
		local heldOn = self.Mode == "Always" or self.Mode == "OffHold"
		self:Set(NONE)

		if options.Modes == false then
			return
		end

		self.Mode = defaultMode
		refreshModes()

		if heldOn then
			setActive(false)
		end
	end

	library:Connect(button.Activated, function()
		if library.Binding then
			return
		end

		library:ClosePopup()
		library.Binding = true
		button.Text = "[...]"
		button.TextColor3 = Theme.Accent

		local connection: any
		local function finish(key: Enum.KeyCode?)
			library:Disconnect(connection)

			if key == NONE then
				element:Unbind()
			elseif key then
				element:Set(key)
			else
				refresh()
			end

			-- Deferred so handlers running for this same key press still see Binding = true.
			task.defer(function()
				library.Binding = false
			end)
		end

		connection = library:Connect(UserInputService.InputBegan, function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Keyboard then
				local key = input.KeyCode
				if key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace then
					key = NONE
				end

				finish(key)
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
				finish(nil)
			end
		end)
	end)

	----- Using the bind -----
	-- `processed` is true while typing in a TextBox, so binds stay quiet then.
	library:Connect(UserInputService.InputBegan, function(input: InputObject, processed: boolean)
		if processed or library.Binding or element.Value == NONE or input.KeyCode ~= element.Value then
			return
		end

		local mode = element.Mode
		if mode == "Hold" then
			setActive(true)
		elseif mode == "OffHold" then
			setActive(false)
		elseif mode == "Toggle" then
			local current = if parent.Type == "Toggle" then parent.Value else element.Active
			setActive(not current)
		end
	end)

	library:Connect(UserInputService.InputEnded, function(input: InputObject)
		if element.Value == NONE or input.KeyCode ~= element.Value then
			return
		end

		if element.Mode == "Hold" then
			setActive(false)
		elseif element.Mode == "OffHold" then
			setActive(true)
		end
	end)

	refresh()
	refreshModes()

	-- Keys that only open something have no on/off state to list.
	if options.Modes ~= false then
		table.insert(library._keybinds, element)
	end

	if element.Mode == "Always" or element.Mode == "OffHold" then
		setActive(true)
	end

	return element
end
