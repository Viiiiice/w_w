local Path = {}

function Path.find(path)
	local current = game
	for name in string.gmatch(path or "", "[^%.]+") do
		local ok, child = pcall(function()
			return current == game and game:GetService(name) or current:FindFirstChild(name)
		end)

		if not ok or not child then
			return nil
		end

		current = child
	end
	
	return current ~= game and current or nil
end

return Path
