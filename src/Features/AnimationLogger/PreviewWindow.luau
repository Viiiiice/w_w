local Services = require("Util/Services")
local Trove = require("Packages/Trove")
local Rig = require("Features/AnimationLogger/Rig")
local HitEditor = require("Features/AnimationLogger/HitEditor")
local Logger = require("Features/AnimationLogger/Logger")
local Reactions = require("Features/AutoReact/Reactions")
local GameMoves = require("Features/AutoReact/GameMoves")
local Sources = require("Features/AutoReact/Sources")
local Motion = require("Features/AutoReact/Motion")

local UserInputService = Services.UserInputService
local RunService = Services.RunService
local ContextActionService = Services.ContextActionService
local GuiService = Services.GuiService

local PreviewWindow = {}

local DEFAULT_THEME = {
	FontColor = Color3.fromRGB(205, 205, 205),
	MainColor = Color3.fromRGB(31, 31, 31),
	BackgroundColor = Color3.fromRGB(23, 23, 23),
	WindowColor = Color3.fromRGB(17, 17, 17),
	WindowBorder = Color3.fromRGB(60, 60, 60),
	AccentColor = Color3.fromRGB(150, 200, 60),
	OutlineColor = Color3.fromRGB(48, 48, 48),
	DisabledTextColor = Color3.fromRGB(144, 144, 144),
	RiskColor = Color3.fromRGB(255, 50, 50),
	Black = Color3.new(0, 0, 0),
}
local THEME_KEYS = {
	FontColor = "Text",
	MainColor = "ControlTop",
	BackgroundColor = "Groupbox",
	WindowColor = "Background",
	WindowBorder = "WindowBorderLight",
	AccentColor = "Accent",
	OutlineColor = "BorderLight",
	DisabledTextColor = "TextDim",
	Black = "Outline",
}
local ACTION_COLORS = {
	Dash = Color3.fromRGB(90, 220, 120),
}

local SPEEDS = { 0.25, 0.5, 1, 1.5, 2 }
local MAX_LIST_ITEMS = 200
local LIST_WIDTH = 180
local MARKER_WIDTH = 190
local START_SIZE = Vector2.new(760, 540)
local MIN_SIZE = Vector2.new(660, 490)
local MAX_SIZE = Vector2.new(1600, 1000)
local HIT_STEPS = { 0.1, 0.25, 0.5, 1 }
local HIT_FIELDS = {
	{ "Size X", "size", 1 },
	{ "Size Y", "size", 2 },
	{ "Size Z", "size", 3 },
	{ "Offset X", "offset", 1 },
	{ "Offset Y", "offset", 2 },
	{ "Offset Z", "offset", 3 },
}
local DEFAULT_HIT = { size = { 5, 5, 6 }, offset = { 0, 0, -3.5 }, shape = "Block" }
local PRESETS = {
	{ name = "Short swing", hit = DEFAULT_HIT },
	{ name = "Long swing", hit = { size = { 6, 6, 10 }, offset = { 0, 0, -5.5 }, shape = "Block" } },
	{ name = "Wide swing", hit = { size = { 10, 5, 7 }, offset = { 0, 0, -4 }, shape = "Block" } },
	{ name = "Component size", hit = { size = { 12, 12, 12 }, offset = { 0, 0, -6 }, shape = "Ball" } },
	{ name = "All around them", hit = { size = { 16, 16, 16 }, offset = { 0, 0, 0 }, shape = "Ball" } }
}
local FILTERS = {
	{ "All", "Combat", "NPC" },
	{ "Components", "Guess" },
	{ "Parry", "Dash", "None" }
}
local FILTER_GROUPS = {
	Combat = "Combat swings",
	Components = "Components",
	NPC = "NPC attacks"
}
local HIT_COLOR = Color3.fromRGB(255, 60, 60)
local GAME_HIT_COLOR = Color3.fromRGB(255, 170, 50)
local BLOCK_CAMERA_ACTION = "w_wPreviewBlockCamera"
local MENU_WIDTH = 176
local MENU_ROW = 18
local TICK_REACH = 7
local SNAP_REACH = 5
local CLICK_REACH = 4
local DOUBLE_CLICK = 0.35
local NUDGE = 0.01
local MAX_ZOOM = 70
local FOV = 40
local EDIT_KEYS_ACTION = "w_wPreviewEditKeys"

local library
local gui
local ui = {}
local themed = {}
local uiTrove = Trove.new()
local state = {
	finished = false,
	entry = nil,
	rigKind = "Me",
	rig = nil,
	track = nil,
	playing = true,
	looped = true,
	speedIndex = 3,
	yaw = math.pi,
	pitch = 0.15,
	zoom = 8,
	defaultZoom = 8,
	height = 0,
	search = "",
	listFilter = "All",
	listDirty = true,
	markersDirty = true,
	lastListRefresh = 0,
	lastThemeCheck = 0,
	themeKey = "",
	cameraBlocked = false,
	keysBound = false,
	action = "Parry",
	markerIndex = nil,
	result = nil,
	confirmClear = 0,
	page = "Markers",
	hitIndex = nil,
	hitStepIndex = 3,
	showAllHits = true,
	hitMode = "Move",
	hitsDirty = true,
	tickDrag = nil,
	draft = nil,
	lastClick = 0,
	lastClickX = 0,
}

local function senseTheme()
	return library and library.Theme
end

local function color(key)
	local t = senseTheme()
	local mapped = t and THEME_KEYS[key] and t[THEME_KEYS[key]]
	if typeof(mapped) == "Color3" then
		return mapped
	end
	return DEFAULT_THEME[key]
end

local function font(bold)
	local t = senseTheme()
	local face = t and (bold and t.FontBold or t.Font)
	if typeof(face) == "Font" then
		return face
	end
	return Font.fromName("Arimo", bold and Enum.FontWeight.Bold or Enum.FontWeight.Regular)
end

local function theme(inst, props)
	themed[inst] = props
	for prop, key in pairs(props) do
		inst[prop] = color(key)
	end
	return inst
end

local function applyTheme()
	for inst, props in pairs(themed) do
		if inst.Parent then
			for prop, key in pairs(props) do
				inst[prop] = color(key)
			end
		else
			themed[inst] = nil
		end
	end
end

local function themeKey()
	local parts = {}
	for key in pairs(DEFAULT_THEME) do
		table.insert(parts, key .. tostring(color(key)))
	end
	table.sort(parts)
	return table.concat(parts)
end

local function new(class, props, children)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	return inst
end

local layoutOrder = 0
local function nextOrder()
	layoutOrder += 1
	return layoutOrder
end

