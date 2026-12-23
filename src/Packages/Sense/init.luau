-- Sense
-- Entry point of the UI library. require() this from a LocalScript.
-- Container: ReplicatedStorage.Sense
--
--   local Sense = require(ReplicatedStorage.Sense)
--   local window = Sense:CreateWindow({Name = "sense"})
--   local tab = window:AddTab({Name = "Main"})
--   local box = tab:AddGroupbox({Name = "General", Side = "Left"})
--   box:AddToggle({Text = "Enabled", Flag = "enabled", Callback = print})
--   print(Sense.Flags.enabled)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Signal = require(script.Parent.Signal)
local Trove = require(script.Parent.Trove)
local Cursor = require(script.Cursor)
local KeybindList = require(script.KeybindList)
local Notify = require(script.Notify)
local Theme = require(script.Theme)
local Types = require(script.Types)
local Util = require(script.Util)
local Watermark = require(script.Watermark)
local Window = require(script.Window)

export type WindowOptions = Types.WindowOptions
export type TabOptions = Types.TabOptions
export type GroupboxOptions = Types.GroupboxOptions
export type ToggleOptions = Types.ToggleOptions
export type SliderOptions = Types.SliderOptions
export type DropdownOptions = Types.DropdownOptions
export type ButtonOptions = Types.ButtonOptions
export type TextboxOptions = Types.TextboxOptions
export type LabelOptions = Types.LabelOptions
export type KeybindOptions = Types.KeybindOptions
export type ColorPickerOptions = Types.ColorPickerOptions
export type WatermarkOptions = Types.WatermarkOptions
export type NotifyOptions = Types.NotifyOptions

type Popup = {
	Frame: GuiObject, 
	Owner: GuiObject
}

local Library = {
	Flags = {} :: {[string]: any},

	Elements = {} :: {[string]: any},
	Theme = Theme,
	Windows = {} :: {any},
	Gui = nil :: ScreenGui?,
	Overlay = nil :: Frame?,

	Binding = false,

	GuiParent = nil :: Instance?,
	AssetFolder = "sense-ui",
	Unloaded = false,
	AccentChanged = Signal.new(),
	Unloading = Signal.new(),

	_modal = nil :: TextButton?,
	_cursor = nil :: ((boolean) -> ())?,
	_external = {} :: {[any]: boolean},
	_popup = nil :: Popup?,
	_watermark = nil :: any,
	_watermarkStatus = nil :: Types.WatermarkStatus?,
	_keybindList = nil :: any,
	_keybinds = {} :: {any},
	_texture = nil :: any,
	_icons = {} :: {[string]: any},
	_search = {} :: {any},
	_trove = Trove.new(),
}

function Library:Connect(signal: any, callback: (...any) -> ()): any
	return self._trove:Connect(signal, callback)
end

function Library:Extend(): any
	return self._trove:Extend()
end

function Library:Disconnect(connection: any)
	self._trove:Remove(connection)
end

function Library:OnAccentChanged(callback: (Color3) -> ()): any
	return self:Connect(self.AccentChanged, callback)
end

function Library:GetGui(): ScreenGui
	if self.Gui then
		return self.Gui
	end

	local player = Players.LocalPlayer :: Player
	local gui: ScreenGui = Util.create("ScreenGui", {
		Name = "SenseUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	self.Overlay = Util.create("Frame", {
		Name = "Overlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 100,
		Parent = gui,
	})

	self._modal = Util.create("TextButton", {
		Name = "Modal",
		Modal = true,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 0),
		Visible = false,
		Parent = gui,
	})

	self:Connect(UserInputService.InputBegan, function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		local popup = self._popup
		if popup then
			local mouse = Util.mouse()
			if not Util.isInside(popup.Frame, mouse) and not Util.isInside(popup.Owner, mouse) then
				self:ClosePopup()
			end
		end
	end)

	gui.Parent = self.GuiParent or player:WaitForChild("PlayerGui")
	self.Gui = gui
	self._cursor = Cursor.attach(self, gui.Parent)
	self:UpdateModal()

	return gui
end

function Library:OpenPopup(frame: GuiObject, owner: GuiObject)
	self:ClosePopup()
	frame.Visible = true

	self._popup = {
		Frame = frame,
		Owner = owner
	}
end

function Library:ClosePopup()
	local popup = self._popup
	if popup then
		popup.Frame.Visible = false
		self._popup = nil
	end
end

function Library:IsPopupOpen(frame: GuiObject): boolean
	local popup = self._popup
	return popup ~= nil and popup.Frame == frame
end

function Library:SetExternalOpen(key: any, open: boolean)
	if self.Unloaded then
		return
	end

	self._external[key] = open or nil
	self:UpdateModal()
end

