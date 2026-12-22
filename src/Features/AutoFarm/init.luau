local Services = require("Util/Services")
local Pages = require("Features/AutoFarm/Pages")
local Press = require("Features/AutoFarm/Press")
local Minigames = require("Features/AutoFarm/Minigames")
local Gourd = require("Features/AutoFarm/Gourd")
local Question = require("Features/AutoFarm/Question")
local Train = require("Features/AutoFarm/Train")
local Fish = require("Features/AutoFarm/Fish")
local Bite = require("Features/AutoFarm/Bite")
local Alerts = require("Features/Alerts")

local LocalPlayer = Services.Players.LocalPlayer

local TICK = 0.1
local STOP_TIME = 8

local AutoFarm = {
	Title = "Auto farm",
	Icon = "dumbbell",
	IgnoreOptions = { "FarmTrain", "FarmFish" }
}

local settings = {
	playBar = false,
	playGourd = false,
	playFishing = false,
	mythicalAlert = true,
	stopHit = true
}

local lastHealth
local lastGourd

local function wantsBar()
	return settings.playBar or Train.enabled
end

local function wantsGourd()
	return settings.playGourd or Train.enabled
end

local function wantsFishing()
	return settings.playFishing or Fish.enabled
end

local function stopAll(reason)
	Train.stop(reason)
	Fish.stop(reason)
end

local function checkHealth()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local health = humanoid and humanoid.Health or 0
	local before = lastHealth or health
	lastHealth = health

	if not Train.enabled and not Fish.enabled then
		return
	end
	if health <= 0 then
		stopAll("You died.")
	elseif settings.stopHit and health < before - 0.5 then
		stopAll("You got hit.")
	end
end

-- once per screen: the game takes it away a moment after the round ends
local function playGourd()
	local page = wantsGourd() and Pages.gourd()
	if not page or page == lastGourd then
		return
	end

	if Gourd.play(page, wantsGourd) and Train.enabled then
		Train.rounds += 1
	end
	if wantsGourd() then
		lastGourd = page
	end
	Train.touch()
end

local function playOpenPages()
	playGourd()

	local page = wantsBar() and Pages.open("KeepBarOverLine")
	if page then
		if Minigames.playBar(page, wantsBar) and Train.enabled then
			Train.rounds += 1
		end
		Train.touch()
	end

	if not wantsFishing() then
		return
	end

	page = Pages.open("FishingCastMeter")
	if page then
		Minigames.playCast(page, wantsFishing)
	end

	page = Pages.open("FishingShake")
	if page then
		Minigames.playShake(page, wantsFishing)
		Fish.shaken()
	end

	page = Pages.open("FishingReel")
	if page then
		if Minigames.playBar(page, wantsFishing) then
			Minigames.catches += 1
		end
		Fish.reeled()
	end
end

local function tick()
	checkHealth()
	playOpenPages()
	Train.step()
	Fish.step()
end

local function runLoop(trove)
	trove:Spawn(function()
		while true do
			local ok, err = pcall(tick)
			if not ok then
				warn("[w_w] auto farm failed:", err)
				Press.release()
				task.wait(1)
			end
			task.wait(TICK)
		end
	end)

	trove:Add(function()
		Train.enabled = false
		Fish.enabled = false
		Press.release()
	end)
end

local function runToggle(trove, notify, toggle, name, job)
	trove:Connect(job.Stopped, function(reason)
		toggle:Set(false, true)
		if reason then
			notify(name .. " stopped", reason, STOP_TIME)
		end
	end)
end

