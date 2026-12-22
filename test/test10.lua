local SHA = ...
local P = "[w_w test] "
local function say(...) local t = {} for _, v in {...} do table.insert(t, tostring(v)) end print(P .. table.concat(t, " ")) end
local src = game:HttpGet("https://raw.githubusercontent.com/Viiiiice/w_w/" .. SHA .. "/dist/w_w_v2.lua")
local b = src:find('__modules["Build"]', 1, true)
local cut = src:find("\ndo\n", b, true)
local vfs, writes = {}, {}
local function text(path) return path:find("%.json$") or path:find("%.txt$") end
local env = setmetatable({
	writefile = function(p, d) if text(p) then vfs[p] = d table.insert(writes, p) else writefile(p, d) end end,
	readfile = function(p) if vfs[p] then return vfs[p] end return readfile(p) end,
	isfile = function(p) if vfs[p] ~= nil then return vfs[p] ~= false end return isfile(p) end,
	delfile = function(p) vfs[p] = false end,
	listfiles = function(p)
		local out = {}
		for path, d in vfs do if d and path:sub(1, #p + 1) == p .. "/" then table.insert(out, path) end end
		return out
	end,
	setclipboard = function() end,
}, { __index = getfenv() })
local fn = loadstring(src:sub(1, cut) .. "\nreturn require")
setfenv(fn, env)
local req = fn()
local ok, err = xpcall(function()
	local Sense = req("Packages/Sense")
	local Trove = req("Packages/Trove")
	local Config = req("Config")
	local Features = req("Features/List")
	local HomeTab = req("UI/HomeTab")
	local SettingsTab = req("UI/SettingsTab")
	local Storage = req("Util/Storage")
	vfs["w_w/reactions/" .. tostring(game.GameId) .. ".json"] = "{}"
	Sense.GuiParent = gethui and gethui() or game:GetService("CoreGui")
	Sense.AssetFolder = Config.RootFolder
	local before = {}
	for _, g in Sense.GuiParent:GetChildren() do before[g] = true end
	local conn = Sense.GuiParent.ChildAdded:Connect(function(g) if not before[g] and g:IsA("ScreenGui") then g.Enabled = false end end)
	Sense:GetGui().Enabled = false
	local trove = Trove.new()
	local notes = {}
	local Window = Sense:CreateWindow({ Name = "t", Size = Config.WindowSize, ToggleKey = Enum.KeyCode.F15 })
	local ctx = { Window = Window, Sense = Sense, trove = trove, notify = function(a, c) table.insert(notes, tostring(a) .. ": " .. tostring(c)) end }
	HomeTab.build(ctx, Features)
	for _, f in ipairs(Features) do
		local Tab = Window:AddTab({ Name = f.Title, Icon = f.Icon })
		local ok, e = pcall(f.build, Tab, ctx)
		say("build", f.Title, ok, e or "")
	end
	SettingsTab.build(ctx, Features)
	Sense:GetGui().Enabled = false
	say("viewport", workspace.CurrentCamera.ViewportSize, "window", Window.Root.AbsoluteSize)
	for _, tab in Window.Tabs do
		Window:SelectTab(tab)
		for _ = 1, 6 do task.wait() end
		for _, side in { "Left", "Right" } do
			local parts = {}
			for _, box in tab.Boxes[side] do
				table.insert(parts, string.format("%s %d/%d", box.Name, box.Holder.AbsoluteSize.Y, box:GetHeight()))
			end
			say(tab.Name, side, tab[side].AbsoluteSize.Y, "canvas", tab[side].CanvasSize.Y.Offset, "|", table.concat(parts, ", "))
		end
		if tab.Name == "Auto react" then for _, d in tab.Page:GetDescendants() do if d:IsA("TextLabel") and d.Text:find("proven") then
			for _, text in { d.Text, "Markers from you or from real hits always work.", "Markers you set and proven ones always work." } do d.Text = text task.wait() task.wait() say("  wrap", text, d.TextBounds, "of", d.AbsoluteSize) end
		end end end
		for _, d in tab.Page:GetDescendants() do
			if d:IsA("TextLabel") and not d.TextWrapped and d.AbsoluteSize.X > 0 and d.TextBounds.X > d.AbsoluteSize.X + 1 and d.AutomaticSize == Enum.AutomaticSize.None then
				say("  too long:", tab.Name, d.Text, d.TextBounds.X, d.AbsoluteSize.X)
			end
		end
		if tab.Name == "Home" then
			task.wait(1)
			for _, side in { "Left" } do for _, box in tab.Boxes[side] do for _, row in box.Body:GetChildren() do local l = row:FindFirstChildOfClass("TextLabel") if l then say("  home:", l.Text) end end end end
		end
	end
	say("notes", #notes, table.concat(notes, " || "))
	for _, flag in { "FarmBar", "FarmTrain", "FarmDifficulty", "FarmRounds", "FarmKeepYen", "FarmFishPlay", "FarmFish", "FarmStopHit", "ReactFixMarkers" } do
		local e = Sense.Elements[flag] say("flag", flag, e and tostring(e.Value))
	end
	say("status", table.concat(req("Features/AutoFarm").status(), " / "))
	local Pages = req("Features/AutoFarm/Pages")
	say("live yen", Pages.yen(), "folder", Pages.folder() ~= nil, "question", Pages.question(), "rod", Pages.rod())
	local pr, d = Pages.station() say("station", pr and pr.ObjectText, d and math.floor(d))
	if not d or d > 8 then
		Sense.Elements.FarmTrain:Set(true) task.wait(0.4)
		say("train without a station", Sense.Elements.FarmTrain.Value, notes[#notes])
	end
	if not Pages.rod() then
		Sense.Elements.FarmFish:Set(true) task.wait(0.4)
		say("fish without a rod", Sense.Elements.FarmFish.Value, notes[#notes])
	end
	local ignored = {} for _, f in Features do for _, x in f.IgnoreOptions or {} do ignored[x] = true end end say("not saved", ignored.FarmTrain, ignored.FarmFish)
	conn:Disconnect()
	trove:Clean() Sense:Unload()
	local left = 0 for _, g in Sense.GuiParent:GetChildren() do if not before[g] then left += 1 end end
	say("left", left)
end, function(e) return tostring(e) .. "\n" .. debug.traceback() end)
if not ok then say("ERR", err) end
say("done10")
