local LazyDropdown = {}

local function same(a, b)
	if not a or #a ~= #b then
		return false
	end

	for i, v in ipairs(a) do
		if b[i] ~= v then
			return false
		end
	end
	
	return true
end

function LazyDropdown.wrap(dropdown, getValues, getSelected)
	local self = {
		dirty = true,
		last = nil
	}

	function self.rebuild()
		self.dirty = false
		local values = getValues()

		if not same(self.last, values) then
			self.last = values
			dropdown:SetOptions(values)
		end

		if getSelected then
			dropdown:Set(getSelected(), true)
		end
	end

	function self.markDirty()
		self.dirty = true
	end

	dropdown.BeforeOpen = function()
		if self.dirty then
			local ok, err = pcall(self.rebuild)
			if not ok then
				warn("[w_w] dropdown refresh failed:", err)
			end
		end
	end

	return self
end

return LazyDropdown
