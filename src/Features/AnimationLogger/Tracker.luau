local Services = require("Util/Services")
local Config = require("Config")
local Trove = require("Packages/Trove")
local Signal = require("Packages/Signal")
local Logger = require("Features/AnimationLogger/Logger")
local Names = require("Features/AnimationLogger/Names")

local Players = Services.Players
local LocalPlayer = Players.LocalPlayer

local Tracker = {
	Played = Signal.new(),
	damagedAt = {},
	skipLooped = Config.AnimationLogger.SkipLooped ~= false,
}

local GENERIC_NAMES = { [""] = true, Animation = true, AnimationTrack = true }

local characters = {}
local folderTrove

local function ownerOf(model)
	local player = Players:GetPlayerFromCharacter(model)

	return player and player.Name or model.Name
end

local function nameOf(track, anim)
	local name = track.Name
	if GENERIC_NAMES[name] then
		name = anim.Name
	end
	if GENERIC_NAMES[name] then
		name = Names.get(anim.AnimationId:match("%d+")) or name
	end

	return name
end

local function onTrack(model, track)
	local anim = track.Animation
	if not anim or (Tracker.skipLooped and track.Looped) then
		return
	end

	Logger.log(anim.AnimationId, nameOf(track, anim), ownerOf(model))
	Tracker.Played:Fire(model, track, anim.AnimationId)
end

local function hookAnimator(model, charTrove, animators, animator)
	if animators[animator] then
		return
	end

	local animTrove = charTrove:Extend()
	animators[animator] = animTrove

	animTrove:Connect(animator.AnimationPlayed, function(track)
		onTrack(model, track)
	end)
	animTrove:Connect(animator.AncestryChanged, function()
		if not animator:IsDescendantOf(model) then
			animators[animator] = nil
			charTrove:Remove(animTrove)
		end
	end)

	local ok, playing = pcall(animator.GetPlayingAnimationTracks, animator)
	if ok then
		for _, track in ipairs(playing) do
			onTrack(model, track)
		end
	end
end

local function unhookCharacter(model)
	local charTrove = characters[model]
	if charTrove then
		characters[model] = nil
		Tracker.damagedAt[model] = nil
		charTrove:Clean()
	end
end

local function hookHumanoid(model, charTrove, humanoid)
	local last = humanoid.Health
	charTrove:Connect(humanoid.HealthChanged, function(health)
		if health < last - 0.01 then
			local list = Tracker.damagedAt[model]
			if not list then
				list = {}
				Tracker.damagedAt[model] = list
			end
			table.insert(list, os.clock())
			if #list > 4 then
				table.remove(list, 1)
			end
		end
		last = health
	end)
end

local function hookCharacter(model)
	if characters[model] or not model:IsA("Model") then
		return
	end

	local charTrove = Trove.new()
	local animators = {}
	characters[model] = charTrove
	charTrove:Add(function()
		table.clear(animators)
	end)

	local function check(inst)
		if inst:IsA("Animator") then
			hookAnimator(model, charTrove, animators, inst)
		elseif inst:IsA("Animation") then
			Names.add(inst)
		elseif inst:IsA("Humanoid") and inst.Parent == model then
			hookHumanoid(model, charTrove, inst)
		end
	end

	charTrove:Connect(model.DescendantAdded, check)
	for _, inst in ipairs(model:GetDescendants()) do
		check(inst)
	end
end

local function unhookAll()
	for model in pairs(characters) do
		unhookCharacter(model)
	end
end

local function isCharacter(model)
	return model:IsA("Model")
		and (
			Players:GetPlayerFromCharacter(model) ~= nil
			or model:FindFirstChildOfClass("Humanoid") ~= nil
			or model:FindFirstChildOfClass("AnimationController") ~= nil
		)
end

local function tryHookChild(folder, model)
	if folder ~= workspace or isCharacter(model) then
		hookCharacter(model)
	end
end

local function watchFolder(folder)
	if folder == Tracker.current then
		return
	end
	if folderTrove then
		folderTrove:Clean()
	end
	unhookAll()
	Tracker.current = folder
	folderTrove = Trove.new()
	if not folder then
		return
	end

	folderTrove:Connect(folder.ChildAdded, function(model)
		if folder == workspace then
			task.defer(tryHookChild, folder, model)
		else
			hookCharacter(model)
		end
	end)
	folderTrove:Connect(folder.ChildRemoved, unhookCharacter)
	folderTrove:Connect(folder.AncestryChanged, function()
		if not folder:IsDescendantOf(game) then
			watchFolder(nil)
		end
	end)

	for _, model in ipairs(folder:GetChildren()) do
		tryHookChild(folder, model)
	end
end

local function findFolder()
	local name = Config.AnimationLogger.ScanFolder
	if name and name ~= "" and name ~= "Auto" then
		return workspace:FindFirstChild(name)
	end
	local character = LocalPlayer.Character
	local parent = character and character.Parent
	if parent and parent:IsDescendantOf(workspace) or parent == workspace then
		return parent
	end
end

function Tracker.folder()
	return Tracker.current or findFolder()
end

function Tracker.start(trove)
	trove:Connect(Names.Updated, function()
		Logger.applyNames(Names.get)
	end)
	Names.start(trove)

	local function update()
		local folder = findFolder()
		if folder then
			watchFolder(folder)
		end
	end

	local charTrove = trove:Extend()
	local function onCharacter(character)
		charTrove:Clean()
		if character then
			charTrove:Connect(character.AncestryChanged, function()
				task.defer(update)
			end)
		end
		task.defer(update)
	end

	trove:Connect(LocalPlayer.CharacterAdded, onCharacter)
	trove:Connect(workspace.ChildAdded, function(child)
		if not Tracker.current then
			task.defer(update)
		elseif child.Name == Config.AnimationLogger.ScanFolder then
			task.defer(update)
		end
	end)
	onCharacter(LocalPlayer.Character)
	update()

	trove:Add(function()
		watchFolder(nil)
		if folderTrove then
			folderTrove:Clean()
			folderTrove = nil
		end
		Tracker.current = nil
	end)
end

return Tracker
