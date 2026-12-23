local Services = require("Util/Services")
local Events = require("Features/Alerts/Events")
local HouseDoors = require("Features/Alerts/HouseDoors")
local Servers = require("Features/Alerts/Servers")
local WorldEvent = require("Features/Alerts/WorldEvent")

local Players = Services.Players
local SoundService = Services.SoundService
local TextChatService = Services.TextChatService
local UserInputService = Services.UserInputService
local LocalPlayer = Players.LocalPlayer

local SOUND = "rbxasset://sounds/electronicpingshort.wav"
local SCAN = 1
local REPEAT_GAP = 60 -- the same prompt coming back doesn't ring again this soon
local PINGS = 3
local PING_GAP = 0.35
local SAME_EVENT = 10 -- an event and its prompt show up about together, and ring once

-- Rings when the game asks for you, so you hear it while tabbed out.
local Alerts = {
	settings = {
		enabled = true,
		tabbedOnly = true,
		watermark = true,
		words = nil,
		volume = 3,
	},
	ring = function() end, -- there is a sound to play once the menu is built
}

local JOIN = {
	joining = "Joining a server with one on. If it turns out full, press again for the next.",
	combat = "Not leaving now: you're in combat or in danger, and leaving could count as a death.",
	none = "No other server has one right now. You'll hear a sound when one does.",
}

local DEFAULT_WORDS = "press g, event"

-- lower case without rich text or punctuation, spaced so words only match whole
local function normalize(text)
	local flat = text:gsub("<[^>]->", " "):lower():gsub("[^%w]+", " ")

	return " " .. flat:match("^%s*(.-)%s*$") .. " "
end

function Alerts.parseWords(text)
	local words = {}
	for part in tostring(text):gmatch("[^,]+") do
		local word = normalize(part)
		if word:find("%w") then
			table.insert(words, word)
		end
	end

	return words
end

function Alerts.matches(text, words)
	local lower = text:lower()
	for _, word in words do
		-- cheap look first, since every label on screen goes through here
		if lower:find(word:match("%w+"), 1, true) and normalize(text):find(word, 1, true) then
			return true
		end
	end

	return false
end

Alerts.settings.words = Alerts.parseWords(DEFAULT_WORDS)

-- a countdown is one prompt however its number changes
local function keyOf(text)
	return (normalize(text):gsub("%d+", "#"))
end

local function onScreen(label)
	if label.TextTransparency >= 1 then
		return false
	end

	local current = label
	while current do
		if current:IsA("GuiObject") and not current.Visible then
			return false
		end
		if current:IsA("LayerCollector") then
			return current.Enabled
		end
		current = current.Parent
	end

	return false
end

-- every matching prompt showing right now, by key
local function prompts(gui, words, own)
	local found = {}
	for _, item in gui:GetDescendants() do
		if (item:IsA("TextLabel") or item:IsA("TextButton")) and not (own and item:IsDescendantOf(own)) then
			local text = item.Text
			if Alerts.matches(text, words) and onScreen(item) then
				found[keyOf(text)] = text
			end
		end
	end

	return found
end

