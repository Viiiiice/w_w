local Config = require("Config")
local Services = require("Util/Services")
local Path = require("Util/Path")
local Storage = require("Util/Storage")
local Sense = require("Packages/Sense")
local Signal = require("Packages/Signal")
local Allies = require("Util/Allies")

local Players = Services.Players
local RunService = Services.RunService
local LocalPlayer = Players.LocalPlayer

local UPDATE_INTERVAL = 0.2
local SIDE_INTERVAL = 1
local LOW_HEALTH = Color3.fromRGB(230, 60, 60)
local WHITE = Color3.new(1, 1, 1)
-- Every ESP part that can have its own color. Identity parts follow the group color (and the
-- ally / demon colors); the rest follow the health, posture or text defaults.
local KEYS = { "names", "distance", "weapon", "health", "posture", "limbs", "chams", "boxes", "boxFill", "boxHealth", "tracers" }
local IDENTITY = { names = true, chams = true, boxes = true, boxFill = true, tracers = true }
local BAR_BACK = Color3.fromRGB(15, 15, 15)
local LIMB_VALUE = "LIMB_HEALTH"
local LIMB_WIDTH = 34
local LIMB_GAP = 2
local LIMBS = {
	"LeftUpperArm",
	"RightUpperArm",
	"LeftUpperLeg",
	"RightUpperLeg"
}

local function group(enabled, color)
	return {
		enabled = enabled,
		color = color,
		names = true,
		distance = true,
		weapon = true,
		health = true,
		posture = true,
		limbs = false,
		chams = false,
		boxes = false,
		boxStyle = "Full",
		boxFill = false,
		boxHealth = true,
		tracers = false,
		hideOwn = false,
		-- Per-part color overrides, by key in KEYS. Missing means follow the default.
		colors = {}
	}
end

local entries = {}

local Esp = {
	settings = {
		enabled = false,
		range = Config.Visuals.Range,
		textSize = 13,
		maxChams = Config.Visuals.MaxOutlines,
		fill = 0.8,
		demonColor = true,
		tracerFrom = "Bottom",
		npcFilter = "All",
		npcPicked = {},
		players = group(true, Color3.fromRGB(150, 200, 60)),
		npcs = group(false, Color3.fromRGB(230, 200, 90)),
		colors = {
			demon = Color3.fromRGB(235, 70, 70),
			health = Color3.fromRGB(90, 220, 110),
			posture = Color3.fromRGB(240, 190, 60),
			low = LOW_HEALTH
		}
	},
	entries = entries,
	count = 0,
	npcNames = {},
	NpcNamesChanged = Signal.new()
}

local settings = Esp.settings
local trove
local enabledTrove
local folder
local pending = {}
local elapsed = 0
local sinceSides = 0

local function create(class, props)
	local inst = Instance.new(class)
	for k, v in props do
		inst[k] = v
	end

	return inst
end

local function guiParent()
	if Sense.GuiParent then
		return Sense.GuiParent
	end

	return LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

local function isDemon(model, player)
	local race = model:GetAttribute("Race") or model:GetAttribute("Team")

	return race == "Demon" or (player == nil and model:GetAttribute("Team") == "Demon")
end

-- What a part uses when it has no color of its own.
function Esp.baseColor(opts, key)
	if IDENTITY[key] then
		return opts.color
	elseif key == "distance" or key == "weapon" then
		return WHITE
	elseif key == "posture" then
		return settings.colors.posture
	end

	return settings.colors.health
end

function Esp.colorOf(opts, key)
	return opts.colors[key] or Esp.baseColor(opts, key)
end

-- Ally and demon colors win over the group color for the identity parts.
local function overrideFor(entry)
	if entry.player and Allies.settings.color and Allies.isAlly(entry.player) then
		return Allies.settings.allyColor
	end
	if settings.demonColor and isDemon(entry.model, entry.player) then
		return settings.colors.demon
	end

	return nil
end

