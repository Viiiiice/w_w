if not game:IsLoaded() then
	game.Loaded:Wait()
end

local Config = require("Config")
local Services = require("Util/Services")
local Version = require("Util/Version")
local Configs = require("Util/Configs")
local Storage = require("Util/Storage")
local Trove = require("Packages/Trove")
local Sense = require("Packages/Sense")
local Features = require("Features/List")
local HomeTab = require("UI/HomeTab")
local SettingsTab = require("UI/SettingsTab")

local env = getgenv and getgenv() or _G
if env.__w_wUnload then
	pcall(env.__w_wUnload)
end

Sense.GuiParent = gethui and gethui() or nil
Sense.AssetFolder = Config.RootFolder

local trove = Trove.new()

local Window = Sense:CreateWindow({
	Name = Config.Title,
	Size = Config.WindowSize,
	ToggleKey = Config.ToggleKey,
})

Sense:SetWatermark({
	Title = Version.Label
})

local function notify(title, text, duration)
	Sense:Notify({
		Title = title,
		Text = text or "",
		Time = duration or 3
	})
end

local ctx = {
	Window = Window,
	Sense = Sense,
	trove = trove,
	notify = notify
}

HomeTab.build(ctx, Features)
for _, feature in ipairs(Features) do
	local Tab = Window:AddTab({
		Name = feature.Title,
		Icon = feature.Icon
	})

	local ok, err = pcall(feature.build, Tab, ctx)
	if not ok then
		notify(feature.Title .. " failed to load", tostring(err), 8)
	end
end
SettingsTab.build(ctx, Features)

local function unload()
	Sense:Unload()
end

Sense:OnUnload(function()
	Storage.flush()
	trove:Clean()

	if env.__w_wUnload == unload then
		env.__w_wUnload = nil
	end
end)
env.__w_wUnload = unload

trove:Connect(Services.Players.LocalPlayer.OnTeleport, Storage.flush)

local autoload = Configs.getAutoload()
local loadedText = "Loaded."
if autoload then
	local ok, result = Configs.load(Sense, autoload)
	loadedText = ok and string.format("Loaded with config %s.", result) or "Loaded, but autoload failed: " .. result
end

notify(Version.Label, string.format("%s Press %s to hide or show.", loadedText, Window.ToggleKey.Name), 5)