local function label(props)
	local colorKey = props.ColorKey or "FontColor"
	props.ColorKey = nil
	local l = new("TextLabel", {
		LayoutOrder = nextOrder(),
		BackgroundTransparency = 1,
		FontFace = font(),
		TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	for k, v in pairs(props) do
		l[k] = v
	end
	theme(l, { TextColor3 = colorKey })
	return l
end

local function highlight(outer, idleKey)
	uiTrove:Connect(outer.MouseEnter, function()
		outer.BorderColor3 = color("AccentColor")
	end)
	uiTrove:Connect(outer.MouseLeave, function()
		outer.BorderColor3 = color(idleKey or "Black")
	end)
end

local function button(parent, text, size)
	local outer = new("TextButton", {
		Size = size or UDim2.new(1, 0, 0, 20),
		LayoutOrder = nextOrder(),
		BorderSizePixel = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = parent,
	})
	theme(outer, { BackgroundColor3 = "Black", BorderColor3 = "Black" })
	local inner = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = outer,
	}, {
		new("UIGradient", {
			Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(212, 212, 212)),
			Rotation = 90,
		}),
	})
	theme(inner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
	local text_ = label({
		Size = UDim2.fromScale(1, 1),
		Text = text,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = inner,
	})
	highlight(outer)
	return outer, text_
end

local function groupbox(parent, title, position, size)
	local outer = new("Frame", {
		Position = position,
		Size = size,
		BorderSizePixel = 1,
		Parent = parent,
	})
	theme(outer, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "Black" })
	local inner = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = outer,
	})
	theme(inner, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
	label({
		Size = UDim2.new(1, -8, 0, 18),
		Position = UDim2.fromOffset(6, 2),
		Text = title,
		FontFace = font(true),
		Parent = inner,
	})
	return new("Frame", {
		Size = UDim2.new(1, -8, 1, -26),
		Position = UDim2.fromOffset(4, 22),
		BackgroundTransparency = 1,
		Parent = inner,
	})
end

local function row(parent, position)
	return new("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		Position = position,
		BackgroundTransparency = 1,
		Parent = parent,
	}, {
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
end

local function setStatus(text, isError)
	local key = isError and "RiskColor" or "DisabledTextColor"
	ui.status.Text = text or ""
	themed[ui.status] = { TextColor3 = key }
	ui.status.TextColor3 = color(key)
end

local function speed()
	return SPEEDS[state.speedIndex]
end

local function applySpeed()
	if state.track then
		state.track:AdjustSpeed(state.playing and speed() or 0)
	end
	ui.speed.Text = string.format("%gx", speed())
	ui.playLabel.Text = state.playing and "Pause" or "Play"
end

local function stopTrack()
	local track, animation = state.track, state.animation
	state.track, state.animation = nil, nil
	uiTrove:Set("track", nil)
	if track then
		pcall(track.Stop, track, 0)
		pcall(track.Destroy, track)
	end
	if animation then
		animation:Destroy()
	end
end

local function loadTrack(animator)
	stopTrack()

	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. state.entry.id
	local ok, track = pcall(animator.LoadAnimation, animator, animation)
	if not ok or not track then
		animation:Destroy()
		setStatus("Couldn't load this animation (it may belong to another game/group).", true)
		return
	end

	track.Looped = state.looped
	uiTrove:Set("track", track.Stopped:Connect(function()
		if state.track == track and not track.Looped and not track.IsPlaying then
			state.finished = true
			state.playing = false
			applySpeed()
		end
	end))
	track:Play(0)
	state.track, state.animation = track, animation
	state.finished = false
	state.markersDirty = true
	state.hitsDirty = true
	applySpeed()
end

local function resetCamera()
	state.yaw, state.pitch, state.zoom = math.pi, 0.15, state.defaultZoom
end

local function rebuildRig()
	stopTrack()
	if state.rig then
		state.rig:Destroy()
		state.rig = nil
	end

	if not state.entry then
		return
	end
	setStatus("")

	local owner = state.entry.ownerList[1]
	local rig, animator = Rig.build(Rig.findSource(state.rigKind, owner))
	if not rig then
		setStatus(animator, true)
		return
	end

	rig.Parent = ui.world
	state.rig = rig

	local size = rig:GetExtentsSize()
	state.height = 0
	state.defaultZoom = math.max(size.Y, size.X) * 1.6 + 2
	resetCamera()

	loadTrack(animator)
end

local function escape(text)
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function setRowSelected(r, selected)
	r.selected = selected
	local border = selected and "AccentColor" or "OutlineColor"
	local text = selected and "AccentColor" or "FontColor"
	themed[r.button] = { BackgroundColor3 = "MainColor", BorderColor3 = border }
	themed[r.text] = { TextColor3 = text }
	r.button.BorderColor3 = color(border)
	r.text.TextColor3 = color(text)
end

local function listRow(list, rows, i, height, onClick)
	local r = rows[i]
	if r then
		return r
	end

	local outer = new("TextButton", {
		Size = UDim2.new(1, -5, 0, height),
		BorderSizePixel = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = list,
	})
	theme(outer, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
	local text = label({
		Size = UDim2.new(1, -10, 1, 0),
		Position = UDim2.fromOffset(5, 0),
		RichText = true,
		Parent = outer,
	})
	r = { button = outer, text = text, selected = false }
	uiTrove:Connect(outer.MouseEnter, function()
		outer.BorderColor3 = color("AccentColor")
	end)
	uiTrove:Connect(outer.MouseLeave, function()
		outer.BorderColor3 = color(r.selected and "AccentColor" or "OutlineColor")
	end)
	uiTrove:Connect(outer.MouseButton1Click, function()
		onClick(r)
	end)
	rows[i] = r
	return r
end

local function scrollList(parent, position, size)
	local list = new("ScrollingFrame", {
		Position = position,
		Size = size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = parent,
	}, {
		new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIPadding", { PaddingTop = UDim.new(0, 1), PaddingLeft = UDim.new(0, 1) }),
	})
	theme(list, { ScrollBarImageColor3 = "AccentColor" })
	return list
end

local function matchesFilter(id)
	local filter = state.listFilter
	if filter == "All" then
		return true
	elseif FILTER_GROUPS[filter] then
		return Sources.groupOf(id) == FILTER_GROUPS[filter]
	elseif filter == "Guess" then
		local r = Reactions.get(id)
		return r ~= nil and r.suggested == true
	end

	local markers = Reactions.markers(id)
	if filter == "None" then
		return #markers == 0 and GameMoves.reaction(id) == nil
	end
	for _, m in ipairs(markers) do
		if m.action == filter then
			return true
		end
	end

	return false
end

local function refreshList()
	state.listDirty = false
	state.lastListRefresh = os.clock()

	local list = Logger.list({ text = state.search })
	if state.listFilter ~= "All" then
		local kept = {}
		for _, entry in ipairs(list) do
			if matchesFilter(entry.id) then
				table.insert(kept, entry)
			end
		end
		list = kept
	end
	local selectedId = state.entry and state.entry.id
	local count = math.min(#list, MAX_LIST_ITEMS)
	local sub = color("DisabledTextColor"):ToHex()
	local accent = color("AccentColor"):ToHex()

	for i = 1, count do
		local entry = list[i]
		local r = listRow(ui.list, ui.rows, i, 32, function(r)
			local e = r.id and Logger.get(r.id)
			if e then
				PreviewWindow.show(e)
			end
		end)
		r.id = entry.id
		r.button.LayoutOrder = i
		r.button.Visible = true
		local tag = ""
		local saved = Reactions.get(entry.id)
		if saved and saved.suggested then
			tag = string.format(' <font color="#%s">○</font>', accent)
		elseif Reactions.has(entry.id) then
			tag = string.format(' <font color="#%s">●</font>', accent)
		elseif GameMoves.reaction(entry.id) then
			tag = string.format(' <font color="#%s">●</font>', GAME_HIT_COLOR:ToHex())
		end
		r.text.Text = string.format(
			'%s%s\n<font size="12" color="#%s">%s</font>',
			escape(entry.name),
			tag,
			sub,
			entry.id
		)
		setRowSelected(r, entry.id == selectedId)
	end
	for i = count + 1, #ui.rows do
		ui.rows[i].button.Visible = false
	end

	ui.empty.Visible = count == 0
	ui.empty.Text = Logger.count == 0 and "No animations logged yet." or "No matches."
end

local function currentMarkers()
	return state.entry and Reactions.markers(state.entry.id) or {}
end

local function markerColor(action)
	return ACTION_COLORS[action] or color("AccentColor")
end

local function updateMarkerControls()
	for action, text in ui.actionLabels do
		local picked = action == state.action
		themed[text] = not picked and { TextColor3 = "DisabledTextColor" } or nil
		text.TextColor3 = picked and markerColor(action) or color("DisabledTextColor")
	end
end

local function tickTime(kind, index, t)
	local drag = state.tickDrag
	if drag and drag.kind == kind and drag.index == index then
		return drag.t
	end

	return t
end

local function refreshTicks(markers)
	local track = state.track
	local length = track and track.Length or 0
	for i, m in ipairs(markers) do
		local tick = ui.ticks[i]
		if not tick then
			tick = {
				line = new("Frame", {
					AnchorPoint = Vector2.new(0.5, 0),
					BorderSizePixel = 0,
					ZIndex = 4,
					Parent = ui.timelineInner,
				}),
				knob = new("Frame", {
					AnchorPoint = Vector2.new(0.5, 0),
					BorderColor3 = Color3.new(0, 0, 0),
					BorderSizePixel = 1,
					ZIndex = 5,
					Parent = ui.timelineInner,
				}),
			}
			ui.ticks[i] = tick
		end
		local visible = length > 0
		local x = visible and math.clamp(tickTime("marker", i, m.t) / length, 0, 1) or 0
		local selected = i == state.markerIndex
		local c = markerColor(m.action)
		tick.line.Visible = visible
		tick.line.BackgroundColor3 = selected and color("FontColor") or c
		tick.line.Position = UDim2.fromScale(x, 0)
		tick.line.Size = UDim2.new(0, selected and 2 or 1, 1, 0)
		tick.knob.Visible = visible
		tick.knob.BackgroundColor3 = c
		tick.knob.BorderColor3 = selected and color("FontColor") or Color3.new(0, 0, 0)
		tick.knob.Position = UDim2.new(x, 0, 0, 1)
		tick.knob.Size = UDim2.fromOffset(7, 9)
	end
	for i = #markers + 1, #ui.ticks do
		ui.ticks[i].line.Visible = false
		ui.ticks[i].knob.Visible = false
	end

	local r = state.entry and Reactions.get(state.entry.id)
	local swing = length > 0 and r and r.swing or nil
	ui.swingBand.Visible = swing ~= nil
	if swing then
		local from = math.clamp(swing[1] / length, 0, 1)
		local to = math.clamp(swing[3] / length, from, 1)
		ui.swingBand.Position = UDim2.fromScale(from, 1)
		ui.swingBand.Size = UDim2.new(to - from, 2, 1, 0)
	end

	local samples = r and r.samples or {}
	for i, t in ipairs(samples) do
		local tick = ui.sampleTicks[i]
		if not tick then
			tick = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Size = UDim2.new(0, 2, 0.35, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = ui.timelineInner,
			})
			ui.sampleTicks[i] = tick
		end
		tick.Visible = length > 0
		tick.Position = UDim2.fromScale(length > 0 and math.clamp(t / length, 0, 1) or 0, 0)
	end
	for i = #samples + 1, #ui.sampleTicks do
		ui.sampleTicks[i].Visible = false
	end
end

local function lateBy(markers, landed)
	local worst = 0
	for _, m in ipairs(markers) do
		if m.action == "Parry" then
			worst = math.max(worst, m.t - landed)
		end
	end

	return worst > 0.03 and worst or nil
end

local function refreshMarkers()
	state.markersDirty = false
	local markers = currentMarkers()
	if state.markerIndex and not markers[state.markerIndex] then
		state.markerIndex = nil
	end

	for i, m in ipairs(markers) do
		local r = listRow(ui.markerList, ui.markerRows, i, 20, function(r)
			PreviewWindow.selectMarker(r.index)
		end)
		r.index = i
		r.button.LayoutOrder = i
		r.button.Visible = true
		r.text.Text = string.format(
			'%d. <font color="#%s">%s</font> %.2fs',
			i,
			markerColor(m.action):ToHex(),
			m.action,
			tickTime("marker", i, m.t)
		)
		setRowSelected(r, i == state.markerIndex)
	end
	for i = #markers + 1, #ui.markerRows do
		ui.markerRows[i].button.Visible = false
	end

	local r = state.entry and Reactions.get(state.entry.id)
	local ignored = r ~= nil and r.ignored == true
	ui.ignoreLabel.Text = ignored and "Ignore: on" or "Ignore: off"
	themed[ui.ignoreLabel] = { TextColor3 = ignored and "RiskColor" or "FontColor" }
	ui.ignoreLabel.TextColor3 = color(ignored and "RiskColor" or "FontColor")
	if not state.entry then
		ui.markerInfo.Text = "Pick an animation first."
	elseif ignored then
		ui.markerInfo.Text = "Ignored: never reacted to."
	elseif #markers == 0 then
		ui.markerInfo.Text = "Press + Parry, or double-click the timeline."
	elseif r and r.suggested then
		local landed = Reactions.hitTime(r)
		if landed then
			ui.markerInfo.Text = string.format("Motion guess. %d hit(s) so far, at %.2fs.", #r.samples, landed)
		else
			ui.markerInfo.Text = string.format("Motion guess. %d matching hits replace it.", Reactions.hitsNeeded)
		end
	elseif r and r.learned and Reactions.confirmed(r) then
		ui.markerInfo.Text = string.format("Learned: %d of %d hits landed at %.2fs.", r.agree or 0, #r.samples, markers[1].t)
	elseif r and r.learned then
		ui.markerInfo.Text = string.format("Learned from %d hit(s). Reacts once %d hits match.", #r.samples, Reactions.hitsNeeded)
	else
		local landed = Reactions.hitTime(r)
		local late = landed and lateBy(markers, landed)
		if late then
			ui.markerInfo.Text = string.format("Hits land at %.2fs, this parry is %d ms later, so it will be late.", landed, math.floor(late * 1000 + 0.5))
		else
			ui.markerInfo.Text = string.format("%d marker(s).", #markers)
		end
	end

	refreshTicks(markers)
end

local function currentHits()
	return state.entry and Reactions.hits(state.entry.id) or {}
end

local function gameHits()
	if not state.entry or #currentHits() > 0 then
		return nil
	end
	local r = GameMoves.reaction(state.entry.id)

	return r and r.hits
end

local function shownHits()
	return gameHits() or currentHits()
end

local function adoptGameHits()
	local hits = gameHits()
	if not hits then
		return false
	end
	for _, h in ipairs(hits) do
		Reactions.addManualHit(state.entry.id, h.t, h.size, h.offset, h.shape)
	end
	setStatus("Copied the game hitbox, it's yours to edit now.")

	return true
end

local function hitSize(h)
	if h.shape == "Ball" then
		return string.format("ball %g", h.size[1])
	end

	return string.format("%gx%gx%g", h.size[1], h.size[2], h.size[3])
end

local function refreshHitTicks(hits, game)
	local track = state.track
	local length = track and track.Length or 0
	for i, h in ipairs(hits) do
		local tick = ui.hitTicks[i]
		if not tick then
			tick = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				BorderColor3 = Color3.new(0, 0, 0),
				BorderSizePixel = 1,
				ZIndex = 5,
				Parent = ui.timelineInner,
			})
			ui.hitTicks[i] = tick
		end
		local selected = state.page == "Hitboxes" and i == state.hitIndex
		local x = length > 0 and math.clamp(tickTime("hit", i, h.t) / length, 0, 1) or 0
		tick.Visible = length > 0
		tick.BackgroundColor3 = game and GAME_HIT_COLOR or HIT_COLOR
		tick.BorderColor3 = selected and color("FontColor") or Color3.new(0, 0, 0)
		tick.Position = UDim2.new(x, 0, 1, -1)
		tick.Size = UDim2.fromOffset(9, 7)
	end
	for i = #hits + 1, #ui.hitTicks do
		ui.hitTicks[i].Visible = false
	end
end

local function hitStep()
	return HIT_STEPS[state.hitStepIndex]
end

local function drawn(i, h)
	local draft = state.draft
	if draft and draft.index == i then
		return { t = h.t, shape = h.shape, size = draft.size, offset = draft.offset }
	end

	return h
end

local function refreshHits()
	state.hitsDirty = false
	local game = gameHits()
	local hits = game or currentHits()
	if state.hitIndex and not hits[state.hitIndex] then
		state.hitIndex = nil
	end

	for i, h in ipairs(hits) do
		local r = listRow(ui.hitList, ui.hitRows, i, 20, function(r)
			PreviewWindow.selectHit(r.index)
		end)
		r.index = i
		r.button.LayoutOrder = i
		r.button.Visible = true
		r.text.Text = string.format(
			'%d. <font color="#%s">%.2fs</font> %s%s',
			i,
			(game and GAME_HIT_COLOR or HIT_COLOR):ToHex(),
			tickTime("hit", i, h.t),
			hitSize(drawn(i, h)),
			game and " game" or (h.manual and "" or " rec")
		)
		setRowSelected(r, i == state.hitIndex)
	end
	for i = #hits + 1, #ui.hitRows do
		ui.hitRows[i].button.Visible = false
	end

	local h = state.hitIndex and hits[state.hitIndex]
	local source = h and drawn(state.hitIndex, h) or DEFAULT_HIT
	local textKey = h and "FontColor" or "DisabledTextColor"
	for _, f in ipairs(ui.hitFields) do
		if not f.value:IsFocused() then
			f.value.Text = string.format("%.2f", source[f.key][f.axis])
		end
		themed[f.value] = { TextColor3 = textKey }
		f.value.TextColor3 = color(textKey)
	end
	ui.hitStepLabel.Text = string.format("Snap: %g", hitStep())
	ui.hitModeLabel.Text = state.hitMode == "Move" and "Handles: move" or "Handles: resize"
	ui.shapeLabel.Text = source.shape == "Ball" and "Shape: ball" or "Shape: box"
	ui.showAllLabel.Text = state.showAllHits and "Show all: on" or "Show all: off"

	if not state.entry then
		ui.hitInfo.Text = "Pick an animation first."
	elseif game then
		ui.hitInfo.Text = h and "Game hitbox, editing copies it." or "Game hitbox. Select it to edit."
	elseif not h then
		ui.hitInfo.Text = #hits == 0 and "Press + Hitbox to add one." or "Click a hitbox to edit it."
	else
		ui.hitInfo.Text = string.format("Hitbox %d at %.2fs.", state.hitIndex, tickTime("hit", state.hitIndex, h.t))
	end

	refreshHitTicks(hits, game ~= nil)
end

local function pauseAt(t)
	local track = state.track
	if not track or track.Length <= 0 then
		return
	end
	if not track.IsPlaying then
		track:Play(0)
		state.finished = false
	end
	track.TimePosition = math.clamp(t, 0, track.Length)
	state.playing = false
	applySpeed()
end

local function refreshResults()
	local r = state.entry and Reactions.get(state.entry.id)
	local history = r and r.history or {}
	local shown = state.result and table.find(history, state.result) and state.result

	for i = 1, #history do
		local index = #history - i + 1
		local e = history[index]
		local row = listRow(ui.resultList, ui.resultRows, i, 20, function(row)
			PreviewWindow.selectResult(row.index)
		end)
		row.index = index
		row.button.LayoutOrder = i
		row.button.Visible = true
		local text = Reactions.resultText(e)
		if e.kind == "hit" then
			text = string.format('<font color="#%s">%s</font>', color("RiskColor"):ToHex(), text)
		end
		row.text.Text = text
		setRowSelected(row, e == shown)
	end
	for i = #history + 1, #ui.resultRows do
		ui.resultRows[i].button.Visible = false
	end

	if shown then
		ui.resultInfo.Text = Reactions.resultDetail(shown, r)
	elseif #history > 0 then
		ui.resultInfo.Text = "Click one to see that moment."
	elseif state.entry then
		ui.resultInfo.Text = "Nothing yet. Parries, blocks and hits show up here."
	else
		ui.resultInfo.Text = "Pick an animation first."
	end
end

function PreviewWindow.selectResult(index)
	local r = state.entry and Reactions.get(state.entry.id)
	local e = r and r.history and r.history[index]
	if not e then
		return
	end
	state.result = e
	state.markersDirty = true
	if e.t then
		pauseAt(e.t)
	end
end

function PreviewWindow.selectMarker(index)
	local m = currentMarkers()[index]
	if not m then
		return
	end
	state.markerIndex = index
	state.action = m.action
	updateMarkerControls()
	pauseAt(m.t)
	state.markersDirty = true
end

local function fitHit(h)
	local needed = HitEditor.fitZoom(h, FOV, ui.viewport.AbsoluteSize)
	state.zoom = math.clamp(math.max(state.zoom, needed), 2, MAX_ZOOM)
end

function PreviewWindow.selectHit(index)
	local h = shownHits()[index]
	if not h then
		return
	end
	state.hitIndex = index
	pauseAt(h.t)
	fitHit(h)
	state.hitsDirty = true
end

local function editHit(fields)
	if state.entry and state.hitIndex then
		adoptGameHits()
		state.hitIndex = Reactions.updateHit(state.entry.id, state.hitIndex, fields)
	end
end

local function deleteHit()
	if not state.entry or not state.hitIndex then
		return
	end
	if gameHits() then
		setStatus("Game hitboxes come from the move data, copy one to change it.", true)
		return
	end
	Reactions.removeHit(state.entry.id, state.hitIndex)
	state.hitIndex = nil
end

local function addHit(t, preset)
	local from = preset or shownHits()[state.hitIndex or 0] or DEFAULT_HIT
	adoptGameHits()
	state.hitIndex = Reactions.addManualHit(state.entry.id, t, from.size, from.offset, from.shape)
	fitHit(from)
end

local function editSelected(fields)
	if state.entry and state.markerIndex then
		state.markerIndex = Reactions.updateMarker(state.entry.id, state.markerIndex, fields)
	end
end

local function deleteMarker()
	if state.entry and state.markerIndex then
		Reactions.removeMarker(state.entry.id, state.markerIndex)
		state.markerIndex = nil
	end
end

local function selectedItem()
	if state.page == "Results" then
		return nil
	end
	if state.page == "Hitboxes" then
		return state.hitIndex and shownHits()[state.hitIndex]
	end

	return state.markerIndex and currentMarkers()[state.markerIndex]
end

local function moveSelected(t)
	t = math.max(0, math.floor(t * 100 + 0.5) / 100)
	if state.page == "Hitboxes" then
		editHit({ t = t })
	else
		editSelected({ t = t })
	end
	pauseAt(t)
end

local function nudgeSelected(amount)
	local item = selectedItem()
	if item then
		moveSelected(item.t + amount)
	end
end

local function deleteSelected()
	if state.page == "Hitboxes" then
		deleteHit()
	else
		deleteMarker()
	end
end

local function sink()
	return Enum.ContextActionResult.Sink
end

local function pressed(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function mouse()
	return UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
end

local function follow(step, finish, button)
	local last = mouse()
	step(last)

	local drag = Trove.new()
	drag:Connect(RunService.RenderStepped, function()
		local at = mouse()
		if at ~= last then
			last = at
			step(at)
		end
	end)
	drag:Connect(UserInputService.InputEnded, function(input)
		local kind = input.UserInputType
		if kind == (button or Enum.UserInputType.MouseButton1) or kind == Enum.UserInputType.Touch then
			uiTrove:Set("pointer", nil)
			if finish then
				finish(last)
			end
		end
	end)
	uiTrove:Set("pointer", drag)
end

local function inside(object, point)
	local pos, size = object.AbsolutePosition, object.AbsoluteSize
	return point.X >= pos.X and point.X <= pos.X + size.X and point.Y >= pos.Y and point.Y <= pos.Y + size.Y
end

local function timelineTime(x)
	local track = state.track
	if not track or track.Length <= 0 then
		return nil
	end
	local frac = math.clamp((x - ui.timeline.AbsolutePosition.X) / ui.timeline.AbsoluteSize.X, 0, 1)
	return frac * track.Length
end

local function nearestTick(list, x)
	local length = state.track.Length
	local left, width = ui.timeline.AbsolutePosition.X, ui.timeline.AbsoluteSize.X
	local best, bestGap = nil, TICK_REACH
	for i, item in ipairs(list) do
		local gap = math.abs(left + math.clamp(item.t / length, 0, 1) * width - x)
		if gap <= bestGap then
			best, bestGap = i, gap
		end
	end
	return best
end

local function closeMenu()
	uiTrove:Set("menu", nil)
end

local function menuText(parent, item)
	local dot = item.dot and string.format('<font color="#%s">●</font>', item.dot:ToHex()) or '<font transparency="1">●</font>'
	return new("TextLabel", {
		Size = UDim2.new(1, -12, 1, 0),
		Position = UDim2.fromOffset(6, 0),
		BackgroundTransparency = 1,
		FontFace = font(item.header ~= nil),
		TextSize = 12,
		TextColor3 = item.color or color(item.header and "DisabledTextColor" or "FontColor"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		RichText = true,
		Text = dot .. "  " .. (item.text or item.header),
		Parent = parent,
	})
end

local function menuButton(menu, parent, props, item, run)
	local b = new("TextButton", {
		BackgroundColor3 = color("OutlineColor"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = parent,
	})
	for k, v in pairs(props) do
		b[k] = v
	end
	menuText(b, item)
	menu:Connect(b.MouseEnter, function()
		b.BackgroundTransparency = 0
	end)
	menu:Connect(b.MouseLeave, function()
		b.BackgroundTransparency = 1
	end)
	menu:Connect(b.MouseButton1Click, run)
	return b
end

local function openMenu(point, items)
	local menu = Trove.new()
	local height = 8
	for _, item in ipairs(items) do
		height += item.separator and 7 or MENU_ROW
	end
	local area = gui.AbsoluteSize
	local spot = point - gui.AbsolutePosition
	local outer = menu:Add(new("Frame", {
		Position = UDim2.fromOffset(
			math.round(math.clamp(spot.X, 0, math.max(0, area.X - MENU_WIDTH))),
			math.round(math.clamp(spot.Y, 0, math.max(0, area.Y - height)))
		),
		Size = UDim2.fromOffset(MENU_WIDTH, height),
		BackgroundColor3 = color("Black"),
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 50,
	}))
	local inner = new("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundColor3 = color("WindowColor"),
		BorderColor3 = color("WindowBorder"),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Active = true,
		Parent = outer,
	}, {
		new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIPadding", {
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2),
		}),
	})

	for i, item in ipairs(items) do
		if item.separator then
			new("Frame", {
				Size = UDim2.new(1, 0, 0, 7),
				BackgroundTransparency = 1,
				LayoutOrder = i,
				Parent = inner,
			}, {
				new("Frame", {
					Position = UDim2.fromOffset(4, 3),
					Size = UDim2.new(1, -8, 0, 1),
					BackgroundColor3 = color("OutlineColor"),
					BorderSizePixel = 0,
				}),
			})
		elseif item.header then
			menuText(new("Frame", {
				Size = UDim2.new(1, 0, 0, MENU_ROW),
				BackgroundTransparency = 1,
				LayoutOrder = i,
				Parent = inner,
			}), item)
		else
			menuButton(menu, inner, { Size = UDim2.new(1, 0, 0, MENU_ROW), LayoutOrder = i }, item, function()
				item.run()
				closeMenu()
			end)
		end
	end

	menu:Connect(UserInputService.InputBegan, function(input)
		if input.KeyCode == Enum.KeyCode.Escape then
			closeMenu()
			return
		end
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.MouseButton2 and kind ~= Enum.UserInputType.Touch then
			return
		end
		local at = Vector2.new(input.Position.X, input.Position.Y)
		if inside(outer, at) or (kind == Enum.UserInputType.MouseButton2 and inside(ui.timeline, at)) then
			return
		end
		closeMenu()
	end)
	menu:Add(function()
		ui.menu = nil
	end)

	outer.Parent = gui
	ui.menu = outer
	uiTrove:Set("menu", menu)
end

local function noAnimation()
	if state.entry and state.track then
		return false
	end
	setStatus("Pick an animation first.", true)

	return true
end

local function addHitAt(t, preset)
	if noAnimation() then
		return
	end

	pauseAt(t)
	addHit(t, preset)
	ui.setPage("Hitboxes")
	setStatus(string.format("Added a hitbox at %.2fs. Drag it to move it.", t))
end

local function addMarkerAt(t, action)
	if noAnimation() then
		return
	end

	pauseAt(t)
	state.action = action
	updateMarkerControls()
	state.markerIndex = Reactions.addMarker(state.entry.id, t, action)
	ui.setPage("Markers")
	setStatus(string.format("Added %s at %.2fs. Drag it on the timeline to move it.", action, t))
end

local function playhead()
	local track = state.track
	if not track then
		return 0
	end

	return state.finished and track.Length or math.clamp(track.TimePosition, 0, math.max(track.Length, 0))
end

local function spotMenu(point, t)
	pauseAt(t)
	local items = { { header = string.format("At %.2fs", t) } }
	for _, action in ipairs(Reactions.ACTIONS) do
		table.insert(items, {
			text = "Add " .. action,
			dot = markerColor(action),
			run = function()
				addMarkerAt(t, action)
			end,
		})
	end
	if #currentMarkers() == 0 then
		table.insert(items, {
			text = "Guess from motion",
			run = function()
				local entry = state.entry
				setStatus("Reading the motion...")
				task.spawn(function()
					local guess, reason = Motion.guessOne(entry.id, entry.name)
					if state.entry ~= entry then
						return
					end
					if guess then
						state.markerIndex = 1
						ui.setPage("Markers")
						setStatus(string.format("Guessed %s at %.2fs from the swing.", guess.action, guess.t))
					else
						setStatus("No guess: " .. tostring(reason), true)
					end
				end)
			end,
		})
	end
	table.insert(items, { separator = true })
	table.insert(items, {
		text = "Add hitbox",
		dot = HIT_COLOR,
		run = function()
			addHitAt(t)
		end,
	})
	table.insert(items, { separator = true })
	table.insert(items, {
		text = "Play from here",
		run = function()
			pauseAt(t)
			state.playing = true
			applySpeed()
		end,
	})
	openMenu(point, items)
end

local function markerMenu(point, index)
	PreviewWindow.selectMarker(index)
	ui.setPage("Markers")
	local m = currentMarkers()[index]
	local items = { { header = string.format("Marker %d: %s at %.2fs", index, m.action, m.t), dot = markerColor(m.action) } }
	for _, action in ipairs(Reactions.ACTIONS) do
		if action ~= m.action then
			table.insert(items, {
				text = "Change to " .. action,
				dot = markerColor(action),
				run = function()
					state.action = action
					updateMarkerControls()
					editSelected({ action = action })
				end,
			})
		end
	end
	local landed = Reactions.hitTime(state.entry and Reactions.get(state.entry.id))
	if landed and math.abs(landed - m.t) > 0.005 then
		table.insert(items, {
			text = string.format("Move to where hits land (%.2fs)", landed),
			run = function()
				editSelected({ t = landed })
			end,
		})
	end
	table.insert(items, { separator = true })
	table.insert(items, {
		text = "Add hitbox here",
		dot = HIT_COLOR,
		run = function()
			addHitAt(m.t)
		end,
	})
	table.insert(items, {
		text = "Delete marker",
		color = color("RiskColor"),
		run = deleteMarker,
	})
	openMenu(point, items)
end

local function toggleShape()
	local h = state.hitIndex and shownHits()[state.hitIndex]
	if not h then
		setStatus("Select or add a hitbox first.", true)
		return
	end
	if h.shape == "Ball" then
		editHit({ shape = "Block" })
	else
		local d = math.max(h.size[1], h.size[2], h.size[3])
		editHit({ shape = "Ball", size = { d, d, d } })
	end
end

local function presetMenu(point)
	if noAnimation() then
		return
	end

	local t = playhead()
	local items = { { header = string.format("New hitbox at %.2fs", t) } }
	for _, preset in PRESETS do
		table.insert(items, {
			text = preset.name,
			dot = HIT_COLOR,
			run = function()
				addHitAt(t, preset.hit)
			end,
		})
	end
	openMenu(point, items)
end

local function hitMenu(point, index)
	PreviewWindow.selectHit(index)
	ui.setPage("Hitboxes")
	local game = gameHits() ~= nil
	local h = shownHits()[index]
	local items = {
		{
			header = string.format("%s %d at %.2fs  %s", game and "Game hitbox" or "Hitbox", index, h.t, hitSize(h)),
			dot = game and GAME_HIT_COLOR or HIT_COLOR,
		},
	}
	if game then
		table.insert(items, {
			text = "Copy to my hitboxes",
			dot = HIT_COLOR,
			run = function()
				adoptGameHits()
			end,
		})
	end
	local markers = currentMarkers()
	if #markers > 0 then
		table.insert(items, {
			text = "Snap to nearest marker",
			run = function()
				local best
				for _, m in ipairs(markers) do
					if not best or math.abs(m.t - h.t) < math.abs(best.t - h.t) then
						best = m
					end
				end
				editHit({ t = best.t })
			end,
		})
	end
	table.insert(items, {
		text = h.shape == "Ball" and "Change to box" or "Change to ball",
		run = toggleShape,
	})
	if not game then
		table.insert(items, {
			text = "Reset size and offset",
			run = function()
				editHit({ shape = "Block", size = table.clone(DEFAULT_HIT.size), offset = table.clone(DEFAULT_HIT.offset) })
			end,
		})
		table.insert(items, { separator = true })
		table.insert(items, {
			text = "Delete hitbox",
			color = color("RiskColor"),
			run = deleteHit,
		})
	end
	openMenu(point, items)
end

local function tickUnder(point)
	local markerAt = nearestTick(currentMarkers(), point.X)
	local hitAt = nearestTick(shownHits(), point.X)
	local lowerHalf = point.Y > ui.timeline.AbsolutePosition.Y + ui.timeline.AbsoluteSize.Y / 2
	if hitAt and (lowerHalf or not markerAt) then
		return "hit", hitAt
	elseif markerAt then
		return "marker", markerAt
	end

	return nil
end

local function timelineMenu(point)
	local t = timelineTime(point.X)
	if not state.entry or not t then
		setStatus("Pick an animation first.", true)
		return
	end

	local kind, index = tickUnder(point)
	if kind == "hit" then
		hitMenu(point, index)
	elseif kind == "marker" then
		markerMenu(point, index)
	else
		spotMenu(point, t)
	end
end

local function snapTime(t, kind)
	local reach = SNAP_REACH / ui.timeline.AbsoluteSize.X * state.track.Length
	local best, bestGap = math.floor(t * 100 + 0.5) / 100, reach
	local function try(other)
		if other and math.abs(other - t) < bestGap then
			best, bestGap = other, math.abs(other - t)
		end
	end

	try(Reactions.hitTime(Reactions.get(state.entry.id)))
	for _, item in ipairs(kind == "marker" and shownHits() or currentMarkers()) do
		try(item.t)
	end

	return best
end

local function dragTick(kind, index)
	if kind == "hit" then
		PreviewWindow.selectHit(index)
		ui.setPage("Hitboxes")
	else
		PreviewWindow.selectMarker(index)
		ui.setPage("Markers")
	end

	local item = selectedItem()
	local startX = mouse().X
	local moving = false
	follow(function(at)
		moving = moving or math.abs(at.X - startX) >= CLICK_REACH
		if not moving or not state.track then
			return
		end

		local t = snapTime(timelineTime(at.X), kind)
		state.tickDrag = { kind = kind, index = index, t = t }
		state.track.TimePosition = math.clamp(t, 0, state.track.Length)
		state.markersDirty = true
		state.hitsDirty = true
	end, function()
		local drag = state.tickDrag
		state.tickDrag = nil
		state.markersDirty = true
		state.hitsDirty = true
		if drag and item and drag.t ~= item.t then
			moveSelected(drag.t)
		end
	end)
end

local function seek(x)
	local track = state.track
	local t = timelineTime(x)
	if not t then
		return
	end
	if not track.IsPlaying then
		track:Play(0)
		state.finished = false
	end
	track.TimePosition = t
	track:AdjustSpeed(0)
end

local function pressTimeline(point)
	if not state.track or state.track.Length <= 0 then
		return
	end

	local kind, index = tickUnder(point)
	if kind then
		dragTick(kind, index)
		return
	end

	local now = os.clock()
	local double = now - state.lastClick < DOUBLE_CLICK and math.abs(point.X - state.lastClickX) < CLICK_REACH
	state.lastClick, state.lastClickX = double and 0 or now, point.X
	if double then
		local t = timelineTime(point.X)
		if state.page == "Hitboxes" then
			addHitAt(t)
		else
			ui.setPage("Markers")
			addMarkerAt(t, state.action)
		end
		return
	end

	follow(function(at)
		seek(at.X)
	end, applySpeed)
end

local function view()
	return {
		camera = ui.camera.CFrame,
		fov = FOV,
		size = ui.viewport.AbsoluteSize
	}
end

local function rigRoot()
	local part = state.rig and state.rig.PrimaryPart

	return part and part.CFrame
end

local function isHitShown(i, h)
	local editing = state.page == "Hitboxes"

	return (editing and (i == state.hitIndex or state.showAllHits)) or math.abs(playhead() - h.t) < 0.12
end

local function orbit(button, onClick)
	local start = mouse()
	local last = start
	local moving = false
	follow(function(at)
		moving = moving or (at - start).Magnitude >= CLICK_REACH
		if moving then
			local delta = at - last
			state.yaw -= delta.X * 0.01
			state.pitch = math.clamp(state.pitch + delta.Y * 0.01, -1.5, 1.5)
		end
		last = at
	end, function()
		if not moving and onClick then
			onClick()
		end
	end, button)
end

local function dragHit(index, dragged)
	local corner = ui.viewport.AbsolutePosition
	follow(function(at)
		local size, offset = dragged(at - corner)
		if size then
			state.draft = { index = index, size = size, offset = offset }
			state.hitsDirty = true
		end
	end, function()
		local draft = state.draft
		local h = shownHits()[index]
		state.draft = nil
		state.hitsDirty = true
		if not draft or not h then
			return
		end

		for i = 1, 3 do
			if draft.size[i] ~= h.size[i] or draft.offset[i] ~= h.offset[i] then
				editHit({ size = draft.size, offset = draft.offset })
				return
			end
		end
	end)
end

local function pressViewport(point)
	local root = rigRoot()
	if not root then
		return
	end

	local at = point - ui.viewport.AbsolutePosition
	local now = view()
	local hits = shownHits()
	local selected = state.page == "Hitboxes" and state.hitIndex and hits[state.hitIndex]
	if selected then
		local knob = HitEditor.knobUnder(now, at, root, selected, state.hitMode)
		if knob then
			dragHit(state.hitIndex, HitEditor.dragKnob(now, at, root, selected, knob, state.hitMode, hitStep()))
			return
		end
		if HitEditor.hitUnder(now, at, root, { selected }, function() return true end) then
			dragHit(state.hitIndex, HitEditor.dragBody(now, at, root, selected, hitStep()))
			return
		end
	end

	local under = HitEditor.hitUnder(now, at, root, hits, isHitShown)
	orbit(Enum.UserInputType.MouseButton1, function()
		if under then
			PreviewWindow.selectHit(under)
			ui.setPage("Hitboxes")
		elseif state.hitIndex then
			state.hitIndex = nil
			state.hitsDirty = true
		end
	end)
end

local function rightPressViewport(point)
	local root = rigRoot()
	local under = root and HitEditor.hitUnder(view(), point - ui.viewport.AbsolutePosition, root, shownHits(), isHitShown)
	orbit(Enum.UserInputType.MouseButton2, function()
		if under then
			hitMenu(point, under)
		end
	end)
end

local function build()
	gui = new("ScreenGui", {
		Name = "w_wPreview",
		ResetOnSpawn = false,
		DisplayOrder = 1000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		Enabled = false,
	})

	local outer = new("Frame", {
		Size = UDim2.fromOffset(START_SIZE.X, START_SIZE.Y),
		Position = UDim2.new(0.5, -START_SIZE.X / 2, 0.5, -START_SIZE.Y / 2),
		BorderSizePixel = 0,
		Parent = gui,
	})
	theme(outer, { BackgroundColor3 = "Black" })
	ui.main = outer

	local inner = new("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = outer,
	})
	theme(inner, { BackgroundColor3 = "WindowColor", BorderColor3 = "WindowBorder" })

	local strip = new("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 5,
		Parent = inner,
	}, {
		new("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(55, 177, 218)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(204, 70, 205)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(204, 227, 53)),
			}),
		}),
	})
	new("Frame", {
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.5,
		Parent = strip,
	})

	ui.title = label({
		Position = UDim2.fromOffset(8, 2),
		Size = UDim2.new(1, -40, 0, 23),
		Text = "Preview",
		FontFace = font(true),
		Parent = inner,
	})

	local close = new("TextButton", {
		Size = UDim2.fromOffset(25, 25),
		Position = UDim2.new(1, -27, 0, 0),
		BackgroundTransparency = 1,
		Text = "X",
		FontFace = font(),
		TextSize = 12,
				Parent = inner,
	})
	theme(close, { TextColor3 = "FontColor" })
	uiTrove:Connect(close.MouseEnter, function()
		close.TextColor3 = color("RiskColor")
	end)
	uiTrove:Connect(close.MouseLeave, function()
		close.TextColor3 = color("FontColor")
	end)
	uiTrove:Connect(close.MouseButton1Click, PreviewWindow.close)

	uiTrove:Connect(inner.InputBegan, function(input)
		if not pressed(input) or input.Position.Y - outer.AbsolutePosition.Y > 25 then
			return
		end
		local start = mouse()
		local startPos = outer.AbsolutePosition - gui.AbsolutePosition
		follow(function(at)
			local d = at - start
			outer.Position = UDim2.fromOffset(math.round(startPos.X + d.X), math.round(startPos.Y + d.Y))
		end)
	end)

	local section = new("Frame", {
		Position = UDim2.fromOffset(8, 25),
		Size = UDim2.new(1, -16, 1, -33),
		BorderSizePixel = 1,
		Parent = inner,
	})
	theme(section, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "OutlineColor" })
	local sectionInner = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = section,
	})
	theme(sectionInner, { BackgroundColor3 = "BackgroundColor", BorderColor3 = "Black" })

	local side = groupbox(sectionInner, "Animations", UDim2.fromOffset(6, 6), UDim2.new(0, LIST_WIDTH - 8, 1, -12))

	local searchOuter = new("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		BorderSizePixel = 1,
		Parent = side,
	})
	theme(searchOuter, { BackgroundColor3 = "Black", BorderColor3 = "Black" })
	local searchInner = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = searchOuter,
	})
	theme(searchInner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
	ui.search = new("TextBox", {
		Size = UDim2.new(1, -10, 1, 0),
		Position = UDim2.fromOffset(5, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Search...",
		FontFace = font(),
		TextSize = 12,
				ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = searchInner,
	})
	theme(ui.search, { TextColor3 = "FontColor", PlaceholderColor3 = "DisabledTextColor" })
	highlight(searchOuter)
	uiTrove:Connect(ui.search:GetPropertyChangedSignal("Text"), function()
		state.search = ui.search.Text:lower()
		state.listDirty = true
	end)

	ui.filterLabels = {}
	local function setFilter(name)
		state.listFilter = name
		for key, filterLabel in pairs(ui.filterLabels) do
			local colorKey = key == name and "AccentColor" or "FontColor"
			themed[filterLabel] = { TextColor3 = colorKey }
			filterLabel.TextColor3 = color(colorKey)
		end
		state.listDirty = true
	end

	for i, names in ipairs(FILTERS) do
		local filterRow = row(side, UDim2.fromOffset(0, 25 + (i - 1) * 22))
		for _, name in ipairs(names) do
			local width = UDim2.new(1 / #names, -4 * (#names - 1) / #names, 0, 20)
			local filterButton
			filterButton, ui.filterLabels[name] = button(filterRow, name, width)
			uiTrove:Connect(filterButton.MouseButton1Click, function()
				setFilter(name)
			end)
		end
	end
	setFilter(state.listFilter)

	local listTop = 25 + #FILTERS * 22 + 3
	ui.list = scrollList(side, UDim2.fromOffset(0, listTop), UDim2.new(1, 0, 1, -listTop))
	ui.empty = label({
		Size = UDim2.new(1, 0, 0, 36),
		Text = "No animations logged yet.",
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		ColorKey = "DisabledTextColor",
		Parent = ui.list,
	})
	ui.rows = {}

	for _, signal in ipairs({ Logger.Added, Logger.Cleared, Logger.Loaded }) do
		uiTrove:Connect(signal, function()
			state.listDirty = true
		end)
	end
	uiTrove:Connect(Logger.Updated, function(_, changed)
		if changed then
			state.listDirty = true
		end
	end)

	local content = groupbox(
		sectionInner,
		"Preview",
		UDim2.fromOffset(LIST_WIDTH + 4, 6),
		UDim2.new(1, -(LIST_WIDTH + MARKER_WIDTH + 8), 1, -12)
	)

	ui.viewport = new("ViewportFrame", {
		Size = UDim2.new(1, 0, 1, -135),
		BorderSizePixel = 1,
		Ambient = Color3.fromRGB(170, 170, 180),
		LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-1, -1, -1),
		Parent = content,
	})
	theme(ui.viewport, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
	ui.world = new("WorldModel", { Parent = ui.viewport })
	ui.camera = new("Camera", { FieldOfView = FOV, Parent = ui.viewport })
	ui.viewport.CurrentCamera = ui.camera
	ui.drawHit = HitEditor.overlay(ui.viewport)
	ui.hint = label({
		Size = UDim2.new(1, -8, 0, 14),
		Position = UDim2.new(0, 4, 1, -16),
		Text = "",
		TextSize = 12,
		TextTransparency = 0.3,
		TextXAlignment = Enum.TextXAlignment.Right,
		ColorKey = "DisabledTextColor",
		ZIndex = 4,
		Parent = ui.viewport,
	})
	ui.time = label({
		Size = UDim2.new(1, -8, 0, 14),
		Position = UDim2.fromOffset(4, 3),
		Text = "0.00s / 0.00s",
		TextSize = 12,
		ZIndex = 4,
		Parent = ui.viewport,
	})

	uiTrove:Connect(ui.viewport.InputBegan, function(input)
		local point = Vector2.new(input.Position.X, input.Position.Y)
		if pressed(input) then
			pressViewport(point)
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			rightPressViewport(point)
		end
	end)
	uiTrove:Connect(ui.viewport.InputChanged, function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			state.zoom = math.clamp(state.zoom - input.Position.Z * math.max(0.8, state.zoom * 0.08), 2, MAX_ZOOM)
		end
	end)

	ui.timeline = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 28),
		Position = UDim2.new(0, 0, 1, -126),
		BorderSizePixel = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = content,
	})
	theme(ui.timeline, { BackgroundColor3 = "Black", BorderColor3 = "Black" })
	highlight(ui.timeline)
	ui.timelineInner = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderMode = Enum.BorderMode.Inset,
		BorderSizePixel = 1,
		Parent = ui.timeline,
	})
	theme(ui.timelineInner, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor" })
	ui.progress = new("Frame", {
		Size = UDim2.fromScale(0, 1),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = ui.timelineInner,
	})
	theme(ui.progress, { BackgroundColor3 = "OutlineColor" })
	ui.head = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = ui.timelineInner,
	})
	theme(ui.head, { BackgroundColor3 = "FontColor" })
	ui.ticks = {}
	ui.addLabels = {}
	ui.sampleTicks = {}
	ui.swingBand = new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
		Parent = ui.timelineInner,
	})
	theme(ui.swingBand, { BackgroundColor3 = "FontColor" })
	ui.hitTicks = {}

	uiTrove:Connect(ui.timeline.InputBegan, function(input)
		local point = Vector2.new(input.Position.X, input.Position.Y)
		if pressed(input) then
			pressTimeline(point)
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			timelineMenu(point)
		end
	end)

	local addRow = row(content, UDim2.new(0, 0, 1, -92))
	local third = UDim2.new(1 / 3, -3, 0, 20)
	for _, action in ipairs(Reactions.ACTIONS) do
		local addButton, addLabel = button(addRow, "+ " .. action, third)
		themed[addLabel] = nil
		addLabel.TextColor3 = markerColor(action)
		ui.addLabels[action] = addLabel
		uiTrove:Connect(addButton.MouseButton1Click, function()
			addMarkerAt(playhead(), action)
		end)
	end
	local addHitButton, addHitLabel = button(addRow, "+ Hitbox", third)
	themed[addHitLabel] = nil
	addHitLabel.TextColor3 = HIT_COLOR
	uiTrove:Connect(addHitButton.MouseButton1Click, function()
		addHitAt(playhead())
	end)

	local row1 = row(content, UDim2.new(0, 0, 1, -68))
	local play
	play, ui.playLabel = button(row1, "Pause", UDim2.fromOffset(56, 20))
	uiTrove:Connect(play.MouseButton1Click, function()
		state.playing = not state.playing
		if state.playing and state.track and not state.track.IsPlaying then
			state.finished = false
			state.track:Play(0)
			state.track.TimePosition = 0
		end
		applySpeed()
	end)

	local restart = button(row1, "Restart", UDim2.fromOffset(62, 20))
	uiTrove:Connect(restart.MouseButton1Click, function()
		if state.track then
			state.playing = true
			state.finished = false
			state.track:Play(0)
			state.track.TimePosition = 0
			applySpeed()
		end
	end)

	local slower = button(row1, "-", UDim2.fromOffset(20, 20))
	ui.speed = label({
		Size = UDim2.fromOffset(38, 20),
		Text = "1x",
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = row1,
	})
	local faster = button(row1, "+", UDim2.fromOffset(20, 20))
	uiTrove:Connect(slower.MouseButton1Click, function()
		state.speedIndex = math.max(1, state.speedIndex - 1)
		applySpeed()
	end)
	uiTrove:Connect(faster.MouseButton1Click, function()
		state.speedIndex = math.min(#SPEEDS, state.speedIndex + 1)
		applySpeed()
	end)

	local loop, loopLabel = button(row1, "Loop: on", UDim2.fromOffset(70, 20))
	uiTrove:Connect(loop.MouseButton1Click, function()
		state.looped = not state.looped
		loopLabel.Text = state.looped and "Loop: on" or "Loop: off"
		if state.track then
			state.track.Looped = state.looped
		end
	end)

	local row2 = row(content, UDim2.new(0, 0, 1, -44))
	local rigButton, rigLabel = button(row2, "Rig: my character", UDim2.fromOffset(150, 20))
	uiTrove:Connect(rigButton.MouseButton1Click, function()
		state.rigKind = state.rigKind == "Me" and "Owner" or "Me"
		rigLabel.Text = state.rigKind == "Me" and "Rig: my character" or "Rig: who played it"
		rebuildRig()
	end)
	local camButton = button(row2, "Reset camera", UDim2.fromOffset(100, 20))
	uiTrove:Connect(camButton.MouseButton1Click, resetCamera)

	ui.status = label({
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.new(0, 0, 1, -20),
		Text = "",
		TextSize = 12,
		ColorKey = "DisabledTextColor",
		Parent = content,
	})

	local editor = groupbox(
		sectionInner,
		"Editor",
		UDim2.new(1, -(MARKER_WIDTH + 2), 0, 6),
		UDim2.new(0, MARKER_WIDTH - 4, 1, -12)
	)

	local function page()
		return new("Frame", {
			Position = UDim2.fromOffset(0, 25),
			Size = UDim2.new(1, 0, 1, -25),
			BackgroundTransparency = 1,
			Parent = editor,
		})
	end
	local markers = page()
	local hitPage = page()
	local results = page()
	ui.pages = { Markers = markers, Hitboxes = hitPage, Results = results }

	local tabRow = row(editor, UDim2.fromOffset(0, 0))
	ui.tabLabels = {}
	local function setPage(name)
		state.page = name
		for key, frame in pairs(ui.pages) do
			frame.Visible = key == name
			local key_ = key == name and "AccentColor" or "FontColor"
			themed[ui.tabLabels[key]] = { TextColor3 = key_ }
			ui.tabLabels[key].TextColor3 = color(key_)
		end
		state.hitsDirty = true
	end
	ui.setPage = setPage
	for _, name in ipairs({ "Markers", "Hitboxes", "Results" }) do
		local tab
		tab, ui.tabLabels[name] = button(tabRow, name, UDim2.new(1 / 3, -3, 0, 20))
		uiTrove:Connect(tab.MouseButton1Click, function()
			setPage(name)
		end)
	end

	ui.actionLabels = {}
	local actionRow = row(markers, UDim2.fromOffset(0, 0))
	for _, action in ipairs(Reactions.ACTIONS) do
		local actionButton
		actionButton, ui.actionLabels[action] = button(actionRow, action, UDim2.new(0.5, -2, 0, 20))
		uiTrove:Connect(actionButton.MouseButton1Click, function()
			state.action = action
			updateMarkerControls()
			editSelected({ action = action })
		end)
	end

	local function editRow(parent, y)
		local nudgeRow = row(parent, UDim2.fromOffset(0, y))
		local earlier = button(nudgeRow, "10 ms earlier", UDim2.new(0.5, -2, 0, 20))
		uiTrove:Connect(earlier.MouseButton1Click, function()
			nudgeSelected(-NUDGE)
		end)
		local later = button(nudgeRow, "10 ms later", UDim2.new(0.5, -2, 0, 20))
		uiTrove:Connect(later.MouseButton1Click, function()
			nudgeSelected(NUDGE)
		end)

		local moveRow = row(parent, UDim2.fromOffset(0, y + 25))
		local move = button(moveRow, "To playhead", UDim2.new(0.5, -2, 0, 20))
		uiTrove:Connect(move.MouseButton1Click, function()
			if selectedItem() then
				moveSelected(playhead())
			end
		end)
		local delete = button(moveRow, "Delete", UDim2.new(0.5, -2, 0, 20))
		uiTrove:Connect(delete.MouseButton1Click, deleteSelected)
	end
	editRow(markers, 25)

	ui.markerList = scrollList(markers, UDim2.fromOffset(0, 77), UDim2.new(1, 0, 1, -159))
	ui.markerRows = {}

	ui.markerInfo = label({
		Size = UDim2.new(1, 0, 0, 30),
		Position = UDim2.new(0, 0, 1, -78),
		Text = "",
		TextSize = 12,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		TextYAlignment = Enum.TextYAlignment.Top,
		ColorKey = "DisabledTextColor",
		Parent = markers,
	})

	local ignore
	ignore, ui.ignoreLabel = button(markers, "Ignore: off", UDim2.new(1, 0, 0, 20))
	ignore.Position = UDim2.new(0, 0, 1, -45)
	uiTrove:Connect(ignore.MouseButton1Click, function()
		if state.entry then
			Reactions.setIgnored(state.entry.id, not Reactions.isIgnored(state.entry.id))
		end
	end)

	local clear, clearLabel = button(markers, "Clear markers", UDim2.new(1, 0, 0, 20))
	clear.Position = UDim2.new(0, 0, 1, -20)
	uiTrove:Connect(clear.MouseButton1Click, function()
		if not state.entry then
			return
		end
		if os.clock() - state.confirmClear < 2 then
			state.confirmClear = 0
			clearLabel.Text = "Clear markers"
			Reactions.clearMarkers(state.entry.id)
			state.markerIndex = nil
		else
			state.confirmClear = os.clock()
			clearLabel.Text = "Click again to clear"
			task.delay(2, function()
				if os.clock() - state.confirmClear >= 2 then
					clearLabel.Text = "Clear markers"
				end
			end)
		end
	end)

	ui.resultList = scrollList(results, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, -100))
	ui.resultRows = {}
	ui.resultInfo = label({
		Size = UDim2.new(1, 0, 0, 94),
		Position = UDim2.new(0, 0, 1, -96),
		Text = "",
		TextSize = 12,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		TextYAlignment = Enum.TextYAlignment.Top,
		ColorKey = "DisabledTextColor",
		Parent = results,
	})

	local preset = button(hitPage, "Add from preset", UDim2.new(1, 0, 0, 20))
	uiTrove:Connect(preset.MouseButton1Click, function()
		presetMenu(preset.AbsolutePosition + Vector2.new(0, preset.AbsoluteSize.Y + 1))
	end)
	editRow(hitPage, 25)

	local modeButton
	modeButton, ui.hitModeLabel = button(hitPage, "Handles: move", UDim2.new(1, 0, 0, 20))
	modeButton.Position = UDim2.fromOffset(0, 75)
	uiTrove:Connect(modeButton.MouseButton1Click, function()
		state.hitMode = state.hitMode == "Move" and "Resize" or "Move"
		state.hitsDirty = true
	end)

	local shapeRow = row(hitPage, UDim2.fromOffset(0, 100))
	local shapeButton
	shapeButton, ui.shapeLabel = button(shapeRow, "Shape: box", UDim2.new(0.5, -2, 0, 20))
	uiTrove:Connect(shapeButton.MouseButton1Click, toggleShape)
	local stepButton
	stepButton, ui.hitStepLabel = button(shapeRow, "Snap: 0.5", UDim2.new(0.5, -2, 0, 20))
	uiTrove:Connect(stepButton.MouseButton1Click, function()
		state.hitStepIndex = state.hitStepIndex % #HIT_STEPS + 1
		state.hitsDirty = true
	end)

	ui.hitFields = {}
	for i, def in ipairs(HIT_FIELDS) do
		local fieldRow = row(hitPage, UDim2.fromOffset(0, 127 + (i - 1) * 22))
		local less = button(fieldRow, "-", UDim2.fromOffset(22, 20))
		label({
			Size = UDim2.new(0.5, -28, 0, 20),
			Text = def[1],
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = fieldRow,
		})
		local box = new("TextBox", {
			LayoutOrder = nextOrder(),
			Size = UDim2.new(0.5, -28, 0, 20),
			BorderSizePixel = 1,
			ClearTextOnFocus = false,
			FontFace = font(),
			Text = "",
			TextSize = 12,
			Parent = fieldRow,
		})
		theme(box, { BackgroundColor3 = "MainColor", BorderColor3 = "OutlineColor", TextColor3 = "FontColor" })
		local more = button(fieldRow, "+", UDim2.fromOffset(22, 20))
		local field = { name = def[1], key = def[2], axis = def[3], value = box }

		local function set(getValue)
			local h = state.hitIndex and shownHits()[state.hitIndex]
			if not h then
				setStatus("Select or add a hitbox first.", true)
				return
			end

			local v = table.clone(h[field.key])
			local n = getValue(v[field.axis])
			if not n or n ~= n then
				state.hitsDirty = true
				return
			end

			n = math.clamp(math.floor(n * 100 + 0.5) / 100, field.key == "size" and 0.5 or -60, 60)
			v[field.axis] = n
			if field.key == "size" and h.shape == "Ball" then
				v = { n, n, n }
			end
			editHit({ [field.key] = v })
		end

		uiTrove:Connect(less.MouseButton1Click, function()
			set(function(n)
				return n - hitStep()
			end)
		end)
		uiTrove:Connect(more.MouseButton1Click, function()
			set(function(n)
				return n + hitStep()
			end)
		end)
		uiTrove:Connect(box.FocusLost, function()
			set(function()
				return tonumber(box.Text)
			end)
		end)
		table.insert(ui.hitFields, field)
	end

	ui.hitList = scrollList(hitPage, UDim2.fromOffset(0, 263), UDim2.new(1, 0, 1, -307))
	ui.hitRows = {}

	ui.hitInfo = label({
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.new(0, 0, 1, -40),
		Text = "",
		TextSize = 12,
		ColorKey = "DisabledTextColor",
		Parent = hitPage,
	})

	local showAll
	showAll, ui.showAllLabel = button(hitPage, "Show all: off", UDim2.new(1, 0, 0, 20))
	showAll.Position = UDim2.new(0, 0, 1, -20)
	uiTrove:Connect(showAll.MouseButton1Click, function()
		state.showAllHits = not state.showAllHits
		state.hitsDirty = true
	end)

	setPage("Markers")

	uiTrove:Connect(Reactions.Changed, function(id)
		if id == nil or (state.entry and id == state.entry.id) then
			state.markersDirty = true
			state.hitsDirty = true
		end
		state.listDirty = true
	end)
	uiTrove:Connect(GameMoves.Changed, function()
		state.hitsDirty = true
		state.listDirty = true
	end)

	local grip = new("TextButton", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(1, -16, 1, -16),
		BackgroundTransparency = 1,
		Text = "◢",
		TextSize = 12,
		FontFace = font(),
		ZIndex = 10,
		Parent = outer,
	})
	theme(grip, { TextColor3 = "OutlineColor" })
	uiTrove:Connect(grip.InputBegan, function(input)
		if not pressed(input) then
			return
		end
		local start = mouse()
		local startSize = outer.AbsoluteSize
		follow(function(at)
			local d = at - start
			outer.Size = UDim2.fromOffset(
				math.clamp(math.round(startSize.X + d.X), MIN_SIZE.X, MAX_SIZE.X),
				math.clamp(math.round(startSize.Y + d.Y), MIN_SIZE.Y, MAX_SIZE.Y)
			)
		end)
	end)

	state.themeKey = themeKey()
	updateMarkerControls()
	gui.Parent = (library and library.GuiParent) or Services.Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function setCameraBlocked(blocked)
	if blocked == state.cameraBlocked then
		return
	end
	state.cameraBlocked = blocked
	if blocked then
		ContextActionService:BindActionAtPriority(
			BLOCK_CAMERA_ACTION,
			sink,
			false,
			Enum.ContextActionPriority.High.Value + 1,
			Enum.UserInputType.MouseWheel,
			Enum.UserInputType.MouseButton2,
			Enum.UserInputType.MouseMovement
		)
	else
		ContextActionService:UnbindAction(BLOCK_CAMERA_ACTION)
	end
