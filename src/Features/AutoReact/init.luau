local Shorten = require("Util/Shorten")
local Reactions = require("Features/AutoReact/Reactions")
local Engine = require("Features/AutoReact/Engine")
local Ball = require("Features/AutoReact/Ball")
local HitboxView = require("Features/AutoReact/HitboxView")
local GameMoves = require("Features/AutoReact/GameMoves")
local Sources = require("Features/AutoReact/Sources")
local WeaponTiming = require("Features/AutoReact/WeaponTiming")
local Logger = require("Features/AnimationLogger/Logger")
local Names = require("Features/AnimationLogger/Names")

local DIGITS = { "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", [0] = "Zero" }

local MISS_TIME = 6
local MISS_GAP = 0.5

local AutoReact = {
	Title = "Auto react",
	Icon = "shield",
}

local function keyName(text)
	local wanted = text:gsub("%s", ""):lower()
	wanted = (DIGITS[tonumber(wanted)] or wanted):lower()

	for _, code in Enum.KeyCode:GetEnumItems() do
		if code ~= Enum.KeyCode.Unknown and code.Name:lower() == wanted then
			return code.Name
		end
	end

	return nil
end

local function nameOf(id)
	local entry = Logger.get(id)

	return entry and entry.name or Names.get(id) or "an unnamed attack"
end

local function buildMain(Tab, settings)
	local Main = Tab:AddGroupbox({ Name = "Auto react", Side = "Left" })

	Main:AddToggle({
		Text = "Enabled",
		Flag = "ReactEnabled",
		Default = false,
		Callback = function(value)
			settings.enabled = value
		end,
	}):AddKeybind({ Text = "Auto react", Flag = "ReactEnabledKey", Mode = "Toggle" })

	Main:AddToggle({
		Text = "Say why it failed",
		Description = "When a hit gets through, a notification tells you what went wrong.",
		Flag = "ReactNotifyMiss",
		Default = settings.explain,
		Callback = function(value)
			settings.explain = value
		end,
	})

	Main:AddToggle({
		Text = "Parry the ball in Temari Ball",
		Description = "Parries only the ball while that event is on, and leaves other attacks alone.",
		Flag = "ReactBall",
		Default = Ball.settings.enabled,
		Callback = function(value)
			Ball.settings.enabled = value
		end,
	})

	Main:AddDivider()

	Main:AddDropdown({
		Text = "React to",
		Description = "Your own and proven ones always work.",
		Flag = "ReactSources",
		Options = Sources.GROUPS,
		Multi = true,
		Default = settings.sources,
		Callback = function(value)
			settings.sources = value or {}
		end,
	})

	Main:AddToggle({
		Text = "React to learned animations",
		Flag = "ReactUseLearned",
		Default = settings.useLearned,
		Callback = function(value)
			settings.useLearned = value
		end,
	})

	Main:AddToggle({
		Text = "React to motion guesses",
		Flag = "ReactUseSuggested",
		Default = settings.useSuggested,
		Callback = function(value)
			settings.useSuggested = value
		end,
	})

	Main:AddToggle({
		Text = "Use game move data",
		Flag = "ReactGameMoves",
		Default = settings.useGameMoves,
		Callback = function(value)
			settings.useGameMoves = value
		end,
	})
end

