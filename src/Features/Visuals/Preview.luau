local Esp = require("Features/Visuals/Esp")
local Sense = require("Packages/Sense")

local HEIGHT = 230
local BODY = Color3.fromRGB(70, 70, 70)
local OUTLINE = Color3.new(0, 0, 0)
local BAR_BACK = Color3.fromRGB(15, 15, 15)
local HEALTH = 0.7
local POSTURE = 0.4
local LIMB_SAMPLE = { 1, 0.55, 0.8, 0.2 }
local FIGURE_TOP = 78
local FIGURE_HEIGHT = 124
local WIDTH_RATIO = 0.55

local SAMPLES = {
	Players = {
		name = "Player",
		info = "35m  Katana"
	},
	NPCs = {
		name = "Bandit",
		info = "35m  Water"
	}
}

local Preview = {}

local function create(class, props)
	local inst = Instance.new(class)
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
	end
	for k, v in props do
		inst[k] = v
	end

	return inst
end

local function rect(parent, x, y, w, h, color, transparency)
	return create("Frame", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = color,
		BackgroundTransparency = transparency or 0,
		Parent = parent
	})
end

local function placeLine(frame, a, b)
	local delta = b - a
	local center = (a + b) / 2
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromOffset(center.X, center.Y)
	frame.Size = UDim2.fromOffset(delta.Magnitude, 1)
	frame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
end

local function figure(parent, x, y, height)
	local unit = height / 6.2
	local parts = {}

	local function part(px, py, pw, ph, round)
		local frame = rect(parent, math.round(x + px * unit), math.round(y + py * unit), math.round(pw * unit), math.round(ph * unit), BODY)
		if round then
			create("UICorner", {
				CornerRadius = UDim.new(0.5, 0),
				Parent = frame
			})
		end
		table.insert(parts, frame)
	end

	part(-0.6, 0, 1.2, 1.2, true)
	part(-1, 1.25, 2, 2.1)
	part(-1.55, 1.25, 0.5, 2)
	part(1.05, 1.25, 0.5, 2)
	part(-1, 3.4, 0.95, 2.8)
	part(0.05, 3.4, 0.95, 2.8)

	return parts
end