local function buildTraining(Tab, ctx)
	local Training = Tab:AddGroupbox({ Name = "Training", Side = "Left" })

	Training:AddToggle({
		Text = "Play the bar minigame",
		Description = "Keeps the bar over the line for you whenever the game shows it.",
		Flag = "FarmBar",
		Default = settings.playBar,
		Callback = function(value)
			settings.playBar = value
		end,
	})

	Training:AddToggle({
		Text = "Play the gourd minigame",
		Description = "Hits the gourd notes and does the mashing for you whenever the game shows them.",
		Flag = "FarmGourd",
		Default = settings.playGourd,
		Callback = function(value)
			settings.playGourd = value
		end,
	})

	local keep = Training:AddToggle({
		Text = "Keep training",
		Description = "Stand next to a station. It pays for a set, plays it and starts the next one.",
		Flag = "FarmTrain",
		Default = false,
		Callback = function(value)
			if value then
				Train.start()
			else
				Train.stop()
			end
		end,
	})
	runToggle(ctx.trove, ctx.notify, keep, "Training", Train)

	Training:AddDropdown({
		Text = "Difficulty",
		Description = "Best for me picks the one that gives you the most experience and that you can pay for.",
		Flag = "FarmDifficulty",
		Options = Question.DIFFICULTIES,
		Default = Train.settings.difficulty,
		Callback = function(value)
			Train.settings.difficulty = value or Question.BEST
		end,
	})

	Training:AddDropdown({
		Text = "Rounds per set",
		Description = "3x adds 10% experience and 5x adds 15%.",
		Flag = "FarmRounds",
		Options = Question.ROUNDS,
		Default = Train.settings.rounds,
		Callback = function(value)
			Train.settings.rounds = value or "1x"
		end,
	})

	Training:AddSlider({
		Text = "Never go below",
		Flag = "FarmKeepYen",
		Suffix = " yen",
		Default = Train.settings.keep,
		Min = 0,
		Max = 500000,
		Step = 5000,
		Callback = function(value)
			Train.settings.keep = value
		end,
	})

	return Training:AddLabel({ Text = "Rounds played: 0" })
end

local function buildFishing(Tab, ctx)
	local Fishing = Tab:AddGroupbox({ Name = "Fishing", Side = "Right" })

	Fishing:AddToggle({
		Text = "Play the fishing minigames",
		Description = "Lets go of your cast at the perfect spot, clicks the shakes and reels in.",
		Flag = "FarmFishPlay",
		Default = settings.playFishing,
		Callback = function(value)
			settings.playFishing = value
		end,
	})

	local keep = Fishing:AddToggle({
		Text = "Keep fishing",
		Description = "Face the water with a rod and bait. It takes out your best rod and casts again after every catch.",
		Flag = "FarmFish",
		Default = false,
		Callback = function(value)
			if value then
				Fish.start()
			else
				Fish.stop()
			end
		end,
	})
	runToggle(ctx.trove, ctx.notify, keep, "Fishing", Fish)

	Fishing:AddToggle({
		Text = "Sound on a mythical bite",
		Description = "Rings when the reel flashes gold: a mythical fish or a Fallen Warrior piece.",
		Flag = "FarmFishMythical",
		Default = settings.mythicalAlert,
		Callback = function(value)
			settings.mythicalAlert = value
		end,
	})

	return Fishing:AddLabel({ Text = "Casts: 0" })
end

local function buildSafety(Tab)
	local Safety = Tab:AddGroupbox({ Name = "Safety", Side = "Right" })

	Safety:AddToggle({
		Text = "Stop if I get hit",
		Flag = "FarmStopHit",
		Default = settings.stopHit,
		Callback = function(value)
			settings.stopHit = value
		end,
	})
end

local function trainText()
	return string.format("Rounds played: %d, spent ¥%s", Train.rounds, Train.comma(Train.spent))
end

local function fishText()
	return string.format("Casts: %d, reeled in: %d", Fish.casts, Minigames.catches)
end

function AutoFarm.build(Tab, ctx)
	Press.menu = ctx.Sense and ctx.Sense.Gui or nil

	local trainLabel = buildTraining(Tab, ctx)
	local fishLabel = buildFishing(Tab, ctx)
	buildSafety(Tab)

	local watchBite = Bite.watcher(ctx.trove, function()
		if settings.mythicalAlert then
			Alerts.ring()
			ctx.notify("Mythical bite", "A mythical fish or a Fallen Warrior piece is on the hook.", STOP_TIME)
		end
	end)

	runLoop(ctx.trove)
	-- not part of the farm loop, which is busy for as long as a minigame lasts
	ctx.trove:Spawn(function()
		while true do
			watchBite()
			trainLabel:Set(trainText())
			fishLabel:Set(fishText())
			task.wait(0.5)
		end
	end)
end

function AutoFarm.status()
	return {
		"Auto train: " .. (Train.enabled and string.format("on, %d rounds", Train.rounds) or "off"),
		"Auto fish: " .. (Fish.enabled and string.format("on, %d casts", Fish.casts) or "off")
	}
end

return AutoFarm