local function recolor(entry)
	local override = overrideFor(entry)
	local colors = entry.colors
	for _, key in KEYS do
		colors[key] = IDENTITY[key] and override or Esp.colorOf(entry.opts, key)
	end
	entry.color = colors.names
end

function Esp.healthColor(fraction, high)
	return settings.colors.low:Lerp(high or settings.colors.health, math.clamp(fraction, 0, 1))
end

local function nameFor(model, player)
	if player then
		return player.DisplayName
	end

	return model:GetAttribute("NPCName") or model.Name
end

local function weaponFor(model)
	local data = model:FindFirstChild("WeaponData")
	local kind = data and data:FindFirstChild("Type")
	if kind and kind:IsA("StringValue") and kind.Value ~= "" then
		return kind.Value
	end

	local breath = model:GetAttribute("Breath")

	return type(breath) == "string" and breath ~= "" and breath or nil
end

local function playerOf(model)
	local player = Players:GetPlayerFromCharacter(model)
	if player or model:GetAttribute("IsNPC") then
		return player
	end

	local named = Players:FindFirstChild(model.Name)

	return named and named:IsA("Player") and named or nil
end

-- The faction decides when you both have one, otherwise the race. Anyone with neither is left in.
local function sameSide(model)
	local mine = LocalPlayer.Character
	if not mine then
		return false
	end

	local team, race = mine:GetAttribute("Team"), mine:GetAttribute("Race")
	local theirTeam, theirRace = model:GetAttribute("Team"), model:GetAttribute("Race")
	if team and theirTeam then
		return team == theirTeam
	end
	if race and theirRace then
		return race == theirRace
	end

	local side = team or race

	return side ~= nil and side == (theirTeam or theirRace)
end

local function wanted(model)
	if model == LocalPlayer.Character or not model:IsA("Model") then
		return false
	end

	local player = playerOf(model)
	if player then
		if Allies.settings.hide and Allies.isAlly(player) then
			return false
		end

		if settings.players.hideOwn and sameSide(model) then
			return false
		end

		return player ~= LocalPlayer and settings.players.enabled
	end
	if not settings.npcs.enabled then
		return false
	end
	if settings.npcs.hideOwn and sameSide(model) then
		return false
	end

	local filter = settings.npcFilter
	local picked = settings.npcPicked[nameFor(model)] == true
	if filter == "Only picked" then
		return picked
	elseif filter == "Hide picked" then
		return not picked
	end

	return true
end

local function namesPath()
	return string.format("%s/%d.json", Config.Visuals.NpcFolder, Storage.gameKey())
end

function Esp.npcList()
	local list = {}
	for name in Esp.npcNames do
		table.insert(list, name)
	end
	for name in settings.npcPicked do
		if not Esp.npcNames[name] then
			table.insert(list, name)
		end
	end
	table.sort(list)

	return list
end

local function sortedNames()
	local list = {}
	for name in Esp.npcNames do
		table.insert(list, name)
	end
	table.sort(list)

	return list
end

local function saveNames()
	Storage.queue(namesPath(), 2, sortedNames)
end

local function loadNames()
	for _, name in ipairs(Storage.readJson(namesPath()) or {}) do
		if type(name) == "string" and name ~= "" then
			Esp.npcNames[name] = true
		end
	end
	Esp.NpcNamesChanged:Fire()
end

local function noteNpc(model)
	if not model:IsA("Model") or playerOf(model) then
		return
	end

	local name = model:GetAttribute("NPCName")
	if type(name) ~= "string" or name == "" or Esp.npcNames[name] then
		return
	end

	Esp.npcNames[name] = true
	Esp.NpcNamesChanged:Fire()
	saveNames()
end

local function bar(parent, order, height)
	local back = create("Frame", {
		Size = UDim2.new(0, 70, 0, height + 2),
		BackgroundColor3 = BAR_BACK,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		LayoutOrder = order,
		Parent = parent
	})
	local fill = create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 0, height),
		BorderSizePixel = 0,
		Parent = back
	})

	return back, fill
end

