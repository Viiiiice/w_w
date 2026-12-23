-- Types
-- Option tables accepted by the public API. Required by the other modules for autocomplete.
-- Container: ReplicatedStorage.Sense

export type WindowOptions = {
	Name: string?,
	Size: Vector2?,
	Position: UDim2?,
	ToggleKey: Enum.KeyCode?,
	Search: boolean?,
}

export type TabOptions = {
	Name: string,
	-- Shown instead of the name. Either a built-in icon name from Icons.luau ("crosshair", "eye",
	-- "globe", "gear", "user", "sliders", "bolt", "list", "shield",
	-- "house", "clock", "film") or an image ("rbxassetid://...").
	Icon: string?,
}

export type GroupboxOptions = {
	Name: string,
	Side: ("Left" | "Right")?,
}

export type ToggleOptions = {
	Text: string,
	-- A dim line under the element that says what it does.
	Description: string?,
	Flag: string?,
	Default: boolean?,
	Callback: ((value: boolean) -> ())?,
}

export type SliderOptions = {
	Text: string,
	-- A dim line under the element that says what it does.
	Description: string?,
	Flag: string?,
	Min: number,
	Max: number,
	Default: number?,
	Step: number?,
	Suffix: string?,
	Callback: ((value: number) -> ())?,
}

export type DropdownOptions = {
	Text: string,
	-- A dim line under the element that says what it does.
	Description: string?,
	Flag: string?,
	Options: { string },
	Default: (string | { string })?,
	Multi: boolean?,
	Callback: ((value: any) -> ())?,
}

export type ButtonOptions = {
	Text: string,
	Callback: (() -> ())?,
}

export type TextboxOptions = {
	Text: string,
	Flag: string?,
	Default: string?,
	Placeholder: string?,
	Callback: ((value: string) -> ())?,
}

export type LabelOptions = {
	Text: string,
	Wrap: boolean?,
}

export type KeybindOptions = {
	Text: string?,
	Flag: string?,
	Default: Enum.KeyCode?,
	-- "Always" = always on, "Hold" = on while held, "Toggle" = press to flip, "OffHold" = on unless held.
	-- The user can change it by right-clicking the keybind.
	Mode: ("Always" | "Hold" | "Toggle" | "OffHold")?,
	-- false hides the right-click mode menu, for keys that only open something.
	Modes: boolean?,
	-- Called with true/false when the bind activates/deactivates.
	Callback: ((active: boolean) -> ())?,
}

export type ColorPickerOptions = {
	Text: string?,
	Flag: string?,
	Default: Color3?,
	Callback: ((value: Color3) -> ())?,
}

export type WatermarkOptions = {
	Title: string?,
}

export type WatermarkStatus = {
	Text: string,
	Active: boolean,
}

-- X counts back from the right edge of the screen, Y down from the top.
export type WatermarkPosition = {
	X: number,
	Y: number,
}

export type KeybindListOptions = {
	-- Hide the binds that are not active right now.
	ActiveOnly: boolean?,
}

export type NotifyOptions = {
	Title: string?,
	Text: string?,
	-- Seconds before it fades out. Defaults to 3.
	Time: number?,
}

return {}