function Library:UpdateModal()
	local anyVisible = next(self._external) ~= nil
	for _, window in self.Windows do
		if window.Visible then
			anyVisible = true
			break
		end
	end
	if self._modal then
		self._modal.Visible = anyVisible
	end
	if self._cursor then
		self._cursor(anyVisible)
	end
end

----- Public API -----

function Library:CreateWindow(options: WindowOptions?): any
	local window = Window.new(self, options or {})
	table.insert(self.Windows, window)
	self:UpdateModal()
	return window
end

-- Recolours every accent-coloured part of the UI.
function Library:SetAccent(color: Color3)
	Theme.Accent = color
	self.AccentChanged:Fire(color)
end

-- Shows the small status box in the top-right corner. Pass false to remove it.
function Library:SetWatermark(options: (WatermarkOptions | boolean)?): any
	if self._watermark then
		self._watermark:Destroy()
		self._watermark = nil
	end
	if options == false then
		return nil
	end
	local resolved: WatermarkOptions = if typeof(options) == "table" then options else {}
	self._watermark = Watermark.new(self, resolved)
	return self._watermark
end

-- Adds a last part to the watermark, in the accent color while active. nil takes it away.
function Library:SetWatermarkStatus(text: string?, active: boolean?)
	self._watermarkStatus = if text then { Text = text, Active = active == true } else nil
	if self._watermark then
		self._watermark:Refresh()
	end
end

-- Where the watermark was dragged to, for saving. nil while it is in its default corner.
function Library:GetWatermarkPosition(): Types.WatermarkPosition?
	return Watermark.getPosition()
end

function Library:SetWatermarkPosition(position: Types.WatermarkPosition)
	local spot = Watermark.setPosition(self, position)

	if self._watermark then
		self._watermark.Root.Position = spot
	end
end

-- Shows the draggable list of bound keys. Pass false to remove it.
function Library:SetKeybindList(options: (Types.KeybindListOptions | boolean)?): any
	if self._keybindList then
		self._keybindList:Destroy()
		self._keybindList = nil
	end
	if options == false then
		return nil
	end
	local resolved: Types.KeybindListOptions = if typeof(options) == "table" then options else {}
	self._keybindList = KeybindList.new(self, resolved)
	return self._keybindList
end

function Library:GetKeybindListPosition(): Types.WatermarkPosition?
	return KeybindList.getPosition()
end

function Library:SetKeybindListPosition(position: Types.WatermarkPosition)
	local spot = KeybindList.setPosition(self, position)

	if self._keybindList then
		self._keybindList.Root.Position = spot
	end
end

function Library:GetConfig(): {[string]: any}
	local config: {[string]: any} = {}
	for flag, element in self.Elements do
		local value = element.Value
		if typeof(value) == "Color3" then
			config[flag] = {
				Type = "Color3", 
				Value = value:ToHex()
			}
		elseif typeof(value) == "EnumItem" then
			config[flag] = {
				Type = "KeyCode",
				Value = value.Name,
				Mode = element.Mode
			}
		elseif typeof(value) == "table" then
			config[flag] = {
				Type = "Set", 
				Value = table.clone(value)
			}
		else
			config[flag] = value
		end
	end

	return config
end

function Library:LoadConfig(config: {[string]: any})
	for flag, saved in config do
		local element = self.Elements[flag]
		if not element then
			continue
		end
		local value = saved

		if typeof(saved) == "table" then
			if saved.Type == "Color3" then
				local ok, color = pcall(Color3.fromHex, saved.Value)
				if not ok then
					continue
				end

				value = color
			elseif saved.Type == "KeyCode" then
				local ok, key = pcall(function()
					return (Enum.KeyCode :: any)[saved.Value]
				end)

				if not ok then
					continue
				end

				value = key
				if typeof(saved.Mode) == "string" and element.SetMode then
					element:SetMode(saved.Mode)
				end
			elseif saved.Type == "Set" then
				value = saved.Value
			end
		end

		element:Set(value)
	end
end

function Library:Notify(options: Types.NotifyOptions)
	if self.Unloaded then
		return
	end

	Notify(self, options)
end

function Library:OnUnload(callback: () -> ()): any
	return self.Unloading:Connect(callback)
end

function Library:Unload()
	if self.Unloaded then
		return
	end

	self.Unloaded = true
	self.Unloading:Fire()
	self.Unloading:DisconnectAll()
	self._trove:Clean()

	table.clear(self.Windows)
	table.clear(self.Flags)
	table.clear(self.Elements)
	table.clear(self._keybinds)

	table.clear(self._external)
	table.clear(self._icons)
	table.clear(self._search)

	self._popup = nil
	self._watermark = nil
	self._watermarkStatus = nil
	self._keybindList = nil
	self._texture = nil
	self._modal = nil
	self._cursor = nil
	self.Overlay = nil
	self.Binding = false

	if self.Gui then
		self.Gui:Destroy()
		self.Gui = nil
	end
end

return Library
