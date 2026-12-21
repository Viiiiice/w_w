-- Base
-- Shared behaviour for every element: value storage, flags, change listeners, row creation.
-- Container: ReplicatedStorage.Sense.Elements

local Signal = require(script.Parent.Parent.Parent.Signal)
local Util = require(script.Parent.Parent.Util)

local Base = {}

-- Creates the element object and registers its flag with the library.
function Base.new(groupbox: any, kind: string, flag: string?, default: any): any
	local library = groupbox.Library
	local element: any = {
		Type = kind,
		Library = library,
		Groupbox = groupbox,
		Flag = flag,
		Value = default,
		Changed = Signal.new(),
	}

	-- Calls `callback(value)` every time the value changes. Returns the element for chaining.
	function element:OnChanged(callback: (any) -> ())
		library:Connect(self.Changed, callback)
		
		return self
	end

	function element:Get(): any
		return self.Value
	end

	-- Stores the value, updates the flag and notifies listeners (unless silent).
	function element:_commit(value: any, silent: boolean?)
		self.Value = value

		if self.Flag then
			library.Flags[self.Flag] = value
		end

		if not silent then
			task.spawn(self.Changed.Fire, self.Changed, value)
		end
	end

	if flag then
		if library.Elements[flag] then
			warn(`[Sense] Flag "{flag}" is used by more than one element`)
		end

		library.Flags[flag] = default
		library.Elements[flag] = element
	end

	return element
end

-- A full-width row in the groupbox body, placed after everything added so far.
function Base.row(groupbox: any, height: number): Frame
	groupbox._order += 1

	local row = Util.create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		LayoutOrder = groupbox._order,
		Parent = groupbox.Body,
	})
	groupbox._lastRow = row

	return row
end

return Base