local function buildConditions(Tab, settings)
	local When = Tab:AddGroupbox({ Name = "When to react", Side = "Left" })

	When:AddSlider({
		Text = "Range",
		Flag = "ReactRange",
		Suffix = " studs",
		Default = settings.range,
		Min = 4,
		Max = 80,
		Step = 1,
		Callback = function(value)
			settings.range = value
		end,
	})

	When:AddSlider({
		Text = "Swing reach",
		Description = "How close a normal M1 swing has to be before a parry is spent on it. Everything else goes by Range.",
		Flag = "ReactSwingReach",
		Suffix = " studs",
		Default = settings.swingReach,
		Min = 4,
		Max = 40,
		Step = 1,
		Callback = function(value)
			settings.swingReach = value
		end,
	})

	When:AddToggle({
		Text = "Only when they face me",
		Flag = "ReactFacing",
		Default = settings.facingOnly,
		Callback = function(value)
			settings.facingOnly = value
		end,
	})

	When:AddSlider({
		Text = "Facing angle",
		Flag = "ReactFacingAngle",
		Suffix = "°",
		Default = settings.facingAngle,
		Min = 20,
		Max = 180,
		Step = 1,
		Callback = function(value)
			settings.facingAngle = value
		end,
	})

	When:AddToggle({
		Text = "Skip my own faction / race",
		Description = "No parry or dash for attacks coming from your own side.",
		Flag = "ReactSkipOwn",
		Default = settings.skipOwn,
		Callback = function(value)
			settings.skipOwn = value
		end,
	})

	When:AddToggle({
		Text = "Cancel on feint",
		Flag = "ReactFeint",
		Default = settings.cancelOnFeint,
		Callback = function(value)
			settings.cancelOnFeint = value
		end,
	})

	When:AddToggle({
		Text = "Dodge when parry is on cooldown",
		Description = "Dodges an attack that lands before you can parry again, unless you're holding block.",
		Flag = "ReactDodgeCooldown",
		Default = settings.dodgeOnCooldown,
		Callback = function(value)
			settings.dodgeOnCooldown = value
		end,
	})

	When:AddToggle({
		Text = "Feint my swing to parry",
		Description = "Cancels your own M1 when it's in the way of a parry, using your feint key from the game's settings.",
		Flag = "ReactFeintToParry",
		Default = settings.feintToParry,
		Callback = function(value)
			settings.feintToParry = value
		end,
	})
end

local function buildTiming(Tab, settings, trove)
	local Timing = Tab:AddGroupbox({ Name = "Timing", Side = "Left" })

	local pingInfo = Timing:AddLabel({ Text = "Ping: ..." })
	local earlyInfo = Timing:AddLabel({ Text = "Pressing early: ..." })

	Timing:AddSlider({
		Text = "Press early",
		Flag = "ReactLead",
		Suffix = " ms",
		Default = math.floor(settings.lead * 1000 + 0.5),
		Min = 0,
		Max = 400,
		Step = 1,
		Callback = function(value)
			settings.lead = value / 1000
		end,
	})

	Timing:AddDropdown({
		Text = "Ping adjustment",
		Flag = "ReactPingMode",
		Options = { "Auto", "Manual", "Off" },
		Default = settings.pingMode,
		Callback = function(value)
			settings.pingMode = value or "Auto"
		end,
	})

	Timing:AddSlider({
		Text = "Auto amount",
		Description = "Auto always covers one whole ping. This only changes anything above that.",
		Flag = "ReactPingScale",
		Suffix = "%",
		Default = math.floor(settings.pingScale * 100 + 0.5),
		Min = 0,
		Max = 150,
		Step = 1,
		Callback = function(value)
			settings.pingScale = value / 100
		end,
	})

	Timing:AddSlider({
		Text = "Manual adjustment",
		Flag = "ReactPingManual",
		Suffix = " ms",
		Default = settings.pingManual,
		Min = 0,
		Max = 500,
		Step = 1,
		Callback = function(value)
			settings.pingManual = value
		end,
	})

	trove:Spawn(function()
		local last
		while true do
			pcall(function()
				local total = math.round(Engine.early() * 1000)
				local lead = math.round(settings.lead * 1000)
				local ping = string.format("Ping: %d ms", math.round(Engine.ping() * 1000))
				local early = string.format("Pressing %d ms early (%d ping + %d)", total, total - lead, lead)
				if ping .. early ~= last then
					last = ping .. early
					pingInfo:Set(ping)
					earlyInfo:Set(early)
				end
			end)
			task.wait(0.5)
		end
	end)
end