function Preview.build(Box, trove)
	local settings = Esp.settings
	local holder = Box:AddFrame(HEIGHT)
	holder.ClipsDescendants = true

	local area = rect(holder, 0, 0, 0, HEIGHT, Color3.fromRGB(14, 14, 14))
	area.Size = UDim2.new(1, 0, 1, 0)

	local which = "Players"
	local parts = {}
	local strokes = {}
	local overlay

	local function clear()
		for _, frame in parts do
			frame:Destroy()
		end
		table.clear(parts)
		table.clear(strokes)
		if overlay then
			overlay:Destroy()
		end
	end

	local function render()
		clear()

		local width = area.AbsoluteSize.X
		if width <= 0 then
			width = 200
		end

		local opts = which == "NPCs" and settings.npcs or settings.players
		local sample = SAMPLES[which]
		local function pick(key)
			return Esp.colorOf(opts, key)
		end
		local shown = settings.enabled and opts.enabled
		local centerX = math.round(width / 2)

		parts = figure(area, centerX, FIGURE_TOP, FIGURE_HEIGHT)
		overlay = create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = area
		})

		if not shown then
			create("TextLabel", {
				Position = UDim2.fromOffset(0, 8),
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				FontFace = Sense.Theme.Font,
				TextSize = 12,
				TextColor3 = Sense.Theme.TextDim,
				Text = settings.enabled and ("Show " .. which .. " is off") or "ESP is off",
				Parent = overlay
			})
			return
		end

		if opts.chams then
			local chams = pick("chams")
			local tint = BODY:Lerp(chams, 1 - settings.fill)
			for _, frame in parts do
				frame.BackgroundColor3 = tint
				table.insert(strokes, create("UIStroke", {
					Color = chams,
					Thickness = 1,
					Parent = frame
				}))
			end
		end

		local boxHeight = FIGURE_HEIGHT
		local boxWidth = math.round(boxHeight * WIDTH_RATIO)
		local boxX = centerX - math.round(boxWidth / 2)
		local boxY = FIGURE_TOP

		if opts.tracers then
			local origin = Vector2.new(width / 2, HEIGHT)
			if settings.tracerFrom == "Center" then
				origin = Vector2.new(width / 2, HEIGHT / 2)
			elseif settings.tracerFrom == "Mouse" then
				origin = Vector2.new(width * 0.2, HEIGHT * 0.85)
			end
			local tracer = rect(overlay, 0, 0, 1, 1, pick("tracers"))
			placeLine(tracer, origin, Vector2.new(centerX, boxY + boxHeight))
		end

		if opts.boxes then
			if opts.boxFill then
				rect(overlay, boxX, boxY, boxWidth, boxHeight, pick("boxFill"), 0.85)
			end

			local length = if opts.boxStyle == "Corners" then math.round(math.min(boxWidth, boxHeight) * 0.25) else nil
			local lines = {}
			for _, c in {
				{ boxX, boxY, 1, 1 },
				{ boxX + boxWidth, boxY, -1, 1 },
				{ boxX, boxY + boxHeight, 1, -1 },
				{ boxX + boxWidth, boxY + boxHeight, -1, -1 },
			} do
				local cx, cy, dx, dy = c[1], c[2], c[3], c[4]
				local across = length or boxWidth
				local down = length or boxHeight
				table.insert(lines, { if dx > 0 then cx else cx - across, cy, across + 1, 1 })
				table.insert(lines, { cx, if dy > 0 then cy else cy - down, 1, down + 1 })
			end
			for _, l in lines do
				rect(overlay, l[1] - 1, l[2] - 1, l[3] + 2, l[4] + 2, OUTLINE)
			end
			for _, l in lines do
				rect(overlay, l[1], l[2], l[3], l[4], pick("boxes"))
			end

			if opts.boxHealth then
				local filled = math.round(boxHeight * HEALTH)
				rect(overlay, boxX - 6, boxY - 1, 4, boxHeight + 2, OUTLINE)
				rect(overlay, boxX - 5, boxY + boxHeight - filled, 2, filled, Esp.healthColor(HEALTH, pick("boxHealth")))
			end
		end

		local stack = {}
		if opts.names then
			table.insert(stack, { kind = "text", text = sample.name, color = pick("names") })
		end
		local info = {}
		if opts.distance then
			table.insert(info, string.format('<font color="#%s">%s</font>', pick("distance"):ToHex(), string.match(sample.info, "^(%S+)")))
		end
		if opts.weapon then
			table.insert(info, string.format('<font color="#%s">%s</font>', pick("weapon"):ToHex(), string.match(sample.info, "(%S+)$")))
		end
		if #info > 0 then
			table.insert(stack, { kind = "text", text = table.concat(info, "  "), color = Color3.new(1, 1, 1), rich = true })
		end
		if opts.health then
			table.insert(stack, { kind = "bar", height = 3, fraction = HEALTH, color = Esp.healthColor(HEALTH, pick("health")) })
		end
		if opts.posture then
			table.insert(stack, { kind = "bar", height = 2, fraction = POSTURE, color = pick("posture") })
		end
		if opts.limbs then
			table.insert(stack, { kind = "limbs" })
		end

		local y = FIGURE_TOP - 6
		for i = #stack, 1, -1 do
			local item = stack[i]
			if item.kind == "bar" then
				y -= item.height + 2
				local back = rect(overlay, centerX - 35, y, 70, item.height + 2, BAR_BACK, 0.25)
				rect(back, 1, 1, math.round(68 * item.fraction), item.height, item.color)
			elseif item.kind == "limbs" then
				y -= 9
				for i, fraction in LIMB_SAMPLE do
					local back = rect(overlay, centerX - 35 + (i - 1) % 2 * 36, y + (i - 1) // 2 * 5, 34, 4, BAR_BACK, 0.25)
					rect(back, 1, 1, math.round(32 * fraction), 2, Esp.healthColor(fraction, pick("limbs")))
				end
			else
				local size = settings.textSize
				y -= size + 2
				create("TextLabel", {
					Position = UDim2.fromOffset(0, y),
					Size = UDim2.new(1, 0, 0, size + 2),
					BackgroundTransparency = 1,
					FontFace = Sense.Theme.Font,
					TextSize = size,
					TextColor3 = item.color,
					RichText = item.rich == true,
					TextStrokeTransparency = 0.4,
					Text = item.text,
					Parent = overlay
				})
			end
			y -= 1
		end
	end

	local queued = false
	local function schedule()
		if queued then
			return
		end

		queued = true
		task.defer(function()
			queued = false
			if holder.Parent then
				render()
			end
		end)
	end

	Box:AddDropdown({
		Text = "Preview",
		Flag = "VisualsPreviewKind",
		Options = { "Players", "NPCs" },
		Default = which,
		Callback = function(value)
			which = value or "Players"
			schedule()
		end,
	})

	trove:Connect(holder:GetPropertyChangedSignal("AbsoluteSize"), schedule)

	Preview.update = schedule
	render()
end

function Preview.update() end

return Preview
