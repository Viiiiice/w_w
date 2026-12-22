local Services = require("Util/Services")
local Config = require("Config")

local LocalPlayer = Services.Players.LocalPlayer

local Pages = {}

local moneyLabel
local folder

local function walk(root, path)
	for name in path:gmatch("[^%.]+") do
		root = root and root:FindFirstChild(name)
	end

	return root
end

local function playerGui()
	return LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

function Pages.folder()
	if not folder or not folder.Parent then
		folder = walk(playerGui(), Config.AutoFarm.Minigames)
	end

	return folder
end

-- the server sends the gourd game as its own ScreenGui and removes it afterwards
function Pages.gourd()
	local gui = playerGui()
	local page = gui and gui:FindFirstChild(Config.AutoFarm.Gourd)

	return page and page:FindFirstChild("Mash") and page:FindFirstChild("Top") and page or nil
end

function Pages.isOpen(page)
	return page ~= nil and page.Parent ~= nil and page.Visible
end

function Pages.open(name)
	local root = Pages.folder()
	local page = root and root:FindFirstChild(name)

	return Pages.isOpen(page) and page or nil
end

function Pages.bar(page)
	local holder = walk(page, "Main.MainBarHolder")
	if not holder then
		return nil
	end

	return holder:FindFirstChild("Bar"), holder:FindFirstChild("Marker"), holder:FindFirstChild("FillBar")
end

local function plain(text)
	return (text:gsub("<[^>]+>", ""))
end

function Pages.question()
	local root = walk(playerGui(), Config.AutoFarm.Questions)
	for _, frame in root and root:GetChildren() or {} do
		local buttons = walk(frame, "Main.Buttons")
		local title = walk(frame, "Topbar.Title")
		if buttons and title then
			local question = {
				frame = frame,
				title = plain(title.Text),
				buttons = {}
			}
			for _, button in buttons:GetChildren() do
				if button:IsA("TextButton") then
					question.buttons[button.Name] = {
						gui = button,
						crossed = button.Text:find("<s>", 1, true) ~= nil
					}
				end
			end

			local words = {}
			local flow = walk(frame, "Main.DescriptionFlow")
			for _, label in flow and flow:GetDescendants() or {} do
				if label:IsA("TextLabel") then
					table.insert(words, plain(label.Text))
				end
			end
			question.text = (table.concat(words, " "):gsub("%s+", " "))

			return question
		end
	end

	return nil
end

function Pages.yen()
	if not moneyLabel or not moneyLabel:IsDescendantOf(game) then
		local menu = walk(playerGui(), Config.AutoFarm.MoneyMenu)
		local money = menu and menu:FindFirstChild("Money", true)
		moneyLabel = money and money:FindFirstChild("Content")
	end

	return moneyLabel and tonumber((moneyLabel.Text:gsub("[^%d]", ""))) or nil
end

local function root()
	local character = LocalPlayer.Character

	return character and character:FindFirstChild("HumanoidRootPart")
end

function Pages.station()
	local stations = workspace:FindFirstChild(Config.AutoFarm.Stations)
	local mine = root()
	if not stations or not mine then
		return nil
	end

	local best, bestDistance
	for _, prompt in stations:GetDescendants() do
		if prompt:IsA("ProximityPrompt") and prompt.ObjectText:lower():find("training", 1, true) then
			local part = prompt.Parent
			local distance = part and part:IsA("BasePart") and (part.Position - mine.Position).Magnitude
			if distance and (not best or distance < bestDistance) then
				best, bestDistance = prompt, distance
			end
		end
	end

	return best, bestDistance
end

-- the luckiest rod you carry, and whether it's the one in your hand
function Pages.rod()
	local character = LocalPlayer.Character
	local best, bestLuck, held
	for _, holder in { character, LocalPlayer:FindFirstChildOfClass("Backpack") } do
		for _, tool in holder:GetChildren() do
			if tool:IsA("Tool") and tool.Name:find("Rod", 1, true) then
				-- one the list doesn't know yet still beats having none
				local luck = Config.AutoFarm.RodLuck[tool.Name] or -1
				if not best or luck > bestLuck then
					best, bestLuck, held = tool, luck, holder == character
				end
			end
		end
	end

	return best, held
end

return Pages