function Alerts.build(Tab, ctx)
	local settings = Alerts.settings
	local trove = ctx.trove
	local focused = true
	local sound
	local rang = {}
	local lastRing = -math.huge
	local shown -- what was up at the last look, nil until there has been one
	local wasOpen = true -- whether an event could be joined then

	local function ring()
		if not sound then
			sound = Instance.new("Sound")
			sound.SoundId = SOUND
			sound.Parent = SoundService
			trove:Add(sound)
		end
		sound.Volume = settings.volume

		for i = 1, PINGS do
			task.delay((i - 1) * PING_GAP, function()
				sound:Play()
			end)
		end
	end

	Alerts.ring = ring

	local function looking()
		if isrbxactive then
			return isrbxactive()
		end

		return focused
	end

	local function alert(key, text)
		if rang[key] and os.clock() - rang[key] < REPEAT_GAP or os.clock() - lastRing < SAME_EVENT then
			return
		end
		if settings.tabbedOnly and looking() then
			return
		end

		rang[key] = os.clock()
		lastRing = os.clock()
		ring()
		ctx.notify("Event alert", (text:gsub("<[^>]->", "")), 8)
	end

	local function scan()
		local open = Events.open()
		if open and not wasOpen and settings.enabled then
			alert("signup", open .. " open, join now")
		end
		wasOpen = open ~= nil

		local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not settings.enabled or not gui then
			shown = nil
			return
		end

		local found = prompts(gui, settings.words, ctx.Sense.Gui)
		if shown then
			for key, text in found do
				if not shown[key] then
					alert(key, text)
				end
			end
		end
		shown = found
	end

	local function showStatus()
		if settings.watermark then
			ctx.Sense:SetWatermarkStatus(Events.status())
		else
			ctx.Sense:SetWatermarkStatus(nil)
		end
	end

	local Box = Tab:AddGroupbox({ Name = "Event alert", Side = "Left" })

	Box:AddToggle({
		Text = "Show events in the watermark",
		Description = "Lights up when an event can be joined, or says which world event is in your server and how far away. Counts down to the next event otherwise.",
		Flag = "AlertWatermark",
		Default = settings.watermark,
		Callback = function(value)
			settings.watermark = value
			WorldEvent.wanted.watermark = value
			showStatus()
		end,
	})

	Box:AddToggle({
		Text = "Search the map for world events",
		Description = "Loads the far parts of the map for a moment to find where one is. Waits until you're out of combat, as it can stutter a little.",
		Flag = "AlertSearch",
		Default = WorldEvent.settings.search,
		Callback = function(value)
			WorldEvent.settings.search = value
		end,
	})

	Box:AddToggle({
		Text = "Sound when an event starts",
		Description = "Rings when an event can be joined, or when one of these words shows up on screen or in a system message.",
		Flag = "AlertEnabled",
		Default = settings.enabled,
		Callback = function(value)
			settings.enabled = value
		end,
	})

	Box:AddToggle({
		Text = "Only while tabbed out",
		Flag = "AlertTabbedOnly",
		Default = settings.tabbedOnly,
		Callback = function(value)
			settings.tabbedOnly = value
		end,
	})

	Box:AddTextbox({
		Text = "Words to listen for",
		Flag = "AlertWords",
		Default = DEFAULT_WORDS,
		Placeholder = DEFAULT_WORDS,
		Callback = function(value)
			settings.words = Alerts.parseWords(value)
			-- what's already up isn't news just because the words changed
			shown = nil
		end,
	})

	Box:AddSlider({
		Text = "Volume",
		Flag = "AlertVolume",
		Default = settings.volume,
		Min = 1,
		Max = 10,
		Step = 1,
		Callback = function(value)
			settings.volume = value
		end,
	})

	Box:AddButton({
		Text = "Test in 5 seconds",
		Callback = function()
			ctx.notify("Event alert", "Tab out now to check you can hear it.", 4)
			task.delay(5, ring)
		end,
	})

	local Other = Tab:AddGroupbox({ Name = "Other servers", Side = "Right" })
	local count = Other:AddLabel({ Text = Servers.text(), Wrap = true })

	Other:AddButton({
		Text = "Join a server with a world event",
		Callback = function()
			ctx.notify("World event", JOIN[Servers.join()], 6)
		end,
	})

	local function showServers()
		count:Set(Servers.text())
	end

	trove:Connect(UserInputService.WindowFocused, function()
		focused = true
	end)
	trove:Connect(UserInputService.WindowFocusReleased, function()
		focused = false
	end)

	-- the game's own announcements in chat, which have no player behind them
	pcall(function()
		trove:Connect(TextChatService.MessageReceived, function(message)
			if settings.enabled and message.TextSource == nil and Alerts.matches(message.Text, settings.words) then
				alert(keyOf(message.Text), message.Text)
			end
		end)
	end)

	WorldEvent.wanted.watermark = settings.watermark
	WorldEvent.start(trove)
	HouseDoors.start(trove)
	Servers.start(trove, function()
		ring()
		ctx.notify("World event", "Another server just got one. Press the join button to go there.", 10)
	end)

	trove:Spawn(function()
		Events.load()
		while true do
			for _, look in { showStatus, showServers, scan } do
				local ok, err = pcall(look)
				if not ok then
					warn("[w_w] event alert:", err)
				end
			end
			task.wait(SCAN)
		end
	end)
end

return Alerts
