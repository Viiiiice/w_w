local Question = {
	BEST = "Best for me",
	DIFFICULTIES = { "Best for me", "Easy", "Medium", "Hard", "Very Hard" },
	ROUNDS = { "1x", "3x", "5x" }
}

local function number(text)
	return tonumber((text:gsub(",", "")))
end

local function readDifficulties(text)
	local list = {}
	for name, price, efficiency in text:gmatch("([%a ]-)%s*%-%s*Price:[^%d]*([%d,]+)[^%a]*Efficiency:%s*(%d+)%%") do
		table.insert(list, {
			name = name:match("^%s*(.-)%s*$"),
			price = number(price),
			efficiency = tonumber(efficiency)
		})
	end

	return list
end

local function readRounds(text)
	local list = {}
	for count, price in text:gmatch("(%d+)x%s*%-%s*Price:[^%d]*([%d,]+)") do
		table.insert(list, {
			name = count .. "x",
			count = tonumber(count),
			price = number(price)
		})
	end

	return list
end

local function usable(question, option, budget)
	local button = question.buttons[option.name]

	return button ~= nil and not button.crossed and (not budget or option.price <= budget)
end

local function pickDifficulty(question, settings, budget)
	local best
	for _, option in readDifficulties(question.text) do
		if settings.difficulty == Question.BEST then
			if
				usable(question, option, budget)
				and (
					not best
					or option.efficiency > best.efficiency
					or (option.efficiency == best.efficiency and option.price > best.price)
				)
			then
				best = option
			end
		elseif option.name == settings.difficulty then
			best = usable(question, option, budget) and option or nil
		end
	end

	return best
end

local function pickRounds(question, settings, budget)
	local wanted = tonumber(settings.rounds:match("%d+"))
	local best
	for _, option in readRounds(question.text) do
		if option.count <= wanted and usable(question, option, budget) and (not best or option.count > best.count) then
			best = option
		end
	end

	return best
end

function Question.pick(question, settings, budget)
	local title = question.title:upper()
	if title == "TRAINING" then
		local option = pickDifficulty(question, settings, budget)

		return option, option == nil and "difficulty" or nil
	elseif title == "ROUNDS" then
		local option = pickRounds(question, settings, budget)

		return option, option == nil and "rounds" or nil
	end

	return nil, nil
end

return Question
