local Services = require("Util/Services")
local Sense = require("Packages/Sense")
local Esp = require("Features/Visuals/Esp")
local HouseDoors = require("Features/Alerts/HouseDoors")
local WorldEvent = require("Features/Alerts/WorldEvent")

local RunService = Services.RunService
local LocalPlayer = Services.Players.LocalPlayer

local MARGIN = 60
local RAISE = Vector3.new(0, 8, 0)

-- Points to the world event, and inside Kyogai's house to its doors. It's drawn on the screen and not in the world, so it works for a place
-- that isn't loaded, and stays on the edge of the screen when that place is out of view.
local EventMarker = {}

local settings = Esp.settings
local trove
local markerTrove
local gui
local labels = {}

-- where on the screen a point goes, from what the camera says about it
function EventMarker.place(point, size)
	local middle = size / 2
	local away = Vector2.new(point.X, point.Y) - middle
	local behind = point.Z <= 0
	if behind then
		-- the camera mirrors what's behind it
		away = -away
	end

	local room = middle - Vector2.new(MARGIN, MARGIN)
	local out = math.max(math.abs(away.X) / room.X, math.abs(away.Y) / room.Y)
	if out > 1 or behind then
		away = out > 0 and away / out or Vector2.new(0, room.Y)
	end

	return middle + away
end

local function labelFor(i)
	local label = labels[i]
	if not label then
		label = Instance.new("TextLabel")
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Size = UDim2.fromOffset(200, 40)
		label.BackgroundTransparency = 1
		label.FontFace = Sense.Theme.FontBold
		label.TextStrokeTransparency = 0.4
		label.Parent = gui
		labels[i] = label
	end

	return label
end

function EventMarker.marks()
	-- the place on the map means nothing from inside the arena
	if WorldEvent.inArena() then
		return HouseDoors.list()
	end

	local marks = {}
	for _, event in WorldEvent.list() do
		if event.position then
			table.insert(marks, {
				position = event.position + RAISE,
				text = string.format("%s\n%dm", event.name, event.distance),
				color = settings.events.color,
			})
		end
	end

	return marks
end

local function draw()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local shown = 0
	for _, mark in EventMarker.marks() do
		shown += 1
		local label = labelFor(shown)
		local spot = EventMarker.place(camera:WorldToViewportPoint(mark.position), camera.ViewportSize)
		label.Position = UDim2.fromOffset(math.round(spot.X), math.round(spot.Y))
		label.Text = mark.text
		label.TextColor3 = mark.color
		label.TextSize = settings.textSize + 1
		label.Visible = true
	end
	for i = shown + 1, #labels do
		labels[i].Visible = false
	end
end

function EventMarker.refresh()
	if not trove then
		return
	end

	local want = settings.enabled and settings.events.enabled
	WorldEvent.wanted.esp = want
	if want and not markerTrove then
		markerTrove = trove:Extend()
		gui = markerTrove:Add(Instance.new("ScreenGui"))
		gui.Name = "w_wEvents"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.Parent = Sense.GuiParent or LocalPlayer:FindFirstChildOfClass("PlayerGui")
		markerTrove:Connect(RunService.RenderStepped, draw)
	elseif not want and markerTrove then
		trove:Remove(markerTrove)
		markerTrove = nil
		table.clear(labels)
	end
end

function EventMarker.start(parentTrove)
	trove = parentTrove
	EventMarker.refresh()
end

return EventMarker