local function text(parent, order)
	return create("TextLabel", {
		Size = UDim2.new(1, 0, 0, settings.textSize + 2),
		BackgroundTransparency = 1,
		FontFace = Sense.Theme.Font,
		TextSize = settings.textSize,
		TextColor3 = Color3.new(1, 1, 1),
		TextStrokeTransparency = 0.4,
		LayoutOrder = order,
		Parent = parent
	})
end

local function limbGrid(parent, order)
	local grid = create("Frame", {
		Size = UDim2.fromOffset(LIMB_WIDTH * 2 + LIMB_GAP, 9),
		BackgroundTransparency = 1,
		Visible = false,
		LayoutOrder = order,
		Parent = parent
	})
	local fills = {}
	for i in LIMBS do
		local back = create("Frame", {
			Position = UDim2.fromOffset((i - 1) % 2 * (LIMB_WIDTH + LIMB_GAP), (i - 1) // 2 * 5),
			Size = UDim2.fromOffset(LIMB_WIDTH, 4),
			BackgroundColor3 = BAR_BACK,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			Parent = grid
		})
		fills[i] = create("Frame", {
			Position = UDim2.fromOffset(1, 1),
			Size = UDim2.new(1, -2, 0, 2),
			BorderSizePixel = 0,
			Parent = back
		})
	end

	return grid, fills
end

local function setFill(fill, fraction, full, low)
	fraction = math.clamp(fraction, 0, 1)
	fill.Size = UDim2.new(fraction, -2 * fraction, 0, fill.Size.Y.Offset)
	fill.BackgroundColor3 = low and low:Lerp(full, fraction) or full
end

local function updateHealth(entry)
	local h = entry.humanoid
	setFill(entry.healthFill, h.MaxHealth > 0 and h.Health / h.MaxHealth or 0, entry.colors.health, settings.colors.low)
end

local function updatePosture(entry)
	local p = entry.postureValue
	if not p then
		entry.postureBar.Visible = false
		return
	end

	entry.postureBar.Visible = entry.opts.posture
	local max = p:IsA("DoubleConstrainedValue") and p.MaxValue or 100
	setFill(entry.postureFill, max > 0 and p.Value / max or 0, entry.colors.posture)
end

local function limbFraction(model, name)
	local part = model:FindFirstChild(name)
	local value = part and part:FindFirstChild(LIMB_VALUE)
	if not value or not value:IsA("DoubleConstrainedValue") then
		return nil
	end

	return if value.MaxValue > 0 then value.Value / value.MaxValue else 0
end

local function updateLimbs(entry)
	local fractions = entry.limbFractions
	for i, name in LIMBS do
		local fraction = limbFraction(entry.model, name)
		if fraction then
			entry.hasLimbs = true
		end
		fraction = fraction or 0
		if fractions[i] ~= fraction then
			fractions[i] = fraction
			setFill(entry.limbFills[i], fraction, entry.colors.limbs, settings.colors.low)
		end
	end

	entry.limbGrid.Visible = entry.opts.limbs and entry.hasLimbs
end

local function tint(color, text)
	return string.format('<font color="#%s">%s</font>', color:ToHex(), text)
end

local function escape(text)
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function updateInfo(entry)
	local opts = entry.opts
	local parts = {}
	if opts.distance and entry.distance < math.huge then
		table.insert(parts, tint(entry.colors.distance, string.format("%dm", entry.distance)))
	end
	if opts.weapon then
		local weapon = weaponFor(entry.model)
		if weapon then
			table.insert(parts, tint(entry.colors.weapon, escape(weapon)))
		end
	end

	local info = table.concat(parts, "  ")
	entry.info.Visible = info ~= ""
	if entry.info.Text ~= info then
		entry.info.Text = info
	end
end

local function style(entry)
	local opts = entry.opts
	recolor(entry)
	local colors = entry.colors
	entry.name.Text = nameFor(entry.model, entry.player)
	entry.name.TextColor3 = colors.names
	entry.name.Visible = opts.names
	entry.healthBar.Visible = opts.health
	entry.gui.MaxDistance = settings.range
	entry.gui.Enabled = opts.names or opts.distance or opts.weapon or opts.health or opts.posture or opts.limbs
	for _, label in { entry.name, entry.info } do
		label.TextSize = settings.textSize
		label.Size = UDim2.new(1, 0, 0, settings.textSize + 2)
	end

	if entry.highlight then
		entry.highlight.FillColor = colors.chams
		entry.highlight.OutlineColor = colors.chams
		entry.highlight.FillTransparency = settings.fill
	end

	updateHealth(entry)
	updatePosture(entry)
	updateInfo(entry)
	table.clear(entry.limbFractions)
	updateLimbs(entry)
end

local function removeEntry(model)
	local entry = entries[model]
	if entry then
		entries[model] = nil
		Esp.count -= 1
		enabledTrove:Remove(entry.trove)
	end

	local waiting = pending[model]
	if waiting then
		pending[model] = nil
		enabledTrove:Remove(waiting)
	end
end

local function addEntry(model)
	if entries[model] or not wanted(model) then
		return
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local head = model:FindFirstChild("Head")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not humanoid or not head or not root then
		if not pending[model] then
			local waiting = enabledTrove:Extend()
			pending[model] = waiting
			waiting:Connect(model.ChildAdded, function()
				if model:FindFirstChildOfClass("Humanoid") and model:FindFirstChild("Head") and model:FindFirstChild("HumanoidRootPart") then
					pending[model] = nil
					enabledTrove:Remove(waiting)
					addEntry(model)
				end
			end)
		end

		return
	end

	local entryTrove = enabledTrove:Extend()
	local gui = entryTrove:Add(create("BillboardGui", {
		Name = "w_wEsp",
		Adornee = head,
		AlwaysOnTop = true,
		LightInfluence = 0,
		Size = UDim2.fromOffset(200, 60),
		SizeOffset = Vector2.new(0, 0.5),
		StudsOffsetWorldSpace = Vector3.new(0, 1.2, 0),
		MaxDistance = settings.range,
		ResetOnSpawn = false
	}))
	create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 1),
		Parent = gui
	})

	local player = playerOf(model)
	local entry = {
		model = model,
		player = player,
		opts = player and settings.players or settings.npcs,
		humanoid = humanoid,
		head = head,
		root = root,
		gui = gui,
		trove = entryTrove,
		distance = math.huge,
		colors = {},
		postureValue = model:FindFirstChild("Posture"),
		limbFractions = {},
		hasLimbs = false,
		name = text(gui, 1),
		info = text(gui, 2)
	}
	entry.info.RichText = true
	recolor(entry)
	entry.healthBar, entry.healthFill = bar(gui, 3, 3)
	entry.postureBar, entry.postureFill = bar(gui, 4, 2)
	entry.limbGrid, entry.limbFills = limbGrid(gui, 5)

	entryTrove:Connect(humanoid.HealthChanged, function()
		updateHealth(entry)
	end)
	entryTrove:Connect(humanoid:GetPropertyChangedSignal("MaxHealth"), function()
		updateHealth(entry)
	end)
	if entry.postureValue then
		entryTrove:Connect(entry.postureValue.Changed, function()
			updatePosture(entry)
		end)
	end
	for _, attribute in { "Race", "Team" } do
		entryTrove:Connect(model:GetAttributeChangedSignal(attribute), function()
			style(entry)
		end)
	end
	entryTrove:Connect(model.AncestryChanged, function(_, parent)
		if not parent then
			removeEntry(model)
		end
	end)

	entries[model] = entry
	Esp.count += 1
	style(entry)
	gui.Parent = folder
