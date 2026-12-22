local Signal = require("Packages/Signal")
local Pages = require("Features/AutoFarm/Pages")
local Press = require("Features/AutoFarm/Press")
local Question = require("Features/AutoFarm/Question")

local REST = 4
local BUSY = 40
local MENU_TRIES = 3
local CLICK_TRIES = 3
local CLICK_WAIT = 2

local Train = {
	enabled = false,
	settings = {
		difficulty = Question.BEST,
		rounds = "1x",
		keep = 0
	},
	rounds = 0,
	spent = 0,
	Stopped = Signal.new()
}

local activeAt = 0
local busySince = nil
local tries = 0

local function comma(n)
	local text = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse()

	return (text:gsub("^,", ""))
end

Train.comma = comma

function Train.start()
	activeAt, busySince, tries = 0, nil, 0
	Train.rounds, Train.spent = 0, 0
	Train.enabled = true
end

function Train.stop(reason)
	if Train.enabled then
		Train.enabled = false
		Train.Stopped:Fire(reason)
	end
end

function Train.touch()
	activeAt, busySince = os.clock(), nil
end

local function sameQuestion(question)
	local now = Pages.question()

	return now ~= nil and now.frame == question.frame and now.title == question.title
end

local function click(question, name)
	for _ = 1, CLICK_TRIES do
		local button = question.buttons[name]
		if not button or not button.gui.Parent then
			return true
		end

		Press.click(button.gui)
		local untilTime = os.clock() + CLICK_WAIT
		while os.clock() < untilTime do
			if not sameQuestion(question) then
				return true
			end
			task.wait(0.05)
		end
	end

	return false
end

local function answer()
	task.wait(0.4 + math.random() * 0.3)
	local question = Pages.question()
	if not question or not Train.enabled then
		return
	end

	local settings = Train.settings
	local yen = Pages.yen()
	if settings.keep > 0 and not yen then
		Train.stop("It couldn't read your yen, so it can't tell when to stop.")

		return
	end

	local option, missing = Question.pick(question, settings, yen and yen - settings.keep)
	if missing then
		click(question, "Dismiss")
		if missing == "difficulty" and settings.difficulty ~= Question.BEST then
			Train.stop(string.format("%s isn't available here, or costs more than you allow.", settings.difficulty))
		else
			Train.stop(string.format("Not enough yen for another set while keeping ¥%s.", comma(settings.keep)))
		end

		return
	end
	if not option then
		return
	end

	if not click(question, option.name) then
		Train.stop(string.format("It couldn't press the %s button.", option.name))

		return
	end

	tries = 0
	if option.count then
		Train.spent += option.price
	end
	Train.touch()
end

local function begin()
	local prompt, distance = Pages.station()
	if not prompt or distance > prompt.MaxActivationDistance then
		Train.stop("Stand next to a training station first.")

		return
	end

	local now = os.clock()
	if not prompt.Enabled then
		busySince = busySince or now
		if now - busySince > BUSY then
			Train.stop("The station stayed in use.")
		end

		return
	end

	tries += 1
	if tries > MENU_TRIES then
		Train.stop("The station didn't open its menu.")

		return
	end

	Press.prompt(prompt)
	Train.touch()
end

function Train.step()
	if not Train.enabled then
		return
	end

	if Pages.question() then
		answer()
	elseif os.clock() - activeAt >= REST then
		begin()
	end
end

return Train
