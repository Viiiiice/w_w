local WINDOW = 2

return function(groupbox, text, callback)
	local button
	local armed = 0

	button = groupbox:AddButton({
		Text = text,

		Callback = function()
			if os.clock() - armed < WINDOW then
				armed = 0
				button:SetText(text)
				callback()

				return
			end
			
			armed = os.clock()
			button:SetText("Click again to confirm")
			task.delay(WINDOW, function()
				if os.clock() - armed >= WINDOW then
					button:SetText(text)
				end
			end)
		end,
	})

	return button
end
