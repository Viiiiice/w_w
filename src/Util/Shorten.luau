return function(text, max)
	if #text > max then
		return text:sub(1, max - 3) .. "..."
	end

	return text
end