local function buildBlocking(Tab, settings)
	local Blocking = Tab:AddGroupbox({ Name = "Input blocking", Side = "Left" })

	Blocking:AddToggle({
		Text = "Block input",
		Description = "Holds back your M1 and M2 from just before a parry until it's done, so your own swing can't cancel it.",
		Flag = "ReactHoldInputs",
		Default = settings.holdInputs,
		Callback = function(value)
			settings.holdInputs = value
		end,
	})

	Blocking:AddToggle({
		Text = "Block skill keys 1-0 too",
		Flag = "ReactHoldSkills",
		Default = settings.holdSkills,
		Callback = function(value)
			settings.holdSkills = value
		end,
	})

	Blocking:AddSlider({
		Text = "Keep blocking after the press",
		Flag = "ReactHoldTime",
		Suffix = " ms",
		Default = math.floor(settings.holdTime * 1000 + 0.5),
		Min = 100,
		Max = 1000,
		Step = 10,
		Callback = function(value)
			settings.holdTime = value / 1000
		end,
	})
end

local function buildKeys(Tab, settings, notify)
	local Keys = Tab:AddGroupbox({ Name = "Keys", Side = "Right" })

	for _, action in ipairs(Reactions.ACTIONS) do
		local box
		box = Keys:AddTextbox({
			Text = action .. " key",
			Flag = "ReactKey" .. action,
			Default = settings.keys[action],
			Placeholder = "F",
			Callback = function(value)
				local name = keyName(value)
				if name then
					settings.keys[action] = name
				else
					notify("Unknown key", string.format('"%s" isn\'t a key, so %s stays on %s.', value, action, settings.keys[action]))
				end
				box:Set(settings.keys[action], true)
			end,
		})
	end

	Keys:AddDropdown({
		Text = "Input method",
		Flag = "ReactInputMethod",
		Options = { "Auto", "VirtualInputManager" },
		Default = settings.inputMethod,
		Callback = function(value)
			settings.inputMethod = value or "Auto"
		end,
	})

	for _, action in ipairs(Reactions.ACTIONS) do
		Keys:AddButton({
			Text = "Test " .. action,
			Callback = function()
				Engine.send(action)
			end,
		})
	end
end

local function buildHitboxes(Tab, settings, trove)
	local Boxes = Tab:AddGroupbox({ Name = "Hitboxes", Side = "Right" })

	local gameInfo = Boxes:AddLabel({ Text = "Game moves: loading" })
	local ownInfo = Boxes:AddLabel({ Text = "Hitboxes you added: 0" })

	Boxes:AddToggle({
		Text = "Use hitboxes for range",
		Flag = "ReactUseHitboxes",
		Default = settings.useHitboxes,
		Callback = function(value)
			settings.useHitboxes = value
		end,
	})

	Boxes:AddSlider({
		Text = "Hitbox padding",
		Flag = "ReactHitboxPadding",
		Suffix = " studs",
		Default = settings.hitboxPadding,
		Min = 0,
		Max = 10,
		Step = 0.1,
		Callback = function(value)
			settings.hitboxPadding = value
		end,
	})

	Boxes:AddSlider({
		Text = "Game hitbox forward",
		Flag = "ReactGameForward",
		Suffix = "%",
		Default = math.floor(GameMoves.forward * 100 + 0.5),
		Min = 0,
		Max = 100,
		Step = 5,
		Callback = function(value)
			GameMoves.setForward(value / 100)
		end,
	})

	local function updateOwn()
		ownInfo:Set(string.format("Hitboxes you added: %d", Reactions.hitboxCount()))
	end

	trove:Connect(Reactions.Changed, updateOwn)
	trove:Connect(GameMoves.Changed, function()
		if GameMoves.count > 0 then
			gameInfo:Set(string.format("Game moves: %d (%d anims)", GameMoves.count, GameMoves.animations))
		else
			gameInfo:Set("Game moves: none in this game")
		end
	end)
end