end

local function highlightFor(entry)
	if not entry.highlight then
		local color = entry.colors.chams
		entry.highlight = entry.trove:Add(create("Highlight", {
			Name = "w_wOutline",
			Adornee = entry.model,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			FillColor = color,
			OutlineColor = color,
			FillTransparency = settings.fill,
			OutlineTransparency = 0,
			Enabled = false,
			Parent = folder
		}))
	end

	return entry.highlight
end

local function charactersFolder()
	return Path.find(Config.Visuals.Characters)
end

-- factions can show up after the character does, and yours can change
local function recheck()
	for model in table.clone(entries) do
		if not wanted(model) then
			removeEntry(model)
		end
	end
	local live = charactersFolder()
	for _, model in live and live:GetChildren() or {} do
		addEntry(model)
	end
	for _, player in Players:GetPlayers() do
		if player.Character then
			addEntry(player.Character)
		end
	end
end

local function step(dt)
	sinceSides += dt
	if sinceSides >= SIDE_INTERVAL and (settings.players.hideOwn or settings.npcs.hideOwn) then
		sinceSides = 0
		recheck()
	end

	elapsed += dt
	if elapsed < UPDATE_INTERVAL then
		return
	end
	elapsed = 0

	local character = LocalPlayer.Character
	local myRoot = character and character:FindFirstChild("HumanoidRootPart")
	local camera = workspace.CurrentCamera
	local origin = myRoot and myRoot.Position or (camera and camera.CFrame.Position)
	if not origin then
		return
	end

	local near = {}
	for _, entry in entries do
		local distance = math.floor((entry.root.Position - origin).Magnitude + 0.5)
		local inRange = distance <= settings.range
		if distance ~= entry.distance and inRange then
			entry.distance = distance
			updateInfo(entry)
		end
		entry.distance = distance

		if entry.opts.limbs and inRange then
			updateLimbs(entry)
		end

		if entry.opts.chams and inRange then
			table.insert(near, entry)
		elseif entry.highlight and entry.highlight.Enabled then
			entry.highlight.Enabled = false
		end
	end

	table.sort(near, function(a, b)
		return a.distance < b.distance
	end)
	for i, entry in near do
		local show = i <= settings.maxChams
		if show then
			highlightFor(entry).Enabled = true
		elseif entry.highlight and entry.highlight.Enabled then
			entry.highlight.Enabled = false
		end
	end
