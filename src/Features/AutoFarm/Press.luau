local Services = require("Util/Services")

local ContextActionService = Services.ContextActionService
local CoreGui = Services.CoreGui
local GuiService = Services.GuiService
local UserInputService = Services.UserInputService
local VirtualInputManager = Services.VirtualInputManager
local LocalPlayer = Services.Players.LocalPlayer

local HOLD_KEY = Enum.KeyCode.ButtonR2
local TAP_KEY = Enum.KeyCode.ButtonA
local GUARD_ACTION = "w_wFarmKeys"
local GUARD_PRIORITY = Enum.ContextActionPriority.High.Value + 900
local SPOTS = {
	Vector2.new(0.5, 0.45),
	Vector2.new(0.5, 0.3),
	Vector2.new(0.3, 0.45),
	Vector2.new(0.7, 0.45),
	Vector2.new(0.2, 0.7),
	Vector2.new(0.8, 0.7)
}

local Press = {
	menu = nil
}

local guarded = false
local holding = false
local mouseAt = nil
local tapped = {}

local function sendKey(down, code)
	pcall(VirtualInputManager.SendKeyEvent, VirtualInputManager, down, code, false, game)
end

local function sendMouse(down, point)
	pcall(VirtualInputManager.SendMouseButtonEvent, VirtualInputManager, point.X, point.Y, 0, down, game, 1)
end

local function sink()
	return Enum.ContextActionResult.Sink
end

function Press.guard(value)
	if value == guarded then
		return
	end

	guarded = value
	if value then
		ContextActionService:BindActionAtPriority(GUARD_ACTION, sink, false, GUARD_PRIORITY, HOLD_KEY, TAP_KEY)
	else
		ContextActionService:UnbindAction(GUARD_ACTION)
	end
end

function Press.hold(value)
	if value ~= holding then
		holding = value
		sendKey(value, HOLD_KEY)
	end
end

-- a key held until the next lift
function Press.down(code)
	tapped[code] = true
	sendKey(true, code)
end

function Press.lift()
	for code in tapped do
		sendKey(false, code)
	end
	table.clear(tapped)
end

function Press.tap()
	sendKey(true, TAP_KEY)
	task.wait(0.04)
	sendKey(false, TAP_KEY)
end

local function underMenu(at)
	for _, frame in Press.menu and Press.menu:GetChildren() or {} do
		if frame:IsA("GuiObject") and frame.Visible and frame.Name ~= "Overlay" then
			local offset = at - frame.AbsolutePosition
			if offset.X >= 0 and offset.Y >= 0 and offset.X <= frame.AbsoluteSize.X and offset.Y <= frame.AbsoluteSize.Y then
				return true
			end
		end
	end

	return false
end

local function blocked(point)
	local inset = GuiService:GetGuiInset()
	if underMenu(point - inset) then
		return true
	end

	for _, root in { LocalPlayer:FindFirstChildOfClass("PlayerGui"), CoreGui } do
		local ok, objects = pcall(root.GetGuiObjectsAtPosition, root, point.X - inset.X, point.Y - inset.Y)
		for _, object in ok and objects or {} do
			if object.Active or object:IsA("GuiButton") then
				return true
			end
		end
	end

	return false
end

function Press.emptySpot()
	local camera = workspace.CurrentCamera
	local mouse = UserInputService:GetMouseLocation()
	if not camera then
		return nil
	end

	local screen = camera.ViewportSize
	local onScreen = mouse.X > 5 and mouse.Y > 60 and mouse.X < screen.X - 5 and mouse.Y < screen.Y - 5
	if onScreen and not blocked(mouse) then
		return mouse
	end

	for _, spot in SPOTS do
		local point = Vector2.new(math.floor(screen.X * spot.X), math.floor(screen.Y * spot.Y))
		if not blocked(point) then
			return point
		end
	end

	return nil
end

function Press.mouseDown(point)
	mouseAt = point
	sendMouse(true, point)
end

function Press.mouseUp()
	sendMouse(false, mouseAt or UserInputService:GetMouseLocation())
	mouseAt = nil
end

function Press.click(button)
	local inset = GuiService:GetGuiInset()
	local point = button.AbsolutePosition + button.AbsoluteSize / 2 + inset
	point = Vector2.new(math.floor(point.X), math.floor(point.Y))

	local menu = Press.menu
	local shown = menu ~= nil and menu.Enabled
	if shown then
		menu.Enabled = false
	end

	sendMouse(true, point)
	task.wait(0.06)
	sendMouse(false, point)
	task.wait(0.03)

	if shown then
		menu.Enabled = true
	end
end

function Press.prompt(prompt)
	prompt:InputHoldBegin()
	task.wait(prompt.HoldDuration + 0.15)
	prompt:InputHoldEnd()
end

function Press.release()
	Press.lift()
	Press.hold(false)
	Press.guard(false)
	if mouseAt then
		Press.mouseUp()
	end
end

return Press