local function buildView(Tab)
	local View = Tab:AddGroupbox({ Name = "Hitbox view", Side = "Right" })

	View:AddToggle({
		Text = "Show hitboxes",
		Flag = "ReactShowHitboxes",
		Default = false,
		Callback = function(value)
			HitboxView.enabled = value
			if not value then
				HitboxView.clear()
			end
		end,
	})

	View:AddToggle({
		Text = "Show my own moves",
		Flag = "ReactViewMine",
		Default = HitboxView.mine,
		Callback = function(value)
			HitboxView.mine = value
		end,
	})

	View:AddToggle({
		Text = "Show through walls",
		Flag = "ReactViewOnTop",
		Default = HitboxView.onTop,
		Callback = function(value)
			HitboxView.onTop = value
			HitboxView.redraw()
		end,
	})

	View:AddDropdown({
		Text = "Shape",
		Description = "The game checks a ball, so a box's corners don't hit.",
		Flag = "ReactViewShape",
		Options = HitboxView.SHAPES,
		Default = HitboxView.shape,
		Callback = function(value)
			HitboxView.shape = value or "Box"
			HitboxView.redraw()
		end,
	})

	View:AddSlider({
		Text = "Draw range",
		Flag = "ReactViewRange",
		Suffix = " studs",
		Default = HitboxView.range,
		Min = 25,
		Max = 500,
		Step = 5,
		Callback = function(value)
			HitboxView.range = value
		end,
	})

	View:AddSlider({
		Text = "Transparency",
		Flag = "ReactViewTransparency",
		Suffix = "%",
		Default = math.floor(HitboxView.transparency * 100 + 0.5),
		Min = 0,
		Max = 90,
		Step = 5,
		Callback = function(value)
			HitboxView.transparency = value / 100
		end,
	})

	View:AddColorPicker({
		Text = "In range color",
		Flag = "ReactViewInside",
		Default = HitboxView.colors.inside,
		Callback = function(color)
			HitboxView.colors.inside = color
		end,
	})

	View:AddColorPicker({
		Text = "Out of range color",
		Flag = "ReactViewOutside",
		Default = HitboxView.colors.outside,
		Callback = function(color)
			HitboxView.colors.outside = color
		end,
	})

	View:AddColorPicker({
		Text = "My moves color",
		Flag = "ReactViewMineColor",
		Default = HitboxView.colors.mine,
		Callback = function(color)
			HitboxView.colors.mine = color
		end,
	})
end

local function watchMisses(ctx)
	local last = 0

	ctx.trove:Connect(Engine.Missed, function(id, reason, title)
		local now = os.clock()
		if now - last < MISS_GAP then
			return
		end

		last = now
		ctx.notify((title or "Hit by ") .. nameOf(id), reason, MISS_TIME)
	end)

	ctx.trove:Connect(Engine.Switched, function(id)
		ctx.notify(
			"Dashing " .. nameOf(id),
			"It keeps going through your parry, so w_w dashes it from now on. You can change that in Reactions.",
			MISS_TIME
		)
	end)

	ctx.trove:Connect(Engine.Fixed, function(id, moved)
		if moved.blocked then
			ctx.notify(
				"Fixed " .. nameOf(id),
				string.format(
					"You pressed early and only blocked, so %s moved from %.2fs to %.2fs.%s",
					moved.action,
					moved.from,
					moved.to,
					Reactions.isMoved(Reactions.get(id)) and " You can undo it in Reactions." or ""
				),
				MISS_TIME
			)

			return
		end

		ctx.notify(
			"Fixed " .. nameOf(id),
			string.format(
				"%s moved from %.2fs to %.2fs, where %d hits really landed.%s",
				moved.action,
				moved.from,
				moved.to,
				moved.hits,
				moved.guess and "" or " You can undo it in Reactions."
			),
			MISS_TIME
		)
	end)
end

function AutoReact.build(Tab, ctx)
	local settings = Engine.settings

	buildMain(Tab, settings)
	buildConditions(Tab, settings)
	buildTiming(Tab, settings, ctx.trove)
	buildBlocking(Tab, settings)
	buildKeys(Tab, settings, ctx.notify)
	buildHitboxes(Tab, settings, ctx.trove)
	buildView(Tab)
	watchMisses(ctx)

	Engine.start(ctx.trove)
	Ball.start(ctx.trove)
	WeaponTiming.start(ctx.trove)
end

function AutoReact.status()
	local ping = math.round(Engine.ping() * 1000)
	local early = math.round(Engine.early() * 1000)

	return {
		"Auto react: " .. (Engine.settings.enabled and "on" or "off"),
		string.format("Ping: %d ms, pressing %d ms early", ping, early),
		"Last hit taken: " .. (Engine.lastMiss and Shorten(nameOf(Engine.lastMiss), 22) or "none")
	}
end

return AutoReact