end

local function enable()
	enabledTrove = trove:Extend()
	folder = enabledTrove:Add(create("Folder", {
		Name = "w_wEsp"
	}))

	local live = charactersFolder()
	if live then
		enabledTrove:Connect(live.ChildAdded, addEntry)
		enabledTrove:Connect(live.ChildRemoved, removeEntry)
		for _, model in live:GetChildren() do
			addEntry(model)
		end
	end

	local function watchPlayer(player)
		if player == LocalPlayer then
			return
		end
		enabledTrove:Connect(player.CharacterAdded, function(model)
			task.defer(addEntry, model)
		end)
		if player.Character then
			addEntry(player.Character)
		end
	end
	enabledTrove:Connect(Players.PlayerAdded, watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end

	enabledTrove:Connect(RunService.Heartbeat, step)
	folder.Parent = guiParent()
	elapsed = UPDATE_INTERVAL
end

local function disable()
	if enabledTrove then
		trove:Remove(enabledTrove)
		enabledTrove = nil
	end
	table.clear(entries)
	table.clear(pending)
	folder = nil
	Esp.count = 0
end

function Esp.setEnabled(value)
	settings.enabled = value
	if value and not enabledTrove and trove then
		enable()
	elseif not value then
		disable()
	end
end

function Esp.refresh()
	if not enabledTrove then
		return
	end

	recheck()

	for _, entry in entries do
		style(entry)
	end
	elapsed = UPDATE_INTERVAL
end

function Esp.start(parentTrove)
	trove = parentTrove
	trove:Add(disable)
	loadNames()

	-- Ally changes recolor or hide entries right away, without waiting on any tab.
	trove:Connect(Allies.Changed, function()
		task.defer(Esp.refresh)
	end)

	local live = charactersFolder()
	if live then
		trove:Connect(live.ChildAdded, function(model)
			task.defer(noteNpc, model)
		end)
		for _, model in live:GetChildren() do
			noteNpc(model)
		end
	end

	if settings.enabled then
		enable()
	end
end

return Esp