end

local function onEditKey(_, inputState, input)
	if UserInputService:GetFocusedTextBox() then
		return Enum.ContextActionResult.Pass
	end
	if inputState ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Sink
	end

	if input.KeyCode == Enum.KeyCode.Left then
		nudgeSelected(-NUDGE)
	elseif input.KeyCode == Enum.KeyCode.Right then
		nudgeSelected(NUDGE)
	else
		deleteSelected()
	end

	return Enum.ContextActionResult.Sink
end

local function setKeysBound(bound)
	if bound == state.keysBound then
		return
	end

	state.keysBound = bound
	if bound then
		ContextActionService:BindActionAtPriority(
			EDIT_KEYS_ACTION,
			onEditKey,
			false,
			Enum.ContextActionPriority.High.Value + 1,
			Enum.KeyCode.Left,
			Enum.KeyCode.Right,
			Enum.KeyCode.Delete,
			Enum.KeyCode.Backspace
		)
	else
		ContextActionService:UnbindAction(EDIT_KEYS_ACTION)
	end
end

local function mouseOverWindow()
	local at = mouse()
	return inside(ui.main, at) or (ui.menu ~= nil and inside(ui.menu, at))
end

local function updateHitboxes(position)
	ui.boxes = ui.boxes or {}
	local root = state.rig and state.rig.PrimaryPart
	local game = gameHits()
	local hits = root and (game or currentHits()) or {}
	local editing = state.page == "Hitboxes"
	for i, h in ipairs(hits) do
		local box = ui.boxes[i]
		if not box then
			box = new("Part", {
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
				Material = Enum.Material.SmoothPlastic,
				Color = HIT_COLOR,
				Transparency = 1,
				Parent = ui.world,
			})
			ui.boxes[i] = box
		end
		local selected = editing and i == state.hitIndex
		local near = math.abs(position - h.t) < 0.12
		local active = selected or near or (editing and state.showAllHits)
		box.Color = selected and color("AccentColor") or (game and GAME_HIT_COLOR or HIT_COLOR)
		box.Transparency = not active and 1 or (selected or near) and 0.6 or 0.85
		if active then
			h = drawn(i, h)
			local ball = h.shape == "Ball"
			local shape = ball and Enum.PartType.Ball or Enum.PartType.Block
			if box.Shape ~= shape then
				box.Shape = shape
			end
			box.Size = ball and Vector3.one * h.size[1] or Vector3.new(h.size[1], h.size[2], h.size[3])
			box.CFrame = root.CFrame * CFrame.new(h.offset[1], h.offset[2], h.offset[3])
		end
	end
	for i = #hits + 1, #ui.boxes do
		ui.boxes[i].Transparency = 1
	end

	local h = editing and state.hitIndex and hits[state.hitIndex]
	ui.drawHit(view(), root and root.CFrame, h and drawn(state.hitIndex, h), state.hitMode, color("AccentColor"))
	ui.hint.Text = h and "drag the box or a handle, right-drag rotates"
		or (#hits > 0 and "drag rotates, scroll zooms, click a hitbox to edit" or "drag rotates, scroll zooms")
end

local function step()
	local over = mouseOverWindow()
	setCameraBlocked(gui.Enabled and (uiTrove:Get("pointer") ~= nil or over))
	setKeysBound(gui.Enabled and over and selectedItem() ~= nil)

	local now = os.clock()
	if now - state.lastThemeCheck > 0.5 then
		state.lastThemeCheck = now
		local key = themeKey()
		if key ~= state.themeKey then
			state.themeKey = key
			applyTheme()
			updateMarkerControls()
			for action, text in ui.addLabels do
				text.TextColor3 = markerColor(action)
			end
			state.listDirty = true
			state.markersDirty = true
		end
	end

	if state.listDirty and now - state.lastListRefresh > 0.3 then
		refreshList()
	end
	local loaded = state.track and state.track.Length or 0
	if loaded ~= state.shownLength then
		state.shownLength = loaded
		state.markersDirty = true
		state.hitsDirty = true
	end
	if state.markersDirty then
		refreshMarkers()
		refreshResults()
	end
	if state.hitsDirty then
		refreshHits()
	end

	local cam = ui.camera
	local center = Vector3.new(0, state.height, 0)
	cam.CFrame = CFrame.new(center)
		* CFrame.Angles(0, state.yaw, 0)
		* CFrame.Angles(-state.pitch, 0, 0)
		* CFrame.new(0, 0, state.zoom)

	local track = state.track
	local length = track and track.Length or 0
	local position = 0
	if state.finished then
		position = length
	elseif track and length > 0 then
		position = math.clamp(track.TimePosition, 0, length)
	end
	local progress = length > 0 and position / length or 0
	ui.progress.Size = UDim2.fromScale(progress, 1)
	ui.head.Position = UDim2.fromScale(progress, 0)
	ui.time.Text = string.format("%.2fs / %.2fs", position, length)
	updateHitboxes(position)
end

function PreviewWindow.setLibrary(lib)
	library = lib
	if gui then
		applyTheme()
	end
end

function PreviewWindow.isOpen()
	return gui ~= nil and gui.Enabled
end

function PreviewWindow.open()
	if not gui then
		build()
	end
	if not uiTrove:Get("render") then
		uiTrove:Set("render", RunService.RenderStepped:Connect(step))
	end
	gui.Enabled = true
	if library then
		library:SetExternalOpen(PreviewWindow, true)
	end
	state.listDirty = true
	state.markersDirty = true
	state.hitsDirty = true

	if not state.entry then
		ui.title.Text = "Preview"
		setStatus("Pick an animation from the list.")
	end
end

function PreviewWindow.show(entry)
	closeMenu()
	if not state.entry or state.entry.id ~= entry.id then
		state.markerIndex = nil
		state.hitIndex = nil
		state.result = nil
	end
	state.entry = entry
	PreviewWindow.open()

	ui.title.Text = string.format("Preview - %s [%s]", entry.name, entry.id)
	state.playing = true

	rebuildRig()
	local move = GameMoves.reaction(entry.id)
	if move and ui.status.Text == "" then
		setStatus("Game move: " .. move.name)
	end
	state.markersDirty = true
	state.hitsDirty = true
end

function PreviewWindow.close()
	if not gui then
		return
	end
	closeMenu()
	gui.Enabled = false
	if library then
		library:SetExternalOpen(PreviewWindow, false)
	end
	state.entry = nil
	state.markerIndex = nil
	state.hitIndex = nil
	state.result = nil
	state.tickDrag = nil
	state.draft = nil
	setCameraBlocked(false)
	setKeysBound(false)
	uiTrove:Set("pointer", nil)
	uiTrove:Set("render", nil)
	stopTrack()
	if state.rig then
		state.rig:Destroy()
		state.rig = nil
	end
end

function PreviewWindow.destroy()
	PreviewWindow.close()
	uiTrove:Clean()

	if gui then
		gui:Destroy()
		gui = nil
	end
	table.clear(themed)
	table.clear(ui)
end

return PreviewWindow
